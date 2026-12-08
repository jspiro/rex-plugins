#!/bin/sh
# Install or remove a plugin from this repo into Rex.
#
#   ./install.sh <plugin>                  show what would change (dry run)
#   ./install.sh <plugin> --no-dry-run     link the plugin and load it from init.lua
#   ./install.sh <plugin> --uninstall [--no-dry-run]
#
# Installing links ~/.config/rex/plugins/<plugin> to this checkout, so
# `git pull` updates it, and adds a marked block to init.lua that loads it.
set -eu

usage() {
  sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
}

repo=$(cd "$(dirname "$0")" && pwd)
plugin=""
action=install
dry=1
for arg in "$@"; do
  case $arg in
    --no-dry-run) dry=0 ;;
    --dry-run) dry=1 ;;
    --uninstall) action=uninstall ;;
    -h | --help) usage ;;
    -*) echo "unknown option: $arg" >&2; usage ;;
    *) plugin=$arg ;;
  esac
done
[ -n "$plugin" ] || usage
[ -f "$repo/plugins/$plugin/init.lua" ] || { echo "no plugin named $plugin in $repo/plugins" >&2; exit 1; }

config=${REX_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/rex/init.lua}
link=$(dirname "$config")/plugins/$plugin
begin="-- >>> rex-plugins: $plugin >>>"
end="-- <<< rex-plugins: $plugin <<<"

# Prints init.lua without this plugin's block.
without_block() {
  [ -f "$config" ] || return 0
  awk -v b="$begin" -v e="$end" '$0 == b { skip = 1 } !skip { print } $0 == e { skip = 0 }' "$config"
}

block() {
  printf '%s\n' "$begin" \
    "-- Managed by $repo/install.sh; run it with --uninstall to remove." \
    "dofile(\"$link/init.lua\").setup{}" \
    "$end"
}

new_config() {
  without_block
  [ "$action" = uninstall ] || block
}

show() {
  echo "Plugin link: $link -> $repo/plugins/$plugin ($action)"
  echo "Config: $config"
  new_config | diff -u "$config" - || true
}

apply() {
  tmp=$(mktemp)
  new_config > "$tmp"
  mkdir -p "$(dirname "$config")"
  cat "$tmp" > "$config"
  rm -f "$tmp"
  if [ "$action" = install ]; then
    mkdir -p "$(dirname "$link")"
    ln -sfn "$repo/plugins/$plugin" "$link"
  elif [ -L "$link" ]; then
    rm "$link"
  fi
  if command -v rex > /dev/null 2>&1; then rex config reload; fi
}

show
if [ "$dry" -eq 1 ]; then
  echo
  echo "Dry run: nothing changed. Run again with --no-dry-run to apply."
else
  apply
  echo "Done."
fi
