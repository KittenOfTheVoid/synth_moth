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
    property real sizeMsg: 15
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

    function setTextSize(size) {
        sizeMsg = size
    }

    function test() {
        chatList.append({"nick": "huesos", "segmentsJson": JSON.stringify([{"type":"text", "value":"ya hochu pizzu" + chatView.count}])})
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
            height: content.implicitHeight + 12

            property string nick: model.nick
            property string userColor: model.userColor || "#FFFFFF"

            // Парсим обратно в массив
            property var segments: {
                try {
                    return JSON.parse(model.segmentsJson || "[]")
                } catch (e) {
                    console.log("Ошибка парса segments:", e)
                    return []
                }
            }

            Rectangle {
                // фон при наведении
                anchors.fill: parent
                color: mouseArea.containsMouse ? "#22ffffff" : "transparent"
                radius: 6
            }
            // Сегменты сообщения
            Flow {
                id: content
                width: parent.width - 90
                spacing: 2

                // Ник
                Text {
                    text: "<b>" + nick + "</b>:"
                    color: userColor
                    font.pointSize: 15
                    font.family: "Papyrus"
                    textFormat: Text.RichText
                    verticalAlignment: Text.AlignVCenter
                }

                Repeater {
                    model: segments

                    Item {
                        width: seg && seg.type === "emote" ? 28 : (loader.item ? loader.item.width : 0)
                        height: seg && seg.type === "emote" ? 28 : (loader.item ? loader.item.implicitHeight : 0)

                        property var seg: modelData

                        Loader {
                            id: loader
                            anchors.verticalCenter: parent.verticalCenter

                            sourceComponent: seg && seg.type === "emote"
                                            ? emoteComponent
                                            : textComponent

                            onLoaded: {
                                if (!item || !seg) return

                                if (seg.type === "emote") {
                                    item.source = seg.url || ""
                                } else {
                                    item.text = seg.value || ""
                                }
                            }

                            Binding {
                                target: loader.item
                                property: "segmentColor"
                                value: chatWindow.colorMsg
                                when: loader.item && seg && seg.type === "text"
                            }
                            Binding {
                                target: loader.item
                                property: "segmentSize"
                                value: chatWindow.sizeMsg
                                when: loader.item && seg && seg.type === "text"
                            }
                        }
                    }
                }
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: {
                    chatMenu.user = nick
                    chatMenu.popup()
                }
            }
        }
    }

    // Компоненты
    Component {
        id: textComponent
        Text {
            property color segmentColor: chatWindow.colorMsg
            property real segmentSize: chatWindow.sizeMsg

            color: segmentColor
            font.pointSize: segmentSize
            font.family: "Papyrus"
            verticalAlignment: Text.AlignVCenter
            width: Math.min(implicitWidth, chatView.width - 90)
            wrapMode: Text.Wrap
        }
    }

    Component {
        id: emoteComponent
        AnimatedImage {
            width: 28
            height: 28
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            smooth: true
            playing: true
            cache: true
        }
    }
    // ===== Приём сообщений =====
    Connections {
        target: twitchBot

        function onMessageReceived(user_name, segments_list, user_color) {
            if (!twitchBot)
                return
            console.log("segmentsJson:", JSON.stringify(segments_list))
            chatList.append({
                "nick": user_name,
                "segmentsJson": JSON.stringify(segments_list),
                "userColor": user_color
            })
            opacityAnimation.stop()
            chatOpacity = 1
            timerchat.restart()
        }
    }
}