/*
 * Empty Trash confirmation, drawn by plasmashell itself. An external dialog
 * (kdialog) always flashes in the task bar before KWin can hide it; a Plasma
 * dialog is never listed there.
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

PlasmaCore.Dialog {
    id: dialog

    property string message
    property string acceptText
    property string iconName: "user-trash-full"

    signal accepted()

    function open() {
        visible = true;
        requestActivate();
        acceptButton.forceActiveFocus();
    }

    function activateFocused() {
        if (acceptButton.activeFocus) {
            accept();
        } else {
            visible = false;
        }
    }

    function accept() {
        visible = false;
        accepted();
    }

    type: PlasmaCore.Dialog.Normal
    flags: Qt.WindowStaysOnTopHint
    hideOnWindowDeactivate: false

    // The size is pinned through Layout hints: with a plain width and height,
    // the dialog and its content resize each other down to nothing.
    mainItem: FocusScope {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 24
        Layout.maximumWidth: Layout.minimumWidth
        Layout.minimumHeight: Math.ceil(content.implicitHeight)
        Layout.maximumHeight: Layout.minimumHeight

        Keys.onEscapePressed: dialog.visible = false
        Keys.onReturnPressed: dialog.activateFocused()
        Keys.onEnterPressed: dialog.activateFocused()

        ColumnLayout {
            id: content
            anchors.fill: parent
            spacing: Kirigami.Units.largeSpacing

            RowLayout {
                Layout.margins: Kirigami.Units.largeSpacing
                spacing: Kirigami.Units.largeSpacing

                Kirigami.Icon {
                    source: dialog.iconName
                    Layout.preferredWidth: Kirigami.Units.iconSizes.huge
                    Layout.preferredHeight: Kirigami.Units.iconSizes.huge
                }
                PlasmaComponents.Label {
                    text: dialog.message
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }

            PlasmaComponents.DialogButtonBox {
                Layout.fillWidth: true
                standardButtons: QQC2.DialogButtonBox.Cancel
                onAccepted: dialog.accept()
                onRejected: dialog.visible = false

                PlasmaComponents.Button {
                    id: acceptButton
                    text: dialog.acceptText
                    icon.name: "trash-empty"
                    QQC2.DialogButtonBox.buttonRole: QQC2.DialogButtonBox.AcceptRole
                }
            }
        }
    }
}
