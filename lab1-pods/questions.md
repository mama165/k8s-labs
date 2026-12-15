# Lab 1 - Le pod

Lance d'abord `.\setup.ps1` depuis ce dossier. Chaque question travaille dans son propre
namespace (`q1`, `q2`...). Pense a `-n qX` dans tes commandes, ou change de namespace par
defaut avec `k config set-context --current --namespace=qX`.

- Verifier : `.\check.ps1` (tout) ou `.\check.ps1 q4` (une question)
- Recommencer une question : `.\reset.ps1 q4`

Les questions 2 et 7 demandent une reponse : note-la, on la verifiera ensemble.

---

## Question 1 - Ton premier pod (namespace q1)

Cree, avec une **commande imperative** (sans fichier YAML), un pod nomme `web` qui utilise
l'image `nginx:1.27`. Verifie ensuite qu'il est `Running`.

## Question 2 - Observer (namespace q2)

Trois pods existent deja dans `q2`. Reponds, avec les commandes que tu veux :

1. Combien de pods y a-t-il, et dans quel etat sont-ils ?
2. Quelle image utilise le pod `bravo` ?
3. Quels pods portent le label `tier=front` ? (une seule commande)
4. Sur quel noeud tourne `alpha`, et quelle est son adresse IP ?

## Question 3 - Le YAML (namespace q3)

1. **Genere** (sans le creer) le manifeste d'un pod `api`, image `httpd:2.4`, avec le
   label `app=api`, et enregistre-le dans un fichier `q3-api.yaml` dans ce dossier.
2. Modifie le fichier pour declarer le port du conteneur, `containerPort: 80`.
   Si tu ne sais plus ou le placer : `k explain pod.spec.containers.ports`.
3. Cree le pod a partir du fichier.

## Question 4 - Il ne demarre pas (namespace q4)

Le pod `broken` ne demarre pas.

1. Quel est son etat, et quelle est la cause exacte ? Trouve le message precis.
2. Corrige-le pour qu'il utilise `nginx:1.27`.

## Question 5 - Il redemarre en boucle (namespace q5)

Le pod `crash` redemarre sans arret.

1. Quel est son etat ? Combien de fois a-t-il redemarre ?
2. Trouve **pourquoi** il plante. Indice : que dit le programme lui-meme ?
3. Corrige-le en lui donnant la variable d'environnement `CONFIG=prod`.
   Attention : essaie d'abord `k edit`. Que se passe-t-il, et pourquoi ?

## Question 6 - Deux conteneurs, un pod (namespace q6)

1. Cree un pod `duo` avec **deux conteneurs** :
   - `web` : image `nginx:1.27`
   - `outil` : image `busybox:1.36`, commande `sleep 3600`
2. Entre dans le conteneur `outil` et lance `wget -qO- http://localhost`.
   Qu'obtiens-tu ? Pourquoi est-ce que `localhost` fonctionne ici ?

## Question 7 - Comprendre (sans commande, ou presque)

1. Supprime le pod `web` de `q1`. Revient-il tout seul ? Pourquoi ?
2. Dans quel conteneur Docker de ta machine ton pod `alpha` tourne-t-il reellement ?
3. Bonus : entre dans le noeud (`docker exec -it lab-control-plane bash`) et retrouve
   les conteneurs de tes pods avec `crictl ps`.
