#!/bin/bash
# extract-lab.sh

EXPORT_DIR="terraform"
mkdir -p $EXPORT_DIR/{manifests/argocd,values,apps}

echo "📦 Extraindo valores do Helm Prometheus..."
helm get values kube-prometheus -n monitoring --all > $EXPORT_DIR/values/prometheus-values.yaml

echo "📦 Extraindo valores do Ingress..."
helm get values ingress-nginx -n ingress-nginx --all > $EXPORT_DIR/values/ingress-values.yaml 2>/dev/null

echo "📦 Extraindo manifests do ArgoCD..."
kubectl get namespace argocd -o yaml > $EXPORT_DIR/manifests/argocd/namespace.yaml

# Recursos namespaced
for resource in deployment service configmap secret serviceaccount role rolebinding; do
  kubectl get $resource -n argocd -o yaml > $EXPORT_DIR/manifests/argocd/${resource}s.yaml 2>/dev/null
done

# Cluster-scoped resources
for resource in clusterrole clusterrolebinding; do
  kubectl get $resource -l app.kubernetes.io/part-of=argocd -o yaml > $EXPORT_DIR/manifests/argocd/${resource}s.yaml 2>/dev/null
done

# CRDs
kubectl get crd | grep argoproj.io | awk '{print $1}' | while read crd; do
  kubectl get crd $crd -o yaml >> $EXPORT_DIR/manifests/argocd/crds.yaml
  echo "---" >> $EXPORT_DIR/manifests/argocd/crds.yaml
done

echo "📦 Extraindo aplicação nginx..."
kubectl get deployment nginx -n default -o yaml > $EXPORT_DIR/apps/nginx.yaml 2>/dev/null

echo "✅ Extração concluída!"
