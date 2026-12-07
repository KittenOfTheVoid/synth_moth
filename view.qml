// Copyright (C) 2021 The Qt Company Ltd.
// SPDX-License-Identifier: LicenseRef-Qt-Commercial


import QtQuick 2.0
import QtQuick.Layouts 1.11
import QtQuick.Controls 2.1
import QtQuick.Window 2.1
import QtQuick.Controls.Material 2.1
import QtQml

import "qrc:/qmlComponents" as Components

import io.qt.textproperties 1.0

ApplicationWindow {
    id: page
    width: 900
    height: 800
    visible: true
    Material.theme: Material.Dark
    Material.accent: Material.Red
    title: "SynthMoth"
    property int counter: 0

    Bridge {
        id: bridge
    }

    property QtObject chat
    property var chatWindow: null
    property bool loadingSettings: false

    GridLayout {
        id: grid
        columns: 2

        ColumnLayout {
            id: chatWindowColumn
            spacing: 2
            Layout.columnSpan: 1
            Layout.preferredWidth: 400
            Layout.preferredHeight: 400
            Layout.fillWidth: true
            Button {
                id: chatWindowButton
                text: chatWindow === null ? "Open Chat" : "Close Chat"
                highlighted: true
                Material.accent: Material.Blue
                onClicked: {
                    if (chatWindow === null) {
                        var component = Qt.createComponent("qrc:/qmlComponents/ChatWindow.qml")
                        if (component.status === Component.Ready) {
                            chatWindow = component.createObject(null)
                            chatWindow.twitchBot = twitchBot
                            chatWindow.closing.connect(function() {
                                chatWindow.destroy()
                                chatWindow = null
                            })
                        } else {
                            console.error("Ошибка загрузки ChatWindow:", component.errorString())
                        }
                        chatWindow.show()
                        chatWindow.raise()
                        chatWindow.requestActivate()
                        loadingSettings = true
                        var loadedColor =  Qt.color(bridge.loadColor())
                        var loadedSize = bridge.loadSize()
                        sred.value = loadedColor.r
                        sblue.value = loadedColor.b
                        sgreen.value = loadedColor.g
                        ssize.value = loadedSize/34
                        loadingSettings = false
                    }
                    else {
                        chatWindow.close()
                        bridge.writeSettings()
                    }
                }
            }
            ComboBox {
                id: borderComboBox
                model: bridge.getBorderList()
                onActivated: chatWindow.borderSource = "file:///C:/Users/galts/OneDrive/Рабочий стол/synth_moth/borders/" + currentValue
            }
        }

        ColumnLayout {
            id: rightcolumn
            spacing: 2
            Layout.columnSpan: 1
            Layout.preferredWidth: 400
            Layout.preferredHeight: 400
            Layout.fillWidth: true

            RowLayout {
                Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter

                /*Button {
                    id: green
                    text: "Green"
                    highlighted: true
                    Material.accent: Material.Green
                    onClicked: {
                        leftlabel.color = bridge.getColor(green.text)
                        leftlabel.text = leftlabel.text + "test text <br>"
                    }
                }*/
                Button {
                    id: blue
                    text: "Turn On"
                    highlighted: true
                    Material.accent: Material.Green
                    enabled: !twitchBot.isWorking
                    onClicked: {
                        twitchBot.startBot()
                    }
                }
                Button {
                    id: nonebutton
                    text: "Turn Off"
                    highlighted: true
                    Material.accent: Material.Red
                    enabled: twitchBot.isWorking
                    onClicked: {
                        twitchBot.stopBot()
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
                Text {
                    id: rightlabel
                    color: "white"
                    Layout.alignment: Qt.AlignLeft
                    text: "Font size"
                    Material.accent: Material.White
                }
                Slider {
                    width: rightcolumn.width*0.6
                    Layout.alignment: Qt.AlignRight
                    id: ssize
                    value: 0.5
                    onValueChanged: {
                        if (!chatWindow)
                            return
                        chatWindow.setTextSize(bridge.getSize(value))
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
                Text {
                    id:sredlabel
                    color: "white"
                    Layout.alignment: Qt.AlignLeft
                    text: "sred"
                    Material.accent: Material.White
                }
                Slider {
                    width: rightcolumn.width*0.6
                    Layout.alignment: Qt.AlignRight
                    id: sred
                    value: 0.5
                    onValueChanged: {
                        if (!chatWindow)
                            return
                        chatWindow.setTextColor(bridge.getTextColor(sredlabel.text, value, chatWindow.colorMsg))
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
                Text {
                    id: sgreenlabel
                    color: "white"
                    Layout.alignment: Qt.AlignLeft
                    text: "sgreen"
                    Material.accent: Material.White
                }
                Slider {
                    width: rightcolumn.width*0.6
                    Layout.alignment: Qt.AlignRight
                    id: sgreen
                    value: 0.5
                    onValueChanged: {
                        if (!chatWindow)
                            return
                        chatWindow.setTextColor(bridge.getTextColor(sgreenlabel.text, value, chatWindow.colorMsg))
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
                Text {
                    id: sbluelabel
                    color: "white"
                    Layout.alignment: Qt.AlignRight
                    text: "sblue"
                    Material.accent: Material.White
                }
                Slider {
                    width: rightcolumn.width*0.6
                    Layout.alignment: Qt.AlignLeft
                    id: sblue
                    value: 0.5
                    onValueChanged: {
                        if (!chatWindow)
                            return
                        chatWindow.setTextColor(bridge.getTextColor(sbluelabel.text, value, chatWindow.colorMsg))
                    }
                }
            }
            RowLayout {
                Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter

                Button {
                    id: visiblechat
                    text: chatWindow && chatWindow.chatOpacity === 1 ? "Hide" : "Show"
                    highlighted: true
                    Material.accent: Material.BlueGrey
                    onClicked: {
                        if (!chatWindow)
                            return
                        chatWindow.chatOpacity === 1 ? chatWindow.hideChat() : chatWindow.showChat()
                    }
                }
                Button {
                    id: test
                    text: "Test"
                    highlighted: true
                    Material.accent: Material.BlueGrey
                    onClicked: {
                        if (!chatWindow)
                            return
                        chatWindow.test()
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        bridge.initSettings()
    }

    onClosing: {
        bridge.writeSettings()
        chatWindow.close()
    }
}
