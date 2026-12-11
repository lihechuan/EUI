import EUI 1.0
import QtQuick 2.15
import QtTest 1.2

TestCase {
    id: testCase

    function init() {
        ELocale.language = "en"
    }

    function test_drillDown_data() {
        return [{tag: "month", mode: "month", nextMode: "date"},
            {tag: "year", mode: "year", nextMode: "month"}]
    }

    function test_calendarRangePage_data() {
        return [{tag: "two-months", crossYear: false, fixed: false},
            {tag: "cross-year", crossYear: true, fixed: false},
            {tag: "fixed", crossYear: false, fixed: true}]
    }

    function test_invalidDateRejected() {
        const calendar = createTemporaryObject(calendarComponent, testCase)
        verify(calendar !== null)
        verify(!calendar.dateAllowed(null))
        verify(!calendar.dateAllowed(undefined))
        verify(!calendar.dateAllowed(new Date(NaN)))
    }

    function test_gridClickSelectsDay() {
        const calendar = createTemporaryObject(calendarComponent, testCase)
        verify(calendar !== null)
        wait(30)
        mouseClick(calendar, 12 + 5.5 * (calendar.width - 24) / 7,
            92 + 2.5 * (calendar.height - 104) / 6)
        compare(calendar.value, "2024-02-16")
    }

    function test_outsideRangeRejected() {
        const calendar = createTemporaryObject(calendarComponent, testCase)
        verify(calendar !== null)
        verify(!calendar.dateAllowed(new Date(2024, 1, 3, 23, 59, 59)))
        verify(!calendar.dateAllowed(new Date(2024, 1, 25, 0, 0, 0)))
        verify(!calendar.selectDate(new Date(2024, 1, 25, 0, 0, 0)))
        compare(calendar.value, "2024-02-15")
    }

    function test_externalPeriodValue() {
        const panel = createTemporaryObject(periodPanelComponent, testCase, {type: "quarter"})
        panel.value = "2024-Q3"
        compare(panel.year, 2024)
        compare(panel.month, 6)
        panel.value = "2022-Q2"
        compare(panel.year, 2022)
        compare(panel.month, 3)
        panel.fixedView = true
        panel.value = "2025-Q4"
        compare(panel.year, 2022)
        compare(panel.month, 3)
    }

    function test_partialQuarterButton() {
        const panel = createTemporaryObject(periodPanelComponent, testCase, {
            type: "quarter", minDate: "2024-02-01", maxDate: "2024-03-31"
        })
        verify(panel.setView(new Date(2024, 0, 1)))
        verify(waitForRendering(panel))
        const button = findChild(panel, "datePickerPeriod")
        compare(button.text, "Q1")
        verify(button.enabled)
        mouseClick(button)
        compare(panel.value, "2024-Q1")
    }

    function test_lastDayIncludesTime() {
        const calendar = createTemporaryObject(calendarComponent, testCase)
        verify(calendar !== null)
        compare(calendar.validatedRange.length, 2)
        verify(calendar.dateAllowed(new Date(2024, 1, 24, 12, 30, 0)))
        verify(calendar.dateAllowed(new Date(2024, 1, 24, 23, 59, 59)))
        verify(calendar.selectDate(new Date(2024, 1, 24, 12, 30, 0)))
        compare(calendar.value, "2024-02-24")
    }

    function test_rangeTimesDoNotExcludeFirstDay() {
        const calendar = createTemporaryObject(calendarComponent, testCase, {
            range: [new Date(2024, 1, 4, 20, 0, 0), new Date(2024, 1, 24, 8, 0, 0)]
        })
        verify(calendar !== null)
        compare(calendar.validatedRange.length, 2)
        verify(calendar.dateAllowed(new Date(2024, 1, 4, 0, 0, 0)))
        verify(calendar.dateAllowed(new Date(2024, 1, 24, 23, 59, 59)))
        verify(calendar.selectDate(new Date(2024, 1, 4, 0, 0, 0)))
        compare(calendar.value, "2024-02-04")
    }

    function test_periodNavigation(data) {
        const panel = createTemporaryObject(periodPanelComponent, testCase, {
            type: data.type, minDate: data.minimum || "", maxDate: data.maximum || "",
            disabledDate: data.disabled || null
        })
        if (data.mode)
            panel.viewMode = data.mode
        verify(panel.setView(panel.parseDate(data.start)))
        panel.forceActiveFocus()
        keyClick(data.key)
        compare(EValueUtils.formatDate(panel.focusedDate), data.expected)
        keyClick(Qt.Key_Return)
        compare(panel.value, data.result)
        if (data.mode)
            compare(panel.viewMode, "date")
    }

    function test_calendarRangePage(data) {
        const calendar = createTemporaryObject(rangeCalendarComponent, testCase,
            {crossYear: data.crossYear, fixedView: data.fixed})
        compare(calendar.displayedMonths, 2)
        compare(calendar.value, "2024-02-15")
        compare(calendar.year, data.crossYear ? 2023 : 2024)
        compare(calendar.month, data.crossYear ? 11 : 0)
        if (!data.crossYear && !data.fixed) {
            calendar.value = "2024-02-05"
            calendar.focusCalendar()
            keyClick(Qt.Key_Right)
            keyClick(Qt.Key_Return)
            compare(calendar.value, "2024-02-06")
            compare(EValueUtils.formatDate(calendar.focusedDate), calendar.value)
        }
    }

    function test_drillDown(data) {
        const panel = createTemporaryObject(periodPanelComponent, testCase, {
            minDate: "2028-01-15", maxDate: "2028-01-31"
        })
        panel.viewMode = data.mode
        verify(panel.setView(new Date(2028, 0, 1)))
        verify(!panel.selectPeriod(new Date(2029, 0, 1)))
        compare(panel.viewMode, data.mode)
        verify(waitForRendering(panel))
        const button = findChild(panel, "datePickerPeriod")
        verify(button.enabled)
        mouseClick(button)
        compare(panel.viewMode, data.nextMode)
        compare(EValueUtils.formatDate(panel.focusedDate), "2028-01-15")
        panel.forceActiveFocus()
        if (data.mode === "year")
            keyClick(Qt.Key_Return)
        keyClick(Qt.Key_Return)
        compare(panel.value, "2028-01-15")
    }

    function test_periodFocusOutline() {
        const panel = createTemporaryObject(periodPanelComponent, testCase, {type: "quarter"})
        panel.value = "2024-Q1"
        panel.focusCalendar()
        verify(waitForRendering(panel))
        const first = findChild(panel, "datePickerPeriod")
        const second = Array.prototype.find.call(first.parent.children, function(item) { return item.text === "Q2" })
        verify(second)
        const firstOutline = findChild(first, "periodFocusOutline")
        const secondOutline = findChild(second, "periodFocusOutline")
        verify(firstOutline && secondOutline)
        compare(firstOutline.visible, true)
        compare(secondOutline.visible, false)
        keyClick(Qt.Key_Right)
        compare(first.Accessible.selected, true)
        compare(second.Accessible.selected, false)
        compare(firstOutline.visible, false)
        compare(secondOutline.visible, true)
        compare(panel.value, "2024-Q1")
        keyClick(Qt.Key_Return)
        compare(second.Accessible.selected, true)
    }

    function test_pickerPopupDelegates() {
        const date = createTemporaryObject(dateTimeComponent, testCase, {isRange: true})
        verify(date.panel !== null && date.endPanel !== null)
        compare(findChild(date.panel, "datePickerDay"), null)
        compare(findChild(date.endPanel, "datePickerDay"), null)
        date.open()
        tryCompare(date.popup, "opened", true)
        tryVerify(function() { return findChild(date.panel, "datePickerDay") !== null })
        tryVerify(function() { return findChild(date.endPanel, "datePickerDay") !== null })
        const cell = findChild(date.panel, "datePickerDay")
        date.close()
        tryCompare(date.popup, "visible", false)
        compare(findChild(date.panel, "datePickerDay"), cell)
        const time = createTemporaryObject(timeComponent, testCase)
        compare(findChild(time.popup.contentItem, "timePickerSpinstart0"), null)
        time.open()
        tryCompare(time.popup, "opened", true)
        tryVerify(function() { return findChild(time.popup.contentItem, "timePickerSpinstart0") !== null })
        time.close()
    }

    function test_periodNavigation_data() {
        return [
            {tag: "quarter-right", type: "quarter", start: "2024-01-01", key: Qt.Key_Right,
                expected: "2024-04-01", result: "2024-Q2"},
            {tag: "quarter-down", type: "quarter", start: "2024-01-01", key: Qt.Key_Down,
                expected: "2024-10-01", result: "2024-Q4"},
            {tag: "quarter-left-partial", type: "quarter", start: "2024-04-01", key: Qt.Key_Left,
                minimum: "2024-03-20", expected: "2024-03-20", result: "2024-Q1"},
            {tag: "quarter-skip", type: "quarter", start: "2024-03-31", key: Qt.Key_Right,
                disabled: function(date) { return date.getMonth() >= 3 && date.getMonth() < 6 },
                expected: "2024-07-01", result: "2024-Q3"},
            {tag: "quarter-limit", type: "quarter", start: "2024-03-31", key: Qt.Key_Right,
                maximum: "2024-03-31", expected: "2024-03-31", result: "2024-Q1"},
            {tag: "month-end", type: "month", start: "2024-01-31", key: Qt.Key_Right,
                expected: "2024-02-01", result: "2024-02"},
            {tag: "year-leap", type: "year", start: "2024-02-29", key: Qt.Key_Right,
                maximum: "2025-01-10", expected: "2025-01-01", result: "2025"},
            {tag: "month-drill-down", type: "date", mode: "month", start: "2024-01-31", key: Qt.Key_Right,
                minimum: "2024-02-15", expected: "2024-02-15", result: ""}
        ]
    }

    width: 640
    height: 520
    visible: true
    when: windowShown
    name: "CalendarRegressions"

    Component {
        id: timeComponent

        ETimePicker {}
    }
    Component {
        id: dateTimeComponent

        EDateTimePicker {}
    }
    Component {
        id: periodPanelComponent

        EDatePickerPanel {}
    }
    Component {
        id: calendarComponent

        ECalendar {
            value: "2024-02-15"
            range: ["2024-02-04", "2024-02-24"]
        }
    }
    Component {
        id: rangeCalendarComponent

        ECalendar {
            property bool crossYear: false

            month: 1
            year: 2024
            value: "2024-02-15"
            range: crossYear ? ["2023-12-31", "2024-01-13"] : ["2024-01-28", "2024-02-10"]
        }
    }
}
