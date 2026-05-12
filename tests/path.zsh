#!/usr/bin/env zsh

set -euo pipefail

source "${0:A:h}/test-helper.zsh"

local tmpdir expected_path rendered_path

tmpdir=$(mktemp -d)
trap 'rm -rf -- "$tmpdir"' EXIT

mkdir -p -- "$tmpdir/one%two/three"
cd -- "$tmpdir/one%two/three"

typeset -gA prompt_pure_colors=(path blue path:separator 242)
prompt_pure_set_prompt_path

expected_path="$tmpdir/one%%two/three"
expected_path=${expected_path//\//%F{$prompt_pure_colors[path:separator]}/%F{$prompt_pure_colors[path]}}
rendered_path=$(print -P -- "%F{$prompt_pure_colors[path]}${prompt_pure_prompt_path}%f")
setopt localoptions extendedglob
rendered_path=${rendered_path//$'\e'\[[0-9\;]##[[:alpha:]]/}

assert_equal "$expected_path" "$prompt_pure_prompt_path" 'path separators are highlighted and percent signs are escaped'
assert_equal "$tmpdir/one%two/three" "$rendered_path" 'highlighted path renders to the original path text'
