#!/usr/bin/env texlua
-- Copyright (C) 2026 Eduardo Jiménez M. <eduardo.jimenez.mir@proton.me>
-- LPPL 1.3c or later; see tikz-idef0.dtx for the full license statement.
--[[
  texlua bench/windows.lua

  Writes build/windows.zip: a small project to try the package on Windows
  with TeX Live and MiKTeX (documents, beamer, standalone and memoize with
  its two kinds of extraction). The instructions, in Spanish, are in
  bench/windows/LEEME.txt; the zip writes there its date and git commit.
  Development tool, not part of the CTAN package.
]]
local function sh(c) assert(os.execute(c), "failed: " .. c) end
local out = "build/windows"
sh("rm -rf " .. out .. " " .. out .. ".zip && mkdir -p " .. out)
sh("cp bench/windows/* tikz-idef0.dtx tikz-idef0.ins " .. out)
sh("cd " .. out .. " && tex -interaction=batchmode tikz-idef0.ins > /dev/null"
  .. " && rm -f tikz-idef0.dtx tikz-idef0.ins tikz-idef0.log")
dofile("bench/zipstamp.lua")(out .. "/LEEME.txt")
-- Windows: CRLF line ends in the instructions
sh("sed -i 's/$/\\r/' " .. out .. "/LEEME.txt")
sh("cd build && zip -qr windows.zip windows")
print("written: build/windows.zip")
