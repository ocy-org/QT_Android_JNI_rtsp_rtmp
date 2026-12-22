import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import PlayerController 1.0

ApplicationWindow {
    id: root
    width: 420
    height: 680
    visible: true
    title: qsTr("Qt RTSP/RTMP 播放器")
    color: "#121212"

    
    PlayerController {
        id: player
        onStatusChanged: function(status) {
            statusLabel.text = status
        }
    }

    function defaultPort(proto) {
        return proto === "RTMP" ? "1935" : "8554"
    }

    function buildUrl() {
        var proto = protoCombo.currentText.toLowerCase()
        var ip = ipField.text.trim() === "" ? "127.0.0.1" : ipField.text.trim()
        var port = portField.text.trim() === "" ? defaultPort(protoCombo.currentText)
                                                : portField.text.trim()
        var path = pathField.text.trim()
        if (path !== "" && !path.startsWith("/"))
            path = "/" + path
        return proto + "://" + ip + ":" + port + path
    }

    component StyledField: TextField {
        color: "#ffffff"
        placeholderTextColor: "#777777"
        font.pixelSize: 16
        background: Rectangle {
            radius: 8
            color: "#2a2a2a"
            border.color: parent.activeFocus ? "#4fc3f7" : "#555555"
            border.width: 1.5
        }
    }

    component FieldLabel: Label {
        color: "#ffffff"
        font.pixelSize: 16
        Layout.preferredWidth: 60
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 16

        Label {
            text: qsTr("视频流播放设置")
            font.pixelSize: 22
            font.bold: true
            color: "#ffffff"
            Layout.alignment: Qt.AlignHCenter
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            FieldLabel { text: qsTr("协议") }

            ComboBox {
                id: protoCombo
                model: ["RTSP", "RTMP"]
                currentIndex: 0
                Layout.preferredWidth: 140
                Layout.preferredHeight: 44

                property bool portTouched: false
                onActivated: {
                    if (!portTouched)
                        portField.text = defaultPort(currentText)
                }
                background: Rectangle {
                    radius: 8
                    color: "#2a2a2a"
                    border.color: "#555555"
                    border.width: 1.5
                }
                contentItem: Text {
                    text: protoCombo.displayText
                    color: "#ffffff"
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 12
                    font.pixelSize: 16
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            FieldLabel { text: qsTr("地址") }
            StyledField {
                id: ipField
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                text: "192.168.10.51"
                placeholderText: qsTr("服务器 IP")
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            FieldLabel { text: qsTr("端口") }
            StyledField {
                id: portField
                Layout.preferredWidth: 120
                Layout.preferredHeight: 44
                text: "8554"
                inputMethodHints: Qt.ImhDigitsOnly
                onTextEdited: protoCombo.portTouched = true
            }
            Label {
                text: protoCombo.currentText === "RTMP"
                      ? qsTr("RTMP 默认 1935")
                      : qsTr("RTSP 默认 8554")
                color: "#aaaaaa"
                font.pixelSize: 13
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            FieldLabel { text: qsTr("路径") }
            StyledField {
                id: pathField
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                text: "/live"
                placeholderText: qsTr("/live 或 /live/stream")
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 44
            color: "#1d2b3a"
            radius: 8
            border.color: "#4fc3f7"
            border.width: 1

            Label {
                anchors.centerIn: parent
                text: buildUrl()
                color: "#4fc3f7"
                font.family: "monospace"
                font.pixelSize: 15
                elide: Text.ElideMiddle
                width: parent.width - 20
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Button {
                id: playButton
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                text: qsTr("▶ 播 放")
                font.pixelSize: 17
                font.bold: true
                background: Rectangle {
                    radius: 25
                    color: playButton.down ? "#1565c0" : "#1e88e5"
                }
                contentItem: Text {
                    text: playButton.text
                    color: "#ffffff"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font: playButton.font
                }
                onClicked: {
                    console.log("[QML] 播放:", buildUrl())
                    statusLabel.text = "正在连接..."
                    player.playStream(buildUrl())          // ★ 改成 player
                }
            }

            Button {
                id: stopButton
                Layout.fillWidth: true
                Layout.preferredHeight: 50
                text: qsTr("■ 停 止")
                font.pixelSize: 17
                font.bold: true
                background: Rectangle {
                    radius: 25
                    color: stopButton.down ? "#c62828" : "#e53935"
                }
                contentItem: Text {
                    text: stopButton.text
                    color: "#ffffff"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font: stopButton.font
                }
                onClicked: {
                    player.stopStream()                    // ★ 改成 player
                    statusLabel.text = "已停止"
                }
            }
        }

        Label {
            id: statusLabel
            Layout.fillWidth: true
            text: qsTr("待机")
            color: "#ffb74d"
            font.pixelSize: 14
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
        }

        Item { Layout.fillHeight: true }

        Label {
            text: qsTr("播放时将跳转到Android原生全屏播放界面")
            font.pixelSize: 12
            color: "#888888"
            Layout.alignment: Qt.AlignHCenter
        }
    }
}
