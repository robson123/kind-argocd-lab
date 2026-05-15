output "argocd_url" {
  value = "http://localhost:8080"
  description = "URL do ArgoCD (acessível via port-forward ou NodePort)"
}

output "argocd_admin_password" {
  value = "kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath='{.data.password}' | base64 -d"
  description = "Comando para obter a senha admin do ArgoCD"
}

output "grafana_url" {
  value = "kubectl port-forward -n monitoring svc/kube-prometheus-grafana 3000:80 &"
  description = "Comando para acessar o Grafana via port-forward"
}

output "get_grafana_password" {
  value = "kubectl get secret -n monitoring kube-prometheus-grafana -o jsonpath='{.data.admin-password}' | base64 -d"
  description = "Comando para obter a senha admin do Grafana"
}
