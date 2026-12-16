# Examples

Small bots for Discordia 3. Every example is a whole bot: copy it into your bot folder and start it. They are also in the [examples folder](https://github.com/beklauter/Discordia/tree/v3/examples) of the repo.

## Running one

1. Create an application in the [Developer Portal](https://discord.com/developers/applications), open **Bot** and copy the token.
2. Invite the bot: **OAuth2 → URL Generator**, scopes `bot` and `applications.commands`, and the permissions the example needs.
3. [Install Discordia 3](/v3/#install) in the same folder.
4. Give it the token and start it. In PowerShell:

```powershell
$env:DISCORD_TOKEN = "your token"
luvit ping.lua
```

On Linux and macOS: `DISCORD_TOKEN="your token" luvit ping.lua`

The token stays out of the file, so it cannot end up on GitHub by accident.

::: tip Slash commands
The examples register their commands when they start. If a command does not show up, press Ctrl+R in the Discord app.
:::

## Ping

Answers `!ping` with the time the reply took and `!react` with a reaction. Needs the **Message Content Intent** (Developer Portal → Bot → Privileged Gateway Intents).

<<< @/v3/example-code/ping.lua

## Slash commands

`/hello`, `/userinfo` with an embed, `/roll` with a number option, `/fruit` with autocomplete, `/slow` with `defer` and `editReply`, and `/export`, which sends a file.

<<< @/v3/example-code/slash-commands.lua

## Buttons, menus and modals

`/counter` keeps its count in the message, so it still works after a restart. `/color` uses a select menu and `/feedback` opens a form with text inputs and a menu.

<<< @/v3/example-code/components.lua

## Components V2

`/profile` answers with a card: a container with a section, a thumbnail, a separator and a link button. Discordia sets the Components V2 flag by itself.

<<< @/v3/example-code/components-v2.lua

## Moderation

`/kick`, `/ban`, `/timeout` and `/purge`. `default_member_permissions` hides each command from members without the permission, and the reason goes to the audit log. The bot's role must be above the members it moderates.

<<< @/v3/example-code/moderation.lua

## Welcome messages

Greets new members in the server's system channel and says goodbye when they leave. Needs the **Server Members Intent**.

<<< @/v3/example-code/welcome.lua

## Voice

`/play` joins your voice channel and plays `song.mp3`, `/pause` pauses and continues, `/stop` leaves. Needs [the voice libraries](/v3/#voice) and FFmpeg.

<<< @/v3/example-code/voice.lua
