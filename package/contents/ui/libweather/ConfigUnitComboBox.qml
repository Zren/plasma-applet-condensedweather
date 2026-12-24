// SPDX-License-Identifier: GPL-2.0-or-later
import QtQuick
import QtQuick.Controls as QQC2

QQC2.ComboBox {
    property var configuration
    property string configKey
    textRole: "text"
    valueRole: "unitId"
    currentIndex: {
        var selected = configuration ? configuration[configKey] : 0
        if (model)
            for (var i = 0; i < model.length; i++)
                if (model[i].unitId === selected)
                    return i
        return 0
    }
    onActivated: {
        if (configuration)
            configuration[configKey] = currentValue
    }
}
