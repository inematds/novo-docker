# Os recursos do novo Docker (lidos em 28/11/2026)

Fonte de cada item entre parênteses. Os comandos são da documentação oficial e **não foram rodados** na máquina onde o
kit foi feito (ver [LIMITES.md](LIMITES.md)). Confira no seu `--help` antes de usar.

## A notícia
Em 19/11/2026 a Docker lançou a marca nova: "Meet the New Docker: Built to Run on Trust" (docker.com/blog). A pergunta do
post é como usar o poder dos agentes de IA sem perder segurança, governança e controle. A resposta vem em três camadas:
cadeia de fornecimento confiável (as imagens), runtime confiável (a caixa que isola o agente) e ecossistema confiável
(as ferramentas e as regras em volta). Os dois produtos que o post manda experimentar são o **Docker Sandboxes** e o **Docker AI Governance**.
A home nova diz: "Trust Docker for the agents you don't". Segundo o post, o contêiner não vai a lugar nenhum.
(Não existe "Docker 2.0": a Docker chama de "the new Docker".)

## 1. Docker Sandboxes — uma caixa só para o agente
(docs.docker.com/ai/sandboxes · docker.com/products/docker-sandboxes)
- Cada agente roda numa microVM com kernel, Docker, arquivos e rede próprios. O que ele instala, baixa ou sobe fica lá; apagou a caixa, descartou.
- CLI própria, `sbx`, sem precisar do Docker Desktop. Agentes citados: Claude Code, Codex, Gemini, Kiro, Cursor, GitHub Copilot, Warp, NanoClaw.
- Custo: local grátis; nuvem cobrada por segundo, de US$ 0,07/h (1 vCPU, 2 GB) a US$ 1,12/h (16 vCPU, 32 GB).
```bash
brew trust docker/tap && brew install docker/tap/sbx      # macOS
winget install Docker.sbx                                 # Windows
curl -fsSL https://get.docker.com | sudo SBX=1 sh         # Linux (mexe no Docker da máquina: leia antes)
cd ~/meu-projeto && sbx run claude                        # ou: sbx run codex
sbx run --name loja claude && sbx rm loja                 # com nome; apagar
```
- **Atenção (docs.docker.com/ai/sandboxes/security):** no modo direto (o padrão do `sbx run`), a pasta entra em leitura e escrita: o agente edita e apaga arquivos dela de verdade, e lê o `.env`. No modo `--clone` (projeto no Git), a pasta fica só para leitura e o agente trabalha numa cópia dentro da caixa; o que ele fez some com a caixa se você não buscar ou enviar os commits antes.
```bash
sbx run --clone claude .                                  # cópia; a sua pasta fica só para leitura
```

## 2. Rede em três níveis
(docs.docker.com/ai/sandboxes, policy)
- `allow-all` (aberta), `balanced` (bloqueia por padrão e libera o básico: APIs de IA, gerenciadores de pacote, GitHub, registros, nuvem; site comum devolve 403), `deny-all` (nada).
```bash
sbx policy init balanced
sbx policy allow network registry.npmjs.org
sbx policy ls
```

## 3. A chave fica fora da caixa
(docs.docker.com/ai/sandboxes/security/credentials)
- `sbx secret set <serviço>` guarda a chave no chaveiro do seu sistema; um proxy do seu lado coloca a chave no pedido; dentro da caixa a variável vale `proxy-managed`.
- Serviços embutidos: `anthropic`, `openai`, `github`, `google`, `groq`, `mistral`, `openrouter`, `xai`, `cursor`, `nebius`, `droid`.
- Chave de outro serviço: `sbx secret set-custom --host <api> --env <VAR> --value-stdin` (experimental; dentro da caixa vira um marcador `sbx-cs-…`, trocado só no cabeçalho HTTP).
- Claude Code, Codex e Cursor por assinatura: login OAuth (`/login`); o token não entra na caixa.
```bash
sbx secret set anthropic                       # pede a chave na hora
printf '%s' "$API_KEY" | sbx secret set-custom --host api.example.com --env API_KEY --value-stdin
```

## 4. Kits — um poder novo sem abrir a caixa
(docker.com/blog, Firecrawl kit, 16/11/2026)
- Um kit (`kind: mixin`) soma ao sandbox que você já usa: passo de instalação, credencial pelo proxy, regra de rede por fase e instruções para o agente (indexadas no AGENTS.md).
- Exemplo oficial: o kit do Firecrawl dá busca, leitura e varredura de sites por um único endereço liberado (`api.firecrawl.dev`), com a página voltando em markdown.
- **Experimental, em Early Access**: o formato e os comandos podem mudar.
```bash
git clone https://github.com/firecrawl/firecrawl-docker-sandbox.git
sbx run docker/sbx-kit-shell:1.0.0 --kit ./firecrawl-docker-sandbox/firecrawl .
```

## 5. AI Governance — a regra do time vale em todo lugar
(docker.com/products/ai-governance · post dos Docker Captains, 25/11/2026)
- "Contain your agents, not your ambition." Regras de sandbox, rede e MCP definidas uma vez e aplicadas em toda máquina e ferramenta.
- Três camadas: políticas do sandbox (domínio, IP, faixa, até método e caminho HTTP; pastas só leitura ou leitura e escrita), governança de ferramentas MCP (só os servidores aprovados; o resto bloqueado) e auditoria (quem, quando, qual regra; envia para Splunk, Datadog, Grafana).
- A regra chega pelo login que o time já usa (IdP): a próxima sessão de cada pessoa já pega.
- Funciona com Claude Code, Kiro, Codex, Cursor e Gemini CLI. Preço: contato com vendas.

## 6. Hardened Images — imagem enxuta e grátis
(docs.docker.com/dhi · comunicado de 17/12/2025)
- Imagens mínimas mantidas pela Docker: "near-zero CVEs", sem root por padrão, variantes distroless que cortam a superfície de ataque "em até 95%", SBOM assinado, proveniência SLSA Build Level 3, base Alpine e Debian. Entram no fluxo que você já usa.
- Community: grátis, Apache 2.0 (desde 17/12/2025). Select e Enterprise: pagos (correção crítica em menos de 7 dias com SLA, FIPS/STIG, customização).
- Em 19/11/2026 a Docker publicou imagens corrigidas para Java4Shell e NGINX HTTP/2 no catálogo.
- Imagem mínima pode não ter shell nem ferramenta que você espera: teste antes de trocar.
```bash
docker login dhi.io                  # conta Docker grátis
docker pull dhi.io/python:3.13       # exemplo da documentação
```

## 7. MCP Gateway — os servidores MCP numa caixa também
(docs.docker.com/ai/mcp-gateway · docs.docker.com/ai/mcp-catalog-and-toolkit/cli)
- MCP é o jeito de ligar o agente a ferramentas (banco, GitHub, navegador). O Gateway fica no meio: o app aponta para ele, e ele roda cada servidor num contêiner isolado, com privilégio, rede e recurso limitados, a chave e o registro de cada chamada.
- Aberto; com o Docker Desktop e o MCP Toolkit ligado roda sozinho. Os comandos `docker mcp` pedem o Docker Desktop 4.62+ (beta). A versão empresa, dentro do AI Governance, é por convite.
```bash
docker mcp profile create --name meu-projeto
docker mcp profile server add meu-projeto --server catalog://mcp/docker-mcp-catalog/github-official
docker mcp gateway run --profile meu-projeto
```
No app de IA: `"command": "docker", "args": ["mcp", "gateway", "run", "--profile", "meu-projeto"]`.

## Qual é para você
- **Sozinho, com Claude Code ou Codex:** 1 (com `--clone`) + 2 + 3, grátis no seu computador, e 6 no seu projeto. Tire o `.env` da pasta.
- **Agente que precisa ler a web:** 4 (kit do Firecrawl), sabendo que ainda é Early Access.
- **Time ou empresa:** 5, para a mesma regra valer em todo mundo, e 7 para os servidores MCP aprovados.
