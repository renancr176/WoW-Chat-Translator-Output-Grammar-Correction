-- Testes do Chat-Translator-Output-Grammar-Correction fora do jogo (Lua 5.1 / LuaJIT).
-- Rodar: python tests/runlua.py tests/test.lua <pasta do ChatTranslator-0.9.5> <pasta deste projeto> [pasta do addon PT-BR]
-- Sem a pasta do ChatTranslator ("-") só roda a parte 1 e 2 (o corretor sozinho).
local ctRoot, projRoot, ptRoot = arg[1], arg[2], arg[3]
local ADDON = "Chat-Translator-Output-Grammar-Correction"

local function run(path, ...)
  local f, err = loadfile(path)
  if not f then error(err) end
  return f(...)
end
local function loadToc(dir, name, ns)
  for line in io.open(dir .. "/" .. name .. ".toc"):read("*a"):gmatch("[^\r\n]+") do
    if not line:find("^#") and line:find("%.lua%s*$") then
      run(dir .. "/" .. line:gsub("\\", "/"):gsub("%s+$", ""), name, ns)
    end
  end
end

local pass, fail = 0, 0
local function report(ok, a, b)
  if ok then pass = pass + 1 else fail = fail + 1 end
  print(string.format("%s %-48s -> %s", ok and "ok  " or "FALHA", a, b))
end

-- 1 e 2: o corretor sozinho -------------------------------------------------------------------------
local mine = {}
run(projRoot .. "/" .. ADDON .. "/Data/Words.lua", ADDON, mine)
run(projRoot .. "/" .. ADDON .. "/Data/Typos.lua", ADDON, mine)
run(projRoot .. "/" .. ADDON .. "/Fix.lua", ADDON, mine)
run(projRoot .. "/" .. ADDON .. "/Spell.lua", ADDON, mine)
local Fix = mine.Fix

local function fix(input, want)
  local out = Fix.Apply(input)
  report(out == want, input, out .. (out == want and "" or ("   (esperado: " .. want .. ")")))
end
local function same(input) fix(input, input) end

print("== 1. Corrige ==")
fix("He come with us.", "He comes with us.")
fix("She know how to do that.", "She knows how to do that.")
fix("The tank need help.", "The tank needs help.")
fix("Nobody saw nothing.", "Nobody saw anything.")
fix("Nobody see nothing.", "Nobody sees anything.")
fix("He doesn't know nothing.", "He doesn't know anything.")
fix("I can't find nobody.", "I can't find anybody.")
fix("He will leave of the group.", "He will leave the group.")
fix("They helped me very.", "They helped me a lot.")
fix("You can help me to do the quest?", "Can you help me to do the quest?")
fix("You want to go?", "Do you want to go?")
fix("You have time?", "Do you have time?")
fix("You guys want to come?", "Do you guys want to come?")
fix("Hey, you can help me?", "Hey, can you help me?")
fix("It works?", "Does it work?")
fix("That work?", "Does that work?")
fix("You saw the boss?", "Did you see the boss?")
fix("There is a vendor here?", "Is there a vendor here?")
fix("Where you are?", "Where are you?")
fix("What you want?", "What do you want?")
fix("What you are doing?", "What are you doing?")
fix("Why he come?", "Why does he come?")
fix("Do you know where is the vendor?", "Do you know where the vendor is?")
fix("Tell me where is.", "Tell me where it is.")
fix("We don't have healer.", "We don't have a healer.")
fix("I'm healer.", "I'm a healer.")
fix("We need tank and healer.", "We need a tank and a healer.")
fix("I play as evoker.", "I play as an evoker.")
fix("I have a epic item.", "I have an epic item.")
fix("He isn't more in the group.", "He isn't in the group anymore.")
fix("This boss is the more difficult.", "This boss is the most difficult.")
fix("This boss is the more hard.", "This boss is the hardest.")
fix("Is more easy like this.", "It's easier like this.")
fix("Was fun.", "It was fun.")
fix("This one is more good.", "This one is better.")
fix("I have 20 years.", "I am 20 years old.")
fix("Depend of the group.", "It depends on the group.")
fix("I'll to home.", "I'll go home.")
fix("I'm going to house.", "I'm going home.")
fix("Explain for me.", "Explain to me.")
fix("Explain me.", "Explain to me.")
fix("They are waiting you.", "They are waiting for you.")
fix("Got much people here.", "Got a lot of people here.")
fix("There are too much people.", "There are too many people.")
fix("He died two times.", "He died twice.")
fix("He has that tank.", "He has to tank.")
fix("I didn't went.", "I didn't go.")
fix("He doesn't wants to go.", "He doesn't want to go.")
fix("He can't comes.", "He can't come.")
fix("They is here.", "They are here.")
fix("He have a mount.", "He has a mount.")
fix("He don't care.", "He doesn't care.")
fix("I isn't ready.", "I'm not ready.")
fix("I got kicked of the group.", "I got kicked from the group.")
fix("Come with he.", "Come with him.")
fix("The my character died.", "My character died.")
fix("I like to play of tank.", "I like to play as a tank.")
fix("Stand behind of the boss.", "Stand behind the boss.")
fix("the the boss", "the boss")
fix("I want go to the dungeon.", "I want to go to the dungeon.")
fix("I managed do without needing to kick you.", "I managed to do without needing to kick you.")
fix("We need kill the boss.", "We need to kill the boss.")
fix("Try kill the adds first.", "Try to kill the adds first.")
fix("I'm going kill him.", "I'm going to kill him.")
fix("\194\191You can help me with the quest?", "Can you help me with the quest?")
fix("\194\191What you want?", "What do you want?")

print("\n== 2. Inglês correto não muda ==")
for _, s in ipairs({
  "He comes with us.", "Does he come with us?", "Did he come?", "Let it go.", "Make it work.", "If he were here.",
  "Can you help me?", "Do you want to go?", "Where are you?", "What do you want?", "Who wants to come?",
  "Who is the tank?", "Who's tanking?", "What happened?", "I don't know anything.", "Nobody came and nothing happened.",
  "I don't play anymore.", "This weapon is stronger.", "The more you play, the better you get.",
  "We need more good players.", "One more healer and we go.", "The boss fight is hard.", "This change is good.",
  "This fight sucks.", "I love the boss fight.", "Gear for tank.", "LFG for tank.", "We need one more DPS.",
  "I have a question.", "It's an hour away.", "A unique item.", "Plan A or B.", "I need an MS item.",
  "I have to go.", "I have that item.", "I have 20 years of experience.", "Thank you very much.", "Very good!",
  "She is very nice.", "Is Bob online?", "Is anyone selling bags?", "Will raids reset today?",
  "Did kills count?", "You there?", "You ok?", "Thanks for the help.", "He used to tank.",
  "I'm going to the raid.", "Going to house of my friend.", "Wait a sec.", "Wait for me.", "Explain it to me.",
  "Depends on the group.", "They helped me a lot.", "I'm 20 years old.", "He died twice.",
  "Link me |cffa335ee|Hitem:19019::::::::60:::::|h[Thunderfury]|h|r pls.", "{rt1} on the skull {rt8}",
  "Join the raid.", "He left the group.", "Far from here.", "Behind the boss.", "Play as a tank.",
  "I was tired.", "You tired?", "You lost?", "Are you ready?", "Is it good?", "It is.", "Is there a vendor?",
  "Where is the vendor?", "Do you know where the vendor is?", "I know what is good.",
  "lol", "gg wp", "ty", "brb", "afk 5 min", "wts [Linen Cloth] 5g", "lf2m hc", "inv pls",
  "Anyone up for a dungeon?", "Who has the key?", "What does he do?", "He does it every day.",
  "That's a good idea.", "It works.", "It doesn't work.", "Nothing works.", "Everyone knows that.",
  "I need help.", "Need heal pls.", "Need kick on the caster.", "I want food.", "Need summon.", "Need roll on the sword.",
  "I want to go.", "Going home.", "I'm going to kill him.", "Need res.", "I need a break.",
}) do same(s) end

-- 3. O motor completo -------------------------------------------------------------------------------
if ctRoot and ctRoot ~= "-" then
  local ns = {}
  for _, file in ipairs({ "Core/Namespace.lua", "Locales/Locale.lua", "Core/Utf8.lua", "Core/Script.lua", "Core/Engine.lua" }) do
    run(ctRoot .. "/ChatTranslator/" .. file, "ChatTranslator", ns)
  end
  ChatTranslator.Print = print
  for _, pack in ipairs({ "ChatTranslator_ptBR", "ChatTranslator_esES" }) do loadToc(ctRoot .. "/" .. pack, pack, {}) end
  local base = ChatTranslator.Engine.Translate
  if ptRoot and ptRoot ~= "" then
    loadToc(ptRoot .. "/Chat-Translator-Spelling-Correction-PT-BR", "Chat-Translator-Spelling-Correction-PT-BR", {})
  end
  local inner = ChatTranslator.Engine.Translate
  local core = {}
  for k, v in pairs(mine) do core[k] = v end
  run(projRoot .. "/" .. ADDON .. "/Core.lua", ADDON, core)
  local T = ChatTranslator.Engine.Translate

  local function e2e(text, lang, want)
    local out, st = T(text, lang, "en")
    local ok = out == want
    report(ok, text, out .. (ok and "" or ("   (esperado: " .. want .. ")")))
    local before = inner(text, lang, "en")
    if before ~= out then print(string.format("      %-48s    antes: %s", "", before)) end
  end

  print("\n== 3. Português -> inglês (motor completo" .. (ptRoot and " + corretor PT-BR" or "") .. ") ==")
  e2e("Ele vem com a gente.", "pt", "He comes with us.")
  e2e("Ninguém viu nada.", "pt", "Nobody saw anything.")
  e2e("Ele vai sair do grupo.", "pt", "He will leave the group.")
  e2e("Eles me ajudaram muito.", "pt", "They helped me a lot.")
  e2e("Você pode me ajudar a fazer a quest?", "pt", "Can you help me to do the quest?")
  e2e("Você quer ir?", "pt", "Do you want to go?")
  e2e("Você tem tempo?", "pt", "Do you have time?")
  e2e("Você sabe onde fica o vendedor?", "pt", "Do you know where the vendor is?")
  e2e("Onde você está?", "pt", "Where are you?")
  e2e("O que você quer?", "pt", "What do you want?")
  e2e("Nós não temos healer.", "pt", "We don't have a healer.")
  e2e("Eu sou healer.", "pt", "I'm a healer.")
  e2e("Precisamos de tank.", "pt", "We need a tank.")
  e2e("Eu tenho um item épico.", "pt", "I have an epic item.")
  e2e("Ele não está mais no grupo.", "pt", "He isn't in the group anymore.")
  e2e("Esse boss é o mais difícil.", "pt", "This boss is the most difficult.")
  e2e("É mais fácil assim.", "pt", "It's easier like this.")
  e2e("Eu tenho 20 anos.", "pt", "I am 20 years old.")
  e2e("Eu vou para casa.", "pt", "I'll go home.")
  e2e("Explica para mim.", "pt", "Explain to me.")
  e2e("Depende do grupo.", "pt", "It depends on the group.")
  e2e("Ele morreu duas vezes.", "pt", "He died twice.")
  e2e("Eles estão esperando você.", "pt", "They are waiting for you.")
  e2e("Ele tem que tankar.", "pt", "He has to tank.")
  e2e("O tank precisa de ajuda.", "pt", "The tank needs help.")
  e2e("Isso funciona?", "pt", "Does that work?")
  e2e("Eu vou pegar o boss amanhã.", "pt", "I'll get the boss tomorrow.")
  e2e("Não esquece de usar o kick.", "pt", "Don't forget to use the kick.")

  print("\n== 3. Espanhol -> inglês (motor completo) ==")
  e2e("Nadie vio nada.", "es", "Nobody sees anything.")
  e2e("¿Puedes ayudarme con la misión?", "es", "Can you help me with the quest?")
  e2e("¿Qué quieres?", "es", "What do you want?")
  e2e("Necesitamos tank.", "es", "We need a tank.")
  e2e("Tengo un objeto épico.", "es", "I have an item epic.")
  e2e("Este jefe es el más difícil.", "es", "This boss is the hardest.")
  e2e("Es más fácil así.", "es", "It's easier like this.")
  e2e("Tengo 20 años.", "es", "I am 20 years old.")
  e2e("Depende del grupo.", "es", "It depends on the group.")
  e2e("Murió dos veces.", "es", "Died twice.")
  e2e("Él tiene que tanquear.", "es", "He has to tank.")
  e2e("¿Sabes dónde está el vendedor?", "es", "Do you know where the salesman is?")
  e2e("Me voy a casa.", "es", "I'm going home.")
  e2e("Explícame.", "es", "Explain to me.")

  -- 4. Ortografia do inglês recebido (inglês -> pt / es): resultado exato da tradução
  local function inEn(text, lang, want, wantFixes)
    local out, st = T(text, "en", lang)
    local ok = want == nil or out == want
    local got = {}
    for _, f in ipairs(st.spellEN or {}) do got[#got + 1] = f[1] .. ">" .. f[2] end
    if wantFixes ~= nil and table.concat(got, ",") ~= wantFixes then ok = false end
    report(ok, text .. " [" .. lang .. "]", out .. (#got > 0 and ("   {" .. table.concat(got, ", ") .. "}") or "")
      .. (ok and "" or ("   (esperado: " .. tostring(want) .. (wantFixes and (" {" .. wantFixes .. "}") or "") .. ")")))
  end
  print("\n== 4. Ortografia do inglês recebido (inglês -> português / espanhol) ==")
  inEn("can you hlep me with this qeust?", "pt", "pode me ajudar com essa quest?", "hlep>help,qeust>quest")
  inEn("can you hlep me with this qeust?", "es", "me puedes ayudar con esta misión?", "hlep>help,qeust>quest")
  inEn("thanks for teh help", "es", "gracias por la ayuda", "teh>the")
  if ptRoot and ptRoot ~= "" then
    inEn("thanks for teh help", "pt", "obrigado pela ajuda", "")   -- o corretor PT-BR já traduz "teh": nada a fazer
  else
    inEn("thanks for teh help", "pt", "valeu pela ajuda", "teh>the")
  end
  inEn("she is the best heeler in the guild", "es", "ella es el mejor sanador en la hermandad", "heeler>healer")
  inEn("i need a healr for the dungeon", "es", "necesito un sanador para la mazmorra", "healr>healer")
  inEn("the tnak died agian", "es", "el tanque murió otra vez", "tnak>tank,agian>again")
  inEn("definately need more dps", "pt", "definitivamente precisa de mais DPS", "definately>definitely")
  inEn("pleeease help me", "pt", nil, "pleeease>please")
  -- nada a corrigir: nomes, siglas, risadas, palavras de outro idioma, inglês certo que o pacote não tem
  inEn("hahaha nice one Thrall", "pt", "hahaha boa Thrall", "")
  inEn("LFM need tank wtb pots", "pt", "procuram mais precisa de tank compro poções", "")
  inEn("obrigado guys", "pt", "obrigado galera", "")
  inEn("I don't know either", "es", nil, "")
  inEn("form a group", "pt", nil, "")
  inEn("Lich King", "es", nil, "")
  -- desligado: a tradução volta a ser a do Chat-Translator
  ChatTranslatorGrammarDB.spell = false
  inEn("can you hlep me with this qeust?", "pt", inner("can you hlep me with this qeust?", "en", "pt"), "")
  ChatTranslatorGrammarDB.spell = true

  -- tempo por linha
  local t0 = os.clock()
  for _ = 1, 200 do T("Você sabe onde fica o vendedor?", "pt", "en"); Fix.Apply("Do you know where is the vendor?") end
  print(string.format("\ntempo: %.3f ms por linha (sem cache)", (os.clock() - t0) * 1000 / 400))
end

print(string.format("\n%d ok, %d falhas", pass, fail))
