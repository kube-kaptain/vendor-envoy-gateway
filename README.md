# Vendor Envoy Gateway

Vendored Envoy Gateway helm chart rendered to plain kubernetes manifests using
the `kubernetes-bundle-vendor-helm-rendered` build type.

The helm chart is fetched from `oci://docker.io/envoyproxy/gateway-helm` at build
time, rendered via `helm template`, and processed through the standard pipeline
(split, map, transform, label, validate). The output is committed plain manifests
in `src/kubernetes/` with no helm runtime dependency.


## Upstream

- Project: https://gateway.envoyproxy.io/
- Chart: `oci://docker.io/envoyproxy/gateway-helm`
- Version tracked in: `src/config/VendorHelmRenderedVersion`


## Versioning

Upstream chart version (e.g. `v1.3.0`) stored in `src/config/VendorHelmRenderedVersion`.
Our packaging version appends an increment: `1.3.0.1`, `1.3.0.2`, etc.


## Structure

- `KaptainPM.yaml` - file mapping, sed and yq transforms, image retags
- `.github/bin/` - pre-package hooks
- `src/config/VendorHelmRenderedVersion` - upstream chart version
- `src/vendor-helm-rendered/values-*.yaml` - version-specific helm values overrides
- `src/kubernetes-static/` - hand-written manifests added to the output
- `src/defaults/VendorEnvoyGateway/` - defaults for the configurable values
- `src/kubernetes/` - final committed output (plain manifests)


## Configuration

Tokens are written `${VendorEnvoyGateway/<Name>}`.

| Name                                    | Default                | Sets                                                                         |
|-----------------------------------------|------------------------|------------------------------------------------------------------------------|
| `MonitoredNamespaceList`                | none, required         | Namespaces to watch, comma separated                                         |
| `EnvironmentDockerRegistryAndNamespace` | `ghcr.io/kube-kaptain` | Where the retagged images are pulled from                                    |
| `Replicas`                              | `1`                    | Controller replicas                                                          |
| `MinReadySeconds`                       | `30`                   | Seconds a new controller pod must stay Ready before a rollout continues      |
| `CpuRequest`                            | `100m`                 | Controller CPU request                                                       |
| `Memory`                                | `240Mi`                | Controller memory request and limit                                          |
| `GoMemoryLimit`                         | `200MiB`               | Go soft memory limit (`GOMEMLIMIT`); keep it below `Memory`                  |
| `LoggingLevel`                          | `info`                 | Controller log level                                                         |
| `EnvoyProxyPatch`                       | `disabled`             | `disabled` or `enabled`: whether `patch` blocks on an EnvoyProxy are applied |
| `PodDisruptionBudgetMaxUnavailable`     | `1`                    | `maxUnavailable` on the controller's PodDisruptionBudget                     |
| `StartupProbePeriodSeconds`             | `1`                    | Startup probe period                                                         |
| `StartupProbeFailureThreshold`          | `30`                   | Startup probe failure threshold                                              |
| `LivenessProbePeriodSeconds`            | `20`                   | Liveness probe period                                                        |
| `LivenessProbeFailureThreshold`         | `3`                    | Liveness probe failure threshold                                             |
| `ReadinessProbePeriodSeconds`           | `10`                   | Readiness probe period                                                       |
| `ReadinessProbeFailureThreshold`        | `3`                    | Readiness probe failure threshold                                            |
