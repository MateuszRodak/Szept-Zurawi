#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p logs
./import.sh >logs/import 2>&1
if grep ERROR logs/import; then exit 1; fi
.local/godot --headless --path game -s scripts/check_motion.gd
.local/godot --headless --path game -s scripts/check_survival.gd
.local/godot --headless --path game -s scripts/check_forge.gd
.local/godot --headless --path game -s scripts/check_longaxe.gd
.local/godot --headless --path game -s scripts/check_trades.gd
.local/godot --headless --path game -s scripts/check_renewal.gd
.local/godot --headless --path game -s scripts/check_discovery.gd
.local/godot --headless --path game -s scripts/check_winter.gd
.local/godot --headless --path game -s scripts/check_special.gd
.local/godot --headless --path game -s scripts/check_sigils.gd
.local/godot --headless --path game -s scripts/check_seams.gd
.local/godot --headless --path game -s scripts/check_herbs.gd
.local/godot --headless --path game -s scripts/check_interactions.gd
.local/godot --headless --path game -s scripts/check_mastery.gd
.local/godot --headless --path game -s scripts/check_realm.gd 2>&1 | tee logs/realm-test
if grep ERROR logs/realm-test; then exit 1; fi
./run_multiplayer_test.sh
