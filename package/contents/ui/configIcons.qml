/*
 * Settings page: theme icons or custom icons for the empty and full trash.
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.iconthemes as KIconThemes
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property bool cfg_useCustomIcons
    property string cfg_emptyIcon
    property string cfg_fullIcon
    property int cfg_leadingSpacing
    // Stubs filled in by Plasma; they must exist on the root item.
    property bool cfg_useCustomIconsDefault
    property string cfg_emptyIconDefault
    property string cfg_fullIconDefault
    property int cfg_leadingSpacingDefault

    readonly property string themeEmptyIcon: "user-trash"
    readonly property string themeFullIcon: "user-trash-full"

    // Which setting the shared dialog writes to: "empty" or "full".
    property string dialogTarget: ""

    KIconThemes.IconDialog {
        id: iconDialog
        onIconNameChanged: iconName => {
            if (!iconName) {
                return;
            }
            if (page.dialogTarget === "empty") {
                page.cfg_emptyIcon = iconName;
            } else if (page.dialogTarget === "full") {
                page.cfg_fullIcon = iconName;
            }
        }
    }

    function chooseIcon(target) {
        dialogTarget = target;
        iconDialog.open();
    }

    component IconRow: RowLayout {
        id: row
        property string iconSource
        property string fallback
        property string target
        spacing: Kirigami.Units.smallSpacing
        enabled: page.cfg_useCustomIcons

        QQC2.Button {
            Layout.preferredWidth: Kirigami.Units.iconSizes.huge + Kirigami.Units.largeSpacing
            Layout.preferredHeight: Layout.preferredWidth
            onClicked: page.chooseIcon(row.target)

            Kirigami.Icon {
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.huge
                height: width
                source: row.iconSource || row.fallback
            }

            QQC2.ToolTip.visible: hovered
            QQC2.ToolTip.text: i18n("Choose an icon…")
        }

        ColumnLayout {
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                Layout.maximumWidth: Kirigami.Units.gridUnit * 18
                text: row.iconSource || i18n("Theme icon (%1)", row.fallback)
                elide: Text.ElideMiddle
                opacity: row.iconSource ? 1 : 0.7
            }

            RowLayout {
                QQC2.Button {
                    text: i18n("Choose…")
                    icon.name: "document-open-folder"
                    onClicked: page.chooseIcon(row.target)
                }
                QQC2.Button {
                    text: i18n("Use Theme Icon")
                    icon.name: "edit-clear"
                    enabled: row.iconSource !== ""
                    onClicked: {
                        if (row.target === "empty") {
                            page.cfg_emptyIcon = "";
                        } else {
                            page.cfg_fullIcon = "";
                        }
                    }
                }
            }
        }
    }

    Kirigami.FormLayout {
        QQC2.RadioButton {
            Kirigami.FormData.label: i18n("Icons:")
            text: i18n("From the icon theme")
            checked: !page.cfg_useCustomIcons
            onToggled: page.cfg_useCustomIcons = !checked
        }
        QQC2.RadioButton {
            text: i18n("Custom")
            checked: page.cfg_useCustomIcons
            onToggled: page.cfg_useCustomIcons = checked
        }

        Item { Kirigami.FormData.isSection: true }

        IconRow {
            Kirigami.FormData.label: i18n("Empty trash:")
            iconSource: page.cfg_emptyIcon
            fallback: page.themeEmptyIcon
            target: "empty"
        }

        IconRow {
            Kirigami.FormData.label: i18n("Full trash:")
            iconSource: page.cfg_fullIcon
            fallback: page.themeFullIcon
            target: "full"
        }

        Item { Kirigami.FormData.isSection: true }

        RowLayout {
            Kirigami.FormData.label: i18n("Spacing before the icon:")
            QQC2.SpinBox {
                from: -40
                to: 40
                value: page.cfg_leadingSpacing
                onValueModified: page.cfg_leadingSpacing = value
            }
            QQC2.Label {
                text: i18n("px (negative moves the trash closer to the previous widget)")
                opacity: 0.7
            }
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.7
            text: i18n("Pick an icon from any installed theme, or an image file (SVG or PNG) with “Browse…” in the dialog. An unset icon falls back to the theme icon.")
        }
    }
}
