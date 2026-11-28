# Limites — o que este kit não garante

- **Nada dos recursos foi rodado aqui.** O `sbx`, os kits, o AI Governance, as Hardened Images e o MCP Gateway não foram
  instalados na máquina onde o kit foi feito (28/11/2026): o instalador do `sbx` no Linux mexe no Docker que roda os serviços
  da máquina, o usuário não está no grupo `kvm`, e baixar imagem nova pedia aprovação. Os comandos vêm da documentação oficial,
  com a data da leitura. Confira no seu `--help`.
- **O `recursos.sh` só lê a pasta.** Ele adivinha pelo nome dos arquivos (`CLAUDE.md`, `package.json`, `.env`, `Dockerfile`,
  `.mcp.json`…). Projeto organizado de outro jeito pode ficar sem sugestão.
- **Hardened Images:** o kit só sugere a troca para imagens oficiais comuns (python, node, postgres, nginx…). A tag certa
  vem do catálogo, e a imagem mínima pode não ter shell nem ferramenta que o seu projeto usa: teste antes.
- **Chave de serviço que não é embutida** vira `sbx secret set-custom`, que a Docker marca como experimental; o host da API
  você preenche.
- **Kits e `docker mcp`** estão em Early Access e beta: comando e formato podem mudar.
- **Preços** são os da página oficial em 28/11/2026. AI Governance não tem preço público.
- **A caixa não protege a pasta entregue.** No modo direto do `sbx run`, o agente muda e apaga arquivos da pasta do projeto; o kit sugere `--clone` quando a pasta é Git.
- Kit independente do INEMA, sem ligação com a Docker.
