# SharedWorld P2P: implementation contract

## Existing capabilities
- Preserve the existing Java sync coordinator, canonical world packs, v2 rolling
  delta format, server-side chain recipes, upload stamps, runtime epoch and
  host token. The Rust backend routes Google Drive, local filesystem and
  linked S3. Retention and reference-aware deletion already exist.
- Never store two independent writable worlds. A snapshot is visible only after
  all required objects are durable and the epoch-fenced finalize succeeds.

## This change
- Coolify/container deployment and explicit deployment storage default.
- Per-world verified reconstructed pack cache with a bounded disk budget.
- Local filesystem default skips external account linking in the create wizard.
- Fix temporary chain cursor disposal when applying successive deltas.
- Finer adaptive 4 KiB delta matching for smaller packs, contiguous repeated-block
  coalescing, and declared-output bounds checks; no new wire format.

## Next phases (not implemented)
1. Benchmark upstream delta vs full packs on real modded worlds, including
   storage quota, Drive operation count, CPU, peak RAM and retry behavior.
2. Define authenticated peer capabilities scoped to world, epoch, allowed
   snapshot, exact object hash and expiry. Never expose OAuth credentials,
   filesystem paths, or unscoped peer endpoints. Use existing membership
   authorization and reject revoked peers.
3. Introduce a versioned transport adapter: local verified content, authorized
   peer, then existing cloud transport. Direct connections need NAT traversal;
   relay must be explicit, bounded and encrypted. Verify the SHA-256 of every
   reconstructed artifact, preserve transport cancellation and retry.
4. For pure P2P, require a current reachable peer. Hybrid mode must publish
   every missing object durably before acknowledging a snapshot if independent
   offline hosting is promised. Acknowledgements alone are not durable backups.
5. Only if benchmarks justify the cost, add versioned Minecraft-aware chunk
   packs / content-defined chunking. Do not change .mca bytes, mod data,
   inventories, or canonicalization without round-trip tests. Pack small
   objects to avoid Drive request and metadata overhead. Migration must retain
   legacy snapshot readability and rollback.
6. Add per-world storage selection and usage diagnostics, configurable
   retention, cache metrics and migration UI; never silently change providers.
7. Test Forge 1.20.1 end-to-end with two actual clients, interrupted transfers,
   simultaneous host attempts, stale epochs, corrupt peer artifacts,
   all peers offline, quota exhaustion and deployment restart. Do not publish
   a production jar until the tests pass.

## Acceptance invariant
A latest snapshot must remain independently recoverable from the configured
durable provider (hybrid/Drive/self-hosted mode) even if every player device
is offline. Full initial data still needs storage; deltas cannot create
unavailable base data.

## Forge play-channel prototype
The fork now attempts SHA-256-verified peer pack reads from the active host over
its existing Forge play connection, using bounded 256 KiB chunks and cloud
fallback. It deliberately skips a full peer pack when a cloud delta is much
smaller. This is not a separate ICE/STUN transport; e4mc may relay the traffic.
The host uses /sharedworld sync to publish an immediate durable snapshot;
connected guests warm their local world on join and snapshot changes, with a
30-second safety poll. Forge renders a bottom-left sync indicator. A new peer
still needs the durable provider for any pack unavailable on the host.
This prototype requires Forge compilation and actual two-client playtesting.

The pause menu now has Send world (host) / Sync world (guest). A post-publish
notice triggers an immediate guest refresh without requiring a new snapshot ID.
No-change status polling does not announce a transfer. The HUD is Forge-specific.

On an r2-default server, the create wizard offers local server storage,
Google Drive (requires operator OAuth configuration), and linked S3 per world.
This preserves existing Drive/S3 world bindings; no automatic migration occurs.

## Multiplayer compatibility hotfix (Forge 1.20.1)
Two supplied gameplay logs show missing Atmospherics particle registry entries
and repeated attempts to connect to an empty host after a successful handoff.
The client validates join endpoints before vanilla parsing, logs the endpoint
and runtime epoch, and restricts e4mc clipboard fallback to e4mc domains without
overwriting a captured assignment. Forge 1.20.1 now exposes the real endpoint in
ServerData.ip to reconnect mods. This may change per-server map/cache grouping
for mods using that field (including Xaero); existing map data is not deleted.
Install identical registry-adding mods on every prospective host/guest. Forge
registry rejection is intentional and is not suppressed. No backend migration
required. The exact mod intercepting reconnect is not proven by the logs; retest
with the original modpack after the build passes.

CI note: run 47577531111 compiled production and test Java successfully, but
JUnit discovery of SharedWorldConnectorTest failed on the remapped Forge
IForgeMinecraft class's original SHA-384 signature. The headless workflow now
runs the pure JoinTargetValidation and tracker regression tests; the existing
client-dependent connector test remains in source for a client-capable harness.
No runtime signature checks were disabled. Real reconnect testing is required.
