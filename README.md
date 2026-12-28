# Simple Trash

Pure QML Plasma 6 trash widget (`org.rapha.trash`), a drop-in replacement for
`org.kde.plasma.trash` in panels and docks:

- colored `user-trash` / `user-trash-full` icons (no `-symbolic`), filling the
  panel thickness like the task manager launchers (`CanFillArea`);
- switches empty/full by watching `$XDG_DATA_HOME/Trash/files`;
- click opens `trash:/` in Dolphin, dropped files go to the trash
  (`kioclient move`), "Empty Trash" asks for confirmation in a Plasma
  dialog next to the icon, then runs `ktrash6 --empty`;
- settings page (right click, Configure): theme icons or custom icons for
  the empty and full trash, as an icon name or an SVG/PNG file. Stored in
  the applet config (`useCustomIcons`, `emptyIcon`, `fullIcon`).
- click opens the trash in a dedicated Dolphin window (`kstart -- dolphin
  --new-window trash:/`, in its own systemd scope so it survives a
  plasmashell restart); later clicks raise it, or minimize it when it is
  active. That window belongs to the widget alone: once it shows up, the
  widget publishes its own geometry for it through the TaskManager model
  (the magic lamp then minimizes it into the trash icon), and KWin hides it
  from the task bar, so the Dolphin task never lists or touches it. Other
  Dolphin windows are left alone, even when they show the trash.
  `contents/code/trashwindow.sh` drives the KWin side; the window uuid is
  kept in `$XDG_RUNTIME_DIR/org.rapha.trash.window`.
- layout page: spacing before and after the icon (px, negative values pull
  the trash towards its neighbor) and margin around the icon (automatic,
  like the task manager, or fixed in px). Stored as `leadingSpacing`,
  `trailingSpacing` and `iconInset` (-1 = automatic).

Install or update:

    ./build-translations.sh
    kpackagetool6 -t Plasma/Applet -i package   # or -u to update

## Requirements

Plasma 6 on Wayland or X11, Dolphin, and the usual KDE command line tools:
`ktrash6`, `kioclient`, `kstart`, and `qdbus6` (named `qdbus-qt6`
on some distributions). The magic lamp minimize effect is optional.

## Install

From the KDE Store: right click on the panel, Add Widgets, Get New
Widgets, then search for "Simple Trash"
(https://store.kde.org/p/2383774/).

Or download `simple-trash-1.2.plasmoid` from the GitHub releases and run:

```
kpackagetool6 -t Plasma/Applet -i simple-trash-1.2.plasmoid
```

From a clone of this repository: `kpackagetool6 -t Plasma/Applet -i package`.
