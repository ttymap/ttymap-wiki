# ttymap-wiki

Wikipedia articles near the map's center for [ttymap](https://github.com/Kohei-Wada/ttymap),
as markers on the map and a list by distance.

Press `i`, or run **Toggle wiki** from the palette (`:`). Enter on a
row flies there and shows the article's first paragraph; `r` asks again
for where the map is now; `q` or `i` closes it.

![Articles around Sanjō, Kyoto](assets/wiki.png)

## Install

ttymap fetches this plugin by default, at the tag it names, so there is
nothing to do; ttymap 0.13.0 and earlier ship their own copy. It needs
ttymap 0.10.0 or later (`ttymap-version`).

To turn it off, declare it disabled in your `init.lua`:

```lua
require("ttymap.pack").setup({
    { "ttymap/ttymap-wiki", enabled = false },
})
```

## License

Dual-licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <http://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.
