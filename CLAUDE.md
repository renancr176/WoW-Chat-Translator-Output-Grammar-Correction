# Chat-Translator - Output Grammar Correction

Complemento **não oficial** do addon de WoW **Chat-Translator** (de Adam5288), um tradutor de chat offline que usa dicionário.
Ele corrige a **gramática do inglês que sai** de qualquer tradução X→en ("he don't know" → "he doesn't know", "I want go" → "I want to go"), para que a mensagem enviada fique mais confiável.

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
   - As estatísticas (`stats`) do motor não podem mudar, exceto `stats.grammar` e `stats.beforeGrammar`.
   - Toda regra nova precisa de testes negativos e de passar pelo `tests/corpus.lua`, com falsos positivos abaixo de ~0,5%.
5. Sem linha `## Author` no `.toc`. Nunca coloque o e-mail do usuário em arquivos, commits ou serviços externos.
6. Commit e push só quando o usuário pedir. Mensagem de commit em inglês.

## Arquitetura

Ordem do `.toc`: `Data\Words.lua`, `Fix.lua`, `Core.lua`.

| Arquivo | Papel |
|---|---|
| `Core.lua` | Envolve `Engine.Translate` (a flag `Engine.GrammarENInstalled` impede instalar duas vezes). |
| | Só age quando `toLang == "en"`, `fromLang ~= "en"` e a saída difere da entrada. |
| | Guarda um cache de 2.000 entradas e preenche `stats.grammar` (regras usadas) e `stats.beforeGrammar`. |
| | DB: `ChatTranslatorGrammarDB`. Comando `/ctgram on\|off\|teste <frase>`. Mensagens em PT para clientes ptBR/ptPT, EN para os demais. |
| `Fix.lua` | `Fix.Apply(s) -> texto, regrasUsadas`. |
| | O tokenizador protege links `\|H..\|h..\|h`, texturas, cores, `{}`, `[]` e `<>`. |
| | `parse` marca o limite de frase (`sb`) e de oração (`cb`). Os ¿ ¡ do espanhol são removidos antes. `MAX_STEPS = 40`. |
| | Regras, **a ordem importa**: repetida, will-go (antes de preposicao), preposicao, idade-ter-que, concordancia, terceira-pessoa, forma-base, infinitivo-to, negativa-dupla, anymore, a-lot, comparativo, sujeito-it, artigo-papel, a-an, pergunta-indireta, pergunta. |
| `Data/Words.lua` | Listas do inglês, como `VERBS` (sem back, last e rage), `THIRD`, `IRREGULAR`, `SUBJ`, `INDEF`, `SAME_PAST`, `MODAL`, `ROLES`, `PERSON_PRED`, `DEDUPE`, `WANT_TO`/`NOUNISH` etc. |
| | Muitas exceções existem por causa de falsos positivos achados no corpus (por exemplo "something like that", "he quit", "an hr"). Antes de mexer numa lista, rode o corpus. |

## O que este complemento usa do Chat-Translator (superfície de compatibilidade)

- `ChatTranslator.Engine.Translate(text, from, to) -> out, stats`, chamado pelo campo na hora da chamada.
- Nos testes, também `Data.Get` e, dos pacotes pt e es, as tabelas `slang`, `phrases` e `enPhrases` (o corpus junta o inglês delas).
- `tests/compat.lua` confere tudo isso.

O complemento depende muito pouco do motor. Uma versão nova do Chat-Translator costuma afetar só **o inglês que o motor produz**: regras podem passar a agir ou a sobrar. Por isso a parte importante da atualização é comparar o corpus.

## Testes

Use Python 3 + `pip install lupa` (LuaJIT, com a semântica do Lua 5.1) e rode tudo via `tests/runlua.py`.

```
python tests/runlua.py tests/compat.lua ../ChatTranslator-0.9.5 .                                           # compatibilidade
python tests/runlua.py tests/test.lua   ../ChatTranslator-0.9.5 . ../Chat-Translator-Spelling-Correction-PT-BR   # 209 ok, 0 falhas
python tests/runlua.py tests/test.lua   - .                                                                  # só as regras, sem o Chat-Translator (167 ok)
python tests/runlua.py tests/corpus.lua ../ChatTranslator-0.9.5 .                                           # 20.759 linhas, 101 mudam (0,49%), todas revisadas
python build.py                                                                                              # dist/Chat-Translator-Output-Grammar-Correction-<versão>.zip
```

O `test.lua` tem três partes:
1. Correções.
2. Inglês correto que não pode mudar.
3. Ponta a ponta com os pacotes pt (mais o addon PT-BR) e es.

Para comparar antes/depois: salve a saída do corpus em arquivos e use `diff`.

## Convenções

- Comentários em português.
- O README tem a seção principal em **English**, depois **Português** e **Español**.
- O `CHANGELOG.md` tem **English**, **Português** e **Español** em cada versão (é o único da família com as três línguas).
- A versão fica no `## Version` do `.toc` (semver). A linha `## Interface` é a mesma do Chat-Translator. O `dist/` fica fora do git.

## Skills deste projeto

- `atualizar-chattranslator`: saiu uma versão nova do Chat-Translator; verificar a compatibilidade e o efeito no inglês produzido.
- `nova-versao`: publicar uma versão (versão no `.toc`, CHANGELOG em 3 línguas, README, testes, zip, commit/push, CurseForge).
- `ajustar-regras`: corrigir ou adicionar uma regra de gramática do inglês sem criar falsos positivos.
