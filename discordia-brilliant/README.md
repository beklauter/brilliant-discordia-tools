# discordia-brilliant

An add-on for [Discordia](https://github.com/SinisterRectus/Discordia) that

- moves Discordia from the deprecated Discord API v8 to **v10**,
- adds simple functions for **Components V2**, Discord's new message layouts, and for **modals**, the forms that pop up, and
- adds the newest permissions, like `pinMessages`.

Discordia itself stays unchanged.

## Quick start

Copy this folder into the `deps` folder of your bot. Then load it once, **after all other discordia libraries**:

```lua
local discordia = require("discordia")
require("discordia-interactions")
local ui = require("discordia-brilliant")
```

```lua
interaction:reply(ui.message({
    ui.container({
        "# Welcome!",
        ui.separator(),
        ui.button("ticket:create", "Create ticket", { emoji = "🎫" })
    }, { color = 0x5865F2 })
}))
```

Everything else is explained in the [wiki](https://discordia.brilliant-game.de/brilliant/install.html).

## Test

Runs without a login and without internet. In your bot folder:

```
.\luvit.exe deps\discordia-brilliant\test.lua
```
