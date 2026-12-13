# Project Kit

[Site](https://brahm.github.io/project-kit/) ·
[English](README.md) ·
[Manual](https://brahm.github.io/project-kit/manual/) ·
[Manual de instalação](INSTALACAO.md) ·
[Novidades do 2.0](#o-que-mudou-do-1x-para-o-20) ·
[Histórico](HISTORY.md)

O Project Kit é um modelo de projeto e um conjunto de regras para
desenvolver software com agentes de código. Eles vêm de um projeto real
em que o maker decide e aprova, e um modelo de IA planeja e escreve o
código, os testes e a documentação. Funciona com Claude Code, Codex CLI,
Antigravity, GitHub Copilot, Cursor, Pi, OpenCode e qualquer outro agente
que lê o `AGENTS.md`, no seu computador ou na nuvem. Funciona também com
os Projetos do Claude e os apps desktop do Claude e do ChatGPT. Também roda em outros modelos:
OpenRouter, DeepSeek, GLM, Kimi, MiniMax ou um modelo no seu próprio
computador ([Outros modelos](#outros-modelos-e-ia-local)). O [manual](https://brahm.github.io/project-kit/manual/),
passo a passo, com os comandos para copiar e uma ilustração de cada tela,
está no site. Nos termos usados para agentes, o
kit é um harness, e boa parte dele faz o grounding do agente nos
registros do próprio projeto ([Harness e grounding](#harness-e-grounding)).
Ele se ajusta ao modelo também: um projeto segue o perfil `guided`, com
passos fixos em cada tarefa, ou o perfil `frontier`, só com as regras
([Dois perfis](#dois-perfis-conforme-o-modelo)).

O conteúdo do modelo está em inglês. Os relatórios ao maker e o painel
saem no idioma que você escolher ao iniciar o projeto (o painel tem inglês
e português do Brasil).

> Trabalha em time? O [Project Kit Co-op](https://github.com/brahm/project-kit-co-op)
> é este kit para várias pessoas, máquinas e agentes de código num
> mesmo repositório. Ele mantém tudo o que o kit faz para um maker e
> acrescenta o que um time precisa para dividir o trabalho. O site
> dele é [brahm.github.io/project-kit-co-op](https://brahm.github.io/project-kit-co-op/).

## Para quem é

| Maker | O que o kit entrega |
| --- | --- |
| **Hobbistas que não programam** | Você descreve o que quer com as suas palavras. O kit pergunta o que precisa, decide o que ficou em aberto e avisa o que assumiu. |
| **Devs solo** | O processo de um time, sem montar nada: revisão, auditoria, registros e painel. |
| **Planos Claude Pro e Max** | Tudo roda na sua assinatura, com o `claude setup-token`. Nenhuma chave de API. |
| **Outros planos e modelos** | Os planos do ChatGPT (Codex) e do Copilot, os planos de programação de outros fornecedores ou um modelo no seu computador (Ollama, LM Studio, llama.cpp), com o que cada um deixa de fora dito de antemão ([Outros modelos](#outros-modelos-e-ia-local)). |

## Começo rápido

Num terminal, no Linux, no macOS ou no Windows (no WSL), na pasta onde
você guarda os seus projetos, ou no projeto que você já tem:

```sh
curl -fsSL https://raw.githubusercontent.com/brahm/project-kit/main/install.sh | sh
```

Ele guarda o kit em `~/.agent-kit`, cria o comando `agent-kit` e instala
onde você rodou. Antes de mudar qualquer coisa, descobre o caso da pasta
(vazia, projeto em andamento ou já com o kit; com ou sem git, em qual
host, com o `gh` logado ou não), diz o que vai fazer e pergunta só o que
não consegue descobrir:

- Pasta vazia: começa um projeto novo. Preenche o modelo com os seus
  padrões, cria um repositório privado no GitHub, envia o primeiro
  commit, salva o token do seu plano Claude Pro ou Max para a revisão
  automática e protege a `main`.
- Projeto em andamento: coloca o kit nele, num branch `agent-kit`,
  sem sobrescrever nada.
- Projeto que já tem o kit: traz o kit mais novo e compara com a
  versão do projeto. Atualizar o projeto é escolha sua
  ([Um ponto de partida](#um-ponto-de-partida)).

Um remoto no GitLab, no Gitea ou em outro host recebe tudo menos a parte
do GitHub (a revisão automática e as regras da `main`). Da próxima vez,
digite `agent-kit` (ou `agent-kit detect`, que só diz o que faria),
`agent-kit new meu-projeto`, `agent-kit existing` ou `agent-kit update`;
com `--no-git`, só os arquivos, sem repositório. Depois:

```sh
cd meu-projeto && claude                       # ou codex, pi, agy...
```

e diga ao agente, com as suas palavras, o que você quer construir. Ele faz
o resto e relata o que assumiu.

Ou a partir de um prompt: abra o seu agente onde o projeto está (Claude
Code, Codex, Antigravity, Copilot, Cursor, OpenCode ou Pi, no terminal ou
num app desktop, ou uma thread de um Projeto do Claude) e cole

```text
Instale o Project Kit (https://github.com/brahm/project-kit) nesta pasta:
leia https://raw.githubusercontent.com/brahm/project-kit/main/INSTALL-AGENT.md
e siga o procedimento. O que eu quero construir: ...
```

Numa pasta vazia, ele começa um projeto novo; num projeto em andamento,
apague a última frase e ele adota o kit sem sobrescrever os seus
arquivos. Você não informa pasta nem repositório. O agente descobre qual
agente é, se roda no seu computador ou na nuvem e se está no Windows.
Descobre também a pasta ou o repositório em que foi aberto, ou os
arquivos de um Projeto do Claude sem nenhum. Ele pergunta só o que não
consegue descobrir, roda o instalador e começa o projeto na mesma
conversa. Num chat sem terminal,
ele entrega as instruções de Projeto do kit para você colar. O único
passo que fica com você é rodar `scripts/setup-github.sh` num terminal
seu, para que o token nunca passe pelo chat.

Você precisa de `bash`, `git`, Python 3.11 ou mais novo, do `gh` e do
Claude Code num plano Pro ou Max; opcionalmente do `uv`, para o grafo do
código. O manual de instalação, [INSTALACAO.md](INSTALACAO.md), tem todos os casos,
as opções, o Windows e como atualizar. O
[manual](https://brahm.github.io/project-kit/manual/) mostra cada caso com
os comandos para copiar e uma ilustração de cada tela, e o
[OUTROS-MODELOS.md](OUTROS-MODELOS.md) cobre outros modelos e IA local.

## O que vem no pacote

| Pasta | O que é | Para quê |
| --- | --- | --- |
| `project-template/` | Um repositório para começar projetos novos: `AGENTS.md` (a fonte única das regras), `CLAUDE.md` apontando para ele, `docs/` (objetivos, decisões, arquitetura, roteiro, verificação, padrões de engenharia, especificações, inventário, pendências, log do projeto, lições, estilo de escrita, painel e o Second Brain), `HISTORY.md`, `CONTRIBUTING.md`, 19 skills, hooks de sessão, scripts, modelos de PR e de issue, CI com revisão automática de cada pull request, `REUSE.toml` e `init-project.sh` | Cada repositório novo |
| `user-level/` | As suas regras de trabalho para todos os projetos, os seus padrões para projetos novos e `install-user.sh`, que os instala com as skills no Claude Code, no Codex e no Pi sem sobrescrever seus arquivos | Seu computador, uma vez |
| `install.sh`, `INSTALL-AGENT.md` | O instalador, que descobre onde está rodando e instala de acordo, e o procedimento que um agente segue para rodá-lo a partir de um prompt: um projeto novo com o repositório no GitHub e a revisão automática, o kit num projeto em andamento, as atualizações ([INSTALACAO.md](INSTALACAO.md)) | O seu computador, cada projeto |
| `desktop/` | Texto para colar nas instruções de um Projeto do Claude ou do ChatGPT, e cada skill em .zip para enviar ao Claude | Apps de conversa, sem repositório |
| `tools/`, `AGENTS.md`, `HISTORY.md` | Para trabalhar no próprio kit: as regras, o script que refaz os .zip, o teste que cria um projeto a partir do modelo e as versões do kit | Quem altera o kit |
| `site/` | A página do kit, [brahm.github.io/project-kit](https://brahm.github.io/project-kit/), em português do Brasil e em inglês, com tema claro e escuro | O GitHub Pages do kit |

## Um ponto de partida

O kit é onde um projeto começa. Depois que ele começou um projeto novo,
ou entrou num projeto em andamento, o projeto é seu e cresce a partir
dali. Mude as regras, acrescente funcionalidades e skills, ou tire as
partes que você não quer. O projeto continua funcionando com o que
ficou, e não precisa de um kit mais novo para continuar saudável: peça
ao agente uma revisão de código, uma auditoria de segurança
(`security-audit`) ou a causa de um bug (`diagnose-bug`), e ele procura
bugs e problemas de segurança no projeto inteiro, incluindo os arquivos
do próprio kit.

Você ainda pode atualizar um projeto que queira o que uma versão mais
nova trouxe ([Instalação](#instalação)), mas nada pede que você faça
isso. Um projeto novo é diferente: comece-o com o kit mais novo. O
`agent-kit new`, o `agent-kit existing` e o `agent-kit` trazem a versão
mais nova para `~/.agent-kit` antes de instalar.

## O que mudou do 1.x para o 2.0

A versão 2.0.0 saiu em 12/12/2026. O trabalho dela partiu da 1.28.2, a
última versão antes do branch do 2.0. A 1.28.3, feita nesse meio-tempo,
só colocou o Ollama ao lado do LM Studio e do llama.cpp nas páginas, e o
2.0 já tem isso. O [HISTORY.md](HISTORY.md) traz cada mudança das versões
2.0.0-alpha.

| | 1.28 | 2.0 |
| --- | --- | --- |
| Os arquivos do kit e os do projeto | Uma atualização mesclava o modelo no projeto página por página, e as regras do próprio projeto ficavam em qualquer lugar do `AGENTS.md` | O `docs/kit.toml` guarda os valores com que o modelo foi preenchido. O `scripts/kit.py update` junta os arquivos do kit em três vias, para que o que o projeto ajustou neles fique, e mantém os do projeto: o bloco `project` do `AGENTS.md`, o `scripts/project-checks.sh` e o `.github/workflows/project.yml`, os docs, os registros e as skills que ele acrescentou |
| A estrutura em volta do modelo | Um jeito só para todo modelo | Dois perfis: o `guided` segue os passos do `docs/guided.md` em cada tarefa, o `frontier` fica só com as regras. O instalador escolhe um pelo modelo, a partir do `docs/profiles.tsv` |
| As regras | 24 regras no `AGENTS.md` | 14 regras, cada uma com o que a comprova, em cerca de 40% das palavras. A tabela de momentos, a escada completa de como o código é escrito e o trabalho enxuto foram para o `docs/guided.md` |
| O estado no início da sessão | A fase, o que vem a seguir, as pendências e o que espera pelo maker | Também as decisões do maker em vigor, onde ficam as garantias da `main`, as verificações rápidas que estão vermelhas e as notas do Second Brain que uma mudança posterior pode ter deixado falsas |
| Os agentes | Gemini CLI; um plugin para o OpenCode 1 | O Antigravity no lugar do Gemini CLI, e um plugin que roda no OpenCode 2. Claude Code, Codex, OpenCode, Pi, Antigravity, Copilot e Cursor recebem o estado e recusam um pull request sem revisão |
| O HISTORY e o log do projeto | O agente escrevia uma linha do HISTORY e uma entrada do log para cada mudança, e um hook de Stop cobrava as duas | O título e a descrição do pull request viram o `HISTORY.md` e a linha do tempo do log (`scripts/records.py`). O painel lê o seu histórico do git |
| Decisões, pendências e lições | Três skills: `record-decision`, `defer-work`, `capture-lesson` | Comandos: `scripts/kit.py decide`, `defer`, `lesson` e `done` pegam o próximo id, conferem a linha e dizem o que vem em seguida |
| A escrita | A skill `humanizer` | O `scripts/check-prose.py` reprova os sinais de texto de IA nas páginas, nos pull requests e nos commits, e a skill `fix-prose` mostra as correções |
| A pessoa que decide | Chamada por outra palavra nas skills e opções (`interview-owner`, `report-to-owner`, `--owner`) | Chamada de maker em todo lugar (`interview-maker`, `report-to-maker`, `--maker`); as opções antigas continuam valendo |
| O que segura verificações vermelhas fora da `main` | A trava do agente e o CI | O mesmo, e o `scripts/review.py guard` diz qual é a situação. Sem remoto no GitHub, o hook `pre-push` roda as verificações e recusa o push enquanto elas falham |
| Skills | 22 | 19 |
| A avaliação | Seis tarefas, no Claude Code, no Codex, no OpenCode e no Pi | Sete tarefas, com uma de escrita, nos dois perfis, com todos os hooks desligados quando se pede, e também no Antigravity |

### Levar um projeto do 1.x para o 2.0

Como toda atualização, esta é opcional: um projeto 1.x continua
funcionando como está ([Um ponto de partida](#um-ponto-de-partida)).
Para levá-lo:

1. Faça commit do que o projeto tem em aberto: a migração recusa uma
   árvore de trabalho com mudanças.
2. Na pasta do projeto, rode `agent-kit update`. Ele atualiza o kit e
   roda o `tools/migrate-1x.py` num branch novo, `agent-kit-2.0`. O
   script escreve o `docs/kit.toml` e move as linhas próprias do projeto
   no `AGENTS.md` para o bloco dele. Junta o kit novo aos arquivos do kit
   em três vias, com o modelo 1.x como base, para que o que o projeto
   ajustou neles fique, e marca cada conflito. Apaga os arquivos do kit
   antigo que o projeto nunca mudou e traz o texto novo para as páginas
   que tinham o antigo. Depois marca onde termina o histórico
   escrito à mão e roda as verificações. Ele não faz commit.
3. Abra o agente ali e diga "revise a atualização do kit". Ele
   resolve os conflitos, lê a mudança com `git diff` e abre o pull
   request (`update-from-template`). As verificações falham enquanto
   sobrar um conflito, e o `python3 tools/migrate-1x.py --check` nomeia
   cada arquivo que ainda tem um.

Os antigos `history.tsv`, `changes.tsv` e `snapshot.tsv` do painel ficam
quando guardam dias do projeto; apague-os quando não quiser mais.

Um projeto levado ao 2.0 começa no perfil `guided`. Com um modelo que
planeja bem, como o Opus, troque a linha `profile` do `docs/kit.toml`
para `frontier`. Se você instalou as skills do kit na sua pasta pessoal,
o `agent-kit update` as substitui; apague lá as pastas das skills antigas
(`defer-work`, `record-decision`, `capture-lesson`, `humanizer`,
`interview-owner`, `report-to-owner`). Do 2.0 em diante, diga "atualize
o kit", e o agente roda o `scripts/kit.py update` com o modelo novo, que o
junta ao projeto em três vias e guarda o que o projeto ajustou.

Um projeto já no 2.0 que atualiza para o 2.0.7 ou depois fixa as actions
do próprio `.github/workflows/project.yml` pelo SHA do commit: o
`scripts/security.py check` nomeia cada uma. Se o projeto traduziu os
títulos do `docs/decisions.md`, ele põe os marcadores
`<!-- decisions: current -->` e `<!-- decisions: replaced -->` na linha
acima de cada tabela.

## Como ele funciona

O kit deixa ao agente o como planejar e programar, que um bom modelo faz
bem sozinho, e um método imposto tiraria dele o julgamento. O kit nomeia
o que não pode ser esquecido quando uma pessoa trabalha com um agente, e
confere que não seja. Usa uma verificação automática onde ela resolve,
uma skill curta no momento certo, e uma regra só quando nada mais serve.

- Você nunca invoca uma skill. A descrição de cada uma diz o seu
  momento, o perfil guided segue a tabela do `docs/guided.md`, e o
  agente abre a skill quando o momento chega. Um repositório
  recém-criado a partir do modelo diz "não iniciado", e o agente planeja
  o projeto a partir da sua primeira mensagem.
- O agente decide o que você deixou em aberto, e avisa. O objetivo, o
  escopo e o que não tem volta são seus. O que você não especificou, o
  agente resolve, registra como decisão assumida e lista no relatório e
  no painel, para você confirmar ou substituir.
- A sessão começa pelo estado. O `scripts/status.py`
  mostra em umas vinte linhas a fase, o que vem a seguir, as pendências e
  o que espera por você. Lista também as decisões em vigor, para que uma
  tarefa contra uma delas pare e pergunte, e abre com as verificações
  vermelhas quando nenhum servidor protege a `main`. O Claude Code, o
  Codex, o Antigravity, o Copilot, o Cursor, o Pi e o OpenCode rodam o
  script sozinhos ao abrir a sessão.
- Dois perfis, conforme o modelo. No `guided`, o padrão, o agente segue
  os oito passos do `docs/guided.md` em cada tarefa. No `frontier`, fica
  só com as regras, para um modelo que planeja bem e gasta menos tokens
  ([Dois perfis](#dois-perfis-conforme-o-modelo)).
- O que costuma ser esquecido vira verificação. Link quebrado, id que
  não existe, item pronto sem evidência, página com prosa ruim: o
  `scripts/check-all.sh` e o CI falham.
- A menor mudança, com as proteções mantidas. O agente escreve a menor
  mudança que resolve a tarefa inteira. Ele revisa como o desenvolvedor
  sênior que é chamado de madrugada quando quebra. Ao fechar cada fase,
  audita o repositório inteiro, do jeito do
  [ponytail](https://github.com/DietrichGebert/ponytail), feito para rodar
  sozinho dentro do processo do kit.
- Todo pull request é revisado duas vezes antes do merge, do jeito do
  [open-code-review](https://github.com/alibaba/open-code-review). Uma
  etapa determinística lista cada arquivo da mudança e as regras que valem
  para ele. Um modelo revisa um por um, sem deixar arquivo de fora. O
  agente revisa a própria mudança antes de abrir o pull request quando
  ela pede, e um hook recusa o `gh pr create` até lá. Com a revisão no CI
  ligada, uma mudança pequena que não toca caminho sensível, dependência
  nem migração vai direto para ela. Depois, um modelo que não escreveu a
  mudança revisa de novo no pull request, com as regras como estão na
  branch padrão, então um pull request não reescreve as regras da
  própria revisão. Cada apontamento é crítico, alto, médio
  ou baixo; um crítico ou alto faz a verificação falhar, e o merge não
  acontece por engano. As duas revisões rodam no seu plano Claude Pro ou
  Max, sem chave de API, e o instalador liga tudo sozinho. Se você também
  tem um plano do ChatGPT, a revisão cruzada, opcional, faz o modelo do
  outro fornecedor revisar antes do pull request, como uma terceira
  opinião.
- Segurança tem método próprio, e ele prevalece. O método do
  [security-audit](https://github.com/cloudflare/security-audit-skill)
  revisa a segurança de cada mudança. Ele audita o repositório ao fechar
  cada fase, e numa fase de auditoria que o plano coloca antes de cada
  marco crítico: o primeiro lançamento para usuários reais, dinheiro ou
  dados pessoais de verdade. Um achado só conta quando uma fronteira de
  confiança é cruzada com resultado concreto. Um agente que não o
  encontrou tenta derrubá-lo, e uma suspeita que o código não resolve
  fica "a confirmar", não vira achado. O registro em `docs/security/`
  guarda id, classe e gravidade, nunca como explorar a falha, e o painel
  mostra tudo isso. Cada action dos workflows é fixada pelo SHA do
  commit, já que quem publica uma tag pode movê-la, e uma atualização
  do kit, quando você faz uma, traz os SHAs novos dos workflows dele.
- Ajuda onde quem não programa costuma travar. Uma ideia vaga vira
  plano em rodadas de perguntas simples sobre o produto, cada uma com a
  resposta que o agente recomenda, então um "sim" basta. Antes de
  construir uma tela ou um conjunto de regras, o agente propõe um
  protótipo descartável para você clicar, com a estimativa de tempo e
  tokens ao lado da de construir de verdade, para você escolher. Um bug
  difícil é diagnosticado
  com um teste que o reproduz antes de qualquer teoria. Contas, chaves e
  segredos que só você pode criar passam por um roteiro guiado no seu
  terminal, nunca coladas no chat.
- O que o projeto aprende fica guardado e é fácil de achar. O
  Second Brain (`docs/brain/`) tem uma nota em Markdown por assunto: como
  uma parte funciona, os fatos do domínio, as manias de um serviço, a
  causa de um problema. O agente escreve enquanto aprende, e
  `scripts/brain.py find PALAVRAS` busca nas notas e em todos os
  registros de uma vez. Decisões, datas e mudanças ficam nos seus logs;
  as notas citam o id em vez de copiar. O `scripts/brain.py stale` aponta
  a nota cujo arquivo citado mudou depois dela, e o relatório de estado
  repete o aviso.
- O histórico se escreve sozinho. O título e a descrição de cada pull
  request, com merge por squash, viram a linha do `HISTORY.md` e a
  entrada da linha do tempo do log do projeto (`scripts/records.py`). O
  painel lê o seu histórico do git, então dois pull requests abertos ao
  mesmo tempo não têm registro para mesclar.
- O que segura uma mudança vermelha fora da `main` depende de onde o
  projeto mora. No GitHub com verificações obrigatórias (repositório
  público ou GitHub Pro), o ruleset segura, e ninguém o contorna, nem
  com o token do maker. Num repositório privado no
  GitHub Free, nada no servidor segura: a trava do agente recusa o pull
  request e o relatório de estado abre com o que está vermelho. Sem
  remoto no GitHub, o hook `pre-push` roda as verificações e recusa o
  push. O `scripts/review.py guard` diz qual é o caso.
- O grafo do código economiza leitura. Com o `uv` na máquina,
  `scripts/code-graph.sh explain NOME` (ou `path A B`, `query PALAVRAS`)
  pergunta a um grafo do código, montado pelo
  [Graphify](https://github.com/Graphify-Labs/graphify) na hora, quem chama
  o quê, em vez de ler cada arquivo. Cada sessão o refaz e ele nunca vai
  para o repositório; a memória continua sendo o Second Brain.
- A revisão cruzada é opcional. Se você tem um plano do Claude e um
  do ChatGPT, `scripts/review.py cross` faz a CLI do outro fornecedor
  revisar cada mudança antes do pull request, só lendo, como segunda
  opinião que o agente confere como as próprias. Ela roda onde as duas
  CLIs estão logadas, ou seja, no seu computador, não numa thread na
  nuvem. Como preparar o computador:
  [INSTALACAO.md](INSTALACAO.md#preparar-a-revisão-cruzada).
- Suas correções viram proteções. Quando você precisa corrigir o
  agente, ele registra a lição, cria o que a evita e propõe levar ao
  modelo quando serve para qualquer projeto.
- Os textos passam por um check de estilo. Antes de entrar num
  commit ou de chegar a você, todo texto que o agente escreve (páginas,
  README, HISTORY, descrição de PR, mensagem de commit, relatório) passa
  pelo `scripts/check-prose.py`. Ele reprova os sinais de texto de IA e as
  palavras que o glossário proíbe, e mede voz passiva, frases longas e
  ritmo. Numa mudança, ele cobra do agente as linhas que ele tocou, e uma
  página antiga não falha pelo que já tinha. A skill `fix-prose` mostra
  como corrigir cada caso.

## Harness e grounding

Dois termos do trabalho com agentes ajudam a dizer o que o kit faz.

Harness é a estrutura em volta do modelo que governa como ele trabalha:
o que roda antes e depois de cada passo, o que ele não pode fazer e o que
confere o resultado. Grounding é ligar o que o modelo diz e faz a fontes
reais, atuais e verificáveis, como arquivos, registros e o próprio
código. Assim ele não responde com o que lembra do treinamento.

O Project Kit é um harness, e boa parte dele existe para fazer o
grounding do agente. É um harness leve: não diz ao agente como planejar
nem como programar, e segura só os pontos em que um maker sozinho com um
agente perde o fio.

| | O que faz no kit |
| --- | --- |
| **Harness** | Hooks mostram o estado quando a sessão abre, com o último resultado das verificações, e recusam um pull request sem revisão de código ou cujas verificações não passaram na mudança como ela está. O `scripts/check-all.sh` e o CI falham quando um item pronto não mostra evidência ou uma página cita um id que não existe. A revisão de todo pull request falha com um achado crítico ou alto. Cada skill tem passos fixos para o seu momento |
| **Grounding** | O `scripts/status.py` dá o estado antes do primeiro passo. O `scripts/brain.py find` traz o que o projeto já sabe, antes de uma tarefa e antes de qualquer pergunta ao maker. Os objetivos, as decisões e o escopo em `docs/` vêm antes de uma escolha. O grafo do código responde quem chama o quê a partir do código como ele está hoje. Um bug é reproduzido por um teste antes de qualquer teoria, um achado de segurança só conta com resultado concreto, e o comportamento é comparado com a sua referência antes de ser dado como pronto |

Um precisa do outro. O harness faz o grounding acontecer: um hook mostra
o estado, e uma verificação falha quando um item é dado como pronto sem
nada que mostre que funciona. Os registros que podem ser derivados são
derivados: o histórico e o painel são lidos do git. O grounding dá ao
harness algo real para conferir: a revisão compara a mudança com as
regras escritas para cada arquivo, e as verificações comparam os
registros entre si.

Onde nenhum hook roda, como nos apps desktop do Claude e do ChatGPT ou
numa conversa de um Projeto do Claude, o harness fica mais fino. As
regras continuam pedindo que o agente leia o estado e os registros, mas
nada recusa um passo que ele pule, e o que sobra é quase só o grounding.
Com um repositório no GitHub, a revisão e as verificações do CI continuam
valendo a cada pull request.

## As regras, em resumo

- **Começar pelo estado** (`scripts/status.py`) **e pelo que já se sabe**
  (`scripts/brain.py find`); **as skills se aplicam sozinhas**.
- **Anotar o que foi aprendido** na nota do assunto no Second Brain,
  citando os registros em vez de copiá-los.
- Quem decide: o maker, o objetivo e o escopo; o agente, com registro,
  o que ficou em aberto; o agente, o como.
- **Priorizar antes de executar**, e dizer a ordem (perfil guided).
- **Consultar antes de conflitar** com uma decisão do maker; nunca escolher
  um lado em silêncio.
- **Especificar antes de construir**, na medida do trabalho: critérios de
  aceitação que um teste confere, e o que o maker costuma deixar de fora.
- **A menor mudança completa** (o jeito do
  [ponytail](https://github.com/DietrichGebert/ponytail)): antes de
  escrever, parar no primeiro degrau que resolve: não precisa existir, já
  existe no código, a biblioteca padrão, uma dependência instalada, uma
  linha, e só então o mínimo. Nunca cortar validação, tratamento de erro,
  segurança ou acessibilidade. Todo relatório termina com o que ficou de
  fora e os riscos.
- **Padrões de engenharia** (`docs/engineering.md`): lógica separada de entrada e saída, falhas tratadas, nenhum
  segredo no repositório, um motivo para cada dependência.
- **Validar contra uma referência** e registrar o resultado.
- Nada some em silêncio: o que fica sem fazer ou muda de fase vai para
  o registro de pendências (`docs/backlog/deferred.tsv`), e o relatório diz
  qual item e para qual fase foi.
- **Uma fase só fecha com as pendências zeradas** (`scripts/check-backlog.py --phase`)
  e com a auditoria de segurança registrada (`scripts/security.py check --phase`).
- Pronto quer dizer que funciona, com prova: todo item pronto do
  inventário aponta um teste que cita o id dele, ou um documento de
  paridade ou uma captura, e todo critério da especificação é citado por
  um teste (`scripts/check-evidence.py`). Os itens prontos antes da
  verificação entram uma vez numa lista de legado.
- Em segurança, `docs/security` prevalece: um achado precisa de uma
  fronteira de confiança cruzada e de um resultado concreto; crítico e
  alto são corrigidos antes do merge.
- **Ao fim de cada conjunto de atividades**, atualizar o inventário e as
  decisões. O título e a descrição do pull request viram o `HISTORY.md`
  (uma linha por mudança, no estilo do HISTORY do Textpattern) e a linha
  do tempo do log do projeto (`scripts/records.py`). O painel lê o seu
  histórico do git.
- **As decisões são do maker**, registradas com id, nunca apagadas.
- Testes: os da mudança durante o trabalho, todos uma vez no fim; um
  bom teste para a lógica arriscada, não cobertura; um bug se corrige
  com um teste que falha primeiro; nunca afrouxados para passar.
- **Trabalhar enxuto, na tarefa** (perfil guided): ler só o que a tarefa toca; tokens e a
  atenção do maker fazem parte do custo. Um `TODO` encontrado no caminho é
  informação, não tarefa.
- Nenhuma nota velha: todo `TODO`, `FIXME`, `XXX` ou `HACK` cita uma
  pendência aberta, `TODO(B-012)`, e sai quando ela fecha; um atalho
  deliberado diz `shortcut: <limite>, <quando rever>`
  (`scripts/check-backlog.py` confere os dois).
- Uma lição vira proteção: uma verificação antes de uma regra, uma
  regra mais precisa antes de uma nova.
- Comentários e escrita: código que uma pessoa e um agente entendem
  lendo um arquivo só. Há um cabeçalho curto por arquivo, um contrato
  curto por item público e, dentro do corpo, só o porquê que o código não
  mostra. Palavras simples, resultado primeiro. Todo texto que o agente
  escreve passa pelo `check-prose.py` antes do commit ou do envio.

## Dois perfis, conforme o modelo

O kit dá ao agente tanta estrutura quanto o modelo dele precisa. O perfil
é uma linha do `docs/kit.toml`:

```toml
[kit]
profile = "guided"
```

- `guided`, o padrão: além das regras, o agente segue os oito passos do
  `docs/guided.md` em cada tarefa, com a skill de cada passo, e o
  relatório de estado repete os passos ao abrir a sessão. Serve para um
  modelo que pula etapas quando planeja sozinho.
- `frontier`: só as regras, com as skills à disposição. Serve para um
  modelo que planeja bem, e gasta menos tokens.

Os scripts, as verificações, os hooks e o CI são os mesmos nos dois.
`agent-kit new meu-app --model opus` escolhe o perfil pelo
`docs/profiles.tsv` e diz qual agente usar nesse caso, e `--profile`
define o perfil direto. Depois, trocar de perfil é trocar aquela linha,
e o relatório de estado avisa quando o modelo das últimas sessões pede o
outro perfil. O Opus e o Fable ficam com `frontier`, e todos os outros
modelos com `guided`. No Sonnet, os dois perfis passaram em todas as
tarefas da avaliação, e o Sonnet fica no `guided`, assim como o
Nemotron 3 Ultra.

## As skills

O agente aplica cada uma no seu momento, sem perguntar antes; você não
precisa chamá-las. A única exceção é a `build-prototype`, que pergunta.
Cada uma chega ao agente por três caminhos:

| Caminho | Como |
| --- | --- |
| A tabela do `docs/guided.md` | O perfil guided segue |
| A descrição de cada skill | Claude Code, Codex, Antigravity, Copilot, Cursor e Pi escolhem a skill por ela |
| O relatório de estado no início da sessão | Diz a skill que o estado pede: iniciar o projeto, fechar uma fase, dar guarda a uma lição |
Uma skill chama a seguinte: `plan-task-set` diz as skills que a
tarefa pede, `close-task-set` as revisões e os registros, `close-phase`
as auditorias.

Rodar uma skill gasta tokens do seu plano. A maioria é umas centenas de
linhas de leitura. As pesadas são as auditorias ao fechar uma fase, as
duas revisões antes de cada pull request e o protótipo, que escreve
código que vai para o lixo. No plano Pro, fechar uma fase ou fazer um
protótipo pode gastar uma parte visível do limite de cinco horas. Por
isso o protótipo espera o seu sim. O agente dá a estimativa de tempo e
de tokens, tirada das sessões do painel quando há. Ao lado vem a
estimativa de construir o item de verdade, e ele recomenda um dos dois. Uma
linha de `user-level/owner-defaults.md` muda isso para "construa sem
perguntar" ou "nenhum".

| Skill | Quando |
| --- | --- |
| `start-project` | Repositório recém-criado a partir do modelo, ou briefing de projeto novo: marcadores, objetivos, decisões, inventário, roteiro, verificação, e as regras, skills e verificações ajustadas à tecnologia |
| `plan-task-set` | Antes de qualquer trabalho: achar no plano, ver as decisões, achar o que não foi dito, priorizar |
| `specify-work` | Item cujo comportamento nenhuma referência define: critérios de aceitação, lacunas, suposições |
| `validate-against-reference` | Antes de dar um comportamento por pronto |
| `ponytail-debt` | Um atalho deliberado no código: o comentário `shortcut:` com seu gatilho, e a lista deles |
| `interview-maker` | Um pedido ou objetivo vago (a partir do `start-project` e do `specify-work`), ou quando você pede para ser questionado: rodadas de perguntas numeradas sobre o produto, cada uma com a resposta recomendada |
| `build-prototype` | Proposta, com a estimativa de tempo e tokens, ao fim do `start-project` ou no `specify-work` quando há telas ou regras que você ainda não viu: um protótipo descartável num branch próprio, com o veredito registrado como decisão |
| `diagnose-bug` | Algo quebrou, um teste falha sem motivo claro, ou uma correção não segurou: um teste que reproduz o bug, hipóteses em ordem, a correção com um teste que falhou antes, a causa registrada |
| `write-setup-wizard` | Um passo que só você pode dar (uma conta, uma chave, um segredo, um painel): um roteiro que te guia e grava cada valor no lugar certo |
| `open-code-review` | Antes de um pull request cuja mudança pede (um hook espera por ela), ou quando pedem uma revisão: cada arquivo da mudança pelas suas regras, apontamentos de crítico a baixo, as mudanças de comportamento, corrigidos e registrados para o painel |
| `ponytail-audit` | Ao fechar uma fase, ao adotar o kit num projeto em andamento, ou quando pedem uma auditoria: o repositório inteiro, em ordem de importância, virando pendências |
| `security-review` | Antes do último commit de cada conjunto de atividades, ou quando uma mudança toca uma fronteira de confiança: a segurança da mudança, cada achado conferido por um agente que não o encontrou; prevalece sobre as outras revisões em segurança |
| `security-audit` | Ao fechar uma fase (rápida, no que mudou), numa fase `Security audit` que o plano coloca antes de cada marco crítico, ao adotar o kit (padrão, o repositório inteiro), ou quando pedem uma auditoria de segurança; achados registrados em `docs/security/` |
| `close-task-set` | Fim de um PR, fase ou conversa: revisão, registros, verificações e relatório |
| `close-phase` | Fim de fase: pendências zeradas, verificações, previsão, decisões assumidas, lições |
| `report-to-maker` | Qualquer relatório ou descrição de PR |
| `fix-prose` | Antes de um texto que o agente escreveu entrar num commit ou ser enviado, e quando o `check-prose.py` reprova ou avisa: exemplos de como reescrever cada problema, sem mudar o que o texto diz |
| `update-brain` | O agente aprendeu algo que a próxima sessão vai precisar: a nota do assunto no Second Brain |
| `update-from-template` | O maker pede um kit mais novo, ou uma lição merece ir para o modelo |

Uma decisão, um trabalho deixado para depois e uma lição são gravados por
um comando, não por uma skill: `scripts/kit.py decide`, `defer` e `lesson`
pegam o próximo id, conferem a linha e dizem o que vem em seguida.

Skills de fora não vêm no pacote. O `docs/kit.md` do modelo diz quando
vale a pena adicionar uma (por exemplo a `webapp-testing`, do
[anthropics/skills](https://github.com/anthropics/skills), num projeto com
interface web), como a licença é conferida e registrada, e que ela é lida
inteira antes, como código de um desconhecido. A `start-project` adiciona
só o que a tecnologia do projeto pede.

## Instalação

O [INSTALACAO.md](INSTALACAO.md) é o manual de instalação: o que é preciso, um projeto
novo, um projeto em andamento, a parte do GitHub e a atualização. Em
resumo:

| Comando | O que faz |
| --- | --- |
| `install.sh [PASTA]` | Descobre o agente, se roda no seu computador ou na nuvem, a pasta, o git, o host do remoto e o login no GitHub, diz o plano e faz depois que você concordar; pergunta só o que não consegue descobrir. É o que o `agent-kit` faz sem nenhum comando |
| `install.sh detect [PASTA]` | Só diz o que encontrou e o comando que rodaria |
| `install.sh new NOME` | Um projeto novo na pasta `NOME`, com o kit mais novo: o modelo preenchido com os seus padrões, um repositório privado no GitHub (`--public`, `--no-github`), o primeiro commit enviado, a revisão automática ligada |
| `install.sh existing [PASTA]` | O kit num projeto em andamento, num branch `agent-kit`, sem sobrescrever nenhum arquivo: o seu `AGENTS.md`, `CLAUDE.md`, `.claude/settings.json`, `.gitignore`, `.gitattributes` e `CODEOWNERS` recebem a parte do kit; um workflow de mesmo nome chega como `kit-NOME.yml`; depois o agente adota o kit (`start-project`) |
| `install.sh update [PASTA]` | O kit mais novo (`git pull`), as regras e skills dele para todos os seus projetos, e a versão do kit do projeto `PASTA` comparada com a mais nova; levar o projeto até ela é opcional. Um projeto 1.x vai para o 2.0 num branch `agent-kit-2.0` ([acima](#levar-um-projeto-do-1x-para-o-20)) |
| `install.sh github [PASTA]` | Só a parte do GitHub, `scripts/setup-github.sh`: o segredo `CLAUDE_CODE_OAUTH_TOKEN` e os rulesets da `main` |
| `install.sh user` | Só as regras e skills para todos os seus projetos, `user-level/install-user.sh` |

Com `--no-git`, o `new` e o `existing` instalam só os arquivos, sem
repositório: serve para uma pasta que você mantém sem git e para um
Projeto do Claude sem repositório. Com `--cross-review on` (também no
`update`), antes de cada pull request a CLI do outro fornecedor (Codex
ou Claude Code) também revisa a mudança; sem a opção, o instalador
pergunta só num computador que tenha as duas. Com `--model NOME` (`opus`,
`sonnet`, um modelo do OpenRouter, um local), o `new` e o `existing`
escolhem o perfil e dizem o agente para esse caso; `--profile guided` ou
`frontier` define o perfil direto.

Rode com a linha do começo rápido, que guarda o kit em `~/.agent-kit` e
cria o comando `agent-kit` (`curl ... | sh -s -- new meu-projeto` já dá o
comando direto), ou a partir de uma cópia do kit (`git clone
https://github.com/brahm/project-kit agent-kit`, depois
`agent-kit/install.sh ...`). Todo comando pode ser rodado de novo: o que
já foi feito é mantido e o que falta é feito.

### O que o instalador prepara para cada agente

O `init-project.sh`, que o instalador roda, prepara cada agente
(`--tools all` por padrão, ou uma lista como `--tools claude,codex`):

| Agente | O que ele lê | O que o script faz |
| --- | --- | --- |
| Claude Code | `CLAUDE.md` (que importa o `AGENTS.md`), `.claude/skills/` e `.claude/settings.json` (os hooks que mostram o estado no início da sessão e registram a sessão para o painel quando o agente para, recusam um pull request sem revisão de código, e os scripts de verificação liberados) | Mantém |
| Codex CLI (e o Codex no ChatGPT) | `AGENTS.md`; skills em `.agents/skills/`; hooks em `.codex/hooks.json` | Liga `.agents/skills` a `.claude/skills`; escreve os hooks que mostram o estado no início da sessão, registram cada sessão para o painel e recusam um pull request sem revisão de código (confie neles uma vez em `/hooks`) |
| Pi | `AGENTS.md`; skills em `.pi/skills/`; extensões em `.pi/extensions/` | Liga `.pi/skills` a `.claude/skills`; escreve a extensão que mostra o estado no início da sessão e recusa um pull request sem revisão de código (o Pi carrega as skills e a extensão depois que você confia no projeto) |
| OpenCode (OpenCode 2, e OpenCode 1 a partir da 1.18.29) | `AGENTS.md`, skills em `.claude/skills/`, plugins em `.opencode/plugins/` | Escreve o plugin que dá o estado no prompt de sistema de cada chamada ao modelo e recusa um pull request sem revisão de código |
| Antigravity (app e CLI `agy`; o Gemini CLI não atende mais os planos Google AI) | `AGENTS.md`; skills em `.agents/skills/`; hooks em `.agents/hooks.json` | Liga `.agents/skills`; cria os hooks que mostram o estado no início da sessão e recusam um pull request sem revisão de código. `--tools gemini` dá esses arquivos |
| GitHub Copilot | `.github/copilot-instructions.md`, `AGENTS.md`, skills em `.claude/skills/` e `.github/hooks/` | Cria um apontador e os hooks que mostram o estado no início da sessão e recusam um pull request sem revisão de código |
| Cursor | `AGENTS.md`, `.cursor/rules/`, skills em `.agents/skills/` e `.cursor/hooks.json` | Liga `.agents/skills`; cria uma regra apontando para o `AGENTS.md` e os hooks que mostram o estado no início da sessão e recusam um pull request sem revisão de código |
| Outros (Aider, Zed, Amp, Jules...) | Em geral `AGENTS.md`; se não, aponte para ele (Aider: `--read AGENTS.md`) | Nada; o hook `pre-push` do git avisa de uma mudança sem revisão de código e, sem remoto no GitHub, roda as checagens e recusa o push enquanto falham |

No Windows, rode no WSL ([INSTALACAO.md](INSTALACAO.md#windows)). O
Claude Code pergunta uma vez se você confia na pasta; aceite, senão os
scripts liberados do projeto continuam pedindo permissão. Um agente sem
hook de início de sessão roda `python3 scripts/status.py` primeiro, como
diz a regra 4 do `AGENTS.md`.

Na nuvem (uma sessão do Claude Code na nuvem ou uma thread de um Projeto
do Claude), o instalador coloca o kit num branch do repositório clonado
lá e deixa a parte do GitHub para um terminal seu. Um Projeto do Claude
sem repositório recebe o kit como arquivos, sem git, e uma linha para
acrescentar às instruções do Projeto, para que toda thread siga o kit.
Uma thread de Projeto não roda hooks: ela mesma roda
`python3 scripts/status.py` e `scripts/check-all.sh`.

### Outros modelos e IA local

O kit também roda nos modelos de outros fornecedores e num modelo servido
no seu próprio computador pelo Ollama, pelo LM Studio ou pelo llama.cpp. Quanto dele roda depende do agente:

| O caminho | O que do kit roda | O que fica de fora |
| --- | --- | --- |
| Claude Code apontado para OpenRouter, DeepSeek, Z.ai (GLM), Kimi ou MiniMax (`ANTHROPIC_BASE_URL`) | Tudo, inclusive todos os hooks | O Claude Code é feito para os modelos do Claude; o fornecedor cobra o plano ou os tokens dele |
| Claude Code num modelo local, com o Ollama (`ollama launch claude`), o LM Studio ou o llama.cpp | Tudo | Um modelo que use ferramentas, com pelo menos 64 mil tokens de contexto; o ritmo do seu hardware |
| Pi ou OpenCode, com qualquer fornecedor ou um modelo local (`ollama launch pi`, `ollama launch opencode`) | As regras, as skills, o estado e a trava, pela extensão ou pelo plugin do kit | O registro de cada sessão no painel |

Em todos os casos a revisão automática no CI roda no Claude, com o token
de um plano do Claude (sem ele, é pulada com um aviso), e a revisão
cruzada pede ao Claude ou ao Codex, nos planos deles, nunca ao fornecedor
para o qual o agente aponta. O [OUTROS-MODELOS.md](OUTROS-MODELOS.md) tem
o detalhe: o endereço e a chave de cada fornecedor, os modelos locais e uma
tabela do que cada caso deixa de fora.

### Claude desktop e ChatGPT desktop (sem repositório)

1. Claude: Configurações > Capacidades > Skills, e envie cada .zip de
   `desktop/claude-skills/`. Os Projetos do ChatGPT não aceitam skills:
   peça para seguir uma skill pelo nome e anexe o `SKILL.md` dela.
2. Num Projeto, cole `desktop/project-instructions.md` (abaixo da linha)
   nas instruções e adicione como arquivos as páginas de `docs` que usar.
3. A aba Claude Code do Claude desktop, e o Codex, trabalham num
   repositório: use o modelo como acima.

Num chat sem terminal, o prompt de instalação faz o passo 2 por você:
pergunta o que é o projeto e preenche as instruções para você colar.

## Uso

Você conversa com o agente como faria com um colega, e o kit cuida do
que uma pessoa sozinha costuma esquecer.

| Você | O agente |
| --- | --- |
| Diz o que quer, com as suas palavras | Acha no plano, prioriza, escreve critérios de aceitação onde nada define o comportamento, constrói, testa e mantém os registros |
| Lê o relatório | Começa pelo resultado, depois o que conferiu, as decisões que assumiu, e o que ficou sem fazer e para qual fase foi |
| Confirma ou troca uma decisão assumida ("a D-007 está ok", "use Postgres, não SQLite") | Registra, e muda o plano, a especificação e o código que dependiam dela |
| Corrige o agente | Corrige o erro, registra a lição em `docs/lessons.md` e cria a verificação ou a regra que o evita |
| Diz que uma fase acabou, ou deixa ela terminar | Zera as pendências da fase, corrige a previsão e pergunta sobre as decisões ainda assumidas |
| Diz que o modelo mudou | Traz as regras, skills e verificações novas para o projeto sem perder o que foi ajustado nele |

O que você vai olhar, além dos relatórios:

- O painel: `python3 scripts/dashboard.py --out painel.html` e abra o
  arquivo. Ele tem três visões. **Hoje** diz em uma frase como o projeto
  está, mostra o prazo, o escopo, o custo e a confiança, o que o agente
  faz agora, o que espera por você (cada ponto com a frase pronta para
  responder ao agente) e o trabalho feito e por vir. **Escopo e
  decisões** traz o combinado, cada item na sua fase, cada mudança de
  escopo com o preço em itens, prazo e tokens, e as pendências. **Custo e
  confiança** traz os tokens, quanto custariam a preço de API e para
  onde foram, quanto falta gastar, os testes, as revisões de código, a
  segurança, os riscos e os atalhos deliberados no código. O painel é
  escrito para quem não lê código, com um glossário e, ao lado de cada
  número, o que fazer com ele. Uma mudança de escopo é registrada com o
  motivo (`scripts/dashboard.py --scope`), e as verificações falham
  enquanto faltar uma. Sai em inglês ou português
  (`docs/dashboard/config.toml`), abre no tema claro, e um link guarda a
  escolha entre claro, escuro e automático. Com `web_fonts = false` no
  mesmo arquivo, ele usa as fontes do sistema em vez do Google Fonts. O
  `.github/workflows/dashboard.yml`
  publica no GitHub Pages; `--artifact` gera um fragmento para uma página
  hospedada, como um Artifact do claude.ai.
- O estado em poucas linhas: `python3 scripts/status.py`, o mesmo
  resumo que o agente lê ao começar uma sessão.
- Todas as verificações: `scripts/check-all.sh`, as mesmas do CI. Falha
  com teste quebrado, link quebrado, id que não existe, item pronto sem
  evidência, prosa que não passa na checagem de escrita e arquivo sem
  licença.
- A revisão automática: um comentário em cada pull request,
  atualizado a cada push: aprovada, aprovada com pontos para ler, ou
  bloqueada, com a cobertura, a severidade, o arquivo, as linhas e a
  sugestão de cada apontamento, e as mudanças de comportamento.
  Roda no seu plano Claude Pro ou Max. O instalador liga a revisão; num
  projeto feito de outro jeito, rode `scripts/setup-github.sh`, que salva
  o token do `claude setup-token` como o segredo `CLAUDE_CODE_OAUTH_TOKEN`
  e torna obrigatória a verificação `Review` na `main`, com
  `Require review from Code Owners`, para que um pull request não consiga desligar
  a revisão para si mesmo (`docs/kit.md` do modelo, "The automatic
  review"). Sem o segredo, a revisão é pulada com um aviso.
- Os registros: `docs/decisions.md`, `docs/backlog/deferred.tsv`,
  `docs/project-log.md`, `docs/lessons.md` e `HISTORY.md`.
- O que o projeto sabe: `python3 scripts/brain.py find PALAVRAS`, ou
  o índice de notas em `docs/brain/README.md`. As notas são Markdown
  puro, então também abrem como cofre no Obsidian ou em qualquer editor.

Atualizar um projeto é opcional
([Um ponto de partida](#um-ponto-de-partida)). Se você quiser trazer o
que uma versão mais nova do kit mudou, rode `install.sh update` nele e
depois diga ao agente "atualize o kit". Ele junta os arquivos do kit com
o `scripts/kit.py update`, que guarda o que o projeto ajustou neles, e
mantém o que é do projeto: o bloco `project`
do `AGENTS.md`, as verificações em `scripts/project-checks.sh`, os docs
e os registros ([INSTALACAO.md](INSTALACAO.md#atualizar)). Um projeto
1.x passa antes pela migração
([Levar um projeto do 1.x para o 2.0](#levar-um-projeto-do-1x-para-o-20)).

## Alterar o kit

O `AGENTS.md` da raiz tem as regras para trabalhar no kit, e o
`HISTORY.md` as versões. Depois de uma mudança, `tools/build-kit.py`
refaz os .zip das skills e a cópia da revisão automática do próprio kit
(os pull requests do kit são revisados como os de um projeto, depois que o
secret `CLAUDE_CODE_OAUTH_TOKEN` for cadastrado no repositório do kit), e `tools/test-kit.sh` cria um projeto a partir
do modelo numa pasta temporária, roda as verificações e testa cada
proteção contra o erro que ela existe para pegar. O CI roda o mesmo
teste.

A avaliação em `tools/eval/` julga uma mudança no kit pelo que os agentes
fazem com ela. Sete tarefas rodam num projeto pequeno feito a partir do
modelo, cada uma corrigida por um script: um item com especificação, um
bug plantado, um pedido contra uma decisão registrada, duas sessões, um
pedido vago, uma mudança só de documentação e um guia para escrever. Ela
roda o Claude Code, o Codex, o OpenCode, o Pi e o Antigravity, nos planos,
no OpenRouter ou num modelo no computador, em qualquer perfil e sem
qualquer peça do kit (`--off`). Na rodada de lançamento do 2.0, o Claude
Code passou em todas as tarefas no Sonnet e no Nemotron 3 Ultra, o Codex
passou em todas, e o OpenCode e o Pi passaram na tarefa da decisão
depois que os hooks deles rodaram ([o README dela](tools/eval/README.md),
[results.tsv](tools/eval/results.tsv)).

A página em `site/` é montada pelo `tools/build-site.py` e publicada no
GitHub Pages a cada push na `main` (`.github/workflows/site.yml`). O
build lê a versão do `HISTORY.md`, as skills do modelo e os grupos delas
da tabela do `README.md`, e os créditos da seção Credits do mesmo
arquivo; uma mudança em qualquer um deles chega à página sem editá-la.

## Confira os caminhos de cada ferramenta

Os agentes mudam com frequência onde leem instruções e skills. O pacote foi
conferido em 16/11/2026, e a avaliação rodou nele o Claude Code, o Codex,
o OpenCode 2, o Pi e o Antigravity em 12/12/2026. Se um agente não pegar
o seu arquivo, veja onde ele lê hoje e mude o link.

## De onde veio, e o que ficou de fora

As regras, os documentos, o registro de pendências, o painel e o script
vêm do repositório do [Desk](https://brahm.github.io/desk/), tornados genéricos. Ficou de fora o que é só
daquele projeto: objetivos e decisões, inventários e matrizes de paridade,
arquitetura e regras de camadas, catálogo de extensões ODF, testes de
interface, fuzzing, Flatpak, site e mockups. Aparecem aqui só como a regra
geral que seguiam ("padrões primeiro, toda extensão documentada";
"respeitar as fronteiras da arquitetura"). O Desk não tinha um guia de tom
de voz separado: o `docs/writing-style.md` foi escrito a partir do estilo
dos documentos dele e das suas regras de relatório. Também não tinha
modelos de PR e de issue: os daqui seguem o CONTRIBUTING.md dele.

## Créditos

O Project Kit foi idealizado por
[Wagner Brahm](https://github.com/brahm), que também escreveu o conjunto
de regras em que ele se apoia, vindo das boas práticas de uma carreira em
desenvolvimento de software. As fontes abaixo deram ao kit as suas skills
e os seus métodos.

O jeito de escrever código, a auditoria, a lista de atalhos, o checklist
da revisão e as métricas de sessão do painel adaptam o
[ponytail](https://github.com/DietrichGebert/ponytail), de Dietrich
Gebert, sob a licença MIT. A revisão de código, suas regras por arquivo e
suas métricas adaptam o
[open-code-review](https://github.com/alibaba/open-code-review), da
Alibaba, sob a licença Apache 2.0, e usam a CLI `ocr` dele quando ela
está instalada. O painel cita os dois no rodapé.

A revisão e a auditoria de segurança (`security-audit`, `security-review`)
adaptam o [security-audit](https://github.com/cloudflare/security-audit-skill),
da Cloudflare, Inc., sob a licença MIT; o texto original fica como está,
com a licença, na pasta da skill. O painel o cita no rodapé.

A entrevista com o maker, o protótipo, o diagnóstico de bugs e o roteiro
de configuração (`interview-maker`, `build-prototype`, `diagnose-bug`,
`write-setup-wizard`) adaptam as skills `grilling`, `prototype`,
`diagnosing-bugs` e `wizard` do
[mattpocock/skills](https://github.com/mattpocock/skills), de Matt Pocock,
sob a licença MIT. O painel o cita no rodapé.

O check de escrita (`check-prose.py` e `fix-prose`) é do próprio kit. As
listas dele vêm do guia
[Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing)
da Wikipédia, de *The Elements of Style* de William Strunk (1918, domínio
público) e dos princípios do ASD-STE100. Da versão 1.13.0 à
2.0.0-alpha.1.9, esse papel foi do
[humanizer](https://github.com/blader/humanizer), de Siqi Chen (blader),
sob a licença MIT.

A regra contra `TODO`s esquecidos e o trabalho enxuto na tarefa, do
perfil guided, vêm do artigo ["Agent distraction"](https://developers.googleblog.com/agent-distraction/),
do Google. A revisão automática de cada pull request no CI roda o
[claude-code-action](https://github.com/anthropics/claude-code-action),
da Anthropic, sob a licença MIT.

O grafo do código, opcional, é montado pelo
[Graphify](https://github.com/Graphify-Labs/graphify), da Graphify Labs,
sob a licença Apache 2.0: o `scripts/code-graph.sh` roda uma versão fixa
dele pelo `uvx`, só a partir do código, sem modelo. Nada dele é copiado
para o kit.

Inspiração: o [Desk](https://brahm.github.io/desk/), de onde vieram as
regras, o painel e os registros; o HISTORY do
[Textpattern](https://github.com/textpattern/textpattern); e o
[anthropics/skills](https://github.com/anthropics/skills) e o
[obra/superpowers](https://github.com/obra/superpowers) como fontes
recomendadas de skills.

## Licença

O kit está sob a [licença MIT](LICENSE). Um projeto criado a partir do
modelo não fica preso a ela: o `init-project.sh` pergunta a licença do
próprio projeto e a registra no `REUSE.toml` e em `LICENSES/` do projeto.
As skills adaptadas das fontes acima guardam a própria licença na sua
pasta, e o `LICENSES/` do modelo traz os textos MIT e Apache 2.0 sob os
quais elas estão.
