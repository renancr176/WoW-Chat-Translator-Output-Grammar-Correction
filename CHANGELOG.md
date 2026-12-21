# Changelog

## 0.3.0

**English**
- New: spelling fix of the English other players type, before Chat-Translator translates it into your language (English → any language). A typo is not in the dictionary, so the word used to stay untranslated:
  - "can you hlep me with this qeust?" → Portuguese "pode me ajudar com essa quest?" (before: "você pode hlep me com isso qeust?")
  - "the tnak died agian" → Spanish "el tanque murió otra vez" (before: "el tnak murió agian")
- It only fixes words the dictionary did not know, only accepts a correction your language pack can translate, and only counts likely typing mistakes (swapped letters, neighbouring key, doubled or missing letter). There is also a short list of common misspellings ("recieve", "becuase", "teh", "dont"). Names, acronyms, laughter and words in your own language are left alone.
- Stress test with 2,000 random typos: about 81% fixed correctly, 3–4% fixed to a different word. Over 21,593 correct English sentences, 3 to 7 change per language.
- `/ctgram spell` turns it on/off. `/ctgram test` also shows the spelling fix.

**Português**
- Novo: correção ortográfica do inglês que outros jogadores digitam, antes de o Chat-Translator traduzir para o seu idioma (inglês → qualquer idioma). Uma palavra com erro não está no dicionário, então ficava sem tradução:
  - "can you hlep me with this qeust?" → "pode me ajudar com essa quest?" (antes: "você pode hlep me com isso qeust?")
  - "the tnak died agian" → em espanhol "el tanque murió otra vez" (antes: "el tnak murió agian")
- Só corrige palavras que o dicionário não conheceu, só aceita uma correção que o pacote do seu idioma traduz, e só erros de digitação prováveis (letras trocadas, tecla vizinha, letra dobrada ou faltando). Há também uma lista curta de erros comuns ("recieve", "becuase", "teh", "dont"). Nomes, siglas, risadas e palavras do seu idioma ficam como estão.
- Teste de estresse com 2.000 erros aleatórios: cerca de 81% corrigidos certo, 3–4% viram outra palavra. Em 21.593 frases em inglês correto, mudam de 3 a 7 por idioma.
- `/ctgram ortografia` liga/desliga. `/ctgram teste` também mostra a correção ortográfica.

**Español**
- Nuevo: corrección ortográfica del inglés que escriben otros jugadores, antes de que Chat-Translator lo traduzca a tu idioma (inglés → cualquier idioma). Una palabra con errata no está en el diccionario y se quedaba sin traducir:
  - "the tnak died agian" → "el tanque murió otra vez" (antes: "el tnak murió agian")
  - "she is the best heeler in the guild" → "ella es el mejor sanador en la hermandad" (antes: "ella es el mejor heeler en la hermandad")
- Solo corrige palabras que el diccionario no conocía, solo acepta una corrección que el paquete de tu idioma sabe traducir, y solo erratas probables (letras invertidas, tecla vecina, letra doble o que falta). También hay una lista corta de errores comunes ("recieve", "becuase", "teh", "dont"). Los nombres, las siglas, las risas y las palabras de tu idioma no se tocan.
- Prueba de estrés con 2.000 erratas aleatorias: cerca del 81 % se corrige bien y el 3–4 % se cambia por otra palabra. En 21.593 frases en inglés correcto cambian de 3 a 7 por idioma.
- `/ctgram spell` lo activa/desactiva. `/ctgram test` también muestra la corrección ortográfica.

## 0.2.0

**English**
- New rule: adds the missing "to" before an infinitive ("I want go" → "I want to go", "I managed do" → "I managed to do", "I'm going kill him" → "I'm going to kill him"). Phrases where the word is a noun stay as they are: "I need help", "need heal", "need kick", "need res", "need roll".
- New icon: the Chat-Translator logo with a "GRAMMAR" banner.
- 209 tests. Over the 20,759 English lines in Chat-Translator's dictionaries, the share of lines that change is still 0.49%.

**Português**
- Regra nova: põe o "to" que falta antes do infinitivo ("I want go" → "I want to go", "I managed do" → "I managed to do", "I'm going kill him" → "I'm going to kill him"). Expressões em que a palavra é substantivo ficam como estão: "I need help", "need heal", "need kick", "need res", "need roll".
- Ícone novo: o logo do Chat-Translator com uma faixa "GRAMMAR".
- 209 testes. Nas 20.759 linhas em inglês dos dicionários do Chat-Translator, a parcela de linhas que mudam continua em 0,49%.

**Español**
- Regla nueva: añade el "to" que falta antes del infinitivo ("I want go" → "I want to go", "I managed do" → "I managed to do", "I'm going kill him" → "I'm going to kill him"). Las expresiones en las que la palabra es un sustantivo quedan como están: "I need help", "need heal", "need kick", "need res", "need roll".
- Icono nuevo: el logo de Chat-Translator con una franja "GRAMMAR".
- 209 pruebas. En las 20.759 líneas en inglés de los diccionarios de Chat-Translator, la parte de líneas que cambian sigue en el 0,49 %.

## 0.1.0

**English**
- First release. Fixes the grammar of the English that Chat-Translator produces, from any source language:
  - verb agreement ("He come" → "He comes", "they is" → "they are")
  - questions ("You can help me?" → "Can you help me?", "Where you are?" → "Where are you?")
  - indirect questions ("where is the vendor" → "where the vendor is")
  - double negatives, articles (a/an, "need tank" → "need a tank") and comparatives ("the more hard" → "the hardest")
  - common expressions ("I have 20 years" → "I am 20 years old", "has that tank" → "has to tank") and prepositions
- Never changes item links, textures, colors, raid markers or text in brackets.
- If a rule fails in game, the addon turns itself off for the session and chat keeps the original translation.
- Commands: `/ctgram on | off | test <English sentence>`.

**Português**
- Primeira versão. Corrige a gramática do inglês que o Chat-Translator produz, de qualquer idioma de origem:
  - concordância verbal ("He come" → "He comes", "they is" → "they are")
  - perguntas ("You can help me?" → "Can you help me?", "Where you are?" → "Where are you?")
  - pergunta indireta ("where is the vendor" → "where the vendor is")
  - negativa dupla, artigos (a/an, "need tank" → "need a tank") e comparativos ("the more hard" → "the hardest")
  - expressões comuns ("I have 20 years" → "I am 20 years old", "has that tank" → "has to tank") e preposições
- Nunca altera links de item, texturas, cores, marcadores de raide ou textos entre colchetes.
- Se uma regra der erro no jogo, o addon se desliga na sessão e o chat continua com a tradução original.
- Comandos: `/ctgram on | off | teste <frase em inglês>`.

**Español**
- Primera versión. Corrige la gramática del inglés que produce Chat-Translator, desde cualquier idioma de origen:
  - concordancia verbal ("He come" → "He comes", "they is" → "they are")
  - preguntas ("You can help me?" → "Can you help me?", "Where you are?" → "Where are you?")
  - preguntas indirectas ("where is the vendor" → "where the vendor is")
  - doble negación, artículos (a/an, "need tank" → "need a tank") y comparativos ("the more hard" → "the hardest")
  - expresiones comunes ("I have 20 years" → "I am 20 years old", "has that tank" → "has to tank") y preposiciones
- Nunca modifica enlaces de objetos, texturas, colores, marcas de banda ni texto entre corchetes.
- Si una regla falla en el juego, el addon se desactiva durante la sesión y el chat sigue con la traducción original.
- Comandos: `/ctgram on | off | test <frase en inglés>`.
