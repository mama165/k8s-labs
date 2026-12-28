# Lab 10 - Application Go conteneurisee (format entretien, 30 minutes)

## Le ticket

> "On vient de livrer `statusd`, notre petit service qui surveille nos dependances (`app/main.go`).
> Il doit repondre sur `/status` que tout va bien. Depuis la mise en production, il est indisponible.
> Tu as 30 minutes."

Plusieurs pannes, en chaine : en reparer une peut en faire apparaitre une autre.
Elles peuvent se trouver dans l'image, dans Kubernetes ou dans le code Go.

## Consignes

- Lance le chrono a la fin du setup et tiens-toi aux 30 minutes.
- **Pense a voix haute**, comme en entretien : ce que tu observes, l'hypothese que tu en tires,
  la commande qui va la confirmer ou l'infirmer.
- Note chaque panne au fil de l'eau : symptome, commande qui t'a mis sur la piste, cause, correction.
- Le lab est valide quand `.\check.ps1` n'affiche que des `[OK]`.

## Post-mortem (apres le chrono)

**Question 1.** Pour chaque panne, en deux phrases : la cause, et comment on l'aurait evitee
(test, revue, valeur par defaut, outil...).

**Question 2.** Laquelle des pannes aurait pu passer inapercue en local, sur ton poste, et pourquoi ?

**Question 3.** Le pod etait-il `Running` a un moment sans que le service fonctionne ? Qu'est-ce que
ca dit du role de la readinessProbe par rapport a la livenessProbe ?

**Question 4.** Resume l'incident en trois phrases, comme si tu l'expliquais a ton manager.
