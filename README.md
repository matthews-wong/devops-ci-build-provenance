# devops-ci-build-provenance

GitHub Actions workflows that generate, attach, and verify **SLSA build provenance** for
compiled artifacts and Docker images. Supply-chain attacks succeed when consumers can't
tell _who_ built an artifact and _from which source commit_. Provenance attestations
recorded in-toto format close that gap without requiring any proprietary tooling.

## What this demonstrates

| Workflow | Trigger | Purpose |
|---|---|---|
| `build-artifact.yml` | push to main, PR | Build a sample binary and generate SLSA provenance via `slsa-github-generator` |
| `build-image.yml` | push tag `v*` | Build a Docker image, push to GHCR, attach SBOM and provenance attestation |
| `verify-provenance.yml` | workflow_dispatch | Download a release artifact and verify its provenance with `slsa-verifier` |
| `release.yml` | push tag `v*` | Draft GitHub Release from conventional commits, attach signed provenance |

## Key design decisions

**Pinned by SHA, not tag.** Every third-party action is pinned to a full commit SHA with
the human-readable version in a trailing comment. A mutable `@v2` tag can be replaced by
a supply-chain attacker; a pinned SHA cannot.

**Least-privilege permissions.** The top-level `permissions` block is `contents: read`
everywhere. Jobs that need to write (attest, release, push to GHCR) declare the extra
scope explicitly.

**Concurrency cancel.** PR workflows cancel in-progress runs on the same ref to avoid
queueing up stale checks.

**OIDC-only token exchange.** Attestation and signing use the GitHub-hosted OIDC provider
(`id-token: write`) — no long-lived secrets stored in the repo.

**SBOM alongside provenance.** `build-image.yml` generates a CycloneDX SBOM with
`syft` and attaches it to the image alongside the provenance attestation, satisfying
both SLSA L2 and emerging regulatory requirements.

## Validation

```
make validate
```

Runs `actionlint` over every workflow file and `yamllint` over all YAML in
`.github/`. Requires `actionlint` and `yamllint` to be on `PATH` (see
[actionlint install](https://github.com/rhysd/actionlint#installation)).

```
make install-tools
```

Downloads `actionlint` and `yamllint` into `~/.local/bin` if not already present.

## Repository layout

```
.github/
  workflows/
    build-artifact.yml   # SLSA provenance for a compiled artifact
    build-image.yml      # Docker image + SBOM + provenance
    verify-provenance.yml# On-demand provenance verification
    release.yml          # Signed release draft
  dependabot.yml         # Keep action pins up-to-date
  CODEOWNERS
scripts/
  verify-local.sh        # Local provenance-verification helper
Makefile
.yamllint.yml
.actionlint.yaml
```

## References

- [SLSA framework](https://slsa.dev)
- [slsa-github-generator](https://github.com/slsa-framework/slsa-github-generator)
- [slsa-verifier](https://github.com/slsa-framework/slsa-verifier)
- [GitHub attestations](https://docs.github.com/en/actions/security-guides/using-artifact-attestations)
