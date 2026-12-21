-- Verificação de compatibilidade com uma versão do Chat-Translator.
-- Confere, fora do jogo, tudo o que este complemento usa do addon base: funções do motor, formato das tabelas
-- do pacote de idioma, a forma de chamar Engine.Translate e os números de Interface do .toc.
-- Rodar ANTES dos testes sempre que sair uma versão nova do Chat-Translator:
--   python tests/runlua.py tests/compat.lua <pasta do ChatTranslator-x.y.z> .
-- Saída: uma linha por item ("ok" / "FALTA" / "MUDOU") e, no fim, "compatível" ou "INCOMPATÍVEL".
local ctRoot, projRoot = arg[1], arg[2]

local ADDON = "Chat-Translator-Output-Grammar-Correction"
local PACKS = { "ChatTranslator_ptBR", "ChatTranslator_esES" }
local API = {
  { "Engine.Translate", "function" }, { "Data.Get", "function" },
  { "Engine.EN_IRREGULAR", "table", true }, { "Utf8.Normalize", "function", true },
}
-- Spell.lua usa, do pacote do idioma de destino: enRu e enSlang (vocabulário inglês que o pacote traduz),
-- enPhrases (frequência das palavras), slang/lemmas/forms (palavra do próprio idioma não é erro de inglês)
local function packTables() return {
  { "enRu", "table" }, { "enSlang", "table" }, { "enPhrases", "table" },
  { "slang", "table" }, { "lemmas", "table" }, { "forms", "table" }, { "phrases", "table" },
} end
local PACK_TABLES = { pt = packTables(), es = packTables() }
local TRANSLATE_SAMPLES = { { "ele não sabe", "pt", "en" }, { "él no sabe", "es", "en" }, { "can you hlep me", "en", "pt" } }
local STATS_FIELDS = { { "unknownList", "table" }, { "changed", "boolean", true } }
local NEEDS_TOKENIZE = false

local function run(path, ...)
  local f, err = loadfile(path)
  if not f then error(err) end
  return f(...)
end
local function readFile(p)
  local fh = io.open(p, "rb")
  if not fh then return nil end
  local s = fh:read("*a")
  fh:close()
  return s
end

local bad, warn = 0, 0
local function okp(cond, msg, soft)
  if cond then print("ok     " .. msg)
  elseif soft then warn = warn + 1; print("AVISO  " .. msg)
  else bad = bad + 1; print("FALTA  " .. msg) end
  return cond
end

-- 1. .toc do Chat-Translator: versão, Interface e a lista de arquivos do núcleo que os testes carregam
local ctToc = readFile(ctRoot .. "/ChatTranslator/ChatTranslator.toc")
if not ctToc then print("não achei " .. ctRoot .. "/ChatTranslator/ChatTranslator.toc"); os.exit(1) end
local ctVersion = ctToc:match("## Version:%s*([^\r\n]+)")
local ctIface = ctToc:match("## Interface:%s*([^\r\n]+)")
print("Chat-Translator " .. tostring(ctVersion) .. "   Interface: " .. tostring(ctIface))
local myToc = readFile(projRoot .. "/" .. ADDON .. "/" .. ADDON .. ".toc") or ""
local myIface = myToc:match("## Interface:%s*([^\r\n]+)")
okp(myIface == ctIface, "Interface do .toc igual à do Chat-Translator (" .. tostring(myIface) .. ")", true)

local CORE = { "Core/Namespace.lua", "Locales/Locale.lua", "Core/Utf8.lua", "Core/Script.lua", "Core/Engine.lua" }
local listed = {}
for line in ctToc:gmatch("[^\r\n]+") do
  if not line:find("^#") and line:find("%.lua%s*$") then listed[#listed + 1] = (line:gsub("\\", "/"):gsub("%s+$", "")) end
end
for _, f in ipairs(CORE) do
  local found = false
  for _, l in ipairs(listed) do if l == f then found = true end end
  okp(found, "o núcleo ainda tem " .. f)
end
-- arquivo novo ANTES de Engine.lua pode ser algo de que o motor precisa (os testes só carregam os de CORE)
for _, l in ipairs(listed) do
  if l == "Core/Engine.lua" then break end
  local known = false
  for _, f in ipairs(CORE) do if f == l then known = true end end
  okp(known, "arquivo do núcleo antes de Engine.lua conhecido pelos testes: " .. l, true)
end

-- 2. Carregar o núcleo e os pacotes
local ns = {}
for _, file in ipairs(CORE) do
  local ok, err = pcall(run, ctRoot .. "/ChatTranslator/" .. file, "ChatTranslator", ns)
  okp(ok, "carrega " .. file .. (ok and "" or (": " .. tostring(err))))
end
local CT = rawget(_G, "ChatTranslator")
if not okp(type(CT) == "table", "global ChatTranslator") then os.exit(1) end
CT.Print = function() end
for _, pk in ipairs(PACKS) do
  local toc = readFile(ctRoot .. "/" .. pk .. "/" .. pk .. ".toc")
  if okp(toc ~= nil, "pacote " .. pk) then
    for line in toc:gmatch("[^\r\n]+") do
      if not line:find("^#") and line:find("%.lua%s*$") then
        local ok, err = pcall(run, ctRoot .. "/" .. pk .. "/" .. line:gsub("\\", "/"):gsub("%s+$", ""), pk, {})
        if not ok then okp(false, "carrega " .. pk .. "/" .. line .. ": " .. tostring(err)) end
      end
    end
  end
end

-- 3. API do núcleo
local function path(root, dotted)
  local v = root
  for part in dotted:gmatch("[^%.]+") do
    if type(v) ~= "table" then return nil end
    v = v[part]
  end
  return v
end
for _, item in ipairs(API) do
  local name, kind, soft = item[1], item[2], item[3]
  local v = path(CT, name)
  okp(type(v) == kind, "ChatTranslator." .. name .. " é " .. kind .. (v ~= nil and type(v) ~= kind and (" (agora " .. type(v) .. ")") or ""), soft)
end

-- 4. Tabelas do pacote de idioma e o formato delas
for lang, tables in pairs(PACK_TABLES) do
  local D = CT.Data and CT.Data.Get and CT.Data.Get(lang)
  if okp(type(D) == "table", "Data.Get(\"" .. lang .. "\")") then
    for _, item in ipairs(tables) do
      local name, kind, sample, soft = item[1], item[2], item[3], item[4]
      local v = D[name]
      local good = type(v) == kind
      if good and sample and kind == "table" then
        -- confere o formato com uma amostra conhecida: key -> padrão Lua que o valor deve seguir
        for k, pat in pairs(sample) do
          if type(v[k]) ~= "string" or not v[k]:find(pat) then
            good = false
            print("       " .. name .. "[\"" .. k .. "\"] = " .. tostring(v[k]) .. "   (esperado: " .. pat .. ")")
          end
        end
      end
      okp(good, lang .. ": D." .. name .. " (" .. kind .. ")", soft)
    end
  end
end

-- 5. Engine.Translate: assinatura e estatísticas usadas pelos complementos
local E = CT.Engine
if E and type(E.Translate) == "function" then
  for _, t in ipairs(TRANSLATE_SAMPLES) do
    local ok, out, st = pcall(E.Translate, t[1], t[2], t[3])
    okp(ok and type(out) == "string" and type(st) == "table",
      string.format("Translate(%q, %s, %s) -> texto, stats   [%s]", t[1], t[2], t[3], ok and tostring(out) or tostring(out)))
    if ok and type(st) == "table" then
      for _, field in ipairs(STATS_FIELDS) do
        okp(st[field[1]] ~= nil and type(st[field[1]]) == field[2], "  stats." .. field[1] .. " (" .. field[2] .. ")", field[3])
      end
    end
  end
  if NEEDS_TOKENIZE then
    local ok, toks = pcall(E.Tokenize, "olá mundo 42", false, true)
    local good = ok and type(toks) == "table" and type(toks[1]) == "table"
      and toks[1].kind == "word" and toks[1].text == "olá" and toks[1].script ~= nil
    okp(good, "Engine.Tokenize devolve {kind, text, script}")
  end
end

-- 6. As chamadas do Chat-Translator passam por Engine.Translate na hora (é isso que permite envolver a função).
-- Se alguma parte guardar a função numa variável local ao carregar, o complemento deixa de ser chamado ali.
for _, f in ipairs(listed) do
  local src = readFile(ctRoot .. "/ChatTranslator/" .. f) or ""
  local cached = src:match("local%s+[%w_]+%s*=%s*[%w_%.]*Engine%.Translate%s*[\r\n]")
  okp(not cached, f .. " não guarda Engine.Translate numa variável local")
end

print(string.format("\n%s  (%d faltando, %d avisos)", bad == 0 and "compatível" or "INCOMPATÍVEL", bad, warn))
os.exit(bad == 0 and 0 or 1)
