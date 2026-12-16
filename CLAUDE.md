# Projekt: Brilliant Discordia Tools

Ziel: In VSCode vollständige Autovervollständigung, Hover-Doku und Typprüfung für einen Discord-Bot,
der mit Discordia (Luvit) geschrieben wird, dazu eine VSCode-Extension zum Starten des Bots.
„Brilliant“ ist das Studio des Nutzers. Sprache mit dem Nutzer: Deutsch. Alles, was man in VSCode sieht, und die
READMEs sind Englisch, diese Datei ist Deutsch.
Keine Code-Kommentare schreiben (Wunsch des Nutzers). Ausnahmen, weil sie eine Funktion haben: `---`/`---@` in `library/`
(Hover und Wiki), `-->` in `test/bot.lua`, `#region` in den READMEs, die Herkunftszeile in den generierten Dateien (Lizenz).
Was man sonst wissen muss, steht hier in dieser Datei.

## Aufbau
- `language-server/`: Definitionen für LuaLS (`library/`), Generator (`generator/`) und Test (`test/`).
  Der Bot des Nutzers zeigt in seiner `.luarc.json` auf `language-server/library`. Wird der Ordner verschoben, dort anpassen.
- `vscode-extension/`: die Extension.
- `discordia-brilliant/`: Lua-Erweiterung für den Bot (API v10, Components V2), wird in dessen `deps/` kopiert.
- `docs/`: das Wiki (VitePress), Englisch. Der Nutzer lädt `docs/dist` selbst auf sein Webhosting: https://discordia.brilliant-game.de/

## `language-server/`
Pfade in diesem Abschnitt sind relativ zu `language-server/`.
- `library/luvit-meta/`: unveränderte Kopie von https://github.com/Bilal2453/luvit-meta (Apache-2.0).
  Deckt Luvit **und** Discordia-Kern sehr vollständig ab (handgeschrieben, Events als
  `---@field on fun(self, name: "event", fn: ...)`-Overloads, Aliase mit Bindestrich wie `Message-ID-Resolvable`).
- `library/extensions/`:
  - `discordia_interactions.lua`, `discordia_components.lua`, `discordia_modals.lua`: generiert mit
    `generator/gen_ext.py` aus den `---@`-Annotationen der jeweiligen Repos (Bilal2453/*).
    Der Generator übernimmt Klassen-/Methodenblöcke, ignoriert `_private`, `---@protected` und `<!ignore>`,
    überspringt Aliase und Enums, die luvit-meta schon definiert.
  - `discordia_slash.lua`: handgeschrieben für GitSparTV/discordia-slash (keine Annotationen im Repo).
    Achtung: `Client:createGuildApplicationCommand(guild_id, id, payload)` nutzt im Code den 2. Parameter
    als Payload. Die Definition beschreibt das tatsächliche Verhalten: `(guild_id, payload)`.
  - `discordia_missing.lua`: Typen, die luvit-meta benutzt, aber nicht definiert (z. B. der von `embed`).
  - `sqlite3.lua`: handgeschrieben für SinisterRectus/lit-sqlite3 (`open`, `blob`, Connection, Statement).
  - `events.lua`: Events der Erweiterungen (`interactionCreate`, `slashCommand`, `messageCommand`,
    `userCommand`, `slashCommandAutocomplete`, `applicationCommandCreate/Update/Delete`, `modalSubmit`)
    im luvit-meta-Stil an `Client` angehängt.
  - `module_*.lua`: `---@meta <modulname>`, damit `require("discordia-slash")` usw. Typen liefern.
- `generator/build.sh`: klont/aktualisiert luvit-meta + Erweiterungen nach `.src/` und generiert neu.
- `test/run.py` + `test/bot.lua`: prüft die Definitionen mit dem echten LuaLS (`python test/run.py`).
  Erwartungen stehen als `--> ...` am Zeilenende, Zeilen ohne `-->` dürfen keine Warnung haben.
  Läuft am Ende von `build.sh` automatisch. Nach jeder Änderung an `library/` oder `generator/` ausführen.

## `vscode-extension/`
- „Brilliant Discordia Tools“ (reines JavaScript, kein Build-Schritt). Interne Namen (Befehle, Einstellungen)
  beginnen mit `brilliant.`.
- `media/panel.html`: die Oberfläche links als Webview. Farben aus dem VSCode-Theme, Figur = Logo des Nutzers als SVG.
  Sie schickt nur Befehlsnamen, erlaubt ist nur, was in `extension.js` in `commands` steht.
- `extension.js`: die Logik. Der Bot läuft als VSCode-Task, dadurch beendet VSCode ihn beim Schließen/Neuladen des
  Fensters mit. `terminate()` wirkt erst, wenn der Prozess da ist, deshalb gibt es `stopping`.
- Test: `node vscode-extension/test.js <luvit.exe> <Code.exe>` (öffnet kurz ein getrenntes VSCode mit Dummy-Bot).
  Den echten Bot nicht zum Testen starten, er meldet sich bei Discord an.

## `discordia-brilliant/`
- `api.lua`: leitet Discordia von außen auf API v10 um (Adresse, Gateway, Grund als Header, Ban-Tage, `embed` → `embeds`,
  Dateien als `files[n]`, Rechte als Text) und ergänzt neue Rechte.
  Vor einem Discordia-Update prüfen, ob Discordia das inzwischen selbst macht.
- `components.lua`: baut die Tabellen für Components V2, Formulare und Dateien. Jede neue Funktion auch in
  `language-server/library/extensions/discordia_brilliant.lua` eintragen und in `language-server/test/bot.lua` testen.
- Muss nach allen anderen Discordia-Libraries geladen werden, `discordia-components` ersetzt sonst `Message:update`.
- Test ohne Login: `.\luvit.exe deps\discordia-brilliant\test.lua` in einem Ordner mit `deps/` (Kopie, nicht der echte Bot).
- Discords Schema zum Prüfen der Tabellen: https://github.com/discord/discord-api-spec (`MessageCreateRequest`).

## `docs/`
- `npm run dev --prefix docs` zum Schreiben, `npm run build --prefix docs` zum Bauen (bricht bei toten internen Links ab).
- `api/` (alles unter „Functions“) erzeugt `api.js` bei jedem Start und Bauen aus `language-server/library/`, nie von Hand ändern.
  `parse.js` liest die Definitionen. Falsche oder fehlende Texte dort verbessern, dann stimmen Wiki und VSCode.
- `TEXT_EVENTS` und `EVENT_PARAMS` in `api.js` berichtigen Event-Typen, die in luvit-meta falsch sind oder keinen Text haben.
- Neues Modul: in `api.js` in `MODULES` eintragen und in `functions.md` in die Tabelle, Dropdown und Seitenleiste kommen von selbst.
- Einrichtung, Seitenleiste und Update kommen aus den READMEs (`<!-- #region ... -->`), nicht doppelt schreiben.
- Neue Funktion in `discordia-brilliant`: passende Seite in `docs/brilliant/` ergänzen und in `changelog.md` eintragen.
- `<Discord>` zeigt eine Nachricht ungefähr wie in Discord, die Klassen dafür stehen in `theme/Discord.vue`.
- „Discordia 3“ (`/v3/`): der Neubau des Nutzers im Repo `../Discordia`, Branch `v3`. `v3/index.md` ist von Hand geschrieben.
  `v3/reference/` erzeugt `v3.js` bei jedem Start und Bauen per `git show v3:docs/...` aus dem Discordia-Repo, egal welcher
  Branch dort ausgecheckt ist; nur Committetes landet im Wiki. Nie von Hand ändern, Texte im Discordia-Repo in den
  `--[=[ ]=]`-Blöcken verbessern und dort `luvit tools/docgen.lua` ausführen. Fehlt das Repo oder der Branch, bricht der Build ab.
  Genauso kopiert `v3.js` die Beispiel-Bots aus `examples/` nach `v3/example-code/`; `v3/examples.md` ist von Hand
  geschrieben und bindet sie mit `<<< @/v3/example-code/...` ein. Beispiele nur im Discordia-Repo ändern, dort testet
  `tests/test-examples.lua` sie.
- Nichts von fremden Servern laden (Schriften, CDN), das Wiki liegt öffentlich auf deutschem Webhosting.
- `overrides` in `package.json` hebt Vite an, weil VitePress 1.6.4 eine Version mit Sicherheitslücken vorgibt.

## Beim Ändern beachten
- Generierte Dateien nie von Hand ändern. Fehlende oder falsche Upstream-Annotationen kommen in `PATCHES` in
  `gen_ext.py`. Passt ein Patch nach einem Upstream-Update nicht mehr, bricht der Generator absichtlich ab.
- Methoden an einer vorhandenen Klasse brauchen in jeder Datei `---@class X` + `local X = {}`,
  sonst ist `X` eine unbekannte globale Variable und nichts wird vorgeschlagen.
- `---@return self` löst LuaLS bei geerbten Methoden auf die Basisklasse auf. Der Generator schreibt für
  `abstract/`-Klassen deshalb `---@generic T` / `---@param self T` / `---@return T self`.
- Ein unbekannter Typ erzeugt in LuaLS keine Warnung. Deshalb Typen im Test mit `T(...)` abfragen, nicht nur benutzen.
- `"messageCreat"` (vertippter Event-Name) wird nicht angestrichen, luvit-meta erlaubt dort absichtlich jeden String.

## Nächste Ideen des Nutzers
- Extension als Util-Pack ausbauen: Definitionen (`language-server/library/`) mitliefern und aktualisieren, Vorlagen für Commands.
- Eigenes Projekt mit Updater (z. B. Releases als VSCode-Extension oder LuaLS-Addon, automatisches Neu-Generieren
  wenn die Upstream-Repos Updates bekommen, z. B. per GitHub Action).
- discordia-slash und sqlite3 haben keine Annotationen upstream → bleiben handgeschrieben,
  bei Upstream-Änderungen per Diff prüfen.
