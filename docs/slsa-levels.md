# SLSA levels and what this repo achieves

[SLSA](https://slsa.dev) (Supply-chain Levels for Software Artifacts) defines
four levels of build integrity. Here is where each workflow in this repo sits and
why.

## build-artifact.yml — SLSA Build Level 3

Uses `slsa-github-generator`'s reusable `generator_generic_slsa3.yml` workflow,
which runs in an **isolated, ephemeral build environment** (a separate GitHub
Actions job the generator controls, not the caller's job). The resulting
provenance statement is unforgeable without compromising the GitHub OIDC
endpoint.

Requirements satisfied:

| Requirement | How |
|---|---|
| Scripted build | Artifact produced by a workflow step, not a human manually uploading |
| Ephemeral environment | Generator's isolated reusable workflow; caller cannot inject into it |
| Signed provenance | Sigstore/Fulcio certificate from GitHub OIDC — no long-lived key |
| Non-forgeable | Generator controls the OIDC token; the caller repo cannot fake it |

## build-image.yml — SLSA Build Level 2 (provenance) + SLSA Build Level 3 (attestation)

`docker/build-push-action` with `provenance: mode=max` records a full in-toto
statement in the OCI image manifest. `actions/attest-build-provenance` then
creates a Sigstore-signed attestation and pushes it to the registry alongside
the image, satisfying SLSA Build Level 3 for the image artifact.

## What SLSA does not cover here

SLSA Build Level 3 addresses _build integrity_, not _source integrity_ (that's a
separate SLSA Source track) or _dependency integrity_ (that requires an SBOM
review, done here via the CycloneDX SBOM from Buildx). A complete supply-chain
posture combines:

1. SLSA provenance (this repo)
2. Dependency review (e.g. `dependency-review-action`)
3. Container image scanning (e.g. `trivy`)
4. SBOM generation and signing (included via Buildx `sbom: true`)
