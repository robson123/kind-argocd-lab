cat > README.md << 'EOF'
# Laboratório Kind com ArgoCD, Prometheus e Grafana

Infraestrutura como código para um laboratório Kubernetes local usando Kind, gerenciado pelo ArgoCD e monitorado com Prometheus/Grafana.

## 📋 Pré-requisitos

- [Docker](https://docs.docker.com/get-docker/)
- [Kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- [Terraform](https://developer.hashicorp.com/terraform/downloads) (>= 1.0)
- [Helm](https://helm.sh/docs/intro/install/) (>= 3.0)

## 🚀 Deploy Rápido

```bash
# Clona o repositório
git clone <seu-repo>
cd <diretorio>

# Executa o deploy
cd terraform
chmod +x deploy.sh
./deploy.sh
