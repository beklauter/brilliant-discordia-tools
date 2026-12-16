# API v10

Discordia still talks to version 8 of Discord's API, which is deprecated. `discordia-brilliant` moves it to version 10. You don't have to change your code, but a few things behave differently.

## Reading normal messages

To read what people write in a channel, you now have to ask for it:

1. Open your app in the [Discord Developer Portal](https://discord.com/developers/applications), go to **Bot** and turn on **Message Content Intent**.
2. Add this before `client:run(...)`:

```lua
client:enableIntents("messageContent")
```

Without it, `message.content` is empty. Slash commands, buttons and modals don't need it.

## Threads

Discord now also sends messages from threads. Discordia doesn't know threads and logs a warning for each of these messages. Nothing else happens.

## What is changed behind the scenes

- The reason of a ban or kick is sent the new way, so it shows up in the audit log.
- `message:setEmbed` and `message:update` send `embeds` instead of `embed`.
- Permissions are sent exactly. Discordia rounds the large numbers of the newest permissions.
- No `Unhandled gateway event` warnings when someone joins or leaves a voice channel. Discord sends two new events then (`VOICE_CHANNEL_STATUS_UPDATE`, `VOICE_CHANNEL_START_TIME_UPDATE`) that Discordia doesn't know.

## Other changes at Discord

These affect every bot, no matter which version it uses:

- **Voice:** Since March 2026, Discord only accepts end-to-end encrypted voice calls. Discordia doesn't support that, so expect playing audio to fail. Seeing who is in a voice channel still works.
- **Hidden channels:** Since November 2026, channels your bot can't see are called `___hidden___`. If your bot creates private channels, give it access too.

Discord's [change log](https://docs.discord.com/developers/change-log) lists everything new.
