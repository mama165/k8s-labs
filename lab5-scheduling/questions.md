# Lab 5 - Ordonnancement et ressources

## Le ticket

> "Depuis la mise a jour de ce matin, le service `catalogue` et le service `paiement` (namespace
> `lab5`) ne sont plus disponibles. Le code n'a pas change. Le cluster a sans doute un probleme."

Comme aux labs 3 et 4, il y a **plus d'une** panne, et elles sont liees : corriger l'une peut
faire apparaitre la suivante. Ne modifie ni `setup.ps1` ni `check.ps1`.

## Diagnostic

**Question 1.** Dans quel etat sont les pods de chaque service ? A quelle etape du cycle de vie
un pod qui n'a pas de noeud s'arrete-t-il, et que signifie `Pending` a ce moment-la ?

**Question 2.** Pour chaque panne trouvee, note : le symptome (`STATUS`, messages d'evenements),
la commande qui t'a mis sur la piste, la cause, et la correction.

Outils utiles, sans ordre impose :
- `k get po -o wide`, `k get po -w`
- `k describe po` (section `Events`, en bas), `k get events --sort-by=.lastTimestamp`
- `k describe node lab-worker` et `k get nodes -o wide` (capacite, taints, labels)
- `k get node --show-labels`, `k get deploy -o yaml`

## Correction

**Question 3.** Corrige chaque panne dans le cluster, puis reporte la correction dans `manifests/`.
Le lab est valide quand `.\check.ps1` n'affiche que des `[OK]`.

## Comprendre

**Question 4.** Qui decide sur quel noeud un pod est place, et sur quels criteres ? Cite au moins
trois criteres que le scheduler regarde avant de placer un pod.

**Question 5.** Que signifie un evenement du type "untolerated taint" ? Quelle est la difference
entre un taint sur un noeud et un `nodeSelector` sur un pod ?

**Question 6.** Quelle est la difference entre `requests` et `limits` ? Lequel le scheduler utilise-t-il
pour decider du placement, et lequel le noyau utilise-t-il pour tuer un conteneur qui depasse sa
memoire ?

**Question 7.** Un pod est en `Pending` depuis plusieurs minutes. Comment savoir si la cause est une
contrainte de placement, une ressource insuffisante, ou autre chose, sans rien modifier ?
