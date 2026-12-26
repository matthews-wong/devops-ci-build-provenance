#!/usr/bin/env bash
# Verify SLSA provenance for a locally-downloaded release artifact.
# Usage: ./scripts/verify-local.sh <artifact-path> <provenance-path> <tag>
#
# Example:
#   gh release download v1.0.0 -p 'hello.sh' -p '*.intoto.jsonl'
#   ./scripts/verify-local.sh hello.sh hello.sh.intoto.jsonl v1.0.0

set -euo pipefail

ARTIFACT="${1:?artifact path required}"
PROVENANCE="${2:?provenance path required}"
TAG="${3:?release tag required}"

REPO_URI="github.com/$(gh repo view --json nameWithOwner -q .nameWithOwner)"

SLSA_VERIFIER_VERSION="2.6.0"
BIN="${HOME}/.local/bin/slsa-verifier"

install_verifier() {
    local os arch url sha_url
    os=$(uname -s | tr '[:upper:]' '[:lower:]')
    arch=$(uname -m)
    case "$arch" in
        x86_64)  arch="amd64" ;;
        aarch64) arch="arm64" ;;
        *)        echo "Unsupported arch: $arch" >&2; exit 1 ;;
    esac
    url="https://github.com/slsa-framework/slsa-verifier/releases/download/v${SLSA_VERIFIER_VERSION}/slsa-verifier-${os}-${arch}"
    sha_url="${url}.sha256"

    echo "Downloading slsa-verifier v${SLSA_VERIFIER_VERSION} for ${os}/${arch}..." >&2
    mkdir -p "$(dirname "$BIN")"
    curl -sSfL "$url" -o "$BIN"
    chmod +x "$BIN"

    EXPECTED=$(curl -sSfL "$sha_url")
    echo "$EXPECTED  $BIN" | sha256sum -c >&2
    echo "slsa-verifier ready at $BIN" >&2
}

if ! command -v slsa-verifier >/dev/null 2>&1; then
    if [[ ! -x "$BIN" ]]; then
        install_verifier
    fi
    bin_dir=$(dirname "$BIN")
    export PATH="${bin_dir}:$PATH"
fi

echo "Verifying provenance..."
slsa-verifier verify-artifact \
    "$ARTIFACT" \
    --provenance-path "$PROVENANCE" \
    --source-uri "$REPO_URI" \
    --source-tag "$TAG"

echo ""
echo "Provenance summary:"
slsa-verifier verify-artifact \
    "$ARTIFACT" \
    --provenance-path "$PROVENANCE" \
    --source-uri "$REPO_URI" \
    --source-tag "$TAG" \
    --print-provenance 2>/dev/null | python3 -m json.tool
