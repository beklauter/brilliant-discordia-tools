---@meta
-- Automatisch generiert aus discordia-modals

---@class Client
local Client = {}

---Equivalent to `client:waitFor("modalSubmit", timeout)`, but only for the modal with the custom_id `id`.
---If `id` is not provided, any modal will match. Returns `true` and the Interaction, or `false` on timeout.
---@param id? string
---@param timeout? number Milliseconds
---@return boolean success
---@return Interaction interaction
function Client:waitModal(id, timeout) end

---@alias Style-Resolvable 'short'|'paragraph' | 1|2
---@alias TextInput-Resolvable string|{id: string, label: string, style: Style-Resolvable, minLength: number, maxLength: number, required: boolean, value: string, placeholder: string}
---A component that represents [TextInput](https://discord.com/developers/docs/interactions/message-components#text-inputs).
---A TextInput is a GUI component where the user can input a piece of text.
---TextInput component can only be used in a `Modal` context.
---@class TextInput: Component
---@overload fun(data: TextInput-Resolvable, label?: string, style?: Style-Resolvable): TextInput
local TextInput = {}

---Sets the style of the TextInput.
---@param style Style-Resolvable
---@return TextInput
function TextInput:style(style) end

---Sets the label of the TextInput.
---@param label string
---@return TextInput
function TextInput:label(label) end

---Sets the minmum required amount of characters in the user input. Must be a value between 0 and 4000 inclusive.
---@param min number
---@return TextInput
function TextInput:minLength(min) end

---Sets the maximum possible amount of characters in the user input. Must be a value between 0 and 4000 inclusive.
---@param max number
---@return TextInput
function TextInput:maxLength(max) end

---Sets this TextInput as required.
---A required TextInput must be provided for the user to be able to submit the modal.
---@return TextInput
function TextInput:required() end

---Sets this TextInput as optiona.
---An optional TextInput may or may not be provided on user modal submit.
---@return TextInput
function TextInput:optional() end

---Sets a pre-provided value for the TextInput.
---The pre-provided value can be then optionally changed by the user.
---Must be a value between 1 and 4000 inclusive.
---@param value string
---@return TextInput
function TextInput:value(value) end

---Sets a placeholder for the TextInput. A placeholder is a shaded text displayed when the TextInput value is empty.
---Must be a value between 0 and 100 inclusive.
---@param placeholder string
---@return TextInput
function TextInput:placeholder(placeholder) end

---@alias Modal-Resolvable string|{id: string, title: string, [number]: TextInput-Resolvable}
---Represents a Discord modal used to display a GUI prompt for end-users.
---This is main builder for modals, the entry point of this library and where to create modals.
---@class Modal: ComponentsContainer
---@field textInputs ArrayIterable A cache of all constructed `TextInput` classes in this instance.
---@overload fun(data?: string|Modal-Resolvable): Modal
local Modal = {}

---Sets the title of the modal. A modal title is displayed as a big text in the top-center of a modal.
---@param title string
---@return Modal
function Modal:title(title) end

---Creates and assign a new `TextInput` component.
---@param data TextInput-Resolvable
---@param label string
---@param style Style-Resolvable
---@return Modal
function Modal:textInput(data, label, style) end

---Removes a previously assigned `TextInput` component from the current instance.
---@param id string
---@return Modal
function Modal:removeTextInput(id) end

---Returns the raw table structure of this modal that is accepted by Discord.
---@return table
function Modal:raw() end

---@class discordia.enums
---@field textInputStyle discordia.enums.textInputStyle

---@class discordia.enums.textInputStyle
---@field short number # 1
---@field paragraph number # 2


---@class discordia
---@field Modal Modal
---@field TextInput TextInput
