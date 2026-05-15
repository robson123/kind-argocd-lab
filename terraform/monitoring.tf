# terraform/monitoring.tf

resource "helm_release" "prometheus" {
  name       = "kube-prometheus"
  namespace  = "monitoring"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  version    = "55.0.0"  # Altere se necessário
  
  create_namespace = true
  
  values = [
    file("${path.module}/values/prometheus-values.yaml")
  ]
  
  depends_on = [null_resource.wait_argocd]
  
  # Configurações adicionais
  cleanup_on_fail = true
  timeout        = 600
  
  # Define labels para identificação
  set {
    name  = "fullnameOverride"
    value = "kube-prometheus"
  }
}

# Aguarda o Grafana
resource "null_resource" "wait_grafana" {
  depends_on = [helm_release.prometheus]
  
  provisioner "local-exec" {
    command = <<-EOT
      echo "⏳ Aguardando Grafana..."
      kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=grafana -n monitoring --timeout=300s
      echo ""
      echo "✅ Grafana está pronto!"
      echo "📝 Para acessar o Grafana:"
      echo "   kubectl port-forward -n monitoring svc/kube-prometheus-grafana 3000:80"
      echo "   Acesse: http://localhost:3000"
      echo "🔑 Comando para obter a senha:"
      echo "   kubectl get secret -n monitoring kube-prometheus-grafana -o jsonpath='{.data.admin-password}' | base64 -d"
      echo ""
    EOT
  }
}
