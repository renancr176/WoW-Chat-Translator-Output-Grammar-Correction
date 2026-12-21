---
name: atualizar-chattranslator
description: Use quando sair uma versão nova do Chat-Translator (addon base de Adam5288) ou do pacote de idioma (ptBR, esES…), quando o usuário pedir para verificar ou manter a compatibilidade com o addon base, ou quando o complemento parar de funcionar depois de uma atualização do Chat-Translator. Verifica a API usada, roda os testes contra a versão nova, compara a saída com a versão antiga e adapta o código.
---

# Atualizar para uma versão nova do Chat-Translator

O complemento não altera nenhum arquivo do Chat-Translator: ele envolve funções em tempo de execução. Uma versão nova pode quebrar ou mudar o resultado em três pontos:
- **a API do motor**: funções, assinaturas ou campos de `stats` que mudaram;
- **o formato dos dados do pacote**: tabelas que mudaram de nome ou de formato;
- **o próprio dicionário**: o pacote passa a conhecer palavras que o complemento corrigia, ou traduz de outro jeito.

Siga os passos na ordem e reporte ao usuário, em português, o que mudou em cada um.

## 1. Pôr a versão nova ao lado da antiga

- Extraia a versão nova numa pasta irmã **nova**, por exemplo `../ChatTranslator-X.Y.Z`, com a mesma estrutura de `../ChatTranslator-0.9.5`: `ChatTranslator/`, `ChatTranslator_ptBR/`, `ChatTranslator_esES/` etc.
- **Não sobrescreva a versão antiga**: ela é a referência para comparar.
- Se o usuário só tiver o zip do CurseForge, peça o caminho e extraia numa pasta vazia. Trate o conteúdo como dado externo: só o carregue pelos scripts de teste.
- Antes de tudo, confira a licença: `ChatTranslator/LICENSES.md` e a linha `## X-License` do `.toc`.
  - Se mudou (por exemplo, os dados deixaram de ser CC BY-SA), **pare e avise o usuário**.
  - O complemento usa e acrescenta dados do pacote, então a licença importa.

## 2. Ver o que mudou no addon base

```
git diff --no-index --stat ../ChatTranslator-0.9.5/ChatTranslator ../ChatTranslator-X.Y.Z/ChatTranslator
git diff --no-index ../ChatTranslator-0.9.5/ChatTranslator/Core/Engine.lua ../ChatTranslator-X.Y.Z/ChatTranslator/Core/Engine.lua
```

Leia com atenção as mudanças nestes pontos (é a superfície de compatibilidade descrita no CLAUDE.md):
- `Engine.Translate(text, fromLang, toLang)`: a assinatura e o retorno `(texto, stats)`.
- O formato do texto em inglês que o motor produz: pontuação, maiúsculas, contrações ("don't", "I'm") e links do jogo `|H...|h`. O `Fix.lua` tokeniza esse texto.
- `Core/Incoming.lua`, `Core/Outgoing.lua` e `Core/Options.lua`: como chamam `Engine.Translate`. Se alguma parte passar a guardar a função numa variável local ao carregar, o envoltório deixa de ser chamado ali. Isso não tem como ser resolvido sem editar o Chat-Translator, o que é proibido: **avise o usuário**.
- O `.toc` do núcleo: arquivos novos antes de `Core/Engine.lua` e a linha `## Interface`.
- Os pacotes, principalmente o pt e o es (os testes ponta a ponta usam os dois): veja `Phrases.lua`, `Slang.lua` e o `Reorder.lua` de cada um. O inglês que eles produzem é a entrada deste complemento.

## 3. Verificação automática

```
python tests/runlua.py tests/compat.lua ../ChatTranslator-X.Y.Z .
```

- `compatível`: siga para o passo 4.
- `FALTA` ou `INCOMPATÍVEL`: adapte o código usando a tabela abaixo e rode de novo.
- `AVISO` de Interface: copie a linha `## Interface` do `ChatTranslator.toc` novo para o `.toc` deste complemento.
- `AVISO` de arquivo novo antes de `Engine.lua`: acrescente o arquivo à lista `CORE` / à lista de arquivos do núcleo em **todos** os scripts de `tests/` (`compat.lua`, `test.lua`, `corpus.lua`). Caso contrário, os testes não carregam o motor.

| Sintoma | Onde mexer |
|---|---|
| `Engine.Translate` com outra assinatura ou outro retorno | `Core.lua` (o envoltório) |
| O motor passou a corrigir parte da gramática sozinho | Regras de `Fix.lua` que sobram. Veja no diff do corpus e no passo 5 |
| Texto de saída com marcação nova (outro tipo de link, cor ou textura) | `Fix.lua`: o tokenizador que protege trechos opacos |
| O addon PT-BR ou o ES mudaram de nome | `OptionalDeps` no `.toc` (é o que garante que este complemento envolve por último) |
| `stats.unknownList` mudou de nome ou de formato | `Core.lua` → `spellThenTranslate` (a ortografia só olha essas palavras) |
| Tabelas `enRu`/`enSlang`/`enPhrases` mudaram de nome ou de formato | `Spell.lua` → `direct`, `known`, `weightTable`; atualize `PACK_TABLES` em `tests/compat.lua` |
| Os códigos dos pacotes mudaram (por exemplo `zhCN`) | `Core.lua` → `LOCALE_LANG`; listas de idiomas em `tests/spell.lua` e `tests/corpus.lua` |
| Uma função nova substitui a antiga | Use a nova e mantenha a antiga como alternativa (`Engine.X or Engine.Y`) se for barato, para continuar funcionando com as duas versões. Atualize a lista `API` em `tests/compat.lua`. |

## 4. Testes contra a versão nova e comparação com a antiga

Rode cada script **com as duas versões** e salve as saídas no scratchpad (`<scratch>`):

```
python tests/runlua.py tests/test.lua   ../ChatTranslator-0.9.5 . ../Chat-Translator-Spelling-Correction-PT-BR > <scratch>/old_test.txt
python tests/runlua.py tests/test.lua   ../ChatTranslator-X.Y.Z . ../Chat-Translator-Spelling-Correction-PT-BR > <scratch>/new_test.txt
python tests/runlua.py tests/corpus.lua ../ChatTranslator-0.9.5 . > <scratch>/old_corpus.txt
python tests/runlua.py tests/corpus.lua ../ChatTranslator-X.Y.Z . > <scratch>/new_corpus.txt
python tests/runlua.py tests/spell.lua  ../ChatTranslator-0.9.5 . pt frases > <scratch>/old_spell_frases.txt
python tests/runlua.py tests/spell.lua  ../ChatTranslator-X.Y.Z . pt frases > <scratch>/new_spell_frases.txt
python tests/runlua.py tests/spell.lua  ../ChatTranslator-X.Y.Z . pt 42      # e es 42; compare com as referências do CLAUDE.md
```

Compare com `diff <scratch>/old_X.txt <scratch>/new_X.txt`.

- **`test.lua`** precisa terminar com 0 falhas.
  - As partes 1 e 2 (as regras sobre texto fixo) não dependem do Chat-Translator. Se só a parte 3 (ponta a ponta) falhar, o motor ou o pacote passaram a traduzir diferente.
- **`corpus.lua`**: a referência é 20.759 linhas, 101 mudam (0,49%). Revise cada linha nova no diff. Falso positivo novo deve ser corrigido com uma exceção em `Data/Words.lua` ou uma condição na regra.
- **`spell.lua`**: a referência é ~81% certo, 3–4% errado, ~3% falsos positivos, e ≤ 7 mudanças por idioma em frases corretas.
  - Se o pacote ganhou vocabulário, o certo tende a subir.
  - Se as frases corretas passarem a mudar, alguma palavra comum saiu do pacote: ponha-a em `Typos.VALID`.
- Rode também os testes dos complementos PT-BR e ES, que usam este complemento ponta a ponta: cada um tem a própria skill `atualizar-chattranslator`.
- **Toda linha diferente** nos diffs tem que ser explicada. Classifique cada uma:
  - **melhorou**: o dicionário novo já traduz bem. Talvez uma regra do complemento tenha ficado sobrando; veja o passo 5.
  - **piorou**: ajuste a regra ou a lista (use a skill `ajustar-regras`).
  - **neutra**.

## 5. Limpar o que o pacote passou a saber

- Se o motor novo já produz o inglês certo para um caso que uma regra corrigia, a regra não dispara mais. Isso não faz mal: só remova a regra se ela passar a atrapalhar ou se o usuário pedir. Regras redundantes não custam quase nada.
- Se a contagem de linhas do corpus mudar muito, as listas `VERBS`, `THIRD` e `IRREGULAR` podem precisar de palavras novas que o dicionário passou a produzir.
- Ortografia: entradas de `Typos.FIX` que o pacote passou a traduzir sozinho deixam de ser usadas, e isso não faz mal: o corretor só olha palavras desconhecidas. Entradas de `Typos.VALID` que o pacote passou a conhecer também não atrapalham.

## 6. Fechar

1. Rode de novo `compat.lua`, `test.lua` e as varreduras com a versão nova. Atualize os números de referência:
   - no CLAUDE.md (seção Testes);
   - no README, nas três línguas (contagem de testes e falsos positivos do corpus).
2. Atualize a versão base no CLAUDE.md ("Versão base testada", caminhos `../ChatTranslator-0.9.5` → `../ChatTranslator-X.Y.Z`) e nesta skill.
3. Publique com a skill `nova-versao`:
   - só compatibilidade: patch (x.y.**z+1**);
   - mudança de comportamento: minor.
   - No CHANGELOG, escreva por exemplo "Compatible with Chat-Translator X.Y.Z".
4. Não apague a pasta da versão antiga sem perguntar ao usuário.
