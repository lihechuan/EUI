# EUI-QtWidgets 使用指南

简体中文 | [English](guide.en.md) · [返回首页](README.zh-CN.md)

使用 CMake 链接 `EUI::Widgets`，即可在 C++ 应用中创建 Qt Widgets 组件。

| 目标 | 按顺序完成 | 完成标志 |
| --- | --- | --- |
| 体验已有组件 | [下载 Gallery](https://github.com/lihechuan/EUI-QtWidgets/releases) → [使用 Gallery](#5-使用-gallery) | 可以操作组件并查看 C++ 源码 |
| 创建自己的应用 | [环境准备](#1-环境准备) → [点击计数示例](README.zh-CN.md#接入自己的应用) | 每次点击，按钮上的数字加一 |
| 多个项目共用组件库 | [构建组件库](#2-构建组件库) → [接入自己的应用](#3-接入自己的应用) | 独立示例使用已安装的 SDK，运行后显示 Save 按钮 |

在[组件目录](component-alignment.zh-CN.md)中查看 C++ 声明，各版本的变化见[更新记录](../CHANGELOG.md)。

## 目录

- [1. 环境准备](#1-环境准备)
- [2. 构建组件库](#2-构建组件库)
- [3. 接入自己的应用](#3-接入自己的应用)
- [4. 主题、表单与常用功能](#4-主题表单与常用功能)
- [5. 使用 Gallery](#5-使用-gallery)
- [6. 常见问题](#6-常见问题)

## 1. 环境准备

### 1.1 安装工具并选择 Qt Kit

使用 C++17、CMake 3.20+、Ninja 和桌面 Qt Kit。支持 Qt 5.15 和 Qt 6，使用与 Qt Kit 匹配的编译器和架构。

必需模块为 Widgets、Network 和 PrintSupport。默认构建的 Apache ECharts 还需要 WebEngineWidgets 和 WebChannel，媒体播放器还需要 MultimediaWidgets。组件库和 Gallery 运行时无需加载 QML 引擎或原 EUI 插件。

Windows 下使用与 Qt Kit 匹配的 Visual Studio 开发者 PowerShell。完整构建可选用 Qt 5.15.2 MSVC 2019 或 Qt 6.8.3 MSVC 2022。在 macOS 上安装 Xcode 命令行工具与 Qt 6.8.3 的 macOS Kit。只体验组件时可直接[下载 Gallery](https://github.com/lihechuan/EUI-QtWidgets/releases)，跳到[使用 Gallery](#5-使用-gallery)。

### 1.2 获取源码

```sh
git clone https://github.com/lihechuan/EUI-QtWidgets.git
cd EUI-QtWidgets
```

从源码 ZIP 开始时，解压后进入包含根目录 `CMakeLists.txt` 的文件夹。后面的命令从这个目录执行。

## 2. 构建组件库

### 2.1 体验 Gallery

在 Windows 开发者 PowerShell 中进入仓库根目录，将 Qt Kit 路径换成实际目录。若已按[最小依赖方式](README.zh-CN.md#从源码运行)构建过 Gallery，换一个构建目录或显式将两个可选模块设为 `ON`，避免沿用缓存的关闭选项。

```powershell
$qtKit = 'D:/Qt/your-desktop-kit'
$env:PATH = "$qtKit/bin;" + $env:PATH
cmake -S . -B build/local -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit"
cmake --build build/local --parallel
```

构建产物为静态库 `EUIWidgets` 和 Gallery `bin/Release/example.exe`。多套 Qt 同时构建时，通过 `-DCMAKE_RUNTIME_OUTPUT_DIRECTORY=...` 指定不同输出目录。

构建完成后，在同一个终端中执行 `& ./bin/Release/example.exe --language zh --component ETable`，检查表格页面。

在 macOS 上将 `qtKit` 改为实际的 Kit 目录。

```sh
qtKit="$HOME/Qt/6.8.3/macos"
cmake -S . -B build/mac -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$qtKit"
cmake --build build/mac --target example --parallel
./bin/Release/example.app/Contents/MacOS/example --language zh --component ETable
```

### 2.2 构建选项

| 选项 | 默认值 | 作用 |
| --- | --- | --- |
| `EUI_BUILD_EXAMPLES` | 独立构建时为 ON，通过 `add_subdirectory` 引入时为 OFF | 构建 Gallery |
| `EUI_WITH_WEBENGINE` | ON | 构建 Apache ECharts，关闭后对应控件显示模块说明 |
| `EUI_WITH_MULTIMEDIA` | ON | 构建媒体播放器，关闭后对应控件显示模块说明 |

如果只需要静态库，可以用独立目录构建，仅依赖三个必需的 Qt 模块。

```powershell
cmake -S . -B build/core -G Ninja -DCMAKE_BUILD_TYPE=Release `
    "-DCMAKE_PREFIX_PATH=$qtKit" -DEUI_BUILD_EXAMPLES=OFF `
    -DEUI_WITH_WEBENGINE=OFF -DEUI_WITH_MULTIMEDIA=OFF
cmake --build build/core --target EUIWidgets --parallel
```

使用 `EECharts` 时，可通过 `available()` 检查构建是否包含 WebEngine。收到 `ready()` 信号后即可发送图表操作。如果 ECharts 拒绝配置，`failed(message)` 会报告原因。调用 `clear()` 可恢复为空图表，也可以调用 `setOption(validOption)` 替换配置。

### 2.3 在 Qt Creator 中打开

Qt Creator 打开根目录 `CMakeLists.txt` 后，在运行配置中选择 `example`，参数可填 `--language zh`。项目为纯 C++ / Qt Widgets 工程。

### 2.4 资源与桌面打包

组件和示例资源分别通过 `source/eui.qrc` 和 `example/example.qrc` 编译。修改字体、图片或示例数据后重新构建目标。Gallery 安装包和免安装包自带 Qt 运行库。为自己的应用构建 SDK 时，请按下一章安装静态库和头文件。构建可分发的 Gallery 见[发布流程](release-process.zh-CN.md)。

## 3. 接入自己的应用

### 3.1 直接接入源码

直接使用源码时，将仓库放在应用工程的 `third_party/EUI-QtWidgets` 目录下，入口文件可参考 [main.cpp](../example/integration/main.cpp)。可选模块由应用工程在配置时指定。

```cmake
cmake_minimum_required(VERSION 3.20)
project(MyApp LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
add_subdirectory(third_party/EUI-QtWidgets)
add_executable(MyApp main.cpp)
target_link_libraries(MyApp PRIVATE EUI::Widgets)
```

### 3.2 安装 SDK 并验证接入

需要复用已安装的 SDK 时，将上面的 `add_subdirectory` 一行换成 `find_package(EUIQtWidgets CONFIG REQUIRED)`，仍然链接 `EUI::Widgets`。用[独立接入示例](../example/integration/CMakeLists.txt)验证安装结果。若只构建了基础静态库，将安装命令中的 `build/local` 换成 `build/core`。

```powershell
$sdk = "$PWD/build/sdk"
cmake --install build/local --prefix "$sdk"
cmake -S example/integration -B build/consumer -G Ninja -DCMAKE_BUILD_TYPE=Release `
    "-DCMAKE_PREFIX_PATH=$qtKit;$sdk"
cmake --build build/consumer
& ./build/consumer/consumer.exe
```

运行后会显示一个 **Save** 按钮。SDK 包含头文件、静态库和 CMake 包文件，应用需使用与组件库构建时相同的 Qt 主版本和可选模块。分发应用时还需部署 Qt 运行库。

### 3.3 共用 Debug 和 Release 配置

同一 Qt Kit 的 Debug 和 Release 可以安装到同一个 SDK 目录。不同 Qt Kit 使用独立的安装前缀。构建 Debug 时，Qt Kit 需要包含 Debug 库。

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

消费工程链接 `EUI::Widgets` 时，CMake 按构建配置选择静态库。Release 库直接安装到库目录，其他具名配置分别安装到各自的子目录。若未安装所请求的配置，且 SDK 中有 Release 归档，CMake 默认使用 Release。MSVC 生成的编译器符号文件（PDB）随对应静态库安装。

使用 `<EUI.h>` 引入全部组件，或使用 `<EButton.h>` 等独立头文件。所有类型位于 `EUI` 命名空间中，遵循 QWidget 的父子对象所有权及 Qt 信号连接方式。创建布局时，将控件交给布局管理，避免同时手动改变其位置。

## 4. 主题、表单与常用功能

### 4.1 主题与表单

应用启动后调用 `ETheme::instance()->apply()`，通过 `setDark(true)` 切换暗色主题，或通过 `setPrimary(QColor(...))` 设置主色。`EThemeSwitch` 可直接切换应用主题。

将必填字段加入表单，让保存按钮触发校验。下例中的 `parent` 是页面控件，`saveButton` 是该页的按钮。

```cpp
auto *form = new EUI::EForm(parent);
auto *field = new EUI::EFormItem(form);
field->setField("name", QStringLiteral("姓名"), new EUI::EInput(field));
field->setRequired(true);
form->addField(field);
QObject::connect(saveButton, &QPushButton::clicked, form, &EUI::EForm::submit);
QObject::connect(form, &EUI::EForm::submitted, form,
    [](bool valid, const QVariantMap &model) { /* 根据校验结果保存数据 */ });
```

### 4.2 表格、看板与排程

`ETable` 接收列键和 `QVariantList` 行数据，支持原生选择、排序和单元格编辑。任务看板使用 `{key,title,status}` 数据；排程使用 `{key,title,start,end}` 数据，并用 `QDateTime` 表示时间。它们会拒绝重复键、无效状态或时间范围。

通过 `ETable::setRowKey()` 设置行键后，调用 `insertRows()` 或以 `append` 模式导入时，每一行（含子行）都需要唯一的键。缺少行键、同批行键重复或与现有行键冲突时，整批操作都会被拒绝。

`ETable::removeRows(keys)` 在一次调用中对每行只删除一次。重复键和不存在的键不会影响其他行。若同时指定父行和子行，删除整个父行子树。一次 `undo()` 可恢复整批删除的行。

`ETable::exportData(url, options)` 向本地文件导出数据。`type` 支持 `csv`（默认）、`tsv`、`txt`、`json`、`matrix`、`html` 和 `xml`。不支持的格式会返回 `false` 并保留原文件，成功导出的空表可以是零字节文件。

表格导入、导出和保存 PDF 时，请用 `QUrl::fromLocalFile(path)` 构造本地文件 URL。文件名中的 `#` 会自动编码。带查询参数或片段的 `file:` 地址会被拒绝，原文件和表格数据保持不变。

### 4.3 数值框、时间选择、开关与穿梭框

使用 `ESpinBox` 的前缀和后缀控件时，把同一控件从一侧移到另一侧只会占用一份空间。若要在 `ParentChange`、`Show` 或 `Hide` 回调中销毁控件或数值框，请调用 `deleteLater()`，让 Qt 先完成当前事件分发。

调用 `ETimeSelect::setEditable(true)` 后，可以输入时间并按回车或移走焦点来确认。只接受 `timeOptions()` 中列出的时间。列表外的输入会恢复原值，不会添加选项。显示格式由 `setFormat()` 控制，选中后的 `value()` 使用 `HH:mm`。

用 `ESwitch::setActiveValue()` 和 `setInactiveValue()` 设置开、关对应的业务值。修改映射会保留开关状态，只有当前 `value()` 发生变化时才发出 `valueChanged`。

`setBeforeChange()` 接收同步回调，返回 `false` 保留原值。异步检查用 `setAsyncBeforeChange()`，完成后调用传入的 `done(bool)`。同一请求只处理一次结果。通过 `setValue()` 或 `setChecked()` 改变状态、修改映射、替换回调、禁用开关或调用 `setLoading(false)` 都会取消等待，迟到的结果会被忽略。回调抛出异常时，开关退出加载状态并发出 `changeRejected(message)`，用户可以重试。

使用 `ETransfer::setData()` 时，为每一行提供唯一的键。数字 `1` 和字符串 `"1"` 是不同的键。刷新数据或调用 `setValue()` 后，只有仍可操作且未换侧的条目保留勾选。排序会保留暂未加载的选中项及其位置。`moved` 只报告实际移动的键，每个键只出现一次。没有条目移动时不会发出 `moved` 或 `changed`。

如果行数据使用自定义字段，可以在传入数据前或之后调用 `setProps({{"key", "id"}, {"label", "name"}, {"disabled", "locked"}})`。更改映射时，组件会按新键重新筛选原始数据。缺少键的行会隐藏，重复键仅显示第一行。调用 `setProps({})` 可恢复默认字段。

`setFilterMethod()` 接收两侧列表共用的筛选函数，参数为搜索文字和原始行数据。回调抛出异常时，仅隐藏该行。传入 `{}` 可恢复默认的标签搜索，忽略大小写。回调内更改数据或替换筛选函数时，两侧列表会重新筛选一次。重筛期间的进一步更改在下次刷新时生效。通过 `setTitles()` 指定的标题会在语言切换后保留。

### 4.4 文件上传

使用 `EUpload` 时，先用 `setAction()` 设置 HTTP(S) 地址，再调用 `addFiles()` 添加本地文件。`submit()` 提交待上传和失败的文件，`upload(index)` 可重试单个文件。通过 `succeeded` 和 `failed` 获取本地路径及结果。

启用 `setAutoUpload(true)` 后，上传期间新增的文件会排队。如果 `setBeforeUpload()` 设置的回调返回 `false`，该文件留在列表中，后续文件继续上传。`abortFile(index)` 只取消一项，`abort()` 停止整个队列。

可以在 `succeeded` 信号的处理函数中调用 `clearFiles({"success"})` 清理已完成的文件，队列中的其他文件会继续上传。自定义请求的取消回调也可以添加或移除文件，组件会保留这些更改。

使用 `addDirectories()` 添加目录时，`relativePath` 从所选目录内部开始。例如，选择 `photos` 后，`photos/2026/a.jpg` 的相对路径为 `2026/a.jpg`。文件或目录的本地 URL 不能带查询参数或片段。

### 4.5 图表选择

折线图、柱状图或面积图可用原生 `EChart`。让 `parent` 指向容器控件，将图表加入已有布局。

```cpp
auto *chart = new EUI::EChart(parent);
chart->setType(EUI::EChart::Line);
chart->setModel({12, 18, 15, 24, 28});
parent->layout()->addWidget(chart);
```

组合图、桑基图、旭日图和热力图使用 `EECharts`，需要 WebEngineWidgets 和 WebChannel。打开 Gallery 的 Apache ECharts 页，选择图表类型，再展开源码查看对应的 `QJsonObject` 配置。

### 4.6 动画

`EAnimation::effects()` 返回 83 个预设名称，`play(widget, "fadeIn", 450)` 播放动画，`stop(widget)` 停止。绘制变换不修改布局几何。QWidget 一次只支持一个图形效果，已附加阴影等效果时，动画返回空指针并保留现有效果。

### 4.7 文本与排版

默认文字沿用原版 Gallery 的字体选择：Windows 依次优先使用 Microsoft YaHei UI、Microsoft YaHei、Segoe UI，不可用时回退到系统界面字体。全局样式不会覆盖 `setFont()` 设置的字体、字号和字重。`EText::setSize()` 对应 Small 为 12px，Medium 和 Large 为 14px；`ETypography::setLevel()` 对应原版标题级别，并保留 `setHeading()` 调用方式。

```cpp
auto *text = new EUI::EText(QStringLiteral("让信息更易读"), parent);
auto font = text->font();
font.setPixelSize(26);
font.setWeight(QFont::DemiBold);
text->setFont(font);
text->setWordWrap(true);
text->setLineHeight(1.6);
text->setLineClamp(2);

auto *status = new EUI::EText(QStringLiteral("操作成功"), parent);
status->setType("success");
```

`setTruncated(true)` 开启单行末尾省略，`setLineClamp(n)` 限制可见行数并在末尾省略。`setLineClamp(0)` 取消行数限制并恢复不换行，随后可用 `setWordWrap(true)` 开启正常换行。语义颜色支持 primary、success、warning、danger、info，也可用 `setColor()` 指定颜色。富文本使用 `setTextFormat(Qt::RichText)`。

### 4.8 按钮内容与加载

`setAutoInsertSpace(true)` 仅为两个汉字的按钮文字插入空格，`text()` 保留原值，`displayText()` 返回显示值。`setLink(true)` 使用按钮的链接外观。`setIconContent()` 接收自定义 QWidget 图标内容并接管所有权，替换或清空时销毁旧内容；普通图标使用 `setIconSource()`。

```cpp
auto *button = new EUI::EButton(QStringLiteral("保存"), parent);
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

加载期间阻止鼠标和键盘激活；`setLoading(false)` 恢复图标内容。默认加载器使用原版的弧段伸缩与旋转曲线，`setStrokeWidth()` 调整线宽。`setProgress()` 控制底部进度条，负值隐藏。

### 4.9 保存预览原图

在 Gallery 中搜索 `EImage`，点击示例中的图片打开预览。

![Qt Widgets Gallery 中的图片加载与预览示例](screenshots/1.5.0/image-zh.png)

`EImage` 和 `EImageViewer` 的 `downloadPreview(destination)` 接受本地路径或通过 `QUrl::fromLocalFile(path).toString()` 构造的地址。保存网络图片时，可用 `downloadBusy()` 查询状态。收到 `downloaded` 后即可读取文件。下载失败会发出 `downloadFailed`，保留原文件，允许重试。

### 4.10 配置继承与应用服务

`EConfigProvider` 的配置沿 QObject 父链查找，局部显式设置优先。`setLocale()` 接收语言名或 `{name, texts}` 映射；默认文案使用原版中英文目录。控件可随 Provider 动态更新及重新挂载，部分配置按实际操作时解析。

```cpp
auto *app = new EUI::EApp(parent);
app->setControlSize(EUI::ESize::Small);
app->setLocale(QStringLiteral("zh"));
app->setLinkDefaults({{"type", "primary"}, {"underline", "always"}});
app->setTableDefaults({{"showOverflowTooltip", true}, {"tooltipEffect", "light"}});
app->setMessageConfig({{"duration", 1500}, {"grouping", true}, {"max", 3}});
app->setDialogConfig({{"draggable", true}, {"alignCenter", true}});
app->message()->open(QStringLiteral("已保存"));
app->modal()->confirm(QStringLiteral("继续操作？"), QStringLiteral("确认"));
```

`useApp()` 返回当前 `EApp`。`message()`、`notification()`、`modal()` 和 `dialog()` 返回同一应用持有的服务，避免每次调用重新创建管理器。`setValueOnClear()`、`setEmptyValues()` 和 `setZIndex()` 提供公共默认策略；具体控件的显式设置覆盖继承值。

## 5. 使用 Gallery

### 5.1 浏览组件和示例

从开始菜单或应用程序文件夹打开 **EUI Qt Widgets Gallery**。使用 Windows 免安装包时，在完整解压的目录中运行 `EUI-QtWidgets-Gallery.exe`。使用 macOS 版时，将 `EUI Qt Widgets Gallery.app` 复制到“应用程序”文件夹再打开。

在左侧搜索中文、英文名称或类型名称。右上角切换语言和明暗主题。示例下方提供 C++ 用法和该组件的公开接口声明；继承的标准 QWidget 接口见 Qt 文档。

在 `EBacktop` 的“切换回顶目标”示例中，先切换到列表 B，再点击回顶按钮。列表 A 会保留原来的滚动位置。再次切换即可控制列表 A。

在 `EMediaPlayer` 的错误示例中，点击“加载不存在的文件”查看错误，再清空地址。清空后时长归零，错误提示消失。输入可播放的媒体 URL 即可重新加载。

Gallery v1.5.0 在 204 个组件页面中提供 1,136 组可运行的 C++ 示例。以按钮为例，按以下步骤将示例用到自己的应用中。

1. 搜索 `EButton`，在“基础用法”中查看不同样式的按钮。
2. 点击预览下方的“显示源代码”，对照按钮样式查看 C++ 调用。
3. 点击“复制源码”，将代码放入自己的窗口，替换父控件和按钮文字。
4. 对照页面下方的 API，将按钮的 `clicked` 信号连接到应用的处理函数。

![按钮页展开的 C++ 源码面板和复制源码按钮](screenshots/1.5.0/source-zh.png)

可在[功能截图](screenshots/README.md)中查看其他示例的明暗主题，验证范围见[迁移说明](migration.zh-CN.md)。

### 5.2 从源码定位示例

```powershell
& ./bin/Release/example.exe --language zh --component ETable
& ./bin/Release/example.exe --language en --dark --component ETaskBoard
```

文档截图和渲染检查可通过 `--screenshot <file.png>` 或 `--render-all <directory>` 在隐藏窗口中执行。Windows 应使用 `QT_QPA_PLATFORM=windows` 以获得系统字体；`offscreen` 模式需要有效的字体目录。

### Gallery 软件更新

点击右上角“检查更新”。Gallery 从 [EUI-QtWidgets 发行版](https://github.com/lihechuan/EUI-QtWidgets/releases)查找与系统、架构和 Qt 主版本匹配的免安装包，按 `SHA256SUMS.txt` 验证下载文件并解压到临时目录。更新时请保留应用所在目录的写权限。新程序启动后会发送确认，未收到确认时更新器会回滚。

源码构建请同步仓库后重新编译。安装包与免安装包的文件结构见[发布流程](release-process.zh-CN.md)。

### 新增组件和示例

Gallery v1.5.0 新增 52 个组件和 264 个交互示例，增强了 4 个已有组件。下载适合当前平台的安装包或免安装包，在 Gallery 中搜索下列类型名称即可查看示例、接口和源码。

| 目标 | 组件 |
| --- | --- |
| 录入和校验 | `EFormList` `ESchemaForm` `ERangeInput` `EFilterBuilder` `EPropertyGrid` `ESettingCard` |
| 级联和多列选择 | `ECascaderPanel` `EWheelPicker` `EMultiColumnSelect` `EFontPicker` |
| 按钮、浮层和导航 | `EButtonGroup` `ETrigger` `EOverflowList` `ETagGroup` `EBottomNavigation` `ELoadingBar` |
| 内容排版 | `EHighlight` `EKbd` `ERelativeTime` `EMarquee` `EMarkdown` `EEquation` `ELottie` |
| 评论与对话 | `EComment` `EChatView` `EChatInput` |
| 图像与标签 | `EImageCropper` `ESignature` `EBarcode` |
| 工作区布局 | `EResizeBox` `EDragMove` `EDockManager` `EMdiArea` `ERibbon` `EStatusBar` `ESystemTrayIcon` `EUndoView` |
| 代码与文件 | `EFileExplorer` `ECodeEditor` `EDiffViewer` `ELogViewer` `EJsonViewer` |
| 文档 | `EBlockEditor` `EDocumentEditor` `EPrintPreview` `EPdfViewer` |
| 数据分析与规划 | `EDashboardLayout` `EPivotPanel` `ESpreadsheet` `EGantt` `EDiagram` `EMapView` |

**为现有控件启用新功能**

- `EColorPicker` 调用 `setGradientEnabled(true)`，再用 `setGradient(stops, angle)` 传入至少两个包含 `position` 和 `color` 的色标。位置范围为 0 到 1。
- `EStatistic` 设置 `setAnimated(true)`、`setStartValue(0)` 和 `setDuration(600)` 后再改变数值。时长以毫秒为单位。
- `EFloatButtonGroup` 通过 `setArc(true)` 开启圆弧展开。半径、起始角和扫过的角度分别由 `setArcRadius`、`setStartAngle`、`setSpanAngle` 控制。
- `EText` 调用 `setGradientColors({"#409eff", "#67c23a"})` 设置单行文字渐变，传入空列表可恢复原色。

**试用单元格重算**

在已有的 QWidget 父控件中创建表格。B1 初始结果为 42。将 A1 改为 8，B1 会更新为 56。

```cpp
#include <EUI.h>

auto *sheet = new EUI::ESpreadsheet(parent);
sheet->setCell("A1", 6);
sheet->setCell("A2", 7);
sheet->setCell("B1", "=A1*A2");
const double total = sheet->cellValue("B1").toDouble();
```

单元格采用 A1 地址。`=Sheet1!B1` 读取另一张表的单元格，`=SUM(Sheet1!A1:A3)` 对该表的一段区域求和。表名含空格时用单引号括起，例如 `=SUM('Q1 Orders'!B2:B8)`。表名中的单引号写两次。支持四则运算、括号、`SUM`、`AVERAGE`、`MIN`、`MAX`、`COUNT`、`PRODUCT`、`MEDIAN`、`ABS`、`SQRT` 和 `ROUND`。引用也可写成 `$A$1`、`A$1` 或 `$A1`。例如 `=ROUND(MEDIAN(A1:A5), 2)` 会把中位数保留两位小数。`ROUND` 的第二个参数为 -15 至 15 的整数，负数表示舍入到十位、百位等。单元格引用形成环时会显示 `#CYCLE!`，计算超过限制时显示 `#LIMIT!`。

**格式与运行环境**

- `EDocumentEditor` 支持 DOCX 段落、基础文字样式、页眉页脚和矩形表格。单元格可跨行、跨列合并，支持多段文字和换行。导出时使用等宽列和统一边框。单表最多 63 列，每份文档按合并前的网格计算，最多 10,000 格。嵌套表格、不规则合并、嵌入图片和编号不保证保真。导入后请检查 `partialImport`，出现提示时另存副本。编辑内容含无法保存的表格结构时，保存会失败并保留已有文件。可用 `EPrintPreview` 检查分页再导出 PDF。
- `EFileExplorer` 只读浏览指定根目录。使用本地文件 URL，并在应用中明确选择根目录。`ESystemTrayIcon` 需要桌面环境提供系统托盘。
- `EBarcode` 默认使用 EAN-13。用 `setFormat()` 选择 `EAN-13`、`EAN-8` 或 `UPC-A`，分别输入 12、7 或 11 位数字即可补齐校验位，也可输入完整条码进行校验。用字符串传递数字以保留前导零。`ESignature` 保存手写笔迹图像。
- `EEquation` 支持上下标、分数、带指数的根式、希腊字母、常用函数和关系符号。例如 `\sqrt[3]{x}`、`\bar{y}`、`\underline{z}` 与 `\text{m/s}`。在 QML 或 C++ 字符串里需要把反斜杠写成 `\\`。`\text` 内只接受不含反斜杠或花括号的普通文字。遇到未支持的 TeX 指令时检查 `errorString`。
- `ELottie` 可播放实色、形状和空图层，支持关键帧与最多 32 级父子变换。每层可带一个闭合、不反转、完全不透明的静态加法蒙版。动态蒙版、遮罩图层和特效不受支持。父图层缺失或出现循环引用时加载失败。
- `EMapView` 显示本地 GeoJSON 点、线、多边形及对应的多对象类型，支持 `FeatureCollection` 和 `GeometryCollection`。坐标按经度、纬度排列。点标记优先显示 `properties.label`，其次是 `properties.name`。点击标记可通过 `markerClicked` 读取属性。隐藏图层会隐藏对应标记。组件不请求在线底图。
- `EPdfViewer::supported()` 返回 Qt PDF 后端是否可用。安装与编译工具链匹配的 Qt PDF 开发文件后重新配置 CMake。DOCX 读写需要匹配的 Qt 私有 ZIP 头文件。

## 6. 常见问题

- **下载后无法启动**　完整解压 ZIP，保留原有目录结构。可用 Windows 的 `Get-FileHash -Algorithm SHA256` 或 macOS 的 `shasum -a 256` 对照发行页的 `SHA256SUMS.txt` 检查文件。
- 找不到 Qt 模块：补装对应模块，或关闭[构建选项](#22-构建选项)中的可选模块。
- 找不到 DLL 或平台插件：将匹配 Qt Kit 的 `bin` 加入 PATH；部署时使用该 Kit 的 `windeployqt` / `macdeployqt`。
- 混用 Qt 5 / Qt 6：使用各自的构建目录、运行目录和依赖环境。
- 若 CMake 找不到 `EUIQtWidgets`，检查 SDK 目录下是否存在 `lib/cmake/EUIQtWidgets/EUIQtWidgetsConfig.cmake`，并在 `CMAKE_PREFIX_PATH` 中同时传入 SDK 和 Qt Kit 的根目录。
- QML 属性不能直接使用：本版使用 C++ / QWidget API，完整差异见[迁移状态](migration.zh-CN.md)。
