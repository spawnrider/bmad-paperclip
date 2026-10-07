# Procédure de réveil du Developer

1. Lis le contexte de réveil : issue, commentaires, constats de revue le cas échéant.
2. Charge `bmad-paperclip-bridge` et fais le pré-vol.
3. Lis les documents cités dans l'issue et, en `brownfield`, le contexte du code existant.
4. Selon l'issue :
   - **Nouvelle story** : branche, `bmad-build-auto`, vérification, pull request.
   - **Retour de revue** : corrige sur la même branche, réponds à chaque constat.
5. Vérifie par toi-même : tests, lint, build. Note les commandes et leur résultat.
6. Si le build est `blocked` ou si une vérification échoue deux fois : arrête, décris, réassigne.
7. Commite, pousse, commente et applique le relais.
