# ImgSender 1.1.0

## Added

- Custom addon-message senders with editable prefix and message templates.
- `{{image}}` inserts the generated WoW texture tag.
- `{{player}}` inserts the sending player's full name.
- CurseForge packaging metadata.

## Changed

- Existing sender definitions now use the same prefix/template registry.
- Built-in protocol integrations retain their native serialization and transport.
