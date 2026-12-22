#!/usr/bin/env bash
# PostToolUse (Edit|Write): po zmianie pliku .py w tests/ uruchamia pytest na tym pliku.
# Przy niepowodzeniu przekazuje wynik testów agentowi przez additionalContext.
# (W PostToolUse exit 2 nie jest honorowany, więc wynik idzie przez stdout.)
# Wymaga jq i uv; bez nich hook po prostu nic nie robi.

command -v jq >/dev/null 2>&1 || exit 0
command -v uv >/dev/null 2>&1 || exit 0

file=$(jq -r '.tool_input.file_path // empty')
root="${CLAUDE_PROJECT_DIR:-$PWD}"
[[ "$file" == "$root"/tests/*.py && -f "$file" ]] || exit 0

cd "$root" || exit 0

# --no-cov: próg 90% z pyproject.toml dotyczy całego zestawu, pojedynczy plik by go nie spełnił
out=$(uv run --quiet pytest "$file" --no-cov -q 2>&1)
status=$?

# 5 = brak testów w pliku (np. conftest.py, __init__.py), to nie jest błąd
[[ $status -eq 0 || $status -eq 5 ]] && exit 0

jq -n --arg msg "pytest nie przeszedł po edycji ${file#"$root"/} (kod ${status}). Popraw błędy:
$(tail -c 8000 <<<"$out")" \
    '{hookSpecificOutput: {hookEventName: "PostToolUse", additionalContext: $msg}}'

exit 0
