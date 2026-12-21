# Lab 6 - Noeud et kubelet

Prerequis : Docker Desktop demarre ("Engine running").

1. Preparer le lab : `.\setup.ps1`
   (garde le cluster a deux noeuds, supprime les namespaces des labs precedents, remet le lab 6 a zero ;
   relancable a tout moment)
2. Suivre `questions.md`
3. Verifier : `.\check.ps1`

Regle du lab : chaque correction doit aussi etre reportee dans les fichiers de `manifests/` ou `static/`,
puis committee. Le check compare le cluster avec le depot pour `manifests/` seulement.
Les changements faits directement sur le noeud (fichiers, services) ne sont pas visibles par `kubectl diff` :
note-les dans ta reponse.
