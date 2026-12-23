#!/usr/bin/env texlua
--[[
  Are the warnings quoted by the tutorial of the manual the real ones?
  Development tool, not part of the CTAN distribution.

      texlua bench/tutorial.lua

  It takes from tikz-idef0.dtx the file bakery.tex that the tutorial
  shows with line numbers, compiles it with pdfLaTeX until it settles, and
  compares the warnings of the package in its log with the ones that the
  tutorial quotes (the ideflog boxes of the section), in the same order and
  letter by letter. The exit code is 1 if they differ.

  `l3build check` runs it first (checkinit_hook in build.lua), so a change
  in the text of a message, or in a line of the example, makes the check
  fail until the tutorial is corrected.
]]

local function read(name)
  local f = assert(io.open(name, "rb")); local t = f:read("*a"); f:close()
  return t
end
local function write(name, text)
  local f = assert(io.open(name, "wb")); f:write(text); f:close()
end

-- the lines of a block of the .dtx, without the "% " at their start
local function strip(block)
  local out = {}
  for line in (block .. "\n"):gmatch("(.-)\n") do
    out[#out + 1] = line:gsub("^%% ?", "")
  end
  return out
end

-- dir: an empty folder for the compilation; sty: the folder of the
-- unpacked tikz-idef0.sty. Returns 0 if the warnings agree.
local function tutorial(dir, sty)
  local dtx = read("tikz-idef0.dtx")
  local start = dtx:find("\\section{Tutorial", 1, true)
  local stop = dtx:find("\n%% \\section{", start + 1)
  local section = dtx:sub(start, stop)
  local listing = section:match(
    "\\begin{idefcode}%[numbers=left[^\n]*\n(.-)\n%% \\end{idefcode}")
  assert(listing, "the tutorial has no listing with line numbers")
  local quoted = {}
  for block in section:gmatch(
      "\\begin{ideflog}\n(.-)\n%% \\end{ideflog}") do
    local cur = {}
    for _, line in ipairs(strip(block)) do
      if line == "" then
        if #cur > 0 then quoted[#quoted + 1] = table.concat(cur, "\n") end
        cur = {}
      else
        cur[#cur + 1] = line
      end
    end
    if #cur > 0 then quoted[#quoted + 1] = table.concat(cur, "\n") end
  end

  os.execute(("rm -rf %s && mkdir -p %s"):format(dir, dir))
  os.execute(("cp %s/tikz-idef0.sty %s/"):format(sty, dir))
  write(dir .. "/bakery.tex", table.concat(strip(listing), "\n") .. "\n")
  local log
  for _ = 1, 5 do
    os.execute(("cd %s && pdflatex -interaction=nonstopmode bakery.tex"
      .. " > /dev/null 2>&1"):format(dir))
    log = read(dir .. "/bakery.log")
    if not log:find("Rerun", 1, true) then break end
  end

  local real, cur = {}, nil
  for line in log:gmatch("([^\n]*)\n") do
    if line:find("^Package tikz%-idef0 Warning:") then
      cur = { line }
    elseif cur and line == "" then
      real[#real + 1] = table.concat(cur, "\n"); cur = nil
    elseif cur then
      cur[#cur + 1] = line
    end
  end

  local ok = #real == #quoted
  for i = 1, math.max(#real, #quoted) do
    if real[i] ~= quoted[i] then
      ok = false
      print(("Tutorial, warning %d:\n-- quoted by the manual:\n%s\n"
        .. "-- in the log of bakery.tex:\n%s\n"):format(
        i, quoted[i] or "(none)", real[i] or "(none)"))
    end
  end
  if ok then
    print(("Tutorial: the %d warnings quoted are the real ones."):format(
      #real))
    return 0
  end
  print("Tutorial: correct the warnings quoted in the tutorial of "
    .. "tikz-idef0.dtx (see " .. dir .. ").")
  return 1
end

if arg and arg[0] and arg[0]:find("tutorial%.lua$") then
  assert(os.execute("l3build unpack > /dev/null 2>&1"),
    "l3build unpack failed")
  os.exit(tutorial("build/tutorial", "build/unpacked"))
end
return tutorial
