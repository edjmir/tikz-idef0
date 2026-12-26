#!/usr/bin/env texlua
--[[
  Is the PDF file with memoize the same as without it? Or, with -x, with the
  TikZ library external? Development tool, not part of the CTAN
  distribution. Run it from the root of the repository:

      texlua bench/identity.lua [options] [file.tex ...]

  -e ENG   engine (default pdflatex)
  -d DPI   resolution of the comparison (default 600: a pixel is 0.04 mm)
  -x       the library external instead of memoize, in its usual mode: each
           picture that is not a diagram is made by another run of the
           engine, which needs -shell-escape. Only this tool uses it; the
           package never does.

  Without files, the galleries of examples/. Each document is compiled from
  scratch, with and without memoize, until its .aux file does not change (and
  memoize has nothing new to cut out); then the pages are drawn with
  pdftoppm and compared, and so are the messages of the package and what it
  writes to the .aux file, except the room around a staircase (\idefz@extent),
  which can differ by a value without effect. The exit code is 1 if something differs.

  memoize puts a diagram in the page as a separate PDF file, with its
  position rounded, so the smoothed edge of a line can have another shade
  of grey. This is not a difference: a pixel is only counted if its value is
  not between those of the pixel and its neighbours in the other page. The
  same holds for the pictures that external makes.

  One page is expected to differ: page 9 of the rules gallery, section 18,
  two pictures that are not diagrams and print their warnings. With memoize,
  the package cannot know the exact line of their arrows, so the warnings
  say "near line N, the end of its picture" instead of "on line N". With -x,
  the boxes of the first picture are hidden in the command \CROSSING, so the
  package does not see them and external makes that picture, which loses its
  warning (limits stated in the manual). The page is accepted if it is the
  only one that differs and, with -x, that is the only picture that external
  makes there; any other difference still fails.
]]
local engine, dpi, files, external = "pdflatex", 600, {}, false
local maxruns = 8
local i = 1
while arg[i] do
  local a = arg[i]
  if a == "-e" then i = i + 1; engine = arg[i]
  elseif a == "-d" then i = i + 1; dpi = tonumber(arg[i])
  elseif a == "-x" then external = true
  elseif a:sub(1, 1) == "-" then
    io.stderr:write("unknown option " .. a .. "\n"); os.exit(2)
  else files[#files + 1] = a end
  i = i + 1
end
if not (dpi and engine and engine:match("^%w+$")) then
  io.stderr:write("bad option\n"); os.exit(2)
end
if #files == 0 then
  for _, g in ipairs { "command", "box", "arrow", "sheet", "rules" } do
    files[#files + 1] = "examples/" .. g .. "-gallery.tex"
  end
end

local dir = "build/identity"
local function read(name)
  local f = io.open(name, "rb"); if not f then return "" end
  local t = f:read("*a"); f:close(); return t
end
local function write(name, text)
  local f = assert(io.open(name, "wb")); f:write(text); f:close()
end
local function sh(cmd) return os.execute(cmd .. " > /dev/null 2>&1") end

-- compiles until nothing changes; returns the number of runs, or nil
local function settle(where, escape)
  local last
  for run = 1, maxruns do
    sh(("cd %s && %s %s-interaction=nonstopmode doc.tex")
      :format(where, engine, escape and "-shell-escape " or ""))
    local now = read(where .. "/doc.aux")
    local new = read(where .. "/doc.mmz"):find("\\mmzNewExtern", 1, true)
    if now == last and not new then return run end
    last = now
  end
end
-- the messages of the package, without the breaks of the lines
local function messages(where)
  local t = read(where .. "/doc.log"):gsub("\n%(tikz%-idef0%) *", " ")
  local r = {}
  for m in t:gmatch("\n(Package tikz%-idef0 Warning.-)\n\n") do
    r[#r + 1] = m:gsub("%s+", "")
  end
  for m in t:gmatch("\n(! [^\n]*)") do r[#r + 1] = m end
  return table.concat(r, "\n")
end
local function exported(where)
  local r = {}
  for l in read(where .. "/doc.aux"):gmatch("[^\n]+") do
    if l:find("\\idefz@", 1, true)
      and not l:find("\\idefz@extent", 1, true) then r[#r + 1] = l end
  end
  table.sort(r)
  return table.concat(r, "\n")
end
-- a page as a PGM file: width, height, and where its pixels begin
local function page(where, p)
  local out = where .. "/page"
  os.remove(out .. ".pgm")
  sh(("pdftoppm -gray -r %d -f %d -l %d -singlefile %s/doc.pdf %s")
    :format(dpi, p, p, where, out))
  local t = read(out .. ".pgm")
  local w, h, from = t:match("^P5%s+(%d+)%s+(%d+)%s+%d+%s()")
  return t, tonumber(w), tonumber(h), from
end
-- number of pixels of a that the surroundings in b do not explain
local slack = 8
local function unexplained(a, b, w, h, from)
  local n = 0
  for y = 0, h - 1 do
    local s = from + y * w
    if a:sub(s, s + w - 1) ~= b:sub(s, s + w - 1) then
      for x = 0, w - 1 do
        local v = a:byte(s + x)
        if v ~= b:byte(s + x) then
          local lo, hi = 255, 0
          for dy = math.max(y - 1, 0), math.min(y + 1, h - 1) do
            for dx = math.max(x - 1, 0), math.min(x + 1, w - 1) do
              local u = b:byte(from + dy * w + dx)
              if u < lo then lo = u end
              if u > hi then hi = u end
            end
          end
          if v < lo - slack or v > hi + slack then n = n + 1 end
        end
      end
    end
  end
  return n
end
local function pages(where)
  local n = read(where .. "/doc.log"):match("Output written on.-%((%d+) page")
  return tonumber(n or 0)
end

-- memoize or external -> document -> the pages expected to differ and, with
-- external, the pictures that it makes
local expected = {
  memoize = {
    ["examples/rules-gallery.tex"] = {
      pages = { [9] = true },
      why = "section 18, the warnings of two pictures say \"near line\"",
    },
  },
  external = {
    ["examples/rules-gallery.tex"] = {
      pictures = 1, pages = { [9] = true },
      why = "section 18, the picture in \\CROSSING is made by external",
    },
  },
}

assert(sh("l3build unpack"), "l3build unpack failed")
local bad = false
local function fail(text) bad = true; print("  DIFFERENT: " .. text) end
for k, f in ipairs(files) do
  local text = read(f)
  assert(text:find("\\usepackage[^\n]-{tikz%-idef0}"), "no package in " .. f)
  -- external does not work with the option tikz of standalone, with or
  -- without the package, and is not needed there
  local skip = external
    and text:find("\\documentclass%[[^]\n]-tikz[^]\n]-%]{standalone}")
  if skip then
    print(f .. ": skipped, the option tikz of standalone")
    goto next
  end
  local at = {}
  local other = external and "external" or "memoize"
  for _, kind in ipairs { "plain", other } do
    local d = ("%s/%d-%s"):format(dir, k, kind)
    at[kind] = d
    sh("rm -rf " .. d); sh("mkdir -p " .. d)
    sh(("cp build/unpacked/tikz-idef0.sty %s/"):format(d))
    local t = text
    -- in one line: the same line numbers
    if kind == "memoize" then
      t = "\\RequirePackage{memoize}" .. t
    elseif kind == "external" then
      t = t:gsub("(\\usepackage[^\n]-{tikz%-idef0})", function (p)
        return p .. "\\usetikzlibrary{external}\\tikzset{external/system "
          .. "call={" .. engine .. " \\tikzexternalcheckshellescape "
          .. "-halt-on-error -interaction=batchmode -jobname \"\\image\" "
          .. "\"\\texsource\"}}\\tikzexternalize[prefix=ext-]"
      end, 1)
    end
    write(d .. "/doc.tex", t)
  end
  local r1, r2 = settle(at.plain), settle(at[other], external)
  local n1, n2 = pages(at.plain), pages(at[other])
  local used
  if external then
    used = 0
    local list = io.popen("ls " .. at.external)
    for name in list:lines() do
      if name:match("^ext%-.*%.pdf$") then used = used + 1 end
    end
    list:close()
  else
    _, used = read(at.memoize .. "/doc.mmz"):gsub("\\mmzUsedCCMemo", "")
  end
  print(("%s: %d pages; stable in run %s, with %s in run %s; %d pictures %s")
    :format(f, n1, r1 or "-", other, r2 or "-", used,
      external and "made by external" or "from the cache"))
  local known = expected[other][f]
  if external and used ~= (known and known.pictures or 0) then
    fail(used .. " pictures made by external, "
      .. (known and known.pictures or 0) .. " expected")
    known = nil
  end
  if not (r1 and r2) then fail("not stable after " .. maxruns .. " runs") end
  if n1 == 0 or n1 ~= n2 then fail(n1 .. " and " .. n2 .. " pages") end
  if messages(at.plain) ~= messages(at[other]) then fail("messages") end
  if exported(at.plain) ~= exported(at[other]) then fail(".aux files") end
  for p = 1, math.min(n1, n2) do
    local a, w, h, from = page(at.plain, p)
    local b, w2, h2, from2 = page(at[other], p)
    if not w or w ~= w2 or h ~= h2 or from ~= from2 then
      fail("size of page " .. p)
    elseif a ~= b then
      local n = unexplained(a, b, w, h, from) + unexplained(b, a, w, h, from)
      if n > 0 and known and known.pages[p] then
        print(("  expected: page %d, %d pixels (%s)"):format(p, n, known.why))
      elseif n > 0 then fail(("page %d, %d pixels"):format(p, n)) end
    end
  end
  ::next::
end
print(bad and "NOT the same"
  or ("the same with and without " .. (external and "external" or "memoize")))
os.exit(bad and 1 or 0)
