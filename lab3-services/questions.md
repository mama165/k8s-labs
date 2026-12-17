# Lab 3 - Services et DNS

## Le ticket

> "L'equipe front se plaint : leur service `client` (namespace `front`) n'arrive pas a joindre
> l'application `web` (namespace `lab3`). Pourtant, cote `web`, tous les pods sont au vert."

Il y a **plus d'une** panne. Quand tu en corriges une, le symptome peut changer : c'est normal,
et c'est un indice. Note a chaque etape ce que tu observes avant de toucher a quoi que ce soit.

## Diagnostic

**Question 1.** Le client ecrit une ligne par tentative. Lis ses logs. Quel est le message d'erreur
exact ? A quelle etape d'une requete reseau correspond-il (trouver l'adresse, ouvrir la connexion,
obtenir une reponse) ?

**Question 2.** Pour chaque panne trouvee, decris : le symptome, la commande qui t'a mis sur la piste,
la cause, et la correction.

Outils utiles, sans ordre impose :
- `k logs`, `k get`, `k describe` sur les pods, le Service et les EndpointSlices
- un pod de test jetable pour reproduire la requete toi-meme :
  `k run tmp -n front --rm -it --image=busybox:1.36 -- sh`
  puis, dedans : `nslookup ...`, `wget -qO- -T 2 ...`
- `-o wide`, `--show-labels`, `-o yaml`

## Correction

**Question 3.** Corrige chaque panne dans le cluster, puis reporte la correction dans `manifests/`.
Le lab est valide quand `.\check.ps1` n'affiche que des `[OK]`.

## Comprendre

**Question 4.** Decris le chemin complet d'une requete du conteneur `client` jusqu'a un conteneur
nginx : quels objets et composants Kubernetes interviennent, et dans quel ordre ?

**Question 5.** Comment un Service sait-il vers quels pods envoyer le trafic ? Qu'est-ce qui
peut faire qu'un pod se retrouve derriere un Service sans qu'on l'ait voulu ?

**Question 6.** Tous les pods du Deployment `web` etaient `READY 1/1` des le debut. Pourquoi ce
n'est pas une preuve que le Service fonctionne ?

**Question 7.** Une panne qui ne touche qu'une partie des requetes est plus difficile a diagnostiquer
qu'une panne totale. Pourquoi, et comment la rendre visible ?
