-- Chat-Translator-Output-Grammar-Correction - Data/Words.lua
-- Listas de palavras inglesas usadas pelas regras do Fix.lua. Tudo em minúsculas.
local ADDON, ns = ...

local function set(str)
  local t = {}
  for w in string.gmatch(str, "[^%s]+") do t[w] = true end
  return t
end
ns.set = set

local Words = {}
ns.Words = Words

-- Verbos na forma base (sem be / have / do, que têm regra própria). Ficaram de fora verbos que, logo depois de
-- "he" / "she", quase sempre são outra coisa: "back" (he back = he's back), "last" (he last played), "rage" (rage quit).
Words.VERBS = set([[
accept add afford agree aggro allow answer appear apply arrive ask attack avoid bake ban bear beat become begin
believe belong bet bind bite blame bleed bless blink block blow boost bother break breathe bring buff build burn
burst buy call camp care carry cast catch cause change charge chase cheat check choose claim clean clear climb close
collect come complain complete confirm consider contain continue cook copy cost count cover craft crash create cry
cut dance dare deal decide defend delete deny depend deserve destroy die dig disappear dispel dodge drag draw dream
drink drive drop duel earn eat enchant end enjoy enter equip escape exist expect explain explode face fail fall farm
fear feed feel fight fill find finish fish fit fix flee fly focus follow forget forgive freeze gain gather get give
go grab grind grow guess hang happen hate heal hear help hide hit hold hope hunt hurry hurt ignore imagine improve
interrupt invite join jump keep kick kill kite know laugh lead learn leave lend let level lie like listen live log look
loot lose love make manage mark matter mean meet melt mind miss move need offer open order own pass pay pick plan play
pray prefer prepare press pretend proc promise protect prove pull pump push put queue quit raid rain raise reach read
realize receive recommend reduce refuse relax release remember remove repair repeat reply report rescue reset respawn
respect rest return revive ride rise roll run rush save say scare scream search see seem sell send serve set settle
shake share shield shine shoot shout show shut sign sing sink sit skip sleep slide smell smile solo sound speak spec
spend split spread stand start stay steal stick stop study stun succeed suck suffer suggest summon support suppose
survive swear swim switch take talk tank taste taunt teach tell tend test thank think throw touch trade train
transmog travel trust try turn understand upgrade use vanish vote wait wake walk want warn wash waste watch wear win
wipe wish wonder work worry write yell
]])

-- Terceira pessoa com grafia própria (o resto: -es depois de s/x/z/ch/sh/o, consoante + y -> ies, senão -s).
Words.THIRD = { solo = "solos", go = "goes", ["do"] = "does", have = "has" }

-- Passados e particípios irregulares -> forma base (para "didn't went" -> "didn't go").
Words.IRREGULAR = {}
for form, base in string.gmatch([[
went:go got:get gotten:get forgot:forget forgotten:forget took:take taken:take came:come saw:see seen:see made:make
said:say told:tell found:find thought:think knew:know known:know gave:give given:give bought:buy sold:sell sent:send
heard:hear kept:keep met:meet paid:pay fell:fall fallen:fall felt:feel brought:bring broke:break broken:break ate:eat
eaten:eat drank:drink slept:sleep woke:wake wrote:write written:write stood:stand understood:understand meant:mean
spent:spend held:hold won:win lost:lose began:begin begun:begin became:become built:build caught:catch taught:teach
fought:fight chose:choose chosen:choose drove:drive driven:drive flew:fly flown:fly threw:throw thrown:throw grew:grow
spoke:speak spoken:speak stole:steal stolen:steal froze:freeze frozen:freeze hid:hide hidden:hide rode:ride
swam:swim blew:blow dealt:deal dug:dig fled:flee hung:hang lent:lend slid:slide swore:swear wore:wear tore:tear
forgave:forgive shot:shoot shook:shake did:do done:do ran:run left:leave sat:sit led:lead fed:feed
]], "(%a+):(%a+)") do
  Words.IRREGULAR[form] = base
end

-- Depois de "to" só passados que nunca são outra coisa ("to found a guild" e "next to left" ficam).
Words.TO_PAST = set([[
went came saw took gave ate knew did made got said told thought brought bought sent kept began wrote spoke broke
chose flew threw stole fought caught taught slept sold paid ran forgot
]])

-- Particípios (para "you have done it?" -> "have you done it?")
Words.PARTICIPLE = set("been done gone had seen got gotten taken given made known eaten written broken chosen forgotten fallen")

-- -ed que são adjetivos: "you tired?" não vira "did you tire?"
Words.ED_ADJ = set([[
tired bored scared worried surprised confused interested excited pleased annoyed married used stuck lost done ready
prepared embarrassed satisfied relaxed mixed afraid stoned cursed blessed geared skilled
]])

-- Sujeitos
Words.SUBJ = set("i you we they he she it")
Words.SUBJ3 = set("he she it")
-- "anyone know?", "someone help pls", "everyone roll" são pedidos e ordens normais no chat: ficam de fora
Words.INDEF = set("nobody nothing something everything")
-- verbos com o passado igual ao presente: "he quit" é passado, não vira "he quits"
Words.SAME_PAST = set("quit put set cut hit let hurt cost bet spread shut split burst read bid")
Words.OBJ = { he = "him", she = "her", they = "them", we = "us" }
Words.OBJ_PRON = set("me you him her us them")

-- Auxiliares e modais
Words.MODAL = set([[
can could will would should must might may shall can't couldn't won't wouldn't shouldn't mustn't cannot
]])
Words.BE = set("am is are was were")
Words.BE_NEG = set("isn't aren't wasn't weren't")
-- Palavras depois das quais o verbo fica na forma base ("does he come", "let it go", "can he come")
Words.BASE_BEFORE = set([[
do does did don't doesn't didn't can could will would should must might may shall can't couldn't won't wouldn't
shouldn't let make makes made help helps see sees saw watch hear heard to
]])
-- Depois destas o verbo seguinte volta para a forma base ("didn't went" -> "didn't go")
Words.BASE_AFTER = set([[
don't doesn't didn't did does can could will would should must might may shall can't couldn't won't wouldn't
shouldn't mustn't cannot let's
]])

-- Conjunções que começam uma oração nova
Words.CONJ = set("and but or because cause so if when while that since until though although")

-- Negativas duplas: depois de uma negação na mesma oração
Words.NEG = set("not never nobody nothing none nowhere cannot")
Words.ANY = { nothing = "anything", nobody = "anybody", nowhere = "anywhere", never = "ever", none = "any" }

-- Determinantes
Words.DET = set("the a an my your his her our their this that these those its")
Words.POSS = set("my your his her our their its")

-- Começo de objeto / complemento: depois de um verbo, estas palavras mostram que ele é mesmo o verbo da frase
Words.OBJ_START = set([[
the a an my your his her our their this that these those me you him us them it to for with in on at from more some
any all every no help now here there too again very so really already always never out up down off back
]])

-- Palavras que podem vir depois de um adjetivo ou de um papel no fim de uma oração
Words.TAIL = set([[
than like now for with to in on at if and but so here there today tonight anymore too please pls plz already lol
also then again asap right
]])

-- Comparativos: adjetivos curtos (com -er / -est) e irregulares
Words.ADJ_IRREG = {
  good = { "better", "best" }, bad = { "worse", "worst" }, far = { "farther", "farthest" },
  well = { "better", "best" }, little = { "less", "least" }, much = { "more", "most" },
}
Words.ADJ_SHORT = set([[
easy hard fast strong weak big small cheap quick high low long short late early close old new safe slow nice cool
tough busy happy funny heavy pretty rich poor large great young smart clean dark deep wide fat hot cold warm thin
tall lucky ugly crazy dirty angry tiny dumb rare tanky squishy simple fine wise
]])
Words.ADJ_LONG = set([[
difficult important expensive dangerous powerful useful beautiful interesting annoying boring broken complicated
effective efficient fun popular common famous careful helpful toxic durable reliable stable fragile complex
intelligent strange fragile annoying necessary good-looking
]])
-- monossílabos que dobram a consoante (big -> bigger)
Words.ADJ_DOUBLE = set("big hot fat thin sad wet")

-- Papéis e classes do jogo: "we need tank" -> "we need a tank"
Words.ROLES = set("tank healer mage priest warrior rogue hunter druid paladin shaman warlock monk evoker")
Words.ROLE2 = { death = "knight", demon = "hunter" }
-- Palavras antes das quais o papel ganha artigo
Words.ROLE_TRIGGER = set([[
have has had need needs needed want wants am is are was were be been as got i'm you're we're they're he's she's
it's there's that's
]])

-- Palavras que se repetem por engano ("the the")
-- "in in" ("I'll log in in 5") e "is is" ("what it is is") podem ser certos
Words.DEDUPE = set("the a an to of for with i we you they he she it are will can my your")

-- Plurais que não terminam em -s
Words.PLURAL = set("people guys men women children players mobs adds items things friends times monsters enemies")

-- Pronomes que começam uma pergunta sim/não
Words.QSUBJ = set("i you we they he she it this that there")
Words.WH = set("where what who when why how which")
-- Verbos e expressões que introduzem uma pergunta indireta ("do you know where the vendor is")
Words.EMBED = set([[
know knows knew tell told ask asked wonder idea sure remember forgot understand see show explain care
]])

-- Estados de pessoa: "was afk" é "eu/ele estava afk", não "it was afk"
Words.PERSON_PRED = set([[
afk online offline asleep away sick ill afraid back busy drunk tired mad angry sad happy gone dead alive here there in
out still just always able supposed right wrong sorry late early ready coming not also really already
about on at finally now up gonna any1 alt off
]])

-- Palavras funcionais: nunca recebem "an" por começar com vogal ("type a or b")
Words.FUNC = set([[
or and of in on at is are as if it its into onto up us am an a i
]])

return Words
