#!/usr/bin/env bash
set -euo pipefail

workspace="$(cd "$(dirname "$0")/.." && pwd)"
cd "$workspace"

python3 - <<'PY'
from pathlib import Path
import re
import tomllib


def require(condition, reason):
    if not condition:
        raise SystemExit(f'Agenten-Routing-Vertrag ungültig: {reason}')


def read_config(path):
    file = Path(path)
    require(file.is_file() and not file.is_symlink(), f'{path} fehlt oder ist ein Symlink')
    with file.open('rb') as handle:
        return tomllib.load(handle)


codex = read_config('.codex/config.toml')
require(codex.get('model') and codex.get('model_reasoning_effort') == 'medium', 'Codex-Koordination fehlt')
require(codex['sandbox_mode'] == 'workspace-write' and codex['approval_policy'] == 'on-request', 'Codex-Zugriff')
agents = codex['agents']
require(agents['enabled'] is True and agents['max_concurrent_threads_per_session'] == 3, 'Codex-Parallelität')

vibe = read_config('.vibe/config.toml')
require(vibe['enable_subagents'] is True and vibe['max_concurrent_subagents'] == 3, 'Vibe-Parallelität')
presets = {model['alias']: model for model in vibe['models']}
require(len(presets) == len(vibe['models']) == 3, 'Vibe benötigt drei eindeutige Presets')
for alias, model in presets.items():
    small = model['thinking'] == 'off'
    version = r'mistral-small-26(?:0[1-9]|1[0-2])' if small else r'mistral-large-4-\d+'
    levels = ['off', 'high'] if small else ['low', 'medium', 'high']
    require(model['provider'] == 'mistral' and re.fullmatch(version, model['name']), f'{alias}: Modellversion')
    require(model['thinking_levels'] == levels and model['thinking'] in levels, f'{alias}: Denkstufen')

# Die fachlichen Anweisungen beider Laufzeiten müssen übereinstimmen.
roles = {
    'routine_worker': ('low', 'off', False),
    'standard_worker': ('medium', 'medium', False),
    'complex_worker': ('high', 'high', False),
    'critical_reviewer': ('high', 'high', True),
    'reviewer': ('high', 'high', True),
    'explorer': ('low', 'off', True),
}
for role, (effort, thinking, read_only) in roles.items():
    path = f'agents/{role}.toml'
    require(agents[role]['config_file'] == path, f'{role}: Rollenpfad')
    profile = read_config(f'.codex/{path}')
    sandbox = 'read-only' if read_only else 'workspace-write'
    require(profile['name'] == role and profile['sandbox_mode'] == sandbox, f'{role}: Codex-Rollenvertrag')
    require(profile['model_reasoning_effort'] == effort, f'{role}: Codex-Denkstufe')
    family = 'luna' if effort == 'low' else 'astra' if role in ('complex_worker', 'critical_reviewer') else 'sol'
    require(re.fullmatch(r'gpt-6(?:\.\d+)?-' + family, profile['model']), f'{role}: Codex-Modell')
    agent = read_config(f'.vibe/{path}')
    preset = presets[agent['active_model']]
    require(agent['agent_type'] == 'subagent' and preset['thinking'] == thinking, f'{role}: Vibe-Rollenvertrag')
    require(agent['instructions'] == profile['developer_instructions'], f'{role}: abweichender Auftrag')
    if role == 'standard_worker':
        require(codex['model'] == profile['model'], 'Codex-Koordinationsmodell')
        require(vibe['active_model'] == agent['active_model'], 'Vibe-Koordinationsmodell')
    if thinking == 'high':
        require(preset['name'] == presets[vibe['active_model']]['name'], f'{role}: Vibe-Modell')
    if read_only:
        require(agent['safety'] == 'safe' and agent['tools']['bash']['permission'] == 'ask', f'{role}: Toolfreigabe')
        require({'edit', 'write_file'} <= set(agent['disabled_tools']), f'{role}: Schreibwerkzeuge')

rules = Path('AGENTS.md').read_text(encoding='utf-8')
for marker in ('ROUTINE', 'STANDARD', 'COMPLEX', 'CRITICAL_REVIEW', 'ESCALATION_REQUIRED', 'ROUTING_FAILED'):
    require(marker in rules, f'AGENTS.md fehlt {marker}')
PY

echo 'Agenten-Routing-Vertrag: OK'
