---@meta
-- Automatisch generiert aus discordia-components

---Represents any Message Component, all other components classes should inherit from this.
---@class Component
---@field type number The component type. See componentType enumeration for further info.
---@field id string The component custom_id. Nil for some components such as Link Buttons.
---@field disabled boolean Whether the current component is disabled or not.
---@field actionRow number The Action Row this component is using.
---@overload fun(data: table, type: number): Component
local Component = {}

---Sets the provided field(s) value. If `property` is a table, `value` is ignored;
---the key of an entry is treated as the field name, and its value is the field's value.
---Otherwise if `property` is a string, `value` is required.
---Keep in mind this will validate the inputs and error if not valid.
---@generic T
---@param self T
---@param property string|table
---@param value? any
---@return T self
function Component:set(property, value) end

---Returns the value of the provided `property` name.
---@param property string
---@return any
function Component:get(property) end

---Sets the `disabled` field to `true`.
---
---Returns self.
---@generic T
---@param self T
---@return T self
function Component:disable() end

---Sets the `disabled` field to `false`.
---
---Returns self.
---@generic T
---@param self T
---@return T self
function Component:enable() end

---Returns a table value of what the raw value Discord would accept is like based on assumptions
---of the current component's field names.
---
---By design, user should never need to use this method.
---@return table
function Component:raw() end

---A container class constructed by the library to store components data
---for action row validation and caching purposes.
---@class ComponentsContainer
local ComponentsContainer = {}

---Removes all components attached to this instance and reset its cache.
---
---Returns self.
---@generic T
---@param self T
---@return T self
function ComponentsContainer:removeAllComponents() end

---Returns a table of the raw components data the Discord API expects.
---User should never need to use this method.
---You are likely doing something wrong if you are using it directly.
---@return table
function ComponentsContainer:raw() end

---A patched version of the Discordia TextChannel class and its inherited classes;
---namely GuildTextChannel and PrivateChannel.
---@class TextChannel
local TextChannel = {}

---@alias Components-Resolvable table
---Sends a new message with provided components attached to it.
---`content` is equivalent to `TextChannel:send(content)` except it supports all Discord fields.
---`components` can be any Components Resolvable, or a raw table that represents a [Discord Component](https://discord.com/developers/docs/interactions/message-components#component-object).
--- Components must be provided either by providing `components` argument, or by providing `contnet.components`.
---
---Returns the newly sent Message.
---@param content string|table
---@param components? Components-Resolvable|table
---@return Message
function TextChannel:sendComponents(content, components) end

---The Discordia Client class patched to include additional features.
---@class Client
local Client = {}

---@alias Custom-ID-Resolvable string
---Equivalent to `client:waitFor("interactionCreate", timeout, predicate)`
---except that it pre-provides a predicate for ease of use.
---If `msg` is provided, only interactionCreate event that reference this Message will pass.
---`type` is the type of the component interaction see componentType enumeration for acceptable values,
---if none specified any will match.
---`id` is the component custom_id, if none provided any id will match,
---`timeout` behave similar to waitFor's, so do `predicate`.
---@param msg? Message
---@param typ? string|number
---@param id? Custom-ID-Resolvable
---@param timeout? number
---@param predicate? function
---@return boolean
---@return ...
function Client:waitComponent(msg, typ, id, timeout, predicate) end

---@alias Button-Resolvable table
---Represents a Component of type Button. Buttons are interactive message components
---that when pressed Discord fires an interactionCreate event. The Button class
---contains methods to retrieve and set different attributes of a Button.
---
---For accepted `data` fields see Button-Resolvable.
---
---General rules you should follow:
---1. Link buttons must have `url`, and cannot have `id`. And vise versa.
---2. Link buttons do not fire `interactionCreate`; meaning you cannot listen to a link button to know when it is pressed.
---3. An Action Row can contain up to 5 buttons only, and a button can never be in the same row as a select menu.
---@class Button: Component
---@overload fun(data: Button-Resolvable, actionRow?: number): Button
local Button = {}

---Sets the `style` attribute of the Button.
---See `buttonStyle` enumeration for acceptable `style` values.
---
---Returns self.
---@param style string|number
---@return Button self
function Button:style(style) end

---Sets the `label` field of the Button. Must be in the range 0 < `label` < 81.
---
---Returns self.
---@param label string
---@return Button self
function Button:label(label) end

---Sets the `url` for a Link Button. If Button's style was not `link` it will be forcibly changed to that.
---Keep in mind, a Link Button cannot have an `id`.
---
---Returns self.
---@param url string
---@return Button self
function Button:url(url) end

---Sets an `emoji` field for the Button. `emoji` can be a string to indicate emoji name
---in which case `id` and `animated` parameters will be available for use.
---For Unicode emotes you only need to set `name` field to the desired Unicode.
---
---Returns self.
---@param emoji Emoji-Resolvable|string
---@param id? Emoji-ID-Resolvable
---@param animated? boolean
---@return Button self
function Button:emoji(emoji, id, animated) end

---@alias SelectMenu-Resolvable table
---Represents a Component of type SelectMenu.
---SelectMenus are interactive message components that offers the user multiple choices form, once one is selected an interactionCreate event is fired.
---
---For accepted `data` fields see SelectMenu-Resolvable.
---
---General rules you should follow:
---1. Only a single SelectMenu can be sent in each Action Row.
---2. SelectMenu and Buttons cannot be in the same row.
---@class SelectMenu: Component
---@overload fun(data: SelectMenu-Resolvable): SelectMenu
local SelectMenu = {}

---Creates a new option in the menu with the provided values.
---If `label` is a table you should pass rest of parameters as fields in that table, the only required fields are `label` and `value`.
---
---Returns self.
---@param label table|string
---@param value string
---@param description? string
---@param default? boolean
---@param emoji? Emoji-Resolvable
---@return SelectMenu self
function SelectMenu:option(label, value, description, default, emoji) end

---Overrides current options with the ones provided. `options` is an array of tables (25 at most),
---each representing an option, available fields for each option are: `label` and `value` required,
---`description`, `default`, `emoji` optional; See option method's parameters for more info.
---
---Returns self.
---@param options table
---@return SelectMenu self
function SelectMenu:options(options) end

---A placeholder in case nothing is specified.
---
--- Returns self.
---@param placeholder string
---@return SelectMenu self
function SelectMenu:placeholder(placeholder) end

---The least required amount of options to be selected. Must be in range 0 < `val` <= 25.
---
---Returns self.
---@param val number
---@return SelectMenu self
function SelectMenu:minValues(val) end

---The upmost amount of options to be selected. Must be in range `val` <= 25.
---
---Returns self.
---@param val number
---@return SelectMenu self
function SelectMenu:maxValues(val) end

---Represents a set of Component objects, offering an interface to control, modify, and retrieve Message Components easily.
---This is the entry point of this library and what this whole thing is about, that is, the builder.
---@class Components: ComponentsContainer
---@field buttons ArrayIterable A cache of all constructed Button objects in this instance.
---@field selectMenus ArrayIterable A cache of all constructed SelectMenu objects in this instance.
---@overload fun(data?: Components-Resolvable): Components
---@overload fun(data: table): Components
local Components = {}

---Constructs a new Button object with the initial provided data; if `data` is a string it is treated
---as if it were the `id` field. `actionRow` is an optional number of which Action Row this Button should go into.
---
---Returns self.
---@param data Button-Resolvable|Custom-ID-Resolvable
---@param actionRow? number
---@return Components self
function Components:button(data, actionRow) end

---Constructs a new SelectMenu object with the initial provided data; if `data` is a string
---it is treated as if it were the `id` field.
---
---Returns self.
---@param data SelectMenu-Resolvable|Custom-ID-Resolvable
---@return Components self
function Components:selectMenu(data) end

---Removes a previously constructed Button object with the custom_id of `id`.
---
---Returns self and the removed Button.
---@param id string
---@return Components self
---@return Button # The removed `Button` object.
function Components:removeButton(id) end

---Removes a previously constructed SelectMenu object with the custom_id of `id`.
---
---Returns self and the removed `SelectMenu` object.
---@param id string
---@return Components self
---@return SelectMenu # The removed SelectMenu object.
function Components:removeSelectMenu(id) end

---The Discordia Message class patched to include additional features.
---@class Message
---@field components table The raw table representing the components attached to this Message. See [Discord's Component Structure](https://discord.com/developers/docs/interactions/message-components#component-object) for documentations of this field.
local Message = {}

---Sets the message's components.
---If `components` is false or nil, the message's components are removed.
---
---Returns `true` on success, otherwise `nil, err`.
---@param components? Components-Resolvable|boolean
---@return boolean
function Message:setComponents(components) end

---Sets multiple properties of the message at the same time. Identical to the one in Discordia;
---except supported fields are `components`, `content`, `embed` and `embeds`.
---
---Returns `true` on success, otherwise `nil, err`.
---@param data table
---@return boolean
function Message:update(data) end

---Equivalent to `Message.channel:sendComponents(content, components)`.
---@param content string|table
---@param components? Components-Resolvable|table
---@return Message
function Message:replyComponents(content, components) end

---Equivalent to `Message.client:waitComponent(Message, ...)`.
---@param type? string|number
---@param id? Custom-ID-Resolvable
---@param timeout? number
---@param predicate? function
---@return boolean
---@return ...
function Message:waitComponent(type, id, timeout, predicate) end

---@class discordia.enums
---@field buttonStyle discordia.enums.buttonStyle
---@field componentType discordia.enums.componentType

---@class discordia.enums.buttonStyle
---@field primary number # 1
---@field secondary number # 2
---@field success number # 3
---@field danger number # 4
---@field link number # 5

---@class discordia.enums.componentType
---@field actionRow number # 1
---@field button number # 2
---@field selectMenu number # 3
---@field textInput number # 4


---@class discordia
---@field Component Component
---@field Components Components
---@field Button Button
---@field SelectMenu SelectMenu
