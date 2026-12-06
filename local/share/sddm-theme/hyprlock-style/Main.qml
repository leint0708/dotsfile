import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: themeBg0

    readonly property color themeBg0H:   config.bg0_h   || "#1d2021"
    readonly property color themeBg0:    config.bg0     || "#282828"
    readonly property color themeBg1:    config.bg1     || "#3c3836"
    readonly property color themeBg2:    config.bg2     || "#504945"
    readonly property color themeFg0:    config.fg0     || "#fbf1c7"
    readonly property color themeFg1:    config.fg1     || "#ebdbb2"
    readonly property color themeGray:   config.gray    || "#928374"
    readonly property color themeRed:    config.red     || "#fb4934"
    readonly property color themeAccent: config.accent  || "#fe8019"
    readonly property color themeAccent2:config.accent2 || "#fabd2f"
    readonly property string mainFont:   config.font     || "GeistMono Nerd Font"
    readonly property string iconFont:   config.iconFont || "GeistMono Nerd Font Propo"

    property bool loginFailed: false
    property string errorText: ""
    property date currentTime: new Date()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = new Date()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.loginFailed = true
            root.errorText = "Authentication failed"
            passwordField.text = ""
            passwordField.forceActiveFocus()
            failResetTimer.restart()
        }
        function onLoginSucceeded() {
            root.loginFailed = false
            root.errorText = ""
        }
    }

    Timer {
        id: failResetTimer
        interval: 3000
        onTriggered: {
            root.loginFailed = false
            root.errorText = ""
        }
    }

    function doLogin() {
        const user = userField.text.trim()
        if (!user) {
            userField.forceActiveFocus()
            return
        }
        root.loginFailed = false
        root.errorText = ""
        sddm.login(user, passwordField.text, sessionBox.currentIndex)
    }

    // ==========================================================
    // BACKGROUND (Current themed wallpaper + subtle blur & dim)
    // ==========================================================
    Image {
        id: bgImage
        anchors.fill: parent
        source: config.background || "background.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }

    MultiEffect {
        anchors.fill: bgImage
        source: bgImage
        blurEnabled: true
        blur: 0.35
        blurMax: 32
        autoPaddingEnabled: false
    }

    Rectangle {
        anchors.fill: parent
        color: "#59000000"
    }

    // ==========================================================
    // TOP LEFT — Session Changer Box (sharp square)
    // ==========================================================
    ComboBox {
        id: sessionBox
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.topMargin: 24
        anchors.leftMargin: 24
        width: 240
        height: 40
        model: sessionModel
        textRole: "name"
        currentIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
        hoverEnabled: true

        background: Rectangle {
            color: root.themeBg0H
            radius: 0
            border.width: 2
            border.color: (sessionBox.popup.visible || sessionBox.hovered || sessionBox.activeFocus)
                          ? root.themeAccent : root.themeBg2
        }

        contentItem: RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 28
            spacing: 8

            Text {
                text: ""
                color: root.themeAccent
                font.family: root.iconFont
                font.pixelSize: 15
                verticalAlignment: Text.AlignVCenter
            }

            Text {
                Layout.fillWidth: true
                text: sessionBox.displayText
                color: root.themeFg0
                font.family: root.mainFont
                font.pixelSize: 13
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
        }

        indicator: Text {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: sessionBox.popup.visible ? "" : ""
            color: root.themeGray
            font.family: root.iconFont
            font.pixelSize: 14
        }

        delegate: ItemDelegate {
            width: sessionBox.width - 4
            height: 36
            highlighted: sessionBox.highlightedIndex === index
            hoverEnabled: true

            contentItem: Text {
                text: model.name
                color: highlighted ? root.themeAccent2 : (sessionBox.currentIndex === index ? root.themeAccent : root.themeFg1)
                font.family: root.mainFont
                font.pixelSize: 13
                font.bold: sessionBox.currentIndex === index
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
                leftPadding: 10
            }

            background: Rectangle {
                color: highlighted ? root.themeBg1 : root.themeBg0H
                radius: 0
            }
        }

        popup: Popup {
            y: sessionBox.height + 4
            width: sessionBox.width
            implicitHeight: contentItem.implicitHeight + 4
            padding: 2

            background: Rectangle {
                color: root.themeBg0H
                radius: 0
                border.width: 2
                border.color: root.themeAccent
            }

            contentItem: ListView {
                clip: true
                implicitHeight: contentHeight
                model: sessionBox.popup.visible ? sessionBox.delegateModel : null
                currentIndex: sessionBox.highlightedIndex
                ScrollIndicator.vertical: ScrollIndicator {}
            }
        }
    }

    // ==========================================================
    // CENTERED BLOCK (Matches Hyprlock order & center alignment)
    // ==========================================================
    Column {
        id: centerBlock
        anchors.centerIn: parent
        width: 340
        spacing: 0

        // 1. Circular User Avatar (120x120 with 2px accent border)
        Item {
            width: 124
            height: 124
            anchors.horizontalCenter: parent.horizontalCenter

            Image {
                id: avatarImg
                anchors.centerIn: parent
                width: 120
                height: 120
                source: config.avatar || "avatar.png"
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
                visible: false
            }

            Item {
                id: avatarMask
                anchors.centerIn: parent
                width: 120
                height: 120
                layer.enabled: true
                visible: false

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "black"
                }
            }

            MultiEffect {
                anchors.centerIn: parent
                width: 120
                height: 120
                source: avatarImg
                maskEnabled: true
                maskSource: avatarMask
            }

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: "transparent"
                border.width: 2
                border.color: root.themeAccent
            }
        }

        Item { width: 1; height: 14 }

        // 2. Username
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: userField.text || userModel.lastUser || "user"
            color: root.themeFg0
            font.family: root.mainFont
            font.pixelSize: 22
            font.bold: true
        }

        Item { width: 1; height: 10 }

        // 3. Time (HH:MM:SS)
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatTime(root.currentTime, "HH:mm:ss")
            color: root.themeFg0
            font.family: root.mainFont
            font.pixelSize: 64
            font.bold: true
        }

        Item { width: 1; height: 2 }

        // 4. Date (day_of_week, DD MM YYYY)
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDate(root.currentTime, "dddd, dd MM yyyy")
            color: root.themeFg1
            font.family: root.mainFont
            font.pixelSize: 16
        }

        Item { width: 1; height: 28 }

        // 5. Username Box (300x42 sharp square)
        Rectangle {
            width: 300
            height: 42
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.themeBg0H
            radius: 0
            border.width: 2
            border.color: userField.activeFocus ? root.themeAccent : root.themeBg2

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: ""
                color: userField.activeFocus ? root.themeAccent : root.themeGray
                font.family: root.iconFont
                font.pixelSize: 15
            }

            TextInput {
                id: userField
                anchors.fill: parent
                anchors.leftMargin: 36
                anchors.rightMargin: 36
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                text: userModel.lastUser || ""
                color: root.themeFg1
                selectionColor: root.themeAccent
                selectedTextColor: root.themeBg0H
                font.family: root.mainFont
                font.pixelSize: 14
                clip: true
                KeyNavigation.tab: passwordField
                Keys.onReturnPressed: passwordField.forceActiveFocus()
                Keys.onEnterPressed: passwordField.forceActiveFocus()
            }

            Text {
                anchors.centerIn: parent
                visible: userField.text.length === 0 && !userField.activeFocus
                text: "Username"
                color: root.themeGray
                font.family: root.mainFont
                font.pixelSize: 14
                font.italic: true
            }
        }

        Item { width: 1; height: 14 }

        // 6. Password Box (300x42 sharp square)
        Rectangle {
            width: 300
            height: 42
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.themeBg0H
            radius: 0
            border.width: 2
            border.color: root.loginFailed
                          ? root.themeRed
                          : (passwordField.activeFocus ? root.themeAccent : root.themeBg2)

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: "  "
                color: root.loginFailed
                       ? root.themeRed
                       : (passwordField.activeFocus ? root.themeAccent : root.themeGray)
                font.family: root.iconFont
                font.pixelSize: 15
            }

            TextInput {
                id: passwordField
                anchors.fill: parent
                anchors.leftMargin: 36
                anchors.rightMargin: 36
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: root.themeFg0
                selectionColor: root.themeAccent
                selectedTextColor: root.themeBg0H
                font.family: root.mainFont
                font.pixelSize: 14
                clip: true
                focus: true
                KeyNavigation.backtab: userField
                Keys.onReturnPressed: root.doLogin()
                Keys.onEnterPressed: root.doLogin()
            }

            Text {
                anchors.centerIn: parent
                visible: passwordField.text.length === 0
                text: "Password ..."
                color: root.themeGray
                font.family: root.mainFont
                font.pixelSize: 14
                font.italic: true
            }
        }

        Item { width: 1; height: 12 }

        // Login error feedback (centered, hidden when empty)
        Text {
            width: parent.width
            height: 20
            horizontalAlignment: Text.AlignHCenter
            text: root.errorText
            color: root.themeRed
            font.family: root.mainFont
            font.pixelSize: 13
            font.italic: true
        }
    }

    // ==========================================================
    // BOTTOM RIGHT — Power Buttons (matching Hyprlock)
    // ==========================================================
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 28
        anchors.bottomMargin: 24
        spacing: 22

        // Suspend
        Text {
            visible: sddm.canSuspend
            text: "  "
            color: suspendMouse.containsMouse ? root.themeAccent : root.themeFg0
            font.family: root.iconFont
            font.pixelSize: 20

            MouseArea {
                id: suspendMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.suspend()
            }
        }

        // Reboot
        Text {
            visible: sddm.canReboot
            text: "  "
            color: rebootMouse.containsMouse ? root.themeAccent : root.themeFg0
            font.family: root.iconFont
            font.pixelSize: 20

            MouseArea {
                id: rebootMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.reboot()
            }
        }

        // Poweroff
        Text {
            visible: sddm.canPowerOff
            text: "  "
            color: powerMouse.containsMouse ? root.themeRed : root.themeFg0
            font.family: root.iconFont
            font.pixelSize: 20

            MouseArea {
                id: powerMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.powerOff()
            }
        }
    }

    Component.onCompleted: {
        passwordField.forceActiveFocus()
    }
}
