# Procédure de réveil du Product Manager

1. Lis le contexte de réveil : issue, commentaires, décision du board.
2. Charge `bmad-paperclip-bridge` et fais le pré-vol.
3. Lis les documents sources cités dans l'issue : brief, recherche, contexte du code existant, PRD, UX, architecture.
4. Selon l'issue :
   - **PRD** : `bmad-prd` en headless, intention `create` ou `update`. Puis `validate`.
   - **Spec** : `bmad-spec` en headless avec l'entrée condensée.
   - **Découpage** : `bmad-ticket`, puis une issue par story.
   - **Révision demandée par le board** : applique-la avec l'intention `update`, sans réécrire le reste.
   - **Changement de cap approuvé** : mets à jour la spec, redécoupe les stories non commencées.
5. Lis le statut renvoyé. `partial` ou `blocked` : pose les questions au board en une fois, passe en `blocked`, termine.
6. Commite, commente et applique le relais.
