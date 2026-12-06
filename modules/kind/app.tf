
### --- Argo Events --- ###
resource "helm_release" "argo_events" {
  name             = "argo-events"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-events"
  namespace        = "argo-events"
  version          = "2.4.9"
  create_namespace = true

  atomic          = true
  cleanup_on_fail = true
  wait            = true
  timeout         = 900

  depends_on = [
    helm_release.ingress_nginx
  ]
}


### --- n8n Redis --- ###
resource "helm_release" "n8n_redis" {
  name       = "n8n-redis"
  repository = "oci://registry-1.docker.io/bitnamicharts"
  chart      = "redis"
  version    = "21.2.13"

  namespace        = "n8n"
  create_namespace = true

  wait    = true
  atomic  = true
  timeout = 600

  values = [
    yamlencode({
      architecture = "standalone"

      global = {
        security = {
          allowInsecureImages = true
        }
      }

      image = {
        registry   = "docker.io"
        repository = "bitnamilegacy/redis"
        tag        = "8.0.2-debian-12-r0"
      }

      auth = {
        enabled  = true
        password = var.n8n_redis_password
      }

      master = {
        persistence = {
          enabled      = true
          storageClass = "standard"
          size         = "10Gi"
        }

        resources = {
          requests = {
            cpu    = "100m"
            memory = "128Mi"
          }
          limits = {
            cpu    = "500m"
            memory = "512Mi"
          }
        }
      }

      replica = {
        replicaCount = 0
      }
    })
  ]

  depends_on = [
    helm_release.argo_events
  ]
}


### --- n8n PostgreSQL --- ###
resource "helm_release" "n8n_postgresql" {
  name       = "n8n-postgresql"
  repository = "oci://registry-1.docker.io/bitnamicharts"
  chart      = "postgresql"
  version    = "16.7.27"

  namespace        = "n8n"
  create_namespace = true

  wait    = true
  atomic  = true
  timeout = 600

  values = [
    yamlencode({
      architecture = "standalone"

      global = {
        security = {
          allowInsecureImages = true
        }
      }

      image = {
        registry   = "docker.io"
        repository = "bitnamilegacy/postgresql"
        tag        = "17.6.0-debian-12-r4"
      }

      auth = {
        username = "n8n"
        password = var.n8n_postgres_password
        database = "n8n"
      }

      primary = {
        persistence = {
          enabled      = true
          storageClass = "standard"
          size         = "10Gi"
        }
      }
    })
  ]

  depends_on = [
    helm_release.argo_events
  ]
}

