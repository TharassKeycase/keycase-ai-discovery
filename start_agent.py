"""Starts a Keycase agent with the keywords of one discovery run, so they show up in the project.

Secrets come from your shell only, never from a file in this folder:
    export HTTP_URL=http://localhost:3000/api   # the Keycase API the agent connects to (ends in /api)
    export AGENT_TOKEN=agt_...              # Keycase → Agents → create an agent token (project 31)
    export AGENT_NAME=ai-discovery          # any name; keywords are synced under this agent

Usage:
    .venv/bin/python start_agent.py               # newest run in runs/
    .venv/bin/python start_agent.py runs/<time>   # a specific run
"""

import json
import os
import sys
from pathlib import Path

from keycase_agent import AfterRun, KeycaseAgent, ValueResolver, load_config, load_keywords
from keycase_agent.discovery.verify import GENERATED

HERE = Path(__file__).resolve().parent


def pick_run() -> Path:
    if len(sys.argv) > 1:
        return Path(sys.argv[1]).resolve()
    runs = sorted((p for p in (HERE / "runs").glob("*/") if (p / "kc_config.json").exists()), reverse=True)
    if not runs:
        sys.exit("No discovery runs in runs/. Run ./run.sh <project id> first.")
    return runs[0]


run = pick_run()
config_file = run / "kc_config.json"
if not config_file.exists():
    sys.exit(f"{run} is not a discovery run folder (no kc_config.json).")

# The generated keywords open the app at this URL (KC_BASE_URL overrides kc_config.json)
os.environ.setdefault("KC_BASE_URL", json.loads(config_file.read_text())["base_url"])

for name in ("HTTP_URL", "AGENT_TOKEN", "AGENT_NAME"):
    if not os.getenv(name):
        sys.exit(f"Set {name} in your shell first (see the top of start_agent.py).")

if not os.environ["HTTP_URL"].rstrip("/").endswith("/api"):
    sys.exit(f"HTTP_URL must end in /api, e.g. http://localhost:3000/api (got {os.environ['HTTP_URL']}).")

print(f"Keywords from: {run}")
print(f"App:           {os.environ['KC_BASE_URL']}")
print(f"Keycase:       {os.environ['HTTP_URL']}")

count = load_keywords(str(run))
print(f"Loaded {count} keyword file(s)")

session = __import__("_kc_session")  # the generated keywords' shared browser


@ValueResolver
def generated_values(inputs: dict) -> dict:
    """{{$uniqueId}}, {{$randomName}}, … in the example data: a fresh value on every run"""
    out = {}
    for name, value in inputs.items():
        if isinstance(value, str):
            for key, make in GENERATED.items():
                while "{{" + key + "}}" in value:
                    value = value.replace("{{" + key + "}}", make(), 1)
        out[name] = value
    return out


@AfterRun
def close_browser() -> None:
    # Each run starts with a fresh browser, as during verification
    session.close_session()


KeycaseAgent(load_config()).start()
