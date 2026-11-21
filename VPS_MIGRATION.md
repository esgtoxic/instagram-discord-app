# Hashwear Instagram → Discord: Coolify VPS migration

This repository includes a production Dockerfile for Coolify. Do not start it with the production bot token while the old Render instance is running.

## 1. Preserve the old installation
- In Render, locate the existing **instagram-discord-app** service, its environment variables and persistent disk.
- Securely transfer `/var/data/state.sqlite3` to the VPS volume mapped to `/var/data`. This preserves Discord server/channel configuration and already-posted Instagram media IDs.
- Keep the old service until the new deployment has been configured; **stop it before starting the VPS copy with the same Discord token**.
- Never upload credentials or the SQLite database to GitHub.

## 2. Coolify application
- New Resource → Application → GitHub repository `esgtoxic/instagram-discord-app`, branch `main`.
- Build pack: Dockerfile; Dockerfile path: `/Dockerfile`; exposed port `10000`.
- Configure persistent storage: Docker volume (or durable host directory) mounted to **`/var/data`**. Copy the old SQLite database into this same mounted path **before first production start**.
- Set environment variables in Coolify, copying actual private values from the old environment:
  - `DISCORD_BOT_TOKEN`
  - `DISCORD_CLIENT_ID`
  - `INSTAGRAM_ACCESS_TOKEN`
  - `INSTAGRAM_USER_ID`
  - `INSTAGRAM_GRAPH_HOST=https://graph.instagram.com`
  - `META_API_VERSION=v26.0`
  - `POLL_INTERVAL_SECONDS=30`
  - `STATE_DB=/var/data/state.sqlite3`
  - `PORT=10000`
- Do not expose SQLite/volume to the public internet. A public domain is optional if you only need Discord syncing.

## 3. Cutover without duplicate messages
1. Take a final backup of the Render disk while the Render bot is stopped. Transfer the database with the same filename, `state.sqlite3`, to the new persistent volume.
2. Stop the Render service; ensure the old bot process is no longer connected.
3. Start the Coolify app. Check deployment logs for Discord login, command sync, and no Instagram API errors.
4. Verify `/health` returns `discord_ready: true`. If no public domain, use Coolify's internal service or terminal.
5. In Discord, run `/instagram status` and check the configured channel. Run `/instagram test` only if you want an actual @everyone notification. A new Instagram post should appear once.
6. Confirm new messages and restart persistence before permanently retiring Render.

## Notes and troubleshooting
- If the database isn't copied, the app has no saved server/channel setup. Running `/instagram setup` seeds recent items; however, the original posting history will not be preserved.
- The bot currently sends `@everyone` on every post, including tests. Review this before testing on a live community.
- Instagram access tokens may expire or need renewed permissions; 401/403 messages in logs indicate connection/permission problems.
- Make regular backups of the persistent volume/database. Prefer a SQLite online backup for a live service, or stop it for a consistent file copy.
- Run only **one** instance/replica at a time to avoid duplicate syncs.
