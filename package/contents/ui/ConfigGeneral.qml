/*
    Copyright 2017 Andreas Krutzler <andreas.krutzler@gmx.net>

    This program is free software; you can redistribute it and/or
    modify it under the terms of the GNU General Public License as
    published by the Free Software Foundation; either version 2 of
    the License or (at your option) version 3 or any later version
    accepted by the membership of KDE e.V. (or its successor approved
    by the membership of KDE e.V.), which shall act as a proxy
    defined in Section 14 of version 3 of the license.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <http://www.gnu.org/licenses/>.
*/

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import org.kde.kirigami as Kirigami


Item {
    id: page

    property int cfg_displayMode
    property bool cfg_showIconsOnly
    property alias cfg_useVerticalLayout: useVerticalLayout.checked
    property alias cfg_iconSize: iconSize.currentIndex
    property alias cfg_iconStyle: iconStyle.currentIndex

    readonly property bool popupMode: displayMode.currentIndex === 3
    readonly property bool textOnly: displayMode.currentIndex === 2

    Kirigami.FormLayout {
        anchors.left: parent.left
        anchors.right: parent.right

        ComboBox {
            id: displayMode
            Kirigami.FormData.label: i18n("Display:")
            model: [
                i18n("Icons and text"),
                i18n("Icons only"),
                i18n("Text only"),
                i18n("Single icon with popup menu"),
            ]
            // -1 = not set yet; mirror how main.qml migrates the old option
            currentIndex: page.cfg_displayMode >= 0 ? page.cfg_displayMode : (page.cfg_showIconsOnly ? 1 : 2)
            onActivated: index => page.cfg_displayMode = index
        }
        CheckBox {
            id: useVerticalLayout
            text: i18n("Use vertical layout")
            enabled: !page.popupMode
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        ComboBox {
            id: iconSize
            Kirigami.FormData.label: i18n("Icon size:")
            enabled: !page.textOnly
            model: [
                i18n("Automatic"),
                i18n("Small"),
                i18n("Medium"),
                i18n("Large"),
            ]
        }
        ComboBox {
            id: iconStyle
            Kirigami.FormData.label: i18n("Icon style:")
            enabled: !page.textOnly
            model: [
                i18n("Colour"),
                i18n("Monochrome"),
                i18n("Grayscale"),
            ]
        }
    }
}
