#!/usr/bin/env bash
set -euo pipefail

# CONFIGURA ESTOS VALORES SI QUIERES CAMBIARLOS
GH_OWNER="${GH_OWNER:-ritmo12mundo-oss}"
NEW_REPO="${NEW_REPO:-C-C-I-R}"
ORIGINAL="${ORIGINAL:-https://github.com/anthropics/claude-code.git}"
# Modo: "ssh" o "https"
MODE="${MODE:-ssh}"
# Para HTTPS con token: export GITHUB_TOKEN="ghp_xxx" antes de ejecutar

# Comprobaciones básicas
if ! command -v gh >/dev/null 2>&1; then
  echo "Error: necesitas GitHub CLI (gh). Instálala: https://cli.github.com/"
  exit 1
fi
if ! command -v git >/dev/null 2>&1; then
  echo "Error: necesitas git."
  exit 1
fi

# Asegurarse de estar autenticado en gh
if ! gh auth status >/dev/null 2>&1; then
  echo "No estás autenticado en gh. Ejecuta: gh auth login"
  exit 1
fi

# 1) Crear el repo vacío en tu cuenta (publico). Cambia a --private si lo quieres privado.
echo "Creando repo ${GH_OWNER}/${NEW_REPO}..."
gh repo create "${GH_OWNER}/${NEW_REPO}" --public --confirm

# 2) Clonar el repo original (claude-code)
echo "Clonando el repo original ${ORIGINAL}..."
git clone "${ORIGINAL}" claude-code
cd claude-code

# 3) Reemplazar origin por el repo de destino
if [ "${MODE}" = "ssh" ]; then
  DEST="git@github.com:${GH_OWNER}/${NEW_REPO}.git"
elif [ "${MODE}" = "https" ]; then
  if [ -z "${GITHUB_TOKEN:-}" ]; then
    echo "Para HTTPS, exporta GITHUB_TOKEN con un PAT que tenga permisos de repo."
    exit 1
  fi
  DEST="https://${GITHUB_TOKEN}@github.com/${GH_OWNER}/${NEW_REPO}.git"
else
  echo "Modo no válido: usa MODE=ssh o MODE=https"
  exit 1
fi

git remote remove origin || true
git remote add origin "${DEST}"

# 4) Push de todas las ramas y tags al nuevo repo
echo "Empujando todas las ramas..."
git push -u origin --all
echo "Empujando todas las etiquetas..."
git push origin --tags

# 5) (Opcional) limpiar local y clonar el repo destino limpio
cd ..
rm -rf claude-code
echo "Clonando el repo nuevo a una carpeta local llamada ${NEW_REPO}..."
if [ "${MODE}" = "ssh" ]; then
  git clone "git@github.com:${GH_OWNER}/${NEW_REPO}.git" "${NEW_REPO}"
else
  git clone "https://github.com/${GH_OWNER}/${NEW_REPO}.git" "${NEW_REPO}"
fi

echo "Hecho: ${GH_OWNER}/${NEW_REPO} creado, contenido subido desde anthropics/claude-code y clonado localmente."
