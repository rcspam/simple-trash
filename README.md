# Trash (full size)

Pure QML Plasma 6 trash widget (`org.rapha.trash`), a drop-in replacement for
`org.kde.plasma.trash` in panels and docks:

- colored `user-trash` / `user-trash-full` icons (no `-symbolic`), filling the
  panel thickness like the task manager launchers (`CanFillArea`);
- switches empty/full by watching `$XDG_DATA_HOME/Trash/files`;
- click opens `trash:/` in Dolphin, dropped files go to the trash
  (`kioclient move`), "Empty Trash" asks for confirmation (`kdialog`) then runs
  `ktrash6 --empty`;
- settings page (right click, Configure): theme icons or custom icons for
  the empty and full trash, as an icon name or an SVG/PNG file. Stored in
  the applet config (`useCustomIcons`, `emptyIcon`, `fullIcon`).
- click opens the trash in a dedicated Dolphin window (`--new-window`), or
  raises it if it is already open; a click on the active trash window
  minimizes it, like a task manager entry. Dolphin windows showing the trash
  minimize into the trash icon (magic lamp) instead of the Dolphin task:
  the widget publishes its own geometry for them through the TaskManager
  model.
- layout page: spacing before and after the icon (px, negative values pull
  the trash towards its neighbor) and margin around the icon (automatic,
  like the task manager, or fixed in px). Stored as `leadingSpacing`,
  `trailingSpacing` and `iconInset` (-1 = automatic).

Install or update:

    ./build-translations.sh
    kpackagetool6 -t Plasma/Applet -i package   # or -u to update
