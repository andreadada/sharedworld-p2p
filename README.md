# SharedWorld P2P (fork)

Experimental fork of SharedWorld with incremental synchronization, self-hosted
storage, and Forge 1.20.1 peer-assisted world sharing.

**Status:** 0.5.7 development build. Automated checks and in-game validation are separate; use a disposable world until the combined fork passes a real two-client handoff test.

- [Coolify deployment](deploy/coolify/README.md)
- [Technical roadmap and current limitations](docs/P2P-ROADMAP.md)
- [Builds and test reports](https://github.com/andreadada/sharedworld-p2p/actions)

## Open-source engine and self-hosting

This public MIT repository is the canonical home of the Minecraft client, shared
protocol, synchronization engine, Rust backend and self-hosting deployment.
You can build and run the complete self-hosted stack without a commercial
account, subscription, or access to a private repository. Use your own storage
and choose your own trusted backend URL in the client.

- [Self-hosting instructions](deploy/coolify/README.md)
- [Engine and managed-service boundary](docs/ENGINE-BOUNDARY.md)

The optional hosted service is a separate distribution of the same engine.
Commercial account management, billing, and operator infrastructure do not
belong in this repository. Fixes to the shared client or engine belong here.

## In-game synchronization (Forge 1.20.1)

Install the fork on both clients instead of the original SharedWorld jar (same
mod ID). Configure the same backend URL on both clients. e4mc or a configured
direct/LAN/VPN game address remains responsible for the gameplay connection.

- Green **SYNC**: the latest known snapshot has been published by the host or
  verified locally by the guest. It is not a continuous save of every game tick.
- Yellow **SYNC**: a transfer or the initial check is in progress.
- Red **SYNC**: a save or local refresh needs attention.
- Host: pause menu **Send world**, or `/sharedworld sync`, publishes the
  current snapshot. Connected guests obtain a complete local working copy
  through verified pack reuse, the existing game connection, and cloud deltas.
- Guest: pause menu **Sync world** checks for the latest snapshot. Joining and
  snapshot-change events trigger the same flow automatically.

Peer packs use the authenticated Minecraft play connection, not a new internet
socket or cloud credentials. A direct LAN/VPN session is direct; e4mc can relay
the game connection. The durable provider remains mandatory, and a smaller
cloud delta is preferred over an unnecessarily large full pack. Pure P2P-only
operation and independent ICE/STUN/TURN networking are not implemented.


## How it works

- Turn a singleplayer world (or a new one) into a shared world and invite
  your friends with a code.
- The first friend in hosts it from their own game. The others join through
  [e4mc](https://modrinth.com/mod/e4mc), or through an address you set
  yourself (Tailscale, Radmin VPN, port forwarding).
- The world is saved to the owner's Google Drive or S3 bucket while you play
  and when the host leaves, so anyone in the group can host it next.

## Playing with friends

1. Install SharedWorld on each player's compatible Minecraft instance. Install e4mc if you want automatic LAN tunnelling.
2. Create or import a world in SharedWorld and share its invite code with friends.
3. Open or join the world from the Shared Worlds menu. If nobody is hosting, an eligible member can host the latest available saved world.
4. When the host finishes, close the world normally and allow the final sync to complete before another player takes over.

Keep Minecraft, loader and gameplay mods compatible across hosts. A world is not an always-running dedicated server: someone must be online to host gameplay, and the next host needs the latest successfully synced snapshot.

## Install

Download the fork's loader-specific JAR from [GitHub Actions](https://github.com/andreadada/sharedworld-p2p/actions) after a successful validation run. Replace the previous SharedWorld JAR, do not install both. The upstream mod listings ([Modrinth](https://modrinth.com/mod/sharedworld), [CurseForge](https://www.curseforge.com/projects/1504501)) are not builds of this fork.

| Loader | Minecraft |
| --- | --- |
| Fabric | 1.20-1.20.1, 1.21-1.21.1, 1.21.6-1.21.11, 26.1-26.3 |
| NeoForge | 1.21-1.21.1, 1.21.6-1.21.11 |
| Forge | 1.20.1 |

Fabric needs Fabric API. e4mc is how friends connect without any setup; if
you'd rather use your own address, set it under Settings → Advanced in
SharedWorld and e4mc isn't needed.

## Storage

Each world lives in durable storage. The self-hosted deployment supports server filesystem storage, Google Drive, or linked S3; consult the [Coolify deployment guide](deploy/coolify/README.md).

- **Google Drive**: SharedWorld only sees its own app folder, not the rest
  of your Drive.
- **An S3-compatible bucket** (Cloudflare R2, Backblaze B2, ...): no Google
  account needed.

How data is handled: [privacy policy](https://sharedworld.net/privacy) ·
[terms of service](https://sharedworld.net/terms)

## In-game client settings

Open Multiplayer → Shared Worlds → Settings → Client. Set the API base URL for a trusted HTTPS backend (HTTP is accepted for loopback development only); an empty field restores the official backend. Save and restart Minecraft so the HTTP client, realtime channel and session managers all change together. A launcher JVM override (`-Dsharedworld.backendUrl=...`) takes precedence and locks this field. The current backend continues to be used until restart.

The Client tab also allows you to disable restoring the last multiplayer screen and choose whether the e4mc address appears in chat. Both are local preferences and apply immediately. You can also hide non-critical success banners; warnings and errors remain visible. Settings → Advanced still configures the optional custom hosting join address.

## Maps, waypoints and changing hosts

e4mc addresses are temporary and can change between sessions. SharedWorld separates the actual connection target from a stable, world-specific client identity, so mods that use Minecraft's server metadata can recognize the same shared world after reconnecting.

- For guests joining through Shared Worlds, the connection uses the real e4mc/custom target. The server name uses a stable synthetic world identity. On 1.20.1 the address metadata retains the real endpoint for reconnect compatibility; map mods using the IP directly need an explicit adapter or a version-specific mapping check. On newer loaders the existing synthetic address metadata is retained.
- Xaero's Minimap and Xaero's World Map have optional host-side compatibility hooks to reuse the guest-style map root and waypoint world node. The world-level `xaeromap.txt` identifier is preserved in the shared save.
- These hooks depend on the installed Xaero version. Their presence in source does not establish compatibility with every loader and release. In particular, older Forge 1.20.1 modpacks need version-specific verification.
- Client maps and personal waypoints are local to each player; this feature is about continuity when changing roles or addresses, not sharing everyone's map discoveries or waypoint lists.

If your map looks empty after reconnecting:

1. Join through the Shared Worlds menu rather than entering the temporary e4mc domain directly in Multiplayer.
2. Verify that every player uses the current compatible SharedWorld build and check the exact mapping-mod versions.
3. Back up your local map and waypoint folders. Select the affected shared world, then open Settings → Client → Recover Xaero data. Enter the exact old `Multiplayer_...` directory name and confirm it belongs to that world. The recovery utility copies missing files from the legacy and current Xaero layouts into that world's stable root, preserving old files and skipping conflicts. It does not convert formats, change sub-world IDs or merge conflicting map regions; use Xaero's map selection if an old sub-world remains separate. Only do this while disconnected. A blank map does not necessarily mean your files were deleted.
4. Report whether the problem occurs on guest reconnect, host-to-guest transition, or both. Include the Minecraft/loader versions, SharedWorld, e4mc, minimap and world-map versions, and relevant `latest.log` excerpts (redact tokens and private connection details).

See [mapping compatibility notes](#mapping-compatibility-status) below.

### Mapping compatibility status

| Mod | Current approach | Status |
| --- | --- | --- |
| [Xaero's Minimap](https://modrinth.com/mod/xaeros-minimap) | Stable guest identity + optional host container/world-node hooks | Implemented; verify per mod version |
| [Xaero's World Map](https://modrinth.com/mod/xaeros-world-map) | Stable guest identity + optional host root hook | Implemented; verify per mod version |
| [JourneyMap](https://teamjm.github.io/journeymap-docs/5.9.x/server/installing/) | Native WorldUUID.dat synced and retained on legacy snapshots; stable guest metadata fallback | Native ID handling; SP/MP mapping needs runtime validation |
| [FTB Chunks](https://github.com/FTBTeam/FTB-Chunks) | Preserve native team data; stable first manager ID on FTB Teams 2001.x | Implemented for native ID; validate claims and map |
| VoxelMap | Optional host and server name hooks | Implemented where methods match; not runtime verified |
| [Bobby](https://github.com/Johni0702/bobby) | Optional host cache name hook | Implemented where method matches; not runtime verified |
| XaeroPlus | Override base-domain grouping only for tracked shared worlds | Implemented where hook matches; not runtime verified |
| Voxy | Optional host cache root aligned with guest; original caches untouched | Implemented for matching layout; not runtime verified |
| Distant Horizons | Stable guest metadata; local-only SQLite cache policy | Guest continuity; host/guest DBs intentionally separate |

## Mapping compatibility validation

The stable guest identity is shared by all clients; it is not a DNS endpoint and should not be entered into the vanilla server list. On 1.20.1 the actual endpoint remains in ServerData.ip so reconnecting does not use a non-routable synthetic address. It deliberately does not follow the world's display name or e4mc tunnel.

- **Xaero:** the optional mixin gates log their actual class/method availability in `latest.log`. Compare the installed Minimap and World Map versions, and the map/sub-world chosen in the UI. The source supports the detected hooks, not arbitrary future or old releases. Newly missing Xaero IDs are deterministic across peers; existing IDs are never replaced.
- **JourneyMap:** [the mod author documents](https://github.com/TeamJM/journeymap/issues/773) the native `data/WorldUUID.dat` file. It travels in snapshots; if a legacy snapshot omits it, the local working copy's ID is kept. The mod creates its own binary format. Its singleplayer/multiplayer map directories still require runtime validation.
- **FTB Chunks:** its [client storage identity is the FTB Teams manager UUID](https://github.com/FTBTeam/FTB-Mods-Issues/issues/2117). FTB Teams 2001.x gets a deterministic manager UUID only on an empty manager directory; existing native team data and newer formats are untouched and synced normally.
- **Bobby, VoxelMap and Voxy:** optional, bytecode-gated hooks align the host cache/name with the stable guest identity. VoxelMap additionally uses it for the newer server identity resolver. Older caches remain on disk; there is no automatic conversion or merging.
- **Distant Horizons:** the stable guest metadata works with name/IP cache modes; its singleplayer and multiplayer SQLite stores have different lifecycles, so do not redirect live databases or copy them during handoff. Its local-only snapshot exclusion remains intact.
- **XaeroPlus:** the optional `DataFolderResolveUtil.resolveDataFolder` hook bypasses BASE_DOMAIN grouping only for a managed host or tracked guest, preventing different shared worlds from collapsing into the same folder. Validate its installed version together with both base Xaero mods.

These integrations are not all certified; the optional mods need loader/version-specific runtime validation. SharedWorld logs detected mapping mod IDs and versions at startup for reports.

## Contributing

The Minecraft client code is in `packages/fabric` (shared code plus loader-specific projects); the Rust server is in `packages/server`. See the [client development notes](packages/fabric/README.md) and [legacy worker notes](packages/backend/README.md) for details.

For mapping regressions, test with two distinct shared worlds and two clients: reconnect through a new e4mc address, swap hosts, restart both clients, visit multiple dimensions, and verify that each player's map and waypoint data remain attached to the correct world. Test ordinary singleplayer and unrelated multiplayer servers too. Do not silently overwrite legacy mapping data.

Contributions are welcome.

## Host authority and recovery (0.5.7)

The confirmation phase now retries publishing the e4mc/custom endpoint without competing with target-less startup keepalives. Startup cancellation and post-open startup errors close the managed world before explicitly releasing its host lease. Live hosts independently check HTTP authority even when realtime appears connected, and exit if authority cannot be confirmed within the safety window. Unpublished local changes remain available for the existing conflict recovery flow; they are not silently merged. Update both clients and test the single-host handoff with a disposable world. These checks reduce split-brain risk but cannot make arbitrary network partitions or suspended clients perfectly synchronous.

## Compatibility with older builds

Use the same fork build on all players whenever possible. The Forge peer-pack channel tolerates absent support and falls back to durable storage; mixed-version gameplay and mapping behavior still need testing. Back up the shared world and local maps before upgrading. Keep the existing backend URL and persistent `/data` volume; do not redeploy an empty backend or change the encryption keys.

## GitHub issues

This is a free-time project, so a bit of effort on your end helps a lot:
- First try updating the mod to see if the issue is resolved.
- Include relevant information, like MC version, mod version and logs.
- If my answer solved your problem, please say so. It lets me close the issue and helps others too.

## License

[MIT](./LICENSE)
