import QtQuick

Window {
    id: root

    property int clicks: 0

    width: 400
    height: 300
    visible: true
    title: "Hello Measure"

    Column {
        anchors.centerIn: parent
        spacing: 12

        Text {
            text: "Clicked " + root.clicks + " times"
        }

        Rectangle {
            width: 120
            height: 36
            color: "lightgray"
            border.color: "gray"

            Text {
                anchors.centerIn: parent
                text: "Click"
            }

            TapHandler {
                onTapped: root.clicks++
            }
        }
    }
}
