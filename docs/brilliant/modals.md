# Modals

A modal is a form that pops up for the user. You open it as the answer to a command or a click.

```lua
interaction:modal(ui.modal("ticket:form", "New ticket", {
    ui.label("What is it about?", ui.select("category", { "Bug", "Question" })),
    ui.label("Describe it", ui.input("text", { long = true, max = 1000 })),
    ui.label("Screenshots", ui.upload("files", {
        max = 3, types = { "image" }, required = false
    }), { description = "Up to 3 images" })
}))
```

<Discord modal="New ticket">
  <div class="field">What is it about?<div class="menu">Make a selection</div></div>
  <div class="field">Describe it<div class="input"></div></div>
  <div class="field">Screenshots<small>Up to 3 images</small><div class="input">Drop files here or browse</div></div>
</Discord>

Every field needs a `ui.label` around it. A modal can have up to 5 parts, and texts count too.

## Read the answers

When the user submits the modal, `interactionCreate` fires with the id of the modal. `ui.answers` gives you a table with your own ids:

```lua
client:on("interactionCreate", function(interaction)
    if interaction.data and interaction.data.custom_id == "ticket:form" then
        local answers = ui.answers(interaction)
        interaction:reply(answers.category[1] .. ": " .. answers.text, true)
    end
end)
```

::: warning Use different ids
Give the modal another id than the button that opens it, for example `ticket:create` and `ticket:form`. Both arrive in the same event.
:::

## Fields

| Field | What it is | Answer |
|---|---|---|
| `ui.input` | Text field, with `long = true` for several lines | A string, `""` if left empty |
| `ui.select`, `ui.userSelect`, ... | [Select menu](./buttons-and-menus#select-menus) | A list |
| `ui.radio` | Several options, the user picks one | The picked value, or `nil` |
| `ui.checkboxes` | Several options, the user can pick more than one | A list of the picked values |
| `ui.checkbox` | One checkbox | `true` or `false` |
| `ui.upload` | Upload files | A list of files with `url`, `filename` and `size` |

All of their options are in [the function list](/api/discordia-brilliant#input).

Fields are required. Set `required = false` to let the user skip one:

```lua
ui.modal("profile", "Your profile", {
    "Tell us about yourself.",
    ui.label("Name", ui.input("name", { max = 30 })),
    ui.label("Favorite language", ui.radio("language", { "Lua", "Go" })),
    ui.label("Interests", ui.checkboxes("interests", { "Games", "Music" }, {
        required = false
    })),
    ui.label("I have read the rules", ui.checkbox("rules"))
})
```

## Use an uploaded file

```lua
for _, file in ipairs(answers.files or {}) do
    print(file.filename, file.size, file.url)
end
```

Discord's links to uploaded files stop working after a while. If you want to keep a file, download it.

## Good to know

- A modal has to be the first answer. It can't be opened after `interaction:reply` or `interaction:replyDeferred`.
- You can't open a modal as the answer to another modal.
- If the user closes the modal, Discord doesn't tell you.
