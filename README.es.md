# El nuevo Docker: los recursos para ejecutar tu agente de IA en una caja

[![El nuevo Docker](guia/assets/banner-es.jpg)](https://inematds.github.io/novo-docker/guia/es/)

**🇧🇷 [Português](README.md) · 🇺🇸 [English](README.en.md) · 🇪🇸 [Español](README.es.md)**

**El nuevo Docker pone tu agente de IA en una caja: Claude Code y Codex trabajan solos, lejos del resto de tu computadora y sin ver tu clave. Aquí están los recursos, para quién es cada uno y cuánto cuesta.**

## Qué es

El 19/11/2026 Docker lanzó su nueva marca y pasó a presentarse como la casa segura de los agentes de IA, con estos productos en el centro. Los agentes son Claude Code, Codex y otros programas que leen archivos y ejecutan comandos por ti. Este kit gratuito explica, sin jerga, los siete recursos que llegaron con ese cambio: Docker Sandboxes (una caja solo para el agente), la red en tres niveles, la clave fuera de la caja, los kits, AI Governance, las Hardened Images y MCP Gateway. También trae `recursos.sh`, que revisa la carpeta de tu proyecto y te dice qué recursos te sirven, con los comandos de cada uno. Solo lee la carpeta y nunca muestra una contraseña. Solo necesitas una terminal con bash (Linux, macOS o WSL en Windows).

Es un kit independiente de INEMA, no un producto de Docker.

## 📖 Guía de uso

Guía completa (landing + paso a paso, sin nada técnico): **https://inematds.github.io/novo-docker/guia/es/**

## Para empezar: pega este pedido en tu IA

Abre Claude Code o Codex en la carpeta de tu proyecto y pega:

> Descarga el kit https://github.com/inematds/novo-docker en una carpeta temporal, fuera de este proyecto, y lee el README, RECURSOS.md y LIMITES.md. Luego ejecuta `bash <carpeta-del-kit>/recursos.sh .` aquí en mi proyecto y explícame, en lenguaje sencillo, qué recursos del nuevo Docker me sirven: qué hace cada uno, cuánto cuesta y en qué orden debería activarlos. Verifica cada comando en la documentación oficial de Docker antes de sugerírmelo. Nunca abras ni muestres el contenido de un `.env` o de una clave. No instales, no cambies ni borres nada antes de que yo te diga que sí.

Más pedidos listos en [`prompts/PROMPTS.md`](prompts/PROMPTS.md) (en portugués).

## Los recursos en una tabla

| # | recurso | qué hace por ti | ¿nuevo? | costo |
|---|---|---|---|---|
| 1 | **Docker Sandboxes** (`sbx`) | el agente se ejecuta en una máquina virtual solo para él, lejos del resto de la computadora; con `--clone`, trabaja sobre una copia del proyecto | en la parte superior del menú (NEW) | gratis en tu computadora; en la nube, de US$ 0,07 a 1,12 por hora |
| 2 | **Red en tres niveles** | abierta, equilibrada (solo lo básico) o cerrada; habilita una dirección a la vez | con Sandboxes | gratis |
| 3 | **Clave fuera de la caja** | la clave se queda en tu computadora; el agente solo ve `proxy-managed` | con Sandboxes | gratis |
| 4 | **Kits** | le suma un poder al agente (ej.: leer la web con Firecrawl) habilitando una única dirección | Early Access (16/11) | — |
| 5 | **AI Governance** | la empresa define las reglas una vez y se aplican en todas las máquinas, con registro | en la parte superior del menú (NEW) | a consultar |
| 6 | **Hardened Images** | imágenes ligeras, casi cero fallas conocidas, sin root | ya existía (gratis desde el 17/12/2025), ahora en el centro | Community gratis |
| 7 | **MCP Gateway** | los servidores MCP se ejecutan aislados, con la clave y el registro de cada llamada | ya existía (abierto), versión para empresas por invitación | abierto gratis |

Detalles, fuentes y comandos de cada uno en [`RECURSOS.md`](RECURSOS.md) (en portugués).

**Una precaución:** en el modo predeterminado, la carpeta del proyecto entra en la caja con permiso de lectura y escritura: lo que el agente cambie o borre ahí cambia de verdad, y puede leer el `.env` con tus contraseñas. Con `--clone` (proyecto en Git), edita una copia y la carpeta queda solo de lectura. `recursos.sh` lo marca como **URGENTE**, y el kit hermano [docker-do-agente](https://github.com/inematds/docker-do-agente) tiene una prueba que revisa tu caja por dentro.

---

## Instalación técnica

### Requisitos previos
- `bash`, `find`, `grep`, `sed` (Linux, macOS o WSL).
- Para las pruebas: `python3`.
- Para USAR los recursos: `sbx` (Sandboxes), una cuenta Docker gratuita (Hardened Images) o Docker Desktop 4.62+ con MCP Toolkit (MCP Gateway). El kit no instala nada de eso.

### Archivos
| archivo | qué es |
|---|---|
| `recursos.sh` | lee la carpeta del proyecto y arma el plan: qué recursos usar y los comandos de cada uno |
| `RECURSOS.md` | los 7 recursos: qué hace, para quién, costo, comandos y fuente oficial |
| `testes/test_recursos.py` | 11 pruebas offline |
| `exemplos/projeto-demo/` | proyecto ficticio (Node, Postgres, `.env` falso, MCP) |
| `exemplos/saida-projeto-demo.txt` | salida real de `recursos.sh` en el proyecto ficticio (28/11/2026) |
| `LIMITES.md` | lo que el kit no garantiza y lo que no se probó |
| `prompts/PROMPTS.md` | pedidos listos para pegar en el agente |

### Uso
```bash
git clone https://github.com/inematds/novo-docker && cd novo-docker
./recursos.sh ~/meu-projeto            # plano em texto
./recursos.sh ~/meu-projeto --time     # você tem time: liga a parte do AI Governance
./recursos.sh ~/meu-projeto --json     # uma linha JSON, para script
```
Salida: `0` = plan listo · `2` = error de uso. Cada recurso viene marcado `[use]`, `[URGENTE]`, `[opcional]` o `[espera]`, con el motivo y los comandos. Las líneas con `$` son comandos; las líneas con `→` son instrucciones.

Qué revisa: `CLAUDE.md`/`.claude`, `AGENTS.md`/`.codex`, `GEMINI.md`, `.cursor` (agente); `package.json`, `requirements.txt`/`pyproject.toml`, `go.mod`, `Cargo.toml` (direcciones de paquetes); `.env*` (solo los NOMBRES de las variables, nunca el valor; `.env.example` no cuenta); `Dockerfile*` y `compose*.yml` (imágenes oficiales que tienen versión blindada); `.mcp.json`, `.cursor/mcp.json`, `.vscode/mcp.json`, `.claude/settings*.json` (servidores MCP).

### Pruebas
```bash
python3 -m pytest -q testes      # ou: python3 testes/test_recursos.py
```
Los 11 casos: una carpeta vacía da los 7 recursos · con Git sugiere `--clone`, sin Git avisa · detecta Claude y Codex · `.env` se convierte en `sbx secret set` **sin mostrar el valor** · `.env.example` no cuenta · red según los paquetes · las imágenes oficiales se convierten en `dhi.io/…` (la imagen de empresa no) · MCP se convierte en Gateway · `--time` activa Governance · no cambia nada en la carpeta · un error de uso sale con 2. Resultado el 28/11/2026: 11/11 OK.

### Límites
Consulta [`LIMITES.md`](LIMITES.md) (en portugués). Lo principal: **los comandos de `sbx`, de los kits, de las Hardened Images y de MCP Gateway salen de la documentación oficial (leída el 28/11/2026) y no se ejecutaron en la máquina donde se creó el kit.** Lo que se ejecuta aquí es `recursos.sh`, que solo lee la carpeta.

## El proceso, de principio a fin

Quién lo hace: 🧠 sesión con Nei · ⚙️ script · 🤖 `claude -p`

1. 🧠 Leer las páginas oficiales (docs.docker.com, docker.com/blog) y actualizar `RECURSOS.md` con la fecha de lectura.
2. ⚙️ `python3 -m pytest -q testes` → 11 pruebas OK.
3. ⚙️ `./recursos.sh exemplos/projeto-demo > exemplos/saida-projeto-demo.txt` (con la ruta relativa).
4. 🧠 Guía PT/EN/ES en `guia/` (skill projetos-landing-guia), revisor independiente, push.
5. 🧠 Portal (skill atualiza-portal) y tema en INEMA.DEV.
6. 🤖 Videos 16:9 y 9:16 en lives4 mediante el vigilante `continua` (cola de x3); el enlace se agrega en la guía, en el portal y en el tema.

## Licencia

MIT · kit de [INEMA.CLUB](https://inema.club)
