# Discordia definitions for the Lua Language Server

Autocomplete, hover docs and type checking for Discordia bots in VS Code.

## Setup

<!-- #region setup -->
1. Install the **Lua** extension (sumneko) in VS Code.
2. Put this repo somewhere permanent, for example `C:/brilliant-discordia-tools`.
3. Create a `.luarc.json` in your bot project and adjust the path:

```json
{
  "runtime.version": "LuaJIT",
  "workspace.library": ["C:/brilliant-discordia-tools/language-server/library"],
  "workspace.ignoreDir": ["deps"],
  "workspace.checkThirdParty": false
}
```

4. Press Ctrl+Shift+P and run "Reload Window".

Good to know:

- `ignoreDir` skips the real source code in `deps/`. Without it you get every suggestion twice.
- If you enabled the "Luvit" addon in the LuaLS addon manager, disable it for the same reason.
- If you also have Garry's Mod (GLua) extensions, add `"files.associations": { "*.lua": "lua" }` to `.vscode/settings.json`, because they claim `.lua` files for themselves.
<!-- #endregion setup -->

## What is in `library/`

| Path | Covers | Source |
|---|---|---|
| `luvit-meta/` | Luvit (fs, timer, json, http, coro-http, …) **and Discordia** | [Bilal2453/luvit-meta](https://github.com/Bilal2453/luvit-meta), Apache-2.0, unchanged |
| `extensions/discordia_interactions.lua` | discordia-interactions | generated from the library's annotations |
| `extensions/discordia_components.lua` | discordia-components (buttons, select menus) | generated |
| `extensions/discordia_modals.lua` | discordia-modals (modals, text inputs) | generated |
| `extensions/discordia_slash.lua` | discordia-slash | written by hand, the library has no annotations |
| `extensions/discordia_brilliant.lua` | [discordia-brilliant](../discordia-brilliant) from this repo | written by hand |
| `extensions/sqlite3.lua` | SinisterRectus/sqlite3 | written by hand |
| `extensions/events.lua` | Events of these libraries for `client:on(...)` | written by hand |

## Update

<!-- #region update -->
Run this in the repo folder (needs git and Python 3). It downloads the latest luvit-meta and libraries, regenerates the definitions and runs the test:

```
bash language-server/generator/build.sh
```
<!-- #endregion update -->

## Test

```
python language-server/test/run.py
```

This checks `test/bot.lua` with the real Lua Language Server. It uses the one from the VS Code extension, or `lua-language-server` from your PATH, or the path in the `LUA_LS` environment variable.
To add a check, add a line like ``T(expression) --> `Type` `` to `test/bot.lua`.
