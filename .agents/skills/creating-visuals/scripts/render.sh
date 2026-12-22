#!/bin/sh
# Renders one page to PNG at its own content height.
# Usage: render.sh <page.html>[?query] <out.png> [css-width=1080] [scale=2]
# The query picks one example from a page that holds several, e.g. 'page.html?chart=stacked'.
# Always render the whole page: an element screenshot drops the page padding.
# The page must set body[data-height] and body[data-fonts] once document.fonts is ready
# (every template does). Uses Google Chrome headless; override with CHROME_PATH.
set -eu

case "$1" in *\?*) file="${1%%\?*}" query="?${1#*\?}" ;; *) file="$1" query="" ;; esac
src="$(cd "$(dirname "$file")" && pwd)/$(basename "$file")"

# Geist and Geist Mono come from the Google Fonts repository and are cached after the first run.
fonts_dir="${XDG_CACHE_HOME:-$HOME/.cache}/creating-visuals/fonts"
gf="https://raw.githubusercontent.com/google/fonts/main/ofl"
mkdir -p "$fonts_dir"
fetch() { # <file> <url>
  [ -s "$fonts_dir/$1" ] && return 0
  curl -fsSL --retry 2 -o "$fonts_dir/$1.part" "$2" && mv "$fonts_dir/$1.part" "$fonts_dir/$1" \
    || { rm -f "$fonts_dir/$1.part"; echo "could not download $1 from Google Fonts" >&2; exit 1; }
}
fetch Geist.ttf "$gf/geist/Geist%5Bwght%5D.ttf"
fetch GeistMono.ttf "$gf/geistmono/GeistMono%5Bwght%5D.ttf"

# Templates reference fonts as file://{{FONTS}}/...; fill in the cache path on a throwaway copy.
# Isolate Chrome's user-data-dir per invocation so concurrent renders never collide on profile locks.
page="$(dirname "$src")/.render-$$.html"
profile="$(mktemp -d "${TMPDIR:-/tmp}/creating-visuals-chrome.XXXXXX")"
trap 'rm -rf "$page" "$profile"' EXIT
# The hook copies any uncaught page error to body[data-error], so templates only need to throw.
hook="<script>for (const t of ['error', 'unhandledrejection']) addEventListener(t, e => { document.body.dataset.error ??= (e.error ?? e.reason)?.message ?? e.message })</script>"
grep -q '^<head>$' "$src" || { echo "page needs <head> on its own line" >&2; exit 1; }
sed -e "s|{{FONTS}}|$fonts_dir|g" -e "s|^<head>\$|<head>$(printf '%s' "$hook" | sed 's/[&|\\]/\\&/g')|" "$src" > "$page"
mkdir -p "$(dirname "$2")"
out="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
width="${3:-1080}"
scale="${4:-2}"
chrome="${CHROME_PATH:-}"
if [ -z "$chrome" ]; then
  for cand in \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    "$HOME/Library/Caches/ms-playwright"/chromium_headless_shell-*/chrome-headless-shell-*/chrome-headless-shell \
    "$HOME/.cache/ms-playwright"/chromium_headless_shell-*/chrome-headless-shell-*/chrome-headless-shell \
    "$(command -v google-chrome 2>/dev/null || true)" \
    "$(command -v chromium 2>/dev/null || true)"; do
    if [ -n "$cand" ] && [ -x "$cand" ]; then chrome="$cand"; break; fi
  done
fi
[ -n "$chrome" ] || { echo "no Chrome/Chromium headless binary found; set CHROME_PATH" >&2; exit 1; }

dom="$("$chrome" --headless=new --disable-gpu --allow-file-access-from-files \
  --user-data-dir="$profile" \
  --window-size="$width,4000" --virtual-time-budget=3000 --dump-dom "file://$page$query" 2>/dev/null)"
height="$(printf '%s' "$dom" | sed -n 's/.*data-height="\([0-9]*\)".*/\1/p' | head -1)"
fonts="$(printf '%s' "$dom" | sed -n 's/.*data-fonts="\([a-z]*\)".*/\1/p' | head -1)"
error="$(printf '%s' "$dom" | sed -n 's/.*data-error="\([^"]*\)".*/\1/p' | head -1)"
[ -z "$error" ] || { echo "page refused to render: $error" >&2; exit 1; }
[ -n "$height" ] || { echo "page never set body[data-height]" >&2; exit 1; }
[ "$fonts" = "true" ] || { echo "Geist or Geist Mono did not load" >&2; exit 1; }

"$chrome" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files \
  --user-data-dir="$profile" \
  --window-size="$width,$height" --force-device-scale-factor="$scale" \
  --screenshot="$out" "file://$page$query" >/dev/null 2>&1
echo "$out $((width * scale))x$((height * scale))"
