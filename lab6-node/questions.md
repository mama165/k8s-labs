# Lab 6 - Noeud et kubelet

## Le ticket

> "Ce matin, le worker ne repond plus et l'application `web6` (namespace `lab6`) est indisponible.
> Un agent systeme doit aussi tourner sur ce worker, mais il n'apparait pas. Personne ne sait ce qui a change."

Plusieurs pannes, liees entre elles, et tu n'as acces au noeud que par `docker exec` (le noeud
kind est un conteneur Docker). Ne modifie ni `setup.ps1` ni `check.ps1`.

## Diagnostic

**Question 1.** Quel est l'etat du noeud lab-worker vu depuis l'API ? Depuis combien de temps,
et quelle condition le dit (`Ready`, `Reason`, `Message`) ?

**Question 2.** Quel composant est responsable de dire a l'API que le noeud est vivant ? Qu'est-ce
qui se passe cote API quand ce composant se tait trop longtemps ?

**Question 3.** Sur le noeud, comment verifier l'etat de ce composant, et comment lire ses journaux ?
(Indice : le noeud est un conteneur systemd ; cherche `systemctl` et `journalctl` dans `docker exec`.)

**Question 4.** Pour chaque panne trouvee, note : le symptome, la commande qui t'a mis sur la piste,
la cause, et la correction.

## Correction

**Question 5.** Corrige chaque panne, puis reporte les changements versionnes dans `manifests/` ou `static/`.
Le lab est valide quand `.\check.ps1` n'affiche que des `[OK]`.

## Comprendre

**Question 6.** Qu'est-ce qu'un pod statique, d'ou vient-il, et pourquoi l'API ne peut-elle pas le supprimer
directement ? Qu'est-ce que le pod miroir ?

**Question 7.** Un pod en `Pending` ou en `Unknown` sur un noeud `NotReady` : qu'est-ce qui le fait finalement
partir, et au bout de combien de temps (indice : tolerations par defaut) ?
