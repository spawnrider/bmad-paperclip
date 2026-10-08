# Équipe BMAD pour Paperclip

Huit agents Paperclip qui livrent un projet logiciel avec les skills de la méthode BMAD, sur un dépôt neuf (greenfield) ou existant (brownfield).

## Contenu

```
package/                      paquet de société Paperclip (format agentcompanies/v1)
  COMPANY.md
  .paperclip.yaml             rôle, adaptateur Claude Code et modèle de chaque agent
  agents/<agent>/AGENTS.md    rôle, skills, règles, relais
  agents/<agent>/HEARTBEAT.md procédure à chaque réveil
  skills/bmad-paperclip-bridge/SKILL.md   protocole commun aux huit agents
  skills/outline-publishing/SKILL.md      publication Outline et relevé des commentaires
install.sh                    nouvelle installation : paquet, skills, rattachement aux agents
update-outline.sh             ajoute la publication Outline à une équipe déjà installée
```

## Agents, modèles et skills

| Agent | Rôle Paperclip | Modèle | Skills BMAD | Skills du catalogue Paperclip |
|---|---|---|---|---|
| CEO | ceo | claude-sonnet-5 | bmad-correct-course | task-planning, issue-triage |
| Analyst | researcher | claude-sonnet-5 | bmad-brainstorming, bmad-forge-idea, bmad-deep-recon, bmad-product-brief, bmad-prfaq | last30days |
| Product Manager | pm | claude-opus-5-5 | bmad-prd, bmad-spec, bmad-ticket, bmad-advanced-elicitation, bmad-review | |
| UX Designer | designer | claude-sonnet-5 | bmad-ux, bmad-review | wireframe, design-critique |
| Architect | cto | claude-opus-5-5 | bmad-architecture, bmad-project-context, bmad-ticket, bmad-retrospective, bmad-review | |
| Developer | engineer | claude-sonnet-5 | bmad-build-auto, bmad-build, bmad-ticket | github-pr-workflow |
| QA Reviewer | qa | claude-opus-5-5 | bmad-code-review, bmad-review, bmad-qa-generate-e2e-tests, bmad-ticket | qa-acceptance, github-pr-workflow |
| Technical Writer | general | claude-sonnet-5 | bmad-review, plus le skill `outline-publishing` | doc-maintenance |

Tous reçoivent en plus : `paperclip`, `bmad-paperclip-bridge`, `bmad`, `bmod-core-tools`, `bmod-method`.

Hiérarchie : CEO → Analyst, Product Manager, Architect, Technical Writer. Product Manager → UX Designer. Architect → Developer, QA Reviewer.

Pour changer un modèle, modifie `package/.paperclip.yaml` avant l'import, ou l'onglet Configuration de l'agent après.

## Prérequis sur l'hôte Paperclip

- Claude Code 2.1.280 ou plus récent (exigé par Paperclip pour `claude-opus-5-5`), authentifié.
- `uv`, `git`, Node.js avec `npx`. Les skills BMAD exécutent des scripts Python avec `uv`.
- `gh` et un jeton GitHub (`GH_TOKEN`) pour le Developer et le QA Reviewer, si le dépôt est sur GitHub.

## Installation

Depuis ton poste, avec la CLI Paperclip :

```sh
./install.sh --new "Mon projet" --dry-run     # aperçu, ne modifie rien
./install.sh --new "Mon projet"               # crée la société et installe tout
# ou, dans une société existante :
./install.sh --company-id <id>
```

Le script se connecte à `https://paperclip.apps.ciurlik.fr` (variable `PAPERCLIP_API_URL` pour changer), importe le paquet, importe les skills du dépôt `bmad-code-org/BMAD-METHOD`, installe les skills du catalogue, puis rattache les skills à chaque agent. Il liste à la fin ce qui n'a pas pu se faire ; `--skip-import` rejoue seulement la partie skills.

Sans le script : importe `package/` avec `paperclipai company import ./package --target new`, ajoute le dépôt BMAD dans Skills → Sources, puis coche les skills du tableau dans l'onglet Skills de chaque agent.

## Après l'import

1. **Projet et dépôt.** Crée un projet et rattache-lui le dépôt Git comme workspace. Le dépôt vide donne un projet greenfield, le dépôt avec du code un projet brownfield : le CEO le détecte.
2. **Environnement.** Sur chaque agent, onglet Configuration, lance « Test Environment ». Renseigne `GH_TOKEN` pour le Developer et le QA Reviewer.
3. **Budgets.** Le paquet n'en fixe aucun. Mets un plafond mensuel par agent avant d'activer.
4. **Activation.** Les agents importés ont leurs réveils programmés désactivés. Active-les ; ils se réveillent ensuite à chaque assignation.
5. **Première demande.** Crée une issue décrivant ce que tu veux et assigne-la au CEO.

## Déroulement

| Taille | Parcours |
|---|---|
| session | CEO → Developer → QA Reviewer |
| epic | Product Manager (spec, stories) → Developer par story → QA Reviewer → Architect (rétrospective) |
| projet | Analyst → Product Manager (PRD) → validation → UX Designer et Architect → validation → parcours epic pour chaque epic |

Tu valides : le PRD ou la spec, l'architecture et l'UX, la clôture de chaque epic, toute action irréversible, tout changement de cap.

## Publication dans Outline

Le Technical Writer est le seul agent qui écrit dans Outline ; les autres peuvent y lire. Le dépôt reste la source de vérité.

- **Arborescence** : une collection au nom du projet Paperclip, avec quatre sections : Fonctionnel, Technique, Études, Décisions.
- **Déclenchement** : à chaque document validé (PRD, spec, UX, architecture, clôture d'epic, changement de cap), son auteur crée une issue « Publier dans Outline » pour le Technical Writer. Les études et le brief se publient dès qu'ils sont terminés.
- **Commentaires** : les humains commentent les pages dans Outline. Toutes les 4 heures, le Technical Writer les relève et les consigne dans `docs/outline-feedback.md`. Ceux qui portent sur le fond deviennent une issue pour l'auteur du document, qui met à jour le dépôt ; la page est ensuite republiée et le commentaire résolu.
- **Traçabilité** : `docs/outline-index.md` relie chaque page Outline à son fichier source et au commit publié.

Le serveur MCP Outline doit être visible par le Technical Writer, c'est-à-dire déclaré dans la configuration Claude Code de l'hôte Paperclip, au niveau utilisateur ou dans le `.mcp.json` du projet.

**Équipe déjà installée** :

```sh
bash update-outline.sh --company-id <id> --dry-run   # aperçu
bash update-outline.sh --company-id <id>
```

Le script importe le Technical Writer, met à jour le skill `bmad-paperclip-bridge` et les instructions de six agents. Les versions remplacées sont sauvegardées dans `backups/`. Tes modifications faites dans l'interface sur ces instructions seront écrasées : reporte-les depuis la sauvegarde si besoin.

## Ce qui reste à vérifier sur ton instance

Le paquet a été relu avec le code d'analyse de Paperclip (commit `4a8178e`) et les skills BMAD au commit `bda3c59`, mais n'a pas été importé dans une instance réelle.

- **`bmad setup` lancé par l'Architect.** Les skills BMAD attendent un dossier `_bmad/` dans le dépôt, créé par `bmad setup`, qui recense les skills installés sur le poste. Paperclip fournit les skills à Claude Code par un dossier temporaire ; il n'est pas établi que `bmad setup` les y retrouve. Si l'Architect échoue sur « Initialiser BMAD », fais l'installation une fois à la main dans le dépôt (`npx skills add bmad-code-org/BMAD-METHOD`, puis `bmad setup` dans Claude Code) et commite `_bmad/`.
- **Import du dépôt BMAD entier.** Si `skills import` ne sélectionne pas tous les skills, choisis-les dans Skills → Sources puis relance `./install.sh --company-id <id> --skip-import`.
- **Outils de commentaires Outline.** Selon le serveur MCP Outline utilisé, la lecture et la résolution des commentaires peuvent manquer. Le Technical Writer le signale alors au board et se limite à la publication.
- **Mode sans humain.** `bmad-prd`, `bmad-ux`, `bmad-architecture`, `bmad-spec` et `bmad-brainstorming` ont un mode headless documenté. Les autres skills de planification sont conversationnels : les agents leur demandent de travailler sans échange et remontent les questions au board.

Commence par une demande de taille `session` sur un dépôt de test pour valider la chaîne Developer → QA Reviewer avant de lancer un projet complet.
