# EUI-QtWidgets Usage Guide

[简体中文](guide.zh-CN.md) | English · [Back to the project](../README.md)

Link `EUI::Widgets` with CMake and create the components in a C++ Qt Widgets application.

| Goal | Follow in order | Success looks like |
| --- | --- | --- |
| Try existing components | [Download the Gallery](https://github.com/lihechuan/EUI-QtWidgets/releases) → [Use the Gallery](#5-use-the-gallery) | You can try a component and view its C++ source |
| Create an application | [Prerequisites](#1-prerequisites) → [Click counter](../README.md#use-in-your-application) | Each click increases the number on the button |
| Share a library across projects | [Build the library](#2-build-the-library) → [Application integration](#3-application-integration) | The standalone example uses the installed SDK and displays a Save button |

See the [component index](component-alignment.en.md) for C++ declarations and the [changelog](../CHANGELOG.md) for version history.

## Contents

- [1. Prerequisites](#1-prerequisites)
- [2. Build the library](#2-build-the-library)
- [3. Application integration](#3-application-integration)
- [4. Themes, forms, and common features](#4-themes-forms-and-common-features)
- [5. Use the Gallery](#5-use-the-gallery)
- [6. Troubleshooting](#6-troubleshooting)

## 1. Prerequisites

### 1.1 Install the tools and select a Qt Kit

Use C++17, CMake 3.20+, Ninja, and a desktop Qt Kit. Qt 5.15 and Qt 6 are supported. Match the compiler and architecture to the Kit.

Widgets, Network, and PrintSupport are required. The default build also uses WebEngineWidgets and WebChannel for Apache ECharts and MultimediaWidgets for media playback. The library and Gallery run without a QML engine or the original EUI plugin.

On Windows, open a Visual Studio developer PowerShell matching the Qt Kit. Use Qt 5.15.2 with MSVC 2019 or Qt 6.8.3 with MSVC 2022 for a full build. On macOS, install the Xcode command line tools and the Qt 6.8.3 macOS Kit. To try the components, [download the Gallery](https://github.com/lihechuan/EUI-QtWidgets/releases) and skip to [Use the Gallery](#5-use-the-gallery).

### 1.2 Get the source

```sh
git clone https://github.com/lihechuan/EUI-QtWidgets.git
cd EUI-QtWidgets
```

If you downloaded the source ZIP, extract it and open the directory with the top-level `CMakeLists.txt`. Run the following commands there.

## 2. Build the library

### 2.1 Try the Gallery

Run these commands from the repository root in a Windows developer PowerShell with your Qt Kit path. If you used the [minimal build](../README.md#build-from-source), use a fresh build directory or explicitly set both optional modules to `ON` to replace the cached settings.

```powershell
$qtKit = 'D:/Qt/your-desktop-kit'
$env:PATH = "$qtKit/bin;" + $env:PATH
cmake -S . -B build/local -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit"
cmake --build build/local --parallel
```

This builds the `EUIWidgets` static library and the Gallery at `bin/Release/example.exe`. Set `-DCMAKE_RUNTIME_OUTPUT_DIRECTORY=...` to separate executable directories when building multiple Qt versions.

In the same terminal, run `& ./bin/Release/example.exe --language en --component ETable` to check the table page.

On macOS, replace the value of `qtKit` with your Kit directory.

```sh
qtKit="$HOME/Qt/6.8.3/macos"
cmake -S . -B build/mac -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$qtKit"
cmake --build build/mac --target example --parallel
./bin/Release/example.app/Contents/MacOS/example --language en --component ETable
```

### 2.2 Build options

| Option | Default | Purpose |
| --- | --- | --- |
| `EUI_BUILD_EXAMPLES` | ON standalone, OFF with `add_subdirectory` | Build the Gallery |
| `EUI_WITH_WEBENGINE` | ON | Build Apache ECharts; disabled builds show a module notice in that widget |
| `EUI_WITH_MULTIMEDIA` | ON | Build the media player; disabled builds show a module notice in that widget |

To build only the static library with the three required Qt modules, use a separate build directory.

```powershell
cmake -S . -B build/core -G Ninja -DCMAKE_BUILD_TYPE=Release `
    "-DCMAKE_PREFIX_PATH=$qtKit" -DEUI_BUILD_EXAMPLES=OFF `
    -DEUI_WITH_WEBENGINE=OFF -DEUI_WITH_MULTIMEDIA=OFF
cmake --build build/core --target EUIWidgets --parallel
```

For an `EECharts` widget, `available()` reports whether this build includes WebEngine. Wait for `ready()` before dispatching chart actions. If ECharts rejects an option, `failed(message)` reports the error. Call `clear()` to recover with an empty chart or `setOption(validOption)` to supply a replacement.

### 2.3 Open in Qt Creator

Open the root `CMakeLists.txt` in Qt Creator, choose `example` as the run target, and optionally set `--language en` as the arguments. The project uses C++ and Qt Widgets.

### 2.4 Resources and desktop packaging

The build embeds library and Gallery resources from `source/eui.qrc` and `example/example.qrc`. Rebuild after changing fonts, images, or example data. Gallery installers and portable archives include the Qt runtime. For development, install the static library and headers as described in the next chapter. See the [release process](release-process.en.md) to package the Gallery.

## 3. Application integration

### 3.1 Add the source tree

For a source build, place the repository under `third_party/EUI-QtWidgets` and use the [sample main.cpp](../example/integration/main.cpp). Configure the optional modules in the parent build.

```cmake
cmake_minimum_required(VERSION 3.20)
project(MyApp LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
add_subdirectory(third_party/EUI-QtWidgets)
add_executable(MyApp main.cpp)
target_link_libraries(MyApp PRIVATE EUI::Widgets)
```

### 3.2 Install and test the SDK

To reuse an installed SDK, replace the `add_subdirectory` line with `find_package(EUIQtWidgets CONFIG REQUIRED)`. Keep the same `EUI::Widgets` target. Build the [standalone consumer](../example/integration/CMakeLists.txt) to verify the installation. To install the core-only library, substitute `build/core` for `build/local`.

```powershell
$sdk = "$PWD/build/sdk"
cmake --install build/local --prefix "$sdk"
cmake -S example/integration -B build/consumer -G Ninja -DCMAKE_BUILD_TYPE=Release `
    "-DCMAKE_PREFIX_PATH=$qtKit;$sdk"
cmake --build build/consumer
& ./build/consumer/consumer.exe
```

The consumer opens a **Save** button. The SDK contains headers, the static library and CMake package files. It uses the same Qt major version and optional modules as the library build. Deploy your application's Qt runtime separately.

### 3.3 Use Debug and Release together

To install Debug and Release together, choose one SDK prefix per Qt Kit. Use a Kit with Debug libraries for a Debug build.

```powershell
$sdk = 'D:/SDK/EUI-QtWidgets-your-kit'
cmake -S . -B build/multi -G "Ninja Multi-Config" "-DCMAKE_PREFIX_PATH=$qtKit" -DEUI_BUILD_EXAMPLES=OFF
foreach ($config in 'Release', 'Debug') {
    cmake --build build/multi --config $config
    cmake --install build/multi --config $config --prefix $sdk
}
cmake -S example/integration -B build/consumer-multi -G "Ninja Multi-Config" `
    "-DCMAKE_PREFIX_PATH=$qtKit;$sdk"
cmake --build build/consumer-multi --config Debug
```

The imported target `EUI::Widgets` selects the archive for the consumer configuration. The Release archive is installed directly in the library directory. Other named configurations use their own subdirectories. CMake uses Release when the requested configuration has no installed archive and Release is available. With MSVC, the SDK installs the compiler-generated PDB alongside its archive when available.

Include `<EUI.h>` for all components, or individual headers such as `<EButton.h>`. Types use the `EUI` namespace and QWidget ownership and Qt signals. Let layouts manage widget geometry rather than changing positions manually.

## 4. Themes, forms, and common features

### 4.1 Themes and forms

Call `ETheme::instance()->apply()` after application creation. Use `setDark(true)` for dark mode or `setPrimary(QColor(...))` for the primary color. `EThemeSwitch` toggles the application theme.

Add a required field to a form and validate it when the user selects Save. Here `parent` is the page widget and `saveButton` is its button.

```cpp
auto *form = new EUI::EForm(parent);
auto *field = new EUI::EFormItem(form);
field->setField("name", "Name", new EUI::EInput(field));
field->setRequired(true);
form->addField(field);
QObject::connect(saveButton, &QPushButton::clicked, form, &EUI::EForm::submit);
QObject::connect(form, &EUI::EForm::submitted, form,
    [](bool valid, const QVariantMap &model) { /* Save after validation */ });
```

### 4.2 Tables, boards, and scheduling

`ETable` accepts column keys and `QVariantList` rows, with native selection, sorting, and cell editing. Task boards use `{key,title,status}` records. Scheduling uses `{key,title,start,end}` records with `QDateTime` values. Duplicate keys, invalid statuses, and invalid time ranges are rejected.

When you configure a row key with `ETable::setRowKey()`, `insertRows()` and imports in `append` mode require a unique key for each new row, including children. A missing key or a duplicate within the batch or existing rows rejects the entire batch.

`ETable::removeRows(keys)` removes each matching row once per call. Duplicate or unknown keys leave other rows untouched. Selecting both a parent and its children removes the entire parent subtree. One `undo()` restores the batch.

`ETable::exportData(url, options)` exports to a local file. Supported `type` values are `csv` (default), `tsv`, `txt`, `json`, `matrix`, `html`, and `xml`. An unsupported format returns `false` and preserves the destination. A successful export of an empty table can produce a zero-byte file.

For table imports, exports, and PDF output, build the local file URL with `QUrl::fromLocalFile(path)`. This encodes a literal `#` in the file name. A `file:` URL with a query or fragment is rejected, leaving the file and table data unchanged.

### 4.3 Spin boxes, time selection, switches, and transfers

Moving an `ESpinBox` prefix widget to the suffix slot, or back again, reserves space only at its new position. To remove the widget or spin box during a `ParentChange`, `Show` or `Hide` callback, use `deleteLater()` so Qt can finish dispatching the event.

Call `ETimeSelect::setEditable(true)` to allow typing. Press Enter or move focus away to confirm a time in `timeOptions()`. An unavailable time restores the previous value and leaves the list unchanged. Use `setFormat()` to change the label. Selected values from `value()` use `HH:mm`.

Use `ESwitch::setActiveValue()` and `setInactiveValue()` to map the on and off states to your model's values. Changing the mapping preserves the checked state. The switch emits `valueChanged` only when the current `value()` changes.

Use `setBeforeChange()` for a synchronous check. Returning `false` keeps the previous value. For an asynchronous check, use `setAsyncBeforeChange()` and call the supplied `done(bool)` when the check finishes. Only the first result is applied. Changing the state with `setValue()` or `setChecked()`, changing either mapping, replacing the callback, disabling the switch, or calling `setLoading(false)` cancels the request. Late results are ignored. If the callback throws, the switch clears its loading state and emits `changeRejected(message)` so the user can retry.

Give each row a unique key in `ETransfer::setData()`. The number `1` and the string `"1"` are different keys. Refreshing rows or calling `setValue()` keeps check marks only for enabled rows that remain on the same side. Reordering keeps selected keys that have yet to load in their original positions. The `moved` signal lists each key that actually moved once. An empty move emits neither `moved` nor `changed`.

For custom fields, call `setProps({{"key", "id"}, {"label", "name"}, {"disabled", "locked"}})` before or after passing the rows. Changing the mapping applies the new key to the original data. Rows without that key stay hidden and only the first row for each key appears. Call `setProps({})` to restore the default fields.

Use `setFilterMethod()` to filter both lists by the search text and the original row. A predicate that throws hides that row. Pass `{}` to restore the default case-insensitive label search. If the predicate changes the data or replaces itself, both lists refresh once. Further changes during that pass take effect on the next refresh. Titles set with `setTitles()` survive language changes.

### 4.4 File uploads

For `EUpload`, set the HTTP(S) endpoint with `setAction()` and add local files with `addFiles()`. Use `submit()` to send all pending and failed files or `upload(index)` to retry one file. The `succeeded` and `failed` signals provide the local path and result.

With `setAutoUpload(true)`, files added during an upload join the queue. If the callback installed by `setBeforeUpload()` returns `false`, that file stays in the list and subsequent files proceed. Use `abortFile(index)` to cancel one file or `abort()` to stop the entire queue.

Call `clearFiles({"success"})` in a `succeeded` handler to remove completed files while the remaining uploads continue. If a custom request's cancellation callback adds or removes files, the upload control preserves those changes.

With `addDirectories()`, `relativePath` is relative to the selected directory. Selecting `photos` gives `2026/a.jpg` for `photos/2026/a.jpg`. Local file and directory URLs must omit queries and fragments.

### 4.5 Choosing a chart

Use the native `EChart` for line, bar, or area charts. Pass a container widget as `parent` and add the chart to its layout.

```cpp
auto *chart = new EUI::EChart(parent);
chart->setType(EUI::EChart::Line);
chart->setModel({12, 18, 15, 24, 28});
parent->layout()->addWidget(chart);
```

For mixed, Sankey, sunburst, or heatmap charts, use `EECharts` with WebEngineWidgets and WebChannel. Open Apache ECharts in the Gallery, select a chart type, and expand its source to see the corresponding `QJsonObject` option.

### 4.6 Animation

`EAnimation::effects()` returns 83 preset names. Use `play(widget, "fadeIn", 450)` and `stop(widget)`. Drawing transforms leave layout geometry intact. QWidget allows one graphics effect at a time; animation returns a null pointer and preserves an existing effect such as a shadow.

### 4.7 Text and typography

Default text follows the original Gallery's font selection: on Windows it prefers Microsoft YaHei UI, then Microsoft YaHei, then Segoe UI, and otherwise uses the system interface font. The global stylesheet preserves the family, pixel size, and weight supplied through `setFont()`. `EText::setSize()` uses 12px for Small and 14px for Medium and Large. `ETypography::setLevel()` matches the original heading levels; `setHeading()` remains available.

```cpp
auto *text = new EUI::EText(QStringLiteral("Make information easy to read"), parent);
auto font = text->font();
font.setPixelSize(26);
font.setWeight(QFont::DemiBold);
text->setFont(font);
text->setWordWrap(true);
text->setLineHeight(1.6);
text->setLineClamp(2);

auto *status = new EUI::EText(QStringLiteral("Operation succeeded"), parent);
status->setType("success");
```

`setTruncated(true)` enables single-line end elision. `setLineClamp(n)` limits visible lines and elides the final line. `setLineClamp(0)` removes the limit and disables wrapping; call `setWordWrap(true)` afterwards for ordinary wrapping. Semantic colors include primary, success, warning, danger, and info; use `setColor()` for a custom color. Enable rich text with `setTextFormat(Qt::RichText)`.

### 4.8 Button content and loading

`setAutoInsertSpace(true)` inserts a space only when the label contains exactly two Chinese characters. `text()` retains the input; `displayText()` returns the displayed label. `setLink(true)` enables the button's link appearance. `setIconContent()` takes ownership of a custom QWidget icon and deletes the previous content when replaced or cleared; use `setIconSource()` for an ordinary icon.

```cpp
auto *button = new EUI::EButton(QStringLiteral("Save"), parent);
button->setAutoInsertSpace(true);
button->setLeftIcon(true);
auto *icon = new EUI::EIcon(button);
icon->setIconSize(16);
icon->setIconSource(int(EUI::EIcons::IconType::CHECK));
button->setIconContent(icon);
button->setLoadingIconSource(int(EUI::EIcons::IconType::ARROW_ROTATE_RIGHT));
button->setDuration(2600);
button->setLoading(true);
```

Loading blocks pointer and keyboard activation; `setLoading(false)` restores custom icon content. The default spinner follows the original arc-growth and rotation curves; `setStrokeWidth()` adjusts its stroke. `setProgress()` controls the bottom progress bar, hidden for negative values.

### 4.9 Save the original image

Search for `EImage` in the Gallery and click an image in the example to open its preview.

![Image loading and preview examples in the Qt Widgets Gallery](screenshots/1.5.0/image-en.png)

For `EImage` and `EImageViewer`, pass a local path or `QUrl::fromLocalFile(path).toString()` to `downloadPreview(destination)`. Check `downloadBusy()` during a network download. The file is ready to read when `downloaded` is emitted. A failed download emits `downloadFailed`, preserves the existing file, and allows a retry.

### 4.10 Inherited configuration and application services

`EConfigProvider` resolves configuration along QObject parents, with explicit local settings taking priority. `setLocale()` accepts a language name or `{name, texts}` map. Default labels use the reference Chinese/English catalogs. Controls support dynamic provider changes and reparenting; some policies are resolved when an operation runs.

```cpp
auto *app = new EUI::EApp(parent);
app->setControlSize(EUI::ESize::Small);
app->setLocale(QStringLiteral("en"));
app->setLinkDefaults({{"type", "primary"}, {"underline", "always"}});
app->setTableDefaults({{"showOverflowTooltip", true}, {"tooltipEffect", "light"}});
app->setMessageConfig({{"duration", 1500}, {"grouping", true}, {"max", 3}});
app->setDialogConfig({{"draggable", true}, {"alignCenter", true}});
app->message()->open(QStringLiteral("Saved"));
app->modal()->confirm(QStringLiteral("Continue?"), QStringLiteral("Confirm"));
```

`useApp()` returns the current `EApp`. `message()`, `notification()`, `modal()`, and `dialog()` return services owned by that application. `setValueOnClear()`, `setEmptyValues()`, and `setZIndex()` provide shared defaults; explicit control settings override inherited values.

## 5. Use the Gallery

### 5.1 Explore components and examples

Open **EUI Qt Widgets Gallery** from the Start menu or Applications. For the Windows portable build, run `EUI-QtWidgets-Gallery.exe` in the extracted folder. On macOS, copy `EUI Qt Widgets Gallery.app` to Applications before opening it.

Search by Chinese, English, or type name. The top right controls switch language and theme. Examples include C++ usage and the component's public declarations; inherited QWidget APIs are documented by Qt.

In the `EBacktop` example, switch to list B and click the back-to-top button. List A keeps its scroll position. Switch again to control list A.

In the `EMediaPlayer` error example, select **Load a missing file**, then clear the address. The duration returns to zero and the error disappears. Enter a playable media URL to load a new source.

Gallery v1.5.0 includes 1,136 interactive C++ examples across 204 component pages. To use a button example in your own application, follow these steps.

1. Search for `EButton` and compare the button styles under **Basic usage**.
2. Select **Show source** below the preview to see the C++ calls for each style.
3. Select **Copy source**, paste the code into your window, and replace the parent widget and button labels.
4. Check the API at the bottom of the page and connect the button's `clicked` signal to your handler.

![Expanded C++ source panel and Copy source action on the Button page](screenshots/1.5.0/source-en.png)

See the [feature screenshots](screenshots/README.md) for other examples in both themes and the [migration notes](migration.en.md) for verification coverage.

### 5.2 Open an example from a source build

```powershell
& ./bin/Release/example.exe --language zh --component ETable
& ./bin/Release/example.exe --language en --dark --component ETaskBoard
```

Use `--screenshot <file.png>` or `--render-all <directory>` for hidden-window rendering. On Windows, `QT_QPA_PLATFORM=windows` uses system fonts; `offscreen` requires a valid font directory.

### Gallery updates

Select **Check for updates** at the top right. The Gallery checks [EUI-QtWidgets releases](https://github.com/lihechuan/EUI-QtWidgets/releases) for a portable package matching the system, architecture, and Qt major version. It verifies the download against `SHA256SUMS.txt` and stages the files in a temporary folder. Keep the parent directory writable. If the new process fails to confirm startup, the updater rolls back.

For a source build, update the checkout and rebuild. See the [release process](release-process.en.md) for installer and ZIP layouts.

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

- Call `EColorPicker::setGradientEnabled(true)`, then pass at least two stops to `setGradient(stops, angle)`. Each stop has a `color` and a `position` between 0 and 1.
- Call `setAnimated(true)`, `setStartValue(0)` and `setDuration(600)` on `EStatistic` before changing its value. Durations are in milliseconds.
- Use `setArc(true)` on `EFloatButtonGroup`. Adjust the radius, starting angle and sweep with `setArcRadius`, `setStartAngle` and `setSpanAngle`.
- Use `setGradientColors({"#409eff", "#67c23a"})` for a single-line `EText` heading. An empty list restores the original color.

**Try cell recalculation**

Create a sheet with an existing QWidget parent. B1 initially displays 42. Change A1 to 8 to see B1 update to 56.

```cpp
#include <EUI.h>

auto *sheet = new EUI::ESpreadsheet(parent);
sheet->setCell("A1", 6);
sheet->setCell("A2", 7);
sheet->setCell("B1", "=A1*A2");
const double total = sheet->cellValue("B1").toDouble();
```

Use A1 cell addresses. To read a cell on another sheet, enter `=Sheet1!B1`. To sum a range, enter `=SUM(Sheet1!A1:A3)`. Enclose a sheet name containing spaces in single quotes, as in `=SUM('Q1 Orders'!B2:B8)`. Double any single quote within a sheet name. Formulas support arithmetic, parentheses, `SUM`, `AVERAGE`, `MIN`, `MAX`, `COUNT`, `PRODUCT`, `MEDIAN`, `ABS`, `SQRT` and `ROUND`. References also accept `$A$1`, `A$1` and `$A1`. For example, `=ROUND(MEDIAN(A1:A5), 2)` rounds the median to two decimal places. The second argument of `ROUND` must be an integer from -15 to 15. Negative values round to tens, hundreds and higher places. Circular references produce `#CYCLE!` and the evaluation budget produces `#LIMIT!` when exceeded.

**Format and platform support**

- `EDocumentEditor` reads and writes DOCX paragraphs, basic text styles, headers, footers and rectangular tables. Cells can span rows and columns and hold multiple paragraphs and line breaks. Export uses equal columns and a uniform border. Tables share a limit of 10,000 grid cells per document, with up to 63 columns per table. Nested tables, irregular spans, images and numbering can lose detail. Check `partialImport` and save a separate copy if warned. Saving an unsupported table structure fails without replacing the existing file. Check pagination in `EPrintPreview` before exporting PDF.
- `EFileExplorer` provides read-only access under a root selected by the application. Use local file URLs. `ESystemTrayIcon` requires a desktop with a system tray.
- `EBarcode` defaults to EAN-13. Use `setFormat()` to choose `EAN-13`, `EAN-8` or `UPC-A`. Enter 12, 7 or 11 digits respectively to compute the check digit, or supply the full code to validate it. Use a string to keep leading zeros. `ESignature` exports an image of handwritten strokes.
- `EEquation` supports scripts, fractions, indexed roots, Greek letters, common functions and relations. Try `\sqrt[3]{x}`, `\bar{y}`, `\underline{z}` and `\text{m/s}`. Write each backslash as `\\` in QML or C++ string literals. The contents of `\text` must be plain text without braces or backslashes. Check `errorString` for unsupported TeX commands.
- `ELottie` plays solid, shape and null layers with keyframes and up to 32 parent transforms. Each layer can use one closed, opaque, non-inverted static additive mask. Animated masks, track mattes and effects are unsupported. Loading fails for a missing parent or reference cycle.
- `EMapView` displays local GeoJSON points, lines, polygons, their multi-geometries, `FeatureCollection` and `GeometryCollection`. Coordinates are longitude first. Point labels use `properties.label` and fall back to `properties.name`. Read the properties via `markerClicked`. Hiding a layer also hides its markers. No online tiles are requested.
- `EPdfViewer::supported()` reports whether a Qt PDF backend is available. Install matching Qt PDF development files and configure CMake again. DOCX read and write support requires the matching private Qt ZIP headers.

## 6. Troubleshooting

- **The downloaded app fails to start.** Extract the whole ZIP with its original directory structure. Compare the file hash with `SHA256SUMS.txt` on the release page using `Get-FileHash -Algorithm SHA256` on Windows or `shasum -a 256` on macOS.
- Missing Qt module: install it or disable the corresponding [optional module](#22-build-options).
- Missing DLL or platform plugin: prepend the matching Kit's `bin` to PATH; use its `windeployqt` / `macdeployqt` when deploying.
- Mixed Qt 5 / Qt 6: use separate build directories, executable directories, and runtime environments.
- If CMake cannot find `EUIQtWidgets`, check that the SDK prefix contains `lib/cmake/EUIQtWidgets/EUIQtWidgetsConfig.cmake`. Pass the SDK prefix and Qt Kit together in `CMAKE_PREFIX_PATH`.
- QML properties cannot be used directly: this edition exposes C++ / QWidget APIs. See the [migration status](migration.en.md).
