# Pedidos prontos (cole no seu agente)

## 1. Quais recursos do novo Docker valem para mim
> Baixe o kit https://github.com/inematds/novo-docker numa pasta temporária, fora deste projeto, e leia README, RECURSOS.md e
> LIMITES.md. Rode `bash <pasta-do-kit>/recursos.sh .` aqui no meu projeto e me explique, em linguagem simples, o que cada recurso marcado [use] ou [URGENTE] faz por mim, quanto custa e em
> que ordem ligar. Nunca abra nem mostre o conteúdo de um `.env`. Não instale nem mude nada antes do meu sim.

## 2. Pôr o meu agente na caixa (Docker Sandboxes)
> Com base no RECURSOS.md (itens 1 a 3), monte o passo a passo para eu rodar você dentro do Docker Sandboxes neste projeto:
> instalar o `sbx` no meu sistema, rede equilibrada, a chave fora da caixa com `sbx secret set` e o `.env` fora da pasta.
> Confira cada comando na documentação oficial antes de sugerir e me mostre um por vez.

## 3. Trocar as imagens pelas blindadas (Hardened Images)
> Leia os Dockerfile e compose deste projeto. Para cada imagem oficial, procure no catálogo das Hardened Images a tag
> equivalente e me mostre a troca, avisando o que pode faltar na imagem mínima (shell, ferramenta). Não troque nada antes do meu sim.

## 4. Passar os servidores MCP pelo Gateway
> Liste os servidores MCP configurados aqui (.mcp.json e afins). Monte o perfil do MCP Gateway com `docker mcp profile`,
> diga quais estão no catálogo da Docker e como apontar o meu app para o Gateway. Não mude a configuração antes do meu sim.

## 5. Explicar para o meu time
> Com base no RECURSOS.md, escreva uma página curta para o meu time: o que mudou no Docker em 19/11/2026, o que cada um
> deve ligar sozinho, e o que só faz sentido com o AI Governance. Sem jargão, com o custo de cada coisa.
