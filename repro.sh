#!/usr/bin/env bash
# Reproduces a stale embeds_one default (defaults_to_struct: true) after an incremental build.
set -uo pipefail
cd "$(dirname "$0")"

step() { printf '\n==> %s\n' "$*"; }

step "Reset to the 'before' state: EmbeddedModuleA.embedded_b is a Repro.EmbeddedModuleB"
rm -rf _build lib/embedded_module_a.ex lib/embedded_module_c.ex
cp variants/before/embedded_module_a.ex lib/embedded_module_a.ex
mix deps.get >/dev/null
mix compile 2>&1 | grep -v "^Generated" || true
mix run check.exs

step "Change only EmbeddedModuleA: embedded_b becomes a Repro.EmbeddedModuleC (module_a.ex is untouched)"
cp variants/after/embedded_module_a.ex lib/embedded_module_a.ex
cp variants/after/embedded_module_c.ex lib/embedded_module_c.ex
mix compile 2>&1 | grep -v "^Generated" || true

step "Incremental build: ModuleA's default still holds the old Repro.EmbeddedModuleB"
mix run check.exs
incremental=$?

step "Why: ModuleA depends on EmbeddedModuleA only at runtime, so Mix did not recompile it"
mix xref graph --source lib/module_a.ex --format plain

step "Full build of the same code"
mix compile --force 2>&1 | grep -v "^Generated" || true
mix run check.exs
full=$?

step "Result"
if [ "$incremental" -ne 0 ] && [ "$full" -eq 0 ]; then
  echo "Reproduced: the incremental build fails, the full build of the same code passes."
  exit 0
else
  echo "Not reproduced (incremental exit $incremental, full exit $full)."
  exit 1
fi
