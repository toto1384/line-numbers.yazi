# line-numbers.yazi

Vim-style line numbers for [Yazi](https://github.com/sxyazi/yazi)'s file list, and counts to jump with them.

![Hybrid line numbers: the cursor row (notes.md) shows 5, the other rows their distance from it](assets/line-numbers.png)

The cursor row shows its position (5). Every other row shows how far away it is, so `4j` jumps to `slides.key` and `3k` to `Photos`.

- **Hybrid numbers** like Vim's `number` + `relativenumber`: the cursor row shows its position, every other row its distance from the cursor. Relative-only and absolute modes too.
- **Counts:** type a number, then a motion:

| Keys | Does |
|---|---|
| `5j` / `5k` (or arrows) | Move 5 rows down / up |
| `12gg` | Go to row 12 |
| `2gt` | Go to tab 2 |

  Any other key after the number cancels.

## Install

```sh
ya pkg add toto1384/line-numbers
```

`~/.config/yazi/init.lua`:

```lua
require("line-numbers"):setup()
```

`~/.config/yazi/keymap.toml`, for the counts (this replaces Yazi's default `1`-`9` tab switching, which moves to `<n>gt`):

```toml
[[mgr.prepend_keymap]]
on = "1"
run = "plugin line-numbers 1"
desc = "Count (then j/k, gg, gt)"

# ... the same for "2" to "9"
```

## Options

```lua
require("line-numbers"):setup({
	mode = "hybrid",          -- "hybrid", "relative" or "absolute"
	width = 3,                -- digits reserved for the number
	current = { fg = "yellow" }, -- style of the cursor row's number: fg, bold, dim
	other = { dim = true },      -- style of the other numbers
})
```

## Compared with relative-motions.yazi

[relative-motions.yazi](https://github.com/dedukun/relative-motions.yazi) does more. With a number it can also delete, copy or select several files at once (`5d`, `5y`, `5v`). If you want that, use it.

The difference is how they fit in. relative-motions takes over drawing the whole file list, so it doesn't work together with other plugins that change the list, like tree.yazi, and it misses newer Yazi features such as drag and drop. line-numbers only adds the numbers, so it works alongside them.

## Notes

- Numbers appear only in the current column, not in the parent column or previews.
- The numbers are an `Entity` child named `relnum`. A plugin that draws its own rows can call `Entity.relnum(entity)` to place the number itself and set `entity._relnum_drawn = true` so it isn't drawn twice.
- Tested on Yazi 26.9.1 nightly (December 2026).

## License

MIT
