#!/bin/bash
set -e

echo "🚀 Iniciando deploy do laboratório..."

# Verifica dependências
for cmd in kind kubectl terraform helm; do
  if ! command -v $cmd &> /dev/null; then
    echo "❌ $cmd não encontrado. Por favor, instale antes de continuar."
    exit 1
  fi
done

# Destrói cluster existente se houver
if kind get clusters | grep -q "kind-argocd"; then
  echo "🗑️  Removendo cluster existente..."
  kind delete cluster --name kind-argocd
fi

# Prepara os manifests (divide os arquivos com items)
echo "📦 Preparando manifests do ArgoCD..."
cd terraform
mkdir -p ../manifests/argocd/split

# Inicializa Terraform
echo "🔧 Inicializando Terraform..."
terraform init

# Aplica tudo
echo "✨ Aplicando infraestrutura..."
terraform apply -auto-approve

echo "✅ Deploy concluído!"
echo ""
echo "📌 Informações de acesso:"
echo "   ArgoCD UI: http://localhost:8080"
echo "   Comando para senha ArgoCD: $(terraform output argocd_admin_password)"
echo ""
echo "   Grafana: kubectl port-forward -n monitoring svc/kube-prometheus-grafana 3000:80 &"
echo "   Senha Grafana: $(terraform output get_grafana_password)"
