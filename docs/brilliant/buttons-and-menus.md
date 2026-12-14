# Buttons and menus

## Buttons

```lua
ui.row({
    ui.button("a", "Primary"),
    ui.button("b", "Secondary", { style = "secondary" }),
    ui.button("c", "Success", { style = "success" }),
    ui.button("d", "Danger", { style = "danger" }),
    ui.link("https://example.com", "Link")
})
```

<Discord>
  <div class="btns"><span class="btn">Primary</span><span class="btn secondary">Secondary</span><span class="btn success">Success</span><span class="btn danger">Danger</span><span class="btn secondary">Link ↗︎</span></div>
</Discord>

The first value is your own id for the button. You need it to find out which button was clicked, so every id can only be used once per message.

`ui.row` puts up to 5 buttons next to each other. A button without a row gets its own.

Buttons can also have an emoji or be turned off:

```lua
ui.button("ticket:create", "Create ticket", { emoji = "🎫" })
ui.button("vote", "Voted", {
    emoji = "<:yes:123456789012345678>", disabled = true
})
```

## React to a click

Clicks arrive in the `interactionCreate` event of `discordia-interactions`:

```lua
client:on("interactionCreate", function(interaction)
    if interaction.data and interaction.data.custom_id == "ticket:create" then
        -- true = only visible to this user
        interaction:reply("Your ticket is on its way!", true)
    end
end)
```

::: tip Answer within 3 seconds
Otherwise Discord shows "This interaction failed". If you need longer, call `interaction:replyDeferred()` first and `interaction:reply(...)` when you are done.
:::

To change the message with the button instead of sending a new one, use `interaction:update`:

```lua
interaction:update(ui.message("Ticket created ✅"))
```

### Put data into the id

The id can be up to 100 characters long. That is handy to remember what a button belongs to:

```lua
ui.button("ticket:close:" .. ticketId, "Close", { style = "danger" })
```

```lua
local ticketId = interaction.data.custom_id:match("^ticket:close:(%d+)$")
if ticketId then
    interaction:reply("Closing ticket " .. ticketId)
end
```

## Select menus

```lua
ui.select("language", {
    "Lua",
    { label = "Go", description = "Also nice", emoji = "🐹" }
}, { placeholder = "Pick a language" })
```

<Discord>
  <div class="menu">Pick a language</div>
</Discord>

What the user picked is always a list, even with one choice:

```lua
if interaction.data.custom_id == "language" then
    interaction:reply("You picked " .. interaction.data.values[1], true)
end
```

Set `min` and `max` to allow several choices. A menu can have up to 25 of them.

### Menus filled by Discord

These show the users, roles or channels of the server. You get their ids back.

```lua
ui.userSelect("user", { placeholder = "Pick a user" })
ui.roleSelect("role")
ui.mentionableSelect("userOrRole")
ui.channelSelect("channel", { channelTypes = { 0 } }) -- 0 = only text channels
```
