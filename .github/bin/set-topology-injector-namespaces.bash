#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2025-2026 Kaptain contributors (Fred Cooke)
#
# pre-package-prepare hook for vendor-envoy-gateway
#
# Points the topology injector webhook at the monitored namespaces. The yq
# transform in KaptainPM.yaml can only write a quoted placeholder into the
# namespaceSelector values list, so this swaps that placeholder for the
# unquoted ${VendorEnvoyGateway/MonitoredNamespaceList} token.
#
set -euo pipefail

WEBHOOK="${OUTPUT_SUB_PATH}/helm-processing/H-validated/mutatingwebhookconfiguration-topology-injector.yaml"

if [[ ! -f "${WEBHOOK}" ]]; then
  echo "Topology injector webhook not found: ${WEBHOOK}" >&2
  exit 1
fi

echo "Replacing topology injector namespace values placeholder..."
sed -e 's|\["KAPTAIN_NAMESPACES_PLACEHOLDER"\]|[${VendorEnvoyGateway/MonitoredNamespaceList}]|' \
    -e 's|\[KAPTAIN_NAMESPACES_PLACEHOLDER\]|[${VendorEnvoyGateway/MonitoredNamespaceList}]|' \
    "${WEBHOOK}" > "${WEBHOOK}.tmp" && mv "${WEBHOOK}.tmp" "${WEBHOOK}"

if ! grep -q -F '[${VendorEnvoyGateway/MonitoredNamespaceList}]' "${WEBHOOK}"; then
  echo "Namespace placeholder was not replaced in ${WEBHOOK} - the yq transform in KaptainPM.yaml may have changed" >&2
  exit 1
fi

echo "Topology injector namespace values updated"
