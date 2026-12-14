# Brilliant Discordia Tools

Run your [Discordia](https://github.com/SinisterRectus/Discordia) bot right from VS Code. Made by Brilliant.

<!-- #region usage -->
- **Side bar:** start, restart and stop the bot, see how long it has been running, choose the start file and turn auto restart on or off.
- **Editor title bar:** the same start, restart and stop buttons whenever a Lua file is open.

The icon only shows up in projects that contain `deps/discordia`.

## Settings

| Setting | Default | What it does |
|---|---|---|
| `brilliant.mainFile` | `main.lua` | The file luvit runs, relative to the project folder |
| `brilliant.autoRestart` | `false` | Restart the bot whenever a Lua file is saved (files in `deps/` are ignored) |

The bot runs with `luvit.exe` from the project folder, or with `luvit` from your PATH if there is none.
<!-- #endregion usage -->
