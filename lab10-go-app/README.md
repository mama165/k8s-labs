# Lab 10 - Application Go conteneurisee (format entretien, 30 minutes)

Prerequis : Docker Desktop demarre ("Engine running"), et le control plane sain (lab 9 termine).

1. Preparer le lab : `.\setup.ps1`
   Reutilise le cluster 'lab', nettoie les labs precedents, construit l'image `statusd:lab10` depuis `app/`,
   la charge dans kind, puis deploie `manifests/`. Le chrono demarre a la fin du setup.
2. Suivre `questions.md`
3. Verifier : `.\check.ps1` (il affiche aussi le temps ecoule)

Ce qu'il faut savoir sur la chaine de construction :
- l'image est construite avec `docker build -t statusd:lab10 app`
- elle est chargee dans les noeuds avec `kind load docker-image statusd:lab10 --name lab`
- le Deployment l'utilise avec `imagePullPolicy: IfNotPresent` : apres une reconstruction,
  il faut recharger l'image dans kind puis redemarrer les pods

Regle du lab : toute correction se fait dans le depot (`app/` ou `manifests/`), puis est appliquee au cluster.
Ne modifie ni `setup.ps1` ni `check.ps1`.
Pour repartir de l'etat initial : `git restore lab10-go-app`, puis relance `.\setup.ps1`.
