#!/bin/bash
set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🚀 Iniciando deploy do laboratório Kind com ArgoCD${NC}"

# Verifica dependências
echo -e "${YELLOW}📋 Verificando dependências...${NC}"
for cmd in kind kubectl terraform helm docker; do
  if ! command -v $cmd &> /dev/null; then
    echo -e "${RED}❌ $cmd não encontrado. Por favor, instale antes de continuar.${NC}"
    exit 1
  fi
done
echo -e "${GREEN}✅ Todas as dependências estão instaladas${NC}"

# Destrói cluster existente se houver
if kind get clusters 2>/dev/null | grep -q "kind-argocd"; then
  echo -e "${YELLOW}🗑️  Removendo cluster existente...${NC}"
  kind delete cluster --name kind-argocd
fi

# Prepara os manifests
echo -e "${YELLOW}📦 Preparando manifests do ArgoCD...${NC}"
if [ -f "scripts/split-manifests.sh" ]; then
  chmod +x scripts/split-manifests.sh
  ./scripts/split-manifests.sh
fi

# Inicializa Terraform
echo -e "${YELLOW}🔧 Inicializando Terraform...${NC}"
terraform init -upgrade

# Valida a configuração
echo -e "${YELLOW}🔍 Validando configuração...${NC}"
terraform validate

# Aplica tudo
echo -e "${YELLOW}✨ Aplicando infraestrutura...${NC}"
terraform apply -auto-approve

echo ""
echo -e "${GREEN}✅ Deploy concluído com sucesso!${NC}"
echo ""
echo -e "${GREEN}📌 Informações de acesso:${NC}"
terraform output

echo ""
echo -e "${YELLOW}💡 Dicas:${NC}"
echo "   Para acessar o ArgoCD:"
echo "     kubectl port-forward -n argocd svc/argocd-server 8080:443 &"
echo "     Acesse: https://localhost:8080"
echo ""
echo "   Para acessar o Grafana:"
echo "     kubectl port-forward -n monitoring svc/kube-prometheus-grafana 3000:80 &"
echo "     Acesse: http://localhost:3000"
echo ""
echo "   Para destruir o ambiente:"
echo "     terraform destroy -auto-approve"
