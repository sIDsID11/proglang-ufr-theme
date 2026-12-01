#!/usr/bin/env sh
set -eu

cd "$(dirname "$0")/.."
nvim --headless --clean --cmd "set rtp+=$PWD" -l scripts/generate-gnome.lua "${1:-$PWD/gnome}"
