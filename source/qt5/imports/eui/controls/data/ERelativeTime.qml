import EUI 1.0
import EUI.Private 1.0
import QtQuick 2.15

EText {
    id: control

    property int absoluteDays: 7
    property var timestamp: null
    property var referenceTime: null
    property string format: "yyyy-MM-dd hh:mm"

    function display(value, now) {
        if (value === null || value === undefined || value === "" || !isFinite(now))
            return ""
        const date = new Date(value)
        if (!isFinite(date.getTime()))
            return ""
        const delta = date.getTime() - now
        const seconds = Math.abs(delta) / 1000
        if (absoluteDays > 0 && seconds >= absoluteDays * 86400)
            return Qt.formatDateTime(date, format)
        if (seconds < 60)
            return ELocale.texts.TimeNow
        const size = seconds < 3600 ? 60 : seconds < 86400 ? 3600 : 86400
        const count = Math.floor(seconds / size)
        const unit = size === 60 ? ELocale.texts.TimeMinutes
            : size === 3600 ? ELocale.texts.TimeHours : ELocale.texts.TimeDays
        return (delta < 0 ? ELocale.texts.TimeBefore : ELocale.texts.TimeAfter).arg(unit.arg(count))
    }

    text: display(timestamp, referenceTime !== null ? new Date(referenceTime).getTime()
        : visible && timestamp !== null ? RelativeClock.now : Date.now())
}
