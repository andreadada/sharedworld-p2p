# Mapping compatibility test matrix

Do not publish a stable release before this checklist is exercised with actual mods.
Use disposable instance directories and a disposable shared world; back up existing maps.

## Forge 1.20.1 / Biohazard (priority)

1. Record the exact SharedWorld, Forge, e4mc, Xaero Minimap, World Map and XaeroPlus versions. The public Biohazard Project Genesis manifest includes Xaeros_Minimap_FP24.2.0_Forge_1.20.jar, XaerosWorldMap_1.39.12_Forge_1.20.jar, e4mc-forge-6.2.1.jar and ftb-teams-forge-2001.3.1.jar; compare the actual instance rather than assuming these versions.
2. On two clients, open the same shared world through Shared Worlds. Save a distinct waypoint and explore a distinct region on each client.
3. Close the host normally and wait for final sync. Reopen with a fresh e4mc address, first with the same host, then swap hosts.
4. Verify each player's own waypoints, explored regions and selected map instance in both roles. Repeat in Nether and End. Restart both games and verify again.
5. Rename the shared world; the same synthetic metadata must persist. Open a second shared world with the same seed; the first world's data must not appear.
6. If XaeroPlus is installed, repeat with BASE_DOMAIN and SERVER_NAME settings. Confirm separate Multiplayer_<world id>.sharedworld.link roots.
7. Test old Xaero folder recovery on a copied profile: same-name file conflicts must be skipped, original files remain intact.
8. Open ordinary singleplayer, then an unrelated multiplayer server; their normal naming and maps must not change.
9. Check latest.log for optional mapping hook presence and mod versions. A missing hook is a compatibility gap, not a passing result. Run `python scripts/probe-mapping-jars.py <instance>/mods` to inspect installed JAR methods without starting Minecraft.

## Other mods (test individually)

- FTB Chunks + FTB Teams 2001.x: compare ftbteams/ftbteams.snbt manager UUID before/after host swap; verify party membership, claims, and personal maps. Test imported existing team data and fresh world.
- JourneyMap 5.9/6: inspect native data/WorldUUID.dat before/after handoff; ensure guest persistence. Check SP and MP map paths independently; no host/guest equivalence claimed yet.
- VoxelMap: verify host and guest map-name hook, personal .points file, multiple dimensions and newer server-provided identity.
- Bobby: enable singleplayer cache if supported; check the same server directory (plus native seed/dimension keys) across roles; do not merge caches with different seeds.
- Voxy: inspect .voxy/saves/<stable address> in both roles on matching builds, never open two writers to one database. Old world/voxy remains local.
- Distant Horizons: validate reconnect with stable name/IP metadata; keep its local world and remote cache databases separate.
- Run a no-mapping-mod smoke test on every loader.

## Build commands

From repository root, with the appropriate JDK and Gradle dependencies:

```bash
./gradlew -p packages/fabric/forge -PsharedworldMcBucket=1.20.1 clean test jar
./gradlew -p packages/fabric -PsharedworldMcBucket=1.20.1 test remapJar
./gradlew -p packages/fabric/neoforge -PsharedworldMcBucket=1.21.1 test jar
```

Record exact versions, logs, build output and observed results. Do not mark untested combinations supported.
