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

-- Upload to CTAN: `uploadconfig` is prepared in Phase 9. Never run
-- `l3build upload` without the maintainer's explicit confirmation.
