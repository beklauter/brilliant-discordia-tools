---@meta
-- Automatisch generiert aus discordia-interactions

---Represents a [Discord Interaction](https://discord.com/developers/docs/interactions/receiving-and-responding#interactions)
---allowing you to receive and respond to user interactions.
---
---Note that on `interactionCreate` event Discord sends *partial* Guild/Channel/Member objects,
---that means, any object obtained with the Interaction may or may not have specific properties set.
---@class Interaction: Snowflake
---@field applicationId string The application's unique snowflake ID.
---@field type number The Interaction's type, see `enums.interactionType`.
---@field guildId string? The Snowflake ID of the guild the interaction was sent from, if any.
---@field guild Guild? The Guild object the interaction was sent from. Equivalent to `Client:getGuild(Interaction.guildId)`.
---@field channelId string The Snowflake ID of the channel the interaction was sent from. Should always be provided, but keep in mind Discord flags it as optional for future-proofing.
---@field channel GuildTextChannel|GuildVoiceChannel|PrivateChannel|nil The Channel object the interaction was sent from. Equivalent to `Client:getChannel(Interaction.channelId)`. Can be `GuildTextChannel`, `GuildVoiceChannel` or `PrivateChannel`.
---@field message Message? The message the components that invoked this interaction are attached to. Only provided for components-based interactions.
---@field member Member? The member who invoked this interaction, if it was invoked in the context of a guild.
---@field user User? The user that invoked this interaction, should be always available but always check.
---@field data table The raw data of the interaction. See [Interaction Data Structure](https://discord.com/developers/docs/interactions/receiving-and-responding#interaction-object-resolved-data-structure). Should be always available but Discord may not provide it in the future for some scenarios.
---@field token string The interaction token. This is a secret and shouldn't be exposed, if leaked anyone can send messages on behalf of your bot.
---@field version string The interaction version, currently this is always set to `1`.
---@field appPermissions Permissions The permissions the app has in the source location of the interaction.
---@field locale string? The locale settings of the user who executed this interaction, see [languages](https://discord.com/developers/docs/reference#locales) for list of possible values. Always available except on PING interactions.
---@field guildLocale string The guild's preferred locale, if the interaction was executed in a guild, see [languages](https://discord.com/developers/docs/reference#locales) for list of possible values.
---@field entitlements table An array of raw [Entitlement](https://discord.com/developers/docs/resources/entitlement#entitlement-object) objects for monetized apps the user that invoked this interaction has.
---@field integrationOwners table Mapping of installation contexts that the interaction was authorized for to related user or guild IDs. See [Authorizing Integration Owners Object](https://discord.com/developers/docs/interactions/receiving-and-responding#interaction-object-authorizing-integration-owners-object) for details
---@field context number? The context in which this interaction was invoked, see `enums.interactionContextType`.
local Interaction = {}

---Sends an interaction reply. An initial response is sent on the first call,
---if an initial response has already been sent a followup message is sent instead.
---If the initial response was a deferred response, calling this will edit the deferred message.
---
---Returns Message on success, otherwise `nil, err`.
---If `Interaction.channel` was not available, `true` will be returned instead of Message.
---@param content string|table
---@param isEphemeral? boolean
---@return Message|boolean
function Interaction:reply(content, isEphemeral) end

---Sends a deferred interaction reply.
---Deferred replies can only be sent as initial responses.
---A deferred reply displays "Bot is thinking..." to users, and once `:reply` is called again, the deferred message will be edited.
---
---Returns Message on success, otherwise `nil, err`.
---If `Interaction.channel` was not available, `true` will be returned instead of Message.
---@param isEphemeral? boolean
---@return Message|boolean
function Interaction:replyDeferred(isEphemeral) end

---Fetches a previously sent interaction response.
---If `id` was not provided, the original interaction response is fetched instead.
---@param id? Message-ID-Resolvable
---@return Message
function Interaction:getReply(id) end

---Modifies a previously sent interaction response.
---If `id` was not provided, the initial interaction response is edited instead.
---@param content table|string
---@param id? Message-ID-Resolvable
---@return boolean
function Interaction:editReply(content, id) end

---Deletes a previously sent response. If response `id` was not provided, original interaction response is deleted instead.
---If `id` was not provided, the initial interaction response is deleted instead.
---
---Returns `true` on success, otherwise `false, err`.
---@param id? Message-ID-Resolvable
---@return boolean
function Interaction:deleteReply(id) end

---Responds to a component-based interaction by editing the message that the component is attached to.
---
---Returns `true` on success, otherwise `false, err`.
---@param content table|string
---@return boolean
function Interaction:update(content) end

---Responds to a component-based interaction by acknowledging the interaction.
---Once `update` is called, the components message will be edited.
---
---Returns `true` on success, otherwise `false, err`.
---@return boolean
function Interaction:updateDeferred() end

---Responds to an autocomplete interaction.
---`choices` is an array of tables with the fields `name` and `value`.
---For example: `{{name = "choice#1", value = "val1"}, {name = "choice#2", value = "val2"}}`.
---
---See [option choice structure](https://discord.com/developers/docs/interactions/application-commands#application-command-object-application-command-option-choice-structure) for more information on how to set a locale.
---
---Returns `true` on success, otherwise `false, err`.
---@param choices table
---@return boolean
function Interaction:autocomplete(choices) end

---Responds to an interaction by opening a Modal, also known as Text Inputs.
---By default this method takes the [raw structure](https://discord.com/developers/docs/interactions/message-components#text-inputs) defined by Discord
---but other extensions may also provide their own abstraction, see for example [discordia-modals](https://github.com/Bilal2453/discordia-modals/wiki/Modal).
---
---Returns `true` on success, otherwise `false, err`.
---@param modal table
---@return boolean
function Interaction:modal(modal) end

---@class discordia.enums
---@field interactionType discordia.enums.interactionType
---@field interactionContextType discordia.enums.interactionContextType
---@field interactionCallbackType discordia.enums.interactionCallbackType
---@field applicationIntegrationType discordia.enums.applicationIntegrationType
---@field appCommandType discordia.enums.appCommandType
---@field appCommandOptionType discordia.enums.appCommandOptionType
---@field appCommandPermissionType discordia.enums.appCommandPermissionType
---@field componentType discordia.enums.componentType

---@class discordia.enums.interactionType
---@field ping number # 1
---@field applicationCommand number # 2
---@field messageComponent number # 3
---@field applicationCommandAutocomplete number # 4
---@field modalSubmit number # 5

---@class discordia.enums.interactionContextType
---@field guild number # 1
---@field botDm number # 2
---@field privateChannel number # 3

---@class discordia.enums.interactionCallbackType
---@field pong number # 1
---@field channelMessage number # 4
---@field deferredChannelMessage number # 5
---@field deferredUpdateMessage number # 6
---@field updateMessage number # 7
---@field applicationCommandAutocompleteResult number # 8
---@field modal number # 9
---@field premiumRequired number # 10
---@field launchActivity number # 12

---@class discordia.enums.applicationIntegrationType
---@field guildInstall number # 0
---@field userInstall number # 2

---@class discordia.enums.appCommandType
---@field chatInput number # 1
---@field user number # 2
---@field message number # 3

---@class discordia.enums.appCommandOptionType
---@field subCommand number # 1
---@field subCommandGroup number # 2
---@field string number # 3
---@field integer number # 4
---@field boolean number # 5
---@field user number # 6
---@field channel number # 7
---@field role number # 8
---@field mentionable number # 9
---@field number number # 10
---@field attachment number # 11

---@class discordia.enums.appCommandPermissionType
---@field role number # 1
---@field user number # 2

---@class discordia.enums.componentType
---@field actionRow number # 1
---@field button number # 2
---@field selectMenu number # 3
---@field textInput number # 4

