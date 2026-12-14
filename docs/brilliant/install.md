# Install discordia-brilliant

`discordia-brilliant` adds new Discord features to your bot. Discordia itself stays unchanged.

## 1. Copy the folder

Copy the `discordia-brilliant` folder into the `deps` folder of your bot:

```
your-bot/
├─ deps/
│  ├─ discordia/
│  ├─ discordia-interactions/
│  └─ discordia-brilliant/   ← here
├─ luvit.exe
└─ main.lua
```

To update it later, copy the new folder over the old one.

## 2. Load it

Load it once, **after all other discordia libraries**:

```lua
local discordia = require("discordia")
require("discordia-interactions")
local ui = require("discordia-brilliant")
```

From this line on, your bot uses [API v10](./api-v10).

::: warning The order matters
Some libraries, like `discordia-components`, replace functions of Discordia. If they load later, they also replace the ones from `discordia-brilliant`.
:::

## 3. Check it

This test runs without a login and without internet. Run it in your bot folder:

```powershell
.\luvit.exe deps\discordia-brilliant\test.lua
```

It should end with `Prüfungen ok`, which means all checks passed.

Next: [send your first message](./messages).
