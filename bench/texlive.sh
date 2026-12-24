#!/bin/sh
# Copyright (C) 2026 Eduardo Jiménez M. <eduardo.jimenez.mir@proton.me>
# LPPL 1.3c or later; see tikz-idef0.dtx for the full license statement.
#
# Runs a command in the TeX Live image that the CI uses (Forgejo Actions,
# .forgejo/workflows/check.yml), with the repository mounted at /work, so
# that the tests give here what they give there:
#
#   bench/texlive.sh l3build check -q
#   bench/texlive.sh l3build save -e luatex compat-babel
#   bench/texlive.sh                     (a shell in the container)
#
# Needs Podman. The files are written with the user's own owner
# (--userns=keep-id). The caches of the fonts are kept in a volume, so
# that LuaLaTeX does not build them every time. IMAGE chooses another
# image, e.g. IMAGE=docker.io/texlive/texlive:TL2025-historic.

image=${IMAGE:-docker.io/texlive/texlive:latest}
repo=$(cd "$(dirname "$0")/.." && pwd)
[ $# -eq 0 ] && set -- bash
[ -t 0 ] && tty=-it || tty=-i
exec podman run --rm $tty \
  --userns=keep-id \
  --security-opt label=disable \
  -v "$repo":/work -w /work \
  -v tikz-idef0-texlive-home:/home/tex:U \
  -e HOME=/home/tex \
  "$image" "$@"
