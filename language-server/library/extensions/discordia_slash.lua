---@meta

---@class Client
local Client = {}

--- Turns on application commands. After this, the client emits the events `slashCommand`,
--- `messageCommand`, `userCommand` and `slashCommandAutocomplete`.
---
--- Returns the client, so you can write it in one line:
--- ```lua
--- local client = discordia.Client():useApplicationCommands()
--- ```
---@return Client
function Client:useApplicationCommands() end

--- Gets all global commands of the bot.
---@return Cache|nil commands A cache of `ApplicationCommand`
---@return string? err
function Client:getGlobalApplicationCommands() end

--- Creates a global command, which works in every server.
--- ```lua
--- client:createGlobalApplicationCommand({ name = "ping", description = "Says pong" })
--- ```
---@param payload ApplicationCommandPayload
---@return ApplicationCommand|nil
---@return string? err
function Client:createGlobalApplicationCommand(payload) end

--- Gets a global command by its id, as a raw table.
---@param id string
---@return table|nil
---@return string? err
function Client:getGlobalApplicationCommand(id) end

--- Changes a global command.
---@param id string
---@param payload ApplicationCommandPayload
---@return table|nil
---@return string? err
function Client:editGlobalApplicationCommand(id, payload) end

--- Deletes a global command.
---@param id string
---@return table|nil
---@return string? err
function Client:deleteGlobalApplicationCommand(id) end

--- Gets all commands of a guild.
---@param guild_id string
---@return Cache|nil commands A cache of `ApplicationCommand`
---@return string? err
function Client:getGuildApplicationCommands(guild_id) end

--- Creates a command that only works in one guild. Good for testing.
--- ```lua
--- client:createGuildApplicationCommand(guild.id, { name = "ping", description = "Says pong" })
--- ```
---@param guild_id string
---@param payload ApplicationCommandPayload
---@return ApplicationCommand|nil
---@return string? err
function Client:createGuildApplicationCommand(guild_id, payload) end

--- Gets a command of a guild by its id.
---@param guild_id string
---@param id string
---@return ApplicationCommand|nil
---@return string? err
function Client:getGuildApplicationCommand(guild_id, id) end

--- Changes a command of a guild.
---@param guild_id string
---@param id string
---@param payload ApplicationCommandPayload
---@return ApplicationCommand|nil
---@return string? err
function Client:editGuildApplicationCommand(guild_id, id, payload) end

--- Deletes a command of a guild.
---@param guild_id string
---@param id string
---@return table|nil
---@return string? err
function Client:deleteGuildApplicationCommand(guild_id, id) end

--- Gets the permissions of all commands of a guild, as a raw table.
---@param guild_id string
---@return table|nil
---@return string? err
function Client:getGuildApplicationCommandPermissions(guild_id) end

--- Gets the permissions of one command, as a raw table.
---@param guild_id string
---@param id string
---@return table|nil
---@return string? err
function Client:getApplicationCommandPermissions(guild_id, id) end

--- Changes the permissions of a command.
---@param guild_id string
---@param id string
---@param payload table
---@return table|nil
---@return string? err
function Client:editApplicationCommandPermissions(guild_id, id, payload) end

--- The data of a command, as it is sent to Discord. You can write this table yourself or build it with `tools.slashCommand`.
---@class ApplicationCommandPayload
---@field name string
---@field description? string
---@field type? number `discordia.enums.appCommandType`
---@field options? ApplicationCommandOptionPayload[]
---@field default_permission? boolean

--- The data of one option of a command.
---@class ApplicationCommandOptionPayload
---@field name string
---@field description string
---@field type number `discordia.enums.appCommandOptionType`
---@field required? boolean
---@field choices? {name: string, value: string|number}[]
---@field options? ApplicationCommandOptionPayload[]
---@field channel_types? number[]
---@field min_value? number
---@field max_value? number
---@field autocomplete? boolean

--- The `cmd` argument of the events `slashCommand`, `messageCommand` and `userCommand`. The same table as `ia.data`.
---@class SlashCommandData
---@field id string The id of the command
---@field name string The name of the command
---@field type number `discordia.enums.appCommandType`
---@field options? table The raw options from Discord
---@field resolved? table The users, members, roles, channels and messages that belong to the options
---@field parsed_options? table The options as `{name = value}`. Users, channels and roles are already objects
---@field target_id? string The target of a user or message command
---@field message? Message Only for `messageCommand`
---@field member? Member Only for `userCommand`
---@field focused? table Only for autocomplete
---@field focused_option? table Only for autocomplete

--- A command that is registered at Discord.
---@class ApplicationCommand: Snowflake
---@field guild Guild|nil The guild, if the command only works in one
---@field type number `discordia.enums.appCommandType`
---@field printableType string `"Slash Command"`, `"User Command"` or `"Message Command"`
---@field application_id string
---@field mentionString string|nil A clickable mention, only for slash commands: `</name:id>`
---@field name string
---@field description string
---@field options table|nil
---@field default_permission boolean|nil
---@field version string
local ApplicationCommand = {}

--- Gets the permissions of the command, as a raw table. Only works for commands of a guild.
---@param guild_id? string Not used by the library
---@return table|nil
---@return string? err
function ApplicationCommand:getPermissions(guild_id) end

--- Changes the permissions of the command. Only works for commands of a guild.
---@param payload table
---@return table|nil
---@return string? err
function ApplicationCommand:editPermissions(payload) end

--- Deletes the command. Only works for commands of a guild, otherwise it throws an error.
---@return table|nil
---@return string? err
function ApplicationCommand:delete() end

---@class discordia-slash
---@field util discordia-slash.util

--- The `util` table of the module.
---@class discordia-slash.util
local util = {}

--- Adds the built-in `/appcmd` command to a guild, which lets you manage your commands in Discord.
---@param client Client
---@param guild Guild
function util.appcmd(client, guild) end

--- Adds a test command to a guild.
---@param client Client
---@param guild Guild
function util.test(client, guild) end

--- Returns the functions to build commands.
--- ```lua
--- local tools = require("discordia-slash").util.tools()
--- ```
---@return discordia-slash.tools
function util.tools() end

--- Functions to build commands and to answer them. You get this table from `util.tools`.
---@class discordia-slash.tools
local tools = {}

--- Returns the options of the used subcommand and its path as a string,
--- for example `"do.ban"` for `/action do ban`.
---@param cmd SlashCommandData
---@return table? options
---@return string path
function tools.getSubCommand(cmd) end

--- Replies with an error message that only the user can see, and prints it to the console.
---@param ia Interaction
---@param err any
function tools.userError(ia, err) end

--- Like `tools.userError`, but also shows the stack trace.
---@param ia Interaction
---@param err any
---@param trace? string
function tools.devError(ia, err, trace) end

--- Replies with "Invalid argument". Only the user can see it.
---@param ia Interaction
---@param arg string
---@param comment? string
function tools.argError(ia, arg, comment) end

--- Returns a short text about a command: its name, type and id.
---@param cmd ApplicationCommand
---@return string
function tools.serializeApplicationCommand(cmd) end

--- Replies like `Interaction:reply` and calls `tools.userError` if that fails.
---@param ia Interaction
---@param content string|table
---@param ephemeral? boolean
function tools.tryReply(ia, content, ephemeral) end

--- A choice for `SlashOptionBuilder:addChoice`.
---@param name string What the user sees
---@param value string|number What your bot gets
---@return {name: string, value: string|number}
function tools.choice(name, value) end

--- A permission entry for a user.
---@param user_id string
---@param allow_type boolean `true` allows the command, `false` forbids it
---@return table
function tools.userPermission(user_id, allow_type) end

--- A permission entry for a role.
---@param role_id string
---@param allow_type boolean `true` allows the command, `false` forbids it
---@return table
function tools.rolePermission(role_id, allow_type) end

--- A permission entry for a user, member or role object.
---@param object User|Member|Role
---@param allow_type boolean `true` allows the command, `false` forbids it
---@return table
function tools.permission(object, allow_type) end

--- An empty command. `tools.slashCommand`, `tools.userCommand` and `tools.messageCommand` are shorter.
---@return SlashCommandBuilder
function tools.applicationCommand() end

--- Builds a slash command.
--- ```lua
--- local cmd = tools.slashCommand("say", "Repeats your text")
---     :addOption(tools.string("text", "What should I say?"):setRequired(true))
---
--- client:createGuildApplicationCommand(guild.id, cmd)
--- ```
---@param name string
---@param description string
---@return SlashCommandBuilder
function tools.slashCommand(name, description) end

--- A command in the right-click menu of a user, under "Apps".
---@param name string
---@return SlashCommandBuilder
function tools.userCommand(name) end

--- A command in the right-click menu of a message, under "Apps".
---@param name string
---@return SlashCommandBuilder
function tools.messageCommand(name) end

--- An empty option. The functions below are shorter.
---@return SlashOptionBuilder
function tools.option() end

--- A subcommand, like `add` in `/role add`.
---@param name string
---@param description string
---@return SlashOptionBuilder
function tools.subCommand(name, description) end

--- A group of subcommands.
---@param name string
---@param description string
---@return SlashOptionBuilder
function tools.subCommandGroup(name, description) end

--- An option for text.
---@param name string
---@param description string
---@return SlashOptionBuilder
function tools.string(name, description) end

--- An option for whole numbers.
---@param name string
---@param description string
---@return SlashOptionBuilder
function tools.integer(name, description) end

--- An option for true or false.
---@param name string
---@param description string
---@return SlashOptionBuilder
function tools.boolean(name, description) end

--- An option to choose a user.
---@param name string
---@param description string
---@return SlashOptionBuilder
function tools.user(name, description) end

--- An option to choose a channel.
---@param name string
---@param description string
---@return SlashOptionBuilder
function tools.channel(name, description) end

--- An option to choose a role.
---@param name string
---@param description string
---@return SlashOptionBuilder
function tools.role(name, description) end

--- An option to choose a user or a role.
---@param name string
---@param description string
---@return SlashOptionBuilder
function tools.mentionable(name, description) end

--- An option for numbers, also with decimals.
---@param name string
---@param description string
---@return SlashOptionBuilder
function tools.number(name, description) end

--- An option to upload a file.
---@param name string
---@param description string
---@return SlashOptionBuilder
function tools.attachment(name, description) end

--- Builds a command step by step. Give it to `Client:createGuildApplicationCommand` when you are done.
---@class SlashCommandBuilder: ApplicationCommandPayload
local SlashCommandBuilder = {}
---@param name string
---@return self
function SlashCommandBuilder:setName(name) end
---@param description string
---@return self
function SlashCommandBuilder:setDescription(description) end
---@param option SlashOptionBuilder|ApplicationCommandOptionPayload
---@return self
function SlashCommandBuilder:addOption(option) end
--- **Broken in discordia-slash:** always throws an error. Use `SlashCommandBuilder:addOption` instead.
---@param options (SlashOptionBuilder|ApplicationCommandOptionPayload)[]
---@return self
function SlashCommandBuilder:setOptions(options) end
---@param type number `discordia.enums.appCommandType`
---@return self
function SlashCommandBuilder:setType(type) end
---@param default_permission boolean
---@return self
function SlashCommandBuilder:setDefaultPermission(default_permission) end

--- Builds an option of a command step by step.
---@class SlashOptionBuilder: ApplicationCommandOptionPayload
local SlashOptionBuilder = {}
---@param name string
---@return self
function SlashOptionBuilder:setName(name) end
---@param description string
---@return self
function SlashOptionBuilder:setDescription(description) end
---@param type number `discordia.enums.appCommandOptionType`
---@return self
function SlashOptionBuilder:setType(type) end
---@param option SlashOptionBuilder|ApplicationCommandOptionPayload
---@return self
function SlashOptionBuilder:addOption(option) end
--- **Broken in discordia-slash:** always throws an error. Use `SlashOptionBuilder:addOption` instead.
---@param options (SlashOptionBuilder|ApplicationCommandOptionPayload)[]
---@return self
function SlashOptionBuilder:setOptions(options) end
---@param required boolean
---@return self
function SlashOptionBuilder:setRequired(required) end
---@param choice {name: string, value: string|number}
---@return self
function SlashOptionBuilder:addChoice(choice) end
--- **Broken in discordia-slash:** always throws an error. Use `SlashOptionBuilder:addChoice` instead.
---@param choices {name: string, value: string|number}[]
---@return self
function SlashOptionBuilder:setChoices(choices) end
--- **Broken in discordia-slash:** always throws an error. Set the field yourself: `option.channel_types = { 0 }`.
---@param channel_type number `discordia.enums.channelType`
---@return self
function SlashOptionBuilder:addChannelType(channel_type) end
--- **Broken in discordia-slash:** always throws an error. Set the field yourself: `option.channel_types = { 0 }`.
---@param channel_types number[]
---@return self
function SlashOptionBuilder:setChannelTypes(channel_types) end
---@param min_value number
---@return self
function SlashOptionBuilder:setMinValue(min_value) end
---@param max_value number
---@return self
function SlashOptionBuilder:setMaxValue(max_value) end
---@param autocomplete boolean
---@return self
function SlashOptionBuilder:setAutocomplete(autocomplete) end
