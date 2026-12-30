<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_menu</h1>
<p align="center">The menus scripts open with <code>ESX.UI.Menu.Open</code>, in one resource.</p>
<p align="center"><a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#hooks">Hooks</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/menu.webp" width="640" alt="A menu with sliders"></p>
<p align="center"><sub>A menu with sliders. The names and numbers are samples.</sub></p>

The menus scripts open with `ESX.UI.Menu.Open`: rows to choose from (`default`), a field to type in (`dialog`) and a table with buttons (`list`). One resource in place of esx_menu_default, esx_menu_dialog and esx_menu_list. Scripts that use them work without a change.

## Install

It needs `raven_core` and `raven_lib`. Take out the three old resources, raven_menu answers to their names.

```
ensure raven_core
ensure raven_lib
ensure raven_menu
```

The character selection and the skin editor of raven_core use these menus, so start it early.

## Use

| Key | What it does |
| --- | --- |
| Up, Down | The row before, the next row |
| Left, Right | Changes the value of a row |
| Enter | Chooses the row |
| Backspace | Goes back |

A held key keeps going and gets faster, and stops at the end of the list. Players change the keys in the settings of the game. In a dialog Enter confirms and Escape cancels, in a big one Shift and Enter start a new line. Escape closes a table.

## For scripts

```lua
ESX.UI.Menu.Open("default", GetCurrentResourceName(), "shop", {
    title = "Shop",
    align = "top-left",
    elements = {
        { label = "Bread", right = "$5", rightStyle = "strong", value = "bread" },
        { label = "Water", right = "3 left", value = "water" },
        { label = "Amount", type = "slider", value = 1, min = 1, max = 20 },
        { label = "Size", type = "slider", value = 0, options = { "Small", "Large" } },
    },
}, function(data, menu)
    print(data.current.value)
end, function(data, menu)
    menu.close()
end)
```

Three fields are new, everything else is as before:

| Field | What it does |
| --- | --- |
| `right` of a row | A text at the right end of the row |
| `rightStyle` of a row | `"strong"` makes it bold, for a price |
| `buttons` of a table | The columns that may have buttons, `{ 3 }` for the third one. Without it every column may |

A slider without `max` can only go down, as in the old menus.

`menu.refresh()`, `menu.setElement()` and the others only send the rows that are different to the page. A script that closes a menu and opens it again gets the same window, without a flash. When a script stops, its menus close.

Texts may have a colour, bold parts and new lines: `<span style="color:green">`, `<b>` and `<br>`. Every other tag is dropped and nothing is ever used as HTML.

A button in a table is part of the text of its cell, `{{Fire|fire}}`. Name the columns with `buttons` when others show something players write themselves, such as their name, then it stays text there:

```lua
ESX.UI.Menu.Open("list", GetCurrentResourceName(), "staff", {
    title = "Staff",
    head = { "Name", "Grade", "" },
    buttons = { 3 },
    rows = {
        { data = { id = 7 }, cols = { "Somchai", "Chief", "{{Fire|fire}}" } },
    },
}, function(data, menu)
    print(data.data.id, data.value)
end, function(data, menu)
    menu.close()
end)
```

## Config

| File | What is in it |
| --- | --- |
| `config/config.general.lua` | The place on the screen, margins, widths, rows that show at once, size, speed of the motion, the most letters, sounds |
| `config/config.features.lua` | Every part on or off: the three kinds, holding a key, going around at the end, colours, the counter, the key hints, the rule for numbers, sounds |
| `config/config.keys.lua` | The keys players start with |
| `config/config.menus.lua` | Another place, width, title or number of rows for the menus of one script or a single menu |
| `config/config.locale.lua` | Texts |
| `config/config.events.lua` | The event of the framework when a player leaves the character. Every open menu closes then |

A typing mistake in them is named in the console at the start. With `numbers` on, a number typed into a dialog is rounded and 0 or less is refused, as before. Turn it off when your scripts check that themselves.

Your own colours go into `html/custom.css`, an example is in the file.

## Exports

All on the client.

| Export | What it does |
| --- | --- |
| `isOpen(kind)` | Whether a menu is open. `kind` is `"default"`, `"dialog"` or `"list"`, without it any of them counts |
| `getOpen()` | `{ type, namespace, name }` of the menu in front, or nil |
| `press(name)` | Does what a key does: `"up"`, `"down"`, `"left"`, `"right"`, `"enter"` or `"back"`. `false` when there was nothing to do |

## Hooks

In `config/functions/config.functions.client.lua`: `WillOpen` can change or refuse a menu and runs again when its script refreshes it, `Opened` and `Closed` tell afterwards, `PlaySound` can play another sound. For another framework change `config.framework.client.lua`.

## Load

- Nothing runs while no menu is open, and with one open only while a key is held
- The page only builds the rows that are on the screen, a list of 5,000 rows opens like one of ten
- The server only starts the resource and checks the config

## Building the page

The page is in `web`. `npm ci` and `npm run build` write it to `html`, `npm run dev` opens it in a browser with made up menus.
