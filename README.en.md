# The new Docker — the features for running your AI agent in a box

[![The new Docker](guia/assets/banner-en.jpg)](https://inematds.github.io/novo-docker/guia/en/)

**🇧🇷 [Português](README.md) · 🇺🇸 [English](README.en.md) · 🇪🇸 [Español](README.es.md)**

**The new Docker puts your AI agent in a box: Claude Code and Codex work on their own, away from the rest of your computer and without seeing your key. Here are the features, who each one is for and what it costs.**

## What it is

On November 19, 2026, Docker launched its new brand and began presenting itself as the safe home for AI agents, with these products front and center. The agents are Claude Code, Codex and other programs that read files and run commands for you. This free kit explains, without jargon, the seven features that came with this shift: Docker Sandboxes (a box just for the agent), the network in three levels, the key outside the box, kits, AI Governance, Hardened Images and MCP Gateway. It also includes `recursos.sh`, which looks at your project folder and tells you which features apply to you, with the commands for each one. It only reads the folder and never shows a password. All you need is a terminal with bash (Linux, macOS or WSL on Windows).

It is an independent INEMA kit, not a Docker product.

## 📖 User guide

Full guide (landing page + step by step, nothing technical): **https://inematds.github.io/novo-docker/guia/en/**

## To get started: paste this request into your AI

Open Claude Code or Codex in your project folder and paste:

> Download the kit https://github.com/inematds/novo-docker into a temporary folder, outside this project, and read the README, RECURSOS.md and LIMITES.md. Then run `bash <kit-folder>/recursos.sh .` here in my project and explain to me, in plain language, which features of the new Docker apply to me: what each one does, how much it costs, and the order in which I should turn them on. Check every command against Docker's official documentation before suggesting it to me. Never open or show the contents of a `.env` or a key. Do not install, change or delete anything before I say yes.

More ready-made requests in [`prompts/PROMPTS.md`](prompts/PROMPTS.md) (in Portuguese).

## The features in one table

| # | feature | what it does for you | new? | cost |
|---|---|---|---|---|
| 1 | **Docker Sandboxes** (`sbx`) | the agent runs in a virtual machine of its own, away from the rest of the computer; with `--clone`, it works on a copy of the project | at the top of the menu (NEW) | free on your computer; cloud from US$ 0.07 to 1.12 per hour |
| 2 | **Network in three levels** | open, balanced (just the basics) or closed; allows one address at a time | with Sandboxes | free |
| 3 | **Key outside the box** | the key stays on your computer; the agent sees only `proxy-managed` | with Sandboxes | free |
| 4 | **Kits** | adds a power to the agent (e.g., reading the web through Firecrawl) by allowing a single address | Early Access (November 16) | — |
| 5 | **AI Governance** | the company sets the rules once and they apply on every machine, with a log | at the top of the menu (NEW) | contact sales |
| 6 | **Hardened Images** | lean images, near-zero known vulnerabilities, no root | already existed (free since December 17, 2025), now front and center | Community free |
| 7 | **MCP Gateway** | MCP servers run isolated, with the key and a log of every call | already existed (open source), enterprise version by invitation | open source free |

Details, sources and commands for each one in [`RECURSOS.md`](RECURSOS.md) (in Portuguese).

**One caution:** by default, the project folder goes into the box with read and write access: whatever the agent changes or deletes there really changes, and it can read the `.env` with your passwords. With `--clone` (project in Git), it edits a copy and the folder is read-only. `recursos.sh` flags this as **URGENTE**, and the sister kit [docker-do-agente](https://github.com/inematds/docker-do-agente) has a test that checks your box from the inside.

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
| `RECURSOS.md` (in Portuguese) | the 7 features: what each does, who it is for, cost, commands and official source |
| `testes/test_recursos.py` | 11 offline tests |
| `exemplos/projeto-demo/` | mock project (Node, Postgres, fake `.env`, MCP) |
| `exemplos/saida-projeto-demo.txt` | real output of `recursos.sh` on the mock project (November 28, 2026) |
| `LIMITES.md` (in Portuguese) | what the kit does not guarantee and what was not tested |
| `prompts/PROMPTS.md` (in Portuguese) | ready-made requests to paste into the agent |

### Usage
```bash
git clone https://github.com/inematds/novo-docker && cd novo-docker
./recursos.sh ~/meu-projeto            # plano em texto
./recursos.sh ~/meu-projeto --time     # você tem time: liga a parte do AI Governance
./recursos.sh ~/meu-projeto --json     # uma linha JSON, para script
```
Exit code: `0` = plan created · `2` = usage error. Each feature is marked `[use]`, `[URGENTE]`, `[opcional]` or `[espera]`, with the reason and the commands. Lines with `$` are commands; lines with `→` are instructions.

What it looks at: `CLAUDE.md`/`.claude`, `AGENTS.md`/`.codex`, `GEMINI.md`, `.cursor` (agent); `package.json`, `requirements.txt`/`pyproject.toml`, `go.mod`, `Cargo.toml` (package addresses); `.env*` (only the variable NAMES, never the value; `.env.example` does not count); `Dockerfile*` and `compose*.yml` (official images that have a hardened version); `.mcp.json`, `.cursor/mcp.json`, `.vscode/mcp.json`, `.claude/settings*.json` (MCP servers).

### Tests
```bash
python3 -m pytest -q testes      # ou: python3 testes/test_recursos.py
```
The 11 cases: an empty folder yields all 7 features · with Git it suggests `--clone`, without Git it warns · finds Claude and Codex · `.env` becomes `sbx secret set` **without showing the value** · `.env.example` does not count · network based on the packages · official images become `dhi.io/…` (a company image does not) · MCP becomes Gateway · `--time` turns on Governance · changes nothing in the folder · usage error exits with 2. Result on November 28, 2026: 11/11 OK.

### Limits
See [`LIMITES.md`](LIMITES.md) (in Portuguese). Main one: **the commands for `sbx`, kits, Hardened Images and MCP Gateway come from the official documentation (read on November 28, 2026) and were not run on the machine where the kit was made.** What runs here is `recursos.sh`, which only reads the folder.

## The process, start to finish

Who does it: 🧠 session with Nei · ⚙️ script · 🤖 `claude -p`

1. 🧠 Read the official pages (docs.docker.com, docker.com/blog) and update `RECURSOS.md` with the date of the reading.
2. ⚙️ `python3 -m pytest -q testes` → 11 tests OK.
3. ⚙️ `./recursos.sh exemplos/projeto-demo > exemplos/saida-projeto-demo.txt` (with the relative path).
4. 🧠 PT/EN/ES guide in `guia/` (projetos-landing-guia skill), independent reviewer, push.
5. 🧠 Portal (atualiza-portal skill) and topic on INEMA.DEV.
6. 🤖 16:9 and 9:16 videos on lives4 via the `continua` watcher (x3 queue); the link goes into the guide, the portal and the topic.

## License

MIT · kit by [INEMA.CLUB](https://inema.club)
