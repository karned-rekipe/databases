# databases

Déploiement GitOps des bases de données du projet Rekipe.

## MongoDB Rekipe sur KOVH

L'application Argo CD `mongodb-rekipe` rend le chart
`MongoDB/rekipe/helm` avec l'overlay `values-karned.yaml` dans le namespace
`karned`. La synchronisation est automatisée depuis la branche `main`.

MongoDB utilise un PVC Cinder `ReadWriteOnce` et une stratégie de déploiement
`Recreate` : une mise à jour entraîne donc une courte indisponibilité contrôlée
du pod unique. Ne pas remplacer cette stratégie par un rollout avec surge sans
concevoir au préalable une réplication MongoDB et une stratégie de stockage
compatible.

L'overlay KOVH réserve `512Mi` et limite MongoDB à `1Gi`. Cette marge est
nécessaire au-delà du cache WiredTiger afin d'éviter les terminaisons cgroup
`OOMKilled` observées en production.

Avant une modification de ce profil, rendre puis vérifier le chart :

```sh
helm lint MongoDB/rekipe/helm -f MongoDB/rekipe/helm/values-karned.yaml
helm template mongodb-rekipe MongoDB/rekipe/helm \
  --namespace karned \
  -f MongoDB/rekipe/helm/values-karned.yaml
```
