-- config-memoize.lua -- tests with the package memoize
--
-- Copyright (C) 2026 Eduardo Jiménez M. <eduardo.jimenez.mir@proton.me>
-- LPPL 1.3c or later; see build.lua.
--
-- The cache needs several runs of each test; the result is the log of the
-- last one.
-- memoize needs a PDF file, and l3build runs every engine whose name has
-- "xetex" in it without one: XeLaTeX runs here as the engine "xepdf", with
-- its results in the files .xepdf.tlg.
testfiledir  = "testfiles-memoize"
checkengines = {"pdftex", "luatex", "xepdf"}
specialformats = specialformats or {}
specialformats.latex = specialformats.latex or {}
specialformats.latex.xepdf = {binary = "xetex", format = "xelatex"}
testsuppdir  = "testfiles/support"
checkruns    = 8
