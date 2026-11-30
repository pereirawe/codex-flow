#!/usr/bin/env bash
# test_delivery_gates_agents.sh — issue #15: no hidden permission denials; committer blocks.

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
source "$HERE/lib.sh"
t_begin "test_delivery_gates_agents"

FORBIDDEN="never narrate permission denials"
GOOD="do not hide permission denials"

for pair in \
  "agents/development/discovery.md:codex-agents/cf_development_discovery.toml" \
  "agents/development/developer.md:codex-agents/cf_development_developer.toml" \
  "agents/development/committer.md:codex-agents/cf_development_committer.toml" \
  "agents/development/publish-requester.md:codex-agents/cf_development_publish_requester.toml"
do
  md="${pair%%:*}"
  toml="${pair#*:}"
  assert_not_contains "$ROOT/$md" "$FORBIDDEN" "$md lacks hidden-denial instruction"
  assert_not_contains "$ROOT/$toml" "$FORBIDDEN" "$toml lacks hidden-denial instruction"
  assert_contains "$ROOT/$md" "$GOOD" "$md aligns with runtime contract"
done

assert_not_contains "$ROOT/agents/development/committer.md" "Do not block MR creation" "committer.md blocks on failed gates"
assert_contains "$ROOT/agents/development/committer.md" "All gates are hard gates" "committer.md declares hard gates"
assert_not_contains "$ROOT/codex-agents/cf_development_committer.toml" "Do not block MR creation" "committer toml blocks on failed gates"

t_finish