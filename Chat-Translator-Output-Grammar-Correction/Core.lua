-- Chat-Translator-Output-Grammar-Correction - Core.lua
-- Liga o corretor ao Chat-Translator SEM alterar nenhum arquivo dele: envolve ChatTranslator.Engine.Translate
-- (todos os módulos do Chat-Translator chamam a tradução por esse campo) e corrige o texto que sai em inglês.
--
-- Vale para qualquer idioma -> inglês: o que você digita (se o seu idioma não é o inglês) e as linhas de
-- outros jogadores traduzidas para inglês. As estatísticas que o Chat-Translator usa para decidir se mostra
-- uma tradução (palavras conhecidas etc.) não mudam.
--
-- No sentido contrário (inglês -> qualquer idioma) corrige a ORTOGRAFIA do inglês que outro jogador digitou,
-- antes de traduzir: "can you hlep me with this qeust?" -> "can you help me with this quest?" (Spell.lua).
-- Aí as estatísticas mudam de propósito: a linha passa a ter mais palavras conhecidas.
--
-- O .toc tem OptionalDeps dos corretores PT-BR e ES: com eles instalados este addon carrega depois, envolve por
-- fora e corrige o texto final (depois da correção ortográfica deles).
local ADDON, ns = ...
local CT = ChatTranslator
if not (CT and CT.Engine and CT.Engine.Translate) then return end
if CT.Engine.GrammarENInstalled then return end
CT.Engine.GrammarENInstalled = true

local Engine, Fix, Spell = CT.Engine, ns.Fix, ns.Spell
local gsub, lower, match = string.gsub, string.lower, string.match

local GetLocale = rawget(_G, "GetLocale")
local PT = GetLocale and (GetLocale() == "ptBR" or GetLocale() == "ptPT")
local function L(pt, en) return PT and pt or en end
local LOCALE_LANG = { ptBR = "pt", ptPT = "pt", esES = "es", esMX = "es", deDE = "de", frFR = "fr", itIT = "it",
  ruRU = "ru", koKR = "ko", zhCN = "zhCN", zhTW = "zhTW", plPL = "pl" }

local DEFAULTS = { enabled = true, spell = true }
local function DB()
  if type(ChatTranslatorGrammarDB) ~= "table" then ChatTranslatorGrammarDB = {} end
  local db = ChatTranslatorGrammarDB
  for k, v in pairs(DEFAULTS) do if db[k] == nil then db[k] = v end end
  return db
end
ns.DB = DB

local function Print(msg)
  local frame = rawget(_G, "DEFAULT_CHAT_FRAME")
  local text = "|cff33ccffGrammar:|r " .. msg
  if frame and frame.AddMessage then frame:AddMessage(text) else print(text) end
end

---------------------------------------------------------------------------------------------------
-- O envoltório
---------------------------------------------------------------------------------------------------
local origTranslate = Engine.Translate
ns.OrigTranslate = origTranslate

local cache, cacheSize = {}, 0
local spellCache, spellCacheSize = {}, 0

-- palavra do próprio idioma do pacote ("obrigado" no meio de uma linha em inglês): não é erro de inglês
local function ownWordOf(D, lang)
  local Utf8 = CT.Utf8
  return function(w)
    local n = (Utf8 and Utf8.Normalize) and Utf8.Normalize(w, lang) or w
    return (D.slang and (D.slang[n] or D.slang[w])) or (D.lemmas and D.lemmas[n]) or (D.forms and D.forms[n]) or false
  end
end

-- inglês -> outro idioma: corrige a ortografia do inglês e traduz de novo
local function spellThenTranslate(text, toLang)
  local out, stats = origTranslate(text, "en", toLang)
  local db = DB()
  if not (db.enabled and db.spell) or type(stats) ~= "table" or type(stats.unknownList) ~= "table"
    or #stats.unknownList == 0 or not (CT.Data and CT.Data.Get) then
    return out, stats
  end
  local ok, fixed, fixes = pcall(function()
    local key = toLang .. "\1" .. text
    local c = spellCache[key]
    if c then return c[1], c[2] end
    local D = CT.Data.Get(toLang)
    if type(D) ~= "table" then return text, {} end
    local f, list = Spell.Fix(text, D, stats.unknownList, Engine.EN_IRREGULAR, ownWordOf(D, toLang))
    if spellCacheSize > 2000 then spellCache, spellCacheSize = {}, 0 end
    spellCache[key] = { f, list }
    spellCacheSize = spellCacheSize + 1
    return f, list
  end)
  if not ok then
    db.spell = false
    ns.lastError = tostring(fixed)
    Print(L("erro, correção ortográfica desligada nesta sessão: ", "error, spelling fix turned off for this session: ") .. ns.lastError)
    return out, stats
  end
  if fixed == text then return out, stats end
  local out2, stats2 = origTranslate(fixed, "en", toLang)
  if type(stats2) == "table" then
    stats2.spellEN = fixes
    stats2.beforeSpellEN = text
  end
  return out2, stats2
end

function Engine.Translate(text, fromLang, toLang)
  if fromLang == "en" and toLang ~= "en" and type(text) == "string" and text ~= "" then
    return spellThenTranslate(text, toLang)
  end
  local out, stats = origTranslate(text, fromLang, toLang)
  if toLang ~= "en" or fromLang == "en" or type(out) ~= "string" or out == "" or out == text then
    return out, stats
  end
  local db = DB()
  if not db.enabled then return out, stats end
  local ok, fixed, applied = pcall(function()
    local c = cache[out]
    if c then return c[1], c[2] end
    local f, a = Fix.Apply(out)
    if cacheSize > 2000 then cache, cacheSize = {}, 0 end
    cache[out] = { f, a }
    cacheSize = cacheSize + 1
    return f, a
  end)
  if not ok then
    -- um erro aqui nunca pode quebrar o chat: desliga nesta sessão e devolve a tradução como veio
    db.enabled = false
    ns.lastError = tostring(fixed)
    Print(L("erro, corretor desligado nesta sessão: ", "error, turned off for this session: ") .. ns.lastError)
    return out, stats
  end
  if type(stats) == "table" then
    stats.grammar = applied
    stats.beforeGrammar = out
  end
  return fixed, stats
end

---------------------------------------------------------------------------------------------------
-- Comando /ctgram
---------------------------------------------------------------------------------------------------
local function onOff(v)
  return v and ("|cff00ff00" .. L("ligado", "on") .. "|r") or ("|cffff4444" .. L("desligado", "off") .. "|r")
end

local function Slash(msg)
  msg = gsub(msg or "", "^%s+", "")
  local cmd, rest = match(msg, "^(%S*)%s*(.-)$")
  cmd = lower(cmd or "")
  local db = DB()
  if cmd == "on" or cmd == "off" then
    db.enabled = (cmd == "on")
    cache, cacheSize, spellCache, spellCacheSize = {}, 0, {}, 0
    Print(L("corretor ", "grammar fix ") .. onOff(db.enabled))
  elseif cmd == "ortografia" or cmd == "spell" then
    db.spell = not db.spell
    spellCache, spellCacheSize = {}, 0
    Print(L("ortografia do inglês recebido ", "spelling fix of received English ") .. onOff(db.spell))
  elseif cmd == "teste" or cmd == "test" then
    if rest == "" then Print(L("use: /ctgram teste <frase em inglês>", "usage: /ctgram test <English sentence>")) return end
    local fixed, applied = Fix.Apply(rest)
    Print(L("antes: ", "before: ") .. rest)
    Print(L("depois: ", "after: ") .. fixed)
    if #applied > 0 then Print(L("regras: ", "rules: ") .. table.concat(applied, ", ")) end
    -- ortografia, com o pacote do idioma do cliente
    local lang = LOCALE_LANG[GetLocale and GetLocale() or ""]
    local D = lang and CT.Data and CT.Data.Get and CT.Data.Get(lang)
    if type(D) == "table" then
      local out, st = Engine.Translate(rest, "en", lang)
      if st and st.spellEN then
        local f = {}
        for _, x in ipairs(st.spellEN) do f[#f + 1] = x[1] .. " -> " .. x[2] end
        Print(L("ortografia: ", "spelling: ") .. table.concat(f, ", "))
      end
      Print(lang .. ": " .. tostring(out))
    end
  else
    Print(L("corretor de gramática do inglês ", "English grammar fix ") .. onOff(db.enabled)
      .. L(", ortografia do inglês recebido ", ", spelling fix of received English ") .. onOff(db.spell))
    Print("/ctgram on | off")
    Print(L("/ctgram ortografia - liga/desliga a correção ortográfica do inglês que você recebe",
      "/ctgram spell - spelling fix of the English you receive on/off"))
    Print(L("/ctgram teste <frase em inglês> - mostra a correção", "/ctgram test <English sentence> - shows the fix"))
  end
end

if rawget(_G, "SlashCmdList") then
  SLASH_CTGRAMMAR1 = "/ctgram"
  SlashCmdList.CTGRAMMAR = Slash
end
ns.Slash = Slash
