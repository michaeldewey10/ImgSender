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
