-- config-memoize.lua -- tests with the package memoize
--
-- Copyright (C) 2026 Eduardo Jiménez M. <eduardo.jimenez.mir@proton.me>
-- LPPL 1.3c or later; see build.lua.
--
-- The cache needs several runs of each test; the result is the log of the
-- last one.
-- l3build runs XeTeX without making a PDF file, and memoize needs it: these
-- tests leave XeTeX out.
testfiledir  = "testfiles-memoize"
checkengines = {"pdftex", "luatex"}
testsuppdir  = "testfiles/support"
checkruns    = 5
