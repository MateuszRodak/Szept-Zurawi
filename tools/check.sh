#!/bin/bash
cat /etc/os-release
id
lscpu
free -h
df -h .
lspci -k | grep -EA3 'VGA|Display'
glxinfo -B
vulkaninfo --summary
git --version
python3 -V
python3 -c 'import sqlite3;print(sqlite3.sqlite_version)'
cd "$(dirname "$0")/.."
.local/godot --version
.local/blender --version
