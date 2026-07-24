#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$(mktemp -d)"
cleanup() {
  rm -rf "$tmp_dir"
}
trap cleanup EXIT

cp "$repo_root/tests/fixtures/dirty.ipynb" "$tmp_dir/dirty.ipynb"
"$repo_root/bin/nb-clean" --config "$repo_root/nb-clean.toml" "$tmp_dir/dirty.ipynb" >/dev/null

python3 - "$tmp_dir/dirty.ipynb" <<'PY'
import json
import sys
from pathlib import Path

notebook = json.loads(Path(sys.argv[1]).read_text(encoding='utf-8'))
code_cells = [cell for cell in notebook['cells'] if cell.get('cell_type') == 'code']
assert len(code_cells) == 2
kept, cleaned = code_cells
assert kept['outputs'], 'tagged cell outputs should be kept'
assert kept['execution_count'] == 4
assert cleaned['outputs'] == []
assert cleaned['execution_count'] is None
PY

cp "$repo_root/tests/fixtures/dirty.ipynb" "$tmp_dir/dirty-check.ipynb"
if "$repo_root/bin/nb-clean" --check --config "$repo_root/nb-clean.toml" "$tmp_dir/dirty-check.ipynb" >/dev/null; then
  echo 'test: check mode should fail on dirty notebook' >&2
  exit 1
fi

"$repo_root/bin/nb-clean" --config "$repo_root/nb-clean.toml" "$tmp_dir/dirty-check.ipynb" >/dev/null
"$repo_root/bin/nb-clean" --check --config "$repo_root/nb-clean.toml" "$tmp_dir/dirty-check.ipynb" >/dev/null

echo 'notebook cleanup tests passed'
