local discordia = require("discordia")
local interactions = require("discordia-interactions")
local components = require("discordia-components")
local modals = require("discordia-modals")
local slash = require("discordia-slash")
local sql = require("sqlite3")
local timer = require("timer")
local json = require("json")

---@param x "PROBE"
local function T(x) end

local client = discordia.Client()
local enums = discordia.enums

T(client) --> `Client`
T(client.user) --> `User`
T(discordia.Date()) --> `Date`
T(discordia.Color(1)) --> `Color`
client:run("Bot TOKEN")

client:on("messageCreate", function(message)
  T(message) --> `Message`
  T(message.channel) --> `TextChannel`
  T(message.author) --> `User`
  T(message.embed) --> `Embed`
  message.channel:send({ embed = { title = "a", fields = { { name = "b", value = "c" } } } })
  message:reply("hi")
  message:gibtEsNicht() --> undefined-field
end)

T(interactions.Interaction) --> `Interaction`
T(enums.interactionType.ping) --> `number`
T(enums.appCommandOptionType.string) --> `number`

client:on("interactionCreate", function(ia)
  T(ia) --> `Interaction`
  T(ia.member) --> `Member`
  ia.channel:send("x")
  ia.channel:sendComponents("x", {})
  ia:reply({ content = "x" }, true)
  ia:updateDeferred()
  ia:gibtEsNicht() --> undefined-field
end)

T(components.Button) --> `Button`
T(discordia.Components()) --> `Components`
T(discordia.Components():button { id = "a" }:selectMenu("b")) --> `Components`
T(discordia.Components():removeAllComponents()) --> `Components`
T(discordia.Button("a")) --> `Button`
T(discordia.Button("a"):disable():label("b"):style("primary")) --> `Button`
T(discordia.Button("a"):set("label", "b")) --> `Button`
T(discordia.SelectMenu("a")) --> `SelectMenu`
T(discordia.SelectMenu { id = "a" }:enable():option("b", "c"):placeholder("d")) --> `SelectMenu`
T(enums.buttonStyle.primary) --> `number`
T(client:waitComponent(nil, "button", "a", 1000)) --> `boolean`

client:on("messageCreate", function(message)
  T(message:replyComponents("x", {})) --> `Message`
  message:setComponents(false)
end)

T(modals.Modal) --> `Modal`
T(discordia.Modal { id = "a", title = "b" }:textInput("c", "d", "short")) --> `Modal`
T(discordia.Modal("a"):removeAllComponents()) --> `Modal`
T(discordia.TextInput("a", "b", "short")) --> `TextInput`
T(discordia.TextInput("a"):disable():label("b"):required()) --> `TextInput`
T(enums.textInputStyle.short) --> `number`
T(client:waitModal("a", 1000)) --> `boolean`

client:on("modalSubmit", function(ia)
  T(ia) --> `Interaction`
end)

local tools = slash.util.tools()
local command = tools.slashCommand("a", "b"):addOption(tools.string("c", "d"):setRequired(true))
T(command) --> `SlashCommandBuilder`
T(discordia.Client():useApplicationCommands()) --> `Client`

client:on("slashCommand", function(ia, cmd, args)
  T(ia) --> `Interaction`
  T(cmd) --> `SlashCommandData`
  T(args) --> `table`
  ia:modal(discordia.Modal("a"))
end)
client:on("messageCommand", function(ia, cmd, message)
  T(message) --> `Message`
end)
client:on("userCommand", function(ia, cmd, member)
  T(member) --> `Member`
end)
client:on("slashCommandAutocomplete", function(ia, cmd, focused, args)
  ia:autocomplete({ tools.choice("a", "b") })
end)

T((client:getGlobalApplicationCommands())) --> `Cache|nil`
T((client:createGlobalApplicationCommand(command))) --> `ApplicationCommand|nil`
T((client:getGuildApplicationCommands("1"))) --> `Cache|nil`
T((client:createGuildApplicationCommand("1", { name = "a", description = "b" }))) --> `ApplicationCommand|nil`
T((client:getGuildApplicationCommand("1", "2"))) --> `ApplicationCommand|nil`
T((client:editGuildApplicationCommand("1", "2", command))) --> `ApplicationCommand|nil`
client:getGlobalApplicationCommand("1")
client:editGlobalApplicationCommand("1", command)
client:deleteGlobalApplicationCommand("1")
client:deleteGuildApplicationCommand("1", "2")
client:getGuildApplicationCommandPermissions("1")
client:getApplicationCommandPermissions("1", "2")
client:editApplicationCommandPermissions("1", "2", {})

local ui = require("discordia-brilliant")
T(ui) --> `discordia-brilliant`
local v2 = ui.message({
  "# Hello",
  ui.container({
    ui.section("Text", ui.thumbnail("https://example.com/a.png")),
    ui.separator({ large = true }),
    ui.row({ ui.button("a", "A", { style = "danger", emoji = "🎫" }), ui.link("https://example.com", "B") }),
    ui.select("s", { "Lua", { label = "Go", value = "go" } }, { placeholder = "Pick one" }),
  }, { color = discordia.Color(1) }),
})
T(v2) --> `discordia-brilliant.Message`
T(ui.container("a", { color = 0xFF0000 })) --> `discordia-brilliant.Component`
ui.button("a", "A", { style = "red" }) --> assign-type-mismatch
ui.message(5) --> param-type-mismatch
T(ui.message({ ui.file("bot.log"), ui.file({ "a.txt", "Hi" }), ui.gallery({ "images/a.png" }) })) --> `discordia-brilliant.Message`
ui.file(5) --> param-type-mismatch
local form = ui.modal("form", "Title", {
  "# Hello",
  ui.label("Text", ui.input("text", { long = true, max = 500 }), { description = "Tell us more" }),
  ui.label("Pick", ui.radio("pick", { "Lua", { label = "Go", description = "Fast" } })),
  ui.label("Many", ui.checkboxes("many", { "a", "b" }, { min = 0, required = false })),
  ui.label("Rules", ui.checkbox("rules")),
  ui.label("Files", ui.upload("files", { types = { "image", ".pdf" } })),
  ui.label("User", ui.userSelect("user", { required = false })),
  ui.label("Channel", ui.channelSelect("channel", { max = 2, channelTypes = { 0 } })),
})
T(form) --> `discordia-brilliant.Modal`
ui.select("s", { "Lua" }, { max = "2" }) --> assign-type-mismatch
T(discordia.enums.permission.pinMessages) --> `integer`
T(discordia.enums.permission.kickMembers) --> `integer`
client:on("interactionCreate", function(ia)
  ia:reply(v2)
  ia:modal(form)
  T(ui.answers(ia)) --> `table<string, any>`
  T(ia.member:hasPermission("pinMessages")) --> `boolean`
  ia.member:hasPermission(ia.channel, "kickMembers")
  ia.member:hasPermission(true) --> param-type-mismatch
  ia.guild.defaultRole:enablePermissions("sendPolls", "kickMembers")
  ia.guild.defaultRole:enablePermissions(true) --> param-type-mismatch
  ia:reply(ui.message("a"), true)
  ia:update(v2)
  ia:editReply(v2)
end)
client:on("messageCreate", function(message)
  message.channel:send(v2)
  message:reply(v2)
  message.author:send(v2)
  message:update(v2)
  if message:hasFlag("ephemeral") and message.guild then message.guild.textChannels:iter()():bulkDelete({ message, "123" }) end
end)

local db = sql.open("bot.db")
T(db) --> `sqlite3.Connection`
T(db:prepare("INSERT INTO t VALUES(?)"):reset():bind("a")) --> `sqlite3.Statement`
db:exec("SELECT 1")
db:close()
timer.setTimeout(10, function() end)
print(json.encode({}))
