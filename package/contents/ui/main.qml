/*
    SPDX-FileCopyrightText: 2017 Andreas Krutzler <andreas.krutzler@gmx.net>
    SPDX-FileCopyrightText: 2024-2026 Nathan Doyle

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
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

    readonly property int displayMode: Plasmoid.configuration.displayMode
    readonly property bool popupMode: displayMode === modePopup
    readonly property bool showIcons: displayMode === modeIconsAndText || displayMode === modeIconsOnly
    readonly property bool showText: displayMode === modeIconsAndText || displayMode === modeTextOnly
    // Layout of the button modes: 0 = automatic (a column on vertical panels,
    // a row on horizontal panels and the desktop), 1 = horizontal, 2 = vertical
    readonly property int layoutSetting: Plasmoid.configuration.layout
    readonly property bool verticalLayout: layoutSetting === 2
        || (layoutSetting === 0 && Plasmoid.formFactor === PlasmaCore.Types.Vertical)

    // Outputs whose active port reports nothing connected (e.g. the three
    // HDMI/DisplayPort outputs Intel laptops always have) are hidden unless
    // they're the current output; scrolling always skips them.
    readonly property bool hideUnavailable: Plasmoid.configuration.hideUnavailable
    // PulseAudioQt::Profile::Unavailable (the enum lives on Profile, which QML can't name)
    readonly property int portUnavailable: 2
    function isConnected(port) {
        return !port || port.availability !== portUnavailable;
    }
    readonly property bool wheelSwitchesDevice: Plasmoid.configuration.wheelSwitchesDevice

    // Icon size and style, see config/main.xml. Apply to every mode that
    // shows icons; size doesn't affect the rows inside the popup.
    readonly property int iconSizeSetting: Plasmoid.configuration.iconSize
    readonly property int iconStyle: Plasmoid.configuration.iconStyle

    // Icon size inside buttons; "Automatic" keeps Plasma's usual button icon size
    readonly property int buttonIconSize: {
        switch (iconSizeSetting) {
        case 2: return Kirigami.Units.iconSizes.medium;
        case 3: return Kirigami.Units.iconSizes.large;
        default: return Kirigami.Units.iconSizes.smallMedium;
        }
    }

    readonly property QtObject sinkModel: SinkModel {}

    // One entry per output device, independent of which view is shown, so the
    // mouse wheel can switch devices even while the popup is closed.
    Instantiator {
        id: sinkList
        model: main.sinkModel
        delegate: QtObject {
            readonly property var sink: model.PulseObject
            readonly property var port: model.Ports[model.ActivePortIndex]
            // Same rule as the buttons' "enabled", plus: something is connected
            readonly property bool usable: port !== null && main.isConnected(port)
        }
    }

    // Make the next (step = 1) or previous (step = -1) usable device the
    // default, wrapping around at the ends.
    function switchDevice(step) {
        const count = sinkList.count;
        let current = -1;
        for (let i = 0; i < count; ++i) {
            const entry = sinkList.objectAt(i);
            if (entry && entry.sink && entry.sink.default) {
                current = i;
                break;
            }
        }
        for (let k = 1; k < count + (current < 0 ? 1 : 0); ++k) {
            const i = (((current + step * k) % count) + count) % count;
            const entry = sinkList.objectAt(i);
            if (entry && entry.sink && entry.usable) {
                entry.sink.default = true;
                return;
            }
        }
    }

    // Wheel handling shared by the panel icon and the buttons. Deltas are
    // added up so a touchpad swipe (many small steps) switches one device per
    // notch (120 units) instead of racing through all of them.
    property int wheelDelta: 0
    function handleWheel(wheel) {
        let delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x;
        if (wheel.inverted) {
            delta = -delta;
        }
        wheelDelta += delta;
        while (wheelDelta >= 120) {
            wheelDelta -= 120;
            switchDevice(-1);   // scroll up: previous device
        }
        while (wheelDelta <= -120) {
            wheelDelta += 120;
            switchDevice(1);    // scroll down: next device
        }
    }

    // A device icon drawn in the configured style
    // (iconStyle: 0 = colour, 1 = monochrome, 2 = grayscale).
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

    // Icon for a device, picked from the type of its active port. Types
    // without a fitting icon (USB, Bluetooth, line out, ...) use the icon
    // PipeWire/PulseAudio reports for the device itself.
    function iconNameFromPort(port, fallback) {
        if (!port) {
            return fallback;
        }
        switch (port.type) {
        case Port.Speaker:
            return "audio-speakers-symbolic";
        case Port.Headphones:
        case Port.Headset:
            return "audio-headphones";
        case Port.HDMI:
        case Port.TV:
        case Port.Video:
            return "video-television";
        case Port.Handset:
        case Port.Earpiece:
        case Port.Handsfree:
        case Port.Phone:
            return "phone";
        default:
            return fallback;
        }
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
        onWheel: wheel => {
            if (main.wheelSwitchesDevice) {
                main.handleWheel(wheel);
            } else {
                wheel.accepted = false;
            }
        }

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
        // In the popup, never be taller than the list: Plasma remembers the
        // popup's last size, which would otherwise leave empty space when
        // fewer outputs are shown (e.g. after unplugged ones are hidden).
        Layout.maximumHeight: main.popupMode ? content.implicitHeight : Number.POSITIVE_INFINITY

        // Scroll over the buttons to switch devices (not inside the popup,
        // where the panel icon already handles it)
        WheelHandler {
            enabled: main.wheelSwitchesDevice && !main.popupMode
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => main.handleWheel(event)
        }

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
            flow: main.verticalLayout ? GridLayout.TopToBottom : GridLayout.LeftToRight

            Repeater {
                model: main.sinkModel

                delegate: PlasmaComponents.Button {
                    id: button

                    enabled: currentPort !== null
                    visible: !main.hideUnavailable || sink.default || main.isConnected(currentPort)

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
                    visible: !main.hideUnavailable || sink.default || main.isConnected(currentPort)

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
