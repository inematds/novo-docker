#!/usr/bin/env bash
# recursos.sh — quais recursos do NOVO DOCKER (19/11/2026) servem para o SEU projeto, e os comandos para ligar cada um.
#
# Olha a pasta do projeto (só lê, não muda nada, nunca mostra o valor de uma chave) e monta o plano:
#   1 Sandboxes (a caixa do agente)   2 rede em três níveis   3 chave fora da caixa   4 kits (Early Access)
#   5 AI Governance (time)            6 Hardened Images        7 MCP Gateway
# Os comandos saem da documentação oficial da Docker (docs.docker.com, lida em 28/11/2026); confira no seu.
#
# Uso:
#   ./recursos.sh [PASTA]            # PASTA padrão: a atual
# Opções:
#   --time      você trabalha em time/empresa (liga a parte do AI Governance)
#   --json      saída em JSON (uma linha), para script
# Saída: 0 = plano feito · 2 = erro de uso
# Precisa de: bash, find, grep, sed.
set -uo pipefail

ajuda() { sed -n '2,/^set -uo/p' "$0" | grep '^#' | sed 's/^# \{0,1\}//'; }

PASTA=. TIME=0 JSON=0
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help|ajuda) ajuda; exit 0;;
    --time) TIME=1;;
    --json) JSON=1;;
    -*) echo "opção desconhecida: $1" >&2; exit 2;;
    *) PASTA=$1;;
  esac
  shift
done
[ -d "$PASTA" ] || { echo "pasta não existe: $PASTA" >&2; exit 2; }
PASTA=$(cd "$PASTA" && pwd)
NOME=$(basename "$PASTA" | tr -c 'a-zA-Z0-9-\n' '-' | tr 'A-Z' 'a-z')
PODA=( \( -name node_modules -o -name .git -o -name .venv -o -name venv -o -name dist -o -name build \) -prune -o )

REC=()   # "numero|recurso|estado|por que|comandos (separados por ;;)"
add() { REC+=("$1|$2|$3|$4|$5"); }

# ---------- 1. Sandboxes ----------
agentes=()
[ -e "$PASTA/CLAUDE.md" ] || [ -d "$PASTA/.claude" ] && agentes+=(claude)
[ -e "$PASTA/AGENTS.md" ] || [ -d "$PASTA/.codex" ] && agentes+=(codex)
[ -e "$PASTA/GEMINI.md" ] || [ -d "$PASTA/.gemini" ] && agentes+=(gemini)
[ -d "$PASTA/.cursor" ] && agentes+=(cursor)
[ ${#agentes[@]} -eq 0 ] && { agentes=(claude); quem="nenhum agente configurado na pasta; vale para qualquer um (claude, codex…)"; } || quem="achei: ${agentes[*]}"
cmds="cd $PASTA"
if [ -d "$PASTA/.git" ] || [ -f "$PASTA/.git" ]; then
  for a in "${agentes[@]}"; do cmds+=";;sbx run --clone $a .   # o agente edita uma cópia; a sua pasta fica só para leitura"; done
  cmds+=";;nota: sem --clone, a pasta entra em leitura e escrita: o agente muda e apaga arquivos dela de verdade"
else
  for a in "${agentes[@]}"; do cmds+=";;sbx run $a"; done
  cmds+=";;nota: a pasta não é Git, então entra em leitura e escrita (o --clone pede Git): o agente muda e apaga arquivos dela de verdade; faça uma cópia ou um git init antes"
fi
cmds+=";;sbx rm <nome>   # apaga a caixa e o que ficou SÓ nela (instalações, cópia do --clone); o que ele mudou na pasta direta fica"
add 1 "Sandboxes (a caixa do agente)" USE "$quem" "$cmds"

# ---------- 2. Rede ----------
hosts=()
[ -e "$PASTA/package.json" ] && hosts+=(registry.npmjs.org)
{ [ -e "$PASTA/requirements.txt" ] || [ -e "$PASTA/pyproject.toml" ]; } && hosts+=(pypi.org files.pythonhosted.org)
[ -e "$PASTA/go.mod" ] && hosts+=(proxy.golang.org)
[ -e "$PASTA/Cargo.toml" ] && hosts+=(crates.io)
cmds="sbx policy init balanced   # equilibrada: só o básico (APIs de IA, pacotes, GitHub, nuvem)"
por="comece na equilibrada"
if [ ${#hosts[@]} -gt 0 ]; then
  por="pacotes do projeto: ${hosts[*]} (a equilibrada já libera pacotes; na fechada, libere um por vez)"
  for h in "${hosts[@]}"; do cmds+=";;sbx policy allow network $h   # só se usar deny-all"; done
fi
add 2 "Rede em três níveis" USE "$por" "$cmds;;sbx policy ls"

# ---------- 3. Chave fora da caixa ----------
envs=()
while IFS= read -r f; do envs+=("${f#"$PASTA"/}"); done < <(find "$PASTA" "${PODA[@]}" -type f \( -name '.env' -o -name '.env.*' \) \
    ! -name '.env.example' ! -name '.env.sample' ! -name '.env.modelo' -print 2>/dev/null | head -20)
servicos=() custom=()
servico_de() {   # nome da variável -> serviço embutido do sbx (tabela da doc)
  case "$1" in
    ANTHROPIC_API_KEY) echo anthropic;; OPENAI_API_KEY) echo openai;; GH_TOKEN|GITHUB_TOKEN) echo github;;
    GOOGLE_API_KEY) echo google;; GROQ_API_KEY) echo groq;; MISTRAL_API_KEY) echo mistral;;
    OPENROUTER_API_KEY) echo openrouter;; XAI_API_KEY) echo xai;; CURSOR_API_KEY) echo cursor;; *) echo "";;
  esac
}
for e in "${envs[@]}"; do
  while IFS= read -r n; do
    case "$n" in *KEY*|*TOKEN*|*SECRET*|*PASSWORD*|*SENHA*) ;; *) continue;; esac
    case "$n" in *_KEY_ID|*PUBLIC_KEY*|*_TOKENS|*TOKEN_LIMIT*) continue;; esac
    s=$(servico_de "$n")
    if [ -n "$s" ]; then case " ${servicos[*]:-} " in *" $s "*) ;; *) servicos+=("$s");; esac
    else case " ${custom[*]:-} " in *" $n "*) ;; *) custom+=("$n");; esac; fi
  done < <(sed -n 's/^[[:space:]]*\(export[[:space:]]\{1,\}\)\{0,1\}\([A-Za-z_][A-Za-z0-9_]*\)=.*/\2/p' "$PASTA/$e" 2>/dev/null)
done
if [ ${#envs[@]} -eq 0 ]; then
  add 3 "Chave fora da caixa" USE "nenhum .env na pasta; guarde as chaves no seu computador" \
    "sbx secret set anthropic   # pede a chave na hora; dentro da caixa o agente vê só proxy-managed;;nota: no Claude Code por assinatura: /login dentro da caixa (o token fica fora)"
else
  cmds=""
  for s in "${servicos[@]}"; do cmds+="sbx secret set $s;;"; done
  for n in "${custom[@]}"; do cmds+="printf '%s' \"\$$n\" | sbx secret set-custom --host <api.do.servico> --env $n --value-stdin   # experimental;;"; done
  cmds+="nota: tire da pasta: ${envs[*]}   # a pasta do projeto entra na caixa (mesmo no --clone, só para leitura): o agente lê o .env"
  add 3 "Chave fora da caixa" URGENTE ".env na pasta (${envs[*]}): o agente lê o que estiver ali" "$cmds"
fi

# ---------- 4. Kits ----------
add 4 "Kits (Early Access)" OPCIONAL "se o agente precisa ler sites: o kit do Firecrawl libera um único endereço em vez da internet toda; formato pode mudar" \
  "git clone https://github.com/firecrawl/firecrawl-docker-sandbox.git;;sbx run docker/sbx-kit-shell:1.0.0 --kit ./firecrawl-docker-sandbox/firecrawl ."

# ---------- 5. AI Governance ----------
if [ "$TIME" = 1 ]; then
  add 5 "AI Governance (time)" USE "time/empresa: a mesma regra de rede, pastas e MCP em toda máquina, com registro de cada decisão" \
    "nota: contato com a Docker: https://www.docker.com/products/ai-governance/   # preço sob consulta;;nota: docs: https://docs.docker.com/ai/sandboxes/security/governance/"
else
  add 5 "AI Governance (time)" ESPERA "é para empresa; sozinho, os itens 1 a 3 já fazem o papel (use --time se tiver time)" "-"
fi

# ---------- 6. Hardened Images ----------
froms=()
while IFS= read -r f; do
  while IFS= read -r img; do froms+=("$img"); done < <(grep -hiE '^[[:space:]]*FROM[[:space:]]' "$f" 2>/dev/null \
      | sed -E 's/^[[:space:]]*[Ff][Rr][Oo][Mm][[:space:]]+(--[^ ]+[[:space:]]+)*([^ ]+).*/\2/')
  while IFS= read -r img; do froms+=("$img"); done < <(grep -hE '^[[:space:]]*image:[[:space:]]' "$f" 2>/dev/null \
      | sed -E 's/^[[:space:]]*image:[[:space:]]*["'"'"']?([^"'"'"' ]+).*/\1/')
done < <(find "$PASTA" "${PODA[@]}" -type f \( -name 'Dockerfile*' -o -name '*.dockerfile' -o -name 'compose*.y*ml' -o -name 'docker-compose*.y*ml' \) -print 2>/dev/null | head -20)
oficiais="python node golang nginx postgres redis alpine debian mysql mariadb rabbitmq ruby php openjdk eclipse-temurin rust busybox"
cmds="" achou=""
for img in "${froms[@]:-}"; do
  [ -z "$img" ] && continue
  base=${img%%:*}; base=${base#docker.io/}; base=${base#library/}; tag=${img#*:}; [ "$tag" = "$img" ] && tag=latest
  case "$base" in */*|dhi.io*) continue;; esac
  case " $oficiais " in *" $base "*) achou+="$img "; cmds+="nota: troque $img  ->  dhi.io/$base:<tag do catálogo>;;";; esac
done
if [ -n "$achou" ]; then
  add 6 "Hardened Images (imagens blindadas)" USE "imagens oficiais no projeto: $achou(versão Community grátis, Apache 2.0)" \
    "docker login dhi.io   # com a sua conta Docker (grátis);;${cmds}nota: catálogo: https://hub.docker.com/hardened-images/catalog   # imagem mínima: pode faltar shell ou ferramenta; teste antes"
else
  add 6 "Hardened Images (imagens blindadas)" ESPERA "nenhuma imagem oficial em Dockerfile/compose; quando usar uma, troque pela blindada" \
    "docker pull dhi.io/python:3.13"
fi

# ---------- 7. MCP Gateway ----------
mcps=()
for f in .mcp.json .cursor/mcp.json .vscode/mcp.json .claude/settings.json .claude/settings.local.json; do
  [ -f "$PASTA/$f" ] || continue
  grep -qE '"(mcpServers|servers)"' "$PASTA/$f" 2>/dev/null && mcps+=("$f")
done
if [ ${#mcps[@]} -gt 0 ]; then
  add 7 "MCP Gateway (servidores MCP numa caixa)" USE "servidores MCP configurados em: ${mcps[*]}" \
    "docker mcp profile create --name $NOME   # Docker Desktop 4.62+ com o MCP Toolkit;;docker mcp profile server add $NOME --server catalog://mcp/docker-mcp-catalog/<servidor>;;nota: no app: \"command\": \"docker\", \"args\": [\"mcp\", \"gateway\", \"run\", \"--profile\", \"$NOME\"]"
else
  add 7 "MCP Gateway (servidores MCP numa caixa)" ESPERA "nenhum servidor MCP configurado na pasta" "-"
fi

# ---------- saída ----------
if [ "$JSON" = 1 ]; then
  esc() { local s=${1//\\/\\\\}; s=${s//\"/\\\"}; printf '%s' "$s"; }
  printf '{"pasta":"%s","recursos":[' "$(esc "$PASTA")"
  i=0
  for l in "${REC[@]}"; do
    IFS='|' read -r n r e p c <<<"$l"
    [ $i -gt 0 ] && printf ','
    printf '{"n":%s,"recurso":"%s","estado":"%s","porque":"%s","comandos":"%s"}' "$n" "$(esc "$r")" "$e" "$(esc "$p")" "$(esc "$c")"
    i=$((i+1))
  done
  printf ']}\n'
  exit 0
fi
echo "O NOVO DOCKER NO SEU PROJETO — $PASTA"
echo "(comandos da documentação oficial da Docker, lida em 28/11/2026; confira no seu)"
echo
for l in "${REC[@]}"; do
  IFS='|' read -r n r e p c <<<"$l"
  case $e in USE) m="[use]     ";; URGENTE) m="[URGENTE] ";; OPCIONAL) m="[opcional]";; *) m="[espera]  ";; esac
  echo "$n. $m $r"
  echo "     por quê: $p"
  if [ "$c" != "-" ]; then
    printf '%s\n' "${c//;;/$'\n'}" | sed '/^$/d; s/^nota: /     → /; t; s/^/     $ /'
  fi
  echo
done
echo "Confira a sua caixa antes de soltar o agente: https://github.com/inematds/docker-do-agente (fronteira.sh)"
exit 0
