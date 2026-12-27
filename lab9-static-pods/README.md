# Lab 9 - Pods statiques du control plane

Prerequis : Docker Desktop demarre ("Engine running").

1. Preparer le lab : `.\setup.ps1`
   Reutilise le cluster 'lab' s'il existe, sinon le cree. Remet le control plane dans son etat d'origine,
   supprime les namespaces lab7, lab8 et lab9, puis installe la panne. Relancable a tout moment :
   c'est aussi ton filet de securite si tu casses le control plane en cherchant.
2. Suivre `questions.md`
3. Verifier : `.\check.ps1`

Regle du lab : la panne est sur le noeud control plane, pas dans le depot. Pour y entrer :
`docker exec -it lab-control-plane bash`.
Les changements faits sur le noeud ne sont pas visibles par `kubectl diff` : note ta correction
(fichier, ligne, avant, apres) dans ta reponse a la question 4.

Interdit pour ce lab : lire le dossier `/var/lib/lab9` sur le noeud (c'est la sauvegarde utilisee par le setup).
