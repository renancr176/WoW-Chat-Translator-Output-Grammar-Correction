---
name: nova-versao
description: Use quando o usuário pedir para publicar, lançar ou gerar uma versão nova deste complemento, atualizar o changelog, gerar o zip para o CurseForge, ou "fazer commit e push" de uma mudança pronta. Cobre a versão no .toc, o CHANGELOG (English + Português + Español), o README, os testes, o build.py, o commit/push e o texto para o CurseForge.
---

# Publicar uma versão nova

## 1. Decidir o número

Use semver, no `## Version` de `Chat-Translator-Output-Grammar-Correction/Chat-Translator-Output-Grammar-Correction.toc`:
- **patch**: correção pequena ou só compatibilidade com uma versão nova do Chat-Translator;
- **minor**: recurso ou regra nova;
- **major**: só se mudar algo que o jogador perceba como incompatível (comandos ou SavedVariables).

Versão atual: veja o `.toc` e o topo do `CHANGELOG.md`.

## 2. Testes (todos verdes antes de continuar)

```
python tests/runlua.py tests/compat.lua ../ChatTranslator-0.9.5 .
python tests/runlua.py tests/test.lua   ../ChatTranslator-0.9.5 . ../Chat-Translator-Spelling-Correction-PT-BR   # 0 falhas
python tests/runlua.py tests/corpus.lua ../ChatTranslator-0.9.5 .                                           # referência: 101 de 20.759 (0,49%)
python tests/runlua.py tests/spell.lua  ../ChatTranslator-0.9.5 . pt 42                                     # se mexeu na ortografia: ~81% certo, 3–4% errado
python tests/runlua.py tests/spell.lua  ../ChatTranslator-0.9.5 . pt frases                                 # ≤ 7 mudanças fora da lista
```

Se algum número de referência mudou, explique ao usuário por quê. Atualize os números no CLAUDE.md e no README.

## 3. CHANGELOG.md

Coloque a seção nova **no topo**, logo abaixo de `# Changelog`, no mesmo formato das anteriores:

```
## 0.2.1

**English**
- ...

**Português**
- ...

**Español**
- ...
```

- Escreva para o jogador: o que mudou e um exemplo real antes → depois (use saídas reais dos testes, nunca invente).
- Nada de detalhes internos, como nomes de funções.
- O CurseForge pede o changelog de cada arquivo: o texto desta seção é o que o usuário vai colar lá.

## 4. README.md

O README tem a seção principal em **English**, depois **Português** e **Español**. Atualize nas três:
- a lista de regras;
- os números ("225 tests", a taxa de falsos positivos do corpus e os números da ortografia);
- os comandos.

## 5. .toc

- `## Version`: o número novo.
- `## Interface`: igual à do `ChatTranslator.toc` da versão base (o `tests/compat.lua` avisa se divergir).
- `## Notes`: se o complemento ganhou uma função nova, atualize as linhas `## Notes`.
- Nunca acrescente `## Author`.

## 6. Zip

```
python build.py
```

O script gera `dist/Chat-Translator-Output-Grammar-Correction-<versão>.zip`, contendo só a pasta do complemento (a que tem o `.toc`). O `dist/` está no `.gitignore`.

## 7. Commit e push (só quando o usuário pedir)

```
git status --short          # confira: nada de dist/, zip, logo.png da raiz ou tools/logo_preview.png
git add -A
git commit -F -             # mensagem em inglês: título curto com a versão + corpo explicando o quê e por quê
git push origin main
git status -sb              # deve mostrar "## main...origin/main" sem ahead/behind
```

- Termine a mensagem com as linhas de atribuição que o ambiente indicar.
- Avisos de LF→CRLF são normais.
- Se o push for recusado, rode `git pull --rebase` e repita. Nunca use `--force`.

## 8. CurseForge (o usuário faz o upload)

Entregue ao usuário:
- o caminho do zip;
- o texto do changelog desta versão;
- se ele pedir, um resumo (Summary) em inglês de até ~250 caracteres.

Em **Game Version**, as versões que correspondem às `Interface` do `.toc`. O usuário joga **WoW Forever (16001)**, então essa precisa estar marcada.
