# SharedWorld P2P (fork)

Experimental fork of SharedWorld with incremental synchronization, self-hosted
storage, and Forge 1.20.1 peer-assisted world sharing.

**Status:** development branch; use a disposable world until the full two-client
gameplay test and backend container checks have passed.

- [Coolify deployment](deploy/coolify/README.md)
- [Technical roadmap and current limitations](docs/P2P-ROADMAP.md)
- [Builds and test reports](https://github.com/andreadada/sharedworld-p2p/actions)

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

---

## Upstream SharedWorld documentation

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

## Contributing

Contributions are welcome.

## GitHub issues

This is a free-time project, so a bit of effort on your end helps a lot:
- First try updating the mod to see if the issue is resolved.
- Include relevant information, like MC version, mod version and logs.
- If my answer solved your problem, please say so. It lets me close the issue and helps others too.

## License

[MIT](./LICENSE)
