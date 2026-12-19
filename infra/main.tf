terraform {
  required_version = ">= 1.6, < 2.0"
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "2.38.0"
    }
  }
}

variable "kubeconfig" {
  description = "Chemin vers le fichier kubeconfig du cluster de staging."
  type        = string
  nullable    = false
  validation {
    condition     = length(trimspace(var.kubeconfig)) > 0
    error_message = "Indiquer un fichier kubeconfig explicite."
  }
}

provider "kubernetes" {
  config_path = pathexpand(var.kubeconfig)
}

resource "kubernetes_namespace_v1" "staging" {
  metadata {
    name = "dar-zaafrane-staging"
    labels = {
      "app.kubernetes.io/part-of"          = "dar-zaafrane"
      "pod-security.kubernetes.io/enforce" = "restricted"
    }
  }

  # La suppression du namespace effacerait aussi les données PostgreSQL.
  lifecycle {
    prevent_destroy = true
  }
}

resource "kubernetes_resource_quota_v1" "staging" {
  metadata {
    name      = "staging"
    namespace = kubernetes_namespace_v1.staging.metadata[0].name
  }
  spec {
    hard = {
      "pods"                   = "6"
      "requests.cpu"           = "2"
      "limits.cpu"             = "4"
      "requests.memory"        = "2Gi"
      "limits.memory"          = "4Gi"
      "persistentvolumeclaims" = "2"
      "requests.storage"       = "4Gi"
      "services.loadbalancers" = "0"
      "services.nodeports"     = "0"
    }
  }
}

resource "kubernetes_network_policy_v1" "postgres" {
  metadata {
    name      = "postgres-from-app"
    namespace = kubernetes_namespace_v1.staging.metadata[0].name
  }

  spec {
    pod_selector {
      match_labels = { "app.kubernetes.io/name" = "postgres" }
    }
    policy_types = ["Ingress"]
    ingress {
      from {
        pod_selector {
          match_labels = { "app.kubernetes.io/name" = "dar-zaafrane" }
        }
      }
      ports {
        protocol = "TCP"
        port     = "5432"
      }
    }
  }
}

resource "kubernetes_network_policy_v1" "app" {
  metadata {
    name      = "app-internal"
    namespace = kubernetes_namespace_v1.staging.metadata[0].name
  }

  spec {
    pod_selector {
      match_labels = { "app.kubernetes.io/name" = "dar-zaafrane" }
    }
    policy_types = ["Ingress"]
    ingress {
      from {
        pod_selector {}
      }
      ports {
        protocol = "TCP"
        port     = "8080"
      }
    }
    ingress {
      from {
        namespace_selector {
          match_labels = { "kubernetes.io/metadata.name" = "monitoring" }
        }
      }
      ports {
        protocol = "TCP"
        port     = "9091"
      }
    }
  }
}

output "namespace" {
  value = kubernetes_namespace_v1.staging.metadata[0].name
}
