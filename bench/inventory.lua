#!/usr/bin/env texlua
--[[
  What the package offers to its users, and whether the manual mentions it.
  Development tool, not part of the CTAN distribution. Run it from the root
  of the repository:

      texlua bench/inventory.lua [-c]

  It lists the keys (global, of a diagram, sheet, box, arrow, note, label
  texts, and of the package options), the TikZ styles idef0 ..., the
  commands and environments, the keys of the commands themselves and the
  messages. The keys and styles come from the package as loaded: LuaLaTeX
  loads it and lists every pgfkeys macro under /idef0/ and /tikz/idef0
  (tex.hashtokens), so no key is missed however it was defined. The rest is
  read from tikz-idef0.dtx.

  A name counts as documented if it appears in the part for users of the
  manual (between \begin{documentation} and \end{documentation}) the way a
  key or a command is written there. The messages are sorted by rule: those
  of a rule (with the identifiers in their text or in the call of
  \@@_report) and the other ones, for the table "Other messages".

  The report goes to build/inventory/inventory.md. With -c the exit code is
  1 if a public name is not documented.
]]
local check = arg[1] == "-c"
local dir = "build/inventory"

local function read(name)
  local f = assert(io.open(name, "rb")); local t = f:read("*a"); f:close()
  return t
end
local function write(name, text)
  local f = assert(io.open(name, "wb")); f:write(text); f:close()
end
local function sh(cmd) return os.execute(cmd .. " > /dev/null 2>&1") end

-- Names that are public by their form but only used by the package itself:
-- they need no documentation. Each one says why.
local internal = {
  ["idef0 arrow call"] = "the arrow of a call, drawn by the box",
  ["idef0 arrow check"] = "checks of an arrow, added by idef0 arrow",
  ["idef0 arrow decoration"] = "fallback of the path data (#12, A)",
  ["idef0 arrow gap path"] = "crossings=gap, added by idef0 arrow",
  ["idef0 arrow gaps"] = "crossings=gap, added by idef0 arrow",
  ["idef0 arrow lock"] = "keeps the line solid, added by idef0 arrow",
  ["idef0 box text color"] = "text colour of a box, added by idef0 box",
  ["idef0 call reference"] = "text of a call, drawn by the box",
  ["idef0 detail reference"] = "text of a detail reference",
  ["idef0 mark corners"] = "corners of a box, for the checks",
  ["route/tunnel too"] = "written by the key tunnel of an end",
}

-- The keys that the commands read themselves (not pgfkeys), with the
-- commands that take them. The script checks that each one is still read
-- in the code.
local command_keys = {
  { "at", "\\idefbox, \\idefarrow, notes and marks", "{ at }" },
  { "tikz", "\\idefbox, \\idefarrow, notes and marks", "{ tikz }" },
  { "direction", "\\idefarrow", "{ direction }" },
  { "name", "\\idefarrow", "{ name }" },
  { "length", "\\idefarrow", "{ length }" },
  { "squiggle to", "\\idefmodelnote, \\idefreadernote", "{ squiggle~to }" },
  { "tunnel", "an end of \\idefarrow", "{ tunnel }" },
}

-- 1. The keys and styles, from the package as loaded.
assert(sh("l3build unpack"), "l3build unpack failed")
sh("rm -rf " .. dir); sh("mkdir -p " .. dir)
sh(("cp build/unpacked/tikz-idef0.sty %s/"):format(dir))
write(dir .. "/inv.tex", [[
\documentclass{article}
\usepackage{tikz-idef0}
\begin{document}
\directlua{
  local out = io.open("keys.txt", "w")
  for _, n in ipairs(tex.hashtokens()) do
    if n:find("^pgfk@/idef0/") or n:find("^pgfk@/tikz/idef0") then
      out:write(n, "\string\n")
    end
  end
  out:close()
}
\end{document}
]])
assert(sh(("cd %s && lualatex -interaction=nonstopmode inv.tex"):format(dir)),
  "lualatex failed: see " .. dir .. "/inv.log")

local paths = {}
for line in io.lines(dir .. "/keys.txt") do
  local p = line:gsub("^pgfk@", ""):gsub("/%.@%a+$", "")
  paths[p] = true
end

local dtx = read("tikz-idef0.dtx")
local doc = dtx:match("\\begin{documentation}(.-)\\end{documentation}")
doc = doc:gsub("\n%% ?", "\n"):gsub("%s+", " ")
local code = {}
for block in dtx:gmatch("\\begin{macrocode}(.-)\\end{macrocode}") do
  code[#code + 1] = block
end
code = table.concat(code, "\n")

local function plain(s) return (s:gsub("%p", "%%%0")) end
-- written as a key or a name: after { [ , ( or a space, before } = , ] or
-- a space
local function documented(name)
  local n = plain(name)
  return doc:find("[{%[,(%s]" .. n .. "[}=,%]%s]") ~= nil
end

local keys = {}     -- name -> { scopes = {...}, values = {...} }
local styles = {}
local function add(name, scope)
  keys[name] = keys[name] or { scopes = {}, values = {} }
  keys[name].scopes[scope] = true
end
local scopes = { "diagram", "sheet", "box", "route", "note", "labels" }
for p in pairs(paths) do
  local parent = p:match("^(.*)/[^/]+$")
  if p:find("/%.unknown") then
    -- the handler of unknown keys or values
  elseif parent and paths[parent] and parent ~= "/idef0" then
    -- a value of a choice
    local k = parent:match("^/idef0/(.*)$") or parent
    keys[k] = keys[k] or { scopes = {}, values = {} }
    keys[k].values[#keys[k].values + 1] = p:match("[^/]+$")
  elseif p:find("^/tikz/") then
    if p ~= "/tikz/idef0" then styles[p:gsub("^/tikz/", "")] = true end
  else
    local s, k = p:match("^/idef0/(%a+)/(.+)$")
    local found = false
    for _, sc in ipairs(scopes) do
      if s == sc then found = true end
    end
    if found then
      if s == "labels" then add("labels/" .. k, "global")
      elseif s == "diagram" and paths["/idef0/" .. k] then
        add(k, "diagram")
      else add(k, s) end
    else
      add(p:gsub("^/idef0/", ""), "global")
    end
  end
end
-- the values of a choice whose parent sits in a scope
for name, k in pairs(keys) do
  if next(k.scopes) == nil then
    local s, n = name:match("^(%a+)/(.+)$")
    if s and keys[n] then
      for _, v in ipairs(k.values) do
        keys[n].values[#keys[n].values + 1] = v
      end
      keys[name] = nil
    end
  end
end
-- the options of the package
local opts = dtx:match("\\keys_define:nn { tikz%-idef0 }%s*(%b{})")
for o in opts:gmatch("([%a%-]+) %.bool_set") do
  add(o, "package option")
end

-- the anchors <side><k> at: one entry
for name in pairs(keys) do
  if name:match("^[ICOM]%d at$") then keys[name] = nil end
end
add("<side><k> at", "box")

local function sorted(t)
  local r = {}
  for k in pairs(t) do r[#r + 1] = k end
  table.sort(r, function(a, b) return a:lower() < b:lower() end)
  return r
end

local missing = {}
local out = { "# Inventory of tikz-idef0\n",
  "Generated by `texlua bench/inventory.lua`. *doc*: the name appears in "
  .. "the part for users of the manual.\n" }

local function row(name, where, isdoc, note)
  out[#out + 1] = ("| `%s` | %s | %s | %s |"):format(
    name, where, isdoc and "yes" or "**no**", note or "")
end

out[#out + 1] = "\n## Keys\n"
out[#out + 1] = "| key | where | doc | values or note |"
out[#out + 1] = "|---|---|---|---|"
local nkeys, nint = 0, 0
for _, name in ipairs(sorted(keys)) do
  local k = keys[name]
  local where = table.concat(sorted(k.scopes), ", ")
  local short = name:gsub("^labels/", "")
  local isdoc
  if name == "<side><k> at" then
    isdoc = documented("C1 at") or documented("I1 at")
      or documented("O1 at") or documented("M1 at")
  else
    isdoc = documented(name) or documented(short)
  end
  local reason = internal[name] or internal["route/" .. name]
  if reason then
    nint = nint + 1
    row(name, where, isdoc, "internal: " .. reason)
  else
    nkeys = nkeys + 1
    table.sort(k.values)
    row(name, where, isdoc, table.concat(k.values, ", "))
    if not isdoc then missing[#missing + 1] = "key " .. name end
  end
end

out[#out + 1] = "\n## Keys read by the commands\n"
out[#out + 1] = "| key | where | doc | note |"
out[#out + 1] = "|---|---|---|---|"
for _, c in ipairs(command_keys) do
  local isdoc = documented(c[1])
  local note = code:find(c[3], 1, true) and "" or "**not found in the code**"
  row(c[1], c[2], isdoc, note)
  if not isdoc then missing[#missing + 1] = "command key " .. c[1] end
end

out[#out + 1] = "\n## TikZ styles\n"
out[#out + 1] = "| style | where | doc | note |"
out[#out + 1] = "|---|---|---|---|"
local nstyles = 0
for _, s in ipairs(sorted(styles)) do
  local isdoc = documented(s)
  if internal[s] then
    nint = nint + 1
    row(s, "TikZ", isdoc, "internal: " .. internal[s])
  else
    nstyles = nstyles + 1
    row(s, "TikZ", isdoc, "")
    if not isdoc then missing[#missing + 1] = "style " .. s end
  end
end

out[#out + 1] = "\n## Commands and environments\n"
out[#out + 1] = "| name | kind | doc | note |"
out[#out + 1] = "|---|---|---|---|"
local ncmds = 0
for c in code:gmatch("\\NewDocumentCommand%s*\\(%a+)") do
  ncmds = ncmds + 1
  local isdoc = doc:find("\\" .. c .. "%A") ~= nil
  row("\\" .. c, "command", isdoc, "")
  if not isdoc then missing[#missing + 1] = "command \\" .. c end
end
for e in code:gmatch("\\NewDocumentEnvironment%s*{%s*([%w%-]+)%s*}") do
  ncmds = ncmds + 1
  local isdoc = doc:find("{" .. plain(e) .. "}") ~= nil
  row(e, "environment", isdoc, "")
  if not isdoc then missing[#missing + 1] = "environment " .. e end
end

-- 2. The messages: their kind and their rules.
local msgs, order = {}, {}
for name, text in dtx:gmatch(
    "\\msg_new:nnnn? { tikz%-idef0 }%s*{ ([%w%-]+) }%s*(%b{})") do
  msgs[name] = { text = text, kinds = {}, rules = {} }
  order[#order + 1] = name
  for r in text:gmatch("R%d%d%d") do msgs[name].rules[r] = true end
end
for kind, name in code:gmatch(
    "\\msg_(%a+):n%a* { tikz%-idef0 }%s*{ ([%w%-]+) }") do
  if msgs[name] and kind ~= "new" then msgs[name].kinds[kind] = true end
end
for class, rules, name in code:gmatch(
    "\\@@_report:n%a+%s*(%b{})%s*(%b{})%s*{ ([%w%-]+) }") do
  local m = msgs[name]
  if m then
    m.kinds["report " .. class:gsub("[{}%s]", "")] = true
    for r in rules:gmatch("R%d%d%d") do m.rules[r] = true end
  end
end
-- messages reported through a helper that gets the rule as an argument
local helper_rules = {
  ["tunnel-no-note"] = { "R081", "R082" },
}
for name, rules in pairs(helper_rules) do
  for _, r in ipairs(rules) do msgs[name].rules[r] = true end
  msgs[name].kinds["report O"] = true
end
-- a message passed to a helper: it is named in the code, kind unknown
for _, name in ipairs(order) do
  if next(msgs[name].kinds) == nil then
    local n = 0
    for _ in code:gmatch("{ " .. plain(name) .. " }") do n = n + 1 end
    msgs[name].kinds[n > 0 and "through a helper" or "**unused**"] = true
  end
end

local function first(text)
  local t = text:sub(2, -2):gsub("%s+", " "):gsub("^ ", "")
  t = t:gsub("\\@@_where:%s*", ""):gsub("~", " ")
  if #t > 90 then t = t:sub(1, 87) .. "..." end
  return t:gsub("|", "\\|")
end
local nrule, nother, nlog = 0, 0, 0
local rule_rows, other_rows, log_rows = {}, {}, {}
for _, name in ipairs(order) do
  local m = msgs[name]
  local kinds = table.concat(sorted(m.kinds), ", ")
  local rules = table.concat(sorted(m.rules), ", ")
  local line = ("| `%s` | %s | %s | %s |"):format(
    name, kinds, rules, first(m.text))
  local logonly = true
  for k in pairs(m.kinds) do
    if k ~= "info" and k ~= "note" and k ~= "log" then logonly = false end
  end
  if rules ~= "" then
    nrule = nrule + 1; rule_rows[#rule_rows + 1] = line
  elseif logonly then
    nlog = nlog + 1; log_rows[#log_rows + 1] = line
  else
    nother = nother + 1; other_rows[#other_rows + 1] = line
  end
end
local head = { "| message | kind | rules | text |", "|---|---|---|---|" }
out[#out + 1] = "\n## Messages of a rule\n"
for _, l in ipairs(head) do out[#out + 1] = l end
for _, l in ipairs(rule_rows) do out[#out + 1] = l end
out[#out + 1] = "\n## Other messages (warnings and errors)\n"
for _, l in ipairs(head) do out[#out + 1] = l end
for _, l in ipairs(other_rows) do out[#out + 1] = l end
out[#out + 1] = "\n## Messages only in the log\n"
for _, l in ipairs(head) do out[#out + 1] = l end
for _, l in ipairs(log_rows) do out[#out + 1] = l end

write(dir .. "/inventory.md", table.concat(out, "\n") .. "\n")

print(("keys: %d public, %d internal; command keys: %d; styles: %d; "
  .. "commands and environments: %d"):format(
  nkeys, nint, #command_keys, nstyles, ncmds))
print(("messages: %d of a rule, %d other, %d only in the log"):format(
  nrule, nother, nlog))
print(("not documented: %d"):format(#missing))
for _, m in ipairs(missing) do print("  " .. m) end
print("report: " .. dir .. "/inventory.md")
if check and #missing > 0 then os.exit(1) end
