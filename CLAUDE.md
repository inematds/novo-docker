# CLAUDE.md — novo-docker

Kit: os recursos do NOVO DOCKER (19/11/2026) explicados para quem usa agente de IA, e o `recursos.sh`, que lê a pasta de um
projeto e diz quais recursos usar e os comandos. Foco = o produto (Nei, 28/11/2026: "falando dos recursos do produto").
Leia README.md, RECURSOS.md e LIMITES.md antes de mexer.

- Fatos e comandos só de docs.docker.com / docker.com, com a data da leitura em RECURSOS.md. "Docker 2.0" não existe na fonte.
- O `recursos.sh` só lê a pasta e nunca imprime o valor de um `.env`: qualquer mudança mantém isso (teste `test_env_vira_secret_sem_mostrar_valor`).
- Testes: `python3 -m pytest -q testes`. Commits: autor `inematds <inematds@gmail.com>`. Guia em `guia/` (PT + en/ + es/).

## O processo, do início ao fim
1. 🧠 Ler as páginas oficiais e atualizar RECURSOS.md (data da leitura).
2. ⚙️ `python3 -m pytest -q testes` → 11 testes OK.
3. ⚙️ `./recursos.sh exemplos/projeto-demo` → `exemplos/saida-projeto-demo.txt`.
4. 🧠 Guia PT/EN/ES em `guia/` (skill projetos-landing-guia), revisor independente, push.
5. 🧠 Portal (skill atualiza-portal) e tópico no INEMA.DEV.
6. 🤖 Vídeos lives4 pelo vigia `continua`; o link entra no guia, no portal e no tópico.

## Self-learning

When I correct you, or you catch yourself making a mistake: before continuing, add the lesson as a one-line rule under ## Lessons, so it never happens again.

## Lessons
- O foco é o produto e o interesse do público; a prova é uma parte (Nei, 28/11/2026, depois do docker-do-agente focar só no teste).
