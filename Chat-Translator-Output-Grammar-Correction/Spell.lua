-- Chat-Translator-Output-Grammar-Correction - Spell.lua
-- Correção ortográfica do INGLÊS que outro jogador digitou, antes de traduzir para o seu idioma (en -> pt, es,
-- de, ...). Uma palavra com erro ("hlep", "qeust", "recieve") o dicionário não conhece e ela fica sem tradução.
--
-- Só olha as palavras que o Chat-Translator NÃO conseguiu traduzir (stats.unknownList) e só aceita como
-- correção uma palavra que o pacote do idioma de destino conhece (enRu, enSlang, com plural e -ed/-ing).
-- A frequência de cada palavra vem das frases em inglês do próprio pacote (enPhrases): no chat, "boss" é
-- muito mais comum que "box". Na dúvida (dois candidatos parecidos), a palavra fica como foi escrita.
--
-- Spell.Fix(text, D, unknown, names) -> texto corrigido, lista { {de, para, como}, ... }
local ADDON, ns = ...
local Typos, Fix = ns.Typos, ns.Fix
local Spell = {}
ns.Spell = Spell

local sub, find, lower, upper, gsub = string.sub, string.find, string.lower, string.upper, string.gsub

local EN_IRREGULAR                                  -- Engine.EN_IRREGULAR (Core.lua passa); pode ser nil

---------------------------------------------------------------------------------------------------
-- Vocabulário: o que o pacote de destino sabe traduzir
---------------------------------------------------------------------------------------------------
local function direct(D, w)
  return (D.enFunc and D.enFunc[w]) or D.enSlang[w] or D.enRu[w]
end

-- o pacote conhece a palavra, ou ela é plural / -ed / -ing de uma que ele conhece (as mesmas regras leves do motor)
local function known(D, w)
  if direct(D, w) then return true end
  local base = EN_IRREGULAR and EN_IRREGULAR[w]
  if base and direct(D, base) then return true end
  local n = #w
  if n < 4 then return false end
  local function k(c) return #c >= 3 and direct(D, c) ~= nil end
  if sub(w, -1) == "s" and (k(sub(w, 1, -2)) or (sub(w, -2) == "es" and k(sub(w, 1, -3)))) then return true end
  if sub(w, -3) == "ies" and k(sub(w, 1, -4) .. "y") then return true end
  if sub(w, -3) == "ied" and k(sub(w, 1, -4) .. "y") then return true end
  if sub(w, -2) == "ed" or sub(w, -3) == "ing" then
    local stem = sub(w, -2) == "ed" and sub(w, 1, -3) or sub(w, 1, -4)
    if k(stem) or k(stem .. "e") then return true end
    local l = sub(stem, -1)
    if #stem >= 4 and l == sub(stem, -2, -2) and k(sub(stem, 1, -2)) then return true end   -- stopped, running
  end
  return false
end
Spell.Known = known

-- peso de cada palavra: quantas vezes aparece nas frases em inglês do pacote (enPhrases), +1
local weights = setmetatable({}, { __mode = "k" })
local function weightTable(D)
  local t = weights[D]
  if t then return t end
  t = {}
  for k in pairs(D.enPhrases or {}) do
    for w in string.gmatch(k, "%a+") do t[w] = (t[w] or 0) + 1 end
  end
  weights[D] = t
  return t
end
local function weight(D, w)
  local n = (weightTable(D)[w] or 0) + 1
  if Typos.COMMON[w] then n = n + 30 end
  return n
end

---------------------------------------------------------------------------------------------------
-- Candidatos a uma edição de distância
---------------------------------------------------------------------------------------------------
local ALPHA = "abcdefghijklmnopqrstuvwxyz"
local VOWEL = { a = true, e = true, i = true, o = true, u = true }
-- Só os erros de digitação plausíveis contam, cada um com um fator (mais alto = mais provável):
--   duas letras trocadas de lugar ........................ "hlep" -> "help"         1.0
--   letra repetida a mais / letra dobrada que faltou ...... "helpp", "bos" -> "boss"  1.0
--   letra a mais vizinha (no teclado) da letra ao lado .... "heklp" -> "help"        0.9
--   letra que faltou no meio .............................. "invte" -> "invite"      0.9
--   letra trocada pela vizinha no teclado ................. "tsnk" -> "tank"         0.8
--   vogal trocada por outra vogal (só palavras frequentes)  "heel" -> "heal"          0.5
--   letra que faltou no fim ............................... "thanl" <- "than" + l?    0.6
-- Trocar por uma letra longe no teclado, ou sobrar uma letra que não tem nada a ver, quase nunca é erro de
-- digitação: é outra palavra ("abort" não é "about", "aboard" não é "board"), então não conta. Também não contam:
--   - mexer na última letra quando ela (ou a nova) é letra de sufixo, r s d n y: "believer" não é "believe" + r,
--     "barren" não é "barrens", "burner" não é "burned";
--   - vogal trocada em palavra curta: "bass" não é "boss";
--   - mexer na primeira letra de palavra curta (até 5 letras), a não ser para uma das mais comuns (COMMON):
--     "dale" não é "sale".
local F_SWAP, F_DOUBLE, F_EXTRA_NEAR, F_MISS, F_NEAR, F_VOWEL, F_END = 1.0, 1.0, 0.9, 0.9, 0.8, 0.5, 0.6
local MIN_WEIGHT = 2                                -- a correção precisa aparecer nas frases do chat (ou ser COMMON)
local SUFFIX_LETTER = { r = true, s = true, d = true, n = true, y = true }

local function near(a, b) return a ~= "" and b ~= "" and find(Typos.NEAR[a] or "", b, 1, true) ~= nil end

local function candidates(D, w)
  local best = {}                                   -- palavra -> melhor fator
  local function try(c, f, edge)
    -- mexeu na primeira letra: só para as palavras mais comuns, ou em palavra longa (pouca chance de ser outra)
    if edge and #w < 6 and not Typos.COMMON[c] then return end
    if c ~= w and (best[c] or 0) < f and known(D, c) then best[c] = f end
  end
  local n = #w
  local last = sub(w, n, n)
  for i = 1, n do                                   -- letra a mais
    local ch, prev, nxt = sub(w, i, i), sub(w, i - 1, i - 1), sub(w, i + 1, i + 1)
    local f
    if ch == prev or ch == nxt then f = F_DOUBLE
    elseif i == n then f = (not SUFFIX_LETTER[ch] and near(ch, prev)) and F_EXTRA_NEAR or nil
    elseif near(ch, prev) or near(ch, nxt) then f = F_EXTRA_NEAR end
    if f then try(sub(w, 1, i - 1) .. sub(w, i + 1), f, i == 1 and ch ~= nxt) end
  end
  for i = 1, n - 1 do                               -- duas letras trocadas de lugar
    try(sub(w, 1, i - 1) .. sub(w, i + 1, i + 1) .. sub(w, i, i) .. sub(w, i + 2), F_SWAP)
  end
  for i = 1, n do                                   -- letra trocada
    local ch = sub(w, i, i)
    for j = 1, #ALPHA do
      local c = sub(ALPHA, j, j)
      local f
      if near(ch, c) then f = F_NEAR elseif VOWEL[ch] and VOWEL[c] and n >= 6 then f = F_VOWEL end
      if i == n and SUFFIX_LETTER[ch] then f = nil end   -- "burner" pode ser certa; "scammex" não
      if f and c ~= ch then try(sub(w, 1, i - 1) .. c .. sub(w, i + 1), f, i == 1) end
    end
  end
  for i = 1, n + 1 do                               -- letra que faltou
    for j = 1, #ALPHA do
      local c = sub(ALPHA, j, j)
      local f
      if c == sub(w, i - 1, i - 1) or c == sub(w, i, i) then f = F_DOUBLE         -- dobrada: "bos" -> "boss"
      elseif i <= n then f = F_MISS
      elseif not SUFFIX_LETTER[c] then f = F_END end
      if f then try(sub(w, 1, i - 1) .. c .. sub(w, i), f, i == 1 and f ~= F_DOUBLE) end
    end
  end
  return best
end

-- "pleeease" -> "please", "nooo" -> "no" (o Lua não aceita quantificador em %1, então é feito à mão)
local function collapse(w, keep)
  local out, prev, run = {}, nil, 0
  for i = 1, #w do
    local c = sub(w, i, i)
    if c == prev then run = run + 1 else prev, run = c, 1 end
    if run <= keep then out[#out + 1] = c end
  end
  return table.concat(out)
end
local function squash(D, w)
  if not find(w, "(%a)%1%1") then return nil end
  local two = collapse(w, 2)
  if known(D, two) then return two end
  local one = collapse(w, 1)
  if known(D, one) then return one end
  return nil
end

local function isLaugh(w)
  for _, p in ipairs(Typos.LAUGH) do if find(w, p) then return true end end
  return false
end

-- palavra inglesa certa que o pacote pode não ter: Typos.VALID e todas as palavras das listas de Data/Words.lua
local protected
local function isProtected(w)
  if not protected then
    protected = {}
    for k in pairs(Typos.VALID) do protected[k] = true end
    for _, t in pairs(ns.Words or {}) do
      if type(t) == "table" then
        for k, v in pairs(t) do
          if type(k) == "string" and find(k, "^%l+$") then protected[k] = true end
          if type(v) == "string" and find(v, "^%l+$") then protected[v] = true end
        end
      end
    end
  end
  return protected[w] == true
end

-- melhor correção de uma palavra minúscula, ou nil
local function correctWord(D, w)
  local fix = Typos.FIX[w]
  if fix then
    -- a correção precisa ser algo que o pacote traduz (todas as palavras dela)
    local ok = true
    for p in string.gmatch(lower(fix), "[%a']+") do
      if not (known(D, p) or known(D, (gsub(p, "'", "")))) then ok = false end
    end
    if ok then return fix, "lista" end
  end
  if isLaugh(w) or isProtected(w) then return nil end
  local s = squash(D, w)
  if s then return s, "repetida" end
  local n = #w
  if n < 3 or (n <= 4 and not find(w, "[aeiouy]")) then return nil end   -- siglas sem vogal (lfm, wtb, gtfo) ficam
  local cand = candidates(D, w)
  local first, firstScore, second, secondScore = nil, 0, nil, 0
  for c, f in pairs(cand) do
    local wt = weight(D, c)
    if wt < MIN_WEIGHT or (f == F_VOWEL and wt < 6) then wt = 0 end   -- palavra rara: não é a intenção provável
    local sc = f * wt
    if sc > firstScore or (sc == firstScore and first and c < first) then
      first, firstScore, second, secondScore = c, sc, first, firstScore
    elseif sc > secondScore then
      second, secondScore = c, sc
    end
  end
  if not first or firstScore == 0 then return nil end
  if n == 3 and not Typos.COMMON[first] then return nil end
  -- empate: dois candidatos com pontuação parecida -> não dá para saber qual era
  if second and secondScore >= firstScore * 0.6 and not (Typos.COMMON[first] and not Typos.COMMON[second]) then
    return nil
  end
  return first, "edicao"
end
Spell.CorrectWord = correctWord

---------------------------------------------------------------------------------------------------
-- A linha
---------------------------------------------------------------------------------------------------
local function cased(orig, rep)
  if #orig > 1 and not find(orig, "%l") then return upper(rep) end
  if find(sub(orig, 1, 1), "%u") then return upper(sub(rep, 1, 1)) .. sub(rep, 2) end
  return rep
end

-- text: a linha em inglês; D: pacote do idioma de destino; unknown: stats.unknownList da tradução;
-- irregular: Engine.EN_IRREGULAR; ownWord(w): verdadeiro se w é palavra do idioma do pacote
function Spell.Fix(text, D, unknown, irregular, ownWord)
  EN_IRREGULAR = irregular
  if type(unknown) ~= "table" or #unknown == 0 or not (D and D.enRu and D.enSlang) then return text, {} end
  local want = {}
  for _, u in ipairs(unknown) do want[lower(u)] = true end
  local ctx = Fix.Parse(text)
  local fixes, memo = {}, {}
  local function upperW(x) return x and find(sub(x.t, 1, 1), "%u") ~= nil end
  for j, wd in ipairs(ctx.words) do
    local t, l = wd.t, wd.l
    local nxt, prv = ctx.words[j + 1], ctx.words[j - 1]
    -- só letras; com apóstrofo, só se a lista conhece ("al'ar" é nome, "dont" não tem apóstrofo)
    if want[l] and (find(t, "^%a+$") or (find(t, "^[%a']+$") and Typos.FIX[gsub(l, "'", "")])) then
      local name = (upperW(wd) and not wd.sb and lower(t) ~= "i")                 -- nome próprio no meio da frase
        or (upperW(wd) and ((nxt and not nxt.cb and upperW(nxt)) or (prv and not wd.cb and upperW(prv))))   -- "Lich King"
      local caps = #t > 1 and not find(t, "%l")                                -- sigla: LFM, WTB
      if not name and not caps and not (ownWord and ownWord(l)) then
        local key = gsub(l, "'", "")
        local rep, how
        if memo[key] ~= nil then rep, how = memo[key][1], memo[key][2]
        else
          rep, how = correctWord(D, key)
          memo[key] = { rep or false, how }
        end
        if rep then
          ctx.toks[wd.ti].t = cased(t, rep)
          fixes[#fixes + 1] = { t, rep, how }
        end
      end
    end
  end
  if #fixes == 0 then return text, fixes end
  return Fix.Render(ctx), fixes
end

return Spell
