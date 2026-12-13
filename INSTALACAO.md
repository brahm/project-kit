# Instalar e atualizar o kit

(English: [INSTALL.md](INSTALL.md).)

O Project Kit é o ponto de partida para projetos feitos com agentes de
código. Este manual é para o maker que instala o kit. Ele cobre três
casos: um projeto novo, um projeto que já está em andamento, e a
atualização, que é opcional. O jeito mais simples é um prompt para
o seu agente de código. Por baixo, um script só faz tudo, o
`install.sh`, no seu próprio computador. Tudo roda no seu plano Claude
Pro ou Max, sem chave de API. Para rodar nos modelos de outro fornecedor
ou num modelo do seu computador (Ollama, LM Studio, llama.cpp), veja o
[OUTROS-MODELOS.md](OUTROS-MODELOS.md). O
[manual](https://brahm.github.io/project-kit/manual/) do site mostra cada caso passo
a passo, com os comandos para copiar e uma ilustração de cada tela em que
você age.

O que se instala é um harness para o agente: os hooks, as verificações e
a revisão que o seguram. Vêm junto os registros que fazem o grounding dele
no que o projeto já sabe. O
[LEIA-ME](LEIA-ME.md#harness-e-grounding) explica os dois termos. Os hooks
fazem parte do que o instalador prepara. Num agente ou app que não roda
nenhum, o resto depende de o agente seguir as regras. Num repositório no
GitHub, o CI continua conferindo cada pull request.

O kit é um ponto de partida. Depois que um projeto começou com ele, ou o
incorporou, o projeto cresce a partir dali: mude as regras, acrescente
funcionalidades ou tire o que você não quer. Ele não precisa de um kit
mais novo para continuar funcionando. Quando você pede uma revisão de
código ou uma auditoria de segurança, o agente procura bugs e problemas
de segurança no projeto inteiro, incluindo os arquivos do próprio kit.
Atualizar continua possível ("Atualizar", abaixo), e a escolha é sua.
Comece cada projeto novo com o kit mais novo: o `install.sh new`, o
`existing` e o `auto` trazem a versão mais nova antes.

## O que é preciso

- `bash`, `git` e Python 3.11 ou mais novo, no Linux, no macOS, ou no
  Windows dentro do WSL (veja "Windows", abaixo).
- A linha de comando do GitHub, o [`gh`](https://cli.github.com), para a
  parte do GitHub (o repositório, o segredo e as regras da `main`). Se ele
  não estiver logado, o instalador roda o `gh auth login` para você, e
  acrescenta a permissão `workflow`, que o envio dos workflows do kit
  exige.
- O Claude Code, para o `claude setup-token`, se você quer que a revisão
  automática de cada pull request rode no seu plano Claude Pro ou Max. Sem
  ele, o instalador pede para colar um token feito em outro computador, ou
  pula esse passo.
- Opcional: a CLI `ocr` (`npm install -g @alibaba-group/open-code-review`,
  com Node.js), que escolhe com exatidão os arquivos e as regras de cada
  revisão de código; sem ela, a revisão usa o git. Não precisa de chave
  de API. Ela roda só no seu computador: a revisão no CI não instala
  nada, e o git escolhe os arquivos dela.
- Opcional: o [`reuse`](https://reuse.software), para a verificação de
  licenças (`pipx install reuse`).
- Opcional: o [`uv`](https://docs.astral.sh/uv/), com o qual as sessões
  do projeto montam um grafo do código (`scripts/code-graph.sh`, com o
  Graphify) e perguntam a ele como o código se encaixa, em vez de ler
  tudo. Nada a instalar no projeto, nenhum hook, nenhum serviço; sem o
  `uv`, o agente lê o código direto.
- Opcional: as CLIs de dois fornecedores, `claude` (Claude Code) e
  `codex` (Codex), cada uma logada com o seu plano, para a revisão
  cruzada: antes de cada pull request o outro fornecedor também revisa a
  mudança. Como prepará-las está em [Preparar a revisão cruzada](#preparar-a-revisão-cruzada);
  o instalador só pergunta quando encontra as duas prontas.
- Opcional, no lugar de um plano do Claude ou ao lado dele: os modelos de
  outro fornecedor (OpenRouter, DeepSeek, GLM, Kimi, MiniMax) ou um
  modelo no seu computador (Ollama, LM Studio, llama.cpp), com o Claude
  Code, o Pi ou o OpenCode. O que cada um roda do kit, e o que deixa de
  fora, está no [OUTROS-MODELOS.md](OUTROS-MODELOS.md).

## A partir de um prompt (o mais simples)

Abra o seu agente de código onde o projeto está: uma pasta vazia para
um projeto novo, o projeto que você já tem, ou um Projeto do Claude.
Serve qualquer um destes: Claude Code, Codex, Antigravity, Copilot,
Cursor, OpenCode ou Pi, no terminal ou num app desktop (a aba Code do app
do Claude, o app do Codex, o Cursor, o VS Code), e também uma thread de
um Projeto do Claude. Você não precisa informar pasta nem repositório.
Cole:

```text
Instale o Project Kit (https://github.com/brahm/project-kit) nesta pasta:
leia https://raw.githubusercontent.com/brahm/project-kit/main/INSTALL-AGENT.md
e siga o procedimento. O que eu quero construir: ...
```

(Num projeto em andamento, deixe de fora a última frase.) O agente baixa
o kit em `~/.agent-kit` e roda o `install.sh detect`, que descobre o
agente, se ele roda no seu computador ou na nuvem, a pasta ou o
repositório em que foi aberto (num Projeto do Claude sem repositório, os
arquivos do Projeto), o git e o remoto, e o seu login no GitHub. Ele
pergunta uma vez só o que não consegue descobrir, roda o
`install.sh auto` com todos os valores e, na mesma conversa, começa o
projeto a partir do seu briefing ou adota o kit no seu código. Para
atualizar, o que é opcional, cole o mesmo prompt num projeto que já tem
o kit: ele roda o
`install.sh update` e a skill `update-from-template`. Um projeto do
Project Kit Co-op, o kit para um time feito a partir deste, fica como
está: ele se atualiza com o `coop-kit update`.

Antes de tudo, o agente confere onde está rodando:

- **No Windows**, o kit fica no WSL. Se o WSL existe, o agente roda o
  instalador por ele e avisa para você abrir o agente dentro do WSL dali
  em diante; se não existe, ele pede que você rode `wsl --install` e cole
  o prompt de novo (veja "Windows" abaixo).
- **Num chat sem terminal** (um chat do Claude ou do ChatGPT, por
  exemplo), não há como instalar: o agente preenche as instruções de
  Projeto do kit para você colar (`desktop/project-instructions.md`),
  indica as skills zipadas para o Claude e diz qual agente abrir para ter
  o kit completo.
- **Numa thread de um Projeto do Claude sem repositório**, o kit entra
  como arquivos nos arquivos do Projeto, sem git, e o agente passa uma
  linha para você acrescentar às instruções do Projeto, para que toda
  thread siga o kit. As threads na nuvem não rodam hooks: elas mesmas
  rodam as verificações.
- **Na nuvem com um repositório** (uma thread de Projeto do Claude ou uma
  sessão na nuvem), o kit vai para um branch, e o agente passa o comando
  da parte do GitHub, que precisa do seu próprio terminal.
- **Com um remoto que não é o GitHub** (GitLab, Gitea), tudo é instalado
  menos a revisão automática e as regras da `main`, que são feitas para
  o GitHub.

Dois passos ficam com você, num terminal seu, porque são interativos e o
agente não consegue digitar neles:

- `gh auth login -h github.com -s workflow`, só se o `gh` não estiver
  logado (o agente avisa).
- `scripts/setup-github.sh`, na raiz do projeto, para salvar o token do
  seu plano Claude para a revisão automática. Ele oferece rodar o `claude
  setup-token` e lê o token sem mostrá-lo, então o token nunca passa pela
  conversa. Não cole o token no chat.

O procedimento que o agente segue está no
[INSTALL-AGENT.md](INSTALL-AGENT.md). As seções abaixo são os mesmos
passos à mão.

## Preparar a revisão cruzada

A revisão cruzada é opcional: antes de cada pull request, o modelo do
outro fornecedor também revisa a mudança, como uma segunda opinião que
o agente confere como as próprias (`docs/kit.md` do projeto, "The cross
review"). Ela pede um plano em cada fornecedor, um Claude Pro ou Max e
um ChatGPT com Codex (Plus ou Pro), e as duas ferramentas de linha de
comando logadas no computador onde você trabalha. Uma thread ou sessão
na nuvem começa cada vez numa máquina nova, sem nenhum dos dois logins,
então a revisão cruzada roda só no seu computador. Com um plano só, pule
esta seção: nada mais no kit depende dela.

Faça uma vez, antes de instalar o kit ou a qualquer momento depois, no
terminal onde o seu agente roda (no WSL, no Windows):

1. **Instale o Claude Code**, se ainda não tiver (`claude --version`):

   ```sh
   curl -fsSL https://claude.ai/install.sh | bash   # ou: brew install --cask claude-code
   ```

2. **Instale o Codex**, se ainda não tiver (`codex --version`):

   ```sh
   npm install -g @openai/codex                     # ou: brew install --cask codex
   ```

3. Entre em cada um com o seu plano. Os dois abrem o navegador.

   ```sh
   claude auth login      # a conta do seu plano Claude Pro ou Max
   codex login            # escolha "Sign in with ChatGPT"
   ```

   Entre no Codex com o ChatGPT, não com uma chave de API: a revisão
   cruzada recusa um Codex logado com chave, porque a chave cobra cada
   revisão por uso. Pelo mesmo motivo, ela ignora `ANTHROPIC_API_KEY`,
   `OPENAI_API_KEY` e `CODEX_API_KEY` no seu terminal.
4. Confira. Na pasta do projeto, `agent-kit detect` mostra
   `Cross review: ready` quando os dois estão logados. Senão, diz o que
   falta, como `codex not signed in with ChatGPT (codex login)`.
5. Ligue. O instalador pergunta quando encontra os dois prontos
   (`agent-kit`, `agent-kit new NOME`, `agent-kit existing`). Num
   projeto que já tem o kit, `agent-kit update --cross-review on` na
   pasta dele, ou `cross_review = true` no `docs/review.toml`.
   `--cross-review off` desliga.

Cada revisão leva alguns minutos do plano do revisor. Quando um login
expira, a revisão avisa, pula a segunda opinião e segue; entre de novo
com o comando do passo 3.

## Como pegar o instalador

Uma linha, num terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/brahm/project-kit/main/install.sh | sh
```

Ele confere o `git`, o `bash` e o `python3` (e diz como instalar o que
faltar), guarda o kit em `~/.agent-kit` (ou `AGENT_KIT_HOME`), atualizando
se ele já estiver lá, cria o comando `agent-kit` em `~/.local/bin` e
instala na pasta atual (`install.sh auto`): diz o que encontrou (uma
pasta vazia, um projeto em andamento, um projeto com o kit; o git, o
remoto, o login no GitHub) e o que vai fazer, pergunta só o que não
consegue descobrir, e faz depois que você concordar. `agent-kit detect`
só diz. Para escolher o comando você mesmo, acrescente-o depois de
`sh -s --`:

```sh
curl -fsSL https://raw.githubusercontent.com/brahm/project-kit/main/install.sh | sh -s -- new meu-projeto
```

Daqui em diante, `install.sh` quer dizer o comando `agent-kit`, ou o
`install.sh` de uma cópia do kit (`git clone
https://github.com/brahm/project-kit agent-kit`), se você preferir
uma. O `agent-kit new`, o `agent-kit existing` e o `agent-kit` sozinho
trazem antes o kit mais novo para `~/.agent-kit`, para que cada projeto
comece com ele. Uma cópia sua fica como está: rode `git pull` nela antes
de um projeto novo.

## O que o instalador descobre

Sem nenhum comando, o `install.sh` olha antes de perguntar (o
`install.sh auto` é a mesma coisa). O `install.sh detect` mostra o que
encontrou e o comando que rodaria, e não muda nada. Uma saída
ilustrativa:

```console
$ agent-kit detect
Agent:        you, at a terminal
Where:        on this computer
Folder:       /home/ana/projetos/meu-site (has files)
Git:          repository, remote on github (ana/meu-site)
GitHub CLI:   signed in
Cross review: not offered: it needs both claude and codex installed here
Plan:         install.sh existing /home/ana/projetos/meu-site
```

Uma linha `Note:` diz o que ficou de fora e por quê, e uma linha
`To ask:` o que só você pode dizer, como o nome de um projeto criado nos
arquivos de um Projeto do Claude. Uma linha `Models:` aparece quando o
Claude Code aponta para outro fornecedor ou para um modelo no seu
computador ([OUTROS-MODELOS.md](OUTROS-MODELOS.md)).

| Ele encontra | Ele faz |
| --- | --- |
| Uma pasta vazia, ou um nome que ainda não é pasta | Um projeto novo (`install.sh new`, abaixo) |
| Uma pasta com arquivos | O kit num projeto em andamento (`install.sh existing`, abaixo) |
| Uma pasta com `docs/kit.md` | Uma atualização (`install.sh update`, abaixo) |
| Uma pasta com arquivos e sem git, no seu computador | Pergunta se pode transformá-la em repositório (`git init`); se você disser não, só os arquivos (`--no-git`) |
| Uma thread de um Projeto do Claude sem repositório | Só os arquivos, nos arquivos do Projeto, e a linha para acrescentar às instruções do Projeto |
| A nuvem, ou o Cowork | O mesmo, no repositório clonado lá, ou só os arquivos quando não há git. Sem a parte do GitHub: rode `install.sh github` depois, num terminal seu |
| Um remoto no GitLab, no Gitea ou em outro host | Tudo menos a parte do GitHub |
| O `gh` ausente ou sem login | A parte do GitHub é pulada: `gh auth login -h github.com -s workflow`, depois `install.sh github`. (O `install.sh new` e o `existing`, quando você dá o comando num terminal, fazem o login para você) |

## Windows

O kit roda no WSL, o Linux de dentro do Windows. Uma vez, no PowerShell:

```powershell
wsl --install
```

Reinicie se ele pedir, abra o "Ubuntu" pelo menu Iniciar, instale as
ferramentas (`sudo apt install git python3`, e o `gh` como manda
https://cli.github.com) e rode a linha acima lá. Guarde os seus projetos
na sua pasta do WSL (`cd ~`): em `/mnt/c` eles funcionam, mas mais
devagar. O Claude Code, o VS Code e os outros agentes abrem pastas do WSL
direto. O instalador recusa o Git Bash, o MSYS e o Cygwin e explica isso.

## Um projeto novo

```sh
install.sh new meu-projeto
```

Na ordem, ele:

1. Copia o modelo para a pasta `meu-projeto` e roda nela o
   `init-project.sh`. O seu nome, idiomas, fuso horário e licença vêm dos
   seus padrões (veja "As suas regras para todos os projetos", abaixo) ou das opções que você der;
   o que ainda faltar, ele pergunta.
2. Faz o primeiro commit, na `main`.
3. Cria o repositório `sua-conta/meu-projeto` no GitHub, privado, e envia
   a `main` para ele.
4. Liga a revisão automática (`scripts/setup-github.sh`, abaixo): oferece
   rodar o `claude setup-token`, pede para você colar o token sem
   mostrá-lo na tela, salva como o segredo `CLAUDE_CODE_OAUTH_TOKEN` e
   protege a `main`.
5. Oferece instalar as regras e as skills do kit para todos os seus projetos, se
   ainda não estiverem lá.

Depois abra o agente na pasta e diga o que você quer construir:

```sh
cd meu-projeto && claude
```

Ele vê que o projeto não foi iniciado e o planeja com você (a skill
`start-project`).

Opções úteis: `--public` para um repositório público, `--github-owner ORG`
para criá-lo numa organização, `--no-github` para ficar só no seu
computador, `--no-git` para manter os arquivos sem repositório git,
`--cross-review on` para uma segunda revisão pelo outro fornecedor,
`--summary "uma ferramenta que ..."`, `--tools claude,codex`
para os agentes que você usa (`claude`, `codex`, `pi`, `opencode`,
`antigravity`, `copilot`, `cursor`; todos por padrão), `--model opus` para
o modelo que vai fazer a maior parte do trabalho, que escolhe o perfil
(`guided` ou `frontier`) e indica o agente desse caso, `--copy` se os
links derem problema. `install.sh --help`
lista todas.

Se algo falhar no meio (sem rede, um erro no token), corrija e rode o
mesmo comando de novo: os passos já feitos são mantidos.

## O perfil

O kit dá ao agente tanta estrutura quanto o modelo dele precisa, por um
perfil guardado numa linha do `docs/kit.toml` do projeto
(`profile = "guided"` em `[kit]`):

- `guided`, o padrão: além das regras, o agente segue os oito passos do
  `docs/guided.md` em cada tarefa, com a skill de cada passo. Serve para
  um modelo que pula etapas quando planeja sozinho.
- `frontier`: só as regras, com as skills à disposição. Serve para um
  modelo que planeja bem, e gasta menos tokens.

O `--model NOME` escolhe o perfil pela tabela `docs/profiles.tsv` e diz
qual agente serve para esse caso, com a página dele no
[OUTROS-MODELOS.md](OUTROS-MODELOS.md). O Opus e o Fable ficam com
`frontier`, e todos os outros modelos com `guided`; a tabela diz quais
linhas a avaliação já mediu. O `--profile guided` ou `--profile frontier` define o perfil
direto, e sem nenhum dos dois ele é `guided`. Os scripts, as
verificações, os hooks e o CI são os mesmos nos dois. Para trocar
depois, edite aquela linha; o relatório de estado avisa quando o modelo
das últimas sessões pede o outro perfil.

## Um projeto em andamento

Na pasta do projeto, ou indicando a pasta:

```sh
install.sh existing            # ou: install.sh existing caminho/do/projeto
```

Ele nunca sobrescreve um arquivo seu:

| O seu arquivo | O que o instalador faz |
| --- | --- |
| Não existe | Acrescenta o do kit |
| `AGENTS.md` | Acrescenta as regras do kit no fim, entre linhas marcadoras |
| `CLAUDE.md` | Acrescenta a importação do `AGENTS.md`, se não tiver |
| `.claude/settings.json` | Junta as permissões e os hooks do kit aos seus |
| `.gitignore`, `.gitattributes`, `.github/CODEOWNERS` | Acrescenta as linhas que faltam |
| Um workflow com o nome de um do kit (`checks.yml`) | Acrescenta o do kit como `kit-checks.yml` |
| Um workflow que publica no GitHub Pages | Deixa de fora o `dashboard.yml` do kit, que substituiria o seu site; o painel é gerado no seu |
| Qualquer outro arquivo (`README.md`, `docs/README.md`...) | Mantém o seu e o lista |

Uma pasta sem git recebe só os arquivos com `--no-git`; sem essa opção,
o `install.sh auto` oferece transformá-la em repositório antes.
Com a árvore de trabalho limpa, o kit vai para um branch novo,
`agent-kit`, ou para o que `--branch NOME` disser; nada é commitado. Na
nuvem ou no Cowork, uma sessão que está num branch próprio, que não é a
`main`, fica nele, porque só ali ela pode fazer push. Se o repositório está no GitHub, a parte do
GitHub roda também; ela pergunta antes de proteger a `main`, porque daí
em diante a `main` só muda por pull request.

Depois abra o agente no projeto e diga "adote o kit neste projeto". Ele lê
o seu código e o README como briefing, escreve os objetivos, as decisões,
o inventário e o roteiro a partir do que existe, junta os arquivos que o
instalador manteve com os do kit, faz as verificações passarem no seu
código e abre um pull request.

## Só a parte do GitHub

Para um projeto feito de outro jeito, para um instalado na nuvem ou com
o `gh` sem login, ou para trocar o token quando ele vencer (cerca de um
ano):

```sh
install.sh github                       # no projeto: o que estiver faltando
scripts/setup-github.sh --replace-token # num projeto do kit: um token novo
```

O que ele configura no repositório:

- O segredo `CLAUDE_CODE_OAUTH_TOKEN`. O token vai do seu terminal para o
  `gh secret set` por um pipe: nunca para um arquivo, nunca numa linha de
  comando. Um segredo que já existe é mantido, a não ser com
  `--replace-token`.
- Dois rulesets no branch padrão. O `agent-kit: main checks` exige as
  verificações `Review`, as do `checks.yml` e as do `project.yml`, mais
  cada uma que `--check NOME` acrescentar, como o job de um CI que o
  projeto já tinha antes do kit (`--check rust`); ninguém pode
  contorná-lo, então uma verificação vermelha impede o merge até para
  você ou para um agente com o seu token. O `agent-kit: main` exige pull
  request. Uma verificação que os rulesets já exigem continua
  quando o script roda de novo; `--only-checks` deixa só a `Review` e as
  que você der; uma mudança em `.github/` ou no script da revisão espera pelo
  responsável (`Code Owners`), que é você. Nenhuma aprovação mínima é exigida, porque uma conta
  pessoal não consegue aprovar o próprio pull request; quando uma mudança
  espera por você como `Code Owner`, você faz o merge com o bypass do
  `agent-kit: main`, que só funciona por pull request, nunca com um push
  direto.
- Um merge com squash usa o título e a descrição do pull request como
  mensagem do commit. O `HISTORY.md` e o log do projeto são feitos dessas
  mensagens (`scripts/records.py`).

O script diz a pasta e o repositório e pergunta antes de mudar qualquer
coisa (`--yes` não pergunta). Ele para quando o repositório não é o do
`docs/kit.toml`, para que a pasta de outro repositório nunca seja
configurada por engano.

O GitHub Free não tem rulesets para repositórios privados. Nesse caso o
script avisa e segue: a revisão continua comentando em cada pull request,
mas não consegue impedir um merge. Torne o repositório público, ou passe
para o GitHub Pro, e rode de novo.

## As suas regras para todos os projetos

```sh
install.sh user
```

Acrescenta as regras de trabalho do kit em `~/.claude/CLAUDE.md`,
`~/.codex/AGENTS.md` e `~/.pi/agent/AGENTS.md` (entre linhas marcadoras),
copia as skills, e pergunta uma única vez os seus padrões para projetos
novos: nome, idiomas, fuso horário, licença e conta do GitHub. As regras
são curtas: sete invariantes para um projeto sem o kit (um projeto do kit
segue o próprio `AGENTS.md`), porque toda sessão de todo projeto as lê. O
`install.sh new` e o `existing` usam esses padrões, e assim perguntam
menos. Ele nunca sobrescreve um arquivo seu; edite os padrões onde ele os
gravou. `install.sh user --help` lista as opções. O OpenCode lê os
arquivos do Claude Code enquanto não tem um `~/.config/opencode/AGENTS.md`
próprio; com um, `install.sh user --tools opencode` acrescenta as regras
lá também.

## Atualizar

Atualizar é opcional. Um projeto feito com o kit continua funcionando
como está, e cresce a partir de onde começou. Atualize quando uma versão
mais nova do kit trouxe algo que ele quer.

```sh
install.sh update                       # num projeto, ou: install.sh update caminho/do/projeto
```

O `agent-kit` sem nenhum comando, num projeto que já tem o kit, faz o
mesmo.

1. Atualiza a sua cópia do kit (`git pull` em `~/.agent-kit`, ou na sua
   cópia).
2. Se o kit está instalado para todos os seus projetos, troca as regras e as
   skills dele pela versão nova, mantendo os seus padrões.
3. Num projeto, compara a versão do kit dele (`docs/kit.md`) com a mais
   nova e diz o que fazer.
4. Um projeto do kit 1.x vai para a 2.0 por um script
   (`tools/migrate-1x.py`), num branch novo, `agent-kit-2.0` (ou o de
   `--branch`; na nuvem ou no Cowork, o da própria sessão). Ele grava o
   `docs/kit.toml` com os valores com que o modelo foi preenchido, leva os
   parágrafos próprios do `AGENTS.md` para o bloco do projeto, junta o kit
   novo aos arquivos do kit em três vias, com o modelo 1.x como base, e
   marca cada conflito, traz o texto novo do modelo para as páginas do projeto, tira o
   negrito dos rótulos que o modelo 1.x mandava usar e marca onde termina
   o histórico escrito à mão. No fim, roda as verificações.
   Ele não faz commit: o agente revisa a mudança e abre o pull request.

Para um projeto 1.x, na ordem:

1. Faça commit do que está em aberto: a migração recusa uma árvore de
   trabalho com mudanças, e um branch `agent-kit-2.0` que sobrou de uma
   tentativa anterior.
2. Rode `install.sh update` no projeto. Quando ele disser que um valor
   não está nos arquivos do projeto (os arquivos que o modelo preencheu
   foram reescritos), passe esse valor como no `existing`:
   `install.sh update --summary "..." --maker "..."`. O `--profile`
   também escolhe o perfil. Ele diz o que apagou, as páginas
   que receberam o texto novo do modelo, as que deixou como estavam e os
   arquivos do kit que o projeto tinha mudado.
3. Abra o agente ali e diga "revise a atualização do kit". Ele resolve
   os conflitos, lê a mudança com `git diff`, devolve o que era do
   projeto para os arquivos do próprio projeto e abre o pull request. As
   verificações falham enquanto sobrar um conflito, e o
   `migrate-1x.py --check` nomeia cada arquivo que ainda tem um.

O projeto começa no perfil `guided`, a não ser que o `--profile` diga
outro; troque a linha do `docs/kit.toml` para `frontier` se quiser
([O perfil](#o-perfil)).
`python3 ~/.agent-kit/tools/migrate-1x.py CAMINHO --check` diz se um
projeto já é do 2.0 e roda as verificações dele. Se as skills do kit
estão instaladas na sua pasta pessoal, apague lá as pastas das skills
que o 2.0 tirou ou renomeou: `defer-work`, `record-decision`,
`capture-lesson`, `humanizer`, `interview-owner` e `report-to-owner`.

Do 2.0 em diante, o projeto em si é atualizado pelo agente dele: diga
"atualize o kit". Ele lê o `HISTORY.md` do kit a partir da versão do
projeto, junta os arquivos do kit com o `scripts/kit.py update`
(`scripts/update-kit.py`), roda as verificações e abre um pull request (a
skill `update-from-template`). A junção tem três vias: o modelo da versão
do projeto, o projeto e o modelo novo. O que o projeto ajustou num arquivo
do kit fica e recebe a mudança do kit; onde os dois mudaram as mesmas
linhas, o agente resolve o conflito que ela marca; um arquivo do kit que o
projeto apagou continua apagado. O que é inteiro do projeto:

- as regras próprias, no bloco do `AGENTS.md` entre os marcadores
  `project`;
- as verificações, em `scripts/project-checks.sh` e
  `.github/workflows/project.yml`;
- as skills que acrescentou;
- os arquivos que o kit entrega uma vez só (`CONTRIBUTING.md`,
  `docs/engineering.md`), a documentação, os registros e o código.

A atualização preenche o modelo com os valores do `docs/kit.toml`, então
não pergunta nada.

## Começar pelo "Use this template" do GitHub

Se você prefere o botão, crie uma vez um repositório só com a pasta do
modelo:

```sh
cp -R agent-kit/project-template meu-modelo && cd meu-modelo
git init -b main && git add -A && git commit -m "Agent project template"
gh repo create meu-modelo --private --source . --push
```

e marque "Template repository" nas configurações dele. Um projeto criado
pelo botão é preenchido pelo agente quando você o abre pela primeira vez;
rode `scripts/setup-github.sh` nele para ligar a revisão. Não use o botão
no próprio repositório do kit: isso copia o kit inteiro.
