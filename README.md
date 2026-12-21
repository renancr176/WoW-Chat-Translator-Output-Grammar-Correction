# Chat-Translator - Output Grammar Correction

**English** · [Português](#português) · [Español](#español)

A companion addon for **Chat-Translator** (World of Warcraft) that fixes the **grammar of the English** produced by the translation.

Chat-Translator translates offline, word by word, so its English comes out with typical mistakes: "He come with us", "Where you are?", "I have 20 years". This addon rewrites the English line before it shows up in chat or is sent.

It only looks at the English text, so it works with **any source language** (Portuguese, Spanish, German, French…). It covers both what you type and other players' messages translated into English.

It also fixes the **spelling of the English other players type**, before it is translated into your language. A typo like "hlep" or "qeust" is not in the dictionary, so the word used to stay untranslated. See [Spelling of received English](#spelling-of-received-english).

## What it fixes

These are real outputs from the Chat-Translator 0.9.5 engine. "Before" is the output without this addon:

| Source | Before | After |
|---|---|---|
| Ele vem com a gente. (pt) | He come with us. | He comes with us. |
| O tank precisa de ajuda. (pt) | The tank need help. | The tank needs help. |
| Ninguém viu nada. (pt) | Nobody saw nothing. | Nobody saw anything. |
| Você pode me ajudar? (pt) | You can help me? | Can you help me? |
| Você quer ir? (pt) | You want to go? | Do you want to go? |
| Onde você está? (pt) | Where you are? | Where are you? |
| O que você quer? (pt) | What you want? | What do you want? |
| Você sabe onde fica o vendedor? (pt) | Do you know where is the vendor? | Do you know where the vendor is? |
| Nós não temos healer. (pt) | We don't have healer. | We don't have a healer. |
| Eu tenho um item épico. (pt) | I have a epic item. | I have an epic item. |
| Esse boss é o mais difícil. (pt) | This boss is the more difficult. | This boss is the most difficult. |
| É mais fácil assim. (pt) | Is more easy like this. | It's easier like this. |
| Ele não está mais no grupo. (pt) | He isn't more in the group. | He isn't in the group anymore. |
| Eu tenho 20 anos. (pt) | I have 20 years. | I am 20 years old. |
| Ele tem que tankar. (pt) | He has that tank. | He has to tank. |
| Ele vai sair do grupo. (pt) | He will leave of the group. | He will leave the group. |
| Eles me ajudaram muito. (pt) | They helped me very. | They helped me a lot. |
| Eles estão esperando você. (pt) | They are waiting you. | They are waiting for you. |
| Depende do grupo. (pt) | Depend of the group. | It depends on the group. |
| ¿Puedes ayudarme con la misión? (es) | ¿You can help me with the quest? | Can you help me with the quest? |
| Este jefe es el más difícil. (es) | This boss is the more hard. | This boss is the hardest. |
| Me voy a casa. (es) | I'm going to house. | I'm going home. |
| Quiero ir a la mazmorra. (es) | I want go to the dungeon. | I want to go to the dungeon. |

### Rules

- **Agreement:** he/she/it + verb with -s; he has / they are / I'm not. After did/doesn't/can the verb goes back to its base form ("didn't went" → "didn't go").
- **Questions:** moves the auxiliary to the front ("you can" → "can you"), adds do/does/did ("you want?" → "do you want?") and fixes where/what/who/how questions.
- **Infinitive:** "I want go" → "I want to go", "managed do" → "managed to do" (but "I need help", "need heal" and "need roll" stay as they are).
- **Indirect questions:** "know where is the vendor" → "know where the vendor is".
- **Double negatives:** "nobody … nothing" → "nobody … anything".
- **Articles:** a/an, and an article before roles and classes ("need tank" → "need a tank", "as evoker" → "as an evoker").
- **Comparatives:** "more easy" → "easier", "the more hard" → "the hardest", "the more difficult" → "the most difficult".
- **Expressions:** age, "has that" → "has to", "two times" → "twice", "anymore", "a lot", and prepositions (leave of, depend of, explain me, wait you, go to home, behind of, kicked of, join in, with he).
- **Spanish:** removes the inverted marks ¿ and ¡ from the English.

Item links, textures, colors, `{rt1}` and text in square brackets are never changed.

## Spelling of received English

When another player writes in English and Chat-Translator translates it into your language, the addon first fixes the English typos. Real outputs (English → Portuguese / Spanish):

| English typed | Before | After |
|---|---|---|
| can you hlep me with this qeust? | você pode hlep me com isso qeust? | pode me ajudar com essa quest? |
| i need a healr for the dungeon | necesito un healr para la mazmorra | necesito un sanador para la mazmorra |
| the tnak died agian | el tnak murió agian | el tanque murió otra vez |
| she is the best heeler in the guild | ella es el mejor heeler en la hermandad | ella es el mejor sanador en la hermandad |
| definately need more dps | definately precisa de mais DPS | definitivamente precisa de mais DPS |
| pleeease help me | pleeease me ajuda | por favor me ajuda |

How it decides:
- It only looks at words the dictionary could not translate.
- It only accepts a correction that your language pack can translate.
- It only counts likely typing mistakes: swapped letters, a neighbouring key on the keyboard, a doubled or missing letter. There is also a short list of common misspellings ("recieve", "becuase", "teh", "dont").
- Common chat words win ties: "bos" becomes "boss", not "box". If two candidates are close, the word stays as typed.
- It leaves alone names ("Thrall", "Lich King"), acronyms ("LFM", "wtb"), laughter ("hahaha", "kkkk"), words in your own language ("obrigado") and correct English words that your pack lacks ("form", "either").

It works for every Chat-Translator language, not only Portuguese and Spanish. Turn it off with `/ctgram spell`.

## Reliability

Every rule is also tested against **correct** English, which must stay unchanged:

- **Spelling:**
  - Stress test: 2,000 random typos in common chat words. About **81% fixed correctly, 3–4% fixed to a different word, 15% left as typed**.
  - Over the 21,593 correct English sentences in the packs, it changes **3 to 7 per language** (0.03%), and those are real typos in the packs ("litle bit").
- **225 tests.** Wrong sentences with their exact expected output. Correct sentences that must not change, including tricky ones like "Let it go", "Who wants to come?", "We need more good players", "I have 20 years of experience", "anyone know?" and "everyone roll". Portuguese and Spanish sentences run through the full engine.
- **English from the dictionaries.** The fixer runs over the 20,759 English phrases and glosses in Chat-Translator's 10 language packs. Only 0.49% change, and each of those changes was reviewed. They are sentence fragments where the fix is also correct, such as "need tank" → "need a tank".
- **Chat corpus.** Of 84 chat sentences that were not used to write the rules, 11 changed, all for the better, and none got worse.
- If a rule fails in game, the addon turns itself off for the session and chat keeps the original translation. The numbers Chat-Translator uses to decide whether to show a translation are left untouched.
- Cost: about 0.1 ms per line.

**Limit:** the engine still translates word by word. The addon fixes recurring patterns, but it cannot rebuild sentences that come out heavily scrambled.

## Installation

Requires **Chat-Translator** and the language pack for your language.

- **CurseForge:** install it through the app.
- **Manual:** copy the `Chat-Translator-Output-Grammar-Correction` folder to `World of Warcraft\<version>\Interface\AddOns\`.

It works together with **Chat-Translator-Spelling-Correction-PT-BR**. The PT-BR addon fixes Portuguese spelling before translation, and this one fixes the English grammar after it.

## Commands

| Command | What it does |
|---|---|
| `/ctgram` | shows whether it is on |
| `/ctgram on` / `/ctgram off` | turns it on / off |
| `/ctgram spell` | spelling fix of the English you receive on / off |
| `/ctgram test <English sentence>` | shows the fixed sentence and the rules used, and the spelling fix with your client's language pack |

## For developers

The addon wraps `ChatTranslator.Engine.Translate` at runtime and changes none of Chat-Translator's files. When English is the target of a translation, `Fix.Apply` fixes the text.

- `Data/Words.lua`: word lists (verbs, irregular forms, adjectives, roles…)
- `Fix.lua`: splits the line into words and applies the rules. Each rule only changes token text.
- `Spell.lua`, `Data/Typos.lua`: spelling of received English (English → any language)
- `Core.lua`: the wrapper, the cache and the `/ctgram` command

Tests (Lua 5.1 through [lupa](https://pypi.org/project/lupa/): `pip install lupa`):

```
# compatibility with a Chat-Translator version
python tests/runlua.py tests/compat.lua <ChatTranslator folder> .
# rules only
python tests/runlua.py tests/test.lua - .
# with the engine (Portuguese and Spanish) and, optionally, the PT-BR spelling addon
python tests/runlua.py tests/test.lua <ChatTranslator-0.9.5 folder> . [Chat-Translator-Spelling-Correction-PT-BR folder]
# false positives in the English of all 10 packs
python tests/runlua.py tests/corpus.lua <ChatTranslator-0.9.5 folder> .
# spelling: stress test and false positives (language, seed) / correct English sentences
python tests/runlua.py tests/spell.lua <ChatTranslator-0.9.5 folder> . pt 42
python tests/runlua.py tests/spell.lua <ChatTranslator-0.9.5 folder> . pt frases
```

Build the .zip for CurseForge: `python build.py` (written to `dist/`). Build the logo: `python tools/make_logo.py`.

Maintaining with [Claude Code](https://claude.com/claude-code): `CLAUDE.md` describes the architecture and rules, and `.claude/skills/` has the steps to update for a new Chat-Translator version (`atualizar-chattranslator`), release a version (`nova-versao`) and adjust rules (`ajustar-regras`).

---

## Português

Addon complementar do **Chat-Translator** (World of Warcraft) que corrige a **gramática do inglês** produzido pela tradução.

O Chat-Translator traduz offline, palavra por palavra. Por isso o inglês sai com erros típicos: "He come with us", "Where you are?", "I have 20 years". Este addon reescreve a linha em inglês antes de ela aparecer no chat ou ser enviada.

Ele só olha o inglês, então funciona com **qualquer idioma de origem**: português, espanhol, alemão, francês etc. Vale tanto para o que você digita quanto para as mensagens de outros jogadores traduzidas para inglês.

**Ortografia do inglês recebido.** Quando outro jogador escreve em inglês com erro de digitação, a palavra não está no dicionário e ficava sem tradução. Agora o addon corrige antes de traduzir para o seu idioma:
- "can you hlep me with this qeust?": antes "você pode hlep me com isso qeust?", agora "pode me ajudar com essa quest?"
- "definately need more dps": antes "definately precisa de mais DPS", agora "definitivamente precisa de mais DPS"

Ele só aceita uma correção que o pacote do seu idioma traduz, e só erros de digitação prováveis (letras trocadas, tecla vizinha, letra dobrada ou faltando), mais uma lista de erros comuns ("recieve", "becuase", "teh"). Nomes, siglas, risadas e palavras do seu idioma ficam como estão. Desliga com `/ctgram ortografia`.

### O que ele corrige

Os exemplos estão na [tabela da seção em inglês](#what-it-fixes). Resumo das regras:

- **Concordância:** he/she/it + verbo com -s; he has / they are / I'm not; depois de did/doesn't/can o verbo volta para a forma base ("didn't went" → "didn't go").
- **Perguntas:** inverte o verbo auxiliar ("you can" → "can you"), põe do/does/did ("you want?" → "do you want?") e corrige perguntas com where/what/who/how.
- **Infinitivo:** "I want go" → "I want to go" (mas "I need help", "need heal" e "need roll" ficam como estão).
- **Pergunta indireta:** "know where is the vendor" → "know where the vendor is".
- **Negativa dupla:** "nobody … nothing" → "nobody … anything".
- **Artigos:** a/an; artigo antes de papel e classe ("need tank" → "need a tank").
- **Comparativos:** "more easy" → "easier", "the more difficult" → "the most difficult".
- **Expressões:** idade ("I have 20 years" → "I am 20 years old"), "has that" → "has to" (ter que), "two times" → "twice", "anymore", "a lot" e preposições.

Links de item, texturas, cores, `{rt1}` e textos entre colchetes nunca são alterados.

### Confiabilidade

- **Ortografia:** no teste de estresse (2.000 erros aleatórios), cerca de 81% são corrigidos certo, 3–4% viram outra palavra e 15% ficam como foram digitados. Nas 21.593 frases em inglês correto dos pacotes, muda de 3 a 7 por idioma, e essas são erros de digitação reais ("litle bit").
- **225 testes:** frases com erro, frases corretas que não podem mudar e frases em português e espanhol passando pelo tradutor completo.
- **Inglês dos 10 dicionários do Chat-Translator:** em 20.759 frases em inglês, só 0,49% mudam, e todas essas mudanças foram revisadas.
- **Corpus de chat:** em 84 frases que não foram usadas para criar as regras, 11 mudaram, todas para melhor, e nenhuma piorou.
- Se uma regra der erro no jogo, o addon se desliga na sessão e o chat continua com a tradução original. Custo: cerca de 0,1 ms por linha.

**Limite:** o motor continua traduzindo palavra por palavra. O addon conserta padrões que se repetem, mas não reescreve frases que vieram muito embaralhadas.

### Instalação

Precisa do **Chat-Translator** e do pacote do seu idioma.

- **CurseForge:** instale pelo app.
- **Manual:** copie a pasta `Chat-Translator-Output-Grammar-Correction` para `World of Warcraft\<versão>\Interface\AddOns\`.

Funciona junto com o **Chat-Translator-Spelling-Correction-PT-BR**: o PT-BR corrige a ortografia do português antes da tradução, e este addon corrige a gramática do inglês depois.

### Comandos

| Comando | O que faz |
|---|---|
| `/ctgram` | mostra se está ligado |
| `/ctgram on` / `/ctgram off` | liga / desliga |
| `/ctgram ortografia` | liga / desliga a correção ortográfica do inglês que você recebe |
| `/ctgram teste <frase em inglês>` | mostra a frase corrigida e as regras usadas, e a correção ortográfica com o pacote do idioma do seu cliente |

---

## Español

Addon complementario de **Chat-Translator** (World of Warcraft) que corrige la **gramática del inglés** que produce la traducción.

Chat-Translator traduce sin conexión, palabra por palabra. Por eso el inglés sale con errores típicos: "He come with us", "Where you are?", "I have 20 years". Este addon reescribe la línea en inglés antes de que aparezca en el chat o se envíe.

Solo mira el inglés, así que funciona con **cualquier idioma de origen**: español, portugués, alemán, francés, etc. Sirve tanto para lo que escribes como para los mensajes de otros jugadores traducidos al inglés.

**Ortografía del inglés recibido.** Cuando otro jugador escribe en inglés con una errata, la palabra no está en el diccionario y se quedaba sin traducir. Ahora el addon la corrige antes de traducir a tu idioma:
- "the tnak died agian": antes "el tnak murió agian", ahora "el tanque murió otra vez"
- "she is the best heeler in the guild": antes "ella es el mejor heeler en la hermandad", ahora "ella es el mejor sanador en la hermandad"

Solo acepta una corrección que el paquete de tu idioma sabe traducir, y solo erratas probables (letras invertidas, tecla vecina, letra doble o que falta), más una lista de errores comunes ("recieve", "becuase", "teh"). Los nombres, las siglas, las risas y las palabras de tu idioma no se tocan. Se desactiva con `/ctgram spell`.

### Qué corrige

| Español | Antes | Después |
|---|---|---|
| ¿Puedes ayudarme con la misión? | ¿You can help me with the quest? | Can you help me with the quest? |
| ¿Qué quieres? | ¿What you want? | What do you want? |
| ¿Sabes dónde está el vendedor? | ¿Do you know where is the salesman? | Do you know where the salesman is? |
| Nadie vio nada. | Nobody see nothing. | Nobody sees anything. |
| Necesitamos tank. | We need tank. | We need a tank. |
| Este jefe es el más difícil. | This boss is the more hard. | This boss is the hardest. |
| Es más fácil así. | Is more easy like this. | It's easier like this. |
| Tengo 20 años. | I have 20 years. | I am 20 years old. |
| Él tiene que tanquear. | He has that tank. | He has to tank. |
| Depende del grupo. | Depend of the group. | It depends on the group. |
| Murió dos veces. | Died two times. | Died twice. |
| Me voy a casa. | I'm going to house. | I'm going home. |
| Explícame. | Explain me. | Explain to me. |

Reglas: concordancia verbal, preguntas (do/does/did y orden del verbo), infinitivo ("I want go" → "I want to go"), preguntas indirectas, doble negación, artículos (a/an y "a tank"), comparativos, expresiones y preposiciones. También quita los signos ¿ y ¡ del inglés. Más ejemplos en la [tabla de la sección en inglés](#what-it-fixes).

Los enlaces de objetos, texturas, colores, `{rt1}` y el texto entre corchetes nunca se modifican.

### Fiabilidad

- **Ortografía:** en la prueba de estrés (2.000 erratas aleatorias) se corrige bien cerca del 81 %, el 3–4 % se cambia por otra palabra y el 15 % queda como se escribió. En las 21.593 frases en inglés correcto de los paquetes cambian de 3 a 7 por idioma, y son erratas reales ("litle bit").
- **225 pruebas:** frases con errores, frases correctas que no deben cambiar y frases en español y portugués pasando por el traductor completo.
- **Inglés de los 10 diccionarios de Chat-Translator:** de 20.759 frases en inglés, solo cambia el 0,49 %, y se revisó cada uno de esos cambios.
- Si una regla falla en el juego, el addon se desactiva durante la sesión y el chat sigue con la traducción original. Coste: unos 0,1 ms por línea.

**Límite:** el motor sigue traduciendo palabra por palabra. El addon arregla patrones que se repiten, pero no puede rehacer frases que salen muy desordenadas.

### Instalación

Necesita **Chat-Translator** y el paquete de tu idioma.

- **CurseForge:** instálalo desde la aplicación.
- **Manual:** copia la carpeta `Chat-Translator-Output-Grammar-Correction` en `World of Warcraft\<versión>\Interface\AddOns\`.

### Comandos

| Comando | Qué hace |
|---|---|
| `/ctgram` | muestra si está activado |
| `/ctgram on` / `/ctgram off` | activa / desactiva |
| `/ctgram spell` | activa / desactiva la corrección ortográfica del inglés que recibes |
| `/ctgram test <frase en inglés>` | muestra la frase corregida y las reglas usadas, y la corrección ortográfica con el paquete del idioma de tu cliente |
