#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Copyright (c) 2025-2026 Kaptain contributors (Fred Cooke)
#
# pre-package-prepare hook for vendor-envoy-gateway
#
# Fails the build when an image retagged by KaptainPM.yaml is not the one the
# pulled chart asks for, so a chart bump cannot ship with a stale image.
#
set -euo pipefail

CHART_VALUES="${OUTPUT_SUB_PATH:?OUTPUT_SUB_PATH is required}/helm-processing/A-chart/gateway-helm/values.yaml"

if [[ ! -f "${CHART_VALUES}" ]]; then
  echo "Chart values not found: ${CHART_VALUES}" >&2
  exit 1
fi

mismatch="false"

# Compares the retag with the given tagSuffix against the chart's image at
# .global.images.<chart key>.image
verify_image() {
  local tag_suffix="${1}"
  local chart_key="${2}"
  local retag_image
  local chart_image

  retag_image=$(yq -r ".spec.main.vendorHelmRendered.imageRetags[] | select(.tagSuffix == \"${tag_suffix}\") | .sourceImageUri" KaptainPM.yaml)
  chart_image=$(yq -r ".global.images.${chart_key}.image" "${CHART_VALUES}")

  if [[ -z "${retag_image}" ]]; then
    echo "No imageRetags entry with tagSuffix '${tag_suffix}' in KaptainPM.yaml" >&2
    mismatch="true"
    return
  fi

  if [[ -z "${chart_image}" || "${chart_image}" == "null" ]]; then
    echo "No image at .global.images.${chart_key}.image in ${CHART_VALUES} - chart layout may have changed" >&2
    mismatch="true"
    return
  fi

  if [[ "${retag_image}" != "${chart_image}" ]]; then
    echo "Image mismatch for '${tag_suffix}':" >&2
    echo "  chart values.yaml:      ${chart_image}" >&2
    echo "  KaptainPM.yaml retag:   ${retag_image}" >&2
    mismatch="true"
    return
  fi

  echo "Image retag verified: ${retag_image}"
}

verify_image gateway envoyGateway
verify_image ratelimit ratelimit

if [[ "${mismatch}" == "true" ]]; then
  exit 1
fi
