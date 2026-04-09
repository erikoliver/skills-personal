# Qt macOS shortcut/action checklist (template)

Use `QtGui.QKeySequence.StandardKey` where possible; it maps to platform‑appropriate shortcuts.

Core app/window shortcuts (macOS):
- Quit → `StandardKey.Quit`
- Cancel (Escape) → `StandardKey.Cancel`
- Minimize → `Ctrl+M` (macOS convention)
- Hide → `Meta+H`
- Hide Others → `Meta+Alt+H`
- Settings/Preferences → `Meta+,`

Edit menu (StandardKey):
- Cut → `StandardKey.Cut`
- Copy → `StandardKey.Copy`
- Paste → `StandardKey.Paste`
- Select All → `StandardKey.SelectAll`

Implementation hints:
- Prefer `QAction` + menu entries for edit actions, then wire to focused widget.
- For app-level window shortcuts, use `QShortcut` with `ApplicationShortcut` context.
- Keep shortcut objects referenced (e.g., `self._shortcuts = [...]`) to avoid GC.
