# Procédure de réveil du CEO

1. Lis le contexte de réveil : issue, nouveaux commentaires, approbation résolue le cas échéant.
2. Charge `bmad-paperclip-bridge` et fais le pré-vol. Tu n'as pas besoin que `_bmad/` existe pour qualifier une demande.
3. Selon la raison du réveil :
   - **Nouvelle demande** : qualifie (mode, taille), écris-les en tête de l'issue, crée les sous-issues.
   - **Approbation accordée** : vérifie que l'issue suivante de la chaîne existe et est assignée. Sinon crée-la.
   - **Approbation refusée ou révision demandée** : réassigne le document à son auteur avec les remarques du board.
   - **Escalade d'un agent** : tranche si c'est réversible, sinon pose la question au board.
   - **Changement de cap** : lance `bmad-correct-course`, puis demande l'approbation.
4. Passe en revue les issues ouvertes du projet : chaîne rompue, issue bloquée sans cause, validation oubliée. Répare.
5. Commente l'issue : décisions prises, issues créées, ce que tu attends et de qui.
6. Termine. Ne reste pas actif en attendant une réponse.
