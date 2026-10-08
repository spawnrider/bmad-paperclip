#!/usr/bin/env bash
# Installe l'équipe BMAD (8 agents) dans une instance Paperclip.
#
#   ./install.sh --new "Nom de la société"      crée une société
#   ./install.sh --company-id <id>              ajoute les agents à une société existante
#   options : --dry-run        affiche l'aperçu de l'import et s'arrête
#             --skip-import    ne refait que l'import des skills et leur rattachement
#             --collision <rename|skip|replace>   (société existante, défaut : rename)
#
# Variables : PAPERCLIP_API_URL (défaut https://paperclip.apps.ciurlik.fr)
#             PAPERCLIP_CLI     (défaut paperclipai, sinon npx paperclipai)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
PKG="$HERE/package"
API_BASE="${PAPERCLIP_API_URL:-https://paperclip.apps.ciurlik.fr}"
BMAD_SOURCE="${BMAD_SOURCE:-bmad-code-org/BMAD-METHOD}"

NEW_NAME=""; COMPANY_ID=""; DRY_RUN=0; SKIP_IMPORT=0; COLLISION="rename"
while [ $# -gt 0 ]; do
  case "$1" in
    --new) NEW_NAME="${2:?nom manquant}"; shift 2 ;;
    --company-id) COMPANY_ID="${2:?id manquant}"; shift 2 ;;
    --collision) COLLISION="${2:?mode manquant}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --skip-import) SKIP_IMPORT=1; shift ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "Option inconnue : $1" >&2; exit 2 ;;
  esac
done
if [ -z "$NEW_NAME" ] && [ -z "$COMPANY_ID" ]; then
  echo "Indique --new \"Nom\" ou --company-id <id>." >&2; exit 2
fi
if [ -n "$NEW_NAME" ] && [ -n "$COMPANY_ID" ]; then
  echo "--new et --company-id s'excluent." >&2; exit 2
fi
if [ "$SKIP_IMPORT" = 1 ] && [ -z "$COMPANY_ID" ]; then
  echo "--skip-import demande --company-id." >&2; exit 2
fi

if [ -n "${PAPERCLIP_CLI:-}" ]; then
  read -r -a CLI <<<"$PAPERCLIP_CLI"
elif command -v paperclipai >/dev/null 2>&1; then
  CLI=(paperclipai)
else
  CLI=(npx -y paperclipai)
fi
pc() { "${CLI[@]}" "$@" --api-base "$API_BASE"; }
say() { printf '\n==> %s\n' "$*"; }
WARNINGS=()
warn() { WARNINGS+=("$*"); printf '  !! %s\n' "$*" >&2; }

say "Instance : $API_BASE"
if ! pc auth whoami >/dev/null 2>&1; then
  say "Connexion requise"
  pc auth login
fi

# Référence de chaque agent : son slug, remplacé par son id après l'import.
REFS="$(mktemp)"
trap 'rm -f "$REFS"' EXIT
ref() { awk -v s="$1" '$1 == s { print $2; found = 1 } END { if (!found) print s }' "$REFS"; }

if [ "$SKIP_IMPORT" = 0 ]; then
  if [ -n "$NEW_NAME" ]; then
    TARGET=(--target new --new-company-name "$NEW_NAME" --include company,agents,skills)
  else
    TARGET=(--target existing --company-id "$COMPANY_ID" --include agents,skills --collision "$COLLISION")
  fi

  say "Aperçu de l'import"
  pc company import "$PKG" "${TARGET[@]}" --dry-run
  if [ "$DRY_RUN" = 1 ]; then
    say "Aperçu seulement, rien n'a été modifié."; exit 0
  fi

  say "Import des agents"
  RESULT="$(mktemp)"
  pc company import "$PKG" "${TARGET[@]}" --yes --json >"$RESULT"
  PARSED="$(node -e '
    const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
    console.log("company " + r.company.id);
    for (const a of r.agents || []) console.log("agent " + a.slug + " " + (a.id || "-") + " " + a.action);
    for (const w of r.warnings || []) console.log("warning " + w);
  ' "$RESULT")" || {
    echo "Résultat de l'import illisible (voir $RESULT)." >&2
    echo "Relance avec : ./install.sh --company-id <id> --skip-import" >&2
    exit 1
  }
  while read -r kind a b c; do
    case "$kind" in
      company) COMPANY_ID="$a" ;;
      agent)
        echo "  agent $a : $c"
        if [ "$b" != "-" ]; then echo "$a $b" >>"$REFS"; fi
        if [ "$c" = "skipped" ]; then warn "agent $a ignoré par l'import (déjà présent ?)"; fi ;;
      warning) warn "import : $a $b $c" ;;
    esac
  done <<<"$PARSED"
  rm -f "$RESULT"
fi
say "Société : $COMPANY_ID"

say "Import des skills BMAD depuis $BMAD_SOURCE"
pc skills import "$BMAD_SOURCE" --company-id "$COMPANY_ID" \
  || warn "import BMAD échoué : passe par Skills → Sources → Import from GitHub, puis relance avec --skip-import"

say "Installation des skills du catalogue Paperclip"
for s in task-planning issue-triage github-pr-workflow qa-acceptance wireframe design-critique last30days doc-maintenance; do
  pc skills install "$s" --company-id "$COMPANY_ID" >/dev/null 2>&1 \
    && echo "  $s" || warn "skill du catalogue non installé : $s"
done

# attach <slug-agent> <skill>...   Les skills préfixés par ? sont facultatifs.
attach() {
  local slug="$1"; shift
  local agent s args
  agent="$(ref "$slug")"
  args=()
  for s in "$@"; do
    case "$s" in \?*) ;; *) args+=(--skill "$s") ;; esac
  done
  if pc skills agent sync "$agent" "${args[@]}" --mode add --company-id "$COMPANY_ID" >/dev/null 2>&1; then
    echo "  $slug : $(( ${#args[@]} / 2 )) skills"
  else
    for s in "$@"; do
      case "$s" in \?*) continue ;; esac
      pc skills agent sync "$agent" --skill "$s" --mode add --company-id "$COMPANY_ID" >/dev/null 2>&1 \
        || warn "$slug : skill non rattaché : $s"
    done
  fi
  for s in "$@"; do
    case "$s" in \?*) ;; *) continue ;; esac
    pc skills agent sync "$agent" --skill "${s#\?}" --mode add --company-id "$COMPANY_ID" >/dev/null 2>&1 \
      || warn "$slug : skill facultatif non rattaché : ${s#\?}"
  done
}

BASE=(paperclipai/paperclip/paperclip bmad-paperclip-bridge bmad bmod-core-tools bmod-method)

say "Rattachement des skills aux agents"
attach ceo "${BASE[@]}" bmad-correct-course "?task-planning" "?issue-triage"
attach analyst "${BASE[@]}" bmad-brainstorming bmad-forge-idea bmad-deep-recon bmad-product-brief bmad-prfaq "?last30days"
attach product-manager "${BASE[@]}" bmad-prd bmad-spec bmad-ticket bmad-advanced-elicitation bmad-review
attach ux-designer "${BASE[@]}" bmad-ux bmad-review "?wireframe" "?design-critique"
attach architect "${BASE[@]}" bmad-architecture bmad-project-context bmad-ticket bmad-retrospective bmad-review
attach developer "${BASE[@]}" bmad-build-auto bmad-build bmad-ticket "?github-pr-workflow"
attach qa-reviewer "${BASE[@]}" bmad-code-review bmad-review bmad-qa-generate-e2e-tests bmad-ticket "?qa-acceptance" "?github-pr-workflow"
attach technical-writer "${BASE[@]}" outline-publishing bmad-review "?doc-maintenance"

say "Terminé"
if [ ${#WARNINGS[@]} -gt 0 ]; then
  echo "Points à reprendre :"
  for w in "${WARNINGS[@]}"; do echo "  - $w"; done
  echo "Après correction : ./install.sh --company-id $COMPANY_ID --skip-import"
fi
cat <<MSG

Les agents sont importés avec leurs réveils programmés désactivés.
Étapes suivantes dans Paperclip (voir README.md) :
  1. créer un projet et lui rattacher le dépôt Git ;
  2. tester l'environnement de chaque agent et fixer les budgets ;
  3. activer les agents, puis assigner la première demande au CEO.
MSG
