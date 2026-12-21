-- Chat-Translator-Output-Grammar-Correction - Data/Typos.lua
-- Dados do corretor ortográfico do inglês (Spell.lua).
local ADDON, ns = ...
local Typos = {}
ns.Typos = Typos

local function set(str)
  local t = {}
  for w in string.gmatch(str, "%S+") do t[w] = true end
  return t
end

-- Erros comuns que a distância de edição 1 não acha (ou acharia errado). Só valem para palavras que o pacote
-- do idioma de destino NÃO conhece: se o pacote já traduz "dont", fica como está.
Typos.FIX = {
  teh = "the", hte = "the", taht = "that", thta = "that", waht = "what", wat = "what", whta = "what",
  recieve = "receive", recieved = "received", becuase = "because", becasue = "because", beacuse = "because",
  becuz = "because", bcuz = "because", bcoz = "because", becouse = "because", cuz = "because", coz = "because",
  definately = "definitely", definatly = "definitely", definetly = "definitely", defintely = "definitely",
  wich = "which", whcih = "which", alot = "a lot", agian = "again", agin = "again", untill = "until",
  seperate = "separate", wierd = "weird", thier = "their", occured = "occurred", tommorow = "tomorrow",
  tomorow = "tomorrow", tmrw = "tomorrow", tmr = "tomorrow", accross = "across", begining = "beginning",
  beleive = "believe", belive = "believe", freind = "friend", freinds = "friends", neccessary = "necessary",
  necesary = "necessary", probly = "probably", prolly = "probably", probaly = "probably", realy = "really",
  rly = "really", srsly = "seriously", ppl = "people", peopel = "people", poeple = "people", dunno = "don't know",
  gonna = "going to", wanna = "want to", gotta = "got to", lemme = "let me", gimme = "give me", kinda = "kind of",
  sorta = "sort of", outta = "out of", yea = "yeah", plez = "please", pleas = "please",
  pleae = "please", thnx = "thanks", thanx = "thanks", tahnks = "thanks", thansk = "thanks", thakns = "thanks",
  sry = "sorry", soz = "sorry", srry = "sorry", somone = "someone", soemone = "someone", anyoen = "anyone",
  anyoone = "anyone", evryone = "everyone", everyon = "everyone", eveyone = "everyone", tonite = "tonight",
  nite = "night", wont = "won't", dont = "don't", doesnt = "doesn't", didnt = "didn't", cant = "can't",
  isnt = "isn't", wasnt = "wasn't", arent = "aren't", werent = "weren't", couldnt = "couldn't",
  shouldnt = "shouldn't", wouldnt = "wouldn't", havent = "haven't", hasnt = "hasn't", im = "I'm", ive = "I've",
  youre = "you're", theyre = "they're", thats = "that's", whats = "what's", wheres = "where's",
  theres = "there's", hes = "he's", youll = "you'll", theyll = "they'll", youve = "you've", weve = "we've",
}

-- Palavras muito comuns no chat do jogo: ganham prioridade quando dois candidatos empatam ("bos" -> "boss",
-- não "box"). Palavras de 3 letras só são corrigidas para uma palavra desta lista.
Typos.COMMON = set([[
need help heal healer healers healing tank tanks tanking dps group guild raid dungeon dungeons quest quests boss
bosses again pull pulling invite join ready wait please thanks thank sorry anyone someone everyone people guys
going want know think really right good great nice sure maybe about because before after there their they them
what where when which would could should still just only some more much many time today tomorrow tonight later
never always little last first next kill killed dead died die run back come coming take give sell buy gold item
items loot roll mount level gear spell spells mana rest drink food water summon portal stone buff buffs horde
alliance friend friends party leave left stay stop move mobs mob keep play playing player players server game
work home night morning hello hey yes okay done finish finished start enough wipe carry boost key keys runs
class warrior mage priest paladin hunter rogue druid shaman warlock monk knight demon have here with this that
from your then than were will well also even every other those these very without around through already almost
problem anything something nothing everything probably actually definitely different together enemy enemies
healthy health damage threat aggro tanked careful focus target attack defend instance zone city queue queued
the you and for are but not all can get got see new now how who why its our out one two way may say said yes
]])

-- Palavras inglesas corretas que faltam nos pacotes e que pareceriam erro de outra ("form" não é "from",
-- "either" não é "neither"). As palavras das listas de Data/Words.lua também contam como certas.
Typos.VALID = set([[
either neither form forms formed forming sat rang intro intros takers taker nether okey dokey lich rune runes
ok okay yep yup nope nah huh hmm wow meh welp whoa dang darn gosh alright anyways dude bro sis mate lad lads
sunk trio strand faire forge forged mote motes alar mags hasted
else elsewhere sake stats stat logging logged relog relogging ding dinged chin maul dun gong searing bout charger
tram dced pwn pwned pwning sore toon toons alts ganked ganking camped camping kiting kited aggroed rezzed rezzing
nerf nerfed buffed proc procs crit crits ninjaed respec specced talents grinding farming looted wiped wiping
anyway actually basically literally totally seriously honestly obviously apparently especially certainly usually
already ever whatever whenever wherever whoever however though although unless whether yet instead rather quite
pretty fairly lately soon meanwhile otherwise besides beside within upon onto toward towards across against among
amongst beyond despite during except inside outside past throughout till via versus worth whom whose itself
himself herself themselves ourselves yourself yourselves myself anybody somebody everybody nobody anywhere
somewhere everywhere nowhere sometime someday somehow anyhow
word use each said many write number long day part sound only work place year live give name sentence man say
line mean old tell boy follow came show around three small set end does another large must such turn ask went men
read land different hand picture change off spell air away animal house point page letter mother answer found
study learn world high near add between own below country plant school father tree city earth eye light thought
head under story saw few along might close seem example begin life paper often important until children side
feet car mile walk white sea began grow took river four state once book hear miss idea eat face watch far let
above girl sometimes mountain cut young talk list song being family
]])

-- Risadas e interjeições que nunca são erro de digitação
Typos.LAUGH = { "^h[ae]h[aeh]*$", "^a?h[ae]+$", "^k+$", "^[jh][ae]j[aej]*$", "^rs+r[rs]*$", "^l+o+l+[lo]*$", "^x+d+$", "^m+$", "^h+m+$", "^u+g+h+$" }

-- Teclado QWERTY: letras vizinhas (uma troca por vizinha é o erro de digitação mais provável)
Typos.NEAR = {
  q = "wa", w = "qeas", e = "wrsd", r = "etdf", t = "ryfg", y = "tugh", u = "yihj", i = "uojk", o = "ipkl", p = "ol",
  a = "qwsz", s = "awedxz", d = "serfcx", f = "drtgvc", g = "ftyhbv", h = "gyujnb", j = "huikmn", k = "jiolm",
  l = "kop", z = "asx", x = "zsdc", c = "xdfv", v = "cfgb", b = "vghn", n = "bhjm", m = "njk",
}
