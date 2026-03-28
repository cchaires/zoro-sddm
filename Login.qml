/*
 * Zoro SDDM Theme - Login Component
 * Extends SessionManagementScreen from org.kde.breeze.components
 * Provides Zoro-styled username/password fields and login button
 */

import org.kde.breeze.components

import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15 as QQC2

import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.plasma.extras 2.0 as PlasmaExtras
import org.kde.kirigami 2.20 as Kirigami

import Qt5Compat.GraphicalEffects

SessionManagementScreen {
    id: root

    // Required by Main.qml to wire up VirtualKeyboardLoader
    property Item mainPasswordBox: passwordBox

    property bool showUsernamePrompt: !showUserList
    property string lastUserName
    property bool loginScreenUiVisible: false
    property bool softwareRendering: false

    property real fontSize: parseInt(config.fontSize) + 1

    // The y boundary that must stay visible when virtual keyboard is shown
    property int visibleBoundary: mapFromItem(loginButton, 0, 0).y
    onHeightChanged: visibleBoundary = mapFromItem(loginButton, 0, 0).y
                                       + loginButton.height
                                       + Kirigami.Units.smallSpacing

    // Signal consumed by Main.qml onLoginRequest handler
    signal loginRequest(string username, string password)

    onShowUsernamePromptChanged: {
        if (!showUsernamePrompt) lastUserName = ""
    }

    onUserSelected: {
        passwordBox.clear()
        focusFirstVisibleFormControl()
    }

    QQC2.StackView.onActivating: Qt.callLater(focusFirstVisibleFormControl)

    function focusFirstVisibleFormControl() {
        const next = userNameInput.visible ? userNameInput
                   : (passwordBox.visible ? passwordBox : loginButton)
        next.forceActiveFocus(Qt.TabFocusReason)
    }

    function startLogin() {
        const username = showUsernamePrompt ? userNameInput.text : userList.selectedUser
        const password = passwordBox.text
        loginButton.forceActiveFocus()
        loginRequest(username, password)
    }

    // -----------------------------------------------------------------------
    // Form fields — these are default children, placed in SessionManagementScreen's innerLayout
    // -----------------------------------------------------------------------

    // Username field (only visible when showUsernamePrompt is true)
    PlasmaComponents3.TextField {
        id: userNameInput
        Layout.fillWidth: true
        font.pointSize: root.fontSize

        text: lastUserName
        visible: root.showUsernamePrompt
        focus: root.showUsernamePrompt && !lastUserName

        placeholderText: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Username")
        color: "#E8F5E8"
        placeholderTextColor: "#1A5C1A"

        background: Rectangle {
            color: "#0A1A0A"
            radius: 5
            border.color: userNameInput.activeFocus ? "#28B61B" : "#1A5C1A"
            border.width: userNameInput.activeFocus ? 2 : 1
            opacity: 0.92
        }

        onAccepted: {
            if (root.loginScreenUiVisible) passwordBox.forceActiveFocus()
        }
    }

    // Password row: field + login button
    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        PlasmaExtras.PasswordField {
            id: passwordBox
            Layout.fillWidth: true
            font.pointSize: root.fontSize

            placeholderText: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Password")
            focus: !root.showUsernamePrompt || lastUserName

            // Disable the reveal-password action icon (Breeze icons not loaded in SDDM)
            rightActions: []

            color: "#E8F5E8"
            placeholderTextColor: "#1A5C1A"

            visible: root.showUsernamePrompt || (userList.currentItem && userList.currentItem.needsPassword)

            background: Rectangle {
                color: "#0A1A0A"
                radius: 5
                border.color: passwordBox.activeFocus ? "#28B61B" : "#1A5C1A"
                border.width: passwordBox.activeFocus ? 2 : 1
                opacity: 0.92
            }

            // Green glow when focused (skip in software rendering)
            layer.enabled: passwordBox.activeFocus && !root.softwareRendering
            layer.effect: DropShadow {
                radius: 10
                samples: 21
                color: "#28B61B"
                spread: 0.1
                transparentBorder: true
            }

            onAccepted: {
                if (root.loginScreenUiVisible) root.startLogin()
            }

            Keys.onEscapePressed: mainStack.currentItem.forceActiveFocus()
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Left && !text) {
                    userList.decrementCurrentIndex()
                    event.accepted = true
                }
                if (event.key === Qt.Key_Right && !text) {
                    userList.incrementCurrentIndex()
                    event.accepted = true
                }
            }

            Connections {
                target: sddm
                function onLoginFailed() {
                    passwordBox.selectAll()
                    passwordBox.forceActiveFocus()
                }
            }
        }

        // Circular green login button
        PlasmaComponents3.Button {
            id: loginButton
            Accessible.name: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Log in")
            Layout.preferredHeight: passwordBox.implicitHeight
            Layout.preferredWidth: Layout.preferredHeight

            icon.name: root.LayoutMirroring.enabled ? "go-previous" : "go-next"

            background: Rectangle {
                color: loginButton.pressed  ? "#1A7A14"
                     : loginButton.hovered  ? "#3DDC35"
                                            : "#28B61B"
                radius: width / 2
                Behavior on color { ColorAnimation { duration: 120 } }

                layer.enabled: !root.softwareRendering
                layer.effect: DropShadow {
                    radius: 8
                    samples: 17
                    color: "#28B61B"
                    spread: 0.2
                    transparentBorder: true
                }
            }

            contentItem: Kirigami.Icon {
                source: loginButton.icon.name
                color: "#070F07"
            }

            onClicked: root.startLogin()
            Keys.onEnterPressed: clicked()
            Keys.onReturnPressed: clicked()
        }
    }
}
