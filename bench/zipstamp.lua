-- Copyright (C) 2026 Eduardo Jiménez M. <eduardo.jimenez.mir@proton.me>
-- LPPL 1.3c or later; see tikz-idef0.dtx for the full license statement.
--[[
  dofile("bench/zipstamp.lua")(path)

  Used by bench/windows.lua and bench/bench.lua -o. Writes into the
  instructions at path (a LEEME.txt), under its title, the date and the git
  commit of the package in the zip, and says if the tracked files had
  changes not yet committed. Development tool, not part of the CTAN package.
]]
local function run(c)
  local p = assert(io.popen(c))
  local s = p:read("a"); p:close()
  return (s:gsub("%s+$", ""))
end
return function(path)
  local commit = run("git rev-parse --short HEAD")
  local dirty = run("git status --porcelain --untracked-files=no") ~= ""
  local line = ("Zip generado el %s con el commit %s%s."):format(
    os.date("%Y-%m-%d %H:%M"), commit,
    dirty and " (con cambios sin commit)" or "")
  local f = assert(io.open(path))
  local s = f:read("a"); f:close()
  -- after the title and its underline
  local n
  s, n = s:gsub("^([^\n]*\n=+\n)", "%1" .. line:gsub("%%", "%%%%") .. "\n", 1)
  assert(n == 1, "no title in " .. path)
  f = assert(io.open(path, "w")); f:write(s); f:close()
end
