#!/usr/bin/env bash

set -euo pipefail

# Install CRDs required for Chainsaw tests

# Core cluster.x-k8s.io CRDs. Upstream moved these from config/crd/bases to core/config/crd/bases
# in cluster-api main; the kubeadm control plane provider path is unchanged.
kubectl apply -f https://raw.githubusercontent.com/kubernetes-sigs/cluster-api/refs/heads/main/core/config/crd/bases/cluster.x-k8s.io_clusters.yaml
kubectl apply -f https://raw.githubusercontent.com/kubernetes-sigs/cluster-api/refs/heads/main/core/config/crd/bases/cluster.x-k8s.io_machinepools.yaml
kubectl apply -f https://raw.githubusercontent.com/kubernetes-sigs/cluster-api/refs/heads/main/core/config/crd/bases/cluster.x-k8s.io_machinedeployments.yaml
kubectl apply -f https://raw.githubusercontent.com/kubernetes-sigs/cluster-api/refs/heads/main/controlplane/kubeadm/config/crd/bases/controlplane.cluster.x-k8s.io_kubeadmcontrolplanes.yaml

# AWSCluster CRD from CAPA (used by block-infracluster-deletion-if-has-controlplane, capa only)
kubectl apply -f https://raw.githubusercontent.com/kubernetes-sigs/cluster-api-provider-aws/refs/heads/main/config/crd/bases/infrastructure.cluster.x-k8s.io_awsclusters.yaml

# Release CRD from giantswarm/releases
kubectl apply -f https://raw.githubusercontent.com/giantswarm/releases/master/sdk/config/crd/bases/release.giantswarm.io_releases.yaml

# App CRD — simplified (no kubeConfig requirement) so test App objects don't need that field.
# Must be installed before policies so Kyverno can configure its webhook for the App kind.
kubectl apply -f - <<'EOF'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: apps.application.giantswarm.io
spec:
  group: application.giantswarm.io
  names:
    kind: App
    listKind: AppList
    plural: apps
    singular: app
  scope: Namespaced
  versions:
  - name: v1alpha1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        x-kubernetes-preserve-unknown-fields: true
    subresources:
      status: {}
EOF

# HelmRelease CRD from fluxcd/helm-controller (used by prepend-cluster-app-config-map-hr)
kubectl apply -f https://raw.githubusercontent.com/fluxcd/helm-controller/refs/heads/main/config/crd/bases/helm.toolkit.fluxcd.io_helmreleases.yaml

# OCIRepository CRD — must be installed before policies so the apiCall context in
# prepend-cluster-app-config-map-hr can resolve /apis/source.toolkit.fluxcd.io/v1/ocirepositories
kubectl apply -f - <<'EOF'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: ocirepositories.source.toolkit.fluxcd.io
spec:
  group: source.toolkit.fluxcd.io
  names:
    kind: OCIRepository
    listKind: OCIRepositoryList
    plural: ocirepositories
    singular: ocirepository
  scope: Namespaced
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        x-kubernetes-preserve-unknown-fields: true
    subresources:
      status: {}
EOF
kubectl wait --for condition=established --timeout=30s crd/ocirepositories.source.toolkit.fluxcd.io

# ResourceSet and ResourceSetInputProvider CRDs (Flux Operator), simplified like the OCIRepository
# above. Installed before policies, as the prevent-deletion policy lists only served kinds.
for kind in ResourceSet ResourceSetInputProvider; do
  singular="$(echo "${kind}" | tr '[:upper:]' '[:lower:]')"
  kubectl apply -f - <<EOF
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: ${singular}s.fluxcd.controlplane.io
spec:
  group: fluxcd.controlplane.io
  names:
    kind: ${kind}
    listKind: ${kind}List
    plural: ${singular}s
    singular: ${singular}
  scope: Namespaced
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        x-kubernetes-preserve-unknown-fields: true
    subresources:
      status: {}
EOF
  kubectl wait --for condition=established --timeout=30s "crd/${singular}s.fluxcd.controlplane.io"
done

# Create giantswarm namespace and source ConfigMap so they exist before the policy is installed.
# The sync-cluster-app-configmap-to-org-namespaces policy uses clone+sync which requires the
# source to be present at policy-apply time for Kyverno to set up its internal watch correctly.
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: giantswarm
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: cluster-app-installation-values
  namespace: giantswarm
data:
  placeholder: "true"
EOF

# Organization CRD without status subresource so tests can set status.namespace via regular apply
kubectl apply -f - <<'EOF'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: organizations.security.giantswarm.io
spec:
  group: security.giantswarm.io
  names:
    kind: Organization
    listKind: OrganizationList
    plural: organizations
    singular: organization
  scope: Cluster
  versions:
  - name: v1alpha1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        x-kubernetes-preserve-unknown-fields: true
EOF
