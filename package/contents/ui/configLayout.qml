/*
 * Settings page: spacing before and after the tile, margin around the icon.
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property int cfg_leadingSpacing
    property int cfg_trailingSpacing
    property int cfg_iconInset
    // Icon settings live on the other page; Plasma still passes them here.
    property bool cfg_useCustomIcons
    property string cfg_emptyIcon
    property string cfg_fullIcon
    // Stubs filled in by Plasma; they must exist on the root item.
    property int cfg_leadingSpacingDefault
    property int cfg_trailingSpacingDefault
    property int cfg_iconInsetDefault
    property bool cfg_useCustomIconsDefault
    property string cfg_emptyIconDefault
    property string cfg_fullIconDefault

    Kirigami.FormLayout {
        RowLayout {
            Kirigami.FormData.label: i18n("Spacing before the icon:")
            QQC2.SpinBox {
                from: -40
                to: 40
                value: page.cfg_leadingSpacing
                onValueModified: page.cfg_leadingSpacing = value
            }
            QQC2.Label { text: i18n("px") }
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Spacing after the icon:")
            QQC2.SpinBox {
                from: -40
                to: 40
                value: page.cfg_trailingSpacing
                onValueModified: page.cfg_trailingSpacing = value
            }
            QQC2.Label { text: i18n("px") }
        }

        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.7
            text: i18n("A negative value brings the trash closer to its neighbor. Useful when the icon has transparent edges.")
        }

        Item { Kirigami.FormData.isSection: true }

        RowLayout {
            Kirigami.FormData.label: i18n("Margin around the icon:")
            QQC2.CheckBox {
                id: autoInset
                text: i18n("Automatic")
                checked: page.cfg_iconInset < 0
                onToggled: page.cfg_iconInset = checked ? -1 : insetSpin.value
            }
            QQC2.SpinBox {
                id: insetSpin
                from: 0
                to: 30
                enabled: !autoInset.checked
                value: page.cfg_iconInset < 0 ? 3 : page.cfg_iconInset
                onValueModified: page.cfg_iconInset = value
            }
            QQC2.Label { text: i18n("px") }
        }

        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.7
            text: i18n("Automatic matches the task manager icons. A smaller margin makes the icon bigger.")
        }
    }
}
