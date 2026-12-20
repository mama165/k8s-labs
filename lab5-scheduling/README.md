# Lab 5 - Ordonnancement et ressources

Prerequis : Docker Desktop demarre ("Engine running").

1. Preparer le lab : `.\setup.ps1`
   (garde le cluster a deux noeuds, supprime les namespaces des labs precedents, remet le lab 5 a zero ;
   relancable a tout moment)
2. Suivre `questions.md`
3. Verifier : `.\check.ps1` (le check observe la stabilite pendant 30 secondes)

Regle du lab : chaque correction doit aussi etre reportee dans les fichiers de `manifests/`,
puis committee. Le check compare le cluster avec le depot.
Les corrections qui ne sont pas dans les manifestes (par exemple une modification faite directement
sur un noeud) ne sont pas visibles par `kubectl diff` : note-les quand meme dans ta reponse.
