-- build.lua -- l3build configuration for tikz-idef0
--
-- Copyright (C) 2026 Eduardo Jiménez M. <eduardo.jimenez.mir@proton.me>
--
-- This work may be distributed and/or modified under the conditions of
-- the LaTeX Project Public License (LPPL), either version 1.3c of this
-- license or (at your option) any later version.
-- This work has the LPPL maintenance status `maintained'.
-- The Current Maintainer of this work is Eduardo Jiménez M.

module = "tikz-idef0"

-- Files
sourcefiles  = {"*.dtx", "*.ins", "tikz-idef0-code.tex"}
installfiles = {"*.sty"}
-- Two manuals: tikz-idef0.pdf for users and tikz-idef0-code.pdf with the
-- implementation (see the driver in the .dtx).
typesetfiles = {"tikz-idef0.dtx", "tikz-idef0-code.tex"}
-- The table of contents, the index and the references settle in four runs.
typesetruns  = 4
-- Only these text files go to CTAN (the default "*.md" would add CLAUDE.md).
textfiles    = {"README.md", "LICENSE"}

-- Tests: every test runs on the three supported engines. When the log of
-- an engine differs, it gets its own .<engine>.tlg file.
checkengines = {"pdftex", "luatex", "xetex"}

-- The tests with memoize run several times: see config-memoize.lua.

-- Before the tests: the warnings that the tutorial of the manual quotes
-- must be those of its example, compiled now (bench/tutorial.lua). Only
-- for the main tests, not again for those with memoize.
function checkinit_hook()
  if testfiledir:find("memoize", 1, true) then return 0 end
  return dofile("bench/tutorial.lua")(testdir .. "/tutorial", unpackdir)
end
checkconfigs = {"build", "config-memoize"}

-- CTAN archive: flat folder only, no TDS zip inside (it would carry the
-- generated .sty).
packtdszip = false

-- Version and date: `l3build tag <version>` updates the .dtx and README.md.
tagfiles = {"*.dtx", "README.md"}

function update_tag(file, content, tagname, tagdate)
  local version = tagname:gsub("^v", "")
  if file:match("%.dtx$") then
    content = content:gsub(
      "(\\ProvidesExplPackage{tikz%-idef0})(%b{})(%b{})",
      "%1{" .. tagdate .. "}{" .. version .. "}")
    content = content:gsub(
      "(\\date{Released )%d%d%d%d%-%d%d%-%d%d(\\quad Version )[^}]*}",
      "%1" .. tagdate .. "%2" .. version .. "}")
  elseif file == "README.md" then
    content = content:gsub(
      "(Version )[%w%.%-]+( %()%d%d%d%d%-%d%d%-%d%d(%))",
      "%1" .. version .. "%2" .. tagdate .. "%3")
  end
  return content
end

-- Upload to CTAN with `l3build upload <version>`: it builds the CTAN zip
-- and sends it with these fields. Never run it without the maintainer's
-- explicit confirmation.
uploadconfig = {
  pkg         = "tikz-idef0",
  author      = "Eduardo Jiménez M.",
  uploader    = "Eduardo Jiménez M.",
  email       = "eduardo.jimenez.mir@proton.me",
  license     = "lppl1.3c",
  summary     = "IDEF0 function diagrams with TikZ that follow IEEE 1320.1",
  ctanPath    = "/graphics/pgf/contrib/tikz-idef0",
  repository  = "https://github.com/edjmir/tikz-idef0",
  bugtracker  = "https://github.com/edjmir/tikz-idef0/issues",
  topic       = {"pgf-tikz", "diagram-flow", "engineering"},
  update      = false,
  description = [[
The package draws IDEF0 function models (IEEE Std 1320.1-1998) with
PGF/TikZ. Boxes, arrows with rounded bends, forks and joins, tunnels,
labels, squiggles, ICOM codes, calls, notes and the diagram sheet are
drawn with a few commands. Besides drawing, the package checks the rules
of the standard that can be checked: within a diagram (number of boxes,
sides of the arrows, connections, labels) and between a parent box and
its child diagram. Each warning names its rule and the section of the
standard; with the option strict, broken rules are errors. It works with
pdfLaTeX, LuaLaTeX and XeLaTeX, with beamer and standalone, and keeps
its diagrams in the cache of memoize. The package is not affiliated
with, nor endorsed by, the IEEE or NIST.
]],
  announcement = [[
tikz-idef0 is a new package for drawing IDEF0 function models with
PGF/TikZ, following IEEE Std 1320.1-1998. Besides drawing boxes, arrows,
forks, joins, tunnels, notes and the diagram sheet, it checks the rules
of the standard and warns, naming the rule and its section, when a
diagram breaks one. The manual includes a tutorial and a table of the
rules. Version 0.9 is the first release; the interface may still change
before version 1.0.
]],
  note = [[
New package. The zip holds the .dtx, the .ins, the source of the second
manual (tikz-idef0-code.tex) and both PDF manuals; tikz-idef0.sty is
generated from the .dtx and is not included. The package contains no
text or figures of the IEEE standard; its rules are written in the
maintainer's own words with their section numbers.
Developed with AI assistance (Claude Code); design decisions, review
against IEEE 1320.1 and FIPS 183, and testing by the maintainer.
]],
}
