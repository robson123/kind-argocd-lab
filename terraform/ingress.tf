# Só aplique se o arquivo values existe
resource "helm_release" "ingress_nginx" {
  count = fileexists("${path.module}/../values/ingress-values.yaml") ? 1 : 0
  
  name       = "ingress-nginx"
  namespace  = "ingress-nginx"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  version    = "4.7.1"
  
  create_namespace = true
  
  values = [
    file("${path.module}/../values/ingress-values.yaml")
  ]
  
  depends_on = [null_resource.wait_argocd]
}

resource "null_resource" "wait_ingress" {
  depends_on = [helm_release.ingress_nginx]
  count      = fileexists("${path.module}/../values/ingress-values.yaml") ? 1 : 0
  
  provisioner "local-exec" {
    command = <<-EOT
      echo "Aguardando Ingress NGINX..."
      kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=ingress-nginx -n ingress-nginx --timeout=120s
    EOT
  }
}
