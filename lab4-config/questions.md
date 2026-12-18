# Lab 4 - Configuration, secrets et sondes

## Le ticket

> "On vient de livrer `api` (namespace `lab4`), un petit service qui lit sa configuration et un mot
> de passe au demarrage, puis sert une page sur le port 8080. Il ne demarre jamais correctement.
> Le code n'a pas change depuis la recette : c'est forcement l'infra."

Comme au lab 3, il y a **plus d'une** panne, et le symptome change a chaque correction.
Interdiction de modifier le script de demarrage de l'application (le bloc `command`) :
le ticket dit que le code est bon, et c'est vrai.

## Diagnostic

**Question 1.** Avant de toucher a quoi que ce soit : dans quel etat sont les pods ? Qu'est-ce que
cet etat te dit sur l'etape du demarrage qui bloque (planification, image, configuration,
execution, sondes) ?

**Question 2.** Pour chaque panne trouvee, note : le symptome (`STATUS`, `RESTARTS`, message),
la commande qui t'a mis sur la piste, la cause, et la correction.

Outils utiles, sans ordre impose :
- `k get po`, `k get po -w`, `k describe po` (sections `State`, `Last State`, `Events`)
- `k logs` et `k logs --previous`
- `k get cm`, `k get secret`, `-o yaml`
- `k exec ... -- ls ...`, `k exec ... -- env` (quand le conteneur tourne)

## Correction

**Question 3.** Corrige chaque panne dans le cluster, puis reporte la correction dans `manifests/`.
Le lab est valide quand `.\check.ps1` n'affiche que des `[OK]`.

## Comprendre

**Question 4.** Quelle est la difference entre `CreateContainerConfigError` et `CrashLoopBackOff` ?
Qui detecte le probleme dans chaque cas, et a quel moment ?

**Question 5.** Quand un conteneur redemarre, que t'apprennent `Last State`, `Exit Code` et
`k logs --previous` ? Que signifient les codes de sortie 1 et 137 ?

**Question 6.** Une ConfigMap peut etre donnee a un pod comme variable d'environnement ou comme
fichier monte. Si on modifie la ConfigMap apres le demarrage, que voit le pod dans chaque cas ?

**Question 7.** Une valeur de Secret est-elle chiffree ? Que montre `k get secret -o yaml`,
et qu'est-ce que ca implique pour la securite ?

**Question 8.** Pourquoi augmenter simplement les delais d'une sonde n'est pas toujours la meilleure
correction quand une application demarre lentement ? Quelle autre option existe ?
