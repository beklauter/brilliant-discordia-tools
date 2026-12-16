# Discordia 3

Discordia 3 is a rebuild of [Discordia](https://github.com/SinisterRectus/Discordia) by Brilliant, based on the `sandbox` branch of SinisterRectus. The code is on the [`v3` branch of beklauter/Discordia](https://github.com/beklauter/Discordia/tree/v3).

::: warning Work in progress
Discordia 3 is not on lit yet and can still change. For a bot that should just work today, use Discordia 2 with the [guide](/guide/getting-started), and add [discordia-brilliant](/brilliant/install) for API v10, Components V2, modals and file uploads.
:::

## What is new

- Slash commands, buttons, select menus and modals are built in, no extra modules
- Discord API v10, with a function for every REST endpoint in `client.api`
- Voice with Discord's end-to-end encryption (DAVE)
- Every gateway event of the Discord API
- Suggestions in VS Code come with the library, see below
- The [reference](/v3/reference/) lists every class, method and [event](/v3/reference/Events)

## Install

Run this in your bot folder:

```
git clone -b v3 https://github.com/beklauter/Discordia deps/discordia
lit install luvit/coro-http@3.2.4 luvit/coro-websocket@3.1.1 luvit/secure-socket@1.2.5
```

If your bot already uses Discordia 2 from lit, the second line is not needed. Move the old `deps/discordia` folder away first.

## First bot

```lua
local discordia = require('discordia')
local intents = discordia.enums.gatewayIntent

local client = discordia.Client({
	gatewayIntents = intents.guilds + intents.guildMessages + intents.messageContent,
})

client:on('messageCreate', function(message)
	if message.content == '!ping' then
		message:reply('Pong!')
	end
end)

client:run('BOT_TOKEN')
```

`messageContent` is a privileged intent: turn on "Message Content Intent" for your bot in the [Developer Portal](https://discord.com/developers/applications).

More complete bots are on the [examples](/v3/examples) page.

## Slash commands and buttons

```lua
client:on('ready', function()
	client:setCommands({
		{name = 'ping', description = 'Replies with Pong!'},
	})
end)

client:on('interactionCreate', function(interaction)
	if interaction.commandName == 'ping' then
		interaction:reply({
			content = 'Pong!',
			ephemeral = true,
			components = {{type = 1, components = {{type = 2, style = 1, label = 'Again', custom_id = 'again'}}}},
		})
	elseif interaction.customId == 'again' then
		interaction:update('Pong again!')
	end
end)
```

See the [examples](/v3/examples) and [Interaction](/v3/reference/Interaction) for modals, select menus and autocomplete.

## Voice

```lua
local voice, err = channel:join()
if voice then
	voice:playFFmpeg('song.mp3')
	voice:close()
end
```

Voice needs [libopus](https://opus-codec.org), [libsodium](https://libsodium.org) and [libdave](https://github.com/discord/libdave/releases) next to your bot, and [FFmpeg](https://ffmpeg.org) for `playFFmpeg`. See [VoiceConnection](/v3/reference/VoiceConnection).

## Suggestions in VS Code

Discordia 3 brings its own definitions in `deps/discordia/types`. Put this in the `.luarc.json` of your bot:

```json
{
  "runtime.version": "LuaJIT",
  "workspace.library": ["deps/discordia/types"],
  "workspace.ignoreDir": ["deps"]
}
```

Use it instead of the Discordia 2 definitions from [Suggestions in VS Code](/guide/autocomplete), which describe the old functions. Typos like `message.contnet` or an unknown event name in `client:on` are marked.

## Coming from Discordia 2

| Discordia 2 | Discordia 3 |
|---|---|
| `client.guilds` | `client:getGuilds()` |
| `guild.members`, `guild.roles`, `guild.textChannels` | `guild:getMembers()`, `guild:getRoles()`, `guild:getChannels()` |
| Objects change when Discord sends an update | Every update creates a new object, so keep IDs instead of objects |
| `discordia-slash`, `discordia-interactions`, `discordia-components`, `discordia-modals` | Built in: `client:setCommands` and the `interactionCreate` event |
