# ImgSender 1.4.1

## Changed

- Updated the addon interface metadata for World of Warcraft 12.1.0 (`120100`).
- Added a modern ImgSender project icon with the app's dark surface, cyan image frame, magenta accent, and send arrow.

# ImgSender 1.4.0

## Changed

- Darkened surfaces, improved label contrast, widened compact controls, and added automatic window scaling to fit the viewport.
- Reduced icon-search allocations and skipped unchanged picker texture updates. Hidden legacy preview decorations no longer refresh.
- Kept the preview limited to rendered images, with selection borders and corner handles visible while holding Shift or Ctrl.

## Fixed

- Slot numbers remain above thumbnails and selection borders; switching or removing images updates the picker highlight. Loading a saved message still clears the picker selection.
- Dragging accounts for window scale. Shift resizing follows the grabbed side, and Ctrl resizing preserves non-square proportions, including at the size limit.
- Removed the effect of legacy image locks, which could leave editing controls disabled without a way to unlock them.
- Pooled image slots restore their texture, tint, and crop when reused. Field synchronization no longer overwrites focused input or triggers recursive refreshes.
- Tint-picker cancellation restores the original image's tint without changing another selected image.
- Custom sender expansion handles literal percent signs and preserves prefix case. Readiness checks use each transport's target and payload requirements.
- Fixed callable-table LibStub support and hardened save/import validation, custom sender identifiers, and library error handling.

## Development

- Added Lua 5.1 core and mocked-UI regression suites. Actual rendering, Blizzard widgets, and network delivery still require testing in WoW.

# ImgSender 1.3.1

## Changed

- The Shapes and Other tabs are gone. Shapes was eight jewellery icons under a name that promised squares and circles; Other was defined as everything left over, which is a tab that can only ever be a worse All. Saved icons, which Other also listed, lead the grid under All.
- Classes, Markers and Animals now contain what they say they do. A tab used to be filled by guessing from an icon's name, and the guesses were on screen: "moon" put a Silvermoon tabard and a Darkmoon inscription in with the eight raid markers, and "cat" put a Cataclysm offhand in Animals next to a fishing coin and three mounts. A tab now shows exactly the icons the library assigns to it, and everything else is All-only - still in the grid, still searchable.
- Animals is a real set: the thirty hunter pet families plus eighteen companion pets, every file ID read out of the shipped catalog.

## Fixed

- Six of the thirteen class icons were not class icons. Druid was the cat form ability, Shaman was Bloodlust, Rogue was Stealth, and Death Knight, Monk and Evoker were each some ability belonging to the class. All thirteen now use the client's own ClassIcon textures, which also frees the ability icons they were borrowing: Cat is back in Animals and Subtlety is back in Classes, both of which were being dropped as duplicates of a class icon.
- Removed the 170 harvested texture names padding the icon library. Every one of them is in `IconCatalog.lua` already under the client's own name, so they were listed twice under All, and they were the raw material for every misfiled tab.

# ImgSender 1.3.0

## Added

- A search box over the icon grid that searches every icon in the game by name, not just the curated groups. Words match in any order, so "holy power" finds Spell_Holy_PowerInfusion, and results are ordered by how closely they match.
- A texture path or file ID typed into the search box is offered as a result of its own, so an icon can be reached by address as well as by name.
- `IconCatalog.lua`, the generated name list behind the search, and `tools/generate-icon-catalog.sh` to rebuild it from the wowdev listfile. Entries are checked against the icons the running client actually ships, so a catalog a patch behind loses labels rather than showing blank tiles, and icons it cannot name are still listed under their file ID.
- The mouse wheel over the icon grid turns pages.

## Changed

- The Preview and Message panels are now one panel. They described one thing — the message and the images in it — and the preview has grown into the header row and padding the split was spending, so it is about 70% taller and keeps any height dragged into the window.
- The All tab is now the whole game catalog rather than just the curated groups. The other tabs stay curated, and searching inside one of them searches only that set.
- The Icons header counts what the grid is showing, including the number of matches for a search and the catalog's loading progress.
- The picker's empty state says why it is empty and what to do about it.

## Fixed

- The icon counts written on every grid update went to two widgets that were never created, so they were invisible; the count now goes to the section header, which exists.

# ImgSender 1.2.0

## Changed

- Rebuilt the interface around a single restrained colour theme: neutral panels, one accent colour, and colour reserved for meaning (ready, needs attention, blocked).
- Removed the decorative sheens, glows, rails, meters, and corner marks layered on every control, so the window reads as content rather than chrome.
- Rewrote labels and tooltips in plain language: "PoC Type" is now "Addon", "Set" is "Apply", "Pin"/"Unpin" are "Save Icon"/"Forget Icon", `1x`/`2x` are `100%`/`200%`, and the lettered badges on buttons are gone.
- Delivery methods now use their real addon names (RCLootCouncil, AllTheThings, TellMeWhen).
- Section headers are plain titles with a live status on the right, instead of glyph badges and coloured rails.

## Added

- A footer that shows the last action, the message size against the 255-character addon-message limit, and the Send button.
- A delivery summary under the channel controls that states exactly where the message is going.
- The preview panel now names its destination above the rendered message.

## Fixed

- The Send button no longer floats on top of the icon grid; the icon section ends above a dedicated footer.
- The Reset button no longer overlaps the tint picker button.
- Status messages, the delivery summary, and the message-size readout are now actually displayed. The code that produced them was present but the widgets were never created, so the feedback was invisible.

# ImgSender 1.1.0

## Added

- Custom addon-message senders with editable prefix and message templates.
- `{{image}}` inserts the generated WoW texture tag.
- `{{player}}` inserts the sending player's full name.
- CurseForge packaging metadata.

## Changed

- Existing sender definitions now use the same prefix/template registry.
- Built-in protocol integrations retain their native serialization and transport.
