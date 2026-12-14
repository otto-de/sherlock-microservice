# GKE-managed components cannot be reconfigured, so drop their known false-positive ERROR entries.
resource "google_logging_project_exclusion" "gke_system_noise" {
  for_each = {
    anetd_startup_probe = {
      description = "anetd (cilium-agent) startup probe fails until the agent is up on every new node"
      filter      = <<-EOT
        logName:"events"
        jsonPayload.reason="Unhealthy"
        jsonPayload.involvedObject.namespace="kube-system"
        jsonPayload.involvedObject.name:"anetd"
        jsonPayload.message:"Startup probe failed"
        (jsonPayload.message:"127.0.0.1:9879/healthz" OR jsonPayload.message:"statuscode: 503")
      EOT
    }
    cilium_info_as_error = {
      description = "cilium-agent writes info-level lines to stderr, which Logging classifies as ERROR"
      filter      = <<-EOT
        severity=ERROR
        resource.type="k8s_container"
        resource.labels.namespace_name="kube-system"
        resource.labels.container_name="cilium-agent"
        textPayload:"level=info"
      EOT
    }
    csi_secrets_store_liveness_probe = {
      description = "csi-secrets-store liveness probes race startup and shutdown on every node change"
      filter      = <<-EOT
        logName:"events"
        jsonPayload.reason="Unhealthy"
        jsonPayload.involvedObject.namespace="kube-system"
        jsonPayload.involvedObject.name:"csi-secrets-store"
        (jsonPayload.message:":9808/healthz" OR jsonPayload.message:":8095/live" OR jsonPayload.message:"Liveness probe errored and resulted in unknown state" OR jsonPayload.message=~"^Liveness probe failed:\s*$")
      EOT
    }
    fluentbit_parse_operation = {
      description = "fluentbit-gke fails to parse operation metadata of system logs"
      filter      = <<-EOT
        severity=ERROR
        resource.type="k8s_container"
        resource.labels.namespace_name="kube-system"
        resource.labels.container_name="fluentbit-gke"
        jsonPayload.message:"Failed to parse operation"
      EOT
    }
    gke_metadata_server_readiness_probe = {
      description = "gke-metadata-server readiness probe races startup on every new node"
      filter      = <<-EOT
        logName:"events"
        jsonPayload.reason="Unhealthy"
        jsonPayload.involvedObject.namespace="kube-system"
        jsonPayload.involvedObject.name:"gke-metadata-server"
        jsonPayload.message:"127.0.0.1:989/healthz"
      EOT
    }
    gke_metrics_agent_liveness_probe = {
      description = "gke-metrics-agent liveness probes fail until the agent is up on every new node"
      filter      = <<-EOT
        logName:"events"
        jsonPayload.reason="Unhealthy"
        jsonPayload.involvedObject.namespace="kube-system"
        jsonPayload.involvedObject.name:"gke-metrics-agent"
        jsonPayload.message:"Liveness probe failed"
        (jsonPayload.message:":8201/" OR jsonPayload.message:":8203/" OR jsonPayload.message:"statuscode: 503")
      EOT
    }
    gmp_probe = {
      description = "gke-gmp-system collector, rule-evaluator and gmp-operator probes fail until they are up on every new node"
      filter      = <<-EOT
        logName:"events"
        jsonPayload.reason="Unhealthy"
        jsonPayload.involvedObject.namespace="gke-gmp-system"
        (jsonPayload.involvedObject.name:"collector" OR jsonPayload.involvedObject.name:"rule-evaluator" OR jsonPayload.involvedObject.name:"gmp-operator")
        (jsonPayload.message:"Readiness probe failed: HTTP probe failed with statuscode: 503" OR jsonPayload.message:":19090/-/ready" OR jsonPayload.message:":19090/-/healthy" OR jsonPayload.message:":19092/-/ready" OR jsonPayload.message:":19092/-/healthy" OR jsonPayload.message:":18081/readyz" OR jsonPayload.message:":18081/healthz")
      EOT
    }
    kube_dns_readiness_probe = {
      description = "kube-dns readiness probe fails until kubedns is up on every new node"
      filter      = <<-EOT
        logName:"events"
        jsonPayload.reason="Unhealthy"
        jsonPayload.involvedObject.namespace="kube-system"
        jsonPayload.involvedObject.name:"kube-dns"
        jsonPayload.message:"Readiness probe failed"
        jsonPayload.message:":8081/readiness"
      EOT
    }
    kube_state_metrics_readiness_probe = {
      description = "kube-state-metrics (gke-managed-cim) readiness probe races startup on every new node"
      filter      = <<-EOT
        logName:"events"
        jsonPayload.reason="Unhealthy"
        jsonPayload.involvedObject.namespace="gke-managed-cim"
        jsonPayload.involvedObject.name:"kube-state-metrics"
        jsonPayload.message:"Readiness probe failed"
      EOT
    }
    metrics_server_probe = {
      description = "metrics-server liveness and readiness probes time out under load"
      filter      = <<-EOT
        logName:"events"
        jsonPayload.reason="Unhealthy"
        jsonPayload.involvedObject.namespace="kube-system"
        jsonPayload.involvedObject.name:"metrics-server"
        (jsonPayload.message:":10250/livez" OR jsonPayload.message:":10250/readyz" OR jsonPayload.message:"Readiness probe failed: HTTP probe failed with statuscode: 500")
      EOT
    }
    network_plugin_not_ready = {
      description = "Kubelet reports NetworkPluginNotReady until the CNI plugin is initialized on every new node"
      filter      = <<-EOT
        (jsonPayload.message:"cni plugin not initialized" OR textPayload:"cni plugin not initialized")
          (jsonPayload.message:"NetworkPluginNotReady" OR textPayload:"NetworkPluginNotReady")
      EOT
    }
    node_cache_corefile_dump = {
      description = "node-cache prints its Corefile to stderr at startup, which Logging classifies as ERROR"
      filter      = <<-EOT
        severity=ERROR
        resource.type="k8s_container"
        resource.labels.namespace_name="kube-system"
        resource.labels.container_name="node-cache"
        NOT textPayload:"[ERROR]"
      EOT
    }
    node_local_dns_liveness_probe = {
      description = "node-local-dns liveness probe races DNS startup on every new node"
      filter      = <<-EOT
        logName:"events"
        jsonPayload.reason="Unhealthy"
        jsonPayload.involvedObject.namespace="kube-system"
        jsonPayload.involvedObject.name:"node-local-dns"
        jsonPayload.message:"169.254.20.10:8080/health"
      EOT
    }
    node_network_not_ready = {
      description = "Pods scheduled on a new node report NetworkNotReady until the cilium agent and CNI are up"
      filter      = <<-EOT
        logName:"events"
        jsonPayload.reason="NetworkNotReady"
        (jsonPayload.message:"Cilium agent healthz check failed" OR jsonPayload.message:"cni plugin not initialized")
      EOT
    }
    opentelemetry_collector_readiness_probe = {
      description = "GKE-managed opentelemetry-collector readiness probe races startup on every new pod"
      filter      = <<-EOT
        logName:"events"
        jsonPayload.reason="Unhealthy"
        jsonPayload.involvedObject.namespace="gke-managed-otel"
        jsonPayload.involvedObject.name:"opentelemetry-collector"
        jsonPayload.message:"Readiness probe failed"
        jsonPayload.message:":13133/"
      EOT
    }
  }

  project     = var.project.project_id
  name        = replace(each.key, "_", "-")
  description = each.value.description
  filter      = trimspace(each.value.filter)
}
