# Chat-Translator - Output Grammar Correction

Complemento **não oficial** do addon de WoW **Chat-Translator** (de Adam5288), um tradutor de chat offline que usa dicionário.
Ele faz duas coisas:
- corrige a **gramática do inglês que sai** de qualquer tradução X→en ("he don't know" → "he doesn't know", "I want go" → "I want to go"), para que a mensagem enviada fique mais confiável;
- corrige a **ortografia do inglês que outros jogadores digitam**, antes da tradução en→X para qualquer idioma ("can you hlep me with this qeust?" → "pode me ajudar com essa quest?"). Uma palavra com erro não está no dicionário e ficava sem tradução.

- **Dono:** renancr176 (GitHub). Ele é brasileiro e joga só **WoW Forever** (Interface 16001). **Responda em português.**
- **Repositório:** https://github.com/renancr176/WoW-Chat-Translator-Output-Grammar-Correction (branch `main`).
- **Versão base testada:** Chat-Translator **0.9.5**. A cópia dela fica na pasta irmã `../ChatTranslator-0.9.5`.
- **Família.** Os três projetos ficam em pastas irmãs no Desktop e cada um tem o próprio CLAUDE.md:
  - `Chat-Translator-Spelling-Correction-PT-BR`
  - `Chat-Translator-Spelling-Correction-ES`
  - `Chat-Translator-Output-Grammar-Correction` (este)
- **Ordem de carga:** este `.toc` tem `OptionalDeps: Chat-Translator-Spelling-Correction-PT-BR, Chat-Translator-Spelling-Correction-ES`. Assim ele envolve `Translate` **por último** e corrige o texto final. Não remova isso.

## Regras que não se quebram

1. **Nunca editar, copiar ou redistribuir código ou Media do Chat-Translator.**
   - O código e o Media dele são *All Rights Reserved*. Só os `Data` dos pacotes são CC BY-SA 4.0 / MPL 2.0.
   - O complemento envolve `ChatTranslator.Engine.Translate` em tempo de execução.
2. O logo original não vai para o git.
   - `Media/logo.*` é o logo do Chat-Translator com a faixa "GRAMMAR" (verde e azul-escuro), gerado por `tools/make_logo.py`.
   - Esse uso do logo depende de permissão do autor.
3. **Um erro nunca pode quebrar o chat.** O complemento usa `pcall`. Em caso de erro, desliga na sessão e devolve a tradução sem correção.
4. **Nunca estragar inglês correto.**
   - A saída X→en também é **pivô** para linhas recebidas (o `Incoming.lua` do Chat-Translator faz X→en→idioma do jogador).
   - Em X→en, as estatísticas (`stats`) do motor não podem mudar, exceto `stats.grammar` e `stats.beforeGrammar`.
   - Em en→X, a correção ortográfica traduz de novo o texto corrigido, então as `stats` mudam **de propósito** (mais palavras conhecidas). Ela preenche `stats.spellEN` (lista `{de, para, como}`) e `stats.beforeSpellEN`.
   - Toda regra nova precisa de testes negativos e de passar pelo `tests/corpus.lua`, com falsos positivos abaixo de ~0,5%.
   - **Na ortografia, na dúvida a palavra fica como foi digitada.** Mudar uma palavra certa (um nome, uma palavra rara) estraga a frase. Um erro que fica sem correção só deixa a palavra sem tradução, como já era.
5. Sem linha `## Author` no `.toc`. Nunca coloque o e-mail do usuário em arquivos, commits ou serviços externos.
6. Commit e push só quando o usuário pedir. Mensagem de commit em inglês.

## Arquitetura

Ordem do `.toc`: `Data\Words.lua`, `Data\Typos.lua`, `Fix.lua`, `Spell.lua`, `Core.lua`.

| Arquivo | Papel |
|---|---|
| `Core.lua` | Envolve `Engine.Translate` (a flag `Engine.GrammarENInstalled` impede instalar duas vezes). |
| | **Gramática:** só age quando `toLang == "en"`, `fromLang ~= "en"` e a saída difere da entrada. Guarda um cache de 2.000 entradas e preenche `stats.grammar` (regras usadas) e `stats.beforeGrammar`. |
| | **Ortografia** (`spellThenTranslate`): quando `fromLang == "en"` e `toLang ~= "en"`, traduz, pega `stats.unknownList` e chama `Spell.Fix` com o pacote `Data.Get(toLang)`. Se algo mudou, traduz de novo. Tem cache próprio de 2.000 entradas. |
| | `ownWordOf` faz palavras do próprio idioma do pacote (`slang`/`lemmas`/`forms`, com `Utf8.Normalize`) nunca serem tratadas como erro de inglês. |
| | DB: `ChatTranslatorGrammarDB {enabled, spell}`. Comando `/ctgram on\|off\|ortografia (spell)\|teste <frase>`. O `teste` usa o pacote do idioma do cliente (`LOCALE_LANG`; os códigos dos pacotes chineses são `zhCN`/`zhTW`). Mensagens em PT para clientes ptBR/ptPT, EN para os demais. |
| `Fix.lua` | `Fix.Apply(s) -> texto, regrasUsadas`. |
| | O tokenizador protege links `\|H..\|h..\|h`, texturas, cores, `{}`, `[]` e `<>`. |
| | `parse` marca o limite de frase (`sb`) e de oração (`cb`). Os ¿ ¡ do espanhol são removidos antes. `MAX_STEPS = 40`. |
| | Regras, **a ordem importa**: repetida, will-go (antes de preposicao), preposicao, idade-ter-que, concordancia, terceira-pessoa, forma-base, infinitivo-to, negativa-dupla, anymore, a-lot, comparativo, sujeito-it, artigo-papel, a-an, pergunta-indireta, pergunta. |
| `Data/Words.lua` | Listas do inglês, como `VERBS` (sem back, last e rage), `THIRD`, `IRREGULAR`, `SUBJ`, `INDEF`, `SAME_PAST`, `MODAL`, `ROLES`, `PERSON_PRED`, `DEDUPE`, `WANT_TO`/`NOUNISH` etc. |
| | Muitas exceções existem por causa de falsos positivos achados no corpus (por exemplo "something like that", "he quit", "an hr"). Antes de mexer numa lista, rode o corpus. |
| | Todas as palavras destas listas também contam como inglês certo para a ortografia (`Spell.lua` → `isProtected`). |
| `Spell.lua` | `Spell.Fix(text, D, unknown, EN_IRREGULAR, ownWord) -> texto, correções`. Usa `Fix.Parse`/`Fix.Render`, então links e cores ficam protegidos. |
| | Só olha as palavras de `stats.unknownList`. Pula nomes (maiúscula no meio da frase, ou duas palavras com maiúscula seguidas, como "Lich King"), siglas em maiúsculas, palavras com apóstrofo e palavras do idioma do pacote. |
| | `correctWord`, em ordem: lista `Typos.FIX`; risada (`LAUGH`) ou palavra protegida → não mexe; letras repetidas ("pleeease"); candidatos a uma edição. |
| | Vocabulário: o que o pacote traduz (`known`: `enRu`/`enSlang`/`enFunc` + plural, -ed, -ing, `EN_IRREGULAR`). Frequência: quantas vezes a palavra aparece nas `enPhrases` do pacote, +30 se está em `Typos.COMMON`. |
| | Só contam erros de digitação plausíveis: letras trocadas de lugar, letra dobrada, letra a mais vizinha no teclado, letra que faltou, tecla vizinha; vogal por vogal só em palavras de 6+ letras. |
| | Proteções: a última letra não muda se é letra de sufixo (r s d n y); a primeira letra só muda em palavra de 6+ letras ou para uma palavra `COMMON`; consoantes sem vogal com até 4 letras são siglas; 3 letras só viram palavra `COMMON`; empate (2º candidato ≥ 60% do 1º) → não mexe. |
| `Data/Typos.lua` | `FIX` (erros comuns: recieve, becuase, teh, dont → don't, gonna → going to…), `COMMON` (palavras frequentes no chat do jogo), `VALID` (inglês certo que falta nos pacotes e pareceria erro: form, either, else, stats, sunk, faire…), `LAUGH` e `NEAR` (teclado QWERTY). |
| | A lista `VALID` foi escrita à mão, **não** gerada dos dados do Chat-Translator, para não redistribuir dados CC BY-SA. Mantenha assim. |

## O que este complemento usa do Chat-Translator (superfície de compatibilidade)

- `ChatTranslator.Engine.Translate(text, from, to) -> out, stats`, chamado pelo campo na hora da chamada, com `stats.unknownList` (palavras que o motor não traduziu).
- `Data.Get(lang)` para o pacote de destino. Do pacote: `enRu`, `enSlang` (e `enFunc`, se existir), `enPhrases`, `slang`, `lemmas`, `forms`. Nos testes, também `phrases`.
- `Engine.EN_IRREGULAR` (formas irregulares → base) e `Utf8.Normalize`, ambos opcionais.
- `tests/compat.lua` confere tudo isso.

A gramática depende pouco do motor: uma versão nova costuma afetar só **o inglês que o motor produz**, e por isso o que importa na atualização é comparar o corpus. A ortografia depende do **vocabulário inglês dos pacotes**: se um pacote ganhar ou perder palavras, os números de `tests/spell.lua` mudam.

## Testes

Use Python 3 + `pip install lupa` (LuaJIT, com a semântica do Lua 5.1) e rode tudo via `tests/runlua.py`.

```
python tests/runlua.py tests/compat.lua ../ChatTranslator-0.9.5 .                                           # compatibilidade
python tests/runlua.py tests/test.lua   ../ChatTranslator-0.9.5 . ../Chat-Translator-Spelling-Correction-PT-BR   # 225 ok, 0 falhas (sem a pasta do PT-BR, 5 falhas esperadas da parte 3)
python tests/runlua.py tests/test.lua   - .                                                                  # só as regras, sem o Chat-Translator (167 ok)
python tests/runlua.py tests/corpus.lua ../ChatTranslator-0.9.5 .                                           # 20.759 linhas, 101 mudam (0,49%), todas revisadas
python tests/runlua.py tests/spell.lua  ../ChatTranslator-0.9.5 . pt 42 [iguais]                            # ortografia: estresse + falsos positivos
python tests/runlua.py tests/spell.lua  ../ChatTranslator-0.9.5 . pt frases [lista]                         # ortografia sobre 21.593 frases em inglês correto
python build.py                                                                                              # dist/Chat-Translator-Output-Grammar-Correction-<versão>.zip
```

O `test.lua` tem quatro partes:
1. Correções.
2. Inglês correto que não pode mudar.
3. Ponta a ponta com os pacotes pt (mais o addon PT-BR) e es.
4. Ortografia do inglês recebido (en→pt/es), com resultado exato e casos que não podem mudar.

Referências do `tests/spell.lua` (Chat-Translator 0.9.5):
- **pt, seeds 42/7/2026:** ~81% certo, 3–4% errado, ~15% iguais. Falsos positivos: 60 de 2.269 palavras inglesas certas que o pacote não conhece (3%; algumas são da lista `FIX`, como "kinda" → "kind of", o que é esperado).
- **es, seed 42:** 82% certo, 4% errado. Falsos positivos: 68 de 2.122.
- **frases, por idioma:** pt 3, es 5, de 4, fr 2, it 6, ru 0, pl 7 mudanças fora da lista, em 21.593. As que restam são erros reais nos pacotes ("litle bit", "goooo") ou grafia britânica/americana.
- **Desempenho:** ~0,15 ms por palavra desconhecida no LuaJIT (estimativa de ~0,5 ms no Lua do WoW), só para palavras que o dicionário não conhece, e com cache.

Para comparar antes/depois: salve a saída do corpus em arquivos e use `diff`.

## Convenções

- Comentários em português.
- O README tem a seção principal em **English**, depois **Português** e **Español**.
- O `CHANGELOG.md` tem **English**, **Português** e **Español** em cada versão (é o único da família com as três línguas).
- A versão fica no `## Version` do `.toc` (semver). A linha `## Interface` é a mesma do Chat-Translator. O `dist/` fica fora do git.

## Skills deste projeto

- `atualizar-chattranslator`: saiu uma versão nova do Chat-Translator; verificar a compatibilidade e o efeito no inglês produzido.
- `nova-versao`: publicar uma versão (versão no `.toc`, CHANGELOG em 3 línguas, README, testes, zip, commit/push, CurseForge).
- `ajustar-regras`: corrigir ou adicionar uma regra de gramática do inglês, ou ajustar a ortografia do inglês recebido, sem criar falsos positivos.
