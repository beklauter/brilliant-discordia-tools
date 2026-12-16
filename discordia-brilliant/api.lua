local API_VERSION = 10

local null = require("json").null
local discordia = require("discordia")
local classes = discordia.class.classes
local API, Shard = classes.API, classes.Shard

local commit = API.commit
function API:commit(method, url, headers, body, ...)
    url = url:gsub("^(https://discord%.com/api)/v%d+", "%1/v" .. API_VERSION)

    local before, reason, after = url:match("^(.-[?&])reason=([^&]*)&?(.*)$")
    if reason then
        url = (before .. after):gsub("[?&]$", "")
        table.insert(headers, { "X-Audit-Log-Reason", reason })
    end

    if body and body:sub(1, 2) == "--" then
        body = body:gsub('(Content%-Disposition:form%-data;name=")file(%d+)(";filename=)', function(start, n, rest)
            return start .. "files[" .. n - 1 .. "]" .. rest
        end)
        for _, header in ipairs(headers) do
            if header[1] == "Content-Length" then header[2] = #body end
        end
    end

    return commit(self, method, url, headers, body, ...)
end

local connect = Shard.connect
function Shard:connect(url, path)
    return connect(self, url, (path:gsub("v=%d+", "v=" .. API_VERSION, 1)))
end

local EventHandler = require("discordia/libs/client/EventHandler")
EventHandler.VOICE_CHANNEL_STATUS_UPDATE = function() end
EventHandler.VOICE_CHANNEL_START_TIME_UPDATE = function() end

function API:createGuildBan(guildId, userId, query)
    local days = query and query["delete-message-days"]
    local seconds = query and query.delete_message_seconds or days and days * 24 * 60 * 60
    return self:request("PUT", ("/guilds/%s/bans/%s"):format(guildId, userId),
        seconds and { delete_message_seconds = seconds },
        query and { reason = query.reason })
end

local request = API.request
function API:request(method, endpoint, payload, ...)
    if payload then
        if payload.embed ~= nil then
            payload.embeds = payload.embed ~= null and { payload.embed } or payload.embeds or null
            payload.embed = nil
        end
        for _, key in ipairs({ "permissions", "allow", "deny" }) do
            if type(payload[key]) == "number" then payload[key] = ("%d"):format(payload[key]) end
        end
    end
    return request(self, method, endpoint, payload, ...)
end

function API:editMessage(channelId, messageId, payload, files)
    return self:request("PATCH", ("/channels/%s/messages/%s"):format(channelId, messageId), payload, nil, files)
end

local permission = discordia.enums.permission
local meta = getmetatable(permission)
local _, names = meta.__pairs()
for name, bit in pairs({
    setVoiceChannelStatus = 48, sendPolls = 49, useExternalApps = 50, pinMessages = 51, bypassSlowmode = 52
}) do
    names[name] = 2 ^ bit
end
meta.__call = getmetatable(discordia.enums.enum(names)).__call

local Permissions = discordia.Permissions
local all = {}
for name in pairs(permission) do table.insert(all, name) end

function Permissions.all()
    return Permissions.fromMany(unpack(all))
end
function Permissions:enableAll()
    self._value = Permissions.all()._value
end
local complement = Permissions.complement
function Permissions:complement(other)
    return complement(self, other or Permissions.all())
end
