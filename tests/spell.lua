-- Medição do corretor ortográfico do inglês (Spell.lua), fora do jogo.
-- Rodar: python tests/runlua.py tests/spell.lua <pasta do ChatTranslator> . [idioma] [seed] [iguais]
--   idioma: pacote de destino (pt, es, de, fr...; padrão pt); seed: semente dos erros aleatórios (padrão 42)
--
-- 1. Estresse: palavras inglesas comuns no chat (as que aparecem 2+ vezes nas frases em inglês do pacote) com um
--    erro aleatório (letra trocada com a vizinha do teclado, letra a mais, letra a menos, duas letras trocadas
--    de lugar). Conta quantas voltam para a palavra certa, quantas viram OUTRA palavra (o pior caso) e quantas
--    ficam como foram digitadas. Erros que formam outra palavra válida ("form" por "from") ficam de fora:
--    o corretor só olha palavras que o dicionário não conhece.
-- 3. Frases: com "frases" no lugar da seed, traduz para o idioma todo o inglês das frases dos pacotes (inglês
--    correto, escrito por gente) e lista cada palavra que o corretor mudou. Correções da lista Typos.FIX
--    ("dont" -> "don't") são esperadas; as outras são suspeitas.
-- 2. Falsos positivos: palavras inglesas CORRETAS que este pacote não conhece (tiradas do vocabulário dos
--    outros pacotes). O ideal é ficarem como estão: virar outra palavra estraga a frase.
local ctRoot, projRoot, lang = arg[1], arg[2], arg[3] or "pt"
local phrases = arg[4] == "frases"
local seed = tonumber(arg[4] or "42") or 42
local ADDON = "Chat-Translator-Output-Grammar-Correction"

local function run(path, ...) local f = assert(loadfile(path)); return f(...) end
local ns = {}
for _, file in ipairs({ "Core/Namespace.lua", "Locales/Locale.lua", "Core/Utf8.lua", "Core/Script.lua", "Core/Engine.lua" }) do
  run(ctRoot .. "/ChatTranslator/" .. file, "ChatTranslator", ns)
end
ChatTranslator.Print = function() end
local packs = {}
for d in io.popen('ls "' .. ctRoot .. '"'):lines() do if d:find("^ChatTranslator_") then packs[#packs + 1] = d end end
table.sort(packs)
for _, pk in ipairs(packs) do
  local fh = io.open(ctRoot .. "/" .. pk .. "/" .. pk .. ".toc")
  for line in fh:read("*a"):gmatch("[^\r\n]+") do
    if not line:find("^#") and line:find("%.lua%s*$") then run(ctRoot .. "/" .. pk .. "/" .. line:gsub("\\", "/"):gsub("%s+$", ""), pk, {}) end
  end
  fh:close()
end
local mine = {}
for line in io.open(projRoot .. "/" .. ADDON .. "/" .. ADDON .. ".toc"):read("*a"):gmatch("[^\r\n]+") do
  if not line:find("^#") and line:find("%.lua%s*$") then run(projRoot .. "/" .. ADDON .. "/" .. line:gsub("\\", "/"):gsub("%s+$", ""), ADDON, mine) end
end
local Spell, Typos = mine.Spell, mine.Typos
local D = ChatTranslator.Data.Get(lang)
assert(D, "pacote não carregado: " .. lang)
-- Spell.Fix passa EN_IRREGULAR; aqui chamamos CorrectWord direto, então passamos por uma linha de mentira
Spell.Fix("x", D, { "x" }, ChatTranslator.Engine.EN_IRREGULAR)

if phrases then
  local english, seen = {}, {}
  for _, l in ipairs({ "pt", "es", "de", "fr", "it", "pl", "ru", "ko", "zhCN", "zhTW" }) do
    local ok, O = pcall(ChatTranslator.Data.Get, l)
    if ok and type(O) == "table" then
      for _, v in pairs(O.phrases or {}) do if type(v) == "string" and v:find(" ") and not seen[v] then seen[v] = true; english[#english + 1] = v end end
      for k in pairs(O.enPhrases or {}) do if k:find(" ") and not seen[k] then seen[k] = true; english[#english + 1] = k end end
    end
  end
  table.sort(english)
  local T, lines, fromList, other = ChatTranslator.Engine.Translate, 0, 0, {}
  for _, s in ipairs(english) do
    local _, st = T(s, "en", lang)
    if st and st.spellEN then
      lines = lines + 1
      for _, f in ipairs(st.spellEN) do
        if f[3] == "lista" then fromList = fromList + 1; if arg[5] == "lista" then other[#other + 1] = "[lista] " .. f[1] .. ">" .. f[2] .. "  (" .. s .. ")" end else other[#other + 1] = f[1] .. ">" .. f[2] .. "  (" .. s .. ")" end
      end
    end
  end
  print(string.format("== frases (%s): %d frases em inglês correto, %d mudaram; %d correções da lista, %d outras:",
    lang, #english, lines, fromList, #other))
  for _, o in ipairs(other) do print("  " .. o) end
  return
end

-- 1. Estresse
local count = {}
for k in pairs(D.enPhrases or {}) do for w in k:gmatch("%a+") do count[w] = (count[w] or 0) + 1 end end
local words = {}
for w, n in pairs(count) do
  if n >= 2 and #w >= 4 and Spell.Known(D, w) then words[#words + 1] = w end
end
table.sort(words)
math.randomseed(seed)
local ALPHA = "abcdefghijklmnopqrstuvwxyz"
local function typo(w)
  local n = #w
  local kind = math.random(4)
  local i = math.random(n)
  local ch = w:sub(i, i)
  if kind == 1 then                                    -- vizinha no teclado
    local near = Typos.NEAR[ch] or ALPHA
    local j = math.random(#near)
    return w:sub(1, i - 1) .. near:sub(j, j) .. w:sub(i + 1)
  elseif kind == 2 then                                -- letra a mais (repete ou vizinha)
    local near = (Typos.NEAR[ch] or "") .. ch
    local j = math.random(#near)
    return w:sub(1, i) .. near:sub(j, j) .. w:sub(i + 1)
  elseif kind == 3 then                                -- letra a menos
    return w:sub(1, i - 1) .. w:sub(i + 1)
  else                                                 -- duas trocadas de lugar
    if i == n then i = n - 1 end
    return w:sub(1, i - 1) .. w:sub(i + 1, i + 1) .. w:sub(i, i) .. w:sub(i + 2)
  end
end
local right, wrong, same, tries = 0, 0, 0, 0
local bad, kept = {}, {}
for _ = 1, 2000 do
  local w = words[math.random(#words)]
  local t = typo(w)
  if t ~= w and not Spell.Known(D, t) then
    tries = tries + 1
    local fix = Spell.CorrectWord(D, t)
    if fix == w then right = right + 1
    elseif fix then wrong = wrong + 1; if #bad < 15 then bad[#bad + 1] = t .. ">" .. fix .. " (era " .. w .. ")" end
    else same = same + 1; if #kept < 40 then kept[#kept + 1] = t .. " (era " .. w .. ")" end end
  end
end
local t0 = os.clock()
for _ = 1, 200 do Spell.CorrectWord(D, "qeusting") end
local msWord = (os.clock() - t0) * 1000 / 200
print(string.format("== estresse (%s, seed %d): %d palavras com erro   (%.2f ms por palavra desconhecida)", lang, seed, tries, msWord))
print(string.format("corrigiu certo:     %5d  (%d%%)", right, math.floor(right * 100 / tries + 0.5)))
print(string.format("corrigiu errado:    %5d  (%d%%)", wrong, math.floor(wrong * 100 / tries + 0.5)))
print(string.format("deixou como estava: %5d  (%d%%)", same, math.floor(same * 100 / tries + 0.5)))
print("exemplos de correção errada:")
for _, b in ipairs(bad) do print("  " .. b) end
if arg[5] == "iguais" then print("exemplos que ficaram como estavam:\n  " .. table.concat(kept, ", ")) end

-- 2. Falsos positivos
local other = {}
for _, l in ipairs({ "pt", "es", "de", "fr", "it", "pl", "ru", "ko", "zhCN", "zhTW" }) do
  local ok, O = pcall(ChatTranslator.Data.Get, l)
  if ok and type(O) == "table" and O ~= D then
    for w in pairs(O.enRu or {}) do
      if type(w) == "string" and w:find("^%l+$") and #w >= 4 and not Spell.Known(D, w) then other[w] = true end
    end
  end
end
local list = {}
for w in pairs(other) do list[#list + 1] = w end
table.sort(list)
local changed, shown = 0, {}
for _, w in ipairs(list) do
  local fix = Spell.CorrectWord(D, w)
  if fix and fix ~= w then
    changed = changed + 1
    if #shown < 25 then shown[#shown + 1] = w .. ">" .. fix end
  end
end
print(string.format("\n== falsos positivos (%s): %d palavras inglesas corretas que o pacote não conhece, %d mudariam (%d%%)",
  lang, #list, changed, math.floor(changed * 100 / math.max(1, #list) + 0.5)))
print("  " .. table.concat(shown, ", "))
