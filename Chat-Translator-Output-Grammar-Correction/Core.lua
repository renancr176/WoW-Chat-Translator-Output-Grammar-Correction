-- Chat-Translator-Output-Grammar-Correction - Core.lua
-- Liga o corretor ao Chat-Translator SEM alterar nenhum arquivo dele: envolve ChatTranslator.Engine.Translate
-- (todos os módulos do Chat-Translator chamam a tradução por esse campo) e corrige o texto que sai em inglês.
--
-- Vale para qualquer idioma -> inglês: o que você digita (se o seu idioma não é o inglês) e as linhas de
-- outros jogadores traduzidas para inglês. As estatísticas que o Chat-Translator usa para decidir se mostra
-- uma tradução (palavras conhecidas etc.) não mudam.
--
-- O .toc tem OptionalDeps do Chat-Translator-Spelling-Correction-PT-BR: com ele instalado este addon carrega
-- depois, envolve por fora e corrige o texto final (depois da correção ortográfica).
local ADDON, ns = ...
local CT = ChatTranslator
if not (CT and CT.Engine and CT.Engine.Translate) then return end
if CT.Engine.GrammarENInstalled then return end
CT.Engine.GrammarENInstalled = true

local Engine, Fix = CT.Engine, ns.Fix
local gsub, lower, match = string.gsub, string.lower, string.match

local GetLocale = rawget(_G, "GetLocale")
local PT = GetLocale and (GetLocale() == "ptBR" or GetLocale() == "ptPT")
local function L(pt, en) return PT and pt or en end

local DEFAULTS = { enabled = true }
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

function Engine.Translate(text, fromLang, toLang)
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
    cache, cacheSize = {}, 0
    Print(L("corretor ", "grammar fix ") .. onOff(db.enabled))
  elseif cmd == "teste" or cmd == "test" then
    if rest == "" then Print(L("use: /ctgram teste <frase em inglês>", "usage: /ctgram test <English sentence>")) return end
    local fixed, applied = Fix.Apply(rest)
    Print(L("antes: ", "before: ") .. rest)
    Print(L("depois: ", "after: ") .. fixed)
    if #applied > 0 then Print(L("regras: ", "rules: ") .. table.concat(applied, ", ")) end
  else
    Print(L("corretor de gramática do inglês ", "English grammar fix ") .. onOff(db.enabled))
    Print("/ctgram on | off")
    Print(L("/ctgram teste <frase em inglês> - mostra a correção", "/ctgram test <English sentence> - shows the fix"))
  end
end

if rawget(_G, "SlashCmdList") then
  SLASH_CTGRAMMAR1 = "/ctgram"
  SlashCmdList.CTGRAMMAR = Slash
end
ns.Slash = Slash
