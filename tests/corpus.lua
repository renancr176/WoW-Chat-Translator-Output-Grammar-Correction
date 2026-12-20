-- Falsos positivos: roda o corretor em todo o inglês dos dicionários do Chat-Translator (frases e glosas em inglês
-- dos 10 pacotes). Esse inglês já está certo; cada linha que muda é listada para revisão.
-- Rodar: python tests/runlua.py tests/corpus.lua <pasta do ChatTranslator-0.9.5> <pasta deste projeto>
local ctRoot, projRoot = arg[1], arg[2]
local ADDON = "Chat-Translator-Output-Grammar-Correction"
local function run(path, ...) local f = assert(loadfile(path)); return f(...) end
local ns = {}
for _, file in ipairs({ "Core/Namespace.lua", "Locales/Locale.lua", "Core/Utf8.lua", "Core/Script.lua", "Core/Engine.lua" }) do
  run(ctRoot .. "/ChatTranslator/" .. file, "ChatTranslator", ns)
end
ChatTranslator.Print = print
local mine = {}
run(projRoot .. "/" .. ADDON .. "/Data/Words.lua", ADDON, mine)
run(projRoot .. "/" .. ADDON .. "/Fix.lua", ADDON, mine)

local seen, lines = {}, {}
local function add(s)
  if type(s) == "string" and s:find("%a") and s:find(" ") and not seen[s] then seen[s] = true; lines[#lines + 1] = s end
end
for _, code in ipairs({ "ptBR", "esES", "deDE", "frFR", "itIT", "plPL", "ruRU", "koKR", "zhCN", "zhTW" }) do
  local pack = "ChatTranslator_" .. code
  local toc = io.open(ctRoot .. "/" .. pack .. "/" .. pack .. ".toc")
  if toc then
    for line in toc:read("*a"):gmatch("[^\r\n]+") do
      if not line:find("^#") and line:find("%.lua%s*$") then
        pcall(run, ctRoot .. "/" .. pack .. "/" .. line:gsub("\\", "/"):gsub("%s+$", ""), pack, {})
      end
    end
    local lang = code:sub(1, 2)
    local ok, D = pcall(ChatTranslator.Data.Get, lang)
    if ok and type(D) == "table" then
      for k, v in pairs(D.enPhrases or {}) do add(k) end
      for k, v in pairs(D.phrases or {}) do add(v) end
      for k, v in pairs(D.slang or {}) do add(v) end
    end
  end
end
table.sort(lines)
local changed = 0
local byRule = {}
for _, s in ipairs(lines) do
  local out, applied = mine.Fix.Apply(s)
  if out ~= s then
    changed = changed + 1
    for _, r in ipairs(applied) do byRule[r] = (byRule[r] or 0) + 1 end
    print(string.format("%-50s -> %-50s [%s]", s, out, table.concat(applied, ",")))
  end
end
print(string.format("\n%d linhas em inglês, %d mudaram (%.2f%%)", #lines, changed, changed * 100 / #lines))
for r, n in pairs(byRule) do print("  " .. r .. ": " .. n) end
