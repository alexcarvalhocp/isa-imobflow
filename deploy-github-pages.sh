#!/usr/bin/env bash
# Publica esta pasta no GitHub Pages usando o GitHub CLI (gh).
# Uso:  bash deploy-github-pages.sh [nome-do-repo] [--private]
# Requisitos: gh (https://cli.github.com) autenticado com `gh auth login`.

set -euo pipefail

REPO="${1:-isa-imobflow}"
VIS="--public"
[[ "${2:-}" == "--private" ]] && VIS="--private"

if ! command -v gh >/dev/null 2>&1; then
  echo "ERRO: GitHub CLI (gh) nao encontrado. Instale em https://cli.github.com e rode 'gh auth login'." >&2
  exit 1
fi

cd "$(dirname "$0")"

# inicializa o repositorio local se necessario
if [[ ! -d .git ]]; then
  git init -q
  git branch -M main
fi

git add .
git commit -q -m "Apresentacao ISA Financeiro + Sienge" || echo "Nada novo para commitar."

# cria o repo remoto (ignora erro se ja existir) e faz push
gh repo create "$REPO" $VIS --source=. --remote=origin --push 2>/dev/null \
  || { git remote add origin "https://github.com/$(gh api user -q .login)/$REPO.git" 2>/dev/null || true; git push -u origin main; }

USER_LOGIN="$(gh api user -q .login)"

# habilita o GitHub Pages na branch main / root
gh api -X POST "repos/$USER_LOGIN/$REPO/pages" \
  -f "source[branch]=main" -f "source[path]=/" 2>/dev/null \
  || gh api -X PUT "repos/$USER_LOGIN/$REPO/pages" \
       -f "source[branch]=main" -f "source[path]=/" 2>/dev/null || true

echo ""
echo "Pronto! Em ~1 minuto o site estara em:"
echo "  https://${USER_LOGIN}.github.io/${REPO}/"
