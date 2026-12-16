<img src="vscode-extension/media/logo.png" width="96" alt="Brilliant logo">

# Brilliant Discordia Tools

Tools for writing Discord bots with [Discordia](https://github.com/SinisterRectus/Discordia) in VS Code. Made by Brilliant.

**Wiki: [discordia.brilliant-game.de](https://discordia.brilliant-game.de/)** with guides, examples and every function of Discordia, its modules and Luvit, and the docs of [Discordia 3](https://discordia.brilliant-game.de/v3/).

| Folder | What you get |
|---|---|
| [`language-server/`](language-server) | Autocomplete, hover docs and type checking for Discordia, Luvit and common Discordia extensions |
| [`vscode-extension/`](vscode-extension) | A side bar to start, stop and restart your bot |
| [`discordia-brilliant/`](discordia-brilliant) | An add-on for your bot: Discord API v10 and simple functions for Components V2, modals and files |
| [`docs/`](docs) | The source of the [wiki](https://discordia.brilliant-game.de/) |

The tools work independently, so you can use just the ones you need.

## Install the extension

<!-- #region install -->
Needs Node.js. Run this in the repo folder:

```
cd vscode-extension
npx @vscode/vsce package --skip-license --no-dependencies -o brilliant-discordia-tools.vsix
code --install-extension brilliant-discordia-tools.vsix
```

Then press Ctrl+Shift+P and run "Reload Window".
<!-- #endregion install -->

## Set up autocomplete

See [`language-server/README.md`](language-server/README.md).

## Wiki

Needs Node.js. The first command is only needed once, the second one opens a preview that updates while you write:

```
npm install --prefix docs
npm run dev --prefix docs
```

To put it online, build it and upload everything inside of `docs/dist` to your web hosting:

```
npm run build --prefix docs
```

If it should live in a subfolder like `example.com/wiki/`, change `base` in `docs/.vitepress/config.js` and the path in `docs/public/.htaccess` first.
The pages under "Functions" are generated from the definitions in `language-server/`, so they are always up to date.
