import QtQuick 2.0
import QtQuick.Controls 2.1
import QtQuick.Controls.Material 2.1
import QtQuick.Window
import "qrc:/qmlComponents" as Components

ApplicationWindow {
    id: chatWindow
    width: 420 + 24
    height: 650 + 24
    title: "SynthMoth Chat"
    flags: Qt.Window | Qt.WindowStaysOnTopHint | Qt.FramelessWindowHint
    color: "transparent"          // важно для прозрачности

    property var twitchBot: null
    property real chatOpacity: 1.0
    property string colorMsg: "#FFFFFF"
    property string borderSource: "file:///C:/Users/galts/OneDrive/Рабочий стол/synth_moth/borders/empty_border.png"
    
    Material.theme: Material.Dark
    Material.accent: Material.Red

    function showChat() {
        opacityAnimation.stop()
        chatOpacity = 1.0
    }

    function hideChat() {
        opacityAnimation.stop()
        chatOpacity = 0.0
    }

    function setTextColor(color) {
        colorMsg = color
    }

    function test() {
        chatList.append({"nick": "huesos", "msg": "huesos: ya hochu pizzu" + chatView.count})
        page.counter += 1
    }

    function setBorderSource(source) {
        borderSource = source
    }

    Components.ChatContextMenu {
        id: chatMenu
    }

    Rectangle {
        id: chatBackground
        anchors.fill: parent
        radius: 14
        opacity: chatView.opacity
        
        // Тёмный полупрозрачный фон
        color: "#B30D0D12"

        border.color: "#33FFFFFF"
        border.width: 1
    }

    Timer {
        id: timerchat
        interval: 4000
        onTriggered: opacityAnimation.start()
    }

    Rectangle {
        id: titleBar
        width: parent.width
        height: 36
        color: "#22FFFFFF"
        radius: 14

        Text {
            anchors.centerIn: parent
            text: "Chat"
            color: "white"
            font.bold: true
        }

        MouseArea {
            anchors.fill: parent
            property real startX: 0
            property real startY: 0

            onPressed: function(mouse) {
                startX = mouse.x
                startY = mouse.y
            }

            onPositionChanged: function(mouse) {
                if (pressed) {
                    chatWindow.x += mouse.x - startX
                    chatWindow.y += mouse.y - startY
                }
            }
        }
    }

    BorderImage {
        id: chatBorder
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.top: titleBar.bottom
        width: parent.width
        source: borderSource
        border.left: 40
        border.top: 40
        border.right: 40
        border.bottom: 40
        horizontalTileMode: BorderImage.Round
        verticalTileMode: BorderImage.Round
    }

    ListView {
        id: chatView
        anchors.top: titleBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.topMargin: 40
        anchors.leftMargin: 20
        anchors.rightMargin: 20
        anchors.bottomMargin: 30
        model: chatList
        delegate: chatDelegate
        clip: true
        spacing: 6
        opacity: chatOpacity

        ScrollBar.vertical: ScrollBar {
            parent: chatView.parent
            anchors.top: chatView.top
            anchors.left: chatView.right
            anchors.bottom: chatView.bottom
            Material.accent: Material.BlueGrey
        }
    
        onCountChanged: {
            if (count > 0) {
                Qt.callLater(positionViewAtEnd)
            }
        }
    }
    NumberAnimation {
        id: opacityAnimation
        target: chatWindow
        property: "chatOpacity"
        to: 0
        duration: 2000
    }

    ListModel {
        id: chatList
    }

    Component {
        id: chatDelegate
        Item {
            width: chatView.width
            height: chatMsg.implicitHeight + 10

            property string nick: model.nick

            Rectangle {
                // фон при наведении
                anchors.fill: parent
                color: mouseArea.containsMouse ? "#22ffffff" : "transparent"
                radius: 6
            }

            Text {
                id: chatMsg
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                leftPadding: 8
                rightPadding: 8
                text: model.msg
                textFormat: Text.StyledText
                wrapMode: Text.WordWrap
                font.pointSize: 15
                font.family: "Papyrus"
                font.italic: true
                color: colorMsg
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: function(mouse) {
                    chatMenu.user = nick
                    chatMenu.popup()
                }
            }
        }
    }

    // ===== Приём сообщений =====
    Connections {
        target: twitchBot

        function onMessageReceived(user_name, message, user_color) {
            if (!twitchBot)
                return
            console.log(user_name.length)
            var userLen = user_name.length - 36
            var msg = "<font color=\"" + user_color + "\"><b>" + user_name + "</b></font><font>:" + message + "</font>"
            chatList.append({"nick": user_name, "msg": msg})
            opacityAnimation.stop()
            chatOpacity = 1
            timerchat.restart()
        }
    }
}