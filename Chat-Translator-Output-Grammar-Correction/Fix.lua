-- Chat-Translator-Output-Grammar-Correction - Fix.lua
-- Corrige a gramática de uma linha em inglês produzida pelo tradutor (palavra por palavra).
-- Só olha o inglês: serve para qualquer idioma de origem (pt, es, de, fr...).
--
-- Fix.Apply(s) -> texto corrigido, lista com o nome das regras que mudaram algo.
--
-- Cada regra recebe a linha já dividida em palavras (com as fronteiras de frase e de oração) e só mexe no texto
-- dos tokens. Depois de cada regra que mudou algo a linha é dividida de novo. Links de item, texturas, cores,
-- {rt1} e [colchetes] nunca são tocados.
local ADDON, ns = ...
local Words = ns.Words
local Fix = {}
ns.Fix = Fix

local sub, find, lower, upper, byte = string.sub, string.find, string.lower, string.upper, string.byte

---------------------------------------------------------------------------------------------------
-- Tokens e palavras
---------------------------------------------------------------------------------------------------
local CLOSE = { ["{"] = "}", ["["] = "]", ["<"] = ">" }

local function tokenize(s)
  local toks = {}
  local i, n = 1, #s
  while i <= n do
    local c = sub(s, i, i)
    local a, b, k
    if c == "|" then
      a, b = find(s, "^|H.-|h.-|h", i)
      if not a then a, b = find(s, "^|T.-|t", i) end
      if not a then a, b = find(s, "^|A.-|a", i) end
      if not a then a, b = find(s, "^|c%x%x%x%x%x%x%x%x", i) end
      if not a then a, b = find(s, "^|r", i) end
      if not a then a, b = i, i end
      k = "o"
    elseif CLOSE[c] then
      local e = find(s, CLOSE[c], i + 1, true)
      if e then a, b, k = i, e, "o" else a, b, k = i, i, "p" end
    elseif find(c, "%s") then
      a, b = find(s, "^%s+", i)
      k = "s"
    elseif find(c, "[%w']") or byte(c) >= 128 then
      a, b = find(s, "^[%w'\128-\255]+", i)
      k = "w"
    else
      a, b, k = i, i, "p"
    end
    toks[#toks + 1] = { k = k, t = sub(s, a, b) }
    i = b + 1
  end
  return toks
end

-- words[j] = { ti = índice do token, t = texto, l = minúsculas, sb = começa frase, cb = começa oração, s = frase }
-- sentences[k] = { first, last, q = termina com "?" }
local function parse(s)
  local toks = tokenize(s)
  local words, sents = {}, {}
  local sb, cb, cur = true, true, nil
  for ti = 1, #toks do
    local tk = toks[ti]
    if tk.k == "w" then
      if sb then cur = { first = #words + 1, q = false }; sents[#sents + 1] = cur end
      words[#words + 1] = { ti = ti, t = tk.t, l = lower(tk.t), sb = sb, cb = cb, s = cur }
      cur.last = #words
      sb, cb = false, false
    elseif tk.k == "p" then
      if tk.t == "." or tk.t == "!" or tk.t == "?" then
        if tk.t == "?" and cur and not sb then cur.q = true end
        if tk.t == "?" and cur and sb then cur.q = true end
        sb, cb = true, true
      else
        cb = true
      end
    elseif tk.k == "o" then
      if sb then cur = { first = #words + 1, q = false }; sents[#sents + 1] = cur end
      sb, cb = false, true
    end
  end
  return { toks = toks, words = words, sents = sents }
end

local function render(ctx)
  local t = {}
  for i = 1, #ctx.toks do t[i] = ctx.toks[i].t end
  return table.concat(t)
end

---------------------------------------------------------------------------------------------------
-- Ajudantes
---------------------------------------------------------------------------------------------------
local function allCaps(t) return #t > 1 and find(t, "%a") and not find(t, "%l") end
local function isUpperFirst(t) return find(sub(t, 1, 1), "%u") ~= nil end
local function upperFirst(t) return upper(sub(t, 1, 1)) .. sub(t, 2) end
-- "I", "I'm", "I'll" e siglas ficam como estão; o resto perde a maiúscula de começo de frase
local function lowerFirst(t)
  local l = lower(t)
  if l == "i" or find(l, "^i'") or allCaps(t) then return t end
  return lower(sub(t, 1, 1)) .. sub(t, 2)
end

-- O texto novo com a caixa do original: "HE" -> "HAS", "He" -> "Has".
local function cased(orig, rep)
  if allCaps(orig) and lower(orig) ~= "i" then return upper(rep) end
  if isUpperFirst(orig) then return upperFirst(rep) end
  return rep
end

local function W(ctx, j) return ctx.words[j] end
-- a palavra j+1, se não houver fronteira (vírgula, ponto, link) entre j e ela
local function nextW(ctx, j)
  local w = ctx.words[j + 1]
  if w and not w.cb then return w end
end
local function nextL(ctx, j) local w = nextW(ctx, j); return w and w.l end
local function prevW(ctx, j)
  local w = ctx.words[j]
  if w and not w.cb then return ctx.words[j - 1] end
end
local function prevL(ctx, j) local w = prevW(ctx, j); return w and w.l end
-- fronteira (ou fim da linha) logo depois da palavra j
local function endsAfter(ctx, j) return nextW(ctx, j) == nil end
-- a palavra j começa uma oração: começo de frase, depois de vírgula ou de uma conjunção
local function clauseStart(ctx, j)
  local w = ctx.words[j]
  if w.cb then return true end
  local p = ctx.words[j - 1]
  return p and Words.CONJ[p.l] or false
end

local function set(ctx, j, rep)
  local w = ctx.words[j]
  ctx.toks[w.ti].t = cased(w.t, rep)
  ctx.dirty = true
end

-- põe palavras antes de j; num começo de frase a maiúscula passa para a palavra nova
local function before(ctx, j, add)
  local w = ctx.words[j]
  local tk = ctx.toks[w.ti]
  if w.sb and isUpperFirst(w.t) and not allCaps(w.t) then
    tk.t = upperFirst(add) .. " " .. lowerFirst(tk.t)
  elseif allCaps(w.t) and lower(w.t) ~= "i" then
    tk.t = upper(add) .. " " .. tk.t
  else
    tk.t = add .. " " .. tk.t
  end
  ctx.dirty = true
end

local function after(ctx, j, add)
  local w = ctx.words[j]
  local tk = ctx.toks[w.ti]
  tk.t = tk.t .. " " .. (allCaps(w.t) and lower(w.t) ~= "i" and upper(add) or add)
  ctx.dirty = true
end

-- tira a palavra j e um espaço vizinho; num começo de frase a maiúscula passa para a palavra seguinte
local function remove(ctx, j)
  local w = ctx.words[j]
  local toks = ctx.toks
  local ti = w.ti
  if w.sb and isUpperFirst(w.t) then
    local nx = ctx.words[j + 1]
    if nx and not nx.cb and nx.ti > ti then toks[nx.ti].t = upperFirst(toks[nx.ti].t) end
  end
  toks[ti].t = ""
  if toks[ti + 1] and toks[ti + 1].k == "s" then
    toks[ti + 1].t = ""
  elseif toks[ti - 1] and toks[ti - 1].k == "s" then
    toks[ti - 1].t = ""
  end
  ctx.dirty = true
end

-- forma base de um verbo flexionado, ou nil. allowS: "goes" -> "go"; allowPast: "went" -> "go", "killed" -> "kill"
local VERBS = Words.VERBS
local function baseOf(w, allowS, allowPast)
  if VERBS[w] then return nil end
  local n = #w
  if allowS then
    if w == "has" then return "have" end
    if w == "does" then return "do" end
    if n > 4 and sub(w, -3) == "ies" and VERBS[sub(w, 1, n - 3) .. "y"] then return sub(w, 1, n - 3) .. "y" end
    if n > 3 and sub(w, -2) == "es" and VERBS[sub(w, 1, n - 2)] then return sub(w, 1, n - 2) end
    if n > 2 and sub(w, -1) == "s" and VERBS[sub(w, 1, n - 1)] then return sub(w, 1, n - 1) end
  end
  if allowPast then
    local b = Words.IRREGULAR[w]
    if b then return b end
    if n > 4 and sub(w, -3) == "ied" and VERBS[sub(w, 1, n - 3) .. "y"] then return sub(w, 1, n - 3) .. "y" end
    if n > 3 and sub(w, -2) == "ed" then
      if VERBS[sub(w, 1, n - 2)] then return sub(w, 1, n - 2) end
      if VERBS[sub(w, 1, n - 1)] then return sub(w, 1, n - 1) end
      if n > 5 and sub(w, -3, -3) == sub(w, -4, -4) and VERBS[sub(w, 1, n - 3)] then return sub(w, 1, n - 3) end
    end
  end
  return nil
end
Fix.BaseOf = baseOf

-- terceira pessoa: go -> goes, try -> tries, kill -> kills
local function third(v)
  local t = Words.THIRD[v]
  if t then return t end
  if find(v, "[sxz]$") or find(v, "[cs]h$") or find(v, "o$") then return v .. "es" end
  if find(v, "[^aeiou]y$") then return sub(v, 1, -2) .. "ies" end
  return v .. "s"
end
Fix.Third = third

-- uma forma verbal qualquer (para "this change is good": change não é o verbo)
local function verbish(w)
  if not w then return false end
  local l = w.l
  return VERBS[l] or Words.BE[l] or Words.BE_NEG[l] or Words.MODAL[l] or l == "has" or l == "have" or l == "had"
    or l == "do" or l == "does" or l == "did" or find(l, "'") ~= nil
    or baseOf(l, true, true) ~= nil or (#l > 4 and sub(l, -3) == "ing")
end

-- auxiliares e flexões (o substantivo depois de "the" pode ser uma palavra-verbo: "the tank", "the pull")
local function auxish(w)
  local l = w.l
  return Words.BE[l] or Words.BE_NEG[l] or Words.MODAL[l] or l == "has" or l == "have" or l == "had" or l == "do"
    or l == "does" or l == "did" or find(l, "'") ~= nil or Words.IRREGULAR[l] ~= nil or find(l, "ed$") ~= nil
    or find(l, "ing$") ~= nil
end

local function comparative(adj)
  local irr = Words.ADJ_IRREG[adj]
  if irr then return irr[1], irr[2] end
  if Words.ADJ_DOUBLE[adj] then local c = sub(adj, -1); return adj .. c .. "er", adj .. c .. "est" end
  if find(adj, "e$") then return adj .. "r", adj .. "st" end
  if find(adj, "[^aeiou]y$") then local s = sub(adj, 1, -2); return s .. "ier", s .. "iest" end
  return adj .. "er", adj .. "est"
end
Fix.Comparative = comparative

-- "an" antes de som de vogal
local function vowelSound(l)
  if find(l, "^hour") or find(l, "^honest") or find(l, "^honou?r") or find(l, "^heir") then return true end
  if not find(l, "^[aeiou]") then return false end
  if find(l, "^uni") or find(l, "^us[eiu]") or find(l, "^uti") or find(l, "^ur[aeo]") or find(l, "^eu")
     or find(l, "^one") or find(l, "^once") or find(l, "^ubiq") or find(l, "^uk") then
    return false
  end
  return true
end
Fix.VowelSound = vowelSound

---------------------------------------------------------------------------------------------------
-- Regras
---------------------------------------------------------------------------------------------------
local RULES = {}
local function rule(name, fn) RULES[#RULES + 1] = { name = name, fn = fn } end

-- "¿Puedes...?" vira "¿You can...?": os sinais invertidos do espanhol saem
-- (feita antes da divisão em palavras, em Fix.Apply)

-- "the the" -> "the"
rule("repetida", function(ctx)
  local ws = ctx.words
  for j = 2, #ws do
    local w = ws[j]
    if not w.cb and Words.DEDUPE[w.l] and ws[j - 1].l == w.l then remove(ctx, j) end
  end
end)

-- "I'll to home" -> "I'll go home"; "will to the raid" -> "will go to the raid"
rule("will-go", function(ctx)
  local ws = ctx.words
  for j = 1, #ws do
    local l = ws[j].l
    local n1 = nextW(ctx, j)
    if n1 and n1.l == "to" and (find(l, "'ll$") or (l == "will" and Words.SUBJ[prevL(ctx, j) or ""])) then
      before(ctx, j + 1, "go")
      return
    end
  end
end)

-- preposições e expressões que saem erradas palavra por palavra
local LEAVE = ns.set("leave leaves leaving")
local DEPEND = ns.set("depend depends depended depending")
local EXPLAIN = ns.set("explain explains explained explaining")
local WAIT = ns.set("wait waits waited waiting")
local MOTION = ns.set("go goes going went come comes coming came get gets getting got")
local HOME_TAIL = ns.set("now soon later today tonight already bye brb lol then")
local KICK = ns.set("kick kicks kicked kicking")
local JOIN = ns.set("join joins joined joining")
local PLAY = ns.set("play plays played playing")
local OFOFF = ns.set("behind before after near inside outside")
local PREP = ns.set("with to from without about behind near against at of on by for")
local FINITE = ns.set("is are was were will can could would should must am has have had did does do 's 're")
local YEARS = ns.set("year years")
local HAVE3 = { have = true, has = true, had = true }

rule("preposicao", function(ctx)
  local ws = ctx.words
  for j = 1, #ws do
    local l = ws[j].l
    local n1, n2 = nextW(ctx, j), nil
    if n1 then n2 = nextW(ctx, j + 1) end
    if LEAVE[l] and n1 and n1.l == "of" and n2 and Words.DET[n2.l] then
      remove(ctx, j + 1)                                         -- leave of the group -> leave the group
    elseif DEPEND[l] and n1 and n1.l == "of" then
      set(ctx, j + 1, "on")                                       -- depend of -> depend on
    elseif EXPLAIN[l] and n1 and Words.OBJ_PRON[n1.l] and n1.l ~= "you" then
      before(ctx, j + 1, "to")                                    -- explain me -> explain to me
    elseif EXPLAIN[l] and n1 and n1.l == "for" and n2 and Words.OBJ_PRON[n2.l] then
      set(ctx, j + 1, "to")                                       -- explain for me -> explain to me
    elseif WAIT[l] and n1 and (Words.OBJ_PRON[n1.l] or n1.l == "the" or n1.l == "my" or n1.l == "your" or n1.l == "our") then
      before(ctx, j + 1, "for")                                   -- waiting you -> waiting for you
    elseif MOTION[l] and n1 and n1.l == "to" and n2 and (n2.l == "home" or n2.l == "house")
           and (endsAfter(ctx, j + 2) or HOME_TAIL[nextL(ctx, j + 2) or ""]) then
      remove(ctx, j + 1)                                          -- going to house -> going home
      set(ctx, j + 2, "home")
    elseif KICK[l] and n1 and n1.l == "of" and n2 and Words.DET[n2.l] then
      set(ctx, j + 1, "from")                                     -- kicked of the group -> kicked from the group
    elseif JOIN[l] and n1 and n1.l == "in" and n2 and Words.DET[n2.l] then
      remove(ctx, j + 1)                                          -- join in the raid -> join the raid
    elseif OFOFF[l] and n1 and n1.l == "of" and n2 and (Words.DET[n2.l] or Words.OBJ_PRON[n2.l]) then
      remove(ctx, j + 1)                                          -- behind of the boss -> behind the boss
    elseif l == "far" and n1 and n1.l == "of" then
      set(ctx, j + 1, "from")                                     -- far of -> far from
    elseif PLAY[l] and n1 and n1.l == "of" and n2 and (Words.ROLES[n2.l] or Words.ROLE2[n2.l]) then
      set(ctx, j + 1, "as")                                       -- play of tank -> play as tank
    elseif PREP[l] and n1 and Words.OBJ[n1.l] and not (n2 and (FINITE[n2.l] or find(n2.l, "ed$") or VERBS[n2.l]))
           and not (l == "about" and (prevL(ctx, j) == "how" or prevL(ctx, j) == "what")) then
      set(ctx, j + 1, Words.OBJ[n1.l])                            -- with he -> with him
    elseif l == "the" and n1 and Words.POSS[n1.l] then
      remove(ctx, j)                                              -- the my character -> my character
    elseif l == "much" and n1 and Words.PLURAL[n1.l] then
      local p = prevL(ctx, j)
      if p == "too" or p == "so" or p == "how" or p == "very" then
        set(ctx, j, "many")                                       -- too much people -> too many people
      else
        set(ctx, j, "a lot of")                                   -- much people -> a lot of people
      end
    elseif l == "two" and n1 and n1.l == "times" then
      local p = prevL(ctx, j)
      if not (p == "the" or p == "these" or p == "those" or p == "last" or p == "first" or p == "both" or p == "all") then
        set(ctx, j, "twice")                                      -- died two times -> died twice
        remove(ctx, j + 1)
      end
    end
    if ctx.dirty then return end                                  -- uma mudança por vez: a linha é dividida de novo
  end
end)

-- "I have 20 years" -> "I am 20 years old"; "he has that tank" -> "he has to tank"
rule("idade-ter-que", function(ctx)
  local ws = ctx.words
  for j = 1, #ws do
    local w = ws[j]
    local n1 = nextW(ctx, j)
    if Words.SUBJ[w.l] and n1 and HAVE3[n1.l] then
      local n2 = nextW(ctx, j + 1)
      local n3 = n2 and nextW(ctx, j + 2)
      if n2 and n3 and (find(n2.l, "^%d+$") or n2.l == "one" or n2.l == "two") and YEARS[n3.l] and endsAfter(ctx, j + 3) then
        local be
        if n1.l == "had" then be = (w.l == "i" or Words.SUBJ3[w.l]) and "was" or "were"
        else be = w.l == "i" and "am" or Words.SUBJ3[w.l] and "is" or "are" end
        set(ctx, j + 1, be)
        after(ctx, j + 3, "old")
        return
      end
    end
    if HAVE3[w.l] and n1 and n1.l == "that" then
      local n2 = nextW(ctx, j + 1)
      if n2 and VERBS[n2.l] then set(ctx, j + 1, "to"); return end
    end
  end
end)

-- concordância de be / have / do com o pronome: "he have" -> "he has", "they is" -> "they are"
local AGREE = {
  i = { is = "am", are = "am", has = "have", ["hasn't"] = "haven't", does = "do", ["doesn't"] = "don't" },
  you = { is = "are", am = "are", was = "were", ["isn't"] = "aren't", ["wasn't"] = "weren't", has = "have",
          ["hasn't"] = "haven't", does = "do", ["doesn't"] = "don't" },
  he = { are = "is", am = "is", ["aren't"] = "isn't", have = "has", ["haven't"] = "hasn't", ["don't"] = "doesn't",
         ["do"] = "does", were = "was", ["weren't"] = "wasn't" },
}
AGREE.we, AGREE.they = AGREE.you, AGREE.you
AGREE.she, AGREE.it = AGREE.he, AGREE.he
local SUBJUNCTIVE = ns.set("if wish though")

rule("concordancia", function(ctx)
  local ws = ctx.words
  for j = 1, #ws do
    local w = ws[j]
    local map = AGREE[w.l]
    local n1 = nextW(ctx, j)
    if map and n1 and (w.l ~= "it" or clauseStart(ctx, j)) then
      local p = prevL(ctx, j)
      if not (p and Words.BASE_BEFORE[p]) then
        if w.l == "i" and (n1.l == "isn't" or n1.l == "aren't") then
          set(ctx, j, "I'm"); set(ctx, j + 1, "not")            -- I isn't -> I'm not
        else
          local rep = map[n1.l]
          if rep and not ((n1.l == "were" or n1.l == "weren't") and p and SUBJUNCTIVE[p]) then set(ctx, j + 1, rep) end
        end
      end
    end
  end
end)

-- terceira pessoa: "he come" -> "he comes", "the tank need help" -> "the tank needs help"
local TRANS = ns.set("need want like love hate know get use take make see play")
local DET_START = ns.set("the this that my your his her our their")
rule("terceira-pessoa", function(ctx)
  local ws = ctx.words
  for j = 1, #ws do
    local w = ws[j]
    local l = w.l
    local v = nextW(ctx, j)
    local ok = false
    if v and VERBS[v.l] then
      local p = prevL(ctx, j)
      local okPrev = not (p and Words.BASE_BEFORE[p])
      if Words.SAME_PAST[v.l] then
        ok = false
      elseif (l == "he" or l == "she") and okPrev then
        ok = true
      elseif v.l == "like" then
        ok = false                                                -- "something like that", "it like this"
      elseif (l == "it" or Words.INDEF[l]) and okPrev and clauseStart(ctx, j) then
        ok = true
      elseif l == "who" and w.sb then
        ok = true
      elseif (l == "this" or l == "that") and clauseStart(ctx, j) then
        local after1 = nextW(ctx, j + 1)
        if after1 then ok = Words.OBJ_START[after1.l] or false
        else ok = w.s.q and w.s.last == j + 1 end                 -- "That work?" -> "That works?"
      end
      if ok then set(ctx, j + 1, third(v.l)) end
    end
    if not ok and DET_START[l] and clauseStart(ctx, j) and v and not auxish(v) and not Words.PLURAL[v.l]
           and not (find(v.l, "s$") and not find(v.l, "ss$")) then
      local verb = nextW(ctx, j + 1)
      local obj = verb and nextW(ctx, j + 2)
      if verb and VERBS[verb.l] and obj and (Words.OBJ_START[obj.l] or (TRANS[verb.l] and not verbish(obj))) then
        set(ctx, j + 2, third(verb.l))
      end
    end
  end
end)

-- depois de auxiliar / modal o verbo fica na base: "didn't went" -> "didn't go", "can't goes" -> "can't go"
rule("forma-base", function(ctx)
  local ws = ctx.words
  for j = 1, #ws do
    local l = ws[j].l
    local v = nextW(ctx, j)
    if v then
      local b
      if Words.BASE_AFTER[l] or find(l, "'ll$") then
        -- "Will raids reset?" / "Did kills count?": no começo da frase (pergunta) e depois de did / does
        -- a palavra com -s pode ser um plural, então só o passado volta para a base
        local allowS = not ws[j].sb and l ~= "did" and l ~= "does"
        b = baseOf(v.l, allowS, true)
        if b and Words.ED_ADJ[v.l] then b = nil end
      elseif l == "to" and Words.TO_PAST[v.l] then
        b = Words.IRREGULAR[v.l]
      end
      if b then set(ctx, j + 1, b) end
    end
  end
end)

-- verbo + infinitivo sem "to": "I want go" -> "I want to go", "managed do" -> "managed to do"
local WANT_TO = ns.set([[
want wants wanted need needs needed try tries tried going decide decides decided hope hopes hoped learn learns
learned forget forgot plan plans planned manage manages managed
]])
-- depois de need / want estas palavras costumam ser substantivo: "I need help", "need heal", "need kick"
local NOUNISH = ns.set([[
help heal buff res rez summon invite port boost carry rest break change drink fix kick pull run drop cast dps
heals buffs fight trade roll sleep repair loot pass
]])
rule("infinitivo-to", function(ctx)
  local ws = ctx.words
  for j = 1, #ws do
    local v = nextW(ctx, j)
    if v and WANT_TO[ws[j].l] and (VERBS[v.l] or v.l == "do" or v.l == "be") and not NOUNISH[v.l]
       and not Words.ROLES[v.l] then
      before(ctx, j + 1, "to")
      return
    end
  end
end)

-- negativa dupla: "nobody saw nothing" -> "nobody saw anything"
rule("negativa-dupla", function(ctx)
  local ws = ctx.words
  local neg = false
  for j = 1, #ws do
    local w = ws[j]
    if w.cb or Words.CONJ[w.l] then neg = false end
    if neg and Words.ANY[w.l] and prevL(ctx, j) ~= "for" then
      set(ctx, j, Words.ANY[w.l])
    elseif neg and w.l == "no" and nextL(ctx, j) == "one" then
      set(ctx, j, "anyone"); remove(ctx, j + 1)
    elseif Words.NEG[w.l] or find(w.l, "n't$") or (w.l == "no" and nextL(ctx, j) == "one") then
      neg = true
    end
  end
end)

-- "he isn't more in the group" -> "he isn't in the group anymore"
local MORE_NEXT = ns.set("in at on here there with online for")
rule("anymore", function(ctx)
  local ws = ctx.words
  for j = 1, #ws do
    local l = ws[j].l
    local m = nextW(ctx, j)
    if m and m.l == "more" and (find(l, "n't$") or l == "not") then
      if endsAfter(ctx, j + 1) then
        set(ctx, j + 1, "anymore")
        return
      end
      local n2 = nextW(ctx, j + 1)
      if n2 and MORE_NEXT[n2.l] then
        local k = j + 2
        while nextW(ctx, k) do k = k + 1 end
        after(ctx, k, "anymore")
        remove(ctx, j + 1)
        return
      end
    end
  end
end)

local LINKING = ns.set("is are was were be been being am feel feels felt look looks seem seems so not too get gets got")
-- "very" no fim de uma oração: "they helped me very" -> "they helped me a lot"
rule("a-lot", function(ctx)
  local ws = ctx.words
  for j = 1, #ws do
    local p = prevW(ctx, j)
    if ws[j].l == "very" and p and endsAfter(ctx, j) and not LINKING[p.l] and not find(p.l, "'") then
      set(ctx, j, "a lot")
    end
  end
end)

-- comparativos: "more easy" -> "easier", "the more hard" -> "the hardest", "the more difficult" -> "the most difficult"
rule("comparativo", function(ctx)
  local ws = ctx.words
  for j = 1, #ws do
    local l = ws[j].l
    local a = nextW(ctx, j)
    if (l == "more" or l == "most") and a then
      local adj = a.l
      local isThe = prevL(ctx, j) == "the"
      if Words.ADJ_SHORT[adj] or Words.ADJ_IRREG[adj] and adj ~= "much" and adj ~= "little" and adj ~= "well" then
        local comp, sup = comparative(adj)
        if isThe then
          set(ctx, j, sup); remove(ctx, j + 1); return
        elseif l == "more" and (endsAfter(ctx, j + 1) or Words.TAIL[nextL(ctx, j + 1) or ""]) then
          set(ctx, j, comp); remove(ctx, j + 1); return
        end
      elseif Words.ADJ_LONG[adj] and l == "more" and isThe then
        set(ctx, j, "most"); return
      end
    end
  end
end)

-- frase sem sujeito: "Is more easy like this." -> "It's easier like this."; "Depend on the group" -> "It depends on..."
local NOT_IT = ns.set([[
he she it they you we i there this that the a an your my his her their our someone anyone everyone anybody
somebody everybody not
]])
rule("sujeito-it", function(ctx)
  for _, S in ipairs(ctx.sents) do
    local j = S.first
    local w = ctx.words[j]
    local n1 = nextW(ctx, j)
    local pred = n1 and not Words.PERSON_PRED[n1.l] and not find(n1.l, "ing$") and not find(n1.l, "ed$")
      and not Words.IRREGULAR[n1.l]
    if w and w.sb and n1 and not S.q and not NOT_IT[n1.l] and not isUpperFirst(n1.t) then
      if w.l == "is" and pred then set(ctx, j, "it's")
      elseif w.l == "was" and pred then before(ctx, j, "it")
      elseif w.l == "depend" and n1.l == "on" then set(ctx, j, "depends"); before(ctx, j, "it") end
    end
  end
end)

-- artigo antes de papel: "we need tank" -> "we need a tank", "I'm healer" -> "I'm a healer"
local function roleAt(ctx, j)
  local w = ctx.words[j]
  if not w then return nil end
  if Words.ROLES[w.l] then return j end
  local second = Words.ROLE2[w.l]
  if second and nextL(ctx, j) == second then return j + 1 end
end
local function roleOk(ctx, last)
  return endsAfter(ctx, last) or Words.TAIL[nextL(ctx, last)]
end
local function hasWho(ctx, j)
  local k = j
  while ctx.words[k] and not ctx.words[k].cb do k = k - 1 end
  for i = math.max(k, 1), j do
    local l = ctx.words[i].l
    if l == "who" or l == "who's" or l == "which" or l == "what" then return true end
  end
  return false
end
rule("artigo-papel", function(ctx)
  local ws = ctx.words
  for j = 2, #ws do
    local p = prevW(ctx, j)
    local last = p and roleAt(ctx, j)
    if last and roleOk(ctx, last) and not hasWho(ctx, j)
       and (Words.ROLE_TRIGGER[p.l] or (p.l == "for" and prevL(ctx, j - 1) == "looking")) then
      before(ctx, j, vowelSound(ws[j].l) and "an" or "a")
      -- "a tank and healer" -> "a tank and a healer"
      local c = nextW(ctx, last)
      if c and (c.l == "and" or c.l == "or") then
        local last2 = roleAt(ctx, last + 2)
        if last2 and nextW(ctx, last + 1) and roleOk(ctx, last2) then
          before(ctx, last + 2, vowelSound(ws[last + 2].l) and "an" or "a")
        end
      end
      return
    end
  end
end)

-- "a epic item" -> "an epic item", "an tank" -> "a tank"
rule("a-an", function(ctx)
  local ws = ctx.words
  for j = 1, #ws do
    local l = ws[j].l
    local n1 = nextW(ctx, j)
    if (l == "a" or l == "an") and n1 and not allCaps(n1.t) and find(n1.l, "^%a%a") and find(n1.l, "[aeiouy]")
       and not Words.FUNC[n1.l] then
      local want = vowelSound(n1.l) and "an" or "a"
      if want ~= l then set(ctx, j, want) end
    end
  end
end)

-- pergunta indireta: "do you know where is the vendor?" -> "do you know where the vendor is?"
local BE4 = ns.set("is are was were")
local NP_STOP = ns.set("is are was were to and or but if because that which who will can for with in on at")
local OBJ_ASK = ns.set("tell told show showed ask asked explain")
rule("pergunta-indireta", function(ctx)
  local ws = ctx.words
  for j = 2, #ws do
    local w = ws[j]
    local p = prevW(ctx, j)
    local v = nextW(ctx, j)
    if Words.WH[w.l] and w.l ~= "why" and p and v and BE4[v.l]
       and (Words.EMBED[p.l] or (Words.OBJ_PRON[p.l] and OBJ_ASK[prevL(ctx, j - 1) or ""])) then
      if endsAfter(ctx, j + 1) then
        before(ctx, j + 1, "it")                                  -- tell me where is. -> tell me where it is.
        return
      end
      local first = ws[j + 2]
      if Words.DET[first.l] or (isUpperFirst(first.t) and not first.sb) or first.l == "it" then
        local k = j + 2
        local ok = true
        while nextW(ctx, k) do
          k = k + 1
          if NP_STOP[ws[k].l] then ok = false break end
        end
        if ok and k - (j + 2) <= 4 then
          after(ctx, k, v.l)
          remove(ctx, j + 1)
          return
        end
      end
    end
  end
end)

-- perguntas diretas: "you can help me?" -> "can you help me?", "you want to go?" -> "do you want to go?",
-- "where you are?" -> "where are you?", "what you want?" -> "what do you want?"
local AUXQ = {}
for k in pairs(Words.MODAL) do AUXQ[k] = true end
for k in pairs(Words.BE) do AUXQ[k] = true end
for k in pairs(Words.BE_NEG) do AUXQ[k] = true end
local DO_SUBJ = ns.set("i you we they")
local DOES_SUBJ = ns.set("he she it this that")
local THERE_BE = ns.set("is are was were isn't aren't wasn't weren't")

-- move a palavra v para antes do começo da frase (k)
local function front(ctx, k, v)
  local text = ctx.words[v].l
  remove(ctx, v)
  before(ctx, k, text)
end

rule("pergunta", function(ctx)
  for _, S in ipairs(ctx.sents) do
    if S.q and S.last then
      local k = S.first
      -- "Hey, you can help me?": uma palavra solta e vírgula antes
      local second = ctx.words[k + 1]
      if second and second.cb and second.s == S and k + 1 < S.last then k = k + 1 end
      local w = ctx.words[k]
      local n1 = nextW(ctx, k)
      local oneClause = w.sb or k ~= S.first
      for i = k + 1, S.last do if ctx.words[i].cb then oneClause = false end end
      if not oneClause then
        -- nada: "you know, right?" / um link antes
      elseif Words.WH[w.l] and n1 and Words.QSUBJ[n1.l] and n1.l ~= "there" then
        local v = nextW(ctx, k + 1)
        if v then
          local vb = baseOf(v.l, true, false)
          if AUXQ[v.l] then
            -- troca sujeito e verbo: "where you are" -> "where are you"
            ctx.toks[n1.ti].t = v.l
            ctx.toks[v.ti].t = (n1.l == "i") and "I" or n1.l
            ctx.dirty = true
          elseif DO_SUBJ[n1.l] and (VERBS[v.l] or v.l == "have") then
            before(ctx, k + 1, "do")
          elseif DOES_SUBJ[n1.l] and vb then
            before(ctx, k + 1, "does"); set(ctx, k + 2, vb)
          end
        end
      elseif Words.QSUBJ[w.l] then
        local subjEnd = k
        if w.l == "you" and (nextL(ctx, k) == "guys" or nextL(ctx, k) == "all") then subjEnd = k + 1 end
        local v = nextW(ctx, subjEnd)
        if v then
          local l = v.l
          local after1 = nextW(ctx, subjEnd + 1)
          if w.l == "there" then
            if THERE_BE[l] then front(ctx, k, subjEnd + 1) end
          elseif AUXQ[l] then
            front(ctx, k, subjEnd + 1)
          elseif (l == "have" or l == "has" or l == "haven't" or l == "hasn't") and after1
                 and (Words.PARTICIPLE[after1.l] or find(after1.l, "ed$")) then
            front(ctx, k, subjEnd + 1)
          elseif DO_SUBJ[w.l] and (VERBS[l] or l == "have") then
            before(ctx, k, "do")
          elseif DOES_SUBJ[w.l] and baseOf(l, true, false) then
            local b = baseOf(l, true, false)
            set(ctx, subjEnd + 1, b)
            before(ctx, k, "does")
          elseif not Words.ED_ADJ[l] and (Words.IRREGULAR[l] or find(l, "ed$")) and baseOf(l, false, true)
                 and l ~= "had" and l ~= "did" and l ~= "done" then
            set(ctx, subjEnd + 1, baseOf(l, false, true))
            before(ctx, k, "did")
          end
        end
      end
    end
  end
end)

Fix.RULES = RULES

---------------------------------------------------------------------------------------------------
-- Aplicar
---------------------------------------------------------------------------------------------------
local MAX_STEPS = 40   -- trava de segurança: nenhuma linha passa por mais que isso

function Fix.Apply(s)
  if type(s) ~= "string" or s == "" or not find(s, "%a") then return s, {} end
  local applied = {}
  -- sinais invertidos do espanhol
  if find(s, "\194[\161\191]") then
    s = string.gsub(s, "\194[\161\191]%s*(%a?)", function(c) return upper(c) end)
    applied[#applied + 1] = "sinal-invertido"
  end
  local steps = 0
  for _, r in ipairs(RULES) do
    local again = true
    while again and steps < MAX_STEPS do
      again = false
      local ctx = parse(s)
      r.fn(ctx)
      if ctx.dirty then
        local ns2 = render(ctx)
        if ns2 ~= s then
          s = ns2
          steps = steps + 1
          if applied[#applied] ~= r.name then applied[#applied + 1] = r.name end
          again = true
        end
      end
    end
  end
  -- espaços dobrados que uma remoção pode deixar
  s = string.gsub(s, "  +", " ")
  s = string.gsub(s, "^ +", "")
  s = string.gsub(s, " +([%.,!%?])", "%1")
  return s, applied
end

Fix.Parse, Fix.Render = parse, render
return Fix
