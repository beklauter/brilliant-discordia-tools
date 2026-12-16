local json = require("json")

local requests, gatewayPath = {}, nil
local answers = {
    ["/users/@me"] = { id = "1", username = "Test", discriminator = "0", bot = true },
    ["/gateway/bot"] = { url = "wss://gateway.test", shards = 1 },
    ["/oauth2/applications/@me"] = { owner = { id = "2", username = "Owner", discriminator = "0" } }
}

require("coro-http").request = function(method, url, headers, body)
    local request = { method = method, url = url, raw = body, headers = {} }
    for _, header in ipairs(headers) do request.headers[header[1]] = header[2] end
    local payload = body and body:match('^%-%-.-name="payload_json".-\r\n\r\n(.-)\r\n%-%-') or body
    request.body = payload and json.decode(payload, 1, json.null)
    table.insert(requests, request)
    local answer = answers[url:match("/v%d+(/.*)")] or { id = "99", author = { id = "1" }, embeds = {}, content = "" }
    return { code = 200, { "Content-Type", "application/json" } }, json.encode(answer)
end
require("coro-websocket").connect = function(options)
    gatewayPath = options.pathname
    return nil, "nur ein Test"
end

local discordia = require("discordia")
local ui = require("./init")

local client = discordia.Client({ logFile = "", gatewayFile = "", logLevel = 0, autoReconnect = false, routeDelay = 0 })
local count = 0

local function same(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    for k, v in pairs(a) do if not same(v, b[k]) then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end
local function check(name, got, want)
    count = count + 1
    if not same(got, want) then
        error(("%s\n  erwartet: %s\n  bekommen: %s"):format(name, json.encode(want), json.encode(got)), 2)
    end
end
local function last() return requests[#requests] end

local function tests()
    check("Gateway", gatewayPath, "/?v=10&encoding=json")
    for _, request in ipairs(requests) do check("Adresse", request.url:match("^https://discord%.com/api/(v%d+)/"), "v10") end

    local guild = client._guilds:_insert({ id = "5", roles = {}, emojis = {}, stickers = {} })
    guild:kickUser("7", "Grüße & Küsse")
    check("Kick-Adresse", last().url, "https://discord.com/api/v10/guilds/5/members/7")
    check("Kick-Grund", last().headers["X-Audit-Log-Reason"], "Gr%C3%BC%C3%9Fe%20%26%20K%C3%BCsse")
    guild:kickUser("7")
    check("Kick ohne Grund", last().headers["X-Audit-Log-Reason"], nil)
    guild:banUser("7", "Spam", 2)
    check("Ban-Adresse", last().url, "https://discord.com/api/v10/guilds/5/bans/7")
    check("Ban-Grund", last().headers["X-Audit-Log-Reason"], "Spam")
    check("Ban löscht 2 Tage", last().body, { delete_message_seconds = 172800 })
    guild:banUser("7")
    check("Ban ohne alles", last().body, {})

    local channel = client._private_channels:_insert({ id = "10", type = 1, recipients = { { id = "3", username = "x" } } })
    local hello = { flags = 32768, components = { { type = 10, content = "Hallo" } } }

    check("channel:send gibt die Nachricht zurück", (channel:send(ui.message("Hallo"))).id, "99")
    check("channel:send mit V2", last().body, hello)
    channel:send("normal")
    check("channel:send normal", last().body, { content = "normal" })
    channel:send({ embed = { title = "a" } })
    check("channel:send mit Embed", last().body, { embeds = { { title = "a" } } })

    local message = channel._messages:_insert({ id = "20", author = { id = "1" }, content = "alt", embeds = { { title = "alt" } } })
    message:update(ui.message("Hallo"))
    check("normale Nachricht wird V2", last().body, { flags = 32768, components = hello.components, content = json.null, embeds = {} })
    message:update(ui.message("Hallo"))
    check("V2 bleibt V2", last().body, hello)
    message:setEmbed({ title = "neu" })
    check("setEmbed", last().body, { embeds = { { title = "neu" } } })
    message:setEmbed()
    check("setEmbed leer", last().body, { embeds = json.null })
    message:update({ content = "a", embeds = { { title = "b" } } })
    check("update mit embeds", last().body.embeds, { { title = "b" } })
    message:update({ content = "a", embed = { title = "c" } })
    check("update mit embed", last().body.embeds, { { title = "c" } })

    local button = { type = 2, custom_id = "ok", label = "Ok", style = 1 }
    check("Knopf bekommt eine Reihe", ui.message({ "a", ui.button("ok", "Ok") }).components[2], { type = 1, components = { button } })
    check("Reihe bleibt eine Reihe", ui.container({ ui.row({ ui.button("ok", "Ok") }) }).components, { { type = 1, components = { button } } })
    check("Farbe von Discordia", ui.container("a", { color = discordia.Color.fromRGB(255, 0, 0) }).accent_color, 0xFF0000)
    check("Emoji", ui.link("https://a.b", "c", { emoji = "🎫" }).emoji, { name = "🎫" })
    check("Server-Emoji", ui.link("https://a.b", "c", { emoji = "<a:cool_1:123>" }).emoji, { name = "cool_1", id = "123" })
    check("Auswahl aus Texten", ui.select("s", { "Lua" }).options, { { label = "Lua", value = "Lua" } })
    check("Falscher Stil", (pcall(ui.button, "a", "b", { style = "rot" })), false)

    local log = { "log.txt", "Hallo Log" }
    channel:send(ui.message({ ui.file(log), ui.section("a", ui.thumbnail("deps/discordia-brilliant/init.lua")) }))
    check("Datei in der Nachricht", last().body.components[1], { type = 13, file = { url = "attachment://log.txt" } })
    check("Datei als kleines Bild", last().body.components[2].accessory.media, { url = "attachment://init.lua" })
    check("Dateiliste", last().body.attachments[1], { id = "0", filename = "log.txt" })
    check("Datei heißt files[0]", last().raw:match('name="files%[0%]";filename="log.txt"\r\n.-\r\n\r\n(.-)\r\n'), "Hallo Log")
    check("Datei heißt files[1]", last().raw:match('name="files%[1%]";filename="([^"]+)"'), "init.lua")
    check("Länge stimmt", last().headers["Content-Length"], #last().raw)
    message:update(ui.message(ui.file(log)))
    check("update mit Datei", { last().method, last().raw:find("Hallo Log", 1, true) ~= nil }, { "PATCH", true })
    check("Dieselbe Datei nur einmal", #ui.message({ ui.file(log), ui.file(log) }).files, 1)
    check("Zwei Dateien, ein Name", (pcall(ui.message, { ui.file(log), ui.file({ "log.txt", "anders" }) })), false)
    check("Name ohne Sonderzeichen", ui.file({ "mein log.txt", "" }).file.url, "attachment://mein_log.txt")
    check("Datei fehlt", select(2, pcall(ui.message, ui.file("fehlt.png"))):match('can\'t read file "fehlt.png"') ~= nil, true)
    check("Links werden nicht hochgeladen", ui.message(ui.gallery({ "https://a.b/c.png" })).files, nil)
    check("Server ohne Bild", ui.thumbnail(nil).media, {})
    channel:send({ content = "a", file = log })
    check("Normale Nachricht mit Datei", last().raw:find('name="files[0]"', 1, true) ~= nil, true)

    check("Formular", ui.modal("form", "Titel", { "Text", ui.label("Betreff", ui.input("subject", { long = true, max = 50 })) }), {
        custom_id = "form", title = "Titel", components = {
            { type = 10, content = "Text" },
            { type = 18, label = "Betreff", component = { type = 4, custom_id = "subject", style = 2, max_length = 50 } }
        }
    })
    check("Feld ohne Label", (pcall(ui.modal, "a", "b", ui.select("s", { "Lua" }))), false)
    local function answer(component) return { type = 18, component = component } end
    local submitted = { data = json.decode(json.encode({ custom_id = "form", components = {
        { type = 10 },
        answer({ type = 4, custom_id = "subject", value = "Hilfe" }),
        answer({ type = 3, custom_id = "category", values = { "bug" } }),
        answer({ type = 21, custom_id = "radio", value = json.null }),
        answer({ type = 23, custom_id = "rules", value = false }),
        answer({ type = 19, custom_id = "files", values = { "77" } })
    }, resolved = { attachments = { ["77"] = { id = "77", filename = "a.png" } } } }), 1, json.null) }
    local answers = { subject = "Hilfe", category = { "bug" }, rules = false, files = { { id = "77", filename = "a.png" } } }
    check("Antworten", ui.answers(submitted), answers)
    check("Antworten nochmal lesen", ui.answers(submitted), answers)
    check("Knopf hat keine Antworten", ui.answers({ data = { custom_id = "ok" } }), {})

    local Permissions, permission = discordia.Permissions, discordia.enums.permission
    check("Neues Recht", permission.pinMessages, 2 ^ 51)
    check("Neues Recht rückwärts", permission(2 ^ 51), "pinMessages")
    check("Altes Recht", permission(permission.readMessages), "readMessages")
    check("Alle Rechte", Permissions.all():has("pinMessages", "readMessages", "bypassSlowmode"), true)
    check("Was fehlt", Permissions.fromMany("readMessages"):complement():has("pinMessages"), true)
    local role = guild._roles:_insert({ id = "8", name = "Mod", permissions = "4503599627371521", position = 1 })
    role:enablePermissions("pinMessages")
    check("Rolle wird genau verschickt", last().body.permissions, "6755399441056769")

    check("Voice-Events ohne Warnung", rawget(client._events, "VOICE_CHANNEL_STATUS_UPDATE") ~= nil
        and rawget(client._events, "VOICE_CHANNEL_START_TIME_UPDATE") ~= nil, true)

    print(count .. " Prüfungen ok")
end

coroutine.wrap(function()
    client:run("Bot TEST")
    require("timer").sleep(300)
    local ok, err = xpcall(tests, debug.traceback)
    if not ok then print("FEHLER " .. err) end
    process:exit(ok and 0 or 1)
end)()
