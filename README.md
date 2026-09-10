# ImgSender

ImgSender is a retail World of Warcraft addon for composing and sending up to three texture images through addon messages.

## Install

Copy the `ImgSender` folder into `World of Warcraft\_retail_\Interface\AddOns\`, then enable it from the addon list. Open the window with `/img`.

## Using it

The window is a landscape two-column layout. The left column is the composer, read top to bottom in the order you actually work; the right column is the icon picker, kept open beside it so choosing an icon never scrolls the controls away.

1. **Send to** — pick the channel, pick the receiving addon, and set a target if one is needed. A summary line underneath spells out exactly where the message is going.
2. **Image** — set the icon, its size, offset, zoom, flip, and tint. Every field has a tooltip, and number fields respond to the mouse wheel (hold Shift for larger steps).
3. **Message** - the preview shows only the rendered images. Click to select the nearest image, drag to move it, and scroll to zoom the selected image. Hold Shift to resize a side, or Ctrl to resize proportionally; a border and corner handles appear while either modifier is held. The three numbered slots sit along the bottom of the panel. Click a slot to edit that image; use Duplicate and Remove to manage them, and the Saved menu to store and load whole messages.
4. **Icons** — the icon grid in the right-hand column. Search it, filter it by category, and save an icon to keep it at the front of the grid.

## Finding an icon

The search box above the grid searches every icon in the game by name, not just the curated groups. Type `holy power` and you get Spell_Holy_PowerInfusion; every word you type has to appear somewhere in the name, in any order, so short fragments are usually enough. Paste a texture path or a file ID instead and it is offered as a result of its own, which is how you reach an icon whose address you already know.

The category tabs stay curated: Classes holds the thirteen class icons and every specialisation, Markers the eight raid target markers, and Animals the hunter pet families and the companion pets. An icon is in a tab because the library says so; nothing is sorted into one by its name, which is how Silvermoon and Darkmoon ended up filed under Markers. Searching inside a tab searches only that set. **All** is the whole game catalog, which is where a search normally belongs. Results are ordered by how well they match — the exact name first, then names that start with what you typed, then matches at a word boundary, then anywhere — and paged; the mouse wheel over the grid turns pages, as do the arrows beside the page number.

The catalog ships in `IconCatalog.lua` as a list of file IDs and names, because the client can enumerate the icons it has but cannot name them. On the first window open ImgSender parses that list across a handful of frames and checks every entry against the icons this build actually ships: names the client does not have are dropped rather than drawn as blank tiles, and icons the list has never heard of are still listed under their file ID. A catalog a patch behind therefore loses labels, never icons. Regenerate it with `tools/generate-icon-catalog.sh`, which pulls the current [wowdev listfile](https://github.com/wowdev/wow-listfile) and rewrites the file.

The footer shows the last action, the payload size in bytes, and the Send button. Raw addon messages have a 255-byte limit; integrations using a fragmentation library can carry larger payloads. Send stays disabled when local validation fails, and its tooltip explains what is missing. Delivery still depends on the receiving addon and game permissions.

## Resizing

Drag the grip in the bottom-right corner to resize the window; right-click the grip to put it back to the default 1280x720. The size is remembered between sessions.

The composer column keeps a fixed width, while the icon grid reflows to fit the remaining space. The layout has a minimum logical size of 1240x720. On smaller screens or after a UI-scale change, the entire window scales down to stay inside the viewport.

## Sending

The built-in delivery methods include MRT, RCLootCouncil, Gargul, HealBot, AllTheThings, and TellMeWhen integrations. The protocol-specific integrations keep their native encoding and addon APIs. The private local build also has an internal ImgSender Listener bridge that is intentionally excluded from this public release.

Custom senders can be created from the `Custom...` button beside the addon dropdown. Each sender has:

- A display name.
- An addon-message prefix, up to 16 characters.
- A message template containing `{{image}}`.

The `{{image}}` token is replaced with the generated WoW texture text. `{{player}}` is replaced with the sender's full player name. Templates are sent through the current delivery channel, including whisper and channel targets where required.

Example:

```text
Prefix: MYADDON
Message: image={{image}}; sender={{player}}
```

The generated message uses WoW texture tags such as:

```text
|TInterface\\Icons\\Spell_Holy_PowerInfusion:64:64:0:0|t
```

The addon also supports zoom-based crop coordinates, horizontal/vertical/180-degree transforms, vertex tinting, drag positioning, modifier-key resizing, saved full messages, icon libraries, and the Ashmaw Cub animal icon.

## Development and packaging

The repository includes `.pkgmeta`, `CHANGELOG.md`, and `LICENSE` for CurseForge packaging. The package name is `ImgSender`. CurseForge project and API identifiers should be added in the project settings or CI secrets when publishing the first release.

`ImgSender.lua` is a single file, with the generated icon catalog beside it in `IconCatalog.lua`. The UI is built from a small set of factories — `MakeSection`, `MakeButton`, `MakeEditBox`, `MakeSelectButton`, `MakeToolbarCapsule`, `MakeInfoChip` — over the design tokens in the `UI` table near the top of the file. Changing a token restyles the whole window; there is no per-widget decoration to keep in sync.

Layout notes for anyone editing `CreateUI`:

- The composer column is absolutely positioned against the window's top-left and never moves, so its coordinates can stay literal. The picker section and the Message section carry a second `BOTTOMRIGHT` anchor, which is what makes them stretch. Inside the Message section the slot row and its controls are anchored to the panel floor and the preview is anchored on all four corners, so height dragged into the window lands in the preview rather than in empty panel.
- Labels and helper text go through `MakeLabel` / `OverlayTextParent`, which puts them on `R.textLayer`. Section panels sit above the window backdrop, so a font string created directly on the window is drawn behind them.
- The icon grid is pooled. `LayoutIconGrid` derives columns and rows from the current window size and returns `true` only when the shape actually changed, which is what keeps `OnSizeChanged` cheap while the grip is being dragged.
- Search results mix saved/library entries with numeric indexes into the catalog arrays. The result list and ranking buckets are reused, catalog parsing is spread across frames, and query changes are debounced. `UpdateSearchResults` rebuilds results only when dirty and skips tile repainting when the visible state is unchanged. Texture paths are cached. Measure in-game CPU and memory use separately from the offline test harness.

### Regression tests

Run with Lua 5.1 from the addon directory:

```sh
lua5.1 tools/test-core.lua
lua5.1 tools/test-imgsender.lua
```

Alternatively, with Python and Lupa installed:

```sh
python -c "from lupa.lua51 import LuaRuntime; LuaRuntime().execute('dofile([[tools/test-core.lua]])'); LuaRuntime().execute('dofile([[tools/test-imgsender.lua]])')"
```

The harness mocks WoW APIs, frame geometry, and message transports. It covers selection, saves, input, layout constraints, and sender behavior, but cannot verify actual game rendering or network delivery. Set `IMGSENDER_BENCHMARK=1` to include repeat-refresh and catalog-allocation measurements. After changes, use `/reload` and `/img` in WoW to check the real interface.
