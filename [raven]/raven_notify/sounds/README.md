# Your sounds

Put ogg, mp3 or wav files here and give them a name in `config/config.sounds.lua`:

```lua
bell = { file = "bell.ogg", volume = 0.5 },
```

Then `sound = "bell"` works in the config and in every export. Restart raven_notify after adding a file.
