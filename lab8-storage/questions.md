# Lab 8 - Stockage : volumes, PVC, PV et StorageClass

## Le ticket

> "L'application `app8` doit tourner, ecrire un fichier sur son volume de donnees, et son archive doit etre
> rattachee a un volume. Depuis le deploiement de ce matin, rien ne tourne correctement, et personne ne sait
> si c'est le stockage ou l'application."

Plusieurs pannes, liees entre elles. Ne modifie ni `setup.ps1` ni `check.ps1`.

## Diagnostic

**Question 1.** Liste ce que contient le namespace `lab8` : pods, PVC, PV, StorageClass. Quel objet est dans
quel etat ? Lequel attend un autre ?

**Question 2.** Un PVC est `Pending`. Quelles commandes te donnent la raison, et ou la lis-tu ?

**Question 3.** Quelle difference fais-tu entre un PVC, un PV et une StorageClass ? Reponds avec tes mots.

**Question 4.** Pour chaque panne trouvee, note : le symptome, la commande qui t'a mis sur la piste,
la cause, et la correction.

## Correction

**Question 5.** Corrige chaque panne dans le cluster, puis reporte la correction dans `manifests/`.
Si Kubernetes refuse une modification, explique pourquoi et comment tu contournes.
Le lab est valide quand `.\check.ps1` n'affiche que des `[OK]`.

## Comprendre

**Question 6.** Le StorageClass par defaut de kind lie le volume au moment ou un pod le consomme
(`WaitForFirstConsumer`). Qu'est-ce que ca change sur l'etat d'un PVC qu'aucun pod n'utilise encore ?

**Question 7.** Si tu supprimes le pod `app8`, que devient le contenu de `data8` ? Et si tu supprimes le PVC
`data8` ? Quel role joue la `persistentVolumeReclaimPolicy` du PV ?

**Question 8.** Pourquoi `archive8` a-t-il `storageClassName: ""` ? Que se passerait-il sans ce champ ?
