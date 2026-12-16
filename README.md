# tikz-idef0 — IDEF0 function diagrams with TikZ

Version 0.1 (2026-12-16) — **early development release; not usable yet.**

`tikz-idef0` is a LaTeX package, based on PGF/TikZ, for drawing IDEF0
function models that follow IEEE Std 1320.1-1998. Its goal is to make drawing
a correct diagram easy and drawing an incorrect one hard: besides drawing
boxes and arrows, the package will check the rules of the standard and warn
when a diagram breaks them.

This package is not affiliated with, nor endorsed by, the IEEE or NIST.

## Requirements

- LaTeX kernel 2022-06-01 or later.
- PGF/TikZ.
- pdfLaTeX, LuaLaTeX or XeLaTeX.

## Installation

The package will be distributed through CTAN and the major TeX
distributions. To install it from the sources, run

    l3build install

or run `tex tikz-idef0.ins` and copy `tikz-idef0.sty` to a folder where
TeX can find it. The manual is built with `l3build doc`.

## Usage

    \usepackage{tikz-idef0}

The user interface is not defined yet.

## License

This work may be distributed and/or modified under the conditions of the
LaTeX Project Public License, version 1.3c or (at your option) any later
version. See the file `LICENSE`.

This work has the LPPL maintenance status `maintained`.

## Maintainer

Eduardo Jiménez M. <eduardo.jimenez.mir@proton.me>

## Repository and bug tracker

Not public yet.
