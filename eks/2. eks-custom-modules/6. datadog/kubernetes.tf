resource "kubectl_manifest" "ns" {

  for_each           = data.kubectl_file_documents.ns.manifests
  yaml_body          = each.value
  override_namespace = "demo"
}

resource "kubectl_manifest" "deploy" {
  depends_on = [kubectl_manifest.ns]

  for_each           = data.kubectl_file_documents.deployment.manifests
  yaml_body          = each.value
  override_namespace = "demo"
}

resource "kubectl_manifest" "svc" {
  depends_on = [kubectl_manifest.deploy]

  for_each           = data.kubectl_file_documents.svc.manifests
  yaml_body          = each.value
  override_namespace = "demo"
}

