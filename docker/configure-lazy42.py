import re
import sys
from pathlib import Path

plugin = Path(sys.argv[1]) / "lua/plugins/42.lua"
config = plugin.read_text(encoding="utf-8")

for setting, environment, fallback in (
    ("user42", "USER42", "seu-login"),
    ("mail42", "MAIL42", "seu-email"),
):
    config, count = re.subn(
        rf'vim\.g\.{setting} = "[^"]*"',
        f'vim.g.{setting} = vim.env.{environment} or "{fallback}"',
        config,
    )
    if count != 1:
        raise SystemExit(f"Campo {setting} não encontrado univocamente no lazy-42")

config, count = re.subn(
    r"(clangd = \{\n)( +)(cmd =)",
    r"\1\2mason = false,\n\2\3",
    config,
)
if count != 1:
    raise SystemExit("Configuração do clangd não encontrada univocamente no lazy-42")

plugin.write_text(config, encoding="utf-8")
