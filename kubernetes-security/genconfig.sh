#!/bin/bash

SERVER=$(kubectl config view -o jsonpath='{.clusters[0].cluster.server}')
CA=$(kubectl config view -o jsonpath='{.clusters[0].cluster.certificate-authority}')

kubectl -n homework create token cd --duration=24h > token

cat <<EOF > kubeconfig.yaml
apiVersion: v1
kind: Config
clusters:
  - name: homework-cluster
    cluster:
      server: ${SERVER}
      certificate-authority: ${CA}
users:
  - name: cd
    user:
      tokenFile: ./token
contexts:
  - name: cd-context
    context:
      cluster: homework-cluster
      user: cd
      namespace: homework
current-context: cd-context
EOF
