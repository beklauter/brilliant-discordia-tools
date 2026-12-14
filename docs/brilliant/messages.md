# Messages

`ui.message` builds a message with Components V2, Discord's new layout system. You stack the parts in the order you want to see them.

```lua
interaction:reply(ui.message({
    "Hello!",
    ui.button("hello:again", "Say it again")
}))
```

<Discord>
  Hello!
  <div class="btns" style="margin-top: 8px"><span class="btn">Say it again</span></div>
</Discord>

A plain string becomes a text. [Markdown](https://support.discord.com/hc/en-us/articles/210298617) works: `"# Title"`, `"**bold**"`, `"-# small"`.

## Send and edit

`ui.message(...)` works everywhere you send or edit a message:

```lua
interaction:reply(ui.message("Only you can see this."), true)
interaction:editReply(ui.message("Changed"))
channel:send(ui.message("Hello channel"))
message:reply(ui.message("Hello you"))
message:update(ui.message("Changed"))
```

## Container

A container is the box you know from embeds, with an optional colored bar.

```lua
ui.message({
    ui.container({
        "## Server status",
        "Everything is running."
    }, { color = 0x57F287 })
})
```

<Discord>
  <div class="box" style="--bar: #57f287"><div class="title">Server status</div>Everything is running.</div>
</Discord>

A message can have several containers, and they can be mixed with normal text.

## Separators

Separators are the lines and gaps between two parts. Old embeds don't have them.

```lua
ui.container({
    "Small gap with a line",
    ui.separator(),
    "Large gap with a line",
    ui.separator({ large = true }),
    "Only a gap",
    ui.separator({ line = false, large = true }),
    "The end"
})
```

<Discord>
  <div class="box">Small gap with a line<hr>Large gap with a line<hr class="large">Only a gap<div class="gap"></div>The end</div>
</Discord>

| Option | Default | |
|---|---|---|
| `line` | `true` | `false` hides the line |
| `large` | `false` | `true` makes the gap bigger |

These are all the settings Discord offers.

## Section

A section shows 1 to 3 texts with a small image or a button on the right.

```lua
ui.container({
    ui.section({ "### " .. user.name, "Member since 2021" },
        ui.thumbnail(user.avatarURL)),
    ui.separator(),
    ui.section("Get notified about news", ui.button("news:on", "Turn on"))
})
```

<Discord>
  <div class="box">
    <div class="side"><div><b>Max</b><br>Member since 2021</div><div class="img small">avatar</div></div>
    <hr>
    <div class="side">Get notified about news <span class="btn">Turn on</span></div>
  </div>
</Discord>

## Images

A gallery shows 1 to 10 images. Use links or [files from your bot folder](./files).

```lua
ui.gallery({
    "https://example.com/one.png",
    {
        url = "https://example.com/two.png",
        description = "For screen readers",
        spoiler = true
    }
})
```

## Good to know

- A message can have up to 40 parts and 4000 characters. Parts inside of containers count too.
- `content` and `embeds` can't be used together with `ui.message`. When you change an old message with `message:update(ui.message(...))`, they are removed for you.
- A message made with `ui.message` can't be turned back into a normal one.
- If Discord rejects a message, the bot keeps running and you get the reason back:

```lua
local sent, err = interaction:reply(ui.message("Hello"))
if not sent then print(err) end
```
