# Files

Files are uploaded together with the message. Write a path from your bot folder, or a name and the content:

```lua
channel:send(ui.message({
    ui.gallery({ "images/banner.png" }),
    ui.file("logs/bot.log"),
    ui.file({ "transcript.txt", "Hello!" })
}))
```

<Discord>
  <div class="img" style="max-width: 400px">banner.png</div>
  <div class="file" style="margin-top: 8px">📄 bot.log</div>
  <div class="file" style="margin-top: 8px">📄 transcript.txt</div>
</Discord>

This works for `ui.file`, `ui.gallery` and `ui.thumbnail`. A web link in `ui.gallery` and `ui.thumbnail` is used as it is.

## Good to know

- If a file doesn't exist, `ui.message` raises an error. If you are not sure, check it first or use `pcall`.
- Files can be up to 20 MB. Servers with boosts allow more.
- Two different files in one message need different names.
- Spaces and letters like `ä` in file names are replaced with `_`, because Discord can't match them to the message otherwise.
- `message:update` with new files removes the old files of that message.
