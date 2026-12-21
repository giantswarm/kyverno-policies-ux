# Changelog

<!-- markdownlint-configure-file {"MD013": false, "MD024": {"siblings_only": true}} -->

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.17.0] - 2026-12-21

### Added

- Add `ResourceSet` and `ResourceSetInputProvider` to the `block-resource-deletion-if-has-prevent-deletion-label` policy, so the Flux Operator objects that render a cluster's `OCIRepository` keep the same deletion protection.
- Restart the workload cluster `dex` Deployment when the trust bundle (`svid_bundle.pem`) in the `tunnelport-spiffe-bundle` Secret changes. Routine SVID renewals in the same Secret do not trigger a restart.

## [0.16.1] - 2026-12-01

### Changed

- Add the `io.giantswarm.application.audience` and `io.giantswarm.application.managed` annotations and `keywords` to `Chart.yaml`, as the chart metadata standard requires.
- Register the `block-resource-deletion-if-has-prevent-deletion-label` policy for `DELETE` admission requests only.

### Fixed

- Apply the copies of the `sync-cluster-app-configmap-to-org-namespaces` policy with server-side apply, so Kyverno no longer
  removes the `app-operator.giantswarm.io/watching` label that app-operator adds to them. The two controllers kept undoing each other
  (seen with Kyverno 1.19.2). The policy's ClusterRole gets the `patch` verb that server-side apply needs.
  Fields removed from the source can stay on copies created before this change, until those copies are recreated.

## [0.16.0] - 2026-11-06

### Added

- Add `HelmRelease` and `OCIRepository` to the `block-resource-deletion-if-has-prevent-deletion-label` policy, so clusters deployed as Flux HelmReleases keep the deletion protection they had as App CRs.

## [0.15.2] - 2026-10-22

### Added

- Add `AzureASOManagedCluster`, `AzureASOManagedControlPlane` and `AzureASOManagedMachinePool` to the `block-resource-deletion-if-has-prevent-deletion-label` policy.

### Changed

- Query `cluster.x-k8s.io` and `controlplane.cluster.x-k8s.io` resources through `v1beta2` in `apiCall` contexts,
  ahead of upstream Cluster API no longer serving `v1beta1`.
- List each kind only once in the `block-resource-deletion-if-has-prevent-deletion-label` policy, even if the
  cluster serves it in several API versions.

### Fixed

- Match `cluster.x-k8s.io/*/Cluster` in the `block-resource-deletion-if-has-prevent-deletion-label` policy, so
  that deleting a `Cluster` through `v1beta1` (e.g. Helm uninstall of `cluster` chart versions before 6.0.0) no
  longer bypasses the `giantswarm.io/prevent-deletion` label.
- Match `cluster.x-k8s.io/*/Cluster` in the `cluster-names` policy, so that it also applies to `v1beta2` requests.
- Match `cluster.x-k8s.io/*/Cluster` in the `restrict-cluster-label-service-priority` policy, so that it also
  applies to `v1beta1` requests.

## [0.15.1] - 2026-09-11

### Changed

- Extend the `prepend-cluster-app-config-map-hr` allow-list with the `release-*` chart variants (aks, aws,
  azure, cloud-director, eks, proxmox, vsphere) alongside the existing `cluster-*` ones. Clusters
  provisioned via a `release-*` OCI chart (e.g. `release-aws`) were silently skipped by the policy.

## [0.15.0] - 2026-08-04

### Added

- Add new `prepend-cluster-app-config-map` policy to automatically prepend the `cluster-app-config` ConfigMap
  to the list of config maps in cluster app definitions. (disabled for now, but already tested)
- Add new `prepend-cluster-app-config-map-hr` policy to prepend the `cluster-app-installation-values`
  ConfigMap to the `valuesFrom` list of cluster HelmReleases.

## [0.15.0-rc.4] - 2026-08-04

### Changed

- Temporarily disable the `prepend-cluster-app-config-map` policy (App CRs) by commenting it out. The
  `cluster-app-installation-values` ConfigMap injection stays active only for HelmReleases via
  `prepend-cluster-app-config-map-hr`. The commented-out policy is kept in the repository and will either be
  re-enabled or removed depending on the progress of the App CR to HelmRelease migration.

## [0.15.0-rc.3] - 2026-06-30

### Added

- Add new `prepend-cluster-app-config-map-hr` policy to prepend the `cluster-app-installation-values`
  ConfigMap to the `valuesFrom` list of cluster HelmReleases.

### Changed

- Migrate the `prepend-cluster-app-config-map` and `prepend-cluster-app-config-map-hr` policies from the
  deprecated `kyverno.io/v1` `ClusterPolicy` to the new CEL-based `policies.kyverno.io/v1` `MutatingPolicy`
  (requires Kyverno >= 1.17). Backfill of pre-existing resources is now event-driven via `mutateExisting`
  (triggered when a matching resource is created/updated, plus background scans) rather than the previous
  immediate-on-policy-install backfill.
- Bump the Kyverno version used in the chainsaw and ATS test suites to `v1.17.0` to match the fleet and to
  provide the `policies.kyverno.io` CRDs required by the migrated policies.

## [0.15.0-rc.2] - 2026-06-29

### Changed

- Updated the rules added in the RC previously

## [0.15.0-rc.1] - 2026-06-22

### Added

- Add new `prepend-cluster-app-config-map` policy to automatically prepend the `cluster-app-config` ConfigMap
  to the list of config maps in cluster app definitions.

## [0.14.0] - 2026-05-06

### Added

- Add new `sync-cluster-app-configmap-to-org-namespaces` ClusterPolicy to copy the CM to all `org-ns`
  namespaces, to make it available for cluster apps to mount it as a volume and use it as a source of
  configuration for cluster components.

## [0.13.2] - 2026-01-28

### Changed

- Change policies to use `AnyIn` instead of `In`, as it has been deprecated.
- Add new `gvk` section to values to specify GVKs without verification to the
  `block-resource-deletion-if-has-prevent-deletion-label` ClusterPolicy.

## [0.13.1] - 2025-12-12

### Changed

- Migrate build system to ABS.
- Migrate Chart.yaml annotations to new format as per
  <https://docs.giantswarm.io/reference/platform-api/chart-metadata/>

## [0.13.0] - 2025-12-03

### Added

- Add policy to prevent deletion of `KubeadmControlPlane` resources when there are `MachinePools` or
  `MachineDeployments` belonging to the same cluster.
- Add policy to prevent deletion of infrastructure cluster resources (only `AWSCluster` for now) when the
  `KubeadmControlPlane` for the owning cluster still exists.

### Removed

- Remove policies that only applied to `vintage` clusters.
- Remove logic to conditionally deploy policies to CAPI, because all clusters are CAPI now.

## [0.12.2] - 2025-11-26

### Changed

- Rename `restart-dex-on-secrets-change` policy to `restart-dex-wc-on-secrets-change` to avoid naming conflict
  with kyverno-policies-dx.

## [0.12.1] - 2025-11-25

### Added

- Add policy to automatically restart dex deployment when its configuration secret is updated.
- Add policy to cleanup teleport-kube-agent state and restart pods on configuration changes.

### Fixed

- Missing RBAC for kyverno-report-controller

## [0.12.0] - 2025-06-05

### Added

- Cluster Roles for Kyverno towards giantswarm/issues/33418

## [0.11.0] - 2025-04-22

- Add `clusterRole` for `admission-controller` on `cloud-director` clusters to support Kyverno `v0.19.0`.

## [0.10.0] - 2025-04-15

### Added

- Add `clusterRole` to support Kyverno `v0.19.0`.

## [0.9.0] - 2025-04-11

### Added

- Prevent active releases from being deleted.

### Changed

- Cluster names can start with a number. Remove restriction that prevented that.

## [0.8.0] - 2025-02-19

### Changed

- Use `Enforce` instead of `enforce` as ValidationFailureAction.

### Added

- Add `AzureCluster` to list of objects protected by the deletion prevention label

## [0.7.4] - 2024-11-14

### Changed

- Apply `CertConfig` policy just on vintage, since that CRD is not in use in CAPI anymore.

## [0.7.3] - 2024-09-25

- `cluster-names` now targets Cluster by GVK
- Use `Enforce` validationFailureAction.

## [0.7.2] - 2024-01-29

### Changed

- Update values schema

### Added

- Add `VCDCluster` and `KubeadmControlPlane` resources as acceptable deletion prevention targets.

### Fixed

- Move pss values under the global property
- Fix team ownership

## [0.7.1] - 2023-11-15

### Changed

- Increase the cluster name length to 20 characters
- Increase the machine pool name length to 31 characters
- Increase the machine deployment name length to 31 characters

## [0.7.0] - 2023-09-27

### Changed

- Fixed test values for chart tests.

## [0.6.0] - 2023-09-12

### Changed

- Changed configuration of resources for `giantswarm.io/prevent-deletion` label from GVK to just Kind.

## [0.5.0] - 2023-08-23

### Added

- Add ConfigMap and Secret as default targeted resource for `giantswarm.io/prevent-deletion` label.

## [0.4.0] - 2023-08-22

### Added

- Add policy that blocks deletion of resources with the `giantswarm.io/prevent-deletion` label.

### Changed

- Updates ats, abs and ats python dependencies.

## [0.3.1] - 2023-06-20

- Revert 38: some customer clusters violate the rule that machine deployment names should not start with a
  number.

## [0.3.0] - 2023-06-20

### Removed

- Stop pushing to `openstack-app-collection`.

### Added

- Restrict cluster names to 10 characters and forbid them to start with a number.
- Restrict machine pools and deployments to 21 characters (10 for the cluster name prefix, 1 for a delimiter
  '-' and 10 for the deployment/pool name itself) and forbid them to start with a number.

### Changed

- Improve/fix cluster label policy tests to also check error message.

## [0.2.3] - 2023-04-25

### Changed

- Push to vsphere app collection.
- Don't push to openstack app collection.

## [0.2.2] - 2023-03-14

### Changed

- Don't block deletion of `Organization` if the clusters are already being deleted.

## [0.2.1] - 2023-03-09

### Fixed

- Add default value when trying to look up the organization namespace from the organization status field, as
  this may be empty when the organization was just created.

## [0.2.0] - 2023-03-07

### Added

- Push to cloud-director app collection.
- Push to `capz` app collection.
- Bump `clusterctl`, `kind` and `kyverno` versions from tests.
- Add policy that blocks the deletion of `Organizations` if they still have `Clusters`.

### Changed

- Remove deprecated `validate` step from CI.

## [0.1.1] - 2022-08-05

## [0.1.0] - 2022-06-15

### Added

- Validation of `giantswarm.io/service-priority` label values on `clusters.cluster.x-k8s.io/v*/Cluster`
  resources.

### Fixed

- Repaired ATS tests to have a basis to work with.

## [0.0.1] - 2022-03-31

### Added

- Initial policies moved from [`kyverno-policies`](https://github.com/giantswarm/kyverno-policies).
- Push to AWS, Azure, KVM, and OpenStack collections.

[Unreleased]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.17.0...HEAD
[0.17.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.16.1...v0.17.0
[0.16.1]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.16.0...v0.16.1
[0.16.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.15.2...v0.16.0
[0.15.2]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.15.1...v0.15.2
[0.15.1]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.15.0...v0.15.1
[0.15.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.15.0-rc.4...v0.15.0
[0.15.0-rc.4]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.15.0-rc.3...v0.15.0-rc.4
[0.15.0-rc.3]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.15.0-rc.2...v0.15.0-rc.3
[0.15.0-rc.2]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.15.0-rc.1...v0.15.0-rc.2
[0.15.0-rc.1]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.14.0...v0.15.0-rc.1
[0.14.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.13.2...v0.14.0
[0.13.2]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.13.1...v0.13.2
[0.13.1]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.13.0...v0.13.1
[0.13.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.12.2...v0.13.0
[0.12.2]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.12.1...v0.12.2
[0.12.1]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.12.0...v0.12.1
[0.12.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.11.0...v0.12.0
[0.11.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.10.0...v0.11.0
[0.10.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.9.0...v0.10.0
[0.9.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.8.0...v0.9.0
[0.8.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.7.4...v0.8.0
[0.7.4]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.7.3...v0.7.4
[0.7.3]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.7.2...v0.7.3
[0.7.2]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.7.1...v0.7.2
[0.7.1]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.7.0...v0.7.1
[0.7.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.6.0...v0.7.0
[0.6.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.3.1...v0.4.0
[0.3.1]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.3.0...v0.3.1
[0.3.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.2.3...v0.3.0
[0.2.3]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.2.2...v0.2.3
[0.2.2]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.2.1...v0.2.2
[0.2.1]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.1.1...v0.2.0
[0.1.1]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/giantswarm/kyverno-policies-ux/compare/v0.0.1...v0.1.0
[0.0.1]: https://github.com/giantswarm/kyverno-policies-ux/releases/tag/v0.0.1
