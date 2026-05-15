# terraform/argocd.tf

# Aplica CRDs primeiro (pode conter múltiplos documentos)
resource "kubectl_manifest" "argocd_crds" {
  depends_on = [null_resource.wait_coredns]
  
  yaml_body = file("${path.module}/manifests/argocd/crds.yaml")
}

# Namespace do ArgoCD
resource "kubernetes_namespace" "argocd" {
  depends_on = [kubectl_manifest.argocd_crds]
  
  metadata {
    name = "argocd"
    labels = {
      "app.kubernetes.io/part-of" = "argocd"
    }
  }
}

# Aplica todos os manifests divididos (se existirem)
resource "kubectl_manifest" "argocd_split_resources" {
  depends_on = [kubernetes_namespace.argocd]
  
  for_each = fileset("${path.module}/manifests/argocd/split", "*.yaml")
  
  yaml_body = file("${path.module}/manifests/argocd/split/${each.value}")
}

# Aplica manifests que não precisam ser divididos
resource "kubectl_manifest" "argocd_simple_resources" {
  depends_on = [kubernetes_namespace.argocd]
  
  for_each = {
    for file in fileset("${path.module}/manifests/argocd", "*.yaml") :
    file => file
    if ! contains(["crds.yaml", "clusterrolebindings.yaml", "clusterroles.yaml", "rolebindings.yaml", "roles.yaml"], file)
  }
  
  yaml_body = file("${path.module}/manifests/argocd/${each.value}")
}

# Aguarda o ArgoCD Server estar pronto
resource "null_resource" "wait_argocd" {
  depends_on = [
    kubectl_manifest.argocd_crds,
    kubectl_manifest.argocd_split_resources,
    kubectl_manifest.argocd_simple_resources
  ]
  
  provisioner "local-exec" {
    command = <<-EOT
      echo "⏳ Aguardando ArgoCD (pode levar 1-2 minutos)..."
      kubectl wait --for=condition=available deployment argocd-server -n argocd --timeout=180s || true
      kubectl wait --for=condition=available deployment argocd-application-controller -n argocd --timeout=180s || true
      echo ""
      echo "✅ ArgoCD está pronto!"
      echo "📝 URL: http://localhost:8080 (após port-forward)"
      echo "🔑 Comando para obter a senha:"
      echo "   kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath='{.data.password}' | base64 -d"
      echo ""
    EOT
  }
}
