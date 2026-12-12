# SharedWorld engine boundary

This repository is the single source of truth for the Minecraft mod (all
loaders), protocol contracts, synchronization, host fencing, realtime
coordination, storage interfaces, and the complete self-hosted backend.
MIT notices remain in distributions derived from it.

## Self-hosting

No private code, commercial account or payment is required. Build the public
Dockerfile or follow deploy/coolify/README.md. The default r2 provider name
continues to mean local filesystem storage in the public deployment. Linked
S3 and Google Drive remain available; the optional operator provider is not
enabled by the public binary. e4mc/custom join targets are independent of
storage. Keep a single replica with a consistent /data backup and use a
disposable world for tests.

## Extension contract

A managed distribution can pin a reviewed public commit, supply an
operator-specific StorageProvider through create_storage_provider_with_r2,
and use the existing optional download-only signer after membership checks.
The generic interface cannot mint direct PUT capabilities through that signer.
The public binary uses create_storage_provider as before. Storage errors
must propagate rather than silently falling back to local disk. The shared
snapshot existence check bounds concurrent provider requests to eight.

The managed distribution owns its additional API routes, provider
implementation, billing, customer/tenant isolation, quotas, secrets and
deployment. Never commit production credentials, customer data or commercial
business logic here. Do not fork the host/session algorithms into a separate
private implementation.

## Compatibility and releases

Changes to contracts, public migrations and host/snapshot behavior land here
first, with tests. Managed builds pin a full commit SHA (not a moving branch)
and validate their small integration overlay against that exact source.
Public and managed releases must verify client/backend compatibility and
real two-client handoff; unit tests do not establish production readiness.

Reserve public database migration names independently from private
extensions. Managed-only tables need an explicitly checked migration
namespace, not a silently conflicting migration filename.
