---
name: ajustar-regras
description: Use quando o inglês de saída (tradução X→en) ainda sai com erro de gramática, quando uma regra deste complemento muda inglês que já estava certo (falso positivo), ou quando o usuário pedir uma regra nova de gramática do inglês. Ensina onde a regra entra em Fix.lua, como usar as listas de Data/Words.lua e como provar no corpus que não há falsos positivos.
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
python tests/runlua.py tests/test.lua   ../ChatTranslator-0.9.5 . ../Chat-Translator-Spelling-Correction-PT-BR  # 209 ok
python tests/runlua.py tests/corpus.lua ../ChatTranslator-0.9.5 .                                          # referência: 101 de 20.759 (0,49%)
```

- O corpus junta inglês **escrito por gente** de todos os pacotes. Toda mudança nele é suspeita.
- Revise cada linha nova do diff. Classifique como melhoria real ou falso positivo, e corrija os falsos positivos com uma exceção ou uma condição.
- Meta: continuar abaixo de ~0,5%, sem nenhum caso que piore o inglês.

Rode também os testes dos complementos PT-BR e ES, que passam por este complemento ponta a ponta.

Mostre ao usuário uma tabela antes → depois com saídas reais.

## 4. Depois

Para publicar, use a skill `nova-versao`. O CHANGELOG deste projeto é em **English, Português e Español**.
