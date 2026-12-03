# My Herdr setup

Notes for rebuilding my layout after a Herdr update replaces the shipped `main`.

## Current layout

My layout is `layouts/main-0-1-20.json`. It is a clone of the shipped `main` from Herdr 0.1.20 with the changes below. `layouts/main-0-1-18.json` is my older clone of `main` 0.1.18, kept for reference.

## Naming

Name every clone `main-<version>`, with the Herdr version it was cloned from. Use dashes instead of dots, like `main-0-1-20`. Herdr will not switch to a layout whose name has dots.

## How to rebuild

1. Clone the shipped layout, replacing the version with the current one.

   ```sh
   /Applications/Herdr.app/Contents/MacOS/Herdr do layout.clone '{"name":"main","as":"main-0-1-21"}'
   ```

2. Apply every preference listed below to the clone.
3. Switch to it with `layout.switch`. Check with `Herdr status` that `layout` shows the new name.

Never edit shipped layouts or mods directly. Herdr moves edited shipped files to `<name>-edited` on the next start.

## Layout preferences

### Keep my two custom mods

`close-or-quit` and `smart-splits` live in `mods/`. A mod only hears key commands while the layout shows it, so each needs a zero size block at the end of the `work` column.

```json
{ "id": "close-or-quit", "type": "block", "content": { "mod": "close-or-quit" }, "size": { "px": 0 } },
{ "id": "smart-splits", "type": "block", "content": { "mod": "smart-splits" }, "size": { "px": 0 } }
```

Without them these keys in `keys.json` stop working.

- `cmd-w` and `cmd-shift-w` run `close-or-quit.close`
- `ctrl-h`, `ctrl-j`, `ctrl-k` and `ctrl-l` run `smart-splits.<direction>` to move between Neovim and Herdr splits

### No pane borders or focus outline

In the `main` node's `content.pane`, set both widths to 0.

```json
"border": { "width": 0, "color": "border" },
"focus": { "width": 0, "color": "border" }
```

### Veil of 0.2 on unfocused panes

In the same `content.pane`, set `"veil": 0.2`.

### Terminal padding of 14 by 12

At the layout root, set `"terminal_padding": [14, 12]`.

### No pane header bar

Remove the `header` key from the `main` node's `content.pane`. That header is the `sheet-pane` mod with the folder, branch, zoom and close buttons.

### Tabs shrink instead of scrolling

When there are too many tabs, every tab shrinks to fit with no minimum width. The tab bar never scrolls.

The shipped `sheet-tabs` mod scrolls, so I use a clone called `mods/my-sheet-tabs`. Point the `tabs` node at it with `"content": { "mod": "my-sheet-tabs" }`.

To rebuild the clone from a newer `sheet-tabs`, delete the old `mods/my-sheet-tabs` first, since `mod.clone` won't overwrite it. Then run this command.

```sh
/Applications/Herdr.app/Contents/MacOS/Herdr do mod.clone '{"name":"sheet-tabs","as":"my-sheet-tabs"}'
```

Then make these edits in `main.js`.

1. In the `tab-slot-${c.id}` element, change `.flex_none()` to `.flex_shrink(1).min_w(0)`.
2. In the `tab-${c.id}` element, change `.flex_none()` to `.flex_shrink(1).min_w(0).overflow_hidden()`. Keep `flex_none()` on the icon and close button so they never squash.
3. In the `tab-scroll` element, replace `.overflow_x_scroll().track_scroll(this.scroll)` with `.w_full().min_w(0).overflow_hidden()`.
4. Delete the `Scrollbar.horizontal("tab-scroll")` child below it.
5. In the close button's click handler, change `run("tab.close", { id: c.id })` to `run("tab.close", { id: c.id, confirmed: true })`. Clicking a tab's x then closes it without asking first.

Check the result with `Herdr check mods/my-sheet-tabs`.

## Things that carry over on their own

- `keys.json` holds all keyboard shortcuts and is shared by every layout
- `settings.json` holds zoom 0.8, JetBrains Mono, sounds, dark appearance and the `one-monokai` theme
