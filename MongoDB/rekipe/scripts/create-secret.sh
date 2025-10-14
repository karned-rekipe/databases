kubectl create secret generic mongodb-server-rekipe-secret -n karned \
  --from-literal=mongodb-root-password="supermotdepasse" \
  --from-literal=mongodb-password="autresupermotdepasse"
