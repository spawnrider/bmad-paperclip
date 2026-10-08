#!/usr/bin/env bash
# Ajoute la publication Outline à une équipe BMAD déjà installée.
#
#   bash update-outline.sh --company-id <id> [--dry-run]
#
# Ce que fait le script :
#   1. importe le nouvel agent Technical Writer et le skill outline-publishing ;
#   2. installe doc-maintenance et rattache les skills du Technical Writer ;
#   3. met à jour le skill bmad-paperclip-bridge (nouvelle section Publication) ;
#   4. met à jour AGENTS.md des 6 agents concernés (CEO, Analyst, Product Manager,
#      UX Designer, Architect, QA Reviewer). Le Developer n'est pas modifié.
# Les versions actuelles du skill et des instructions sont sauvegardées avant
# d'être remplacées, dans backups/<date>/.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
PKG="$HERE/package"
API_BASE="${PAPERCLIP_API_URL:-https://paperclip.apps.ciurlik.fr}"
CID=""; DRY_RUN=0
while [ $# -gt 0 ]; do
  case "$1" in
    --company-id) CID="${2:?id manquant}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Option inconnue : $1" >&2; exit 2 ;;
  esac
done
[ -n "$CID" ] || { echo "Indique --company-id <id> (paperclipai company list)." >&2; exit 2; }

if [ -n "${PAPERCLIP_CLI:-}" ]; then read -r -a CLI <<<"$PAPERCLIP_CLI"
elif command -v paperclipai >/dev/null 2>&1; then CLI=(paperclipai)
else CLI=(npx -y paperclipai); fi
pc() { "${CLI[@]}" "$@" --api-base "$API_BASE"; }
say() { printf '\n==> %s\n' "$*"; }
WARNINGS=()
warn() { WARNINGS+=("$*"); printf '  !! %s\n' "$*" >&2; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

say "Instance : $API_BASE, société $CID"
pc auth whoami >/dev/null 2>&1 || pc auth login

IMPORT=(--target existing --company-id "$CID" --include agents,skills --agents technical-writer --collision skip)
say "Aperçu de l'import du Technical Writer"
pc company import "$PKG" "${IMPORT[@]}" --dry-run
if [ "$DRY_RUN" = 1 ]; then say "Aperçu seulement, rien n'a été modifié."; exit 0; fi

BACKUP="$HERE/backups/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP"

say "Import du Technical Writer et du skill outline-publishing"
pc company import "$PKG" "${IMPORT[@]}" --yes --json >"$TMP/import.json"
node -e '
  const r = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
  for (const a of r.agents || []) console.log("  agent " + a.slug + " : " + a.action);
  for (const s of r.skills || []) console.log("  skill " + s.slug + " : " + s.action);
  for (const w of r.warnings || []) console.log("  avertissement : " + w);
' "$TMP/import.json" || warn "résultat de l'import illisible : $TMP/import.json"

say "Skills du Technical Writer"
pc skills install doc-maintenance --company-id "$CID" >/dev/null 2>&1 \
  && echo "  doc-maintenance installé" || warn "doc-maintenance non installé depuis le catalogue"
for s in paperclipai/paperclip/paperclip bmad-paperclip-bridge outline-publishing bmad bmod-core-tools bmod-method bmad-review doc-maintenance; do
  pc skills agent sync technical-writer --skill "$s" --mode add --company-id "$CID" >/dev/null 2>&1 \
    || warn "technical-writer : skill non rattaché : $s"
done
echo "  rattachement terminé"

say "Mise à jour du skill bmad-paperclip-bridge"
pc skill list --company-id "$CID" --json >"$TMP/skills.json"
BRIDGE_ID="$(node -e '
  const list = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
  const rows = Array.isArray(list) ? list : (list.skills || list.items || []);
  const hit = rows.find((s) => s.slug === "bmad-paperclip-bridge");
  if (hit) console.log(hit.id);
' "$TMP/skills.json")"
if [ -z "$BRIDGE_ID" ]; then
  warn "skill bmad-paperclip-bridge introuvable dans la bibliothèque"
else
  pc skill file "$BRIDGE_ID" --company-id "$CID" --path SKILL.md --json >"$BACKUP/bmad-paperclip-bridge.SKILL.json" 2>/dev/null || true
  node -e '
    const fs = require("fs");
    fs.writeFileSync(process.argv[2], JSON.stringify({ path: "SKILL.md", content: fs.readFileSync(process.argv[1], "utf8") }));
  ' "$PKG/skills/bmad-paperclip-bridge/SKILL.md" "$TMP/bridge.json"
  if pc skill file:update "$BRIDGE_ID" --company-id "$CID" --payload-json "$(cat "$TMP/bridge.json")" >/dev/null 2>&1; then
    echo "  bmad-paperclip-bridge mis à jour"
  else
    warn "bmad-paperclip-bridge non modifiable par la CLI : remplace son SKILL.md dans Skill Studio par package/skills/bmad-paperclip-bridge/SKILL.md"
  fi
fi

say "Mise à jour des instructions des agents"
pc agent list --company-id "$CID" --json >"$TMP/agents.json"
agent_id() {
  node -e '
    const list = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
    const rows = Array.isArray(list) ? list : (list.agents || list.items || []);
    const hit = rows.find((a) => a.urlKey === process.argv[2] && a.status !== "terminated");
    if (hit) console.log(hit.id);
  ' "$TMP/agents.json" "$1"
}
for slug in ceo analyst product-manager ux-designer architect qa-reviewer; do
  id="$(agent_id "$slug")"
  if [ -z "$id" ]; then warn "agent $slug introuvable, instructions non mises à jour"; continue; fi
  if ! pc agent instructions-file:get "$id" --path AGENTS.md --json >"$BACKUP/$slug.AGENTS.json" 2>/dev/null; then
    warn "$slug : sauvegarde impossible, instructions laissées telles quelles"; continue
  fi
  # Le paquet porte un frontmatter que Paperclip retire à l'import : on n'envoie que le corps.
  node -e '
    const fs = require("fs");
    const raw = fs.readFileSync(process.argv[1], "utf8").replace(/\r\n/g, "\n");
    const end = raw.startsWith("---\n") ? raw.indexOf("\n---\n", 4) : -1;
    fs.writeFileSync(process.argv[2], (end >= 0 ? raw.slice(end + 5) : raw).trim() + "\n");
  ' "$PKG/agents/$slug/AGENTS.md" "$TMP/$slug.md"
  if pc agent instructions-file:put "$id" --path AGENTS.md --content-file "$TMP/$slug.md" >/dev/null 2>&1; then
    echo "  $slug mis à jour"
  else
    warn "$slug : mise à jour refusée, remplace AGENTS.md dans l'onglet Instructions"
  fi
done

say "Terminé"
echo "Sauvegardes : $BACKUP"
if [ ${#WARNINGS[@]} -gt 0 ]; then
  echo "Points à reprendre :"; for w in "${WARNINGS[@]}"; do echo "  - $w"; done
fi
cat <<'MSG'

Pour le Technical Writer, dans Paperclip :
  1. Configuration : Test Environment, puis GH_TOKEN ; vérifie qu'il voit les outils MCP Outline.
  2. Budget : fixe un plafond mensuel.
  3. Heartbeat enabled : active-le (toutes les 4 h) pour qu'il relève les commentaires Outline.
  4. Resume si l'agent est en pause.
MSG
