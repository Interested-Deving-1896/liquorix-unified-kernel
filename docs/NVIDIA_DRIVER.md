The Liquorix provider exposes an explicit, standalone `nvdriver-build` target for the independently maintained [nvdriver](https://github.com/Interested-Deving-1896/nvdriver) companion modules.

## Build and output

For a completed kernel build tree:

```bash
KERNEL_SOURCES=/path/to/liquorix-kernel-source \
KERNEL_OUTPUT=/path/to/completed-kernel-build \
KERNEL_ARCH=x86 \
make -f integrations/nvdriver/Makefile nvdriver-build
```

Use `KERNEL_ARCH=arm64` for ARM64. The helper requires `.config` and `Module.symvers` from the exact completed kernel build. It defaults to pinned commit `5879d3b33b13a10df22b403927027ca7c19111af` and accepts only a full 40-character SHA override.

The result is a separate tar.gz artifact bundle under `artifacts/nvdriver/<kernel-release>/<arch>/`, containing compiled `.ko` files, `nvdriver-manifest.json`, and `SHA256SUMS`. The manifest records source and kernel provenance plus compile/load/functional/hardware qualification states.

## Liquorix Debian/Ubuntu container integration

The Debian/Ubuntu binary-package pipeline now has a manual-only opt-in path:

- Run `NVDRIVER_BUILD=1 make build-debian RELEASE=trixie` (or the matching Ubuntu target), or select **Build optional nvdriver modules** when manually dispatching the GitHub Actions Build workflow.
- The binary-build container first runs the upstream `container_build-binary.sh` unchanged. Only after it succeeds does the wrapper inspect the still-live `/build/linux-liquorix-*/debian/build` tree.
- The adapter maps each `build_<arch>_<featureset>_<flavour>` output to exactly one `source_<featureset>` tree, reads the kernel `ARCH` from `.kernelvariables`, and requires `.config` plus `Module.symvers` before invoking the pinned helper.
- Artifacts are written to the host-mounted `artifacts/nvdriver/` directory and uploaded separately from the kernel packages.
- If mapping or nvdriver compilation fails, the wrapper emits a warning and preserves the already-produced Liquorix packages. It does not silently fall back to a different kernel tree.

This opt-in path is currently wired only to the Debian/Ubuntu binary container. Arch and RPM builds remain unwired until their exact matching source/output and ABI metadata can be established.

## Safety

The helper is opt-in and never installs, signs, loads, unloads, registers DKMS, changes initramfs or boot configuration, or replaces an existing NVIDIA driver. Compilation alone does not establish loadability, functionality, or hardware support.
