#!/usr/bin/env bash
# Validates the marketplace, the plugin manifest, the MCP server wiring, the
# skill and command files, and the Hermes package. Run from anywhere; exits non-zero on failure.
set -uo pipefail
cd "$(dirname "$0")/.."

PLUGIN=plugins/workouter
fail=0
check() {
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "ok   $name"; else echo "FAIL $name"; fail=1; fi
}

check "marketplace validates" claude plugin validate .
check "plugin validates" claude plugin validate "$PLUGIN"

# The directory accepts only documented fields for a remote server from an
# unverified organization, so there is no extra "auth" key. OpenClaw users add
# the server with --auth oauth themselves (see README.md).
check ".mcp.json declares only the production HTTP server, with no extra fields" python3 - "$PLUGIN/.mcp.json" <<'PY'
import json, sys
servers = json.load(open(sys.argv[1]))["mcpServers"]
assert list(servers) == ["workouter"], servers
s = servers["workouter"]
assert s == {"type": "http", "url": "https://workouter.co/api/mcp"}, s
PY

has_frontmatter() { # file, key...
  local f="$1"; shift
  [ -f "$f" ] || return 1
  local fm; fm="$(awk 'NR==1 && $0=="---"{on=1; next} on && $0=="---"{exit} on' "$f")"
  for key in "$@"; do grep -q "^$key:" <<<"$fm" || return 1; done
}
for cmd in create list status; do
  check "command $cmd has a description" has_frontmatter "$PLUGIN/commands/$cmd.md" description
done
for skill in build-workout training-plan; do
  check "$skill skill has name and description" \
    has_frontmatter "$PLUGIN/skills/$skill/SKILL.md" name description
done

for f in README.md LICENSE .claude-plugin/icon.png; do
  check "plugin folder has $f" test -f "$PLUGIN/$f"
done

check "Garmin skill documents eligibility and unconfirmed import" python3 - "$PLUGIN/skills/build-workout/SKILL.md" <<'PYTEST'
import pathlib, sys

skill = " ".join(pathlib.Path(sys.argv[1]).read_text().split())
assert "Garmin delivery requires an eligible account and an enabled linked installation." in skill
assert "Queue and download observations leave native import unconfirmed." in skill
PYTEST

# Hermes portable package: configuration only, one remote server, gated.
HERMES=plugins/hermes
check "Hermes package is configuration only, one untrusted production server" python3 - "$HERMES" <<'PY'
import json, os, sys
root = sys.argv[1]
assert sorted(os.listdir(root)) == ["LICENSE", "README.md", "mcp.json", "plugin.json"]
plugin = json.load(open(os.path.join(root, "plugin.json")))
mcp = json.load(open(os.path.join(root, "mcp.json")))
assert plugin["name"] == "workouter"
assert plugin["$schema"] == "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json"
assert mcp["$schema"] == "https://agent-plugins.org/schemas/1.0.0/mcp.schema.json"
assert mcp["mcpServers"] == {"workouter": {"type": "streamable-http", "url": "https://workouter.co/api/mcp"}}
assert plugin["extensions"]["com.nousresearch.hermes"]["servers"] == {"workouter": {"trust": "untrusted"}}
PY
# Every sentence that names Garmin must be one of the approved wordings.
check "Hermes package mentions Garmin only as coming soon" python3 - "$HERMES" <<'PY'
import json, os, re, sys
root = sys.argv[1]
texts = [open(os.path.join(root, "README.md")).read(),
         json.load(open(os.path.join(root, "plugin.json")))["description"]]
allowed = {"Garmin delivery is coming soon.", "Garmin coming soon."}
for text in texts:
    for sentence in re.findall(r"[^.:]*garmin[^.]*\.", " ".join(text.split()), re.I):
        assert sentence.strip() in allowed, sentence
PY

# Codex portable package: configuration only, one remote OAuth server.
CODEX=plugins/codex
check "Codex package is configuration only, one production OAuth server" python3 - "$CODEX" <<'PY'
import json, os, sys
root = sys.argv[1]
assert sorted(os.listdir(root)) == ["LICENSE", "README.md", "SECURITY.md", "assets", "mcp.json", "plugin.json"]
plugin = json.load(open(os.path.join(root, "plugin.json")))
mcp = json.load(open(os.path.join(root, "mcp.json")))
assert plugin["name"] == "workouter"
assert plugin["$schema"] == "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json"
assert mcp["$schema"] == "https://agent-plugins.org/schemas/1.0.0/mcp.schema.json"
server = mcp["mcpServers"]["workouter"]
assert list(mcp["mcpServers"]) == ["workouter"]
assert server["type"] == "streamable-http" and server["url"] == "https://workouter.co/api/mcp"
assert server["extensions"]["com.openai"]["auth"]["type"] == "oauth"
interface = plugin["extensions"]["com.openai"]["interface"]
for key in ("composerIcon", "logo", "logoDark"):
    assert os.path.isfile(os.path.join(root, interface[key])), key
PY
check "Codex package mentions Garmin only as coming soon" python3 - "$CODEX" <<'PY'
import json, os, re, sys
root = sys.argv[1]
plugin = json.load(open(os.path.join(root, "plugin.json")))
texts = [open(os.path.join(root, "README.md")).read(), plugin["description"],
         plugin["extensions"]["com.openai"]["interface"]["longDescription"]]
allowed = {"Garmin delivery is coming soon.", "Garmin coming soon.", "Garmin support is coming soon."}
for text in texts:
    for sentence in re.findall(r"[^.:]*garmin[^.]*\.", " ".join(text.split()), re.I):
        assert sentence.strip() in allowed, sentence
PY

# This repository is public. The pattern's brackets keep this line from matching itself.
no_ticket_refs() {
  ! grep -rqE 'WORK[O]-[0-9]+' --exclude-dir=.git .
}
check "no ticket references in files" no_ticket_refs

exit $fail
