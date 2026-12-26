# Lab 8 - Stockage : volumes, PVC, PV et StorageClass

Prerequis : Docker Desktop demarre ("Engine running").

1. Preparer le lab : `.\setup.ps1`
   Reutilise le cluster 'lab' s'il existe, sinon le cree. Supprime les namespaces lab7 et lab8 et le PV `pv-archive8`,
   puis remet le lab 8 a zero. Relancable a tout moment.
2. Suivre `questions.md`
3. Verifier : `.\check.ps1`

Regle du lab : chaque correction doit aussi etre reportee dans `manifests/`, puis committee.
Une ressource dont le champ ne peut pas changer (un PVC deja cree, par exemple) se supprime puis se recree :
dis-le dans ta reponse.
Le check compare le cluster avec le depot.
