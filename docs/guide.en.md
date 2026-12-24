# EUI Usage Guide

[简体中文](guide.zh-CN.md) | English · [Back to the project](../README.md)

Use `import EUI 1.0` to import EUI in your application.

The default commands use **Windows, the Qt 5.15.2 MSVC 2019 64-bit Kit, C++17, and Ninja**. With only Qt 6 installed, build using [section 2.3](#23-build-with-only-qt-6-installed), then continue with application integration. Choose one path when starting:

| Goal | Follow in order | Success looks like |
| --- | --- | --- |
| Try existing components | Section 1 → Section 2.1 | The Gallery opens with interactive examples and source |
| Create your application | Section 1 → Section 2.2 → Section 3 | Clicking a button increases a counter and shows a message |
| Integrate an existing Qt Quick project | Section 1 → Section 2.2 → Section 3.5 | Your existing window can use `import EUI 1.0` |

For an introduction, screenshots, and quick start instructions, see the [project page](../README.md).

## Contents

- [1. Prerequisites](#1-prerequisites)
- [2. Build EUI](#2-build-eui)
- [3. Integrate a Qt Quick application](#3-integrate-a-qt-quick-application)
- [4. Common features: purpose and usage](#4-common-features-purpose-and-usage)
- [5. Learn components with the Gallery](#5-learn-components-with-the-gallery)
- [6. Troubleshooting](#6-troubleshooting)

## 1. Prerequisites

### 1.1 Install the tools and open a terminal

1. Install the Visual Studio 2019 C++ development tools and use an x64 compilation environment.
2. Install the Qt 5.15.2 `msvc2019_64` Kit with the modules listed below.
3. Install CMake 3.20 or newer and Ninja, and add them to PATH.
4. Open **Developer PowerShell for VS 2019**. Run the remaining commands in this window.

| Purpose | Qt modules or files |
| --- | --- |
| Build the library | Core, Gui, Qml, Quick, Widgets, Network, Concurrent, PrintSupport, and matching `GuiPrivate` and `QmlPrivate` private development headers |
| Build the Gallery | Library dependencies plus WebEngine and WebChannel |
| Minimal application in this chapter | QtQuick 2.15, QtQml 2.15, QtQuick.Window 2.15, QtQuick.Controls 2.15, QtGraphicalEffects 1.15 |
| Additional controls as needed | Qt.labs.calendar for date panels; QtQuick.Dialogs for file dialogs; QtMultimedia for media; QtWebEngine and QtWebChannel for `EECharts`; the SVG image-format plugin for SVG icons |

Run `cmake --version`, `ninja --version`, and `cl` to confirm the tools are available. Running `cl` without arguments should display its version and usage.

### 1.2 Set repository and Qt paths

Replace the two paths with your actual directories:

```powershell
$euiRoot = 'D:/code/EUI'
$qtKit = 'D:/Qt/5.15.2/msvc2019_64'
$env:PATH = "$qtKit/bin;" + $env:PATH
Set-Location $euiRoot
```

`$euiRoot` is this repository, containing the root `CMakeLists.txt` and `source/`. `$qtKit` contains Qt's `bin/`, `lib/`, and `qml/` directories. Later commands reuse these variables; repeat this section after opening a new terminal.

## 2. Build EUI

Choose either 2.1 or 2.2. Use 2.2 when creating your application; it produces the module directory you will copy into it.

### 2.1 Try the Gallery

**Working directory: the EUI repository root.**

```powershell
Set-Location $euiRoot
cmake -S . -B build/local -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit" -DEUI_BUILD_EXAMPLES=ON -DEUI_BUILD_TESTS=OFF
cmake --build build/local
& ./bin/Release/example.exe
```

**Success:** The Gallery opens. Search for `EButton`, try the buttons, and select **Show source** and **Copy source**. The API appears below the examples.

The executable is at `$euiRoot/bin/Release/example.exe`, with the component module in the adjacent `EUI/` directory. To make this module available across a writable Qt Kit, explicitly run `cmake --build build/local --target deploy_eui_to_qt`.

On Windows, a Qt 5.15 kit that uses OpenSSL needs the matching OpenSSL 1.1 runtime for Gallery update checks. If CMake cannot find it, add `"-DEUI_OPENSSL_DIR=C:/path/to/openssl/bin"` to the configure command above. Point it to the directory containing both `libssl-1_1-x64.dll` and `libcrypto-1_1-x64.dll`. For 32-bit builds, omit `-x64` from both filenames. The build copies the DLLs next to the Gallery and test executables. Library-only builds need no such setting.

### 2.2 Build the library for your application

**Working directory: the EUI repository root.**

```powershell
Set-Location $euiRoot
cmake -S . -B build/library -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit" -DEUI_BUILD_EXAMPLES=OFF -DEUI_BUILD_TESTS=OFF
cmake --build build/library
cmake --install build/library --prefix build/eui-install
```

**Success:** `$euiRoot/build/eui-install/imports/EUI/` contains `qmldir`, `euiplugin.dll`, and the remaining module files. Copy this complete directory in the next section. These commands build Release; use the same Qt Kit and Release configuration for your application.

### 2.3 Build with only Qt 6 installed

Qt 5 does not need to be installed. `source/qt5` contains the shared QML source. CMake adapts it with Python into `source/qt6` inside the current build directory, then compiles the plugin and Gallery using Qt 6. The script preserves the source files, and `import EUI 1.0` stays unchanged.

Prepare a Qt 6.5 or newer desktop Kit, its matching C++ compiler, CMake, Ninja, and Python 3. In addition to the library's base modules, install **Core5Compat, ShaderTools, Multimedia, and SVG**; the Gallery needs **WebEngineQuick and WebChannel**. **Quick3D and QuickTimeline** enable the native 3D example with Qt 6.8+. File selection uses Qt Quick Dialogs, calendars use Qt Quick Controls, masking uses Qt5Compat.GraphicalEffects, and shaders are compiled into `.qsb` files during the build.

Run these commands in the matching compiler's Developer PowerShell, replacing `$qtKit` with your Qt 6 Kit:

```powershell
$euiRoot = 'D:/code/EUI'
$qtKit = 'D:/Qt/6.8.3/msvc2022_64'
$env:PATH = "$qtKit/bin;" + $env:PATH
Set-Location $euiRoot

cmake -S . -B build/qt6 -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit" "-DQT_DIR=$qtKit/lib/cmake/Qt6" "-DCMAKE_RUNTIME_OUTPUT_DIRECTORY=$euiRoot/build/qt6/bin" -DEUI_BUILD_EXAMPLES=ON -DEUI_BUILD_TESTS=OFF
cmake --build build/qt6
& ./build/qt6/bin/example.exe
```

To build only the library, set both `EUI_BUILD_*` options to `OFF`, then run `cmake --install build/qt6 --prefix build/eui-install-qt6`. When following section 3, keep the same `$qtKit` and copy the module from `build/eui-install-qt6/imports/EUI`. Use separate build, installation, and application directories for Qt 5 and Qt 6; their `euiplugin.dll` files are not interchangeable.

Qt 5 and Qt 6 builds require their matching runtime libraries; do not mix DLLs from the two versions.

## 3. Integrate a Qt Quick application

This section creates `MyEuiApp` from scratch. The window initially displays **Clicks: 0**. Each click on **Add one** increases the count and shows a message.

### 3.1 Create the application directory

Complete 2.2 first. The following path is your new application's directory, separate from the EUI repository:

```powershell
$appRoot = 'D:/code/MyEuiApp'
New-Item -ItemType Directory -Force -Path $appRoot | Out-Null
Set-Location $appRoot
```

Create four UTF-8 text files in `$appRoot`:

```text
MyEuiApp/
  CMakeLists.txt
  main.cpp
  main.qml
  resources.qrc
```

### 3.2 Save the complete example

Save each of the following four blocks to its named file. Keep the filenames unchanged; `main.qml` in `resources.qrc` must match the actual filename.

**`CMakeLists.txt`: define the application and Qt dependencies.**

```cmake
cmake_minimum_required(VERSION 3.20)
project(MyEuiApp LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(QT NAMES Qt6 Qt5 REQUIRED COMPONENTS Quick Qml)
find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS Quick Qml)

add_executable(MyEuiApp main.cpp resources.qrc)
target_link_libraries(MyEuiApp PRIVATE Qt${QT_VERSION_MAJOR}::Quick Qt${QT_VERSION_MAJOR}::Qml)
```

**`main.cpp`: create the QML engine, add the module search directory, and load the window.**

```cpp
#include <QUrl>
#include <QGuiApplication>
#include <QCoreApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
    if (qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE"))
        qputenv("QT_QUICK_CONTROLS_STYLE", "Basic");
#endif
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    engine.addImportPath(QCoreApplication::applicationDirPath());
    engine.load(QUrl(QStringLiteral("qrc:/main.qml")));
    if (engine.rootObjects().isEmpty())
        return -1;
    return app.exec();
}
```

**`resources.qrc`: embed the QML window in the application.**

```xml
<RCC>
    <qresource prefix="/">
        <file>main.qml</file>
    </qresource>
</RCC>
```

**`main.qml`: create the window, counter, button, and message interaction.**

```qml
import EUI 1.0
import QtQuick 2.15

EApplicationWindow {
    id: window

    property int clickCount: 0

    width: 640
    height: 420
    visible: true
    title: "EUI Demo"

    Component.onCompleted: {
        ELocale.language = "en"
        ETheme.dark = false
    }

    EApp {
        id: app

        anchors.fill: parent

        Column {
            x: 24
            y: 24
            spacing: 16

            EText {
                text: "Clicks: " + window.clickCount
            }
            EButton {
                text: "Add one"
                styleType: EStyle.Primary

                onClicked: {
                    window.clickCount += 1
                    app.message.open(window.clickCount === 1 ? "Clicked once"
                        : "Clicked " + window.clickCount + " times")
                }
            }
        }
    }
}
```

`EApplicationWindow` creates the window. `EApp` fills it and supplies a message manager. `EText.text` binds to the count. `EButton.onClicked` updates the count and calls `app.message.open()`. This example does not save data or send network requests.

### 3.3 Build the application and copy the module

**Working directory: your new application directory, `$appRoot`.** Reuse `$euiRoot` and `$qtKit` from section 1:

```powershell
Set-Location $appRoot
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit"
cmake --build build
cmake -E copy_directory "$euiRoot/build/eui-install/imports/EUI" "$appRoot/build/EUI"
```

The key files now look like this:

```text
MyEuiApp/
  CMakeLists.txt
  main.cpp
  main.qml
  resources.qrc
  build/
    MyEuiApp.exe
    EUI/
      qmldir
      euiplugin.dll
      plugins.qmltypes
      controls/
      ...remaining module files
```

Copy all of `EUI/`, including the plugin DLL. `main.cpp` adds the executable directory, `build/`, to the import path; the engine finds `import EUI 1.0` in its `EUI/` child directory. The application's CMake links Qt, and QML imports load the EUI plugin.

### 3.4 Run and check the result

**Working directory: `$appRoot`, keeping the Qt PATH from the same terminal.**

```powershell
& ./build/MyEuiApp.exe
```

1. The window is titled `EUI Demo` and displays **Clicks: 0**.
2. Click **Add one**. The counter shows **Clicks: 1** and the message reads **Clicked once**.
3. Click again. The counter shows **Clicks: 2** and the message reads **Clicked 2 times**.

After editing `main.qml`, close the application, run `cmake --build build`, and launch it again. QML is embedded in the executable, so source changes require a rebuild. Qt runtime libraries come from the PATH set in section 1.

### 3.5 Use an existing project or replace the example control

Keep your existing Qt Quick project's C++ entry point, window, and build configuration. Build EUI, copy the complete module beside the executable, and add that parent directory to your existing QML engine's import paths. Add `import EUI 1.0` at the top of your QML file and insert the controls you need. Place your content inside `EApp` when using its message managers.

Section 4's code blocks are standalone component definitions. To try one in this application's window:

1. Keep `EApplicationWindow`, `EApp`, and the window initialization code.
2. Replace the entire `Column { ... }` inside `EApp` with the selected example's root object.
3. Keep required imports at the top of `main.qml`, outside objects.
4. Close the application, rebuild, and run it again.

For example, placing the `ETable { ... }` example inside `EApp` displays two rows. Submitting the form example with an empty name shows required-field feedback. Replace the business data and signal handlers with your own logic. Before using `EECharts`, configure the WebEngine host as described in 4.5.

### 3.6 Link EUI statically

**Windows build configurations.** Install Debug and Release builds from the same Qt Kit into one SDK prefix. The dynamic module contains `euiplugind.dll` and `euiplugin.dll`. MSVC's Qt runtime picks the matching DLL. A MinGW Kit that uses the Release Qt runtime for both configurations picks the Release plugin from a combined installation. To test the Debug plugin on such a Kit, point the QML import path to the Debug build directory containing `EUI/`.

To embed EUI in the executable, configure the library with the matching Qt Kit and install it to a dedicated prefix:

```powershell
cmake -S $euiRoot -B build/eui-static -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit" -DEUI_BUILD_STATIC_LIB=ON -DEUI_BUILD_EXAMPLES=OFF -DEUI_BUILD_TESTS=OFF
cmake --build build/eui-static
cmake --install build/eui-static --prefix build/eui-static-install
```

Add the absolute installation prefix and the Qt Kit to the application's `CMAKE_PREFIX_PATH`. In its `CMakeLists.txt`, link the installed target after declaring your executable:

```cmake
find_package(EUI CONFIG REQUIRED)
target_link_libraries(MyEuiApp PRIVATE EUI::Plugin)
```

The Debug, Release, RelWithDebInfo, and MinSizeRel static builds from one Qt Kit can share an SDK prefix. The RelWithDebInfo and MinSizeRel archive names end in `-relwithdebinfo` and `-minsizerel` before the file extension. `EUI::Plugin` selects the archive and Qt 6 shader objects matching the application's build type. When the application omits its build type or the SDK lacks that configuration, it prefers the installed Release artifacts.

For a source dependency, use `set(EUI_BUILD_STATIC_LIB ON)` and `add_subdirectory(path/to/EUI eui)` in place of `find_package(EUI CONFIG REQUIRED)`. The target registers the plugin and embeds the EUI controls, fonts, charts, and Qt 6 shaders. Use `import EUI 1.0` in QML. Deploy the Qt runtime and the Qt modules your application uses with the usual Qt deployment tools.

For the single-threaded Qt 5.15.2 WebAssembly Kit, build the SDK and the application with the Kit's Emscripten toolchain. Add both the Qt Kit and the installed SDK to `CMAKE_FIND_ROOT_PATH` and `CMAKE_PREFIX_PATH`. A Qt Quick Controls application also needs its Qt QML plugins linked statically. The following application settings give the linker 32 MiB of initial memory and allow the heap to grow:

```cmake
find_package(Qt5 REQUIRED COMPONENTS QuickControls2 QmlImportScanner)
target_link_libraries(MyEuiApp PRIVATE Qt5::QuickControls2)
target_link_options(MyEuiApp PRIVATE "SHELL:-s TOTAL_MEMORY=33554432" "SHELL:-s ALLOW_MEMORY_GROWTH=1")
qt5_import_qml_plugins(MyEuiApp PATH_TO_SCAN "${CMAKE_CURRENT_SOURCE_DIR}/qml")
```

The scanner cannot see QML inside the static archive. List the required Qt modules in the scanned directory and check that the Kit includes their static plugins. The following imports were verified in a browser application using both `EButton` and `EUpload`.

```qml
import EUI 1.0
import QtQuick 2.15
import QtQml 2.15
import QtQuick.Window 2.15
import QtQuick.Dialogs 1.3
import QtQuick.Layouts 1.15
import Qt.labs.settings 1.1
import QtQuick.Controls 2.15
import QtGraphicalEffects 1.15
import QtQuick.Templates 2.15 as Templates
```

## 4. Common features: purpose and usage

The following blocks are component definitions with their required imports. Place each root object inside a window as described in section 3.5, and keep imports at the top of the file. Your application implements the business logic in signal handlers.

### 4.1 Themes, language, and configuration

**Purpose:** `ETheme` controls the global light/dark theme, `ELocale` supplies built-in Chinese and English text, and `EConfigProvider` supplies default sizes and scoped settings to child controls.

**When to use it:** Keep appearance consistent across an application, or give a particular region compact sizes, a disabled state, or a scoped locale.

```qml
import EUI 1.0
import QtQuick 2.15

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

Language changes update built-in labels, hints, and Gallery text. Your own `text`, `label`, and business data do not translate automatically; use your application's localization bindings. Built-in locale resources are [zh.json](../source/qt5/imports/eui/i18n/zh.json) and [en.json](../source/qt5/imports/eui/i18n/en.json).

Set a provider's `locale: "en"` or `"zh"` to change built-in text only within that region for controls supporting configuration inheritance, without changing the global language. You can also pass `locale: ({name: "en", texts: {SelectAnOption: "Choose an item"}})` to override scoped built-in text.

For custom control colors, use palette methods such as `EPaletteManager.ThemePalette.textRegular(ETheme.dark)` and `surfaceComponent(ETheme.dark)`. For status colors, use `fetchColorForStyle(EStyle.Primary)`.

### 4.2 Forms and selectors

**Purpose:** `EForm` manages a model and validation rules, while `EFormItem` connects a model field to its input. `ESelect` separates display labels from selected values.

**When to use it:** Settings, profile editors, filters, or forms that must validate data before submission.

```qml
import EUI 1.0
import QtQuick 2.15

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
import QtQuick 2.15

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

`ESelect` matches options by value on refresh. Give each option a stable, unique value in the field named by `valueRole` so the selection survives reordering. Assign a new object to `ESchemaForm.model` to load a different record. Calling `resetFields()` restores that record’s initial values and refreshes dependent options.

`EInput` and `ETextArea` count Unicode code points in `wordCount` and enforce `maximumLength` in UTF-16 code units. For example, `😀` counts as one code point and takes two units. A read-only `EInput` hides its clear button by default. Set both `clearable: true` and `clearableWhenReadOnly: true` to allow clearing.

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
import QtQuick 2.15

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

For table imports, exports, and PDF output, build the local file URL with `QUrl::fromLocalFile(path)`. This encodes a literal `#` in the file name. A `file:` URL with a query or fragment is rejected, leaving the file and table data unchanged.

Call `table.importData(fileUrl, {type: "xlsx"})` and check the Promise result. The importer skips chart sheets and reads the first data worksheet in tab order. Sequential cells can omit their coordinates. Missing trailing cells in a nonempty row count as blank values. If the workbook has no data worksheet, repeats a coordinate, or assigns a cell to the wrong row, the Promise resolves to `false`. The table emits `operationFailed` and keeps the current rows.

The `table.exportData(fileUrl, {type: "xlsx"})` method preserves CR, LF, and CRLF in cell text. If the text contains invalid Unicode or a control character that XML cannot represent, the method returns `false`, emits `operationFailed`, and leaves the destination file untouched. You can correct the data and retry.

```qml
import EUI 1.0
import QtQuick 2.15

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
import QtQuick 2.15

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

The single-threaded Qt 5.15.2 WebAssembly Kit requires an application-provided `httpRequest(options)` for uploads because it omits Qt's HTTP multipart API. The handler can return a Promise or call `options.onSuccess(response)` and `options.onError(message)`. It can report progress through `options.onProgress(percentage)`.

Call `app.message.open("Saved")` to display a message. The complete window in section 3.2 demonstrates showing messages from a button. You can also retrieve the current instance's managers with `app.useApp()`. Place `EApp` inside a window; your application implements persistence and service calls.

### 4.5 Choosing a chart

| Component | Purpose | Use it for |
| --- | --- | --- |
| `EChart` | Native Qt line, bar, and area rendering | Simple numeric series, lower runtime overhead, and software rendering |
| `EECharts` | Local Apache ECharts hosted by Qt WebEngine | ECharts options, additional chart types, legends, zoom, and interaction events |

A native line chart:

```qml
import EUI 1.0
import QtQuick 2.15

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
import QtQuick 2.15

EECharts {
    width: 640
    height: 360
    renderer: "canvas"
    option: ({
        xAxis: {type: "category", data: ["Mon", "Tue", "Wed"]},
        yAxis: {type: "value"},
        series: [{type: "bar", data: [12, 20, 16]}]
    })

    onFailed: function(message) { console.warn(message) }
}
```

ECharts scripts, HTML, and bridge resources are bundled locally in the plugin; loading the chart engine does not require a CDN. Whether remote data or images require network access depends on your `option`. Options must be JSON-compatible, so JavaScript formatter functions cannot pass through the bridge. Read `ready` / `errorString`, use methods such as `setOption()` and `dispatchAction()`, and handle `clicked`, `legendSelected`, and `dataZoomed`.

If ECharts rejects an option, call `clear()` to recover with an empty chart or `setOption(validOption)` to supply a replacement. Wait for `ready` before sending chart actions.

Use the Qt WebEngine Quick module from the same Kit as your application. Add this block after the Qt headers in the `main.cpp` from section 3.2.

```cpp
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
#include <QtWebEngineQuick/qtwebenginequickglobal.h>
#else
#include <QtWebEngine/qtwebengineglobal.h>
#endif
```

Initialize the module in `main()` immediately before constructing `QGuiApplication`.

```cpp
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
    QtWebEngineQuick::initialize();
#else
    QtWebEngine::initialize();
#endif
    QGuiApplication app(argc, argv);
```

Add the following block after `add_executable(MyEuiApp ...)` in the application's `CMakeLists.txt`.

```cmake
if(QT_VERSION_MAJOR EQUAL 6)
    find_package(Qt6 REQUIRED COMPONENTS WebEngineQuick WebChannel)
    target_link_libraries(MyEuiApp PRIVATE Qt6::WebEngineQuick Qt6::WebChannel)
else()
    find_package(Qt5 5.15 REQUIRED COMPONENTS WebEngine WebChannel)
    target_link_libraries(MyEuiApp PRIVATE Qt5::WebEngine Qt5::WebChannel)
endif()
```

The Gallery uses this startup sequence. For deployment, include the matching `QtWebEngineProcess`, Qt WebEngine resources, locales and QML imports with the application. [Gallery entry point](../example/src/main.cpp) · [Qt WebEngine deployment guide](https://doc.qt.io/qt-6/qtwebengine-deploying.html)

With `QT_QUICK_BACKEND=software`, `EECharts` displays the unavailable message. To use interactive charts, run with a graphics-backed Qt Quick scene graph and check `failed(message)` or `errorString` if the renderer exits. On Windows, `QT_OPENGL=software` selects a software OpenGL implementation.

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

Version `1.3.0` introduced 26 public types, including ECompare, EScheduler, ETaskBoard and ETextEditor, plus password rules, transfer drag/reordering, dynamic dialogs, pointer-positioned context menus, image thumbnails/flip/save and tag avatars. That version added 149 runnable Gallery scenarios and localized property documentation. See the [component and interaction reference](primevue-completion.md) for models, methods and scope.

### 4.10 Bundled image examples in 1.3.1

Avatar, carousel, image preview, upload, image comparison, and visual effect examples use local images bundled with the Gallery, without downloading remote sample images. Preview thumbnails load only when the preview is open and thumbnails are enabled; the error example runs only when requested.

URLs under `qrc:/example/images/gallery/...` belong to Gallery resources. When copying an example into your application, replace them with your own local or qrc URLs and declare those images in your application's resource file. Image components do not require copying all Gallery images. See the [image asset notes](../assets/images/gallery/README.md) for sources and licensing.

Use `downloadPreview(fileUrl)` on `EImage` or `EImageViewer` to save the original image. You can pass the file URL returned by the save picker. During a network download, `downloadBusy` is `true`. The file is ready to read when `downloaded` is emitted. A failed download emits `downloadFailed`, preserves the existing file, and allows a retry.

![EUI 1.4.1 image examples using bundled local assets](screenshots/1.4.1/image-en.png)


## 5. Learn components with the Gallery

The Gallery offers category navigation and name search on the left; `Ctrl+K` focuses search. The upper-right controls change language and theme. Component pages contain interactive examples, source actions, and API documentation below the examples.

In the `EBacktop` example, switch to list B and click the back-to-top button. List A keeps its scroll position. Switch again to control list A.

In the `EMediaPlayer` error example, select **Load a missing file**, then clear the address. The duration returns to zero and the error disappears. Enter a playable media URL to load a new source.

Edit and run QML directly on the website’s component pages. Search `EIcon` by name, for example `EIcons.arrow`. The online table uses sample avatars and keeps column layout changes in the current preview. File and folder pickers, uploads, media playback and `EECharts` require a desktop environment. Their pages provide source code and instructions.

![Button source panel showing interactive controls, expanded QML, and a copy-source action](screenshots/1.4.1/source-en.png)

Recommended workflow:

1. Search for a control such as `EInput` and try the interaction in its preview.
2. Expand the relevant source card to inspect its model, properties, and event handlers.
3. Copy the source into an existing window and adjust layout and business text.
4. Read the API section for defaults, signal parameters, and method purposes.
5. Implement and verify your application's models, submission logic, and network requests.

### Gallery software updates

Gallery checks for new versions at startup. Open the update panel from the top bar to view version information. When an update is available, select **Update now** to download and install it while following progress in the panel. Gallery restarts after updating and retains your language, theme, and user settings. Select **Retry check** after a network error.

Updating requires write access to the installation directory and sufficient free space. If an in-place update is unavailable, download a package for your system and architecture from [GitHub Releases](https://github.com/lihechuan/EUI/releases).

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

Aggregate functions ignore empty cells and nonnumeric text in references. If A1 is empty, A2 contains text and A3 contains 6, `=COUNT(A1:A3)` returns 1. `ROUND` rounds ties away from zero. For example, `=ROUND(-1.005, 2)` returns -1.01.

**Format and platform support**

- `EDocumentEditor` reads and writes DOCX paragraphs, basic text styles, headers, footers and rectangular tables. Cells can span rows and columns and hold multiple paragraphs and line breaks. Export uses equal columns and a uniform border. Tables share a limit of 10,000 grid cells per document, with up to 63 columns per table. Nested tables, irregular spans, images and numbering can lose detail. Check `partialImport` and save a separate copy if warned. Saving an unsupported table structure fails without replacing the existing file. Check pagination in `EPrintPreview` before exporting PDF.
- `EFileExplorer` provides read-only access under a root selected by the application. Use local file URLs. `ESystemTrayIcon` requires a desktop with a system tray.
- `EBarcode` defaults to EAN-13. Use `format` to choose `EAN-13`, `EAN-8` or `UPC-A`. Enter 12, 7 or 11 digits respectively to compute the check digit, or supply the full code to validate it. Use a string to keep leading zeros. `ESignature` exports an image of handwritten strokes.
- `EEquation` supports scripts, fractions, indexed roots, Greek letters, common functions and relations. Try `\sqrt[3]{x}`, `\bar{y}`, `\underline{z}` and `\text{m/s}`. Write each backslash as `\\` in QML or C++ string literals. The contents of `\text` must be plain text without braces or backslashes. Check `errorString` for unsupported TeX commands.
- `ELottie` plays solid, shape and null layers with keyframes and up to 32 parent transforms. Each layer can use one closed, opaque, non-inverted static additive mask. Animated masks, track mattes and effects are unsupported. Loading fails for a missing parent or reference cycle.
- `EMapView` displays local GeoJSON points, lines, polygons, their multi-geometries, `FeatureCollection` and `GeometryCollection`. Coordinates are longitude first. Point labels use `properties.label` and fall back to `properties.name`. Read the properties via `markerClicked`. Hiding a layer also hides its markers. No online tiles are requested.
- `EPdfViewer` prefers Qt PDF and falls back to Qt WebEngine. The built-in Qt 5 WebEngine reader has limited page navigation and zoom. Install matching Qt PDF development files and the Qt WebEngine QML module.

## 6. Troubleshooting

| Symptom | What to check |
| --- | --- |
| `module "EUI" is not installed` | Does the import path point to the parent of the complete `EUI/` directory? Is `qmldir` present? |
| Plugin loading fails or a DLL is missing | Match Qt version, architecture, compiler, and Debug/Release; check that plugin dependencies and the Qt runtime are available |
| Theme or utilities are missing after copying QML | Copy the complete generated module, including the compiled plugin |
| `cl`, `ninja`, or Qt cannot be found | Use Developer PowerShell, check PATH, and correct `CMAKE_PREFIX_PATH` |
| Changing a table/tree array does not refresh the UI | Assign a new `model` array instead of mutating a plain JavaScript array in place |
| Business text does not change with the language | `ELocale` manages built-in text; add your own localization bindings for business `text` / `label` |
| Selected files are not uploaded | Selection does not send files by default; configure `action` and call an upload method or enable `autoUpload` |
| `EECharts` reports an unsupported software backend | Remove `QT_QUICK_BACKEND=software`, then check host initialization, graphics, and WebEngine modules |
| Brand icons or video do not display | Check the SVG plugin or Multimedia backend and supported media formats |
