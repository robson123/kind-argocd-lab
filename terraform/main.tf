# terraform/main.tf

# Cluster Kind
resource "kind_cluster" "lab" {
  name = "kind-argocd"
  
  kind_config {
    kind        = "Cluster"
    api_version = "kind.x-k8s.io/v1alpha4"
    
    node {
      role = "control-plane"
      
      extra_port_mappings {
        container_port = 30000
        host_port      = 80
        listen_address = "127.0.0.1"
        protocol       = "TCP"
      }
      
      extra_port_mappings {
        container_port = 30001
        host_port      = 443
        listen_address = "127.0.0.1"
        protocol       = "TCP"
      }
      
      extra_port_mappings {
        container_port = 30002
        host_port      = 8080  # ArgoCD UI
        listen_address = "127.0.0.1"
        protocol       = "TCP"
      }
    }
    
    node {
      role = "worker"
    }
    
    node {
      role = "worker"
    }
  }
}

# Aguarda o cluster estar pronto
resource "time_sleep" "wait_cluster" {
  depends_on      = [kind_cluster.lab]
  create_duration = "45s"
}

# Aguarda o CoreDNS
resource "null_resource" "wait_coredns" {
  depends_on = [time_sleep.wait_cluster]
  
  provisioner "local-exec" {
    command = <<-EOT
      echo "⏳ Aguardando CoreDNS..."
      kubectl wait --for=condition=ready pod -l k8s-app=kube-dns -n kube-system --timeout=120s
      echo "✅ Cluster pronto!"
    EOT
  }
}
