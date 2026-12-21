# EUI-QtWidgets usage guide

English · [简体中文](guide.zh-CN.md) · [Project overview](../README.md) · [Component index](component-alignment.en.md) · [Changelog](../CHANGELOG.md)

## 1. Prerequisites

Use C++17, CMake 3.20+, Ninja, and a desktop Qt Kit. Qt 5.15 and Qt 6 are supported. Match the compiler and architecture to the Kit.

Widgets, Network, and PrintSupport are required. The default build also uses WebEngineWidgets and WebChannel for Apache ECharts and MultimediaWidgets for media playback. The library and Gallery run without a QML engine or the original EUI plugin.

## 2. Build the library

Run these commands from the repository root in a Windows developer PowerShell with your Qt Kit path. If you used the [minimal build](../README.md#build-the-gallery), use a fresh build directory or explicitly set both optional modules to `ON` to replace the cached settings.

```powershell
$qtKit = 'D:/Qt/your-desktop-kit'
$env:PATH = "$qtKit/bin;" + $env:PATH
cmake -S . -B build/local -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit"
cmake --build build/local --parallel
```

This builds the `EUIWidgets` static library and the Gallery at `bin/Release/example.exe`. Set `-DCMAKE_RUNTIME_OUTPUT_DIRECTORY=...` to separate executable directories when building multiple Qt versions.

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

## 3. Application integration

For a source build, place the repository under `third_party/EUI-QtWidgets` and use the [sample main.cpp](../example/integration/main.cpp). Configure the optional modules in the parent build.

```cmake
cmake_minimum_required(VERSION 3.20)
project(MyApp LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
add_subdirectory(third_party/EUI-QtWidgets)
add_executable(MyApp main.cpp)
target_link_libraries(MyApp PRIVATE EUI::Widgets)
```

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

Call `ETheme::instance()->apply()` after application creation. Use `setDark(true)` for dark mode or `setPrimary(QColor(...))` for the primary color. `EThemeSwitch` toggles the application theme.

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

`ETable` accepts column keys and `QVariantList` rows, with native selection, sorting, and cell editing. Task boards use `{key,title,status}` records. Scheduling uses `{key,title,start,end}` records with `QDateTime` values. Duplicate keys, invalid statuses, and invalid time ranges are rejected.

When you configure a row key with `ETable::setRowKey()`, `insertRows()` and imports in `append` mode require a unique key for each new row, including children. A missing key or a duplicate within the batch or existing rows rejects the entire batch.

`ETable::removeRows(keys)` removes each matching row once per call. Duplicate or unknown keys leave other rows untouched. Selecting both a parent and its children removes the entire parent subtree. One `undo()` restores the batch.

`ETable::exportData(url, options)` exports to a local file. Supported `type` values are `csv` (default), `tsv`, `txt`, `json`, `matrix`, `html`, and `xml`. An unsupported format returns `false` and preserves the destination. A successful export of an empty table can produce a zero-byte file.

For table imports, exports, and PDF output, build the local file URL with `QUrl::fromLocalFile(path)`. This encodes a literal `#` in the file name. A `file:` URL with a query or fragment is rejected, leaving the file and table data unchanged.

Call `ETimeSelect::setEditable(true)` to allow typing. Press Enter or move focus away to confirm a time in `timeOptions()`. An unavailable time restores the previous value and leaves the list unchanged. Use `setFormat()` to change the label. Selected values from `value()` use `HH:mm`.

Use `ESwitch::setActiveValue()` and `setInactiveValue()` to map the on and off states to your model's values. Changing the mapping preserves the checked state. The switch emits `valueChanged` only when the current `value()` changes.

Use `setBeforeChange()` for a synchronous check. Returning `false` keeps the previous value. For an asynchronous check, use `setAsyncBeforeChange()` and call the supplied `done(bool)` when the check finishes. Only the first result is applied. Changing the state with `setValue()` or `setChecked()`, changing either mapping, replacing the callback, disabling the switch, or calling `setLoading(false)` cancels the request. Late results are ignored. If the callback throws, the switch clears its loading state and emits `changeRejected(message)` so the user can retry.

Give each row a unique key in `ETransfer::setData()`. The number `1` and the string `"1"` are different keys. Refreshing rows or calling `setValue()` keeps check marks only for enabled rows that remain on the same side. Reordering keeps selected keys that have yet to load in their original positions. The `moved` signal lists each key that actually moved once. An empty move emits neither `moved` nor `changed`.

For custom fields, call `setProps({{"key", "id"}, {"label", "name"}, {"disabled", "locked"}})` before or after passing the rows. Changing the mapping applies the new key to the original data. Rows without that key stay hidden and only the first row for each key appears. Call `setProps({})` to restore the default fields.

Use `setFilterMethod()` to filter both lists by the search text and the original row. A predicate that throws hides that row. Pass `{}` to restore the default case-insensitive label search. If the predicate changes the data or replaces itself, both lists refresh once. Further changes during that pass take effect on the next refresh. Titles set with `setTitles()` survive language changes.

For `EUpload`, set the HTTP(S) endpoint with `setAction()` and add local files with `addFiles()`. Use `submit()` to send all pending and failed files or `upload(index)` to retry one file. The `succeeded` and `failed` signals provide the local path and result.

With `setAutoUpload(true)`, files added during an upload join the queue. If the callback installed by `setBeforeUpload()` returns `false`, that file stays in the list and subsequent files proceed. Use `abortFile(index)` to cancel one file or `abort()` to stop the entire queue.

Call `clearFiles({"success"})` in a `succeeded` handler to remove completed files while the remaining uploads continue. If a custom request's cancellation callback adds or removes files, the upload control preserves those changes.

With `addDirectories()`, `relativePath` is relative to the selected directory. Selecting `photos` gives `2026/a.jpg` for `photos/2026/a.jpg`. Local file and directory URLs must omit queries and fragments.

`EAnimation::effects()` returns 83 preset names. Use `play(widget, "fadeIn", 450)` and `stop(widget)`. Drawing transforms leave layout geometry intact. QWidget allows one graphics effect at a time; animation returns a null pointer and preserves an existing effect such as a shadow.

### Text and typography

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

### Button content and loading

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

### Save the original image

For `EImage` and `EImageViewer`, pass a local path or `QUrl::fromLocalFile(path).toString()` to `downloadPreview(destination)`. Check `downloadBusy()` during a network download. The file is ready to read when `downloaded` is emitted. A failed download emits `downloadFailed`, preserves the existing file, and allows a retry.

### Inherited configuration and application services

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

Run `example` and search by Chinese, English, or type name. The top right controls switch language and theme. Examples include C++ usage and the component's public declarations; inherited QWidget APIs are documented by Qt.

All 152 pages provide grouped examples, with 872 cases covering C++ counterparts of the reference static and dynamic examples. Source panels start collapsed: choose Show source to inspect C++, or copy it directly. See the migration status for verification coverage.

```powershell
& ./bin/Release/example.exe --language zh --component ETable
& ./bin/Release/example.exe --language en --dark --component ETaskBoard
```

Use `--screenshot <file.png>` or `--render-all <directory>` for hidden-window rendering. On Windows, `QT_QPA_PLATFORM=windows` uses system fonts; `offscreen` requires a valid font directory.

Open the root `CMakeLists.txt` in Qt Creator, choose `example` as the run target, and optionally set `--language en` as the arguments. The project uses C++ and Qt Widgets.

### Gallery updates

Check for updates uses GitHub release metadata and displays status/progress. It downloads matching Widgets portable packages, verifies SHA-256, stages files, and restarts; missing startup acknowledgement triggers rollback. Assets must use `EUI-QtWidgets-Gallery-VERSION-PLATFORM-ARCH-qtMAJOR-portable.zip`. Windows packages require the root directory `EUI-QtWidgets-Gallery`, executable `EUI-QtWidgets-Gallery.exe`, matching Qt runtime libraries, `platforms/qwindows.dll`, and `qt.conf`. Development output directories are protected from in-place update. Original QML Gallery packages are excluded.

Version 1.4.1 is distributed as source for Qt Widgets. To update a source build, update your checkout and rebuild it. The updater currently checks the [main EUI releases](https://github.com/lihechuan/EUI/releases) for Widgets-specific packages. The QML Gallery downloads cannot update this edition.

## 6. Troubleshooting

- Missing Qt module: install it or disable the corresponding optional module above.
- Missing DLL or platform plugin: prepend the matching Kit's `bin` to PATH; use its `windeployqt` / `macdeployqt` when deploying.
- Mixed Qt 5 / Qt 6: use separate build directories, executable directories, and runtime environments.
- If CMake cannot find `EUIQtWidgets`, check that the SDK prefix contains `lib/cmake/EUIQtWidgets/EUIQtWidgetsConfig.cmake`. Pass the SDK prefix and Qt Kit together in `CMAKE_PREFIX_PATH`.
- QML properties cannot be used directly: this edition exposes C++ / QWidget APIs. See the [migration status](migration.en.md).
