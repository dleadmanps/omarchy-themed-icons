# Themed App Icons

Every app icon in your theme's colors, not only the ones your icon set draws.

![Themed App Icons](preview.png)

Omarchy's icon sets redraw the apps they know in the theme's colors, and every
other app keeps its own. This plugin draws all of them:

- **Each app's own logo, recolored.** The logo's largest color becomes the
  theme's main color and the next its accent, the same two on every icon, with
  a third only for a small detail such as a letter cut out of it. A gradient
  counts as one color.
- **Logos of many colors keep their shape.** When three colors can't hold a
  logo (Chrome's ring, say), the icon set's own drawing of it is recolored
  instead.
- **New apps are themed as they install**: packages, web apps, TUIs and apps
  you made yourself, including ones that name their icon by its file.
- **Every theme.** Switch themes and the icons follow in about a second.
- **Your own drawings stay yours.** An icon you drew in your own icon set, or
  put in `~/.local/share/icons` over a packaged one, is never touched.

Under the Original icon set, which means every app shows its own icon, the
plugin draws nothing.

## Install

```bash
omarchy plugin add https://github.com/dleadmanps/omarchy-themed-icons.git --enable
```

The first run reads every installed app's logo, which takes up to a minute;
after that only new or changed apps are read.

## Remove

```bash
omarchy plugin remove dleadmanps.themed-icons
```

Disabling or removing the plugin takes every drawing away and puts each app's
own icon back, including any it moved aside. To turn it off but keep it
installed:

```bash
omarchy plugin disable dleadmanps.themed-icons
```

## Dependencies

All of these come with a standard Omarchy install:

- `imagemagick` (`magick`) and `librsvg` (`rsvg-convert`) read the logos
- `jq` reads `shell.json` when the plugin is unloaded
- Omarchy's own `omarchy-theme-color`, `omarchy-theme-icon-palette`,
  `omarchy-theme-set-templates` and `omarchy-icons-current`

## How it works

`Service.qml` only decides when; `bin/themed-icons` does the work:

| When | Runs | What it does |
|------|------|--------------|
| The shell starts, or the list of apps changes | `themed-icons sync` | Makes a template of shapes from each new or changed app's logo (`bin/icon-auto`) and draws them |
| Omarchy redraws its icons, as on a theme switch | `themed-icons theme` | Recolors every template with the theme's roles (`bin/roles`) |
| The plugin is disabled or removed | `themed-icons unloaded` | Puts every app's own icon back |

Everything the plugin makes lives in `~/.local/state/omarchy/themed-icons`.
The drawings are linked where each app's scalable icon goes in
`~/.local/share/icons/hicolor/scalable/apps`, over the link Omarchy's icon set
puts there. A file you placed there yourself is left alone, unless it is an
app's only icon, installed per user as some apps do; that one is moved to
`~/.local/state/omarchy/themed-icons/originals` while the plugin runs and put
back when it stops.

A theme can choose the colors itself in its `colors.toml`, with
`icon_accent`, `icon_third` and `icon_on_main` beside Omarchy's own `icon_*`
roles.

The shell's dock, app grid and launcher show the themed icons. An app whose
desktop entry names its icon by a file path (`Icon=/path/to/icon.svg`) is drawn
too, but Omarchy's shell shows that path as it is; a dock that looks up the
drawn copy, such as [Windows-like Windows](https://github.com/dleadmanps/omarchy-windows-like),
shows it themed.

## License

MIT
