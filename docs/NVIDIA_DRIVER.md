The Liquorix provider exposes an explicit, standalone `nvdriver-build` target for the independently maintained [nvdriver](https://github.com/Interested-Deving-1896/nvdriver) companion modules.

## Build and output

```bash
KERNEL_SOURCES=/path/to/liquorix-kernel-source \
KERNEL_OUTPUT=/path/to/completed-kernel-build \
KERNEL_ARCH=x86 \
make -f integrations/nvdriver/Makefile nvdriver-build
```

Use `KERNEL_ARCH=arm64` for ARM64. The helper requires `.config` and `Module.symvers` from the exact completed kernel build. It defaults to pinned commit `5879d3b33b13a10df22b403927027ca7c19111af` and accepts only a full 40-character SHA override.

The result is a separate tar.gz artifact bundle under `artifacts/nvdriver/<kernel-release>/<arch>/`, containing the compiled `.ko` files, `nvdriver-manifest.json`, and `SHA256SUMS`. The manifest records source and kernel provenance plus compile/load/functional/hardware qualification states.

## Current orchestration limitation

The existing Debian/Ubuntu, Arch, and RPM package pipelines build inside upstream Docker containers. They currently expose package artifacts, but not a verified matching kernel source/output directory and `Module.symvers` to the host. The adapter therefore does not guess a path or attempt to build against headers from a different release. Automatic post-package invocation remains blocked until the container pipeline explicitly exports those exact build inputs.

## Safety

The helper is opt-in and never installs, signs, loads, unloads, registers DKMS, changes initramfs or boot configuration, or replaces an existing NVIDIA driver. Compilation alone does not establish loadability, functionality, or hardware support.
