/*
 * Zoro SDDM Theme - Main Screen
 * Roronoa Zoro (One Piece) themed login screen for KDE Plasma 6 / Fedora 43
 *
 * Color palette:
 *   #28B61B  — Zoro green (hair)
 *   #070F07  — near-black background
 *   #0D2B0D  — dark panel background
 *   #C9A84C  — gold (sword tsuba)
 *   #E8F5E8  — off-white text
 *   #3DDC35  — neon green highlight
 */

import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15 as QQC2

import Qt5Compat.GraphicalEffects

import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.plasma.plasma5support 2.0 as P5Support
import org.kde.kirigami 2.20 as Kirigami

import org.kde.breeze.components

import "components"

Item {
    id: root

    // Software rendering: use outlines instead of shadows/glow
    readonly property bool softwareRendering: GraphicsInfo.api === GraphicsInfo.Software

    Kirigami.Theme.colorSet: Kirigami.Theme.Complementary
    Kirigami.Theme.inherit: false

    width: 1600
    height: 900

    property string notificationMessage

    LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    // -----------------------------------------------------------------------
    // CapsLock detection via P5Support DataSource
    // -----------------------------------------------------------------------
    P5Support.DataSource {
        id: keystateSource
        engine: "keystate"
        connectedSources: "Caps Lock"
    }

    // -----------------------------------------------------------------------
    // LAYER 1: Background (multi-monitor aware)
    // -----------------------------------------------------------------------
    Repeater {
        model: screenModel
        Background {
            x: geometry.x
            y: geometry.y
            width: geometry.width
            height: geometry.height
            sceneBackgroundType: config.type
            sceneBackgroundColor: config.color
            sceneBackgroundImage: config.background
        }
    }

    // -----------------------------------------------------------------------
    // LAYER 2: Dark green overlay to darken background image
    // -----------------------------------------------------------------------
    Rectangle {
        id: darkOverlay
        anchors.fill: parent
        color: Qt.rgba(7/255, 15/255, 7/255, 0.72)
        z: 1
    }

    // -----------------------------------------------------------------------
    // Wrong password shake animation
    // -----------------------------------------------------------------------
    RejectPasswordAnimation {
        id: rejectPasswordAnimation
        target: loginCard
    }

    // -----------------------------------------------------------------------
    // LAYER 3: Login card — glowing dark panel behind the form
    // -----------------------------------------------------------------------
    Rectangle {
        id: loginCard
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -20   // slight upward offset from center

        width:  Kirigami.Units.gridUnit * 22    // ~352px at default DPI
        height: Kirigami.Units.gridUnit * 28    // ~448px

        color: Qt.rgba(0x0D/255, 0x2B/255, 0x0D/255, 0.38)
        radius: 14

        border.color: "#28B61B"
        border.width: softwareRendering ? 2 : 1

        z: 2

        layer.enabled: !softwareRendering
        layer.effect: DropShadow {
            radius: 24
            samples: 49
            color: "#28B61B"
            spread: 0.08
            transparentBorder: true
        }
    }

    // -----------------------------------------------------------------------
    // LAYER 4: Decorative katana SVGs flanking the login card
    // -----------------------------------------------------------------------

    // Dark strip behind left katana so contrasta con cualquier fondo
    Rectangle {
        anchors {
            right: loginCard.left
            rightMargin: -50
            verticalCenter: loginCard.verticalCenter
            verticalCenterOffset: 30
        }
        width: 500
        height: 56
        color: Qt.rgba(0, 0, 0, 0.35)
        radius: 6
        z: 2
    }

    Image {
        id: katanaLeft
        source: "assets/katana_left.svg"
        anchors {
            right: loginCard.left
            rightMargin: -50          // mayor overlap para que entre al card
            verticalCenter: loginCard.verticalCenter
            verticalCenterOffset: 30
        }
        width: 490
        height: 52
        fillMode: Image.PreserveAspectFit
        opacity: 0.92
        smooth: true
        z: 3

        layer.enabled: !softwareRendering
        layer.effect: DropShadow {
            radius: 22
            samples: 45
            color: "#28B61B"
            spread: 0.35
            transparentBorder: true
        }
    }

    // Dark strip behind right katana
    Rectangle {
        anchors {
            left: loginCard.right
            leftMargin: -50
            verticalCenter: loginCard.verticalCenter
            verticalCenterOffset: 30
        }
        width: 500
        height: 56
        color: Qt.rgba(0, 0, 0, 0.35)
        radius: 6
        z: 2
    }

    Image {
        id: katanaRight
        source: "assets/katana_right.svg"
        anchors {
            left: loginCard.right
            leftMargin: -50
            verticalCenter: loginCard.verticalCenter
            verticalCenterOffset: 30
        }
        width: 490
        height: 52
        fillMode: Image.PreserveAspectFit
        opacity: 0.92
        smooth: true
        z: 3

        layer.enabled: !softwareRendering
        layer.effect: DropShadow {
            radius: 22
            samples: 45
            color: "#28B61B"
            spread: 0.35
            transparentBorder: true
        }
    }

    // -----------------------------------------------------------------------
    // LAYER 5: Zoro logo (三刀流) above the login card
    // -----------------------------------------------------------------------
    Image {
        id: zoroLogo
        source: "assets/zoro_logo.svg"
        anchors {
            horizontalCenter: loginCard.horizontalCenter
            bottom: loginCard.top
            bottomMargin: Kirigami.Units.gridUnit * 0.8
        }
        width: 300
        height: 88
        fillMode: Image.PreserveAspectFit
        smooth: true
        z: 3
    }

    // -----------------------------------------------------------------------
    // LAYER 6: Main interactive area (MouseArea with login stack)
    // -----------------------------------------------------------------------
    MouseArea {
        id: loginScreenRoot
        anchors.fill: parent
        z: 4

        property bool uiVisible: true
        property bool blockUI: mainStack.depth > 1
            || userListComponent.mainPasswordBox.text.length > 0
            || inputPanel.keyboardActive
            || config.type !== "image"

        hoverEnabled: true
        drag.filterChildren: true

        onPressed:         uiVisible = true
        onPositionChanged: uiVisible = true

        onUiVisibleChanged: {
            if (blockUI) {
                fadeoutTimer.running = false
            } else if (uiVisible) {
                fadeoutTimer.restart()
            }
        }
        onBlockUIChanged: {
            if (blockUI) {
                fadeoutTimer.running = false
                uiVisible = true
            } else {
                fadeoutTimer.restart()
            }
        }
        Keys.onPressed: event => {
            uiVisible = true
            event.accepted = false
        }

        // Auto-hide UI after 60 seconds of inactivity
        Timer {
            id: fadeoutTimer
            running: true
            interval: 60000
            onTriggered: {
                if (!loginScreenRoot.blockUI) {
                    userListComponent.mainPasswordBox.showPassword = false
                    loginScreenRoot.uiVisible = false
                }
            }
        }

        // -------------------------------------------------------------------
        // Login StackView
        // -------------------------------------------------------------------
        QQC2.StackView {
            id: mainStack
            anchors.fill: parent

            focus: true

            // Workaround for SDDM focus bug (fixed in 0.14 but belt-and-suspenders)
            Timer {
                running: true
                repeat: false
                interval: 200
                onTriggered: mainStack.forceActiveFocus()
            }

            initialItem: Login {
                id: userListComponent

                softwareRendering: root.softwareRendering

                userListModel: userModel
                userListCurrentIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
                lastUserName: userModel.lastUser

                loginScreenUiVisible: loginScreenRoot.uiVisible

                showUserList: {
                    if (!userListModel.hasOwnProperty("count")
                        || !userListModel.hasOwnProperty("disableAvatarsThreshold"))
                        return false
                    if (userListModel.count === 0) return false
                    if (userListModel.hasOwnProperty("containsAllUsers")
                        && !userListModel.containsAllUsers) return false
                    return userListModel.count <= userListModel.disableAvatarsThreshold
                }

                notificationMessage: {
                    const parts = []
                    if (keystateSource.data["Caps Lock"] && keystateSource.data["Caps Lock"]["Locked"]) {
                        parts.push(i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Caps Lock is on"))
                    }
                    if (root.notificationMessage) {
                        parts.push(root.notificationMessage)
                    }
                    return parts.join(" • ")
                }

                // Action buttons moved to Main.qml for precise positioning
                actionItemsVisible: false
                actionItems: []

                onLoginRequest: {
                    root.notificationMessage = ""
                    sddm.login(username, password, sessionButton.currentIndex)
                }
            }

            // Stack transitions
            readonly property real zoomFactor: 1.4
            popEnter: Transition {
                ScaleAnimator   { from: mainStack.zoomFactor; to: 1;    duration: Kirigami.Units.veryLongDuration; easing.type: Easing.OutCubic }
                OpacityAnimator { from: 0; to: 1;                        duration: Kirigami.Units.veryLongDuration; easing.type: Easing.OutCubic }
            }
            popExit: Transition {
                ScaleAnimator   { from: 1; to: 1/mainStack.zoomFactor;  duration: Kirigami.Units.veryLongDuration; easing.type: Easing.OutCubic }
                OpacityAnimator { from: 1; to: 0;                        duration: Kirigami.Units.veryLongDuration; easing.type: Easing.OutCubic }
            }
            pushEnter: Transition {
                ScaleAnimator   { from: 1/mainStack.zoomFactor; to: 1;  duration: Kirigami.Units.veryLongDuration; easing.type: Easing.OutCubic }
                OpacityAnimator { from: 0; to: 1;                        duration: Kirigami.Units.veryLongDuration; easing.type: Easing.OutCubic }
            }
            pushExit: Transition {
                ScaleAnimator   { from: 1; to: mainStack.zoomFactor;    duration: Kirigami.Units.veryLongDuration; easing.type: Easing.OutCubic }
                OpacityAnimator { from: 1; to: 0;                        duration: Kirigami.Units.veryLongDuration; easing.type: Easing.OutCubic }
            }

            Behavior on opacity {
                OpacityAnimator { duration: Kirigami.Units.longDuration }
            }
        }

        // -------------------------------------------------------------------
        // Virtual keyboard
        // -------------------------------------------------------------------
        VirtualKeyboardLoader {
            id: inputPanel
            z: 1
            screenRoot: root
            mainStack: mainStack
            mainBlock: userListComponent
            passwordField: userListComponent.mainPasswordBox
        }

        // -------------------------------------------------------------------
        // "Other user" prompt (pushed onto stack when clicking "Other…")
        // -------------------------------------------------------------------
        Component {
            id: userPromptComponent
            Login {
                showUsernamePrompt: true
                notificationMessage: root.notificationMessage
                loginScreenUiVisible: loginScreenRoot.uiVisible
                softwareRendering: root.softwareRendering
                fontSize: parseInt(config.fontSize) + 1

                userListModel: ListModel {
                    ListElement { name: ""; icon: "" }
                    Component.onCompleted: {
                        setProperty(0, "name", i18nd("plasma_lookandfeel_org.kde.lookandfeel",
                                                      "Type in Username and Password"))
                        setProperty(0, "icon", Qt.resolvedUrl("faces/.face.icon"))
                    }
                }

                onLoginRequest: {
                    root.notificationMessage = ""
                    sddm.login(username, password, sessionButton.currentIndex)
                }

                // Action buttons moved to Main.qml for precise positioning
                actionItemsVisible: false
                actionItems: []
            }
        }

        // -------------------------------------------------------------------
        // Footer row: keyboard layout, session selector, battery
        // -------------------------------------------------------------------
        RowLayout {
            id: footer
            anchors {
                bottom: parent.bottom
                left: parent.left
                right: parent.right
                margins: Kirigami.Units.smallSpacing
            }
            spacing: Kirigami.Units.smallSpacing

            Behavior on opacity {
                OpacityAnimator { duration: Kirigami.Units.longDuration }
            }

            // Virtual keyboard toggle (hidden by default; shown when available)
            PlasmaComponents3.ToolButton {
                id: virtualKeyboardButton
                text: i18ndc("plasma_lookandfeel_org.kde.lookandfeel",
                             "Button to show/hide virtual keyboard", "Virtual Keyboard")
                font.pointSize: config.fontSize
                icon.name: inputPanel.keyboardActive
                    ? "input-keyboard-virtual-on"
                    : "input-keyboard-virtual-off"
                onClicked: {
                    userListComponent.mainPasswordBox.forceActiveFocus()
                    inputPanel.showHide()
                }
                visible: inputPanel.status === Loader.Ready
                Layout.fillHeight: true
            }

            KeyboardButton {
                id: keyboardButton
                font.pointSize: config.fontSize
                onKeyboardLayoutChanged: userListComponent.mainPasswordBox.forceActiveFocus()
                Layout.fillHeight: true
            }

            SessionButton {
                id: sessionButton
                font.pointSize: config.fontSize
                onSessionChanged: userListComponent.mainPasswordBox.forceActiveFocus()
                Layout.fillHeight: true
            }

            Item { Layout.fillWidth: true }

            Battery { fontSize: config.fontSize }
        }
    }

    // -----------------------------------------------------------------------
    // LAYER 6b: Action buttons — bottom-center, separados del card
    // -----------------------------------------------------------------------
    Row {
        id: actionButtonsRow
        anchors {
            horizontalCenter: parent.horizontalCenter
            bottom: parent.bottom
            bottomMargin: Kirigami.Units.gridUnit * 5
        }
        spacing: Kirigami.Units.gridUnit * 3
        z: 5
        visible: !inputPanel.keyboardActive

        // Sleep
        Column {
            spacing: Kirigami.Units.smallSpacing
            opacity: sddm.canSuspend ? 1.0 : 0.35

            Rectangle {
                width: 52; height: 52
                radius: 26
                color: suspendMouse.containsMouse ? Qt.rgba(0x28/255, 0xB6/255, 0x1B/255, 0.18)
                                                  : Qt.rgba(0x28/255, 0xB6/255, 0x1B/255, 0.08)
                border.color: "#28B61B"
                border.width: 1
                anchors.horizontalCenter: parent.horizontalCenter

                Behavior on color { ColorAnimation { duration: 150 } }

                Image {
                    anchors.centerIn: parent
                    source: "assets/suspend.svg"
                    width: 28; height: 28
                    smooth: true
                }

                MouseArea {
                    id: suspendMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: sddm.canSuspend
                    onClicked: sddm.suspend()
                    cursorShape: Qt.PointingHandCursor
                }
            }

            Text {
                text: i18ndc("plasma_lookandfeel_org.kde.lookandfeel", "Suspend to RAM", "Sleep")
                color: "#E8F5E8"
                font.pointSize: 9
                anchors.horizontalCenter: parent.horizontalCenter
                opacity: 0.75
            }
        }

        // Restart
        Column {
            spacing: Kirigami.Units.smallSpacing
            opacity: sddm.canReboot ? 1.0 : 0.35

            Rectangle {
                width: 52; height: 52
                radius: 26
                color: restartMouse.containsMouse ? Qt.rgba(0x28/255, 0xB6/255, 0x1B/255, 0.18)
                                                  : Qt.rgba(0x28/255, 0xB6/255, 0x1B/255, 0.08)
                border.color: "#28B61B"
                border.width: 1
                anchors.horizontalCenter: parent.horizontalCenter

                Behavior on color { ColorAnimation { duration: 150 } }

                Image {
                    anchors.centerIn: parent
                    source: "assets/restart.svg"
                    width: 28; height: 28
                    smooth: true
                }

                MouseArea {
                    id: restartMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: sddm.canReboot
                    onClicked: sddm.reboot()
                    cursorShape: Qt.PointingHandCursor
                }
            }

            Text {
                text: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Restart")
                color: "#E8F5E8"
                font.pointSize: 9
                anchors.horizontalCenter: parent.horizontalCenter
                opacity: 0.75
            }
        }

        // Shutdown
        Column {
            spacing: Kirigami.Units.smallSpacing
            opacity: sddm.canPowerOff ? 1.0 : 0.35

            Rectangle {
                width: 52; height: 52
                radius: 26
                color: shutdownMouse.containsMouse ? Qt.rgba(0xCC/255, 0x33/255, 0x33/255, 0.22)
                                                   : Qt.rgba(0x28/255, 0xB6/255, 0x1B/255, 0.08)
                border.color: shutdownMouse.containsMouse ? "#CC3333" : "#28B61B"
                border.width: 1
                anchors.horizontalCenter: parent.horizontalCenter

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on border.color { ColorAnimation { duration: 150 } }

                Image {
                    anchors.centerIn: parent
                    source: "assets/shutdown.svg"
                    width: 28; height: 28
                    smooth: true
                }

                MouseArea {
                    id: shutdownMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: sddm.canPowerOff
                    onClicked: sddm.powerOff()
                    cursorShape: Qt.PointingHandCursor
                }
            }

            Text {
                text: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Shut Down")
                color: "#E8F5E8"
                font.pointSize: 9
                anchors.horizontalCenter: parent.horizontalCenter
                opacity: 0.75
            }
        }
    }

    // -----------------------------------------------------------------------
    // LAYER 7: Custom clock (bottom-right, above footer)
    // -----------------------------------------------------------------------
    Clock {
        id: clock
        anchors {
            right: parent.right
            bottom: parent.bottom
            rightMargin: Kirigami.Units.gridUnit * 2
            bottomMargin: Kirigami.Units.gridUnit * 4
        }
        z: 5

        Behavior on opacity {
            OpacityAnimator { duration: Kirigami.Units.longDuration }
        }
    }

    // -----------------------------------------------------------------------
    // SDDM signal handlers
    // -----------------------------------------------------------------------
    Connections {
        target: sddm

        function onLoginFailed() {
            notificationMessage = i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Login Failed")
            footer.enabled = true
            mainStack.enabled = true
            userListComponent.userList.opacity = 1
            rejectPasswordAnimation.start()
        }

        function onLoginSucceeded() {
            mainStack.opacity = 0
            footer.opacity = 0
        }
    }

    // Auto-clear notification after 3 seconds
    onNotificationMessageChanged: {
        if (notificationMessage) notificationResetTimer.restart()
    }

    Timer {
        id: notificationResetTimer
        interval: 3000
        onTriggered: notificationMessage = ""
    }
}
