#!/usr/bin/env texlua
--[[
  Speed of tikz-idef0 against plain TikZ. Development tool, not part of the
  CTAN distribution. Run it from the root of the repository:

      texlua bench/bench.lua [options]

  -r REV   also measure the package of a git revision ("before")
  -n N     runs of each document that count (default 5); the best one is kept
  -e ENG   engine (default pdflatex)
  -q       quick: without the document of 30 sheets
  -o       only write build/overleaf.zip, a project with 20 typical sheets to
           try the package and memoize on Overleaf (see bench/overleaf/)

  The documents are compiled in turns, so that a change in the speed of the
  processor affects all of them alike. Compare the ratios, not the seconds.
  The time to load the packages is taken away. The models are our own.
]]
local dir = "build/bench"
local runs, engine, rev, quick = 5, "pdflatex", nil, false
local count, overleaf = 30, false
local i = 1
while arg[i] do
  local a = arg[i]
  if a == "-r" then i = i + 1; rev = arg[i]
  elseif a == "-n" then i = i + 1; runs = tonumber(arg[i])
  elseif a == "-e" then i = i + 1; engine = arg[i]
  elseif a == "-q" then quick = true
  elseif a == "-o" then overleaf, count = true, 20
  else io.stderr:write("unknown option " .. a .. "\n"); os.exit(2) end
  i = i + 1
end
-- revisions and engines go to a command line
for _, s in ipairs { engine, rev or "x" } do
  if not s:match("^[%w][%w%._/~^-]*$") then
    io.stderr:write("bad value " .. s .. "\n"); os.exit(2)
  end
end

local function write(name, text)
  local f = assert(io.open(name, "w")); f:write(text); f:close()
end
local function sh(cmd)
  local ok = os.execute(cmd)
  if ok ~= 0 and ok ~= true then error("failed: " .. cmd) end
end

-- the package, unpacked in a directory of its own
local function unpack_to(d, source)
  sh("mkdir -p " .. d)
  for _, f in ipairs { "tikz-idef0.dtx", "tikz-idef0.ins" } do
    if source then sh("git show " .. source .. ":" .. f .. " > " .. d .. "/" .. f)
    else sh("cp " .. f .. " " .. d .. "/" .. f) end
  end
  sh("cd " .. d .. " && rm -f tikz-idef0.sty && tex -interaction=batchmode "
    .. "tikz-idef0.ins > /dev/null")
end

-- the model: 30 diagrams of 6 boxes and 20 arrows, parent and child agree
local AB = { [0] = "Z", "A", "B", "C", "D", "E", "F" }
local function letters(d)
  if d == "A0" then return "Z" end
  return (d:sub(2):gsub("%d", function(c) return AB[tonumber(c)] end))
end
local ids, known = { "A0" }, {}
for a = 1, 6 do ids[#ids + 1] = "A" .. a end
for a = 1, 6 do for b = 1, 6 do
  if #ids < count then ids[#ids + 1] = "A" .. a .. b end
end end
for _, d in ipairs(ids) do known[d] = true end
local function labels(d)
  if d == "A0" then return "Flour", "Rules", "Staff", "Bread" end
  local parent = #d == 2 and "A0" or d:sub(1, -2)
  local k = tonumber(d:sub(-1))
  local i, c, m, o = labels(parent)
  local p = letters(parent)
  return k == 1 and i or "Part " .. p .. AB[k - 1], c, m,
    k == 6 and o or "Part " .. p .. AB[k]
end
local function boxname(d, k)
  return "Do " .. (d == "A0" and "" or letters(d)) .. AB[k]
end
local function sheet(d, keys)
  local i, c, m, o = labels(d)
  local r = { "\\begin{idef0sheet}[number=" .. d .. ", author=X, date=2026"
    .. keys .. "]" }
  local function add(s, ...) r[#r + 1] = s:format(...) end
  for k = 1, 6 do
    local child = (d == "A0" and "A" or d) .. k
    add("\\node [idef0 box={%s}] (b%d) {%s};", known[child] and "detailed" or "",
      k, boxname(d, k))
  end
  add("\\coordinate [idef0 fork=east] (cc) at ([shift={(-0.6,0.8)}]b1.north west);")
  add("\\coordinate [idef0 fork=east] (mm) at ([shift={(-1,-0.8)}]b6.south -| b1.west);")
  add("\\draw [idef0 arrow] (b1.I1) ++(-1.4,0) to [idef0 route={label=%s, icom=I1}] (b1.I1);", i)
  add("\\draw [idef0 arrow] (cc) ++(-0.8,0) to [idef0 route={label=%s, icom=C1}] (cc);", c)
  add("\\draw [idef0 arrow] (mm) ++(-0.8,0) to [idef0 route={label=%s, icom=M1}] (mm);", m)
  for k = 1, 6 do
    add("\\draw [idef0 arrow] (cc) to [idef0 route] (b%d.C1);", k)
    add("\\draw [idef0 arrow] (mm) to [idef0 route] (b%d.M1);", k)
  end
  for k = 1, 5 do
    add("\\draw [idef0 arrow] (b%d.O1) to [idef0 route={label=Part %s%s}] (b%d.I1);",
      k, letters(d), AB[k], k + 1)
  end
  add("\\draw [idef0 arrow] (b6.O1) to [idef0 route={label=%s, icom=O1}] ++(1.2,0);", o)
  add("\\end{idef0sheet}")
  return table.concat(r, "\n")
end
if overleaf then
  local r = {}
  for k, d in ipairs(ids) do
    r[#r + 1] = k > 1 and ("\\ifnum\\HOJAS<%d \\endinput\\fi"):format(k) or ""
    -- a longer last arrow: no warnings, so that Overleaf shows only its own
    r[#r + 1] = (sheet(d, ""):gsub("%+%+%(1%.2,0%)", "++(3,0)"))
  end
  local out = "build/overleaf"
  os.execute("rm -rf " .. out .. " " .. out .. ".zip && mkdir -p " .. out)
  local f = assert(io.open(out .. "/hojas.tex", "w"))
  f:write(table.concat(r, "\n"), "\n"); f:close()
  assert(os.execute("cp bench/overleaf/* " .. out))
  assert(os.execute("l3build unpack > /dev/null"))
  assert(os.execute("cp build/unpacked/tikz-idef0.sty " .. out))
  assert(os.execute("cd build && zip -qr overleaf.zip overleaf"))
  print("written: build/overleaf.zip"); os.exit(0)
end
local function plainsheet(d)
  local i, c, m, o = labels(d)
  local r = { "\\noindent\\begin{tikzpicture}[>=Stealth]",
    "\\draw (-2.5,2.5) rectangle (22.5,-14);",
    "\\draw (-2.5,1.6) -- (22.5,1.6) (-2.5,-13) -- (22.5,-13);",
    "\\foreach \\x in {1,5,9,13,17} \\draw (\\x,2.5) -- (\\x,1.6);" }
  local function add(s, ...) r[#r + 1] = s:format(...) end
  add("\\node at (0,-13.5) {%s}; \\node at (-1,2) {Used at:};", d)
  add("\\node at (3,2) {Author: X}; \\node at (7,2) {Date: 2026};")
  for k = 1, 6 do
    add("\\node [draw, minimum width=2.4cm, minimum height=1.2cm] (b%d) at (%.1f,%.1f) {%s};",
      k, (k - 1) * 3.6 + 1, -0.6 - (k - 1) * 1.8, boxname(d, k))
    add("\\node [anchor=south east, font=\\small] at (b%d.south east) {%d};", k, k)
  end
  add("\\draw [->] (b1.west) ++(-1.4,0) node [left] {I1} -- node [above] {%s} (b1.west);", i)
  add("\\draw (-1.5,1) node [left] {C1 %s} -- (-1,1);", c)
  add("\\draw (-1.5,-12) node [left] {M1 %s} -- (-1,-12);", m)
  for k = 1, 6 do
    add("\\draw [->, rounded corners] (-1,1) -| (b%d.north);", k)
    add("\\draw [->, rounded corners] (-1,-12) -| (b%d.south);", k)
  end
  for k = 1, 5 do
    add("\\draw [->, rounded corners] (b%d.east) -- ++(.5,0) |- node [pos=.25, right] {Part %s%s} (b%d.west);",
      k, letters(d), AB[k], k + 1)
  end
  add("\\draw [->] (b6.east) -- node [above] {%s} ++(1.2,0) node [right] {O1};", o)
  add("\\end{tikzpicture}\\clearpage")
  return table.concat(r, "\n")
end

-- one diagram of 9 boxes and 60 arrows
local dense = {}
do
  local function add(a, b, x, y) dense[#dense + 1] = { a, b, x, y } end
  for k = 1, 8 do add({ k, "output", 1 }, { k + 1, "input", 1 }) end
  for k = 1, 7 do add({ k, "output", 2 }, { k + 2, "control", 1 }) end
  for k = 1, 6 do add({ k, "output", 3 }, { k + 3, "mechanism", 1 }) end
  for k = 2, 9 do add({ k, "output", 1 }, { k - 1, "control", 2 }) end
  for k = 1, 9 do
    add(nil, { k, "control", 3 }, 0, 1)
    add(nil, { k, "mechanism", 3 }, 0, -1)
    add(nil, { k, "input", 3 }, -1, 0)
  end
  for k = 1, 4 do add({ k, "output", 3 }, nil, 1, 0) end
end
local function nine(keys)
  local r = { "\\begin{idef0diagram}[number=A1, gap x=5em, gap y=4em" .. keys .. "]" }
  local function add(s, ...) r[#r + 1] = s:format(...) end
  for k = 1, 9 do
    add("\\node [idef0 box={inputs=3, controls=3, outputs=3, mechanisms=3}] (b%d) {Do %s};",
      k, string.char(64 + k))
  end
  local function at(p)
    return ("b%d.%s%d"):format(p[1], p[2]:sub(1, 1):upper(), p[3])
  end
  for j, a in ipairs(dense) do
    local l = "L" .. string.char(65 + math.floor(j / 10), 65 + j % 10)
    if not a[1] then
      add("\\draw [idef0 arrow] (%s) ++(%d,%d) to [idef0 route={label=%s}] (%s);",
        at(a[2]), a[3], a[4], l, at(a[2]))
    elseif not a[2] then
      add("\\draw [idef0 arrow] (%s) to [idef0 route={label=%s}] ++(%d,%d);",
        at(a[1]), l, a[3], a[4])
    else
      add("\\draw [idef0 arrow] (%s) to [idef0 route={label=%s}] (%s);",
        at(a[1]), l, at(a[2]))
    end
  end
  add("\\end{idef0diagram}")
  return table.concat(r, "\n")
end
local function plainnine()
  local r = { "\\begin{tikzpicture}[>=Stealth]" }
  local function add(s, ...) r[#r + 1] = s:format(...) end
  for k = 1, 9 do
    add("\\node [draw, minimum width=2.4cm, minimum height=1.4cm] (b%d) at (%.1f,%.1f) {Do %s};",
      k, (k - 1) * 4, -(k - 1) * 2.8, string.char(64 + k))
    add("\\node [anchor=south east, font=\\small] at (b%d.south east) {%d};", k, k)
  end
  local side = { input = "west", control = "north", output = "east", mechanism = "south" }
  local function at(p)
    local d = (p[3] - 2) * 3
    return (p[2] == "input" or p[2] == "output")
      and ("[yshift=%dmm]b%d.%s"):format(-d, p[1], side[p[2]])
      or ("[xshift=%dmm]b%d.%s"):format(d, p[1], side[p[2]])
  end
  for j, a in ipairs(dense) do
    local l = "L" .. string.char(65 + math.floor(j / 10), 65 + j % 10)
    if not a[1] then
      add("\\draw [->] ($(%s)+(%d,%d)$) -- node [above] {%s} (%s);",
        at(a[2]), a[3], a[4], l, at(a[2]))
    elseif not a[2] then
      add("\\draw [->] (%s) -- node [above] {%s} ++(%d,%d);", at(a[1]), l, a[3], a[4])
    else
      add("\\draw [->, rounded corners] (%s) -- ++(.5,0) |- node [pos=.25, right] {%s} %s(%s);",
        at(a[1]), l, a[2][2] == "input" and "" or "($(" .. at(a[2]) .. ")+(0,"
          .. (a[2][2] == "control" and "" or "-") .. ".5)$) -- ", at(a[2]))
    end
  end
  add("\\end{tikzpicture}")
  return table.concat(r, "\n")
end

local function all(f, n, ...)
  local r = {}
  for k = 1, n do r[k] = f(ids[k], ...) end
  return table.concat(r, "\n")
end
local PRE = "\\documentclass{article}\n"
  .. "\\usepackage[a4paper,landscape,margin=15mm]{geometry}\n"
local PKG = PRE .. "\\usepackage{tikz-idef0}\n"
local TIKZ = PRE .. "\\usepackage{tikz}\\usetikzlibrary{calc,arrows.meta}\n"
-- a typical sheet is the mean of 6 sheets: one alone is too short to measure
local cases = {
  { "typical sheet", 6, all(sheet, 6, ""), all(sheet, 6, ", validate=false"), all(plainsheet, 6) },
  { "9 boxes, 60 arrows", 1, nine(""), nine(", validate=false"), plainnine() },
}
if not quick then
  cases[#cases + 1] = { "30 sheets", 1, all(sheet, 30, ""),
    all(sheet, 30, ", validate=false"), all(plainsheet, 30) }
end

-- versions before phase 6 have long names for the anchors
local LONG = { I = "input", C = "control", O = "output", M = "mechanism" }
local function for_old(body)
  return (body:gsub("(%(b%d)%.([ICOM])(%d%))", function(b, l, n)
    return b .. "." .. LONG[l] .. " " .. n
  end))
end

local jobs = {}
local function job(d, name, pre, body)
  sh("mkdir -p " .. d)
  write(d .. "/" .. name .. ".tex",
    pre .. "\\begin{document}\n" .. body .. "\n\\end{document}\n")
  local j = { dir = d, name = name }
  jobs[#jobs + 1] = j
  return j
end
local function compile(j)
  local t = os.gettimeofday()
  local ok = os.execute("cd " .. j.dir .. " && " .. engine
    .. " -interaction=nonstopmode " .. j.name .. " > /dev/null")
  t = os.gettimeofday() - t
  if ok ~= 0 and ok ~= true then error("errors in " .. j.dir .. "/" .. j.name) end
  return t
end

sh("rm -rf " .. dir)
unpack_to(dir .. "/new")
if rev then unpack_to(dir .. "/old", rev) end
local long = false
if rev then
  local f = assert(io.open(dir .. "/old/tikz-idef0.sty"))
  long = not f:read("a"):find("idefarrow", 1, true); f:close()
end
local base = { tikz = job(dir .. "/tikz", "load", TIKZ, "x"),
  new = job(dir .. "/new", "load", PKG, "x"),
  old = rev and job(dir .. "/old", "load", PKG, "x") }
for k, c in ipairs(cases) do
  c.jobs = { tikz = job(dir .. "/tikz", "c" .. k, TIKZ, c[5]) }
  for _, w in ipairs { "old", "new" } do
    if w == "new" or rev then
      local conv = w == "old" and long and for_old or function(b) return b end
      c.jobs[w] = job(dir .. "/" .. w, "c" .. k, PKG, conv(c[3]))
      c.jobs[w .. "x"] = job(dir .. "/" .. w, "x" .. k, PKG, conv(c[4]))
    end
  end
end
-- two runs settle the .aux files; then the runs that count, in turns
for _ = 1, 2 do for _, j in ipairs(jobs) do compile(j) end end
for _ = 1, runs do
  for _, j in ipairs(jobs) do j.best = math.min(j.best or math.huge, compile(j)) end
end

print(("%s, best of %d runs, without the time to load%s"):format(engine, runs,
  rev and "; before = " .. rev or ""))
print(("load: tikz %.2f s, tikz-idef0 %.2f s"):format(base.tikz.best, base.new.best))
print(("%-20s %-16s %9s %7s"):format("document", "", "seconds", "ratio"))
for _, c in ipairs(cases) do
  local t = (c.jobs.tikz.best - base.tikz.best) / c[2]
  print(("%-20s %-16s %9.3f %7.1f"):format(c[1], "plain TikZ", t, 1))
  for _, w in ipairs { { "old", "before" }, { "oldx", "before, no val." },
    { "new", "now" }, { "newx", "now, no val." } } do
    local j = c.jobs[w[1]]
    if j then
      local s = (j.best - base[w[1]:sub(1, 3)].best) / c[2]
      print(("%-20s %-16s %9.3f %7.1f"):format("", w[2], s, s / t))
    end
  end
end
