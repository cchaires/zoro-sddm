/*
 * Zoro SDDM Theme - Clock Component
 * Custom clock with kanji weekday and green Zoro color palette
 */

import QtQuick 2.15
import QtQuick.Layouts 1.15

ColumnLayout {
    id: root

    spacing: 2

    // Update every second using a plain Timer + Date
    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            timeLabel.text = Qt.formatTime(new Date(), "hh:mm")
            dateLabel.text = Qt.formatDate(new Date(), "dddd, MMMM d")
            kanjiLabel.text = kanjiWeekday()
        }
    }

    function kanjiWeekday() {
        const days = ["日", "月", "火", "水", "木", "金", "土"]
        return days[new Date().getDay()]
    }

    // Kanji day of week (top-right, gold accent)
    Text {
        id: kanjiLabel
        text: {
            const days = ["日", "月", "火", "水", "木", "金", "土"]
            return days[new Date().getDay()]
        }
        font.pointSize: 20
        font.family: "Noto Serif CJK JP, Noto Serif JP, serif"
        color: "#C9A84C"
        opacity: 0.85
        style: Text.Normal
        renderType: Text.CurveRendering
        Layout.alignment: Qt.AlignRight
    }

    // Time: large green HH:mm
    Text {
        id: timeLabel
        text: Qt.formatTime(new Date(), "hh:mm")
        font.pointSize: 52
        font.bold: true
        font.letterSpacing: -1
        color: "#28B61B"
        style: Text.Normal
        renderType: Text.CurveRendering
        Layout.alignment: Qt.AlignRight

    }

    // Date: smaller neon green
    Text {
        id: dateLabel
        text: Qt.formatDate(new Date(), "dddd, MMMM d")
        font.pointSize: 12
        color: "#3DDC35"
        opacity: 0.80
        renderType: Text.CurveRendering
        Layout.alignment: Qt.AlignRight
    }
}
