---@meta

--- A message made of Components V2. Create it with `ui.message(...)`.
---@class discordia-brilliant.Message
---@field flags integer
---@field components table[]
---@field files? table[]
---@field attachments? table[]

--- A form that pops up for the user. Create it with `ui.modal(...)` and open it with `interaction:modal(...)`.
---@class discordia-brilliant.Modal
---@field custom_id string
---@field title string
---@field components table[]

--- One part of a Components V2 message, for example a text or a button.
---@class discordia-brilliant.Component
---@field type integer

--- Plain strings become texts. Buttons and select menus outside of `ui.row` get their own row.
---@alias discordia-brilliant.Children string|discordia-brilliant.Component|(string|discordia-brilliant.Component)[]

--- `"🎫"`, a custom emoji like `"<:name:id>"`, or a Discordia `Emoji`.
---@alias discordia-brilliant.Emoji string|Emoji

--- A file from your bot folder like `"images/logo.png"`, or a name and its content like `{ "log.txt", "Hello" }`.
---@alias discordia-brilliant.File string|{[1]: string, [2]: string}

--- One option to pick. A plain string is used as label and value.
---@alias discordia-brilliant.Choice string|{label: string, value?: string, description?: string, default?: boolean}

---@class discordia-brilliant.MenuOptions
---@field placeholder? string Gray text while nothing is picked
---@field min? integer Minimum number of picks
---@field max? integer Maximum number of picks
---@field disabled? boolean Only in messages
---@field required? boolean Only in modals. `false` lets the user skip it

---@class discordia-brilliant
local ui = {}

--- Builds a Components V2 message. Works with `interaction:reply`, `interaction:update`, `interaction:editReply`,
--- `channel:send`, `user:send`, `message:reply` and `message:update`.
---
--- Discord allows up to 40 components and 4000 characters per message. Normal `content` and `embeds` can't be added.
--- Files used by `ui.file`, `ui.thumbnail` and `ui.gallery` are read here. If one doesn't exist, you get an error.
--- ```lua
--- interaction:reply(ui.message({
---     ui.container({
---         "# Hello!",
---         ui.button("hello:again", "Say it again")
---     }, { color = 0x5865F2 })
--- }))
--- ```
---@param children discordia-brilliant.Children
---@return discordia-brilliant.Message
function ui.message(children) end

--- A box around other components, with an optional colored bar on the left. Similar to an embed.
---@param children discordia-brilliant.Children
---@param options? {color?: Color-Resolvable, spoiler?: boolean}
---@return discordia-brilliant.Component
function ui.container(children, options) end

--- 1 to 3 texts with a button or a thumbnail on the right.
---@param texts string|string[]
---@param accessory discordia-brilliant.Component `ui.button`, `ui.link` or `ui.thumbnail`
---@return discordia-brilliant.Component
function ui.section(texts, accessory) end

--- Puts up to 5 buttons next to each other, or holds one select menu.
---@param components discordia-brilliant.Component[]
---@return discordia-brilliant.Component
function ui.row(components) end

--- A text with Markdown. You can also just write the string itself.
---@param content string
---@return discordia-brilliant.Component
function ui.text(content) end

--- A small image for `ui.section`.
---@param url string|discordia-brilliant.File A link or a file
---@param options? {description?: string, spoiler?: boolean}
---@return discordia-brilliant.Component
function ui.thumbnail(url, options) end

--- 1 to 10 images or videos in a grid.
---@param images (string|{url: string|discordia-brilliant.File, description?: string, spoiler?: boolean})[] Links or files
---@return discordia-brilliant.Component
function ui.gallery(images) end

--- A file to download. Up to 20 MB by default.
--- ```lua
--- ui.file("logs/bot.log")
--- ui.file({ "transcript.txt", "Hello!" })
--- ```
---@param file discordia-brilliant.File
---@param options? {spoiler?: boolean}
---@return discordia-brilliant.Component
function ui.file(file, options) end

--- Space between two components. `line = false` hides the line, `large = true` makes the gap bigger.
---@param options? {line?: boolean, large?: boolean}
---@return discordia-brilliant.Component
function ui.separator(options) end

--- A clickable button. A click fires `interactionCreate` with your `id` in `interaction.data.custom_id`.
---@param id string Your own name for the button, up to 100 characters. Must be unique within the message.
---@param label? string
---@param options? {style?: "primary"|"secondary"|"success"|"danger", emoji?: discordia-brilliant.Emoji, disabled?: boolean}
---@return discordia-brilliant.Component
function ui.button(id, label, options) end

--- A button that opens a website. It does not fire an event.
---@param url string
---@param label? string
---@param options? {emoji?: discordia-brilliant.Emoji, disabled?: boolean}
---@return discordia-brilliant.Component
function ui.link(url, label, options) end

--- A select menu with your own choices. The picked values are in `interaction.data.values`.
---@param id string
---@param choices (string|{label: string, value?: string, description?: string, emoji?: discordia-brilliant.Emoji, default?: boolean})[] Up to 25
---@param options? discordia-brilliant.MenuOptions
---@return discordia-brilliant.Component
function ui.select(id, choices, options) end

--- A select menu with the users of the server.
---@param id string
---@param options? discordia-brilliant.MenuOptions
---@return discordia-brilliant.Component
function ui.userSelect(id, options) end

--- A select menu with the roles of the server.
---@param id string
---@param options? discordia-brilliant.MenuOptions
---@return discordia-brilliant.Component
function ui.roleSelect(id, options) end

--- A select menu with users and roles.
---@param id string
---@param options? discordia-brilliant.MenuOptions
---@return discordia-brilliant.Component
function ui.mentionableSelect(id, options) end

--- A select menu with the channels of the server.
---@param id string
---@param options? discordia-brilliant.MenuOptions|{channelTypes?: integer[]}
---@return discordia-brilliant.Component
function ui.channelSelect(id, options) end

--- A form that pops up for the user. Open it with `interaction:modal(...)` as the first answer to a command or click.
--- It can have 1 to 5 parts, each a `ui.label` or a text.
---
--- When the user submits it, `interactionCreate` fires with your `id` in `interaction.data.custom_id`.
--- Read the input with `ui.answers(interaction)`.
--- ```lua
--- interaction:modal(ui.modal("ticket:form", "New ticket", {
---     ui.label("What is it about?", ui.select("category", { "Bug", "Question" })),
---     ui.label("Describe it", ui.input("text", { long = true }))
--- }))
--- ```
---@param id string
---@param title string Up to 45 characters
---@param children discordia-brilliant.Children
---@return discordia-brilliant.Modal
function ui.modal(id, title, children) end

--- The heading of a field in a modal. Every field needs one.
---@param text string Up to 45 characters
---@param field discordia-brilliant.Component `ui.input`, `ui.radio`, `ui.checkboxes`, `ui.checkbox`, `ui.upload` or a select menu
---@param options? {description?: string}
---@return discordia-brilliant.Component
function ui.label(text, field, options) end

--- A text field for a modal. `long = true` allows several lines. Answer: a string, `""` if left empty.
---@param id string
---@param options? {long?: boolean, placeholder?: string, value?: string, min?: integer, max?: integer, required?: boolean}
---@return discordia-brilliant.Component
function ui.input(id, options) end

--- 2 to 10 options in a modal where the user picks one. Answer: the picked value, or `nil`.
---@param id string
---@param choices discordia-brilliant.Choice[]
---@param options? {required?: boolean}
---@return discordia-brilliant.Component
function ui.radio(id, choices, options) end

--- 1 to 10 options in a modal where the user can pick several. Answer: a list of the picked values.
---@param id string
---@param choices discordia-brilliant.Choice[]
---@param options? {min?: integer, max?: integer, required?: boolean}
---@return discordia-brilliant.Component
function ui.checkboxes(id, choices, options) end

--- A single checkbox in a modal. Answer: `true` or `false`.
---@param id string
---@param options? {default?: boolean}
---@return discordia-brilliant.Component
function ui.checkbox(id, options) end

--- A field in a modal where the user can upload files. Answer: a list of files with `url`, `filename` and `size`.
---@param id string
---@param options? {min?: integer, max?: integer, types?: string[], required?: boolean} `types` can be `"image"`, `"video"`, `"audio"` or endings like `".pdf"`
---@return discordia-brilliant.Component
function ui.upload(id, options) end

--- Reads what the user entered into a modal, as a table with your ids.
--- ```lua
--- local answers = ui.answers(interaction)
--- print(answers.text, answers.category[1])
--- ```
--- Select menus always give a list. Users, roles and channels are given as ids.
---@param interaction Interaction
---@return table<string, any>
function ui.answers(interaction) end

---@alias discordia.enums.permission_key
---|"setVoiceChannelStatus" # 0x1000000000000 (discordia-brilliant)
---|"sendPolls" # 0x2000000000000 (discordia-brilliant)
---|"useExternalApps" # 0x4000000000000 (discordia-brilliant)
---|"pinMessages" # 0x8000000000000 (discordia-brilliant)
---|"bypassSlowmode" # 0x10000000000000 (discordia-brilliant)

---@class discordia.enums.permission
---@field setVoiceChannelStatus integer
---@field sendPolls integer
---@field useExternalApps integer
---@field pinMessages integer
---@field bypassSlowmode integer

---@class Member
---@field hasPermission fun(self: self, perm: Permission-Resolvable): boolean
---@field hasPermission fun(self: self, channel: Channel?, perm: Permission-Resolvable): boolean
