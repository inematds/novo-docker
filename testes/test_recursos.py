"""Testes do recursos.sh: projetos de mentira em pasta temporária; nenhum comando do Docker é executado."""
import json, os, subprocess, tempfile, unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "recursos.sh"


def rodar(arquivos, *args):
    with tempfile.TemporaryDirectory() as d:
        for nome, txt in arquivos.items():
            p = Path(d, nome); p.parent.mkdir(parents=True, exist_ok=True); p.write_text(txt)
        r = subprocess.run(["bash", str(SCRIPT), d, *args], capture_output=True, text=True, timeout=30)
        j = None
        if "--json" in args:
            j = {x["n"]: x for x in json.loads(r.stdout)["recursos"]}
        return r, j


class Recursos(unittest.TestCase):
    def test_pasta_vazia_da_os_7(self):
        r, j = rodar({}, "--json")
        self.assertEqual(r.returncode, 0)
        self.assertEqual(sorted(j), [1, 2, 3, 4, 5, 6, 7])
        self.assertIn("sbx run claude", j[1]["comandos"])
        self.assertEqual(j[5]["estado"], "ESPERA")

    def test_git_sugere_clone(self):
        _, j = rodar({".git/HEAD": "ref: refs/heads/main\n", "CLAUDE.md": ""}, "--json")
        self.assertIn("sbx run --clone claude .", j[1]["comandos"])
        _, j = rodar({"CLAUDE.md": ""}, "--json")
        self.assertNotIn("--clone claude", j[1]["comandos"]); self.assertIn("pede Git", j[1]["comandos"])

    def test_acha_os_agentes(self):
        _, j = rodar({"CLAUDE.md": "", "AGENTS.md": ""}, "--json")
        self.assertIn("sbx run claude", j[1]["comandos"]); self.assertIn("sbx run codex", j[1]["comandos"])

    def test_env_vira_secret_sem_mostrar_valor(self):
        env = "ANTHROPIC_API_KEY=sk-ant-SEGREDO999\nexport GITHUB_TOKEN=ghp_SEGREDO\nSTRIPE_SECRET=sk_live_SEGREDO\nPORT=3000\n"
        r, j = rodar({".env": env}, "--json")
        self.assertEqual(j[3]["estado"], "URGENTE")
        self.assertIn("sbx secret set anthropic", j[3]["comandos"])
        self.assertIn("sbx secret set github", j[3]["comandos"])
        self.assertIn("--env STRIPE_SECRET --value-stdin", j[3]["comandos"])
        self.assertNotIn("PORT", j[3]["comandos"])
        r2, _ = rodar({".env": env})
        for saida in (r.stdout, r2.stdout):
            self.assertNotIn("SEGREDO", saida)

    def test_env_example_nao_conta(self):
        _, j = rodar({".env.example": "OPENAI_API_KEY=coloque-aqui\n"}, "--json")
        self.assertEqual(j[3]["estado"], "USE")

    def test_rede_pelos_pacotes(self):
        _, j = rodar({"package.json": "{}", "requirements.txt": "x"}, "--json")
        self.assertIn("registry.npmjs.org", j[2]["comandos"]); self.assertIn("pypi.org", j[2]["comandos"])
        self.assertIn("sbx policy init balanced", j[2]["comandos"])

    def test_imagens_oficiais_viram_dhi(self):
        _, j = rodar({"Dockerfile": "FROM --platform=linux/amd64 python:3.12-slim AS base\nFROM minhaempresa/app:1\n",
                      "docker-compose.yml": "services:\n  db:\n    image: postgres:16\n"}, "--json")
        self.assertEqual(j[6]["estado"], "USE")
        self.assertIn("dhi.io/python", j[6]["comandos"]); self.assertIn("dhi.io/postgres", j[6]["comandos"])
        self.assertNotIn("minhaempresa", j[6]["comandos"])

    def test_mcp_vira_gateway(self):
        _, j = rodar({".mcp.json": '{"mcpServers":{"pg":{}}}'}, "--json")
        self.assertEqual(j[7]["estado"], "USE")
        self.assertIn("docker mcp profile create", j[7]["comandos"])

    def test_time_liga_governance(self):
        _, j = rodar({}, "--time", "--json")
        self.assertEqual(j[5]["estado"], "USE")

    def test_nao_muda_nada(self):
        with tempfile.TemporaryDirectory() as d:
            Path(d, ".env").write_text("OPENAI_API_KEY=x\n")
            antes = sorted(os.listdir(d))
            subprocess.run(["bash", str(SCRIPT), d], capture_output=True, timeout=30)
            self.assertEqual(sorted(os.listdir(d)), antes)

    def test_erro_de_uso(self):
        r = subprocess.run(["bash", str(SCRIPT), "/nao/existe"], capture_output=True, text=True)
        self.assertEqual(r.returncode, 2)
        r = subprocess.run(["bash", str(SCRIPT), "--xyz"], capture_output=True, text=True)
        self.assertEqual(r.returncode, 2)


if __name__ == "__main__":
    unittest.main()
