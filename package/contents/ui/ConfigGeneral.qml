/*
    SPDX-FileCopyrightText: 2017 Andreas Krutzler <andreas.krutzler@gmx.net>
    SPDX-FileCopyrightText: 2024-2026 Nathan Doyle

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick
import QtQuick.Controls
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    // Must match the order of the Display combo box and config/main.xml
    readonly property int modeTextOnly: 2
    readonly property int modePopup: 3

    property alias cfg_displayMode: displayMode.currentIndex
    property alias cfg_layout: layoutCombo.currentIndex
    property alias cfg_hideUnavailable: hideUnavailable.checked
    property alias cfg_wheelSwitchesDevice: wheelSwitchesDevice.checked
    property alias cfg_iconSize: iconSize.currentIndex
    property alias cfg_iconStyle: iconStyle.currentIndex

    Kirigami.FormLayout {
        ComboBox {
            id: displayMode
            Kirigami.FormData.label: i18n("Display:")
            model: [
                i18n("Icons and text"),
                i18n("Icons only"),
                i18n("Text only"),
                i18n("Single icon with popup menu"),
            ]
        }
        ComboBox {
            id: layoutCombo
            Kirigami.FormData.label: i18n("Layout:")
            enabled: displayMode.currentIndex !== page.modePopup
            model: [
                i18n("Automatic (follow the panel)"),
                i18n("Horizontal"),
                i18n("Vertical"),
            ]
        }
        CheckBox {
            id: hideUnavailable
            text: i18n("Hide outputs with nothing connected")
        }
        CheckBox {
            id: wheelSwitchesDevice
            text: i18n("Switch devices with mouse wheel")
        }

        Item {
            Kirigami.FormData.isSection: true
        }

        ComboBox {
            id: iconSize
            Kirigami.FormData.label: i18n("Icon size:")
            enabled: displayMode.currentIndex !== page.modeTextOnly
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
            enabled: displayMode.currentIndex !== page.modeTextOnly
            model: [
                i18n("Colour"),
                i18n("Monochrome"),
                i18n("Grayscale"),
            ]
        }
    }
}
