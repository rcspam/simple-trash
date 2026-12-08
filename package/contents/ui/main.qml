/*
 * Trash widget for panels and docks.
 *
 * Pure QML replacement for org.kde.plasma.trash: the icon keeps its colors
 * (no "-symbolic" suffix) and fills the whole panel thickness, like the
 * task manager launchers.
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Layouts
import QtCore
import Qt.labs.folderlistmodel

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.draganddrop as DragDrop
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    // Freedesktop trash of the home partition: $XDG_DATA_HOME/Trash/files
    readonly property url trashFilesUrl:
        StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/Trash/files"

    readonly property int itemCount: trashModel.count
    readonly property bool hasContents: itemCount > 0
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    property bool containsAcceptableDrag: false
    property bool emptying: false

    Plasmoid.title: i18n("Trash")
    // Custom icons (name or file path) when enabled; theme icons otherwise
    // or when a custom one is left unset.
    readonly property bool useCustom: Plasmoid.configuration.useCustomIcons
    readonly property string emptyIcon:
        (useCustom && Plasmoid.configuration.emptyIcon) || "user-trash"
    readonly property string fullIcon:
        (useCustom && Plasmoid.configuration.fullIcon) || "user-trash-full"
    Plasmoid.icon: hasContents ? fullIcon : emptyIcon
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    // Like the task manager: take the whole panel thickness instead of
    // sitting inside the panel padding.
    Plasmoid.constraintHints: Plasmoid.CanFillArea
    Plasmoid.status: hasContents ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus
    Plasmoid.busy: emptying

    readonly property string statusText: {
        if (emptying) {
            return i18n("Emptying…");
        }
        if (hasContents) {
            return i18np("One item", "%1 items", itemCount);
        }
        return i18n("Empty");
    }

    Plasmoid.onActivated: openTrash()

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Open")
            icon.name: "document-open"
            onTriggered: root.openTrash()
        },
        PlasmaCore.Action {
            text: i18n("Empty Trash")
            icon.name: "trash-empty"
            enabled: root.hasContents && !root.emptying
            onTriggered: root.confirmAndEmpty()
        }
    ]

    Accessible.name: Plasmoid.title
    Accessible.description: statusText
    Accessible.role: Accessible.Button

    // Watches the trash folder; hidden entries count too.
    FolderListModel {
        id: trashModel
        folder: root.trashFilesUrl
        showDirs: true
        showDirsFirst: false
        showDotAndDotDot: false
        showHidden: true
        showOnlyReadable: false
        sortField: FolderListModel.Unsorted
    }

    // Runs shell commands. Each command gets a unique source name, otherwise
    // the executable engine ignores a second run of the same string.
    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        property int tick: 0
        property var callbacks: ({})

        function run(cmd, callback) {
            const source = "env _ORT=" + (tick++) + " " + cmd;
            if (callback) {
                callbacks[source] = callback;
            }
            connectSource(source);
        }

        onNewData: (source, data) => {
            const cb = callbacks[source];
            delete callbacks[source];
            disconnectSource(source);
            if (cb) {
                cb(data["exit code"], data["stdout"], data["stderr"]);
            }
        }
    }

    // The Dolphin window opened by this widget belongs to it alone. Once
    // seen in the tasks model, the widget publishes its own geometry for it
    // (so the magic lamp minimizes it into this icon), then KWin hides it
    // from the task bar: the Dolphin task never shows or touches it. Other
    // Dolphin windows are left alone, even when they show the trash.
    // contents/code/trashwindow.sh does the KWin side.
    readonly property string helper:
        shellQuote(String(Qt.resolvedUrl("../code/trashwindow.sh")).replace(/^file:\/\//, ""))

    TaskManager.TasksModel {
        id: tasksModel
        groupMode: TaskManager.TasksModel.GroupDisabled
        onRowsInserted: claimTimer.restart()
    }

    Timer {
        id: claimTimer
        interval: 400
        onTriggered: root.claimPendingWindow()
    }

    // Dolphin windows present when we launched ours (the new one is the
    // one not in this list), or the uuid of our window shown again in the
    // task bar for a geometry update.
    property var launchSnapshot: null
    property double launchTime: 0
    property string pendingUuid: ""

    function normalizedUuid(id) {
        return String(id).replace(/[{}]/g, "").toLowerCase();
    }

    function windowId(index) {
        const ids = tasksModel.data(index, TaskManager.AbstractTasksModel.WinIdList);
        return ids && ids.length > 0 ? normalizedUuid(ids[0]) : "";
    }

    function isDolphinWindow(index) {
        if (!tasksModel.data(index, TaskManager.AbstractTasksModel.IsWindow)) {
            return false;
        }
        const appId = String(tasksModel.data(index, TaskManager.AbstractTasksModel.AppId) || "")
            .replace(/\.desktop$/, "");
        return appId === "org.kde.dolphin";
    }

    function dolphinWindowIds() {
        const ids = [];
        for (let row = 0; row < tasksModel.count; row++) {
            const index = tasksModel.makeModelIndex(row);
            if (isDolphinWindow(index)) {
                ids.push(windowId(index));
            }
        }
        return ids;
    }

    function claimPendingWindow() {
        if (launchSnapshot && Date.now() - launchTime > 15000) {
            launchSnapshot = null;
        }
        if (!launchSnapshot && pendingUuid === "") {
            return;
        }
        for (let row = 0; row < tasksModel.count; row++) {
            const index = tasksModel.makeModelIndex(row);
            if (!isDolphinWindow(index)) {
                continue;
            }
            const id = windowId(index);
            const isNew = launchSnapshot && id !== "" && launchSnapshot.indexOf(id) < 0;
            if (isNew || (pendingUuid !== "" && id === pendingUuid)) {
                launchSnapshot = null;
                pendingUuid = "";
                claim(index, id);
                return;
            }
        }
    }

    function claim(index, id) {
        const item = root.fullRepresentationItem;
        if (item) {
            const pos = item.mapToGlobal(0, 0);
            tasksModel.requestPublishDelegateGeometry(index,
                Qt.rect(pos.x, pos.y, item.width, item.height), item);
        }
        executable.run(helper + " adopt " + shellQuote(id));
    }

    // Shows our window in the task bar again for a moment so its icon
    // geometry can be republished (startup, widget moved).
    function reclaim() {
        if (launchSnapshot) {
            return;
        }
        executable.run(helper + " release", (exitCode, stdout) => {
            if (exitCode === 0) {
                pendingUuid = normalizedUuid(String(stdout).trim());
                claimTimer.restart();
            }
        });
    }

    Timer {
        id: reclaimTimer
        interval: 1500
        onTriggered: root.reclaim()
    }

    Component.onCompleted: reclaimTimer.start()

    function shellQuote(s) {
        return "'" + String(s).replace(/'/g, "'\\''") + "'";
    }

    // Like a task manager entry: minimize our window when it is the active
    // one, raise it otherwise. Without one, open a dedicated window so the
    // trash never lands in an existing (maybe minimized) Dolphin window.
    function openTrash() {
        executable.run(helper + " toggle", exitCode => {
            if (exitCode === 3) {
                launchSnapshot = dolphinWindowIds();
                launchTime = Date.now();
                // kstart puts Dolphin in its own systemd scope, so a plasmashell
                // restart does not take the window down with it.
                executable.run("kstart -- dolphin --new-window trash:/");
            }
        });
    }

    function trashUrls(urls) {
        const quoted = urls.map(u => shellQuote(u.toString())).join(" ");
        executable.run("kioclient move " + quoted + " trash:/");
    }

    function confirmAndEmpty() {
        const cmd = "kdialog --title " + shellQuote(i18n("Empty Trash"))
            + " --icon user-trash-full"
            + " --warningcontinuecancel " + shellQuote(i18n("Do you really want to empty the trash? All items will be deleted."))
            + " --continue-label " + shellQuote(i18n("Empty Trash"));
        executable.run(cmd, exitCode => {
            if (exitCode !== 0) {
                return; // cancelled
            }
            emptying = true;
            executable.run("ktrash6 --empty", () => { emptying = false; });
        });
    }

    function localFileUrls(urls) {
        const out = [];
        for (let i = 0; i < urls.length; i++) {
            const u = urls[i].toString();
            if (u.startsWith("file://")) {
                out.push(u);
            }
        }
        return out;
    }

    toolTipMainText: Plasmoid.title
    toolTipSubText: statusText

    preferredRepresentation: fullRepresentation
    fullRepresentation: MouseArea {
        id: mouseArea

        // Panel thickness, and the tile length along the panel: square, plus
        // the configured spacings (negative values pull the icon towards
        // its neighbor, eating the icon's transparent edge).
        readonly property int thickness: root.vertical ? width : height
        readonly property int leadingSpacing: Plasmoid.configuration.leadingSpacing
        readonly property int trailingSpacing: Plasmoid.configuration.trailingSpacing
        readonly property int tileLength: Math.max(1, thickness + leadingSpacing + trailingSpacing)
        // Automatic (-1): same inset as the task manager icons, about 3 px
        // in a 72 px panel.
        readonly property int iconInset: Plasmoid.configuration.iconInset >= 0
            ? Math.min(Plasmoid.configuration.iconInset, Math.floor((thickness - 1) / 2))
            : Math.round(thickness / 24)

        Layout.minimumWidth: root.vertical ? -1 : tileLength
        Layout.preferredWidth: root.vertical ? -1 : tileLength
        Layout.maximumWidth: root.vertical ? -1 : tileLength
        Layout.minimumHeight: root.vertical ? tileLength : -1
        Layout.preferredHeight: root.vertical ? tileLength : -1
        Layout.maximumHeight: root.vertical ? tileLength : -1

        activeFocusOnTab: true
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton

        onClicked: Plasmoid.activated()

        onXChanged: reclaimTimer.restart()
        onYChanged: reclaimTimer.restart()
        onWidthChanged: reclaimTimer.restart()
        onHeightChanged: reclaimTimer.restart()

        Keys.onPressed: event => {
            switch (event.key) {
            case Qt.Key_Space:
            case Qt.Key_Enter:
            case Qt.Key_Return:
            case Qt.Key_Select:
                Plasmoid.activated();
                break;
            }
        }

        DragDrop.DropArea {
            anchors.fill: parent
            preventStealing: true
            onDragEnter: event => root.containsAcceptableDrag = root.localFileUrls(event.mimeData.urls).length > 0
            onDragLeave: root.containsAcceptableDrag = false
            onDrop: event => {
                root.containsAcceptableDrag = false;
                const urls = root.localFileUrls(event.mimeData.urls);
                if (urls.length > 0) {
                    root.trashUrls(urls);
                    event.accept(Qt.MoveAction);
                } else {
                    // Keeps Plasma from creating an applet out of the drop.
                    event.accept(Qt.IgnoreAction);
                }
            }
        }

        Kirigami.Icon {
            // Square icon box, shifted along the panel by the leading spacing.
            width: mouseArea.thickness - 2 * mouseArea.iconInset
            height: width
            x: mouseArea.iconInset + (root.vertical ? 0 : mouseArea.leadingSpacing)
            y: mouseArea.iconInset + (root.vertical ? mouseArea.leadingSpacing : 0)
            source: Plasmoid.icon
            roundToIconSize: false
            active: mouseArea.containsMouse || root.containsAcceptableDrag
        }

        PlasmaCore.ToolTipArea {
            anchors.fill: parent
            mainText: Plasmoid.title
            subText: root.statusText
        }
    }
}
