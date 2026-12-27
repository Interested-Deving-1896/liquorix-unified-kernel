# Liquorix Linux 7.5 Driver Core Qualification

This document defines how Liquorix records and qualifies the Linux 7.5 Driver Core changes. It does not claim that the current Liquorix source or packages contain Linux 7.5.

## Upstream change set

Primary merge: [f2ff61f518c31c511059a2891418024190ad34ae](https://github.com/torvalds/linux/commit/f2ff61f518c31c511059a2891418024190ad34ae), `driver-core-7.5-rc1`.

Relevant areas include:
- `driver_override` now requires per-driver opt-in by default; `allow_driver_override` is a global expert escape hatch whose otherwise disallowed matches taint the kernel and driver module.
- Rust driver lifecycle and devres lifetime hardening.
- Rust PCI helpers, DMA ownership checks, reset/error helpers, and override opt-in.
- Rust SR-IOV PF/VF registration, typed shared data and teardown ordering.
- Rust VFIO common device and PCI variant-driver abstractions.
- Core deferred-probe, device-link, firmware-node, kobject and compiler-attribute improvements.

Related Rust/DRM integration anchor: [361e242db296dd387eda145115d146b65919e665](https://github.com/torvalds/linux/commit/361e242db296dd387eda145115d146b65919e665).

## Liquorix-specific evidence required

For every claimed kernel build, record:
- exact upstream base/source commit and Liquorix patch queue revision/digest;
- kernel release, architecture and config digest;
- compiler, Rust toolchain and relevant Rust/Kconfig options;
- build job and artifact identity, artifact SHA-256 and package metadata;
- per-capability source/config/build evidence;
- driver-specific opt-in evidence and any applicable taint semantics.

Do not infer support for Rust SR-IOV or Rust VFIO from a successful generic kernel build. Confirm the required source, configuration and driver implementation separately. Do not infer the Linux 7.5 merge from the package version label.

## Required validation matrix

| Domain | Required proof |
|---|---|
| Driver override | Source-level opt-in for each driver; global escape-hatch behavior and taint semantics remain distinct |
| Rust lifecycle | Exact trait/API availability and lifetime-safe teardown |
| PCI | Exact helper availability and enabled configuration |
| SR-IOV | PF callback, VF registration, typed data lifetime and teardown evidence |
| VFIO | DMA ownership and SR-IOV predicate support plus actual driver implementation |
| Driver Core fixes | Exact source presence and relevant build/test results |

Use LKFM's canonical schema and report unknown or incomplete observations as indeterminate. Keep synthetic fixtures separate from build and hardware evidence.

## Safety

No automated writes to driver sysfs controls, forced bind/unbind, VF enablement, VFIO assignment, boot-parameter changes, module loading, host kernel installation, reboot, release or deployment. In particular, never write `driver_override`, `bind`, `unbind`, `new_id`, `remove_id` or `sriov_numvfs`. Preserve upstream's default-deny driver-override behavior. A global override is not a normal workaround and any observed taint must be reported explicitly.

Liqxanmod coordinates cross-flavour semantics; Liquorix owns its source, patch, config, toolchain, build and artifact evidence. BDFS is read-only presentation only. Independent review is required before merge or promotion.
