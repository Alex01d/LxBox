# 822 — Tailscale AWG on Android with core 1.15

| Field | Value |
|---|---|
| Status | In progress |
| Related specs | [Tailscale](../features/030-TAILSCALE/FEATURE.md), [core port](https://github.com/Alex01d/sing-box-lx/blob/codex/tailscale-awg-1.15/SPECS/TASKS/206-TAILSCALE_AWG_1_15/SPEC.md) |

## Problem

The Android AWG feature branch was written for 1.14. Current Android releases and `develop` use 1.15. Transfer the existing AWG2/3.1 acceptance contract to the 1.15 application and test an engineering build on a physical Android device.

## Implementation

- Use current `develop` as the application base and the desktop launcher's 1.2.0 contract for AWG profiles, capability refusal, split data dialers, protected routes/DNS and versioned backups.
- Keep one VPN service and stable per-node Tailscale identity. Keep dedicated WireGuard-data and DERP dialers independent from the control link. Preserve profile and carrier options through imports, edits, export and config generation.
- Reject an unsupported AWG profile before config pruning or application, including during reload. Keep configured/applied mode distinct from peer reachability in the 1.15 bridge. Use the published rc.12 AAR for ordinary builds on this feature branch. Adopt the rc.12 trial branch's Taildrop adapter because the rc.12 AAR uses a pull API for sending files. Use the AWG-enabled AAR pinned to `b505c8ded` for the engineering APK.

## Verification

Run named profile, backup, builder, bridge and routing checks. Install the matching debug build without clearing data, verify the expected core and capability once installed, then verify ordinary Tailscale and AWG2/3.1 with an independent peer over direct UDP and forced DERP in an isolated tailnet. Verify TLS transfers, UDP, independent VLESS data transport, interactive enrollment, restart and fail-closed routing and DNS. Mobile handoff remains pending. Keep logs, credentials and device identifiers out of published changes.
