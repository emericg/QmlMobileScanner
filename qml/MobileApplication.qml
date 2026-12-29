import QtQuick
import QtQuick.Window

import ComponentLibrary
import AppUtils

import MobileSharing
import MobileUI

Window {
    id: appWindow

    minimumWidth: 480
    minimumHeight: 800

    flags: Qt.Window | Qt.MaximizeUsingFullscreenGeometryHint
    color: Theme.colorBackground
    visible: true

    // Helpers
    property bool isHdpi: (UtilsScreen.screenDpi >= 128 || UtilsScreen.screenPar >= 2.0)
    property bool isDesktop: (Qt.platform.os !== "android" && Qt.platform.os !== "ios")
    property bool isMobile: (Qt.platform.os === "android" || Qt.platform.os === "ios")
    property bool isPhone: ((Qt.platform.os === "android" || Qt.platform.os === "ios") && (UtilsScreen.screenSize < 7.0))
    property bool isTablet: ((Qt.platform.os === "android" || Qt.platform.os === "ios") && (UtilsScreen.screenSize >= 7.0))

    // Setup ThemeEngine
    Binding { target: Theme; property: "appTheme";               value: SettingsManager.appTheme }
    Binding { target: Theme; property: "appThemeAuto";           value: SettingsManager.appThemeAuto }
    Binding { target: Theme; property: "appThemeAutoMethod";     value: SettingsManager.appThemeAutoMethod }
    Binding { target: Theme; property: "appWidth";               value: appWindow.width }
    Binding { target: Theme; property: "appHeight";              value: appWindow.height }
    Binding { target: Theme; property: "screenOrientation";      value: Screen.primaryOrientation }
    Binding { target: Theme; property: "screenDpi";              value: UtilsScreen.screenDpi }
    Binding { target: Theme; property: "screenPar";              value: UtilsScreen.screenPar }
    Binding { target: Theme; property: "screenSize";             value: UtilsScreen.screenSize }
    Binding { target: Theme; property: "screenPaddingStatusbar"; value: MobileUI.statusbarHeight }
    Binding { target: Theme; property: "screenPaddingNavbar";    value: MobileUI.navbarHeight }
    Binding { target: Theme; property: "screenPaddingTop";       value: MobileUI.safeAreaTop }
    Binding { target: Theme; property: "screenPaddingLeft";      value: MobileUI.safeAreaLeft }
    Binding { target: Theme; property: "screenPaddingRight";     value: MobileUI.safeAreaRight }
    Binding { target: Theme; property: "screenPaddingBottom";    value: MobileUI.safeAreaBottom }

    // Setup MobileUI
    //Binding { target: MobileUI; property: "statusbarColor";         value: "transparent" }
    //Binding { target: MobileUI; property: "statusbarContentColor";  value: Theme.colorStatusbar }
    //Binding { target: MobileUI; property: "navbarColor";            value: "transparent" }
    //Binding { target: MobileUI; property: "navbarContentColor";     value: Theme.colorTabletmenu }

    // Mobile stuff ////////////////////////////////////////////////////////////

    // 1 = Qt.PortraitOrientation, 2 = Qt.LandscapeOrientation
    // 4 = Qt.InvertedPortraitOrientation, 8 = Qt.InvertedLandscapeOrientation
    property int screenOrientation: Screen.primaryOrientation
    property int screenOrientationFull: Screen.orientation

    property int screenPaddingStatusbar: MobileUI.statusbarHeight
    property int screenPaddingNavbar: MobileUI.navbarHeight

    property int screenPaddingTop: MobileUI.safeAreaTop
    property int screenPaddingLeft: MobileUI.safeAreaLeft
    property int screenPaddingRight: MobileUI.safeAreaRight
    property int screenPaddingBottom: MobileUI.safeAreaBottom

    MobileHeader {
        id: appHeader

        visible: (appContent.state !== "ScreenBarcodeReader")
    }

    MobileDrawer {
        id: appDrawer

        interactive: (appContent.state !== "Tutorial")
    }

    // Events handling /////////////////////////////////////////////////////////

    Component.onCompleted: {
        // Setup MobileUI
        MobileUI.statusbarTheme = Qt.binding(() => (appContent.state === "ScreenBarcodeReader") ? MobileUI.Dark : Theme.themeStatusbar)
        MobileUI.navbarTheme = Qt.binding(() => (appContent.state === "ScreenBarcodeReader") ? MobileUI.Dark : Theme.themeStatusbar)

        // Load app screen
        if (SettingsManager.defaultTab === "writer") {
            screenBarcodeWriter.loadScreen()
        } else {
            screenBarcodeReader.loadScreen()
        }
    }

    Connections {
        target: Qt.application
        function onStateChanged() {
            switch (Qt.application.state) {
                case Qt.ApplicationSuspended:
                    //console.log("Qt.ApplicationSuspended")
                    screenBarcodeReader.close()
                    break
                case Qt.ApplicationHidden:
                    //console.log("Qt.ApplicationHidden")
                    break
                case Qt.ApplicationInactive:
                    //console.log("Qt.ApplicationInactive")
                    break
                case Qt.ApplicationActive:
                    //console.log("Qt.ApplicationActive")

                    if (appContent.state === "ScreenBarcodeReader")
                        screenBarcodeReader.loadScreen()

                    // Check if we need an 'automatic' theme change
                    Theme.loadTheme(SettingsManager.appTheme)

                    break
            }
        }
    }

    Connections {
        target: appHeader
        function onLeftMenuClicked() {
            if (appHeader.leftMenuMode === "drawer") {
                appDrawer.open()
            } else if (appHeader.leftMenuMode === "close") {
                appContent.state = screenTutorial.entryPoint
            } else {
                backAction()
            }
        }
        function onRightMenuClicked() {
            //
        }
    }

    function backAction() {
        //console.log("backAction() backAction() backAction() backAction()")

        if (appContent.state === "ScreenTutorial") {
            if (screenTutorial.entryPoint === "ScreenBarcodeReader") {
                return // do nothing
            } else {
                appContent.state = screenTutorial.entryPoint
                return
            }
        }

        if (appContent.state === "ScreenBarcodeReader") {
            screenBarcodeReader.backAction()
        } else if (appContent.state === "ScreenBarcodeWriter") {
            screenBarcodeWriter.backAction()
        } else if (appContent.state === "ScreenBarcodeHistory") {
            screenBarcodeHistory.backAction()
        } else if (appContent.state === "ScreenAbout" ||
                   appContent.state === "ScreenAboutFormats" ||
                   appContent.state === "ScreenAboutPermissions") {
            screenAbout.backAction()
        } else {
            backAction_default()
        }
    }
    function backAction_default() {
        if ((appContent.state === "ScreenBarcodeReader" && SettingsManager.defaultTab === "reader") ||
            (appContent.state === "ScreenBarcodeWriter" && SettingsManager.defaultTab === "writer")) {
            if (exitTimer.running)
                Qt.quit()
            else
                exitTimer.start()
        }

        if (SettingsManager.defaultTab === "reader")
            screenBarcodeReader.loadScreen()
        else if (SettingsManager.defaultTab === "writer")
            screenBarcodeWriter.loadScreen()
    }
    function forwardAction() {
        //console.log("forwardAction() forwardAction() forwardAction() forwardAction()")
    }

    Shortcut {
        sequences: [StandardKey.Back]
        onActivated: backAction()
    }
    Shortcut {
        sequences: [StandardKey.Forward]
        onActivated: forwardAction()
    }

    Timer {
        id: exitTimer
        interval: 3333
        repeat: false
    }

    // QML /////////////////////////////////////////////////////////////////////

    FocusScope {
        id: appContent

        anchors.top: (appContent.state === "ScreenBarcodeReader") ? parent.top : appHeader.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        focus: true
        Keys.onBackPressed: backAction()

        ScreenTutorial {
            id: screenTutorial
            anchors.bottomMargin: Math.max(screenPaddingNavbar, screenPaddingBottom)
        }
        ScreenMainMenu {
            id: screenMainMenu
            anchors.bottomMargin: Math.max(screenPaddingNavbar, screenPaddingBottom)
        }

        ScreenBarcodeReader {
            id: screenBarcodeReader
        }
        ScreenBarcodeHistory {
            id: screenBarcodeHistory
            anchors.bottomMargin: Math.max(screenPaddingNavbar, screenPaddingBottom)
        }
        ScreenBarcodeWriter {
            id: screenBarcodeWriter
            anchors.bottomMargin: Math.max(screenPaddingNavbar, screenPaddingBottom)
        }

        ScreenSettings {
            id: screenSettings
            anchors.bottomMargin: Math.max(screenPaddingNavbar, screenPaddingBottom)
        }
        ScreenAbout {
            id: screenAbout
            anchors.bottomMargin: Math.max(screenPaddingNavbar, screenPaddingBottom)
        }
        ScreenAboutFormats {
            id: screenAboutFormats
            anchors.bottomMargin: Math.max(screenPaddingNavbar, screenPaddingBottom)
        }
        MobilePermissions {
            id: screenAboutPermissions
            anchors.bottomMargin: Math.max(screenPaddingNavbar, screenPaddingBottom)
        }

        // Initial state
        state: "ScreenBarcodeReader"

        onStateChanged: {
            if (state === "ScreenBarcodeReader")
                appHeader.leftMenuMode = "drawer"
            else if (state === "ScreenTutorial")
                appHeader.leftMenuMode = "close"
            else
                appHeader.leftMenuMode = "back"

            if (state === "ScreenBarcodeReader") {
                //
            } else {
                screenBarcodeReader.close()
            }
        }

        states: [
            State {
                name: "ScreenTutorial"
                PropertyChanges { target: appHeader; headerTitle: UtilsApp.appName(); }
                PropertyChanges { target: screenTutorial; visible: true; }
                PropertyChanges { target: screenMainMenu; visible: false; }
                PropertyChanges { target: screenBarcodeReader; visible: false; }
                PropertyChanges { target: screenBarcodeWriter; visible: false; }
                PropertyChanges { target: screenBarcodeHistory; visible: false; }
                PropertyChanges { target: screenSettings; visible: false; }
                PropertyChanges { target: screenAbout; visible: false; }
                PropertyChanges { target: screenAboutFormats; visible: false; }
                PropertyChanges { target: screenAboutPermissions; visible: false; }
            },

            State {
                name: "ScreenMainMenu"
                PropertyChanges { target: appHeader; headerTitle: UtilsApp.appName(); }
                PropertyChanges { target: screenTutorial; visible: false; }
                PropertyChanges { target: screenMainMenu; visible: true; }
                PropertyChanges { target: screenBarcodeReader; visible: false; }
                PropertyChanges { target: screenBarcodeWriter; visible: false; }
                PropertyChanges { target: screenBarcodeHistory; visible: false; }
                PropertyChanges { target: screenSettings; visible: false; }
                PropertyChanges { target: screenAbout; visible: false; }
                PropertyChanges { target: screenAboutFormats; visible: false; }
                PropertyChanges { target: screenAboutPermissions; visible: false; }
            },
            State {
                name: "ScreenBarcodeReader"
                PropertyChanges { target: appHeader; headerTitle: ""; }
                PropertyChanges { target: screenTutorial; visible: false; }
                PropertyChanges { target: screenMainMenu; visible: false; }
                PropertyChanges { target: screenBarcodeReader; visible: true; }
                PropertyChanges { target: screenBarcodeWriter; visible: false; }
                PropertyChanges { target: screenBarcodeHistory; visible: false; }
                PropertyChanges { target: screenSettings; visible: false; }
                PropertyChanges { target: screenAbout; visible: false; }
                PropertyChanges { target: screenAboutFormats; visible: false; }
                PropertyChanges { target: screenAboutPermissions; visible: false; }
            },
            State {
                name: "ScreenBarcodeWriter"
                PropertyChanges { target: appHeader; headerTitle: qsTr("Barcode writer"); }
                PropertyChanges { target: screenTutorial; visible: false; }
                PropertyChanges { target: screenMainMenu; visible: false; }
                PropertyChanges { target: screenBarcodeReader; visible: false; }
                PropertyChanges { target: screenBarcodeWriter; visible: true; }
                PropertyChanges { target: screenBarcodeHistory; visible: false; }
                PropertyChanges { target: screenSettings; visible: false; }
                PropertyChanges { target: screenAbout; visible: false; }
                PropertyChanges { target: screenAboutFormats; visible: false; }
                PropertyChanges { target: screenAboutPermissions; visible: false; }
            },
            State {
                name: "ScreenBarcodeHistory"
                PropertyChanges { target: appHeader; headerTitle: qsTr("Barcodes history"); }
                PropertyChanges { target: screenTutorial; visible: false; }
                PropertyChanges { target: screenMainMenu; visible: false; }
                PropertyChanges { target: screenBarcodeReader; visible: false; }
                PropertyChanges { target: screenBarcodeWriter; visible: false; }
                PropertyChanges { target: screenBarcodeHistory; visible: true; }
                PropertyChanges { target: screenSettings; visible: false; }
                PropertyChanges { target: screenAbout; visible: false; }
                PropertyChanges { target: screenAboutFormats; visible: false; }
                PropertyChanges { target: screenAboutPermissions; visible: false; }
            },

            State {
                name: "ScreenSettings"
                PropertyChanges { target: appHeader; headerTitle: qsTr("Settings"); }
                PropertyChanges { target: screenTutorial; visible: false; }
                PropertyChanges { target: screenMainMenu; visible: false; }
                PropertyChanges { target: screenBarcodeReader; visible: false; }
                PropertyChanges { target: screenBarcodeWriter; visible: false; }
                PropertyChanges { target: screenBarcodeHistory; visible: false; }
                PropertyChanges { target: screenSettings; visible: true; }
                PropertyChanges { target: screenAbout; visible: false; }
                PropertyChanges { target: screenAboutFormats; visible: false; }
                PropertyChanges { target: screenAboutPermissions; visible: false; }
            },
            State {
                name: "ScreenAbout"
                PropertyChanges { target: appHeader; headerTitle: qsTr("About"); }
                PropertyChanges { target: screenTutorial; visible: false; }
                PropertyChanges { target: screenMainMenu; visible: false; }
                PropertyChanges { target: screenBarcodeReader; visible: false; }
                PropertyChanges { target: screenBarcodeWriter; visible: false; }
                PropertyChanges { target: screenBarcodeHistory; visible: false; }
                PropertyChanges { target: screenSettings; visible: false; }
                PropertyChanges { target: screenAbout; visible: true; }
                PropertyChanges { target: screenAboutFormats; visible: false; }
                PropertyChanges { target: screenAboutPermissions; visible: false; }
            },
            State {
                name: "ScreenAboutFormats"
                PropertyChanges { target: appHeader; headerTitle: qsTr("About formats"); }
                PropertyChanges { target: screenTutorial; visible: false; }
                PropertyChanges { target: screenMainMenu; visible: false; }
                PropertyChanges { target: screenBarcodeReader; visible: false; }
                PropertyChanges { target: screenBarcodeWriter; visible: false; }
                PropertyChanges { target: screenBarcodeHistory; visible: false; }
                PropertyChanges { target: screenSettings; visible: false; }
                PropertyChanges { target: screenAbout; visible: false; }
                PropertyChanges { target: screenAboutFormats; visible: true; }
                PropertyChanges { target: screenAboutPermissions; visible: false; }
            },
            State {
                name: "ScreenAboutPermissions"
                PropertyChanges { target: appHeader; headerTitle: qsTr("About permissions"); }
                PropertyChanges { target: screenTutorial; visible: false; }
                PropertyChanges { target: screenMainMenu; visible: false; }
                PropertyChanges { target: screenBarcodeReader; visible: false; }
                PropertyChanges { target: screenBarcodeWriter; visible: false; }
                PropertyChanges { target: screenBarcodeHistory; visible: false; }
                PropertyChanges { target: screenSettings; visible: false; }
                PropertyChanges { target: screenAbout; visible: false; }
                PropertyChanges { target: screenAboutFormats; visible: false; }
                PropertyChanges { target: screenAboutPermissions; visible: true; }
            }
        ]
    }

    ////////////////

    Rectangle { // navbar area
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: screenPaddingNavbar

        visible: (appContent.state !== "ScreenBarcodeReader")
        color: {
            if (appContent.state === "ScreenTutorial") return Theme.colorHeader
            return Theme.colorBackground
        }
    }

    ////////////////
}
