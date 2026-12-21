---
name: ajustar-regras
description: Use quando o inglês de saída (tradução X→en) ainda sai com erro de gramática, quando uma regra deste complemento muda inglês que já estava certo (falso positivo), quando o usuário pedir uma regra nova de gramática do inglês, ou quando a correção ortográfica do inglês recebido (en→X) corrige errado, deixa de corrigir um erro ou muda uma palavra certa. Ensina onde a regra entra (Fix.lua / Spell.lua), como usar as listas de Data/Words.lua e Data/Typos.lua e como provar que não há falsos positivos.
---

# Corrigir ou adicionar uma regra de gramática do inglês

## 1. Reproduzir

- **Só a regra:** escreva um script no scratchpad que carregue `Data/Words.lua` e `Fix.lua` (como a parte 1 de `tests/test.lua`) e imprima `Fix.Apply(frase)`, que devolve o texto e as regras usadas.
- **Ponta a ponta:** traduza com o pacote (pt ou es) e veja `stats.beforeGrammar` e `stats.grammar`.
- **No jogo:** `/ctgram teste <frase>`.

## 2. Onde a regra entra

- **`Fix.lua`:**
  - As regras rodam **na ordem em que são declaradas**, e cada uma repete até estabilizar (limite `MAX_STEPS = 40`).
  - A ordem importa. Por exemplo, will-go precisa vir antes de preposicao, para "I'll go to home" → "I'll go home".
  - Use os ajudantes: `before`, `after`, `set`, `remove` (que preservam maiúsculas), `baseOf`, `third`, `auxish`, `verbish`, `vowelSound`.
  - Use também os limites `sb` (frase) e `cb` (oração) de cada palavra.
  - Trechos opacos (links, cores, `{}`, `[]`, `<>`) já são protegidos pelo tokenizador: não os toque.
- **`Data/Words.lua`:**
  - Listas e exceções. Antes de criar uma regra, veja se basta uma palavra numa lista (`VERBS`, `IRREGULAR`, `PERSON_PRED`, `NOUNISH`, `SAME_PAST`, `DEDUPE`…).
  - Muitas exceções existem por falsos positivos reais. Não as remova sem rodar o corpus:
    - "back", "last" e "rage" fora de `VERBS`;
    - "in", "on", "is" e "at" fora de `DEDUPE`;
    - `INDEF` reduzida;
    - "for nothing"; "how about"; "something like that".

Lembre que a saída X→en é **pivô** para linhas recebidas. Uma regra que estraga inglês correto prejudica todos os idiomas. Por isso, na dúvida, a regra não age.

## 3. Testar

1. Em `tests/test.lua`, acrescente:
   - o caso que motivou a regra (parte 1, resultado exato);
   - pelo menos um caso de inglês correto que não pode mudar (parte 2).
2. Rode e compare com a referência (salve a saída do corpus antes e depois e faça `diff`):

```
python tests/runlua.py tests/test.lua   - .                                                                 # só regras: 167 ok
python tests/runlua.py tests/test.lua   ../ChatTranslator-0.9.5 . ../Chat-Translator-Spelling-Correction-PT-BR  # 225 ok
python tests/runlua.py tests/corpus.lua ../ChatTranslator-0.9.5 .                                          # referência: 101 de 20.759 (0,49%)
```

- O corpus junta inglês **escrito por gente** de todos os pacotes. Toda mudança nele é suspeita.
- Revise cada linha nova do diff. Classifique como melhoria real ou falso positivo, e corrija os falsos positivos com uma exceção ou uma condição.
- Meta: continuar abaixo de ~0,5%, sem nenhum caso que piore o inglês.

Rode também os testes dos complementos PT-BR e ES, que passam por este complemento ponta a ponta.

Mostre ao usuário uma tabela antes → depois com saídas reais.

## 4. Ortografia do inglês recebido (Spell.lua)

**Reproduzir:**
- `Spell.CorrectWord(D, palavra)` com o pacote de destino (`ChatTranslator.Data.Get("pt")`);
- ou `Engine.Translate(frase, "en", "pt")`, olhando `st.spellEN` e `st.beforeSpellEN`.

Antes de chamar `CorrectWord` sozinho, chame uma vez `Spell.Fix("x", D, {"x"}, Engine.EN_IRREGULAR)`, que é o que configura `EN_IRREGULAR` (o `tests/spell.lua` faz isso).

**Onde mexer:**

| Problema | Onde |
|---|---|
| Erro comum que a edição de 1 letra não acha ou acha errado ("becuase", "definately", "dont") | `Data/Typos.lua` → `FIX`. A correção precisa ser traduzível pelo pacote, senão é ignorada |
| Palavra inglesa certa sendo "corrigida" ("form" → "from", "else" → "ele") | `Data/Typos.lua` → `VALID`. Escreva à mão; **nunca** copie listas dos dados do Chat-Translator (licença CC BY-SA) |
| Nome do jogo sendo corrigido | `VALID`. Se for nome com maiúscula, veja a detecção de nomes em `Spell.Fix` |
| Empate decidido errado ("bos" → "box") | `Data/Typos.lua` → `COMMON` (palavras frequentes ganham +30 de peso) |
| Risada ou interjeição sendo corrigida | `Data/Typos.lua` → `LAUGH` (padrões Lua) |
| Tipo de erro ou proteção (sufixo, primeira letra, vogal, empate) | `Spell.lua` → `candidates` / `correctWord`. Os fatores (`F_SWAP`, `F_DOUBLE`, …) e as proteções estão documentados no topo do arquivo |

**Medir.** Toda mudança em `Spell.lua` ou `Typos.lua` passa por:

```
python tests/runlua.py tests/spell.lua ../ChatTranslator-0.9.5 . pt 42        # e 7, 2026; e es 42
python tests/runlua.py tests/spell.lua ../ChatTranslator-0.9.5 . pt frases     # e es, de, fr, it, ru, pl
python tests/runlua.py tests/test.lua  ../ChatTranslator-0.9.5 . ../Chat-Translator-Spelling-Correction-PT-BR
```

- **Referência:** estresse ~81% certo, 3–4% errado; falsos positivos ~3%; frases ≤ 7 mudanças fora da lista por idioma.
- **Critério:** não aumentar o "errado", os falsos positivos nem as mudanças em frases corretas.
- Prefira deixar uma palavra sem correção a arriscar trocar uma palavra certa. Use `iguais` para ver o que ficou sem correção e `lista` para ver as correções da `FIX`.

## 5. Depois

Para publicar, use a skill `nova-versao`. O CHANGELOG deste projeto é em **English, Português e Español**.
