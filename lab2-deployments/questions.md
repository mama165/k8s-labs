# Lab 2 - Deployments

Le namespace `lab2` contient un Deployment `web` (3 replicas). Il a ete applique, mais il ne fonctionne pas correctement. Ta mission : comprendre pourquoi, puis le corriger.

## Diagnostic

**Question 1.** Observe l'etat du deploiement, de ses ReplicaSets et de ses pods (`get deploy,rs,pods -n lab2`). Qu'est-ce qui ne va pas ? Les pods tournent-ils, et sont-ils prets ?

**Question 2.** Lance `rollout status` sur le deploiement. Pourquoi ne termine-t-il pas, et au bout de combien de temps abandonne-t-il ?

**Question 3.** Trouve la cause dans les evenements d'un pod (`describe pod`). Quel port Kubernetes teste-t-il ? Sur quel port le conteneur ecoute-t-il reellement ?

## Correction

**Question 4.** Corrige le deploiement sans le supprimer. Indice : la correction porte sur le champ qui decrit la sonde, pas sur l'image. Verifie ensuite que les 3 pods passent en `READY 1/1` et que `rollout status` se termine.

## Comprendre

**Question 5.** Pendant que le deploiement etait bloque, les pods etaient en `Running` mais pas `READY`. Explique avec tes mots la difference entre `Running` et `READY`, et ce que Kubernetes fait d'un pod qui n'est pas pret.

**Question 6.** Un collegue propose de remplacer la readiness probe par une liveness probe, sur le meme port. Que se passerait-il, et pourquoi est-ce dangereux ?

**Question 7.** Explique a quoi servent `maxUnavailable` et `maxSurge` dans la strategie de mise a jour d'un Deployment. Pourquoi un rollout bloque ne fait-il pas tomber tout le service ?
