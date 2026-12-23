# EUI-PySide6 Usage Guide

[简体中文](guide.zh-CN.md) | English · [Back to the project](../README.md)

Use `import EUI 1.0` in QML. Initialize the Python services before loading a window. The public controls and Gallery follow EUI; Python replaces the original C++ support plugin.

| Goal | Follow in order | Success looks like |
| --- | --- | --- |
| Try existing components | Section 1 → Section 2.1 | Gallery opens with interactive examples and source |
| Create your application | Section 1 → Section 2.2 → Section 3 | Clicking a button increases a counter and shows a message |
| Integrate an existing project | Section 1 → Section 2.2 → Section 3.3 | Your Python/QML window can use EUI |

## 1. Prerequisites

Install 64-bit Python 3.10 or newer and Git. Desktop release builds use Python 3.12 and PySide6 6.8.3. `pip install` installs PySide6, Pillow, and qrcode. No C++ compiler or original EUI plugin is required. Packaged Gallery downloads include their runtime. Windows x86 packages are not provided.

In PowerShell, run the following from your intended parent directory:

```powershell
git clone https://github.com/lihechuan/EUI-PySide6.git
cd EUI-PySide6
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -e .
.\.venv\Scripts\python.exe main.py --language en
```

On macOS use `python3 -m venv .venv` and replace `.\.venv\Scripts\python.exe` with `./.venv/bin/python` in subsequent commands. Always use the environment's Python for installation and startup.

## 2. Build EUI

### 2.1 Try the Gallery

Run `python main.py --language en` using the environment above. Search for `EButton`, try an example, and select **Show source** or **Copy source**. Add `--dark` for the dark theme or `--component ETable` to open a component directly. The application defaults to Chinese without `--language en`.

### 2.2 Install the library for your application

Download the `.whl` from [GitHub Releases](https://github.com/lihechuan/EUI-PySide6/releases), then install it in your application's environment:

```powershell
python -m pip install ./eui_pyside6-1.5.0-py3-none-any.whl
```

For development, `python -m pip install -e /path/to/EUI-PySide6` installs this checkout. The distribution is named `EUI-PySide6`; its import package is `eui`. `eui_gallery` is the separate example package. The component library does not require your application to load the Gallery.

### 2.3 Resources and desktop packages

`source/` contains Python support code and its own QML files; `example/` contains the Gallery. Compiled `.rcc` files are shipped with the library. After changing QML, images, or resource lists, regenerate them with `python build/resources.py`. Startup does not invoke a compiler.

To build a wheel/source archive use `python -m pip install build` and `python -m build`. For standalone installers and portable archives, follow the [release process](release-process.en.md).

### 2.4 Open in Qt Creator

Open the root `pyproject.toml` in Qt Creator. In Python interpreter settings select this checkout's `.venv/Scripts/python.exe` (Windows) or `.venv/bin/python` (macOS). Complete `pip install -e .` with that interpreter first. Set the run script to root `main.py`, working directory to the repository root, and arguments to `--language en`. Qt Creator's Python support may need enabling in its plugin settings. A C++ Qt Kit does not replace the Python environment.

Name the run configuration `EUI PySide6 Gallery`. The Application Output tab uses this name; an empty name can appear as Custom Executable. This is independent of the Gallery window title. Windows source launches set a dedicated taskbar application identity and use the EUI icon; close and restart existing processes to apply it.

## 3. Integrate a Qt Quick application

### 3.1 Create the application

Install the wheel in your application environment. Copy these two UTF-8 files into a new directory, or start with [example/quickstart](../example/quickstart).

**`main.py`:**

```python
import os
import sys
from pathlib import Path

from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

from eui import initialize


def main():
    os.environ.setdefault("QT_QUICK_CONTROLS_STYLE", "Basic")
    app = QGuiApplication(sys.argv)
    engine = QQmlApplicationEngine()
    initialize(engine, language="en", dark=False)
    engine.load(QUrl.fromLocalFile(str(Path(__file__).resolve().with_name("Main.qml"))))
    if not engine.rootObjects():
        return 1
    result = app.exec()
    del engine
    return result


if __name__ == "__main__":
    raise SystemExit(main())
```

**`Main.qml`:**

```qml
import EUI 1.0
import QtQuick

EApplicationWindow {
    id: window

    property int clickCount: 0

    readonly property bool english: ELocale.language === "en"

    width: 640
    height: 420
    visible: true
    title: "EUI Demo"

    EApp {
        id: app

        anchors.fill: parent

        Column {
            x: 24
            y: 24
            spacing: 16

            EText {
                text: (window.english ? "Clicks: " : "点击次数：") + window.clickCount
            }
            EButton {
                objectName: "addOneButton"
                styleType: EStyle.Primary
                text: window.english ? "Add one" : "加一"

                onClicked: {
                    window.clickCount += 1
                    app.message.open(!window.english ? "已点击 " + window.clickCount + " 次"
                        : window.clickCount === 1 ? "Clicked once"
                        : "Clicked " + window.clickCount + " times")
                }
            }
        }
    }
}
```

### 3.2 Run and check the result

Run `python main.py` from that directory. The window displays **Clicks: 0**. Click **Add one** to see **Clicks: 1** and a message; click again to see **Clicks: 2**. Close and rerun after editing QML. This example loads QML directly from disk and needs no resource compilation. Your business labels can use your own translations.

### 3.3 Integrate an existing project

Keep the existing `QGuiApplication` and QML engine. Call `initialize(engine, language="en", dark=False)` before `engine.load(...)`; the return value contains the EUI services. Add `import EUI 1.0` to QML and insert the required controls. Place content in `EApp` when using its message managers. Replacing the example's inner content with a component definition from section 4 is sufficient; keep its imports at the top. Initialize WebEngine as described in section 4.5 when using `EECharts`.

Initialize each QML engine separately. Each engine starts with Chinese text and the light theme unless you pass `language` or `dark`. Repeated calls for the same engine return the same services and change only settings you supply. For example, `initialize(engine, dark=True)` updates existing components while keeping the engine's current language. EUI registers its fonts once per application and preserves a custom application font.

Keep a reference to `engine` while its windows are in use. Destroying the engine also destroys its services, even if your code still holds the dictionary returned by `initialize()`. If you recreate the engine, call `initialize()` on the new engine to obtain its services.

## 4. Common features: purpose and usage

The following blocks are component definitions with their required imports. Place each root object inside a window as described in section 3.3, and keep imports at the top of the file. Your application implements the business logic in signal handlers.

### 4.1 Themes, language, and configuration

**Purpose:** `ETheme` controls the global light/dark theme, `ELocale` supplies built-in Chinese and English text, and `EConfigProvider` supplies default sizes and scoped settings to child controls.

**When to use it:** Keep appearance consistent across an application, or give a particular region compact sizes, a disabled state, or a scoped locale.

```qml
import EUI 1.0
import QtQuick

EConfigProvider {
    width: 320
    height: 120
    locale: "en"
    size: EStyle.Small

    EButton {
        text: "Compact button"
        anchors.centerIn: parent
    }
}
```

Set `ELocale.language = "zh"` / `"en"` and `ETheme.dark = false` / `true` during window initialization or in a language/theme action. Sizes are `EStyle.Small`, `Medium`, and `Large`; a control's explicit size overrides its inherited default. A provider with `disabled: true` disables its descendants.

Language changes update built-in labels, hints, and Gallery text. Your own `text`, `label`, and business data do not translate automatically; use your application's localization bindings. Built-in locale resources are [zh.json](../source/qml/EUI/i18n/zh.json) and [en.json](../source/qml/EUI/i18n/en.json).

Set a provider's `locale: "en"` or `"zh"` to change built-in text only within that region for controls supporting configuration inheritance, without changing the global language. You can also pass `locale: ({name: "en", texts: {SelectAnOption: "Choose an item"}})` to override scoped built-in text.

For custom control colors, use palette methods such as `EPaletteManager.ThemePalette.textRegular(ETheme.dark)` and `surfaceComponent(ETheme.dark)`. For status colors, use `fetchColorForStyle(EStyle.Primary)`.

### 4.2 Forms and selectors

**Purpose:** `EForm` manages a model and validation rules, while `EFormItem` connects a model field to its input. `ESelect` separates display labels from selected values.

**When to use it:** Settings, profile editors, filters, or forms that must validate data before submission.

```qml
import EUI 1.0
import QtQuick

Column {
    width: 480
    spacing: 16

    EForm {
        id: form

        width: parent.width
        model: ({name: ""})
        rules: ({name: [{required: true, message: "Enter a name"}]})

        onSubmitted: {
            if (valid)
                console.log("Submit name", model.name)
        }

        EFormItem {
            prop: "name"
            label: "Name"
            width: parent.width

            EInput {
                width: parent.width
                placeholderText: "Enter a name"
            }
        }
    }
    EButton {
        text: "Submit"

        onClicked: form.submit()
    }
}
```

`prop` names the model field; `submit()` validates and emits `submitted(valid, model)`. Use `validate(callback)` for validation alone, `resetFields()` to restore initial values, and `clearValidate()` to remove validation feedback. For asynchronous rules, read the final result in a callback or completion signal.

```qml
import EUI 1.0
import QtQuick

ESelect {
    width: 240
    value: "list"
    clearable: true
    textRole: "label"
    valueRole: "value"
    placeholderText: "Choose a view"
    model: [{label: "List", value: "list"}, {label: "Grid", value: "grid"}]

    onChanged: console.log(value)
}
```

`textRole` identifies the displayed label, and `valueRole` identifies the business value. Set `value` to select an option; `clear()` clears selection. An option with `disabled: true` cannot be selected.

`EDatePicker.value` uses `yyyy-MM-dd`. Restrict the range with `minDate` / `maxDate`; `disabledDate(date)` receives a JavaScript `Date`. Use `EDatePickerPanel` for an embedded date panel.

With `ETimeSelect.editable` set to `true`, press Enter or move focus away to confirm a typed time. Only entries in `timeOptions()` are accepted. For example, with half-hour slots starting at `08:00`, entering `09:15` restores the previous value. The `format` property controls the label. Selected values use `HH:mm`.

Bind `ESwitch.checked` to a boolean or `value` to your model's data. Set `activeValue` and `inactiveValue` to map the on and off states. Changing the mapping at runtime preserves the checked state and updates the current value. Use `onValueChanged` to write accepted changes back to your model.

`beforeChange` accepts a function that returns a boolean or a Promise. Returning `false` keeps the previous value. If the function throws or the Promise rejects, the switch clears its loading state and emits `changeRejected(message)` so the user can retry. Further input while waiting does not start another request. An external change to `value`, `checked`, either mapping, or the callback cancels the pending request. Disabling the switch or setting `loading` to `false` also cancels it. Late results are ignored.

Give each `ETransfer` row a unique `key`. The number `1` and the string `"1"` are different keys. Bind `value` to the keys in the right panel. Moving or reordering rows preserves the binding. Reordering keeps selected keys that have yet to load in their original positions. Refreshing the data clears check marks for rows that changed sides, became disabled, or disappeared.

`filterMethod(query, row)` receives the search text and the original row. If the callback throws, only that row is hidden. Set it to `null` to restore the default search. The `keys` argument of `moved(value, direction, keys)` lists each key that actually moved once. An empty move emits neither `moved` nor `changed`.

### 4.3 Tables, trees, and long lists

**Purpose:** `ETable` separates row data from column settings; `ETree` displays parent/child nodes; `EListy` creates and reuses delegates on demand for long lists.

**When to use it:** Data records, file hierarchies, navigation trees, and large scrollable collections.

```qml
import EUI 1.0
import QtQuick

ETable {
    width: 640
    height: 280
    model: [{name: "Alice", score: 92}, {name: "Bob", score: 88}]
    columns: [
        {prop: "name", label: "Name"},
        {prop: "score", label: "Score", width: 120, sortable: true}
    ]

    onRowClicked: console.log(index, row.name)
}
```

`columns[].prop` names a row field, and `label` is its heading. Set a viewport height; row delegates are created with `ListView`. Call `sort("score", "ascending")` or `sort("score", "descending")`; an empty order clears sorting. The column must have `sortable: true`.

`currentRowIndex` and `selectRow(index)` refer to the original model index, including after sorting. `currentRow` returns the selection; `clearSelection()` clears it. Replace the entire `model` array to notify QML about updates. See the Gallery's `ETable` page for editing, filters, tree rows, toolbars, and export settings.

For table imports, exports, and PDF output, build the local file URL with `QUrl.fromLocalFile(path)`. This encodes a literal `#` in the file name. A `file:` URL with a query or fragment is rejected, leaving the file and table data unchanged.

The XLSX importer reads the first data worksheet in workbook tab order, skipping chart sheets. Call `table.importData(fileUrl, {type: "xlsx"})` and check the Promise result. A workbook with no data worksheet reports an import error and keeps the current rows.

XLSX imports keep ISO dates and times stored as `t="d"` as text. Cells without an explicit address use the next column in the row. Missing trailing cells in a nonempty row are treated as blank fields. Duplicate or inconsistent coordinates fail the import and preserve the current rows. XLSX export preserves line endings within cells. If the text contains a character forbidden in XML, export fails and leaves the destination file untouched.

```qml
import EUI 1.0
import QtQuick

ETree {
    width: 320
    height: 240
    expandedKeys: ["root"]
    model: [{
        id: "root",
        label: "Workspace",
        children: [{id: "docs", label: "Documents"}]
    }]

    onNodeSelected: console.log(key, node.label)
}
```

Give each node a unique string `id` for a stable key. Use `select(key)` and `setExpanded(key, expanded)`, and read `currentKey` / `currentNode`. Disabling a parent disables its descendants.

For lazy loading, set `lazy: true` and give each item a unique, stable key. Set the table's `rowKey` to the key field. Expanding a row with `hasChildren: true` calls `load(row, entry, resolve)`. Call `resolve(children)` or return an array of child rows or a Promise. If the load fails, the table emits `operationFailed("load", message)`. Collapse and expand the row to retry.

Trees use `load(node, resolve, reject)`. Call `resolve(children)` on success or `reject(error)` on failure. Mark leaves with `isLeaf: true` to avoid extra requests. Both controls ignore pending responses after you replace `model` or `load`.

Choose a list component according to data size and presentation needs:

| Component | Usage |
| --- | --- |
| `EList` / `EListItem` | Display titles, descriptions, avatars, and actions from a JavaScript array, with pagination and a responsive grid; configure `grid` using `columns`, `gutter`, and `itemHeight` |
| `EListy` | Assign a JavaScript array to `items`, set viewport dimensions and `rowKey`, and create/reuse delegates on demand by default for long lists |
| `EInfiniteScroll` | Use with `QAbstractItemModel`, `ListModel`, or incremental loading |

For `EListy`, use items such as `{id: 10, title: "Alpha", category: "A"}` and set `rowKey: "id"`. Group by a field with `group: ({key: "category"})`; `group.key` also accepts an `(item) => key` function. Assign a new `items` array to update the list.

Call `scrollTo(200)` for pixel scrolling, or `scrollTo({key: 10, align: "top", offset: 8})` to position a stable key; `align` supports `top/bottom/auto`. `scrollTo({groupKey: "A", align: "top"})` targets the first item in a group. Invalid requests and missing or duplicate keys return `false`. Read `errorString` if a grouping callback fails.

A custom `itemDelegate` can declare `itemData`, `itemIndex`, `itemKey`, `groupKey`, and `listControl`; the component updates these fields. Disabling `virtual` caches all content and is suited to small datasets.

### 4.4 Uploads and application messages

**Purpose:** `EUpload` provides file selection, queue management, and upload interactions. `EApp` supplies `message`, `modal`, and `notification` managers for a content region.

**When to use it:** Attachments, image uploads, save feedback, or business confirmations.

```qml
import EUI 1.0
import QtQuick

EUpload {
    limit: 3
    width: 480
    maxFileSize: 5 * 1024 * 1024
    nameFilters: ["Images (*.png *.jpg)"]

    onSelected: function(files) { console.log("Selected", files.length) }
    onFailed: function(url, message) { console.log(String(url), message) }
    onSucceeded: function(url, response) { console.log(String(url), response) }
}
```

The first argument of `succeeded` and `failed` is the file URL. For the name, progress, or status, read `file.name`, `file.percentage`, and `file.status` in `onChanged: function(file, files) { ... }`.

With the default `autoUpload: false`, this example only selects local files. `maxFileSize` is in bytes. Set `limit: 0` for an unlimited file count. After setting the HTTP(S) endpoint in `action`, use `submit()` to send all pending and failed files or `upload(index)` to retry a particular file.

The built-in multipart request uses `"file"` as the default `fieldName`. Set request headers with `headers` and additional form fields with `data`. Object and array values are sent as JSON. An invalid header or field name triggers `failed`. Correct the value and resubmit.

With `autoUpload` enabled, files added during an upload join the queue. Returning `false` from `beforeUpload` leaves that file in the list and lets later files proceed. Use `abort(file)` to cancel one file, `cancel()` to stop the entire queue, or `removeFile(index)` to remove an entry.

`uploading` stays true from validation through request completion. To stop a file before the request leaves the application, call `abort(file)` synchronously when `changed` first reports the `"uploading"` state. Once the request finishes, you can clear successful entries or retry failed ones in `changed`. Replacing `fileList` to remove the active file or change its URL cancels the old request. The remaining queued files continue uploading.

With `addDirectories()`, `file.relativePath` is relative to the selected directory. Selecting `photos` gives `2026/a.jpg` for `photos/2026/a.jpg`. Local file and directory URLs must omit queries and fragments.

Call `app.message.open("Saved")` to display a message. The complete window in section 3.2 demonstrates showing messages from a button. You can also retrieve the current instance's managers with `app.useApp()`. Place `EApp` inside a window; your application implements persistence and service calls.

### 4.5 Choosing a chart

| Component | Purpose | Use it for |
| --- | --- | --- |
| `EChart` | Native Qt line, bar, and area rendering | Simple numeric series, lower runtime overhead, and software rendering |
| `EECharts` | Local Apache ECharts hosted by Qt WebEngine | ECharts options, additional chart types, legends, zoom, and interaction events |

A native line chart:

```qml
import EUI 1.0
import QtQuick

EChart {
    width: 480
    height: 240
    type: EChart.Line
    model: [12, 18, 15, 26, 32, 28]
}
```

`EChart.type` supports `Line`, `Bar`, and `Area`. `model` accepts a numeric array or `{label, value}` data-point objects, such as `[{label: "Mon", value: 12}, {label: "Tue", value: 18}]`. `value` is numeric and `label` supplies the horizontal-axis label; omitted labels default to indices starting at 1.

An `EECharts` example:

```qml
import EUI 1.0
import QtQuick

EECharts {
    width: 640
    height: 360
    renderer: "canvas"
    option: ({
        xAxis: {type: "category", data: ["Mon", "Tue", "Wed"]},
        yAxis: {type: "value"},
        series: [{type: "bar", data: [12, 20, 16]}]
    })

    onFailed: console.log(message)
}
```

ECharts scripts, HTML, and bridge resources are bundled locally in the plugin; loading the chart engine does not require a CDN. Whether remote data or images require network access depends on your `option`. Options must be JSON-compatible, so JavaScript formatter functions cannot pass through the bridge. Read `ready` / `errorString`, use methods such as `setOption()` and `dispatchAction()`, and handle `clicked`, `legendSelected`, and `dataZoomed`.

If ECharts rejects an option, handle `failed(message)` and call `clear()` to reset the chart or `setOption(validOption)` to replace it. Wait for `ready` before sending actions to the chart.

For `EECharts`, initialize WebEngine **before** creating `QGuiApplication`:

```python
from PySide6.QtWebEngineQuick import QtWebEngineQuick
QtWebEngineQuick.initialize()
```

The Gallery already initializes the host; see [example/src/main.py](../example/src/main.py). With `QT_QUICK_BACKEND=software`, `EECharts` displays an unavailable explanation and does not create a WebEngine chart view. Remove this environment variable when using `EECharts` and verify the target machine's graphics backend. Qt Quick's software scene graph and `QT_OPENGL=software` are different settings.

### 4.6 Layouts, floating buttons, and border effects

**Purpose:** `EFlex` distributes space between children; `EFloatButton` / `EFloatButtonGroup` provide floating actions; `EBorderBeam` draws animated light along a border.

**When to use it:** Toolbars, flexible panes, shortcuts at fixed positions, and cards needing visual emphasis.

| Component | Key settings |
| --- | --- |
| `EFlex` | Set `gap` to a number or `[horizontal, vertical]`; `justify` supports `start/center/end/space-between/space-around/space-evenly`, and `align` supports `start/center/end/stretch` |
| `EFlexItem` | Wrap content that should share remaining space; `grow` / `shrink` control growth and shrinkage, `basis` sets the initial size, and `minSize` / `maxSize` constrain it |
| `EFloatButton` | Position with anchors or x/y; configure icons, text, badges, hints, and disabled state |
| `EFloatButtonGroup` | Use `trigger: "click"` or `"hover"` for an expanding menu, or an empty value for persistent actions; `placement` supports `top/bottom/left/right` |
| `EBorderBeam` | Configure `count`, `size`, `radius`, `duration`, and `color`; `duration` is in seconds, `running: false` pauses, and `reducedMotion: true` stops and hides the decoration |

Ordinary `EFlex` children retain their existing sizes; `EFlexItem` enables growth and shrinkage. `basis: -1` uses the content's implicit size, so provide `implicitWidth/implicitHeight` or set `basis` explicitly. Avoid position anchors on children managed by the layout.

Floating menus can extend beyond their group, and a parent with `clip: true` clips them. Border beams do not intercept input, so their content remains interactive. The Gallery's component pages contain complete interactions and copyable examples.

### 4.7 Call animations in one line

`EAnimation` is a singleton provided by `import EUI 1.0`; no animation object needs to be declared in the page.

```qml
EAnimation.play(card, "fadeIn")
EAnimation.play(input, "shake")
EAnimation.play(card, "bounceIn")
EAnimation.play(card, "flipInY")
EAnimation.play(card, "slideInUp", { duration: 300, distance: 24 })
```

These are separate examples; `card` and `input` are existing visual item IDs. An event handler can use `onClicked: EAnimation.play(card, "fadeIn")`.

| Category | Complete effect names | Behavior |
| --- | --- | --- |
| Fade (18) | `fadeIn`, `fadeOut`, `fadeInUp`, `fadeInDown`, `fadeInLeft`, `fadeInRight`, `fadeOutUp`, `fadeOutDown`, `fadeOutLeft`, `fadeOutRight`, `fadeInTopLeft`, `fadeInTopRight`, `fadeInBottomLeft`, `fadeInBottomRight`, `fadeOutTopLeft`, `fadeOutTopRight`, `fadeOutBottomLeft`, `fadeOutBottomRight` | Directional variants combine opacity with movement, including four diagonal directions. |
| Slide (8) | `slideInUp`, `slideInLeft`, `slideInDown`, `slideInRight`, `slideOutUp`, `slideOutDown`, `slideOutLeft`, `slideOutRight` | Slide from or toward each direction while fading in or out. |
| Scale and zoom (12) | `scaleIn`, `scaleOut`, `zoomIn`, `zoomOut`, `zoomInUp`, `zoomInDown`, `zoomInLeft`, `zoomInRight`, `zoomOutUp`, `zoomOutDown`, `zoomOutLeft`, `zoomOutRight` | Scale enters from or exits toward 85%; zoom uses 30% and can include directional movement. |
| Rotate and roll (13) | `rotateIn`, `rotateOut`, `rotateInUpLeft`, `rotateInUpRight`, `rotateInDownLeft`, `rotateInDownRight`, `rotateOutUpLeft`, `rotateOutUpRight`, `rotateOutDownLeft`, `rotateOutDownRight`, `spin`, `rollIn`, `rollOut` | Rotate around the center or a corresponding corner; roll combines movement and rotation; spin rotates once. |
| Bounce (11) | `bounce`, `bounceIn`, `bounceOut`, `bounceInUp`, `bounceInDown`, `bounceInLeft`, `bounceInRight`, `bounceOutUp`, `bounceOutDown`, `bounceOutLeft`, `bounceOutRight` | Bounce for emphasis or enter/exit with rebound, including directional variants. |
| Flip (5) | `flip`, `flipInX`, `flipInY`, `flipOutX`, `flipOutY` | Flip once around the Y axis, or enter/exit around the specified X/Y axis. |
| Attention and feedback (12) | `shake`, `pulse`, `shakeX`, `shakeY`, `swing`, `tada`, `wobble`, `jello`, `rubberBand`, `flash`, `heartBeat`, `headShake` | Shake horizontally or vertically, pulse, swing, celebrate, wobble, skew elastically, stretch, flash, or beat; shake is the compatibility name for shakeX. |
| Light speed (4) | `lightSpeedInLeft`, `lightSpeedInRight`, `lightSpeedOutLeft`, `lightSpeedOutRight` | Combine horizontal movement and skew with fading in or out. |

`EAnimation.effects` returns all 83 effect names. The optional third argument accepts:

| Option | Default | Values |
| --- | --- | --- |
| `duration` | `300` | A nonnegative integer in milliseconds; `0` completes immediately, maximum `2147483647`. |
| `distance` | `24` | Movement or shake distance in pixels, from `0` to `1000000`; affects directional movement, bounce, and shake. |
| `easing` | `Easing.OutCubic`; attention effects and bounce use `Easing.Linear` | A regular Qt easing enum, such as `Easing.InOutSine`; curves requiring additional control points are unsupported. |

`play()` returns `true` on success. A null target, unknown effect/option, or invalid number returns `false` without interrupting the current animation. Playing again on the same item replaces its animation without accumulating visual transforms; different items can animate simultaneously.

`EAnimation.stop(target)` stops playback, clears animation movement, scale, rotation, flip, and skew, and restores the opacity from before the animation took control. It returns `false` if the target has no animation record. Existing anchors, position, rotation, scale, and property bindings are preserved. Exit effects finish at opacity `0`; entering again restores the original opacity, or uses `1` for an initially transparent item. Attention effects restore the original state when finished.

Animations control visual appearance; application logic manages `visible`, `enabled`, and layout occupancy. Transparent items can still receive input. The Gallery's Visual Effects → Animation page offers eight categories plus an all-effects filter, parameter controls, previews, invocation copying, and complete example source.

### 4.8 Desktop components introduced in 1.2.0

The desktop components below were introduced in version `1.2.0`. When a catalog entry’s `introducedIn` matches the current build version, the Gallery shows a **New** badge in the sidebar, the overview category cards and the component details. Version 1.5.0 marks 52 new components. Existing components keep their original introduction versions.

| Component | Purpose | Main API |
| --- | --- | --- |
| `EFilePicker` | Open files or choose a save location | `mode: "open" / "save"`, `multiple`, `nameFilters`, `folder`, `value`, `picked(value)` |
| `EFolderPicker` | Choose an existing folder | `folder`, `value`, `picked(value)`; presets `mode: "folder"` |
| `EToolBar` | Reusable actions with overflow | `model`, `showText`, `size`, `spacing`, `alignment`, `command(value, item)` |
| `ECodeView` | Read-only source highlighting and copying | `code`, `language`, `highlight`, `showLineNumbers`, `showCopy`, `copy()` |
| `ECommandPalette` | Search and execute application commands | `model`, `shortcut`, `query`, `open()`, `closeOnTrigger` |
| `EWizard` | Multi-step configuration | `model`, `currentIndex`, `beforeLeave`, `next()`, `previous()`, `finish()`, `reset()` |

Pickers use the platform dialog. `value` is a URL string for single-file, save, and folder selection, and an array of URLs for multiple-file selection. `open()`, `close()`, and `clear()` control selection. `acceptSelection(urls)` validates an external selection, preserving the old value and emitting `selectionRejected(reason)` on failure. Save mode selects a destination; the application writes the file.

On Windows, `open()` returns `true` when the picker accepts the request. Use `popupVisible` to track the dialog and `picked(value)` to receive a selection. Calling the picker's `close()` before it appears cancels the request and preserves the current value. Disabling `EUpload` or changing `directory` also cancels a pending picker. To stop the upload queue, call `cancel()`.

Toolbar and command-palette model entries support `text`, `command`, `iconSource`, `enabled`, `visible`, `handler(item)`, and a Qt Quick Controls `Action` in `action`. Toolbar entries also support `separator`, `checkable`, `checked`, and `shortcut`; palette entries support `description` and `keywords`. Both emit `command(value, item)` after execution and `failed(message)` for exceptions. The palette defaults to `Ctrl+Shift+P`; set `shortcut: ""` to disable it.

`ECodeView` highlights `qml`, `javascript`, and `js`; other languages use plain text colors. Source is escaped before display. `copy()` preserves original source and tabs; selected display text uses four spaces for each tab.

Wizard model entries use `{title, description, disabled, component}`, with a QML `Component` for each page. Pages are loaded on first visit and retained. `beforeLeave(from, to)` may return a boolean or Promise; false rejects navigation, and `busy` is true while a Promise is pending. Finishing uses the model length as `to`. After `completed()`, call `reset()` to start again. The application handles `canceled()`. `allowJump` enables clicking steps, still subject to `beforeLeave`.

Each new component has five runnable examples in the Gallery.

### 4.9 Comparison, navigation, work components and interaction extensions in 1.3.0

Version `1.3.0` introduced 26 public types, including ECompare, EScheduler, ETaskBoard and ETextEditor, plus password rules, transfer drag/reordering, dynamic dialogs, pointer-positioned context menus, image thumbnails/flip/save and tag avatars. That version added 149 runnable Gallery scenarios and localized property documentation. See the [component and interaction reference](primevue-completion.en.md) for models, methods and scope.

### 4.10 Bundled image examples in 1.3.1

Avatar, carousel, image preview, upload, image comparison, and visual effect examples use local images bundled with the Gallery, without downloading remote sample images. Preview thumbnails load only when the preview is open and thumbnails are enabled; the error example runs only when requested.

URLs under `qrc:/example/images/gallery/...` belong to Gallery resources. When copying an example into your application, replace them with your own local or qrc URLs and declare those images in your application's resource file. Image components do not require copying all Gallery images. See the [image asset notes](../assets/images/gallery/README.md) for sources and licensing.

Use `downloadPreview(fileUrl)` on `EImage` or `EImageViewer` to save the original image. You can pass the file URL returned by the save picker. During a network download, `downloadBusy` is `true`. The file is ready to read when `downloaded` is emitted. A failed download emits `downloadFailed`, preserves the existing file, and allows a retry.

![EUI 1.4.1 image examples using bundled local assets](screenshots/1.4.1/image-en.png)


## 5. Learn components with the Gallery

The Gallery offers category navigation and name search on the left; `Ctrl+K` focuses search. The upper-right controls change language and theme. Component pages contain interactive examples, source actions, and API documentation below the examples.

In the `EBacktop` example, switch to list B and click the back-to-top button. List A keeps its scroll position. Switch again to control list A.

In the `EMediaPlayer` error example, select **Load a missing file**, then clear the address. The duration returns to zero and the error disappears. Enter a playable media URL to load a new source.

![Button source panel showing interactive controls, expanded QML, and a copy-source action](screenshots/1.4.1/source-en.png)

Recommended workflow:

1. Search for a control such as `EInput` and try the interaction in its preview.
2. Expand the relevant source card to inspect its model, properties, and event handlers.
3. Copy the source into an existing window and adjust layout and business text.
4. Read the API section for defaults, signal parameters, and method purposes.
5. Implement and verify your application's models, submission logic, and network requests.

### Gallery software updates

Gallery checks for new versions at startup. Open the update panel from the top bar to view version information. When an update is available, select **Update now** to download and install it while following progress in the panel. Gallery restarts after updating and retains your language, theme, and user settings. Select **Retry check** after a network error.

Updating requires write access to the installation directory and sufficient free space. If an in-place update is unavailable, download a package for your system and architecture from [GitHub Releases](https://github.com/lihechuan/EUI-PySide6/releases).

### New components and examples

Gallery v1.5.0 adds 52 components and 264 interactive examples and enhances four existing components. Download the installer or portable package for your platform, then search for a type name in the Gallery to see its examples, API and source.

| Task | Components |
| --- | --- |
| Entry and validation | `EFormList` `ESchemaForm` `ERangeInput` `EFilterBuilder` `EPropertyGrid` `ESettingCard` |
| Hierarchies and table selections | `ECascaderPanel` `EWheelPicker` `EMultiColumnSelect` `EFontPicker` |
| Actions, popups and navigation | `EButtonGroup` `ETrigger` `EOverflowList` `ETagGroup` `EBottomNavigation` `ELoadingBar` |
| Content and typography | `EHighlight` `EKbd` `ERelativeTime` `EMarquee` `EMarkdown` `EEquation` `ELottie` |
| Comments and messaging | `EComment` `EChatView` `EChatInput` |
| Images and labels | `EImageCropper` `ESignature` `EBarcode` |
| Workspace layout | `EResizeBox` `EDragMove` `EDockManager` `EMdiArea` `ERibbon` `EStatusBar` `ESystemTrayIcon` `EUndoView` |
| Code and files | `EFileExplorer` `ECodeEditor` `EDiffViewer` `ELogViewer` `EJsonViewer` |
| Documents | `EBlockEditor` `EDocumentEditor` `EPrintPreview` `EPdfViewer` |
| Analysis and planning | `EDashboardLayout` `EPivotPanel` `ESpreadsheet` `EGantt` `EDiagram` `EMapView` |

**Enable new behavior on existing controls**

- Set `gradientEnabled: true` on `EColorPicker` and call `setGradient(stops, angle)`. Supply at least two stops, each with a `color` and a `position` between 0 and 1. Read the result from `gradientConfirmed`.
- Set `animated: true`, `startValue: 0` and `duration: 600` on `EStatistic` to animate to the target in 600 milliseconds. Countdown behavior stays independent.
- Set `trigger: "click"` and `arc: true` on `EFloatButtonGroup`. Set the radius, initial angle and sweep with `arcRadius`, `startAngle` and `spanAngle`.
- Set `gradientColors: ["#409eff", "#67c23a"]` on `EText` for a single-line plain-text heading. An empty array restores the original color.

**Try cell recalculation**

Use the following QML in a view. B1 initially displays 42. Change A1 to 8 to see B1 update to 56.

```qml
import EUI 1.0
import QtQuick 2.15

ESpreadsheet {
    height: 320
    width: 640
    sheets: [{name: "Sheet1", cells: {A1: "6", A2: "7", B1: "=A1*A2"}}]
}
```

Use A1 cell addresses. To read a cell on another sheet, enter `=Sheet1!B1`. To sum a range, enter `=SUM(Sheet1!A1:A3)`. Enclose a sheet name containing spaces in single quotes, as in `=SUM('Q1 Orders'!B2:B8)`. Double any single quote within a sheet name. Formulas support arithmetic, parentheses, `SUM`, `AVERAGE`, `MIN`, `MAX`, `COUNT`, `PRODUCT`, `MEDIAN`, `ABS`, `SQRT` and `ROUND`. References also accept `$A$1`, `A$1` and `$A1`. For example, `=ROUND(MEDIAN(A1:A5), 2)` rounds the median to two decimal places. The second argument of `ROUND` must be an integer from -15 to 15. Negative values round to tens, hundreds and higher places. Circular references produce `#CYCLE!` and the evaluation budget produces `#LIMIT!` when exceeded.

**Format and platform support**

- `EDocumentEditor` reads and writes DOCX paragraphs, basic text styles, headers, footers and rectangular tables. Cells can span rows and columns and hold multiple paragraphs and line breaks. Export uses equal columns and a uniform border. Tables share a limit of 10,000 grid cells per document, with up to 63 columns per table. Nested tables, irregular spans, images and numbering can lose detail. Check `partialImport` and save a separate copy if warned. Saving an unsupported table structure fails without replacing the existing file. Check pagination in `EPrintPreview` before exporting PDF.
- `EFileExplorer` provides read-only access under a root selected by the application. Use local file URLs. `ESystemTrayIcon` requires a desktop with a system tray.
- `EBarcode` defaults to EAN-13. Use `format` to choose `EAN-13`, `EAN-8` or `UPC-A`. Enter 12, 7 or 11 digits respectively to compute the check digit, or supply the full code to validate it. Use a string to keep leading zeros. `ESignature` exports an image of handwritten strokes.
- `EEquation` supports scripts, fractions, indexed roots, Greek letters, common functions and relations. Try `\sqrt[3]{x}`, `\bar{y}`, `\underline{z}` and `\text{m/s}`. Write each backslash as `\\` in QML or C++ string literals. The contents of `\text` must be plain text without braces or backslashes. Check `errorString` for unsupported TeX commands.
- `ELottie` plays solid, shape and null layers with keyframes and up to 32 parent transforms. Each layer can use one closed, opaque, non-inverted static additive mask. Animated masks, track mattes and effects are unsupported. Loading fails for a missing parent or reference cycle.
- `EMapView` displays local GeoJSON points, lines, polygons, their multi-geometries, `FeatureCollection` and `GeometryCollection`. Coordinates are longitude first. Point labels use `properties.label` and fall back to `properties.name`. Read the properties via `markerClicked`. Hiding a layer also hides its markers. No online tiles are requested.
- `EPdfViewer` uses Qt PDF from PySide6. Keep QtPdf and QtWebEngine with your PySide6 installation and follow the integration steps before creating the QML engine.

## 6. Troubleshooting

| Problem | Check |
| --- | --- |
| `No module named eui` or `eui_gallery` | Run the selected interpreter with `-m pip install -e .` from the repository root, wait for installation to finish, and use that same interpreter in Qt Creator. |
| `EUI_PySide6.egg-info` appears | This is local packaging metadata created by editable installation. It is ignored by Git and is not component source. |
| QML changes do not appear / resource registration fails | From the checkout, run `python build/resources.py` using the same environment, then restart. |
| `ETheme` / `ELocale` is undefined | Call `initialize(engine)` before loading QML, with the engine actually used by your window. |
| Chart or 3D view is unavailable | Verify the native graphics backend and required PySide6 modules. Software/offscreen tests do not establish native WebEngine or 3D rendering. |
| Portable executable cannot start | Extract the entire archive. Keep `_internal` and the executable together. On macOS copy the complete app bundle. |
| Update reports development build | Source checkouts are protected from replacement. Update with Git and reinstall the environment. |

For reports, include Python/PySide6 versions, operating system, architecture, component name, reproduction steps, and logs. Use [GitHub Issues](https://github.com/lihechuan/EUI-PySide6/issues) or `xiaojiaqaq@gmail.com`.
