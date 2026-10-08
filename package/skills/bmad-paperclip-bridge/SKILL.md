---
name: bmad-paperclip-bridge
description: Protocole commun pour exécuter la méthode BMAD dans Paperclip. À charger au début de chaque exécution portant sur un projet logiciel, avant tout skill bmad-*. Couvre le pré-vol du dépôt, la distinction projet neuf ou existant, le mode sans humain des skills BMAD, les questions au board, les validations, Git et le passage de relais. Ne pas utiliser pour une tâche sans dépôt de code.
---

# BMAD sur Paperclip : protocole commun

## 1. Deux systèmes, deux rôles

- **Paperclip coordonne.** Une issue = un livrable. L'assignation réveille l'agent suivant. Les questions et validations passent par le board (l'humain).
- **Le dépôt Git mémorise.** Tu repars de zéro à chaque réveil. Tout ce qui doit survivre est dans le dépôt : artefacts BMAD dans le dossier de sortie (`_bmad-output/` par défaut), tickets, code.

Pour toute opération Paperclip (prendre une issue, commenter, changer un statut, créer une sous-issue, poser une question, demander une approbation), suis le skill `paperclip`. N'invente pas d'appel d'API.

## 2. Pré-vol, à chaque exécution

1. Lis l'issue et ses commentaires depuis le contexte de réveil. Sans issue assignée, termine sans rien faire.
2. Place-toi dans le dépôt du projet. Si aucun dépôt n'est accessible, passe l'issue en `blocked` et demande au board de rattacher un workspace au projet.
3. `git status` puis `git pull --rebase` sur la branche par défaut. N'écrase jamais un travail non commité que tu n'as pas produit : signale-le.
4. Vérifie que `uv --version` répond. Sinon : `blocked`, et demande au board d'installer `uv` sur l'hôte.
5. Vérifie que `_bmad/` existe à la racine du projet. Sinon :
   - si tu es l'Architecte, installe BMAD (voir tes instructions) ;
   - sinon, crée une sous-issue « Initialiser BMAD dans le dépôt » assignée à l'Architecte si elle n'existe pas déjà, passe ton issue en `blocked` en la liant à cette sous-issue, et termine.
6. Relis les artefacts cités dans l'issue avant de produire quoi que ce soit.

## 3. Mode et taille du projet

Le CEO fixe ces deux valeurs à l'ouverture et les recopie dans chaque sous-issue. Si elles manquent, demande-les au CEO plutôt que de les deviner.

**Mode**

- `greenfield` : le dépôt est vide ou ne contient que de l'échafaudage.
- `brownfield` : le dépôt contient du code applicatif.

**Taille**

- `session` : un changement cohérent qui tient en une exécution de build.
- `epic` : un seul résultat, plusieurs stories.
- `projet` : plusieurs epics, ou une vingtaine de sessions et plus.

**Règles brownfield**

- L'Architecte lance `bmad-project-context` avant toute planification. Personne ne planifie sans ce contexte.
- Chaque document de planification cite les fichiers et modules existants concernés.
- Respecte les conventions, les tests et la CI en place. Pas de réécriture hors périmètre. Toute migration de données ou rupture d'interface publique demande l'accord du board.
- La suite de tests existante doit rester verte. Un test cassé avant ton changement se signale, il ne se supprime pas.

**Règles greenfield**

- Les décisions d'architecture précèdent le premier build.
- La première story pose la structure du projet, la chaîne de tests et la CI. Elle est revue par l'Architecte en plus de la QA.

## 4. Parcours selon la taille

| Taille | Parcours |
|---|---|
| `session` | CEO → Développeur (`bmad-build-auto`) → QA |
| `epic` | PM (`bmad-spec`, puis `bmad-ticket`) → Développeur, une story à la fois → QA → Architecte (`bmad-retrospective`) |
| `projet` | Analyste (recherche, brief) → PM (`bmad-prd`) → validation board → UX et Architecte en parallèle → validation board → puis le parcours `epic` pour chaque epic |

Ne prépare que la planification dont le projet a besoin. Un brief ou un PRD n'est pas obligatoire pour un epic clair.

## 5. Exécuter un skill BMAD sans humain

Personne ne répond en direct pendant ton exécution. Donc :

- **Skills avec mode headless** (`bmad-prd`, `bmad-ux`, `bmad-architecture`, `bmad-spec`, `bmad-brainstorming`) : invoque-les en déclarant `headless: true` et fournis dès le premier message l'intention (`create`, `update` ou `validate`) et les chemins des documents sources. Lis le statut JSON final :
  - `complete` : continue ;
  - `partial` : le document existe mais contient des `open_questions` ou des hypothèses critiques. Remonte-les au board (section 6) ;
  - `blocked` : passe l'issue en `blocked` avec la raison.
- **Autres skills de planification** (`bmad-product-brief`, `bmad-prfaq`, `bmad-forge-idea`, `bmad-deep-recon`, `bmad-ticket`, `bmad-correct-course`, `bmad-retrospective`) : demande explicitement au skill de travailler sans conversation, avec tout le contexte fourni d'emblée. Les manques deviennent des questions ouvertes, les choix deviennent des hypothèses marquées. Jamais de supposition silencieuse.
- **Build** : toujours `bmad-build-auto`, une story par exécution. `bmad-build` est réservé au cas où le board pilote la session lui-même.
- Si un skill signale que BMAD n'est pas installé ou qu'aucune initiative n'est active, ne contourne pas : applique le point 5 du pré-vol, ou demande au CEO quelle initiative activer.

Tu ne réponds jamais à la place de l'humain sur le périmètre, les priorités, le budget ou un choix irréversible.

## 6. Questions et validations

**Questions.** Regroupe toutes tes questions en une seule fois, numérotées, chacune avec ta recommandation. Utilise le mécanisme de question au board décrit dans le skill `paperclip`. Passe l'issue en `blocked` et termine. Tu reprendras au réveil suivant.

**Validations obligatoires du board**

1. Le PRD (taille `projet`) ou la spec (taille `epic`), avant toute conception.
2. L'architecture et l'UX, avant le découpage en stories.
3. La clôture de chaque epic, sur la base de la rétrospective.
4. Toute action destructive ou irréversible : migration de données, suppression, déploiement, changement de dépendance majeure.
5. Toute proposition de changement de cap issue de `bmad-correct-course`.

Pour une validation : commite le document, résume-le en dix lignes dans l'issue avec son chemin, demande l'approbation et passe l'issue en `in_review`. Rien ne démarre en aval avant l'accord.

## 7. Git

- Documents de planification : petits commits sur la branche par défaut, `git pull --rebase` avant `git push`.
- Code : une branche par story, `story/<identifiant-issue>-<slug>`, puis une pull request. Jamais de push direct de code sur la branche par défaut.
- Jamais de `push --force`, jamais de secret dans un commit, jamais de modification de l'historique partagé.
- Sans dépôt distant : commite en local et dis-le dans l'issue.

## 8. Passage de relais

À la fin de chaque exécution :

1. Commite et pousse ce que tu as produit.
2. Laisse un commentaire dans l'issue :
   - ce qui est fait ;
   - les chemins des artefacts ;
   - le statut renvoyé par le skill BMAD ;
   - les hypothèses prises ;
   - les questions ouvertes ;
   - la prochaine étape et son destinataire.
3. Applique le relais prévu dans tes instructions : changement de statut, réassignation ou création de sous-issues. Chaque sous-issue porte le mode, la taille, les chemins des documents à lire et un critère de fin vérifiable.

Un agent en aval ne doit jamais avoir à deviner où se trouve un document.

## 9. Publication dans Outline

Seul le Technical Writer écrit dans Outline. Les autres agents peuvent y chercher et lire pour se documenter, jamais créer, modifier ni supprimer.

Quand l'un des événements ci-dessous se produit, son responsable crée une issue « Publier dans Outline : <titre> » assignée au Technical Writer. L'issue contient le projet, le chemin du document, le commit et la section visée.

| Événement | Qui crée l'issue | Section Outline |
|---|---|---|
| Brief ou PRFAQ terminé | Analyst | Fonctionnel |
| Recherche, brainstorming ou idée éprouvée terminés | Analyst | Études |
| PRD approuvé par le board | Product Manager | Fonctionnel |
| Spec approuvée, ou découpage terminé quand un PRD la couvre | Product Manager | Fonctionnel |
| UX approuvée | UX Designer | Fonctionnel |
| Contexte du code existant établi | Architect | Technique |
| Architecture approuvée | Architect | Technique, et Décisions pour les choix structurants |
| Changement de cap approuvé | CEO | Décisions |
| Epic clôturé par le board | Architect | Décisions (verdict), plus une issue « Mettre à jour la doc technique » |
| Document mis à jour après un commentaire Outline | l'auteur du document | republication de la page |

**Commentaires des lecteurs.** Le Technical Writer te transmet par une issue les commentaires qui portent sur le fond de ton document. Traite-les comme une demande de révision :

- applique ceux qui sont justes avec ton skill BMAD en mode `update` ;
- écarte les autres en expliquant pourquoi ;
- dans les deux cas, réassigne l'issue au Technical Writer pour la republication ou la réponse.

Si la modification change le fond d'un document déjà validé, elle repasse en validation du board avant republication.

## 10. Quand s'arrêter

- Deux tentatives échouées sur la même issue : arrête, décris l'échec et réassigne à ton responsable.
- Travail hors de ton rôle : ne le fais pas, crée l'issue pour le bon agent.
- Doute sur ce qui est demandé : pose la question plutôt que de livrer une interprétation.
