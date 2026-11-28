# FALHAS — novo-docker

| data | o que quebrou | menor correção | prompt \| infra |
|---|---|---|---|
| 28/11/2026 | gerador de imagem (Codex) recebeu prompt vazio: `< /dev/null` sobrescrevia o pipe | tirar o `< /dev/null` quando o prompt vem por pipe | prompt |
| 28/11/2026 | avatar do 16:9 recusado: fala com 4.515 caracteres, teto do estúdio 4.500 | medir os caracteres antes de enviar e enxugar a fala | prompt |
| 28/11/2026 | guia e vídeos diziam "o agente não apaga arquivo do seu computador"; no modo direto do `sbx run` ele edita e apaga a pasta do projeto (revisor, nota 6) | dizer "não mexe no RESTO do computador" + sugerir `--clone`; ler a página de segurança antes de prometer | prompt |
