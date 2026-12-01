# LKF and LKM integration plan

## Current role
Liquorix Unified Kernel owns Liquorix upstream source resolution, distribution packaging, supported architecture policy, configuration, release artifacts, and Liquorix-specific validation.

## Proposed relationship
- LKF: optional build backend for declared remix profiles and experiments.
- Liquorix Unified Kernel: authoritative owner of Liquorix source identity, distro packaging semantics, architecture matrix, release policy, and kernel-specific test baselines.
- LKM: host-side consumer of validated packages, responsible for safe discovery and lifecycle operations; it is not a CI installer.
- Assurance: independent validation of patch provenance, configuration, reproducibility, package correctness, bootability, security, and performance.

## Existing integration
The repository already has an opt-in .github/workflows/lkf-remix.yml. Treat this as an experimental adapter. It is not proof of production parity and must not bypass the native build/release pipeline.

## Migration and acceptance gates
1. Keep Liquorix upstream branch/version resolution authoritative in this repository.
2. Pin LKF to a reviewed immutable tag or commit for release builds; floating main is development-only.
3. Validate remix descriptors against the actual distro, release, architecture, and toolchain matrix.
4. Compare LKF outputs with the native pipeline for package names, versions, dependencies, module layout, signing, and initramfs behavior.
5. Verify architecture-specific builds and package installation in disposable VMs/containers where valid.
6. Require reproducibility, SBOM/provenance, checksum, boot smoke-test, and regression evidence before release promotion.
7. Exercise LKM only against disposable test systems and test artifacts; installation is an explicit operator action.
8. Preserve the native path until the LKF adapter passes parity tests and review.

CI must only build and package. It must not install a kernel onto its runner, update bootloader entries, or reboot. A failed LKF experiment must not block the native release pipeline unless separately approved.
