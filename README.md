# tikz-idef0 — IDEF0 function diagrams with TikZ

Version 0.9 (2026-12-28). First release on CTAN; the interface may still
change before version 1.0.

`tikz-idef0` is a LaTeX package, based on PGF/TikZ, for drawing IDEF0
function models that follow IEEE Std 1320.1-1998. Its goal is to make drawing
a correct diagram easy and drawing an incorrect one hard: besides drawing
boxes and arrows, the package checks the rules of the standard and warns
when a diagram breaks them.

This package is not affiliated with, nor endorsed by, the IEEE or NIST.

Developed with AI assistance (Claude Code); design decisions, review against
IEEE 1320.1 and FIPS 183, and testing by the maintainer.

## Requirements

- LaTeX kernel 2023-11-01 or later (TeX Live 2023 with its last updates, or newer).
- PGF/TikZ 3.1.10 or later.
- pdfLaTeX, LuaLaTeX or XeLaTeX.

## Installation

The package will be distributed through CTAN and the major TeX
distributions. To install it from the sources, run

    l3build install

or run `tex tikz-idef0.ins` and copy `tikz-idef0.sty` to a folder where
TeX can find it. The manuals are built with `l3build doc`:
`tikz-idef0.pdf` for users and `tikz-idef0-code.pdf` with the documented
implementation.

## Usage

    \usepackage{tikz-idef0}

    \begin{idef0diagram}[number=A1]
      \idefbox{mix}{Mix Dough}
      \idefbox{bake}{Bake Loaves}
      \idefarrow{I1}{mix.I1}{Flour}
      \idefarrow{C1}{mix.C1}{Recipe}
      \idefarrow{C2}{bake.C1}{Oven Schedule}
      \idefarrow{mix.O1}{bake.I1}{Dough}
      \idefarrow{bake.O1}{O1}{Loaves}
    \end{idef0diagram}

The boxes are placed and numbered by the package, and it finds the path of
every arrow. Run LaTeX twice.

## Documentation

- `tikz-idef0.pdf`, the manual: a short introduction to IDEF0, a tutorial,
  the commands and keys in tables, what the package checks and how to read
  its warnings, the rules of the standard with what the package does for
  each, known limitations and a gallery.
- `tikz-idef0-code.pdf`: the same manual with the documented
  implementation.

The package follows IEEE Std 1320.1-1998; the manual names the section of
each rule, but does not reproduce the standard. Readers who need its text
should obtain it from the IEEE.

## License

Copyright (C) 2026 Eduardo Jiménez M.

This work may be distributed and/or modified under the conditions of the
LaTeX Project Public License, version 1.3c or (at your option) any later
version. See the file `LICENSE`.

This work has the LPPL maintenance status `maintained`.

## Maintainer

Eduardo Jiménez M. <eduardo.jimenez.mir@proton.me>

## Repository and bug tracker

Repository: <https://github.com/edjmir/tikz-idef0>

Bug reports and suggestions: <https://github.com/edjmir/tikz-idef0/issues>
