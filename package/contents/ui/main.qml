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
import QtQuick.Controls as QtControls
import QtQuick.Effects

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid

import org.kde.kirigami as Kirigami

// plasma pulseaudio plugin
import org.kde.plasma.private.volume

PlasmoidItem {
    id: main

    // Display modes (see config/main.xml)
    readonly property int modeIconsAndText: 0
    readonly property int modeIconsOnly: 1
    readonly property int modeTextOnly: 2
    readonly property int modePopup: 3

    // -1 means "not set yet": derive it from the old showIconsOnly option
    // so existing setups keep their look after upgrading.
    readonly property int displayMode: plasmoid.configuration.displayMode >= 0
        ? plasmoid.configuration.displayMode
        : (plasmoid.configuration.showIconsOnly ? modeIconsOnly : modeTextOnly)
    readonly property bool popupMode: displayMode === modePopup
    readonly property bool showIcons: displayMode === modeIconsAndText || displayMode === modeIconsOnly
    readonly property bool showText: displayMode === modeIconsAndText || displayMode === modeTextOnly
    property bool useVerticalLayout: plasmoid.configuration.useVerticalLayout

    // Icon size and style, see config/main.xml. Apply to every mode that
    // shows icons; size doesn't affect the rows inside the popup.
    readonly property int iconSizeSetting: plasmoid.configuration.iconSize
    readonly property int iconStyle: plasmoid.configuration.iconStyle

    // Icon size inside buttons; "Automatic" keeps Plasma's usual button icon size
    readonly property int buttonIconSize: {
        switch (iconSizeSetting) {
        case 2: return Kirigami.Units.iconSizes.medium;
        case 3: return Kirigami.Units.iconSizes.large;
        default: return Kirigami.Units.iconSizes.smallMedium;
        }
    }

    readonly property QtObject sinkModel: SinkModel {}

    // A device icon drawn in the configured style (colour, monochrome or grayscale).
    component DeviceIcon: Kirigami.Icon {
        property string iconName
        property int iconStyle

        readonly property bool monochrome: iconStyle === 1

        // Monochrome: prefer the theme's symbolic variant, falling back to the
        // regular icon; either way it's drawn as a mask in the text colour.
        source: monochrome && !iconName.endsWith("-symbolic") ? iconName + "-symbolic" : iconName
        fallback: iconName
        isMask: monochrome
        color: Kirigami.Theme.textColor

        layer.enabled: iconStyle === 2
        layer.effect: MultiEffect {
            saturation: -1.0
        }
    }

    readonly property var defaultSink: PreferredDevice.sink
    readonly property var defaultPort: defaultSink && defaultSink.ports ? defaultSink.ports[defaultSink.activePortIndex] : null
    readonly property string defaultDescription: defaultPort ? defaultPort.description
        : (defaultSink ? defaultSink.description : "")
    readonly property string defaultIcon: defaultSink ? iconNameFromPort(defaultPort, defaultSink.iconName || "audio-card") : "audio-card"

    preferredRepresentation: popupMode ? compactRepresentation : fullRepresentation

    toolTipMainText: i18n("Audio Output")
    toolTipSubText: defaultDescription

    // from plasma-volume-control applet
    function iconNameFromPort(port, fallback) {
        if (port) {
            if (port.name.indexOf("speaker") !== -1) {
                return "audio-speakers-symbolic";
            } else if (port.name.indexOf("headphones") !== -1) {
                return "audio-headphones";
            } else if (port.name.indexOf("hdmi") !== -1) {
                return "video-television";
            } else if (port.name.indexOf("mic") !== -1) {
                return "audio-input-microphone";
            } else if (port.name.indexOf("phone") !== -1) {
                return "phone";
            }
        }
        return fallback;
    }

    // Panel icon for popup mode; shows the icon of the current output device.
    compactRepresentation: MouseArea {
        id: compactRoot

        property bool wasExpanded: false

        // Stay square in panels; without explicit hints the panel falls back
        // to the full representation's (popup) width and leaves a big gap.
        readonly property bool horizontal: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        readonly property real squareSize: horizontal ? height : (vertical ? width : Kirigami.Units.gridUnit * 3)

        // 0 = fill the panel, otherwise a fixed size capped at the panel thickness
        readonly property real iconPixelSize: {
            switch (main.iconSizeSetting) {
            case 1: return Math.min(Kirigami.Units.iconSizes.smallMedium, squareSize);
            case 2: return Math.min(Kirigami.Units.iconSizes.medium, squareSize);
            case 3: return Math.min(Kirigami.Units.iconSizes.large, squareSize);
            default: return squareSize;
            }
        }
        // Length along the panel: shrink with the icon so no gap is left around it
        readonly property real length: main.iconSizeSetting === 0
            ? squareSize
            : Math.min(squareSize, iconPixelSize + Kirigami.Units.smallSpacing * 2)

        Layout.minimumWidth: vertical ? 0 : length
        Layout.preferredWidth: vertical ? -1 : length
        Layout.maximumWidth: horizontal ? length : Infinity
        Layout.minimumHeight: horizontal ? 0 : length
        Layout.preferredHeight: horizontal ? -1 : length
        Layout.maximumHeight: vertical ? length : Infinity

        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        onPressed: wasExpanded = main.expanded
        onClicked: main.expanded = !wasExpanded

        DeviceIcon {
            anchors.centerIn: parent
            width: compactRoot.iconPixelSize
            height: compactRoot.iconPixelSize
            iconName: main.defaultIcon
            iconStyle: main.iconStyle
            active: compactRoot.containsMouse
        }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: content.implicitWidth
        Layout.minimumHeight: content.implicitHeight
        Layout.preferredWidth: main.popupMode ? Math.max(content.implicitWidth, Kirigami.Units.gridUnit * 14) : content.implicitWidth
        Layout.preferredHeight: content.implicitHeight

        Loader {
            id: content
            anchors.fill: parent
            sourceComponent: main.popupMode ? deviceList : buttonGrid
        }
    }

    // Row/column of buttons shown directly in the panel or on the desktop.
    Component {
        id: buttonGrid

        GridLayout {
            flow: main.useVerticalLayout ? GridLayout.TopToBottom : GridLayout.LeftToRight

            Repeater {
                model: main.sinkModel

                delegate: PlasmaComponents.Button {
                    id: button

                    enabled: currentPort !== null

                    // Kept for accessibility; the visible label is drawn by contentItem
                    text: currentDescription

                    // Custom content so the icon can be sized and styled
                    contentItem: Item {
                        implicitWidth: row.implicitWidth
                        implicitHeight: row.implicitHeight

                        RowLayout {
                            id: row
                            anchors.centerIn: parent
                            width: Math.min(implicitWidth, parent.width)
                            spacing: Kirigami.Units.smallSpacing

                            DeviceIcon {
                                visible: main.showIcons
                                Layout.preferredWidth: main.buttonIconSize
                                Layout.preferredHeight: main.buttonIconSize
                                Layout.alignment: Qt.AlignVCenter
                                iconName: main.iconNameFromPort(button.currentPort, model.IconName)
                                iconStyle: main.iconStyle
                            }
                            PlasmaComponents.Label {
                                visible: main.showText
                                Layout.fillWidth: true
                                text: button.currentDescription
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }

                    // Not checkable: the checked state only follows the default sink,
                    // so clicking the already-active device doesn't uncheck it.
                    checked: sink.default

                    QtControls.ToolTip.text: currentDescription
                    QtControls.ToolTip.visible: hovered
                    QtControls.ToolTip.delay: Kirigami.Units.toolTipDelay

                    Layout.fillWidth: true
                    Layout.preferredWidth: main.showText ? Kirigami.Units.gridUnit * 10 : -1

                    readonly property var sink: model.PulseObject
                    readonly property var currentPort: model.Ports[model.ActivePortIndex]
                    readonly property string currentDescription: currentPort ? currentPort.description : model.Description

                    onClicked: sink.default = true
                }
            }
        }
    }

    // Menu-like list shown in the popup.
    Component {
        id: deviceList

        ColumnLayout {
            spacing: 0

            Repeater {
                model: main.sinkModel

                delegate: PlasmaComponents.ItemDelegate {
                    id: row

                    Layout.fillWidth: true

                    enabled: currentPort !== null

                    text: currentDescription
                    highlighted: sink.default

                    contentItem: RowLayout {
                        spacing: Kirigami.Units.smallSpacing

                        DeviceIcon {
                            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
                            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
                            iconName: main.iconNameFromPort(row.currentPort, model.IconName)
                            iconStyle: main.iconStyle
                        }
                        PlasmaComponents.Label {
                            Layout.fillWidth: true
                            text: row.currentDescription
                            elide: Text.ElideRight
                        }
                    }

                    readonly property var sink: model.PulseObject
                    readonly property var currentPort: model.Ports[model.ActivePortIndex]
                    readonly property string currentDescription: currentPort ? currentPort.description : model.Description

                    onClicked: {
                        sink.default = true;
                        main.expanded = false;
                    }
                }
            }
        }
    }
}
