import org.kde.kirigami as Kirigami
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore

ColumnLayout {
	id: detailsView
	spacing: Kirigami.Units.smallSpacing

	property var model
    readonly property bool showHourly: hourlyForecast.visible

	//--- Settings
	readonly property int detailsFontSize: plasmoid.configuration.detailsFontSize * Screen.devicePixelRatio

	//--- Layout
	// The details grid code is from org.kde.plasma.weather
	GridLayout {
		Layout.alignment: Qt.AlignTop | Qt.AlignHCenter

		rowSpacing: Kirigami.Units.smallSpacing

		Repeater {
			id: labelRepeater

			model: detailsView.model

			delegate: Loader {
				readonly property int rowIndex: index
				readonly property var rowData: modelData

				Layout.minimumWidth: item.Layout.minimumWidth
				Layout.minimumHeight: item.Layout.minimumHeight
				Layout.alignment: item.Layout.alignment
				Layout.preferredWidth: item.Layout.preferredWidth
				Layout.preferredHeight: item.Layout.preferredHeight
				Layout.row: rowIndex
				Layout.column: 0

				sourceComponent: WLabel {
					Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
					opacity: forecastLayout.fadedOpacity

					text: rowData.label

					font.pixelSize: detailsView.detailsFontSize
				}
			}
		}

		Repeater {
			id: repeater

			model: detailsView.model

			delegate: Loader {
				readonly property int rowIndex: index
				readonly property var rowData: modelData

				Layout.minimumWidth: item.Layout.minimumWidth
				Layout.minimumHeight: item.Layout.minimumHeight
				Layout.alignment: item.Layout.alignment
				Layout.preferredWidth: item.Layout.preferredWidth
				Layout.preferredHeight: item.Layout.preferredHeight
				Layout.row: rowIndex
				Layout.column: 1

				sourceComponent: WLabel {
					Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
					text: rowData.text
					font.pixelSize: detailsView.detailsFontSize
				}
			}
		}
	}

	WLabel {
		text: ""
	}

	WLabel {
		id: updatedAtLabel
		Layout.fillWidth: true
		horizontalAlignment: Text.AlignHCenter
        text: weatherData.localUpdateTime
              ? i18n("Weather data: %1 (local time)", weatherData.localUpdateTime) : ""

		opacity: 0.6
		wrapMode: Text.Wrap
	}

    WLabel {
        Layout.fillWidth: true
        visible: weatherData.stale
        text: i18n("Update failed — showing last available data.")
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
    }

	WLabel {
		id: locationLabel
		Layout.fillWidth: true
		horizontalAlignment: Text.AlignHCenter
		readonly property var value: weatherData.location
		readonly property bool hasValue: !!value
		text: hasValue ? value : ""
		opacity: 0.6
		wrapMode: Text.Wrap
	}

    Item {
        visible: hourlyForecast.visible
        Layout.fillHeight: true
        Layout.preferredHeight: 0
    }

    HourlyForecastView {
        id: hourlyForecast
        Layout.fillWidth: true
        Layout.topMargin: Kirigami.Units.largeSpacing
        fontSize: detailsView.detailsFontSize
        model: weatherData.hourlyForecastModel
        visible: plasmoid.configuration.showHourlyForecast
                 && model.length > 0
                 && forecastLayout.height >= Math.max(320 * Screen.devicePixelRatio, fontSize * 24)
    }

    Item {
        visible: hourlyForecast.visible
        Layout.fillHeight: true
        Layout.preferredHeight: 0
    }

	NoticesListView {
		Layout.fillWidth: true
		model: weatherData.watchesModel
		readonly property bool showWatches: plasmoid.configuration.showWarnings
		visible: showWatches && model.length > 0
		state: "Watches"
		horizontalAlignment: Text.AlignHCenter
	}

	NoticesListView {
		Layout.fillWidth: true
		model: weatherData.warningsModel
		readonly property bool showWarnings: plasmoid.configuration.showWarnings
		visible: showWarnings && model.length > 0
		state: "Warnings"
		horizontalAlignment: Text.AlignHCenter
	}
}
