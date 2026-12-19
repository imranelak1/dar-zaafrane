# Le compte CI n'administre ni le cluster, ni les règles réseau, ni les quotas.
locals {
  namespace = kubernetes_namespace_v1.staging.metadata[0].name
}

resource "kubernetes_service_account_v1" "cd" {
  metadata {
    name      = "dar-deployer"
    namespace = local.namespace
  }
  automount_service_account_token = false
}

resource "kubernetes_role_v1" "cd" {
  metadata {
    name      = "deploy-app"
    namespace = local.namespace
  }

  rule {
    api_groups = ["apps"]
    resources  = ["deployments", "statefulsets"]
    verbs      = ["get", "list", "watch", "create", "patch"]
  }
  rule {
    api_groups = ["apps"]
    resources  = ["replicasets"]
    verbs      = ["get", "list", "watch"]
  }
  rule {
    api_groups = [""]
    resources  = ["configmaps", "services"]
    verbs      = ["get", "create", "patch"]
  }
  rule {
    api_groups = [""]
    resources  = ["pods"]
    verbs      = ["get", "list", "watch"]
  }
  rule {
    api_groups = [""]
    resources  = ["pods/portforward"]
    verbs      = ["create", "get"]
  }
  rule {
    api_groups     = [""]
    resources      = ["persistentvolumeclaims"]
    resource_names = ["data-postgres-0"]
    verbs          = ["get"]
  }
  rule {
    api_groups = [""]
    resources  = ["secrets"]
    verbs      = ["create"]
  }
  rule {
    api_groups     = [""]
    resources      = ["secrets"]
    resource_names = ["dar-credentials", "ghcr-reader"]
    verbs          = ["get"]
  }
  rule {
    api_groups     = [""]
    resources      = ["secrets"]
    resource_names = ["ghcr-reader"]
    verbs          = ["patch"]
  }
}

resource "kubernetes_role_binding_v1" "cd" {
  metadata {
    name      = "dar-deployer"
    namespace = local.namespace
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role_v1.cd.metadata[0].name
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account_v1.cd.metadata[0].name
    namespace = local.namespace
  }
}
