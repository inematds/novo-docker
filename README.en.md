# The new Docker — the features for running your AI agent in a box

[![The new Docker](guia/assets/banner-en.jpg)](https://inematds.github.io/novo-docker/guia/en/)

**🇧🇷 [Português](README.md) · 🇺🇸 [English](README.en.md) · 🇪🇸 [Español](README.es.md)**

**The new Docker puts your AI agent in a box: Claude Code and Codex work on their own without deleting files from your computer or seeing your key. Here are the features, who each one is for and how much it costs.**

## What it is

On 11/19/2026 Docker launched its new brand and began presenting itself as the safe home for AI agents. Agents are Claude Code, Codex and other programs that read files and run commands for you. This free kit explains, without jargon, the seven features that came with this shift: Docker Sandboxes (a box just for the agent), networking in three levels, the key outside the box, kits, AI Governance, Hardened Images and MCP Gateway. It also includes `recursos.sh`, which looks at your project folder and tells you which features apply to you, with the commands for each one. It only reads the folder and never shows a password. All you need is a terminal with bash (Linux, macOS or WSL on Windows).

This is an independent INEMA kit, not a Docker product.

## 📖 User guide

Full guide (landing + step by step, nothing technical): **https://inematds.github.io/novo-docker/guia/en/**

## To get started: paste this request into your AI

Open Claude Code or Codex in your project folder and paste:

> Read the repository https://github.com/inematds/novo-docker (the README, RECURSOS.md and LIMITES.md). Then run `recursos.sh` in this folder and explain to me, in plain language, which features of the new Docker apply to me: what each one does, how much it costs, and the order in which I should turn them on. Check every command against Docker's official documentation before suggesting it to me. Never open or show the contents of a `.env` or a key. Do not install, change or delete anything before I say yes.

More ready-made requests in [`prompts/PROMPTS.md`](prompts/PROMPTS.md) (in Portuguese).

## The features in one table

| # | feature | what it does for you | new? | cost |
|---|---|---|---|---|
| 1 | **Docker Sandboxes** (`sbx`) | the agent runs in a virtual machine of its own; delete the box and what it did is gone | new (11/19) | free on your computer; cloud from US$ 0.07 to 1.12 per hour |
| 2 | **Networking in three levels** | open, balanced (just the basics) or closed; allows one address at a time | new, with Sandboxes | free |
| 3 | **Key outside the box** | the key stays on your computer; the agent only sees `proxy-managed` | new, with Sandboxes | free |
| 4 | **Kits** | adds a power to the agent (e.g. reading the web through Firecrawl) by allowing a single address | new, Early Access | — |
| 5 | **AI Governance** | the company sets the rules once and they apply on every machine, with logging | new (11/19) | on request |
| 6 | **Hardened Images** | lean images, near-zero known vulnerabilities, no root | already existed (free since 12/17/2025), now at the center | Community free |
| 7 | **MCP Gateway** | MCP servers run isolated, with the key and a log of every call | already existed (open source), enterprise version by invitation | open source free |

Details, sources and commands for each one in [`RECURSOS.md`](RECURSOS.md) (in Portuguese).

**One caution:** the project folder goes into the box with read and write access. If there is a `.env` with your passwords in it, the agent can read it. `recursos.sh` flags this as **URGENTE**, and the sister kit [docker-do-agente](https://github.com/inematds/docker-do-agente) has a test that checks your box from the inside.

---

## Technical installation

### Prerequisites
- `bash`, `find`, `grep`, `sed` (Linux, macOS or WSL).
- For the tests: `python3`.
- To USE the features: `sbx` (Sandboxes), a free Docker account (Hardened Images) or Docker Desktop 4.62+ with the MCP Toolkit (MCP Gateway). The kit installs none of this.

### Files
| file | what it is |
|---|---|
| `recursos.sh` | reads the project folder and builds the plan: which features to use and the commands for each one |
| `RECURSOS.md` | the 7 features: what it does, for whom, cost, commands and official source |
| `testes/test_recursos.py` | 10 offline tests |
| `exemplos/projeto-demo/` | pretend project (Node, Postgres, fake `.env`, MCP) |
| `exemplos/saida-projeto-demo.txt` | real output of `recursos.sh` on the pretend project (11/28/2026) |
| `LIMITES.md` | what the kit does not guarantee and what was not tested |
| `prompts/PROMPTS.md` | ready-made requests to paste into the agent |

### Usage
```bash
git clone https://github.com/inematds/novo-docker && cd novo-docker
./recursos.sh ~/meu-projeto            # plano em texto
./recursos.sh ~/meu-projeto --time     # você tem time: liga a parte do AI Governance
./recursos.sh ~/meu-projeto --json     # uma linha JSON, para script
```
Exit: `0` = plan done · `2` = usage error. Each feature comes marked `[use]`, `[URGENTE]`, `[opcional]` or `[espera]`, with the reason and the commands. Lines with `$` are commands; lines with `→` are instructions.

What it looks at: `CLAUDE.md`/`.claude`, `AGENTS.md`/`.codex`, `GEMINI.md`, `.cursor` (agent); `package.json`, `requirements.txt`/`pyproject.toml`, `go.mod`, `Cargo.toml` (package addresses); `.env*` (only the variable NAMES, never the value; `.env.example` does not count); `Dockerfile*` and `compose*.yml` (official images that have a hardened version); `.mcp.json`, `.cursor/mcp.json`, `.vscode/mcp.json`, `.claude/settings*.json` (MCP servers).

### Tests
```bash
python3 -m pytest -q testes      # ou: python3 testes/test_recursos.py
```
The 10 cases: empty folder gives the 7 features · finds Claude and Codex · `.env` becomes `sbx secret set` **without showing the value** · `.env.example` does not count · networking from the packages · official images become `dhi.io/…` (a company image does not) · MCP becomes Gateway · `--time` turns on Governance · changes nothing in the folder · usage error exits with 2. Result on 11/28/2026: 10/10 OK.

### Limits
See [`LIMITES.md`](LIMITES.md) (in Portuguese). Main one: **the commands for `sbx`, the kits, Hardened Images and MCP Gateway come from the official documentation (read on 11/28/2026) and were not run on the machine where the kit was made.** What runs here is `recursos.sh`, which only reads the folder.

## The process, start to finish

Who does it: 🧠 session with Nei · ⚙️ script · 🤖 `claude -p`

1. 🧠 Read the official pages (docs.docker.com, docker.com/blog) and update `RECURSOS.md` with the date of reading.
2. ⚙️ `python3 -m pytest -q testes` → 10 tests OK.
3. ⚙️ `./recursos.sh exemplos/projeto-demo > exemplos/saida-projeto-demo.txt` (with the relative path).
4. 🧠 PT/EN/ES guide in `guia/` (projetos-landing-guia skill), independent reviewer, push.
5. 🧠 Portal (atualiza-portal skill) and topic on INEMA.DEV.
6. 🤖 16:9 and 9:16 videos on lives4 through the `continua` watcher (x3 queue); the link goes into the guide, the portal and the topic.

## License

MIT · a kit by [INEMA.CLUB](https://inema.club)
