# Lab 9 - Pods statiques du control plane

## Le ticket

> "Depuis la maintenance de cette nuit sur le control plane, on deploie `app9`, mais ses pods ne demarrent
> jamais. Les pods deja en place tournent toujours. Personne n'a touche a l'application."

Une seule panne. Ne modifie ni `setup.ps1` ni `check.ps1`.

## Diagnostic

**Question 1.** Dans quel etat sont les pods de `app9` ? Que disent leurs evenements, et qu'est-ce qui
manque pour qu'ils demarrent ? Quel composant du cluster est responsable de cette etape ?

**Question 2.** Liste les pods de `kube-system`. Lesquels sont des pods statiques, et comment le
reconnais-tu (nom, proprietaire, annotations) ? Lequel ne va pas bien ?

**Question 3.** Ou le kubelet du control plane va-t-il chercher les manifestes des pods statiques ?
Retrouve ce chemin dans sa configuration plutot que de le connaitre par coeur.

**Question 4.** Pour la panne : note le symptome, la commande qui t'a mis sur la piste,
la cause, et la correction (fichier, ligne, avant, apres).

## Correction

**Question 5.** Corrige la panne sur le noeud. Combien de temps le kubelet met-il a prendre en compte
ta modification, et comment le vois-tu ? Le lab est valide quand `.\check.ps1` n'affiche que des `[OK]`.

## Comprendre

**Question 6.** Que se passe-t-il si tu fais `kubectl delete pod` sur un pod statique ? Et `kubectl edit` ?
Pourquoi ?

**Question 7.** Avant de modifier un manifeste statique, beaucoup font une copie de sauvegarde.
Ou la mets-tu, et ou surtout pas ? Pourquoi ?

**Question 8.** Si c'etait `kube-apiserver` qui etait en panne, quelles commandes ne marcheraient plus,
et comment ferais-tu pour lire les logs du conteneur malgre tout ?
