# Trash (full size)

Pure QML Plasma 6 trash widget (`org.rapha.trash`), a drop-in replacement for
`org.kde.plasma.trash` in panels and docks:

- colored `user-trash` / `user-trash-full` icons (no `-symbolic`), filling the
  panel thickness like the task manager launchers (`CanFillArea`);
- switches empty/full by watching `$XDG_DATA_HOME/Trash/files`;
- click opens `trash:/` in Dolphin, dropped files go to the trash
  (`kioclient move`), "Empty Trash" asks for confirmation (`kdialog`) then runs
  `ktrash6 --empty`.

Install or update:

    ./build-translations.sh
    kpackagetool6 -t Plasma/Applet -i package   # or -u to update
