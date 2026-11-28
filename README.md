# O novo Docker — os recursos para rodar o seu agente de IA numa caixa

[![O novo Docker](guia/assets/banner.jpg)](https://inematds.github.io/novo-docker/guia/)

**🇧🇷 [Português](README.md) · 🇺🇸 [English](README.en.md) · 🇪🇸 [Español](README.es.md)**

**O novo Docker põe o seu agente de IA numa caixa: o Claude Code e o Codex trabalham sozinhos longe do resto do seu computador e sem ver a sua chave. Aqui estão os recursos, para quem é cada um e quanto custa.**

## O que é

Em 19/11/2026 a Docker lançou a marca nova e passou a se apresentar como a casa segura dos agentes de IA, com esses produtos no centro. Os agentes são o Claude Code, o Codex e outros programas que leem arquivos e rodam comandos por você. Este kit gratuito explica, sem jargão, os sete recursos que vieram com essa virada: o Docker Sandboxes (uma caixa só para o agente), a rede em três níveis, a chave fora da caixa, os kits, o AI Governance, as Hardened Images e o MCP Gateway. Traz também o `recursos.sh`, que olha a pasta do seu projeto e diz quais recursos valem para você, com os comandos de cada um. Ele só lê a pasta e nunca mostra uma senha. Precisa só de um terminal com bash (Linux, macOS ou WSL no Windows).

É um kit independente do INEMA, não um produto da Docker.

## 📖 Guia de uso

Guia completo (landing + passo a passo, sem nada técnico): **https://inematds.github.io/novo-docker/guia/**

## Para começar: cole este pedido na sua IA

Abra o Claude Code ou o Codex na pasta do seu projeto e cole:

> Baixe o kit https://github.com/inematds/novo-docker numa pasta temporária, fora deste projeto, e leia o README, o RECURSOS.md e o LIMITES.md. Depois rode `bash <pasta-do-kit>/recursos.sh .` aqui no meu projeto e me explique, em linguagem simples, quais recursos do novo Docker valem para mim: o que cada um faz, quanto custa, e a ordem em que eu deveria ligar. Confira cada comando na documentação oficial da Docker antes de me sugerir. Nunca abra nem mostre o conteúdo de um `.env` ou de uma chave. Não instale, não mude e não apague nada antes do meu sim.

Mais pedidos prontos em [`prompts/PROMPTS.md`](prompts/PROMPTS.md).

## Os recursos em uma tabela

| # | recurso | o que faz por você | novo? | custo |
|---|---|---|---|---|
| 1 | **Docker Sandboxes** (`sbx`) | o agente roda numa máquina virtual só dele, longe do resto do computador; com `--clone`, mexe numa cópia do projeto | no topo do menu (NEW) | grátis no seu computador; nuvem de US$ 0,07 a 1,12 por hora |
| 2 | **Rede em três níveis** | aberta, equilibrada (só o básico) ou fechada; libera um endereço por vez | com o Sandboxes | grátis |
| 3 | **Chave fora da caixa** | a chave fica no seu computador; o agente vê só `proxy-managed` | com o Sandboxes | grátis |
| 4 | **Kits** | soma um poder ao agente (ex.: ler a web pelo Firecrawl) liberando um único endereço | Early Access (16/11) | — |
| 5 | **AI Governance** | a empresa define as regras uma vez e elas valem em toda máquina, com registro | no topo do menu (NEW) | sob consulta |
| 6 | **Hardened Images** | imagens enxutas, quase zero falhas conhecidas, sem root | já existia (grátis desde 17/12/2025), agora no centro | Community grátis |
| 7 | **MCP Gateway** | os servidores MCP rodam isolados, com a chave e o registro de cada chamada | já existia (aberto), versão empresa por convite | aberto grátis |

Detalhes, fontes e comandos de cada um em [`RECURSOS.md`](RECURSOS.md).

**Um cuidado:** no jeito padrão, a pasta do projeto entra na caixa em leitura e escrita: o que o agente mudar ou apagar ali muda de verdade, e o `.env` com as suas senhas ele lê. Com `--clone` (projeto no Git), ele edita uma cópia e a pasta fica só para leitura. O `recursos.sh` marca isso como **URGENTE**, e o kit irmão [docker-do-agente](https://github.com/inematds/docker-do-agente) tem um teste que confere a sua caixa por dentro.

---

## Instalação técnica

### Pré-requisitos
- `bash`, `find`, `grep`, `sed` (Linux, macOS ou WSL).
- Para os testes: `python3`.
- Para USAR os recursos: o `sbx` (Sandboxes), uma conta Docker grátis (Hardened Images) ou o Docker Desktop 4.62+ com o MCP Toolkit (MCP Gateway). O kit não instala nada disso.

### Arquivos
| arquivo | o que é |
|---|---|
| `recursos.sh` | lê a pasta do projeto e monta o plano: quais recursos usar e os comandos de cada um |
| `RECURSOS.md` | os 7 recursos: o que faz, para quem, custo, comandos e fonte oficial |
| `testes/test_recursos.py` | 11 testes offline |
| `exemplos/projeto-demo/` | projeto de mentira (Node, Postgres, `.env` falso, MCP) |
| `exemplos/saida-projeto-demo.txt` | saída real do `recursos.sh` no projeto de mentira (28/11/2026) |
| `LIMITES.md` | o que o kit não garante e o que não foi testado |
| `prompts/PROMPTS.md` | pedidos prontos para colar no agente |

### Uso
```bash
git clone https://github.com/inematds/novo-docker && cd novo-docker
./recursos.sh ~/meu-projeto            # plano em texto
./recursos.sh ~/meu-projeto --time     # você tem time: liga a parte do AI Governance
./recursos.sh ~/meu-projeto --json     # uma linha JSON, para script
```
Saída: `0` = plano feito · `2` = erro de uso. Cada recurso vem marcado `[use]`, `[URGENTE]`, `[opcional]` ou `[espera]`, com o porquê e os comandos. Linhas com `$` são comandos; linhas com `→` são instruções.

O que ele olha: `CLAUDE.md`/`.claude`, `AGENTS.md`/`.codex`, `GEMINI.md`, `.cursor` (agente); `package.json`, `requirements.txt`/`pyproject.toml`, `go.mod`, `Cargo.toml` (endereços de pacote); `.env*` (só os NOMES das variáveis, nunca o valor; `.env.example` não conta); `Dockerfile*` e `compose*.yml` (imagens oficiais que têm versão blindada); `.mcp.json`, `.cursor/mcp.json`, `.vscode/mcp.json`, `.claude/settings*.json` (servidores MCP).

### Testes
```bash
python3 -m pytest -q testes      # ou: python3 testes/test_recursos.py
```
Os 11 casos: pasta vazia dá os 7 recursos · com Git sugere `--clone`, sem Git avisa · acha Claude e Codex · `.env` vira `sbx secret set` **sem mostrar o valor** · `.env.example` não conta · rede pelos pacotes · imagens oficiais viram `dhi.io/…` (imagem de empresa não) · MCP vira Gateway · `--time` liga o Governance · não muda nada na pasta · erro de uso sai com 2. Resultado em 28/11/2026: 11/11 OK.

### Limites
Ver [`LIMITES.md`](LIMITES.md). Principal: **os comandos do `sbx`, dos kits, das Hardened Images e do MCP Gateway saem da documentação oficial (lida em 28/11/2026) e não foram rodados na máquina onde o kit foi feito.** O que roda aqui é o `recursos.sh`, que só lê a pasta.

## O processo, do início ao fim

Quem faz: 🧠 sessão com o Nei · ⚙️ script · 🤖 `claude -p`

1. 🧠 Ler as páginas oficiais (docs.docker.com, docker.com/blog) e atualizar `RECURSOS.md` com a data da leitura.
2. ⚙️ `python3 -m pytest -q testes` → 11 testes OK.
3. ⚙️ `./recursos.sh exemplos/projeto-demo > exemplos/saida-projeto-demo.txt` (com o caminho relativo).
4. 🧠 Guia PT/EN/ES em `guia/` (skill projetos-landing-guia), revisor independente, push.
5. 🧠 Portal (skill atualiza-portal) e tópico no INEMA.DEV.
6. 🤖 Vídeos 16:9 e 9:16 no lives4 pelo vigia `continua` (fila do x3); o link entra no guia, no portal e no tópico.

## Licença

MIT · kit do [INEMA.CLUB](https://inema.club)
