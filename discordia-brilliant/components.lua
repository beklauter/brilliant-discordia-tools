local bit = require("bit")
local fs = require("fs")
local null = require("json").null
local class = require("discordia").class

local IS_COMPONENTS_V2 = 32768

local types = {
    row = 1, button = 2, select = 3, input = 4, userSelect = 5, roleSelect = 6, mentionableSelect = 7, channelSelect = 8,
    section = 9, text = 10, thumbnail = 11, gallery = 12, file = 13, separator = 14, container = 17,
    label = 18, upload = 19, radio = 21, checkboxes = 22, checkbox = 23
}
local styles = { primary = 1, secondary = 2, success = 3, danger = 4 }

local ui = {}

local function toList(children)
    if type(children) ~= "table" or children.type then children = { children } end

    local list = {}
    for i, child in ipairs(children) do
        if type(child) == "string" then
            child = ui.text(child)
        elseif child.type >= types.button and child.type <= types.channelSelect then
            child = ui.row({ child })
        end
        list[i] = child
    end
    return list
end

local function toEmoji(emoji)
    if type(emoji) ~= "string" then
        return emoji and { id = emoji.id, name = emoji.name }
    end
    local name, id = emoji:match("^<a?:([%w_]+):(%d+)>$")
    return { id = id, name = name or emoji }
end

local function toChoices(choices)
    local list = {}
    for i, choice in ipairs(choices) do
        if type(choice) == "string" then choice = { label = choice } end
        list[i] = {
            label = choice.label, value = choice.value or choice.label, description = choice.description,
            emoji = toEmoji(choice.emoji), default = choice.default
        }
    end
    return list
end

local uploads = setmetatable({}, { __mode = "k" })

local function toMedia(file)
    if file == nil or type(file) == "string" and file:match("^%a+://") then return { url = file } end

    local name = type(file) == "table" and file[1] or file:match("[^/\\]*$")
    name = name:gsub("[^%w%.%-_]", "_")
    local media = { url = "attachment://" .. name }
    uploads[media] = { name = name, path = type(file) == "string" and file, data = type(file) == "table" and file[2] }
    return media
end

local function findUploads(components, found)
    for _, value in pairs(components) do
        if uploads[value] then
            table.insert(found, uploads[value])
        elseif type(value) == "table" then
            findUploads(value, found)
        end
    end
    return found
end

function ui.text(content)
    return { type = types.text, content = tostring(content) }
end

function ui.thumbnail(url, options)
    options = options or {}
    return { type = types.thumbnail, media = toMedia(url), description = options.description, spoiler = options.spoiler }
end

function ui.gallery(images)
    local items = {}
    for i, image in ipairs(images) do
        if type(image) == "string" then image = { url = image } end
        items[i] = { media = toMedia(image.url), description = image.description, spoiler = image.spoiler }
    end
    return { type = types.gallery, items = items }
end

function ui.file(file, options)
    return { type = types.file, file = toMedia(file), spoiler = options and options.spoiler }
end

function ui.separator(options)
    options = options or {}
    return { type = types.separator, divider = options.line ~= false, spacing = options.large and 2 or 1 }
end

function ui.section(texts, accessory)
    return { type = types.section, components = toList(texts), accessory = accessory }
end

function ui.container(children, options)
    options = options or {}
    local color = options.color
    if type(color) == "table" then color = color.value end
    return { type = types.container, components = toList(children), accent_color = color, spoiler = options.spoiler }
end

function ui.row(components)
    return { type = types.row, components = components }
end

function ui.message(children)
    local message = { flags = IS_COMPONENTS_V2, components = toList(children) }

    local sent = {}
    for _, upload in ipairs(findUploads(message.components, {})) do
        local data, err = upload.data
        if not data then data, err = fs.readFileSync(upload.path) end
        if not data then error(("can't read file %q: %s"):format(upload.path, err), 2) end

        if not sent[upload.name] then
            sent[upload.name] = data
            message.files = message.files or {}
            message.attachments = message.attachments or {}
            table.insert(message.files, { upload.name, data })
            table.insert(message.attachments, { id = tostring(#message.files - 1), filename = upload.name })
        elseif sent[upload.name] ~= data then
            error(("two different files are called %q"):format(upload.name), 2)
        end
    end
    return message
end

function ui.button(id, label, options)
    options = options or {}
    local style = styles[options.style or "primary"]
    if not style then error("unknown button style: " .. tostring(options.style), 2) end
    return {
        type = types.button, custom_id = id, label = label, style = style,
        emoji = toEmoji(options.emoji), disabled = options.disabled
    }
end

function ui.link(url, label, options)
    options = options or {}
    return { type = types.button, style = 5, url = url, label = label, emoji = toEmoji(options.emoji), disabled = options.disabled }
end

local function menu(kind, id, options)
    options = options or {}
    return {
        type = types[kind], custom_id = id, placeholder = options.placeholder,
        min_values = options.min, max_values = options.max, disabled = options.disabled, required = options.required
    }
end

function ui.select(id, choices, options)
    local select = menu("select", id, options)
    select.options = toChoices(choices)
    return select
end

function ui.userSelect(id, options) return menu("userSelect", id, options) end
function ui.roleSelect(id, options) return menu("roleSelect", id, options) end
function ui.mentionableSelect(id, options) return menu("mentionableSelect", id, options) end

function ui.channelSelect(id, options)
    local select = menu("channelSelect", id, options)
    select.channel_types = options and options.channelTypes
    return select
end

function ui.modal(id, title, children)
    local components = toList(children)
    for _, child in ipairs(components) do
        if child.type ~= types.label and child.type ~= types.text then
            error("every field in a modal needs a ui.label(...) around it", 2)
        end
    end
    return { custom_id = id, title = title, components = components }
end

function ui.label(text, field, options)
    return { type = types.label, label = text, component = field, description = options and options.description }
end

function ui.input(id, options)
    options = options or {}
    return {
        type = types.input, custom_id = id, style = options.long and 2 or 1, placeholder = options.placeholder,
        value = options.value, min_length = options.min, max_length = options.max, required = options.required
    }
end

function ui.radio(id, choices, options)
    return { type = types.radio, custom_id = id, options = toChoices(choices), required = options and options.required }
end

function ui.checkboxes(id, choices, options)
    local group = menu("checkboxes", id, options)
    group.options = toChoices(choices)
    return group
end

function ui.checkbox(id, options)
    return { type = types.checkbox, custom_id = id, default = options and options.default }
end

function ui.upload(id, options)
    local upload = menu("upload", id, options)
    upload.file_types = options and options.types
    return upload
end

function ui.answers(interaction)
    local answers = {}
    local data = interaction.data
    for _, label in ipairs(data.components or {}) do
        local field = label.component
        if field then
            local answer = field.value
            if answer == nil then answer = field.values end
            if field.type == types.upload then
                for i, id in ipairs(answer) do answer[i] = data.resolved.attachments[id] or id end
            end
            if answer ~= null then answers[field.custom_id] = answer end
        end
    end
    return answers
end

local function isV2(content)
    return type(content) == "table" and bit.band(tonumber(content.flags) or 0, IS_COMPONENTS_V2) ~= 0
end

for _, cls in pairs(class.classes) do
    if class.isSubclass(cls, class.classes.TextChannel) then
        local send = cls.send
        function cls:send(content)
            if not isV2(content) then return send(self, content) end
            local data, err = self.client._api:createMessage(self._id, {
                flags = content.flags, components = content.components, attachments = content.attachments
            }, content.files)
            if not data then return nil, err end
            return self._messages:_insert(data)
        end
    end
end

local Message = class.classes.Message
local update = Message.update
function Message:update(content)
    if not isV2(content) then return update(self, content) end
    local data, err = self.client._api:editMessage(self._parent._id, self._id, {
        flags = content.flags, components = content.components, attachments = content.attachments,
        content = (self._content or "") ~= "" and null or nil,
        embeds = self._embeds and {} or nil
    }, content.files)
    if not data then return false, err end
    self:_setOldContent(data)
    self:_load(data)
    return true
end

return ui
