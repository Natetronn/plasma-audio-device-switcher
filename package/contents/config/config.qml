/*
    SPDX-FileCopyrightText: 2017 Andreas Krutzler <andreas.krutzler@gmx.net>
    SPDX-FileCopyrightText: 2024-2026 Nathan Doyle

    SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
*/

import QtQuick

import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
         name: i18n("General")
         icon: "preferences-desktop-plasma"
         source: "ConfigGeneral.qml"
    }
}