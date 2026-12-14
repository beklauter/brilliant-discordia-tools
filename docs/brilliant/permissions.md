# Permissions

Discord added permissions that Discordia doesn't know yet. With `discordia-brilliant` they work everywhere Discordia takes a permission:

| Name | What it allows |
|---|---|
| `pinMessages` | Pin and unpin messages |
| `sendPolls` | Send polls |
| `bypassSlowmode` | Write without waiting for slow mode |
| `setVoiceChannelStatus` | Set the status of a voice channel |
| `useExternalApps` | Use apps that are not on the server |

```lua
if member:hasPermission("pinMessages") then
    message:pin()
end
```

```lua
role:enablePermissions("sendPolls")
```

::: warning Your bot needs `pinMessages` too
Since February 2026, "Manage Messages" is no longer enough to pin a message.
:::
