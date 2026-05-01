#!/usr/bin/env bash
set -euo pipefail

# FACADD Git-Crypt Setup Script
# Ejecutar ESTE SCRIPT después de tener git-crypt instalado y conectividad a GitHub.

echo "[FACADD] Verificando git-crypt..."
if ! command -v git-crypt &> /dev/null; then
    echo "ERROR: git-crypt no está instalado. Corré: brew install git-crypt"
    exit 1
fi

echo "[FACADD] Inicializando git-crypt..."
git-crypt init

echo "[FACADD] Copiando skill principal..."
mkdir -p skills/facadd-auditor
if [ -f "$HOME/.config/opencode/skills/facadd-auditor/SKILL.md" ]; then
    cp "$HOME/.config/opencode/skills/facadd-auditor/SKILL.md" skills/facadd-auditor/SKILL.md
    echo "OK: Skill copiada."
else
    echo "WARN: No se encontró ~/.config/opencode/skills/facadd-auditor/SKILL.md"
fi

echo "[FACADD] Agregando archivos..."
git add README.md .gitattributes setup.sh skills/

echo "[FACADD] Commit..."
git commit -m "feat: FACADD v1.0 - forensic architecture code auditing framework"

echo "[FACADD] Verificando remote..."
if ! git remote get-url origin &> /dev/null; then
    echo "Agregando remote origin..."
    git remote add origin https://github.com/zdknet-0rgon/facadd.git
fi

echo "[FACADD] Push a main..."
git branch -M main
git push -u origin main

echo "[FACADD] Listo. Verificá en: https://github.com/zdknet-0rgon/facadd"
