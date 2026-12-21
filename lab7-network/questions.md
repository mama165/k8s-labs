# Lab 7 - Reseau : NetworkPolicies

## Le ticket

> "Le client `client7` doit pouvoir appeler l'API `api7`, et personne d'autre ne doit atteindre la base `db7`.
> Depuis ce matin, l'appel au client ne fonctionne plus, et on a un doute sur la base."

Plusieurs pannes, liees entre elles. Ne modifie ni `setup.ps1` ni `check.ps1`.

## Diagnostic

**Question 1.** Depuis `client7`, tente d'appeler `api7` et `db7` par leur nom de Service. Quelle est la
difference entre un refus et un timeout ? Qu'est-ce que ca te dit sur la couche concernee ?

**Question 2.** Quelles NetworkPolicies s'appliquent a un pod donne ? Comment verifier, pour `api7`,
quels pods ont le droit d'entrer, et sur quel port ?

**Question 3.** Pour chaque panne trouvee, note : le symptome, la commande qui t'a mis sur la piste,
la cause, et la correction.

## Correction

**Question 4.** Corrige chaque panne dans le cluster, puis reporte la correction dans `manifests/`.
Le lab est valide quand `.\check.ps1` n'affiche que des `[OK]`.

## Comprendre

**Question 5.** Une NetworkPolicy qui ne selectionne aucun pod ne fait rien. Une NetworkPolicy qui selectionne
un pod sans regle d'entree : que se passe-t-il pour le trafic entrant ?

**Question 6.** Pourquoi le Service `api7` peut-il ne pas router vers son pod, alors que le pod tourne
et repond sur son IP ? Comment le voir sans toucher a rien ?

**Question 7.** Pourquoi ce lab a-t-il besoin d'un CNI comme Calico, et pas de celui par defaut de kind ?
Qu'est-ce qui se passerait avec le CNI par defaut ?
