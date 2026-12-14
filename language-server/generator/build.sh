#!/bin/bash
set -e
cd "$(dirname "$0")/.."
SRC=.src; mkdir -p "$SRC"
clone() { if [ -d "$SRC/$2" ]; then git -C "$SRC/$2" pull -q; else git clone -q --depth 1 -c core.autocrlf=false "https://github.com/$1/$2" "$SRC/$2"; fi; }
clone Bilal2453 luvit-meta
clone Bilal2453 discordia-interactions
clone Bilal2453 discordia-components
clone Bilal2453 discordia-modals
rm -rf library/luvit-meta
cp -r "$SRC/luvit-meta/library" library/luvit-meta && cp "$SRC/luvit-meta/LICENSE" library/luvit-meta/
for e in interactions components modals; do
  python3 generator/gen_ext.py "$SRC/discordia-$e" "library/extensions/discordia_$e.lua" library/luvit-meta
done
printf '\n---@class discordia\n---@field Component Component\n---@field Components Components\n---@field Button Button\n---@field SelectMenu SelectMenu\n' >> library/extensions/discordia_components.lua
printf '\n---@class discordia\n---@field Modal Modal\n---@field TextInput TextInput\n' >> library/extensions/discordia_modals.lua
python3 test/run.py
echo "Fertig. Handgeschrieben (nicht überschrieben): discordia_brilliant.lua, discordia_missing.lua, discordia_slash.lua, sqlite3.lua, events.lua, module_*.lua"
