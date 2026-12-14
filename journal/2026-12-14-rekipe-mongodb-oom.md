# Stabilisation mémoire de MongoDB Rekipe sur KOVH

## Contexte

Le 14 décembre 2026, le pod `mongodb-rekipe` en namespace `karned` a subi des
redémarrages répétés. Le dernier état de terminaison relevé était `OOMKilled`
(code 137). Les API Rekipe ont alors exposé des `ServerSelectionTimeoutError`
MongoDB, des réponses `500` et des annulations client autour de 10 secondes.

L'overlay KOVH limitait le conteneur à 256 MiB alors que MongoDB/WiredTiger
utilise un cache de 256 MiB. Cette enveloppe ne laisse pas de marge pour le
processus, les connexions et les pointes de charge.

## Décision

Augmenter uniquement le profil de ressources KOVH de MongoDB Rekipe :

- requête mémoire : `512Mi` ;
- limite mémoire : `1Gi` ;
- CPU inchangé (`50m` demandé, `200m` limité).

Le chart conserve une stratégie `Recreate`, nécessaire pour un pod unique
utilisant un PVC Cinder `ReadWriteOnce`. Le déploiement provoque donc une courte
indisponibilité contrôlée de MongoDB, plutôt qu'un second pod impossible à
attacher au même volume.

## Validation attendue après synchronisation Argo CD

1. `mongodb-rekipe` est `Ready` et le compteur de redémarrages reste stable.
2. Aucun nouvel événement `OOMKilled`, `BackOff` ou échec de readiness MongoDB.
3. Les API Recipe, Shopping, Meal Planner et Ingredient Enrichment ne génèrent
   plus de `ServerSelectionTimeoutError` ni de `500` liés à MongoDB.
4. Le contrôle public authentifié ne produit plus d'annulations client à 10 s.

## Retour arrière

Revenir au commit précédent dans le dépôt GitOps ; Argo CD restaure alors les
ressources antérieures. Ce retour arrière réintroduirait cependant le risque
OOM confirmé, il ne doit être utilisé qu'en cas de régression avérée.
