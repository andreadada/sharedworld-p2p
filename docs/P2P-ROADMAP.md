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
