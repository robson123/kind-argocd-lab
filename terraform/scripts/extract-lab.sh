#!/bin/bash
# Deve ser executado a partir da raiz do projeto

set -e

EXPORT_DIR="terraform"
mkdir -p $EXPORT_DIR/{manifests/argocd,values,apps}

echo "📦 Extraindo configuração do laboratório atual..."

# Extrai valores do Helm Prometheus
if helm list -n monitoring | grep -q kube-prometheus; then
  echo "  → Extraindo valores do Prometheus Stack..."
  helm get values kube-prometheus -n monitoring --all > $EXPORT_DIR/values/prometheus-values.yaml
fi

# Extrai valores do Ingress
if helm list -n ingress-nginx | grep -q ingress-nginx; then
  echo "  → Extraindo valores do Ingress NGINX..."
  helm get values ingress-nginx -n ingress-nginx --all > $EXPORT_DIR/values/ingress-values.yaml
fi

# Extrai manifests do ArgoCD
echo "  → Extraindo recursos do ArgoCD..."
kubectl get namespace argocd -o yaml > $EXPORT_DIR/manifests/argocd/namespace.yaml

# Recursos namespaced
for resource in deployment service configmap secret serviceaccount role rolebinding; do
  echo "    → Extraindo $resource..."
  kubectl get $resource -n argocd -o yaml > $EXPORT_DIR/manifests/argocd/${resource}s.yaml 2>/dev/null || true
done

# Cluster-scoped resources
for resource in clusterrole clusterrolebinding; do
  echo "    → Extraindo $resource..."
  kubectl get $resource -l app.kubernetes.io/part-of=argocd -o yaml > $EXPORT_DIR/manifests/argocd/${resource}s.yaml 2>/dev/null || true
done

# CRDs
echo "  → Extraindo CRDs do ArgoCD..."
kubectl get crd | grep argoproj.io | awk '{print $1}' | while read crd; do
  kubectl get crd $crd -o yaml >> $EXPORT_DIR/manifests/argocd/crds.yaml
  echo "---" >> $EXPORT_DIR/manifests/argocd/crds.yaml
done

# Aplicação exemplo
if kubectl get deployment nginx -n default &>/dev/null; then
  echo "  → Extraindo aplicação nginx..."
  kubectl get deployment nginx -n default -o yaml > $EXPORT_DIR/apps/nginx.yaml
fi

echo ""
echo "✅ Extração concluída! Arquivos salvos em $EXPORT_DIR/"
