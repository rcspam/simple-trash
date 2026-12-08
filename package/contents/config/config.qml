import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("Icons")
        icon: "preferences-desktop-icons"
        source: "configIcons.qml"
    }
    ConfigCategory {
        name: i18n("Layout")
        icon: "transform-move"
        source: "configLayout.qml"
    }
}
