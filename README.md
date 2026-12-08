# SharedWorld

A Minecraft mod for playing with your friends without a dedicated server.
The worlds are saved on Google Drive or an S3 bucket, so anyone in the group
can join at any time without relying on the server owner.

[Modrinth](https://modrinth.com/mod/sharedworld) · [CurseForge](https://www.curseforge.com/projects/1504501) · [sharedworld.net](https://sharedworld.net)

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

Get it from Modrinth or CurseForge, which install the dependencies for you.

| Loader | Minecraft |
| --- | --- |
| Fabric | 1.20-1.20.1, 1.21-1.21.1, 1.21.6-1.21.11, 26.1-26.3 |
| NeoForge | 1.21-1.21.1, 1.21.6-1.21.11 |
| Forge | 1.20.1 |

Fabric needs Fabric API. e4mc is how friends connect without any setup; if
you'd rather use your own address, set it under Settings → Advanced in
SharedWorld and e4mc isn't needed.

## Storage

Each world lives in its owner's storage:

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

- For guests joining through Shared Worlds, the connection uses the actual e4mc/custom target, while the Minecraft server name and address metadata use a synthetic identity derived from the SharedWorld world ID.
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

The stable guest address is shared by all clients; it is not a DNS endpoint and should not be entered into the vanilla server list. It deliberately does not follow the world's display name or e4mc tunnel.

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

## GitHub issues

This is a free-time project, so a bit of effort on your end helps a lot:
- First try updating the mod to see if the issue is resolved.
- Include relevant information, like MC version, mod version and logs.
- If my answer solved your problem, please say so. It lets me close the issue and helps others too.

## License

[MIT](./LICENSE)
