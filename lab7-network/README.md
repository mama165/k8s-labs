# Lab 7 - Reseau : NetworkPolicies

Prerequis : Docker Desktop demarre ("Engine running"), acces internet (Calico est telecharge au premier lancement).

1. Preparer le lab : `.\setup.ps1`
   Si le cluster 'lab' n'utilise pas Calico, il est recree : tout son contenu est perdu.
   Le premier lancement est plus long (creation du cluster, telechargement de Calico).
   Relancable a tout moment pour repartir de l'etat initial.
2. Suivre `questions.md`
3. Verifier : `.\check.ps1`

Regle du lab : chaque correction doit aussi etre reportee dans `manifests/`, puis committee.
Le check compare le cluster avec le depot.
