#!/usr/bin/env bash
# Live view for a guide run: ~1 fps screen frames + step-results.json served
# from $GUIDE_OUT_DIR over a cloudflared quick tunnel. The tunnel URL is
# published as a commit status `live-view/<slug>` so a dashboard can find it.
# Never fails the guide: every failure path exits 0.
# usage: live-view.sh start|stop   (env: GUIDE, GUIDE_OUT_DIR, GITHUB_*, GITHUB_TOKEN)
set -u
cmd="${1:-}"
slug="${GUIDE:-unknown}"
out="${GUIDE_OUT_DIR:?GUIDE_OUT_DIR required}"
state="${RUNNER_TEMP:-/tmp}/live-view"
run_url="${GITHUB_SERVER_URL:-https://github.com}/${GITHUB_REPOSITORY:-}/actions/runs/${GITHUB_RUN_ID:-0}"
context="live-view/$slug"

post_status() { # state target_url description
  [ -n "${GITHUB_TOKEN:-}" ] && [ -n "${GITHUB_SHA:-}" ] && [ -n "${GITHUB_REPOSITORY:-}" ] || return 0
  gh api -X POST "repos/$GITHUB_REPOSITORY/statuses/$GITHUB_SHA" \
    -f state="$1" -f target_url="$2" -f context="$context" \
    -f description="${3:0:140}" >/dev/null || echo "live-view: status post failed (non-fatal)"
}

start() {
  mkdir -p "$state" "$out"
  command -v cloudflared >/dev/null 2>&1 || brew install cloudflared >/dev/null 2>&1 || { echo "live-view: no cloudflared"; return 0; }

  # ~1 fps low-res frames. A second screen grab works alongside the ffmpeg recording.
  (
    while :; do
      /usr/sbin/screencapture -x -t jpg "$state/raw.jpg" 2>/dev/null \
        && sips -Z 960 -s formatOptions 55 "$state/raw.jpg" --out "$state/small.jpg" >/dev/null 2>&1 \
        && mv -f "$state/small.jpg" "$out/latest.jpg"
      sleep 0.6
    done
  ) >/dev/null 2>&1 &
  echo $! > "$state/frames.pid"

  # Static file server, loopback only, rooted at the out dir.
  port=$(python3 -c 'import socket;s=socket.socket();s.bind(("127.0.0.1",0));print(s.getsockname()[1])')
  nohup python3 -m http.server "$port" --bind 127.0.0.1 --directory "$out" >"$state/http.log" 2>&1 &
  echo $! > "$state/http.pid"

  nohup cloudflared tunnel --no-autoupdate --url "http://127.0.0.1:$port" >"$state/tunnel.log" 2>&1 &
  echo $! > "$state/tunnel.pid"

  url=""
  for _ in $(seq 1 45); do
    url=$(grep -m1 -oE 'https://[a-z0-9-]+\.trycloudflare\.com' "$state/tunnel.log" || true)
    [ -n "$url" ] && break
    sleep 1
  done
  if [ -z "$url" ]; then echo "live-view: tunnel did not come up"; tail -5 "$state/tunnel.log"; return 0; fi
  echo "$url" > "$state/url"
  echo "live-view: $url"
  # Diagnostics: record whether the tunnel actually serves, and keep checking.
  (
    for _ in $(seq 1 900); do
      echo "$(date +%T) tunnel=$(curl -s -o /dev/null -m 5 -w '%{http_code}' "$url/step-results.json" || echo err) local=$(curl -s -o /dev/null -m 3 -w '%{http_code}' "http://127.0.0.1:$port/latest.jpg" || echo err) cf=$(kill -0 "$(cat "$state/tunnel.pid")" 2>/dev/null && echo up || echo DEAD) http=$(kill -0 "$(cat "$state/http.pid")" 2>/dev/null && echo up || echo DEAD)" >> "$state/watch.log"
      sleep 4
    done
  ) >/dev/null 2>&1 &
  echo $! > "$state/watch.pid"
  post_status pending "$url" "live view, run ${GITHUB_RUN_ID:-0}"
}

stop() {
  state_in="${LIVE_VIEW_JOB_STATUS:-success}"
  s=success; [ "$state_in" = "success" ] || s=failure
  post_status "$s" "$run_url" "finished ($state_in), run ${GITHUB_RUN_ID:-0}"
  mkdir -p "$out/live-view-logs"; cp "$state"/*.log "$out/live-view-logs/" 2>/dev/null
  for f in frames http tunnel watch; do
    [ -f "$state/$f.pid" ] && kill "$(cat "$state/$f.pid")" 2>/dev/null
  done
  rm -f "$out/latest.jpg"
}

case "$cmd" in
  start) start ;;
  stop) stop ;;
  *) echo "usage: $0 start|stop" ;;
esac
exit 0
