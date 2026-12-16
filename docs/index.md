---
layout: home
hero:
  name: Brilliant Discordia Tools
  text: Discord bots in Lua
  tagline: Suggestions while you type, a start button in VS Code, and the newest Discord features for Discordia.
  actions:
    - { text: Get started, link: /guide/getting-started }
    - { text: Functions, link: /functions, theme: alt }
features:
  - title: Suggestions in VS Code
    details: Autocomplete, docs on hover and type checking for Discordia, Luvit and common extensions.
    link: /guide/autocomplete
  - title: Start button in VS Code
    details: Start, stop and restart your bot from the side bar, or on every save.
    link: /guide/side-bar
  - title: discordia-brilliant
    details: An add-on for your bot with API v10, Components V2, modals and file uploads.
    link: /brilliant/install
  - title: Discordia 3
    details: A rebuild of Discordia with slash commands, components and voice built in. Work in progress.
    link: /v3/
---

<div class="demo vp-doc">

```lua
interaction:reply(ui.message({
    ui.container({
        "# Welcome!",
        ui.section("Read the rules first.",
            ui.button("rules:show", "Show rules")),
        ui.separator(),
        ui.row({
            ui.button("ticket:create", "Create ticket", {
                style = "success", emoji = "🎫"
            }),
            ui.link("https://example.com", "Website")
        })
    }, { color = 0x5865F2 })
}))
```

<Discord>
  <div class="box" style="--bar: #5865f2">
    <div class="title">Welcome!</div>
    <div class="side">Read the rules first. <span class="btn">Show rules</span></div>
    <hr>
    <div class="btns"><span class="btn success">🎫 Create ticket</span><span class="btn secondary">Website ↗︎</span></div>
  </div>
</Discord>

</div>
