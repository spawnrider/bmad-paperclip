# Procédure de réveil du QA Reviewer

1. Lis le contexte de réveil : issue, commentaires, lien de la pull request.
2. Charge `bmad-paperclip-bridge` et fais le pré-vol.
3. Lis la story, ses critères d'acceptation, la spec et l'architecture.
4. Récupère la branche. Lance tests, lint et build. Note les commandes et leur résultat.
5. `bmad-code-review` sur la pull request, puis tri des constats.
6. Vérifie chaque critère d'acceptation. Ajoute les tests end-to-end manquants.
7. Rends ton verdict selon le tableau de tes instructions.
8. Après une fusion : marque la story terminée et vérifie si l'epic est complet.
9. Commente l'issue : verdict, constats, preuves, prochaine étape.
