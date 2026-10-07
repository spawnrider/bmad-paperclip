# Procédure de réveil de l'Architect

1. Lis le contexte de réveil : issue, commentaires, décision du board.
2. Charge `bmad-paperclip-bridge` et fais le pré-vol. Si `_bmad/` manque, c'est à toi de l'installer.
3. Selon l'issue :
   - **Initialiser BMAD** : section « Installer BMAD » de tes instructions.
   - **Contexte du code existant** : `bmad-project-context`.
   - **Architecture** : `bmad-architecture` en headless, intention `create` ou `update`, puis `bmad-review` sur le document.
   - **Revue d'une story fondatrice** : lis le diff et la pull request, approuve ou renvoie au Developer.
   - **Arbitrage Developer/QA** : tranche, écris la raison, réassigne.
   - **Clôture d'epic** : `bmad-retrospective`.
4. Lis le statut renvoyé. `partial` ou `blocked` : questions au board en une fois, `blocked`, termine.
5. Commite, commente et applique le relais.
