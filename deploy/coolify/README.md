# Self-hosting SharedWorld P2P (incremental storage foundation)

The upstream Rust server already supports snapshot pack inheritance, rolling
delta v2, bounded delta chains, reference-aware garbage collection, Google Drive
and linked S3. This deployment keeps that protocol intact.

## Coolify

1. Create a Git-based application using this repository, with Dockerfile build
   pack (root directory, Dockerfile `/Dockerfile`) and port **8787**.
2. Mount persistent storage at `/data` (writeable by UID/GID 10001). Use one
   replica only: SQLite, session coordination and filesystem objects share this
   volume. Do not mount an empty directory over existing data.
3. Attach a public HTTPS domain, set `SW_PUBLIC_BASE_URL` to that exact origin,
   and leave the upstream Cloudflare relay unset. Enable WebSocket forwarding
   and allow uploads up to the configured SharedWorld body limit.
4. Choose the default storage mode:
   - `SW_ACTIVE_STORAGE_PROVIDER=r2` (default): local filesystem blobs;
     modified clients can choose server storage, Google Drive, or linked S3
     per world. Provide both optional Google OAuth variables to enable Drive
     in this deployment as well. Without them the Drive link request reports
     that Google is not configured.
   - `SW_ACTIVE_STORAGE_PROVIDER=google-drive`: supply your own Google OAuth
     client ID and secret, enable Drive API, and register
     `https://YOUR-DOMAIN/storage/google/callback` as a redirect URI.
     Link your account through Minecraft; existing Google Drive appData from
     another OAuth client is not automatically migrated.
   - Linked S3 continues to use the existing S3 workflow on either profile.
5. On each Minecraft client set the custom backend URL under Shared Worlds → Settings → Client, save and restart Minecraft, or
   launch with `-Dsharedworld.backendUrl=https://YOUR-DOMAIN`.
6. Use a disposable world to test initial import, multiplayer join, saving,
   host handoff, restoring an older snapshot, and restart/recovery before
   importing your real world.

Alternatively configure the Docker Compose resource using
`deploy/coolify/compose.yaml`, keeping its relative build context intact.

The entrypoint creates persistent signing and encryption keys when needed.
Back up the entire /data volume, including keys and the SQLite database, using
a consistent offline copy or SQLite's backup API. Never rotate or delete the
master key without migrating encrypted credentials. Google Drive/S3 data
requires its own backup strategy. Do not expose port 9464 publicly.

## Incremental delta format

The fork retains v2 compatibility while reducing the minimum matching block
from 64 KiB to 4 KiB (the adaptive block-count ceiling is unchanged). Repeated
sectors prefer contiguous source ranges. This can reduce literal bytes for
small edits; benchmark actual modded worlds before estimating space savings.

## Local pack cache

The client can reuse verified reconstructed packs (SHA-256) from its current
baseline or per-world bounded disk cache before contacting cloud storage.
Default cache is 256 MiB per world; set JVM property
`-Dsharedworld.packCacheBytes=0` to disable new cache use, or a byte value
to adjust the budget. The cache is disposable; do not delete the working copy
or baseline directories. The existing final pack and per-file verification
remains mandatory. The cache is not P2P networking and does not change server
storage quotas.

## Status and remaining work

This fork is an incremental foundation, not a finished P2P release.
The existing delta protocol already uploads changed packs/deltas and retains
referenced bases. Forge 1.20.1 includes an authenticated play-channel peer pack prototype with durable cloud fallback. A separate direct NAT-traversal transport, pure P2P-only mode, cross-loader support and Minecraft integration tests are still required. No claim is made that
a fresh peer can reconstruct a world without access to all necessary data.
