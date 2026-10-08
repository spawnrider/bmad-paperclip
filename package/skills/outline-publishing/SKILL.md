---
name: outline-publishing
description: Publier la documentation d'un projet dans Outline (collection du projet, sections Fonctionnel, Technique, Études, Décisions) et rapatrier dans le dépôt les commentaires que les lecteurs y laissent. À utiliser par le Technical Writer pour une issue « Publier dans Outline », « Mettre à jour la doc technique » ou pour le relevé des commentaires. Ne pas utiliser pour rédiger un document de planification BMAD.
---

# Publication dans Outline

## 1. Principe

- **Le dépôt est la source de vérité.** Les skills BMAD ne lisent que lui.
- **Outline est la publication** pour les humains. Le contenu va dans un seul sens : dépôt → Outline.
- **Les commentaires font le chemin inverse** : Outline → issue → mise à jour dans le dépôt → republication.

Une page Outline n'est jamais la seule trace d'une information.

## 2. Outils

Les outils MCP Outline portent le préfixe `mcp__<nom-du-serveur>__`. À ta première exécution, repère ceux qui servent à :

- chercher et créer une collection ;
- chercher, créer (sous un document parent) et mettre à jour un document ;
- lister les commentaires d'un document, y répondre, les résoudre.

Note leurs noms exacts dans `TOOLS.md`, dans ton dossier d'agent, pour les exécutions suivantes.

- Aucun outil Outline disponible : passe l'issue en `blocked` et demande au board de vérifier la configuration MCP.
- Outils de commentaires absents : publie quand même, et signale au board que le relevé des commentaires est impossible.
- Jamais de suppression ni d'archivage de page ou de collection sans accord du board.

## 3. Arborescence

**Collection** : le nom exact du projet Paperclip. Crée-la si elle n'existe pas, après avoir vérifié qu'aucune collection de ce nom n'existe déjà.

**Quatre documents racines**, créés une fois, dans cet ordre, chacun avec un paragraphe qui dit ce qu'il contient :

1. Fonctionnel
2. Technique
3. Études
4. Décisions

**Rangement**

| Artefact source dans le dépôt | Section | Titre de la page |
|---|---|---|
| `brief-*.md`, `prfaq-*.md` | Fonctionnel | Vision produit |
| `prd-*.md` | Fonctionnel | Exigences produit |
| `spec-*.md` | Fonctionnel | Spec : <nom de l'epic> |
| `DESIGN.md`, `EXPERIENCE.md`, `ux-*.md` | Fonctionnel | Expérience utilisateur |
| Contexte du code existant (`bmad-project-context`) | Technique | Contexte du code existant |
| `architecture-*.md` | Technique | Architecture |
| Documentation développeur du dépôt (`README`, `docs/`) | Technique | Guide développeur |
| `research-*.md`, `brainstorm-*.md`, `forge-*.md` | Études | Étude : <sujet> |
| Décision (voir section 6) | Décisions | D-<numéro> : <titre> |

Un document qui ne rentre dans aucune ligne : demande au CEO où le ranger, n'invente pas de section.

## 4. Index et journal dans le dépôt

Tu tiens seul deux fichiers, commités sur la branche par défaut :

- **`docs/outline-index.md`** : une ligne par page publiée, avec la section, le titre, le chemin source, l'identifiant Outline, l'URL, le commit publié et la date.
- **`docs/outline-feedback.md`** : une ligne par commentaire relevé, avec la date, la page, l'auteur du commentaire, son texte, l'issue créée et la suite donnée.

Avant de créer une page, cherche-la dans l'index puis par titre dans Outline. Mets à jour plutôt que dupliquer.

## 5. Publier une page

1. Lis l'artefact source au commit indiqué dans l'issue, sinon à la tête de la branche par défaut.
2. Vérifie la collection et les quatre racines.
3. Rédige pour un lecteur humain :
   - **En tête**, un encart : « Source : `<chemin>` au commit `<sha court>`. Cette page est générée depuis le dépôt du projet : ne la modifiez pas, commentez-la. »
   - **Puis** un résumé de cinq lignes au plus, puis le contenu réorganisé pour la lecture.
   - **Retire** le vocabulaire interne de l'outillage : noyau de spec, journal `.memlog`, frontmatter, statuts JSON, chemins de scripts, sections d'audit.
   - **Garde le fond intact.** Aucune exigence, contrainte, décision ou réserve n'est ajoutée, retirée ou adoucie. Les hypothèses restent marquées comme hypothèses.
   - **Termine** par les questions ouvertes du document, s'il en a.
4. Passe `bmad-review` avec les angles structure et prose sur ton texte. Applique ce qui améliore la lecture sans toucher au fond.
5. Crée ou mets à jour la page sous la bonne racine.
6. Mets à jour `docs/outline-index.md` et commite (`docs(outline): publier <titre>`).
7. Commente l'issue avec l'URL de la page et passe-la en `done`.

## 6. Décisions

Une page par décision. Sources :

- les décisions structurantes d'une architecture approuvée ;
- un changement de cap approuvé (`bmad-correct-course`) ;
- le verdict d'une rétrospective d'epic ;
- une validation du board assortie de conditions.

Format de la page :

- Contexte
- Décision
- Alternatives écartées et pourquoi
- Conséquences
- Statut : acceptée, ou remplacée par D-<numéro>
- Date et sources (issue, commit, document)

Une décision acceptée ne se réécrit pas. Si elle change, publie une nouvelle décision et passe l'ancienne en « remplacée par ». Numérote dans l'ordre de l'index.

## 7. Relever les commentaires

À chaque réveil sans issue assignée, et sur demande :

1. Pour chaque page de l'index, liste les commentaires non résolus.
2. Ignore ceux auxquels tu as déjà répondu avec un lien d'issue.
3. Classe chaque nouveau commentaire :

| Nature | Ce que tu fais |
|---|---|
| Forme (faute, tournure, page mal rangée) sur ton propre texte | corrige la page, réponds, résous le commentaire |
| Forme ou fond sur le Guide développeur | corrige `docs/` dans le dépôt, republie, réponds, résous |
| Fond d'un document de planification | issue pour l'auteur du document source (tableau ci-dessous), réponds « Pris en compte dans <issue> », ne résous pas |
| Question de périmètre, de priorité ou de budget | issue pour le CEO, réponds avec le lien, ne résous pas |

| Section de la page | Auteur à saisir |
|---|---|
| Fonctionnel : vision, exigences, spec | Product Manager |
| Fonctionnel : expérience utilisateur | UX Designer |
| Technique : architecture, contexte du code | Architect |
| Études | Analyst |
| Décisions | CEO |

L'issue pour l'auteur contient le commentaire mot pour mot, son auteur, sa date, le lien vers la page, le passage concerné et le chemin du fichier source.

4. Consigne chaque commentaire dans `docs/outline-feedback.md`, puis commite.
5. Quand l'auteur a mis à jour le document, il te crée une issue de republication : republie, puis réponds au commentaire en disant ce qui a changé et résous-le. Si l'auteur a écarté le commentaire, réponds avec sa raison et résous-le.

## 8. Mettre à jour la doc technique

À la clôture d'un epic, l'Architect te crée « Mettre à jour la doc technique ». Lance `doc-maintenance` sur la documentation développeur du dépôt (`README`, `docs/`) pour l'aligner sur le code fusionné. Commite sur une branche, ouvre une pull request et assigne la revue au QA Reviewer. Après fusion, republie le Guide développeur.
