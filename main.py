import asyncio
import sys
import os
from pathlib import Path
from dotenv import dotenv_values
from dotenv import load_dotenv
from configparser import ConfigParser

from PySide6.QtCore import QObject, Slot, Signal, QThread, Property, QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtWidgets import QApplication
from PySide6.QtQml import QQmlApplicationEngine, QmlElement
from PySide6.QtQuickControls2 import QQuickStyle

import synth_moth_chat_rc

from synth_moth import TwitchChatBot

QML_IMPORT_NAME = "io.qt.textproperties"
QML_IMPORT_MAJOR_VERSION = 1
SETTINGS_FILE_PATH = os.path.dirname(__file__) + "\\settings.ini"

@QmlElement
class Bridge(QObject):
    def __init__(self, parent=None):
        super().__init__(parent)

    def read_settings(self):
        self.settings_object.read(SETTINGS_FILE_PATH)
        self.settings_values = self.settings_object

    def write_settings(self):
        with open(SETTINGS_FILE_PATH, 'w') as settings:
            self.settings_object = self.settings_values
            self.settings_object.write(settings)

    @Slot()
    def initSettings(self):
        self.settings_values = None
        self.settings_object = ConfigParser()
        self.changed = False

        if not os.path.exists(SETTINGS_FILE_PATH)\
            or (self.settings_object.read(SETTINGS_FILE_PATH) and "ChatSettings" not in self.settings_object):
            with open(SETTINGS_FILE_PATH, 'w') as settings:
                self.settings_object.clear()
                self.settings_object["ChatSettings"] = {
                    "colorMsg": "#ffffff",
                    "sizeMsg": "15"
                }
                print(self.settings_object)
                self.settings_object.write(settings)

        self.read_settings()

    @Slot()
    def writeSettings(self):
        if self.changed:
            self.write_settings()

    @Slot(str, float, str, result=str)
    def getTextColor(self, s, v, c):
        self.changed = True
        colorIntensity = int(v * 255)
        colorIntensityHex = "" + hex(colorIntensity)[2:]
        if s.lower() == "sred":
            self.settings_values["ChatSettings"]["colorMsg"] = c[0]+colorIntensityHex.zfill(2)+c[3:]
        elif s.lower() == "sgreen":
            self.settings_values["ChatSettings"]["colorMsg"] = c[0:3]+colorIntensityHex.zfill(2)+c[5:]
        elif s.lower() == "sblue":
            self.settings_values["ChatSettings"]["colorMsg"] = c[0:5]+colorIntensityHex.zfill(2)

        return self.settings_values["ChatSettings"]["colorMsg"]

    @Slot(result=str)
    def loadColor(self):
        return self.settings_values["ChatSettings"]["colorMsg"]
    
    @Slot(result=str)
    def loadSize(self):
        return self.settings_values["ChatSettings"]["sizeMsg"]

    @Slot(float, result=int)
    def getSize(self, s):
        self.changed = True
        size = int(s * 34)

        if size <= 1:
            self.settings_values["ChatSettings"]["sizeMsg"] = '1'
        else:
            self.settings_values["ChatSettings"]["sizeMsg"] = str(size)

        return int(self.settings_values["ChatSettings"]["sizeMsg"])

    @Slot(result=list)
    def getBorderList(self):
        #TODO подумать над дальшнейшим улучшением
        borders_path = os.path.dirname(__file__) + "\\borders\\"
        return [f for f in os.listdir(borders_path) if os.path.isfile(os.path.join(borders_path, f))]


os.environ["QT_QPA_PLATFORM"] = "windows"

def main():
    app = QApplication(sys.argv)
    QQuickStyle.setStyle("Material")

    engine = QQmlApplicationEngine()

    dotenv_path = os.path.join(os.path.dirname(__file__), '.env')
    
    if os.path.exists(dotenv_path):
        load_dotenv(dotenv_path)
    
    config = dotenv_values(".env")

    bot = TwitchChatBot(
        app_id=config['CLIENT_ID'],
        app_secret=config['SECRET'],
        target_channel=config['TARGET_CHANNEL'] 
    )

    engine.rootContext().setContextProperty("twitchBot", bot)

    qml_file = 'qrc:/view.qml'
    engine.load(QUrl(qml_file))   # или qrc:/view.qml

    if not engine.rootObjects():
        print("Ошибка загрузки QML")
        sys.exit(-1)

    sys.exit(app.exec())

if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        print(f"Критическая ошибка: {e}")
    finally:
        # Принудительная очистка (на всякий случай)
        QApplication.quit()