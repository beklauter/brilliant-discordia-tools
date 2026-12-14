# Functions

Every function your bot can use, sorted by where it comes from.

| Part | What it is for |
|---|---|
| [Discordia](/api/discordia/) | The library itself: messages, members, roles, channels, events |
| [discordia-brilliant](/api/discordia-brilliant) | New layouts, modals, files and API v10 |
| [discordia-interactions](/api/discordia-interactions) | Answer commands, buttons and modals |
| [discordia-slash](/api/discordia-slash) | Create slash commands |
| [discordia-components](/api/discordia-components) | Buttons and menus below normal messages |
| [discordia-modals](/api/discordia-modals) | Forms with text fields |
| [sqlite3](/api/sqlite3) | Save data in a database |
| [Luvit](/api/luvit/) | Files, JSON, timers and everything else that comes with Luvit |

Looking for something specific? Press <kbd>Ctrl</kbd> <kbd>K</kbd> and type the name.

## How to read the pages

**Colon or dot?** Methods belong to an object and need a colon. Everything else needs a dot.

```lua
message:reply("Hi")                  -- colon: this message
discordia.Color.fromHex("#5865F2")   -- dot: no object needed
```

**Types** are links. If a table says `Guild`, click it to see what you can do with a guild. `string or nil` means that there may be nothing.

**If it fails** most functions give you `nil` and an error message instead of stopping your bot:

```lua
local message, err = channel:send("Hello!")
if not message then print(err) end
```

**"This method always makes an HTTP request"** means that your bot asks Discord and has to wait for the answer. That works inside of events like `client:on("messageCreate", ...)`. Anywhere else, wrap it:

```lua
coroutine.wrap(function()
    channel:send("Hello!")
end)()
```

**"From TextChannel"** at the end of a page lists what the class takes over from another one. A `GuildTextChannel` is also a `TextChannel`, so it has `send` too.
