# EUI 使用指南

简体中文 | [English](guide.en.md) · [返回首页](README.zh-CN.md)

接入 EUI 时使用 `import EUI 1.0`。

本指南的默认命令使用 **Windows、Qt 5.15.2 MSVC 2019 64 位 Kit、C++17 和 Ninja**。只安装 Qt 6 时，按[第 2.3 节](#23-只安装-qt-6-时构建)构建，再继续接入应用。第一次使用时，先选择一条流程：

| 目标 | 按顺序完成 | 完成标志 |
| --- | --- | --- |
| 体验现成组件 | 第 1 节 → 第 2.1 节 | Gallery 打开，能操作组件并查看源码 |
| 创建自己的应用 | 第 1 节 → 第 2.2 节 → 第 3 节 | 点击按钮后计数增加，并出现消息 |
| 接入已有 Qt Quick 项目 | 第 1 节 → 第 2.2 节 → 第 3.5 节 | 现有窗口中可以使用 `import EUI 1.0` |

项目介绍、界面截图和快速使用方法见[首页](README.zh-CN.md)。

## 目录

- [1. 环境准备](#1-环境准备)
- [2. 构建 EUI](#2-构建-eui)
- [3. 接入自己的 Qt Quick 应用](#3-接入自己的-qt-quick-应用)
- [4. 常用功能：是什么、何时用、如何用](#4-常用功能是什么何时用如何用)
- [5. 使用 Gallery 学习组件](#5-使用-gallery-学习组件)
- [6. 常见问题](#6-常见问题)

## 1. 环境准备

### 1.1 安装工具并打开终端

1. 安装 Visual Studio 2019 的 C++ 开发工具，使用 x64 编译环境。
2. 安装 Qt 5.15.2 的 `msvc2019_64` Kit，准备下表中的模块。
3. 安装 CMake 3.20 或更高版本及 Ninja，并将它们加入 PATH。
4. 打开 **Developer PowerShell for VS 2019**。后续命令都在这个窗口执行。

| 用途 | Qt 模块或文件 |
| --- | --- |
| 构建组件库 | Core、Gui、Qml、Quick、Widgets、Network、Concurrent、PrintSupport；匹配 Kit 的 `GuiPrivate`、`QmlPrivate` 私有开发头文件 |
| 构建 Gallery | 组件库依赖，以及 WebEngine、WebChannel |
| 本章最小应用 | QtQuick 2.15、QtQml 2.15、QtQuick.Window 2.15、QtQuick.Controls 2.15、QtGraphicalEffects 1.15 |
| 按需使用其他组件 | 日期面板需要 Qt.labs.calendar；文件对话框需要 QtQuick.Dialogs；媒体需要 QtMultimedia；`EECharts` 需要 QtWebEngine、QtWebChannel；SVG 图标需要 SVG 图片格式插件 |

在终端执行 `cmake --version`、`ninja --version`、`cl`，确认工具能够找到；`cl` 无参数显示版本和用法即可。

### 1.2 设置仓库和 Qt 路径

将两条路径改成你的实际目录：

```powershell
$euiRoot = 'D:/code/EUI'
$qtKit = 'D:/Qt/5.15.2/msvc2019_64'
$env:PATH = "$qtKit/bin;" + $env:PATH
Set-Location $euiRoot
```

`$euiRoot` 指向本仓库，目录里应有根 `CMakeLists.txt` 和 `source/`；`$qtKit` 指向包含 `bin/`、`lib/`、`qml/` 的 Qt Kit。后续命令沿用这两个变量，重新打开终端时先执行本节。

## 2. 构建 EUI

选择 2.1 或 2.2 执行即可。创建自己的应用时使用 2.2；它会生成可以复制到应用中的模块目录。

### 2.1 体验 Gallery

**执行位置：EUI 仓库根目录。**

```powershell
Set-Location $euiRoot
cmake -S . -B build/local -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit" -DEUI_BUILD_EXAMPLES=ON -DEUI_BUILD_TESTS=OFF
cmake --build build/local
& ./bin/Release/example.exe
```

**完成标志：** Gallery 打开。搜索 `EButton`，操作按钮，点击“显示源代码”和“复制源码”；页面下方显示组件 API。

程序在 `$euiRoot/bin/Release/example.exe`，组件模块在旁边的 `EUI/`。如需让使用同一个 Qt Kit 的其他应用也能导入该模块，可在 SDK 可写时显式执行 `cmake --build build/local --target deploy_eui_to_qt`。

Windows 上使用 OpenSSL 后端的 Qt 5.15 Kit 时，Gallery 的在线更新检查需要匹配架构的 OpenSSL 1.1 运行库。若 CMake 未找到它们，在上面的配置命令中加上 `"-DEUI_OPENSSL_DIR=C:/path/to/openssl/bin"`，将路径换成同时包含 `libssl-1_1-x64.dll` 和 `libcrypto-1_1-x64.dll` 的目录。32 位版本的文件名去掉 `-x64`。构建时会将两个文件复制到 Gallery 和测试程序旁。仅构建组件库时无需设置此项。

### 2.2 为自己的应用构建组件库

**执行位置：EUI 仓库根目录。**

```powershell
Set-Location $euiRoot
cmake -S . -B build/library -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit" -DEUI_BUILD_EXAMPLES=OFF -DEUI_BUILD_TESTS=OFF
cmake --build build/library
cmake --install build/library --prefix build/eui-install
```

**完成标志：** `$euiRoot/build/eui-install/imports/EUI/` 中有 `qmldir`、`euiplugin.dll` 和其余模块文件。后续复制这个完整目录。以上使用 Release 配置，应用也使用同一 Qt Kit 和 Release 配置。

### 2.3 只安装 Qt 6 时构建

无需安装 Qt 5。`source/qt5` 是共享 QML 源码目录；CMake 使用 Python 将其适配到当前构建目录的 `source/qt6`，再使用 Qt 6 编译插件和 Gallery。源文件不会被转换脚本覆盖，`import EUI 1.0` 保持不变。

准备 Qt 6.5 或更高版本的桌面 Kit、匹配的 C++ 编译器、CMake、Ninja 和 Python 3。除了组件库基础模块，还需要 **Core5Compat、ShaderTools、Multimedia、SVG**；Gallery 需要 **WebEngineQuick、WebChannel**。Qt 6.8+ 安装 **Quick3D、QuickTimeline** 后可使用原生 3D 示例。文件选择使用 Qt Quick Dialogs，日历使用 Qt Quick Controls，遮罩使用 Qt5Compat.GraphicalEffects，Shader 在构建时生成 `.qsb`。

在对应编译器的 Developer PowerShell 中执行，将 `$qtKit` 改成自己的 Qt 6 Kit：

```powershell
$euiRoot = 'D:/code/EUI'
$qtKit = 'D:/Qt/6.8.3/msvc2022_64'
$env:PATH = "$qtKit/bin;" + $env:PATH
Set-Location $euiRoot

cmake -S . -B build/qt6 -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit" "-DQT_DIR=$qtKit/lib/cmake/Qt6" "-DCMAKE_RUNTIME_OUTPUT_DIRECTORY=$euiRoot/build/qt6/bin" -DEUI_BUILD_EXAMPLES=ON -DEUI_BUILD_TESTS=OFF
cmake --build build/qt6
& ./build/qt6/bin/example.exe
```

只构建组件库时，将两个 `EUI_BUILD_*` 选项设为 `OFF`，再执行 `cmake --install build/qt6 --prefix build/eui-install-qt6`。接入第 3 节的应用时，使用相同的 `$qtKit`，并将复制来源改为 `build/eui-install-qt6/imports/EUI`。Qt 5 和 Qt 6 使用不同的构建、安装和程序目录，不混用两者的 `euiplugin.dll`。

Qt 5 和 Qt 6 构建产物需使用对应版本的运行库，不能混用 DLL。

## 3. 接入自己的 Qt Quick 应用

本节从零创建 `MyEuiApp`。完成后，窗口显示“点击次数：0”；每次点击“点击加一”，数字增加并出现消息。

### 3.1 创建应用目录

先完成 2.2。下面路径是你的新应用目录，与 EUI 仓库是两个独立目录：

```powershell
$appRoot = 'D:/code/MyEuiApp'
New-Item -ItemType Directory -Force -Path $appRoot | Out-Null
Set-Location $appRoot
```

在 `$appRoot` 中创建四个 UTF-8 文本文件，目录结构为：

```text
MyEuiApp/
  CMakeLists.txt
  main.cpp
  main.qml
  resources.qrc
```

### 3.2 写入完整示例

将下面四个代码块分别保存到对应文件。文件名必须一致，`resources.qrc` 中的 `main.qml` 与实际文件名对应。

**`CMakeLists.txt`：定义程序和 Qt 依赖。**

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

**`main.cpp`：创建 QML 引擎，添加组件搜索目录，加载窗口。**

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

**`resources.qrc`：将 QML 窗口打包到程序中。**

```xml
<RCC>
    <qresource prefix="/">
        <file>main.qml</file>
    </qresource>
</RCC>
```

**`main.qml`：窗口、计数文字、按钮和消息交互。**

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
        ELocale.language = "zh"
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
                text: "点击次数：" + window.clickCount
            }
            EButton {
                text: "点击加一"
                styleType: EStyle.Primary

                onClicked: {
                    window.clickCount += 1
                    app.message.open("已点击 " + window.clickCount + " 次")
                }
            }
        }
    }
}
```

`EApplicationWindow` 是窗口；`EApp` 填满窗口并提供消息管理器；`EText.text` 绑定计数；`EButton.onClicked` 更新计数并调用 `app.message.open()`。该示例没有保存或网络请求。

### 3.3 构建应用并复制模块

**执行位置：新应用目录 `$appRoot`。** 继续使用第 1 节设置的 `$euiRoot` 和 `$qtKit`：

```powershell
Set-Location $appRoot
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit"
cmake --build build
cmake -E copy_directory "$euiRoot/build/eui-install/imports/EUI" "$appRoot/build/EUI"
```

完成后的关键文件如下：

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
      ...其余模块文件
```

必须复制整个 `EUI/`，包括插件 DLL。`main.cpp` 添加的是可执行文件目录 `build/`，QML 引擎会从其下的 `EUI/` 找到 `import EUI 1.0`。应用的 CMake 只链接 Qt，EUI 插件通过 QML 导入加载。

### 3.4 运行并检查结果

**执行位置：新应用目录 `$appRoot`，保持同一终端中的 Qt PATH 设置。**

```powershell
& ./build/MyEuiApp.exe
```

1. 窗口标题为 `EUI Demo`，文字为“点击次数：0”。
2. 点击“点击加一”，文字变为“点击次数：1”，同时出现“已点击 1 次”消息。
3. 再点击一次，文字变为“点击次数：2”。

修改 `main.qml` 后先关闭程序，再执行 `cmake --build build` 并重新运行。QML 已打包进可执行文件，修改源文件需要重新构建。此时 Qt 运行库来自第 1 节的 PATH。

### 3.5 接入已有项目或替换示例组件

已有 Qt Quick 项目可以继续使用原来的 C++ 入口、窗口和构建配置。构建 EUI 后，把完整模块复制到可执行文件旁，给现有 QML 引擎添加该父目录，在 QML 文件顶部写 `import EUI 1.0`，然后放入所需控件。使用消息管理器时，把界面内容放进 `EApp`。

第 4 节的代码块都是独立组件定义。要在本章示例中试用：

1. 保留 `EApplicationWindow`、`EApp` 和窗口初始化代码。
2. 用所选示例的根对象替换 `EApp` 内的整个 `Column { ... }`。
3. 将所需 imports 放在 `main.qml` 顶部，不放进对象内部。
4. 关闭程序，重新构建并运行。

例如，表格示例的 `ETable { ... }` 放入 `EApp` 后会显示两行数据；表单示例点击空内容的“提交”会显示必填校验。修改业务数据和信号处理器即可接入自己的逻辑。使用 `EECharts` 前，先按 4.5 配置 WebEngine 宿主。

### 3.6 静态链接 EUI

**Windows 构建配置。** 同一 Qt Kit 的 Debug 和 Release 构建可以安装到同一个 SDK 目录。动态模块中会同时保留 `euiplugind.dll` 和 `euiplugin.dll`，MSVC 的 Qt 运行库会选择匹配的 DLL。若 MinGW Kit 的两种配置共用 Release Qt 运行库，合并安装后会加载 Release 插件。要在这种 Kit 上验证 Debug 插件，将 QML 导入路径指向 Debug 构建产物中包含 `EUI/` 的目录。

要将 EUI 嵌入可执行文件，使用与应用匹配的 Qt Kit 构建静态库，并安装到独立目录。

```powershell
cmake -S $euiRoot -B build/eui-static -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$qtKit" -DEUI_BUILD_STATIC_LIB=ON -DEUI_BUILD_EXAMPLES=OFF -DEUI_BUILD_TESTS=OFF
cmake --build build/eui-static
cmake --install build/eui-static --prefix build/eui-static-install
```

将安装目录的绝对路径和 Qt Kit 路径加入应用的 `CMAKE_PREFIX_PATH`。在应用的 `CMakeLists.txt` 中声明可执行文件后，链接安装的目标。

```cmake
find_package(EUI CONFIG REQUIRED)
target_link_libraries(MyEuiApp PRIVATE EUI::Plugin)
```

同一 Qt Kit 的 Debug、Release、RelWithDebInfo 和 MinSizeRel 静态库可以安装到同一 SDK 目录。后两种配置的库名分别带有 `-relwithdebinfo` 和 `-minsizerel` 后缀。`EUI::Plugin` 会选择与应用配置匹配的静态库及 Qt 6 着色器对象。应用未指定构建类型或 SDK 缺少对应配置时，优先使用已安装的 Release 产物。

通过源码引入时，可用 `set(EUI_BUILD_STATIC_LIB ON)` 和 `add_subdirectory(path/to/EUI eui)` 替换 `find_package(EUI CONFIG REQUIRED)`。该目标会注册插件，并将 EUI 控件、字体、图表和 Qt 6 着色器嵌入程序。QML 中使用 `import EUI 1.0`。应用依赖的 Qt 运行库与 Qt 模块仍按 Qt 的常规方式部署。

使用 Qt 5.15.2 单线程 WebAssembly Kit 时，SDK 和应用都使用与 Kit 匹配的 Emscripten 工具链。将 Qt Kit 和已安装 SDK 的路径同时加入 `CMAKE_FIND_ROOT_PATH` 与 `CMAKE_PREFIX_PATH`。Qt Quick Controls 应用需要静态链接用到的 Qt QML 插件。下面的配置为应用分配 32 MiB 初始内存，并允许堆继续增长。

```cmake
find_package(Qt5 REQUIRED COMPONENTS QuickControls2 QmlImportScanner)
target_link_libraries(MyEuiApp PRIVATE Qt5::QuickControls2)
target_link_options(MyEuiApp PRIVATE "SHELL:-s TOTAL_MEMORY=33554432" "SHELL:-s ALLOW_MEMORY_GROWTH=1")
qt5_import_qml_plugins(MyEuiApp PATH_TO_SCAN "${CMAKE_CURRENT_SOURCE_DIR}/qml")
```

扫描器无法读取静态库内的 QML。请在扫描目录中列出依赖的 Qt 模块，并确认 Kit 已安装对应的静态插件。下面这组导入已在同时使用 `EButton` 和 `EUpload` 的浏览器应用中验证。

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

## 4. 常用功能：是什么、何时用、如何用

以下代码块是组件定义，均列出所需 imports。按第 3.5 节将根对象放入窗口，imports 留在文件顶部。信号处理器中的业务逻辑由应用实现。

### 4.1 主题、语言与配置

**是什么：** `ETheme` 控制全局明暗主题，`ELocale` 提供中英文内置文本，`EConfigProvider` 为子控件提供默认尺寸和局部配置。

**何时用：** 为整套应用统一外观，或让某一区域使用紧凑尺寸、禁用状态及局部语言设置。

```qml
import EUI 1.0
import QtQuick 2.15

EConfigProvider {
    width: 320
    height: 120
    locale: "en"
    size: EStyle.Small

    EButton {
        text: "紧凑按钮"
        anchors.centerIn: parent
    }
}
```

在窗口初始化或语言切换事件中设置 `ELocale.language = "zh"` / `"en"`、`ETheme.dark = false` / `true`。`size` 支持 `EStyle.Small`、`Medium`、`Large`；控件显式设置的尺寸优先于默认值。Provider 的 `disabled: true` 会禁用其子控件。

语言切换更新内置标签、提示和 Gallery 文本。你直接写入的 `text`、`label` 和业务数据不会自动翻译，应使用应用自己的翻译或绑定。内置语言资源位于 [zh.json](../source/qt5/imports/eui/i18n/zh.json) 和 [en.json](../source/qt5/imports/eui/i18n/en.json)。

Provider 的 `locale: "en"` 或 `"zh"` 只设置该内容区域中支持配置继承的控件文本，不改变全局语言。也可传入 `locale: ({name: "zh", texts: {SelectAnOption: "选择项目"}})` 覆盖局部内置文案。

自定义控件颜色可使用 `EPaletteManager.ThemePalette.textRegular(ETheme.dark)`、`surfaceComponent(ETheme.dark)` 等调色板方法；状态色使用 `fetchColorForStyle(EStyle.Primary)`。

### 4.2 表单与选择器

**是什么：** `EForm` 管理模型与校验规则，`EFormItem` 关联模型字段及输入控件；`ESelect` 将显示文本与选项值分开。

**何时用：** 设置页、用户信息编辑、筛选条件或提交前必须检查数据的表单。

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
        rules: ({name: [{required: true, message: "请输入姓名"}]})

        onSubmitted: {
            if (valid)
                console.log("提交姓名", model.name)
        }

        EFormItem {
            label: "姓名"
            prop: "name"
            width: parent.width

            EInput {
                width: parent.width
                placeholderText: "请输入姓名"
            }
        }
    }
    EButton {
        text: "提交"

        onClicked: form.submit()
    }
}
```

`prop` 对应模型字段，`submit()` 触发校验及 `submitted(valid, model)`。通过 `validate(callback)` 仅执行校验，`resetFields()` 恢复初始字段值，`clearValidate()` 清除校验反馈。存在异步规则时，在回调或完成信号中读取最终校验结果。

```qml
import EUI 1.0
import QtQuick 2.15

ESelect {
    width: 240
    value: "list"
    clearable: true
    textRole: "label"
    valueRole: "value"
    placeholderText: "选择视图"
    model: [{label: "列表", value: "list"}, {label: "网格", value: "grid"}]

    onChanged: console.log(value)
}
```

`textRole` 是用户看到的名称，`valueRole` 是业务使用的值。通过 `value` 设置当前选项；`clear()` 清空选择。选项对象可通过 `disabled: true` 禁止选择。

`ESelect` 刷新选项时按值匹配。为 `valueRole` 指定的字段提供唯一且稳定的值，避免把列表下标作为业务值。替换 `ESchemaForm.model` 可载入另一条记录，调用 `resetFields()` 会恢复当前记录的初始值并刷新联动选项。

`EInput` 和 `ETextArea` 的 `wordCount` 按 Unicode 码点计数，`maximumLength` 按 UTF-16 代码单元限制长度。例如，`😀` 计为 1 个码点，占 2 个代码单元。只读的 `EInput` 默认隐藏清除按钮。若需要保留清除操作，同时设置 `clearable: true` 和 `clearableWhenReadOnly: true`。

日期选择使用 `EDatePicker.value`，格式为 `yyyy-MM-dd`；`minDate` / `maxDate` 限制范围，`disabledDate(date)` 接收 JavaScript `Date`。内嵌日期面板用 `EDatePickerPanel`。

将 `ETimeSelect` 的 `editable` 设为 `true` 后，可以输入时间并按回车或移走焦点来确认。只接受 `timeOptions()` 中列出的时间。例如，选项从 `08:00` 开始，每隔 30 分钟一项，输入 `09:15` 会恢复原值。显示格式由 `format` 控制，`value` 始终使用 `HH:mm`。

使用 `ESwitch` 时，布尔状态可绑定到 `checked`，业务值可绑定到 `value`。用 `activeValue` 和 `inactiveValue` 指定开、关对应的值。运行中修改映射会保留开关状态，并更新当前值。需要把校验通过的变化写回模型时，在 `onValueChanged` 中处理。

`beforeChange` 可以返回布尔值或 Promise。返回 `false` 会保留原值。回调抛出异常或 Promise 被拒绝时，开关退出加载状态并发出 `changeRejected(message)`，用户可以重试。等待期间重复操作不会发起新请求。外部模型改变 `value` 或 `checked`、修改映射、替换回调、禁用开关或把 `loading` 设为 `false` 都会取消等待，迟到的结果会被忽略。

给 `ETransfer` 的每一行提供唯一的 `key`。数字 `1` 和字符串 `"1"` 是不同的键。用 `value` 绑定右侧的键列表。移动或排序后，绑定仍然有效。排序会保留暂未加载的选中项及其位置。刷新数据时，组件会清除已移到另一侧、已禁用或已移除条目的勾选。

`filterMethod(query, row)` 接收搜索文字和原始行数据。回调抛出异常时只隐藏当前行，设回 `null` 可恢复默认搜索。`moved(value, direction, keys)` 中的 `keys` 只包含实际移动的键，每个键只出现一次。没有条目移动时不会发出 `moved` 或 `changed`。

### 4.3 表格、树与长列表

**是什么：** `ETable` 将行模型与列配置分开；`ETree` 展示父子节点；`EListy` 为长列表提供按需创建与复用的委托。

**何时用：** 数据台账、文件层级、导航树以及需要滚动浏览的大量条目。

```qml
import EUI 1.0
import QtQuick 2.15

ETable {
    width: 640
    height: 280
    model: [{name: "Alice", score: 92}, {name: "Bob", score: 88}]
    columns: [
        {prop: "name", label: "姓名"},
        {prop: "score", label: "分数", width: 120, sortable: true}
    ]

    onRowClicked: console.log(index, row.name)
}
```

`columns[].prop` 对应行对象字段，`label` 是列标题。设置固定的视口高度，行委托通过 `ListView` 创建。`sort("score", "ascending")` / `sort("score", "descending")` 排序，空排序字符串清除排序；列需配置 `sortable: true`。

`currentRowIndex` 和 `selectRow(index)` 使用原始模型索引，排序后仍保持该含义。`currentRow` 返回选择的行，`clearSelection()` 清除选择。替换整个 `model` 数组以通知 QML 数据更新。编辑、筛选、树行、工具栏和导出等配置见 Gallery 的 `ETable` 页面。

表格导入、导出和保存 PDF 时，请用 `QUrl::fromLocalFile(path)` 构造本地文件 URL。文件名中的 `#` 会自动编码。带查询参数或片段的 `file:` 地址会被拒绝，原文件和表格数据保持不变。

调用 `table.importData(fileUrl, {type: "xlsx"})` 后，通过返回的 Promise 获取导入结果。组件按标签顺序跳过图表页，读取第一张数据工作表。顺序单元格可省略坐标，非空行末尾省略的列按空值处理。工作簿没有数据工作表、坐标重复或与行号不符时，导入返回 `false`，触发 `operationFailed` 并保留当前行。

使用 `table.exportData(fileUrl, {type: "xlsx"})` 导出时，单元格中的 CR、LF 和 CRLF 会原样保留。文本包含 XML 不支持的控制字符或无效 Unicode 时，导出返回 `false`，触发 `operationFailed` 并保留目标文件。修正数据后可以直接重试。

```qml
import EUI 1.0
import QtQuick 2.15

ETree {
    width: 320
    height: 240
    expandedKeys: ["root"]
    model: [{
        id: "root",
        label: "工作区",
        children: [{id: "docs", label: "文档"}]
    }]

    onNodeSelected: console.log(key, node.label)
}
```

给节点提供唯一字符串 `id` 作为稳定 key。通过 `select(key)` 选择节点，`setExpanded(key, expanded)` 设置展开状态；读取 `currentKey` / `currentNode` 获取选择。父节点禁用时，后代也会禁用。

按需加载子项时，设置 `lazy: true` 并为每条数据提供唯一且稳定的键。表格通过 `rowKey` 指定键字段，展开带有 `hasChildren: true` 的行时调用 `load(row, entry, resolve)`。可以调用 `resolve(children)`，也可以返回子行数组或 Promise。加载失败时会触发 `operationFailed("load", message)`，收起后重新展开即可重试。

树使用 `load(node, resolve, reject)`，成功时调用 `resolve(children)`，失败时调用 `reject(error)`。将叶节点标为 `isLeaf: true` 可避免多余请求。表格和树在替换 `model` 或 `load` 后都会忽略之前请求的响应。

列表组件按数据量和展示需求选择：

| 组件 | 用法 |
| --- | --- |
| `EList` / `EListItem` | 使用 JavaScript 数组展示标题、说明、头像及操作，支持分页和响应式网格；`grid` 可配置 `columns`、`gutter` 和 `itemHeight` |
| `EListy` | 将 JavaScript 数组赋给 `items`，设置视口宽高和 `rowKey`，默认按需创建、复用委托，适合长列表 |
| `EInfiniteScroll` | 需要直接使用 `QAbstractItemModel`、`ListModel` 或增量加载时使用 |

`EListy` 的条目可采用 `{id: 10, title: "Alpha", category: "A"}` 等对象，并设置 `rowKey: "id"`。用 `group: ({key: "category"})` 按字段分组；`group.key` 也接受 `(item) => key` 函数。更新列表时重新赋值 `items` 数组。

通过 `scrollTo(200)` 按像素滚动，或 `scrollTo({key: 10, align: "top", offset: 8})` 按稳定 key 定位；`align` 支持 `top/bottom/auto`。`scrollTo({groupKey: "A", align: "top"})` 定位到分组的首条数据。请求无效、key 重复或不存在时返回 `false`；分组回调失败时可读取 `errorString`。

自定义 `itemDelegate` 可以声明 `itemData`、`itemIndex`、`itemKey`、`groupKey` 和 `listControl` 属性，组件会更新这些字段。关闭 `virtual` 会缓存全部内容，适合少量数据。

### 4.4 文件上传与应用消息

**是什么：** `EUpload` 提供文件选择、队列及上传交互；`EApp` 为内容区域提供 `message`、`modal`、`notification` 管理器。

**何时用：** 选择附件、上传图片、提示保存结果或弹出业务确认。

```qml
import EUI 1.0
import QtQuick 2.15

EUpload {
    limit: 3
    width: 480
    maxFileSize: 5 * 1024 * 1024
    nameFilters: ["Images (*.png *.jpg)"]

    onSelected: function(files) { console.log("已选择", files.length) }
    onFailed: function(url, message) { console.log(String(url), message) }
    onSucceeded: function(url, response) { console.log(String(url), response) }
}
```

`succeeded` 和 `failed` 的第一个参数是文件 URL。需要文件名、上传进度或状态时，在 `onChanged: function(file, files) { ... }` 中读取 `file.name`、`file.percentage` 和 `file.status`。

默认 `autoUpload: false`，示例只选择本地文件。`maxFileSize` 以字节为单位，`limit: 0` 表示不限数量。设置 HTTP(S) 地址 `action` 后，调用 `submit()` 提交所有待上传和失败的文件，或调用 `upload(index)` 重试指定文件。

内置请求使用 multipart，`fieldName` 默认为 `"file"`。可用 `headers` 设置请求头，用 `data` 添加字段。字段值为对象或数组时会按 JSON 发送。请求头或字段名无效时会触发 `failed`，修正后可以重新提交。

开启 `autoUpload` 后，上传过程中新增的文件会排队。`beforeUpload` 返回 `false` 时，当前文件保留在列表中，后续文件继续上传。`abort(file)` 只取消一项，`cancel()` 停止整个队列，`removeFile(index)` 移除指定项。

从开始校验到请求结束，`uploading` 保持为 `true`。首次收到 `changed` 且文件状态为 `"uploading"` 时，同步调用 `abort(file)` 可以阻止该文件的请求发出。请求完成后，可在 `changed` 中清除成功项或重试失败项。应用直接替换 `fileList` 并移除当前文件或更改其 URL 时，旧任务会取消，其余排队文件继续上传。

使用 `addDirectories()` 添加目录时，`file.relativePath` 从所选目录内部开始。例如，选择 `photos` 后，`photos/2026/a.jpg` 的相对路径为 `2026/a.jpg`。文件或目录的本地 URL 不能带查询参数或片段。

Qt 5.15.2 单线程 WebAssembly Kit 缺少 Qt 的 HTTP multipart 接口，上传时需要由应用提供 `httpRequest(options)`。这个函数可以返回 Promise，也可以在成功时调用 `options.onSuccess(response)`、失败时调用 `options.onError(message)`，并通过 `options.onProgress(percentage)` 报告进度。

用 `app.message.open("已保存")` 显示消息，第 3.2 节的完整窗口演示了按钮触发消息的用法。也可通过 `app.useApp()` 获取当前实例的管理器。`EApp` 是内容容器，需放入已有窗口；保存数据或调用服务的逻辑由应用实现。

### 4.5 图表选择

| 组件 | 是什么 | 适用情况 |
| --- | --- | --- |
| `EChart` | 使用 Qt 原生绘制的折线、柱状和面积图 | 简单数值序列、较低运行开销、软件渲染 |
| `EECharts` | 通过 Qt WebEngine 承载本地 Apache ECharts 分发文件 | ECharts option、多种图表、图例、缩放和事件交互 |

原生折线图：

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

`EChart.type` 支持 `Line`、`Bar`、`Area`；`model` 可使用数值数组，也可使用 `{label, value}` 数据点数组，例如 `[{label: "周一", value: 12}, {label: "周二", value: 18}]`。`value` 是数值，`label` 用作横轴标签；省略标签时显示从 1 开始的序号。

`EECharts` 示例：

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

该组件的 ECharts 脚本、HTML 和桥接资源在插件内本地打包，加载图表引擎不需要 CDN；远程数据或图片是否需要网络由你的 `option` 决定。`option` 必须能通过 JSON 传输，因此 JavaScript formatter 函数不能通过此桥接发送。读取 `ready` / `errorString`，使用 `setOption()`、`dispatchAction()` 等方法，并监听 `clicked`、`legendSelected`、`dataZoomed`。

如果 ECharts 拒绝配置，可调用 `clear()` 恢复为空图表，或调用 `setOption(validOption)` 替换配置。等到 `ready` 为真后再发送图表操作。

在第 3.2 节的 `main.cpp` 中，将以下代码放在已有的 Qt 头文件之后，按应用使用的 Qt Kit 引入 WebEngine。

```cpp
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
#include <QtWebEngineQuick/qtwebenginequickglobal.h>
#else
#include <QtWebEngine/qtwebengineglobal.h>
#endif
```

在 `main()` 中，将初始化调用放在构造 `QGuiApplication` 的前一行。

```cpp
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
    QtWebEngineQuick::initialize();
#else
    QtWebEngine::initialize();
#endif
    QGuiApplication app(argc, argv);
```

在应用 `CMakeLists.txt` 的 `add_executable(MyEuiApp ...)` 后加入以下依赖。

```cmake
if(QT_VERSION_MAJOR EQUAL 6)
    find_package(Qt6 REQUIRED COMPONENTS WebEngineQuick WebChannel)
    target_link_libraries(MyEuiApp PRIVATE Qt6::WebEngineQuick Qt6::WebChannel)
else()
    find_package(Qt5 5.15 REQUIRED COMPONENTS WebEngine WebChannel)
    target_link_libraries(MyEuiApp PRIVATE Qt5::WebEngine Qt5::WebChannel)
endif()
```

Gallery 使用相同的启动顺序。部署应用时，一起分发与 Kit 匹配的 `QtWebEngineProcess`、Qt WebEngine 资源、语言文件和 QML 模块。[Gallery 入口](../example/src/main.cpp) · [Qt WebEngine 部署指南](https://doc.qt.io/qt-6/qtwebengine-deploying.html)

设置 `QT_QUICK_BACKEND=software` 时，`EECharts` 会显示不可用说明。使用交互图表时，请选择支持图形 API 的 Qt Quick 场景图后端。若渲染进程退出，可从 `failed(message)` 或 `errorString` 读取原因。Windows 上的 `QT_OPENGL=software` 用于选择 OpenGL 的软件实现。

### 4.6 布局、悬浮按钮与边框效果

**是什么：** `EFlex` 分配子项空间，`EFloatButton` / `EFloatButtonGroup` 提供悬浮操作入口，`EBorderBeam` 绘制沿边框运动的装饰流光。

**何时用：** 工具栏、可伸缩面板、固定位置的快捷操作，以及需要突出显示的卡片。

| 组件 | 关键配置 |
| --- | --- |
| `EFlex` | `gap` 设置间距，可使用数字或 `[horizontal, vertical]`；`justify` 支持 `start/center/end/space-between/space-around/space-evenly`，`align` 支持 `start/center/end/stretch` |
| `EFlexItem` | 包裹需要分配剩余空间的内容；`grow` / `shrink` 控制增长和收缩，`basis` 指定基础尺寸，`minSize` / `maxSize` 限制尺寸 |
| `EFloatButton` | 通过 anchors 或 x/y 放置；可设置图标、文字、徽标、提示和禁用状态 |
| `EFloatButtonGroup` | `trigger: "click"` 或 `"hover"` 展开菜单，空值表示常驻；`placement` 支持 `top/bottom/left/right` |
| `EBorderBeam` | 设置 `count`、`size`、`radius`、`duration`、`color` 等参数；`duration` 单位为秒，`running: false` 暂停，`reducedMotion: true` 停止并隐藏装饰 |

普通 `EFlex` 子项按现有尺寸排列，使用 `EFlexItem` 才启用增长和收缩。`basis: -1` 使用内容的隐式尺寸；自定义内容应提供 `implicitWidth/implicitHeight`，或显式设置 `basis`。不要同时给布局管理的子项设置位置 anchors。

悬浮按钮组的菜单可以超出组本身的边界，父项设置 `clip: true` 时会裁剪菜单。边框流光不捕获输入，内部内容仍可操作。完整交互与可复制的示例见 Gallery 中各组件页面。

### 4.7 一行调用动画

`EAnimation` 是 `import EUI 1.0` 提供的动画单例，不需要在页面中声明动画对象。

```qml
EAnimation.play(card, "fadeIn")
EAnimation.play(input, "shake")
EAnimation.play(card, "bounceIn")
EAnimation.play(card, "flipInY")
EAnimation.play(card, "slideInUp", { duration: 300, distance: 24 })
```

以上为独立的调用示例；`card`、`input` 是已有可视控件的 `id`。在事件中使用时，可写成 `onClicked: EAnimation.play(card, "fadeIn")`。

| 分类 | 完整效果名称 | 行为 |
| --- | --- | --- |
| 淡入淡出（18） | `fadeIn`、`fadeOut`、`fadeInUp`、`fadeInDown`、`fadeInLeft`、`fadeInRight`、`fadeOutUp`、`fadeOutDown`、`fadeOutLeft`、`fadeOutRight`、`fadeInTopLeft`、`fadeInTopRight`、`fadeInBottomLeft`、`fadeInBottomRight`、`fadeOutTopLeft`、`fadeOutTopRight`、`fadeOutBottomLeft`、`fadeOutBottomRight` | 带方向的效果同时移动；含上下左右和四个对角方向。 |
| 滑入滑出（8） | `slideInUp`、`slideInLeft`、`slideInDown`、`slideInRight`、`slideOutUp`、`slideOutDown`、`slideOutLeft`、`slideOutRight` | 上下左右滑动，同时淡入或淡出。 |
| 缩放（12） | `scaleIn`、`scaleOut`、`zoomIn`、`zoomOut`、`zoomInUp`、`zoomInDown`、`zoomInLeft`、`zoomInRight`、`zoomOutUp`、`zoomOutDown`、`zoomOutLeft`、`zoomOutRight` | scale 从 85% 缩放进入或退出；zoom 从 30% 缩放进入或退出，可组合方向位移。 |
| 旋转与滚动（13） | `rotateIn`、`rotateOut`、`rotateInUpLeft`、`rotateInUpRight`、`rotateInDownLeft`、`rotateInDownRight`、`rotateOutUpLeft`、`rotateOutUpRight`、`rotateOutDownLeft`、`rotateOutDownRight`、`spin`、`rollIn`、`rollOut` | rotate 绕中心或对应角旋转进入、退出；roll 组合位移与旋转；spin 旋转一周。 |
| 弹跳（11） | `bounce`、`bounceIn`、`bounceOut`、`bounceInUp`、`bounceInDown`、`bounceInLeft`、`bounceInRight`、`bounceOutUp`、`bounceOutDown`、`bounceOutLeft`、`bounceOutRight` | 弹跳强调，或带回弹的进入、退出；支持上下左右。 |
| 翻转（5） | `flip`、`flipInX`、`flipInY`、`flipOutX`、`flipOutY` | flip 绕 Y 轴翻转一周；X/Y 变体绕对应轴进入或退出。 |
| 强调与反馈（12） | `shake`、`pulse`、`shakeX`、`shakeY`、`swing`、`tada`、`wobble`、`jello`、`rubberBand`、`flash`、`heartBeat`、`headShake` | 横向或纵向抖动、脉冲、摇摆、欢呼、晃动、弹性扭曲、拉伸、闪烁和心跳；shake 是 shakeX 的兼容名称。 |
| 快速倾斜滑动（4） | `lightSpeedInLeft`、`lightSpeedInRight`、`lightSpeedOutLeft`、`lightSpeedOutRight` | 左右位移与倾斜，同时淡入或淡出。 |

`EAnimation.effects` 返回全部 83 个效果名称。第三个参数可省略，支持以下选项：

| 选项 | 默认值 | 取值 |
| --- | --- | --- |
| `duration` | `300` | 非负整数，单位毫秒；`0` 立即完成，最大值为 `2147483647` |
| `distance` | `24` | 位移或抖动距离，单位像素；范围 `0`～`1000000`，影响方向位移、弹跳和抖动 |
| `easing` | `Easing.OutCubic`；强调类和弹跳为 `Easing.Linear` | Qt 常规缓动枚举，例如 `Easing.InOutSine`；不支持需要额外控制点的曲线 |

`play()` 成功返回 `true`。空目标、未知效果、未知选项或非法数值返回 `false`，不会中断当前动画。同一控件再次调用会替换当前动画，不会叠加视觉变换；不同控件可以同时播放。

`EAnimation.stop(target)` 停止播放并清除动画位移、缩放、旋转、翻转和倾斜，恢复动画控制前的透明度；目标没有动画记录时返回 `false`。动画保留原有 anchors、位置、旋转、缩放及属性绑定。所有退出效果完成后透明度为 `0`；再次进入恢复原透明度，原本透明的控件进入至 `1`。强调效果结束后恢复原状态。

动画只控制视觉效果，不改变 `visible`、`enabled` 或布局占位；透明控件仍可能接收输入，应由业务逻辑管理交互状态。Gallery 的“视觉效果 → 动画”页面提供 8 个分类及全部效果的筛选预览、参数调整、一行调用代码和完整示例源码。

### 4.8 1.2.0 桌面应用组件

以下桌面组件在软件版本 `1.2.0` 中引入。当组件目录的 `introducedIn` 与当前构建版本一致时，Gallery 会在侧栏、总览分类卡片和组件详情中显示“新增”标记。v1.5.0 标记了 52 个新组件，已有组件保留原来的引入版本。

| 组件 | 用途 | 关键接口 |
| --- | --- | --- |
| `EFilePicker` | 打开文件或选择保存位置 | `mode: "open" / "save"`、`multiple`、`nameFilters`、`folder`、`value`、`picked(value)` |
| `EFolderPicker` | 选择已有目录 | `folder`、`value`、`picked(value)`；预设 `mode: "folder"` |
| `EToolBar` | 统一操作栏，宽度不足时使用溢出菜单 | `model`、`showText`、`size`、`spacing`、`alignment`、`command(value, item)` |
| `ECodeView` | 只读源码展示与复制 | `code`、`language`、`highlight`、`showLineNumbers`、`showCopy`、`copy()` |
| `ECommandPalette` | 搜索和执行应用命令 | `model`、`shortcut`、`query`、`open()`、`closeOnTrigger`、`command(value, item)` |
| `EWizard` | 分步骤配置或导入流程 | `model`、`currentIndex`、`beforeLeave`、`next()`、`previous()`、`finish()`、`reset()` |

文件选择使用平台对话框。`EFilePicker.value` 在单选、保存和目录模式下为 URL 字符串，多选打开时为 URL 数组；显示文字会转换为本地路径。`open()` 打开对话框，`close()` 关闭，`clear()` 清空。`acceptSelection(urls)` 用于提交外部选择，校验失败发送 `selectionRejected(reason)` 并保留原值。保存模式只选择位置，不写入文件；实际写入由应用完成。

在 Windows 上，`open()` 返回 `true` 表示已接受打开请求。使用 `popupVisible` 观察对话框状态，用 `picked(value)` 接收结果。调用选择器的 `close()` 可以撤销尚未显示的请求，并保留原值。禁用 `EUpload` 或切换 `directory` 也会撤销待显示的选择窗口。要停止上传队列，请调用 `cancel()`。

```qml
EFilePicker {
    width: 360
    mode: "open"
    multiple: true
    nameFilters: ["Text files (*.txt *.qml)", "All files (*)"]

    onPicked: console.log(value)
}
```

工具栏和命令面板的模型项支持 `text`、`command`、`iconSource`、`enabled`、`visible` 和 `handler(item)`，也可设置 `action` 为 Qt Quick Controls `Action`。工具栏还支持 `separator`、`checkable`、`checked`、`shortcut`；命令面板支持 `description`、`keywords`。执行后发送 `command(value, item)`，异常发送 `failed(message)`。命令面板默认使用 `Ctrl+Shift+P`，设为 `""` 可禁用该快捷键。

```qml
EToolBar {
    width: 360
    model: [{text: "打开", command: "open", iconSource: EIcons.FOLDER},
        {text: "保存", command: "save", iconSource: EIcons.COPY}]

    onCommand: console.log(value)
}
```

`ECodeView` 高亮 `qml`、`javascript` 或 `js`，其他语言按纯文本颜色展示；不会解析或执行源码中的 HTML。`copy()` 复制原始源码，包括制表符；文本选择复制则使用显示文本，制表符展示为四个空格。

向导模型项使用 `{title, description, disabled, component}`，其中 `component` 是页面的 `Component`。默认首次进入才加载并保留页面内容。`beforeLeave(from, to)` 返回 `false` 阻止导航，返回 Promise 时等待完成，`busy` 为 true；完成操作的 `to` 为模型长度。`completed()` 后可调用 `reset()` 重新开始，`canceled()` 由应用决定如何关闭或清理。`allowJump` 允许点击步骤条跳转，仍执行离开校验。

```qml
EWizard {
    id: wizard

    width: 520
    model: [{title: "基本信息", component: firstPage},
        {title: "确认", component: reviewPage}]
    beforeLeave: function(from, to) {
        return to <= from || from !== 0 || wizard.currentPage.text.length > 0
    }

    Component {
        id: firstPage

        EInput { placeholderText: "输入名称" }
    }
    Component {
        id: reviewPage

        EText { text: "确认后点击完成" }
    }
}
```

### 4.9 1.3.0 对比、导航、工作组件与交互扩展

`1.3.0` 引入 ECompare 等 26 个公开类型，并补充密码规则、穿梭框拖动排序、动态弹窗、右键定位、图片缩略图/翻转/保存及标签头像。该版本为 Gallery 增加 149 个可运行场景，属性说明提供中英文。完整入口、模型和操作方法见[新增组件与功能扩展](primevue-completion.md)。

### 4.10 1.3.1 本地图片示例

头像、轮播、图片预览、上传、图片对比和视觉效果示例使用随 Gallery 打包的本地图片，无需下载远程示例图片。图片预览只在打开并启用缩略图时加载缩略图；错误示例需点击后才触发。

示例中的 `qrc:/example/images/gallery/...` 属于 Gallery 资源。复制到自己的应用时，将图片 URL 替换为自己的本地或 qrc 资源，并在应用的资源文件中声明；接入图片组件不需要复制 Gallery 的全部图片。资源来源与许可见[图片资源说明](../assets/images/gallery/README.md)。

`EImage` 和 `EImageViewer` 的 `downloadPreview(fileUrl)` 将预览中的原图保存到本地文件。可直接传入保存选择器返回的文件 URL。保存网络图片时，`downloadBusy` 为 `true`。收到 `downloaded` 后即可读取文件。下载失败会发出 `downloadFailed`，保留原文件，允许重试。

![EUI 1.4.1 使用本地资源的图片示例](screenshots/1.4.1/image-zh.png)


## 5. 使用 Gallery 学习组件

Gallery 左侧提供分类导航和名称搜索；`Ctrl+K` 聚焦搜索框。右上角切换语言和主题。每个组件页面包含可操作的示例卡片、源码按钮及页面下方的 API 文档。

在 `EBacktop` 的“切换回顶目标”示例中，先切换到列表 B，再点击回顶按钮。列表 A 会保留原来的滚动位置。再次切换即可控制列表 A。

在 `EMediaPlayer` 的错误示例中，点击“加载不存在的文件”查看错误，再清空地址。清空后时长归零，错误提示消失。输入可播放的媒体 URL 即可重新加载。

官网的组件页可以直接编辑和运行 QML。`EIcon` 支持按名称搜索，例如 `EIcons.arrow`。在线表格使用示例头像，列布局只在当前预览中生效。文件选择、上传、媒体播放和 `EECharts` 依赖桌面环境，这些示例在网页上提供源码和运行说明。

![按钮页的源码面板：交互预览、展开源码与复制源码](screenshots/1.4.1/source-zh.png)

推荐按以下顺序学习：

1. 搜索控件名，例如 `EInput`，先在预览中验证所需交互。
2. 展开对应卡片的源码，确认输入模型、关键属性和事件处理器。
3. 复制源码到已有窗口，调整布局及业务文字。
4. 阅读页面下方的 API，确认默认值、信号参数和方法用途。
5. 为自己的业务模型、提交或网络请求编写逻辑，并验证实际结果。

### Gallery 软件更新

Gallery 启动时检查新版本。点击顶部的更新按钮查看版本信息；有新版时点击“立即更新”，可在面板中查看下载和安装进度。更新完成后 Gallery 自动重启，语言、主题和用户设置保留。网络连接失败时可点击“重新检查”。

更新需要安装目录的写入权限和足够的可用空间。无法直接更新时，可从 [GitHub Releases](https://github.com/lihechuan/EUI/releases) 下载适合当前系统和架构的版本。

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

- `EColorPicker` 设置 `gradientEnabled: true` 后，用 `setGradient(stops, angle)` 传入至少两个包含 `position` 和 `color` 的色标。位置范围为 0 到 1。用 `gradientConfirmed` 接收确认后的结果。
- `EStatistic` 设置 `animated: true`、`startValue: 0` 和 `duration: 600`，即可在 600 毫秒内滚动到目标数值。倒计时保持原来的计时逻辑。
- `EFloatButtonGroup` 设置 `trigger: "click"` 和 `arc: true`，用 `arcRadius`、`startAngle` 和 `spanAngle` 控制半径、起始角和扫过的角度。
- `EText` 设置 `gradientColors: ["#409eff", "#67c23a"]` 可显示渐变标题，清空数组可恢复原色。渐变适用于单行纯文本。

**试用单元格重算**

将下面的 QML 作为页面内容。B1 初始结果为 42。将 A1 改为 8，B1 会更新为 56。

```qml
import EUI 1.0
import QtQuick 2.15

ESpreadsheet {
    height: 320
    width: 640
    sheets: [{name: "Sheet1", cells: {A1: "6", A2: "7", B1: "=A1*A2"}}]
}
```

单元格采用 A1 地址。`=Sheet1!B1` 读取另一张表的单元格，`=SUM(Sheet1!A1:A3)` 对该表的一段区域求和。表名含空格时用单引号括起，例如 `=SUM('Q1 Orders'!B2:B8)`。表名中的单引号写两次。支持四则运算、括号、`SUM`、`AVERAGE`、`MIN`、`MAX`、`COUNT`、`PRODUCT`、`MEDIAN`、`ABS`、`SQRT` 和 `ROUND`。引用也可写成 `$A$1`、`A$1` 或 `$A1`。例如 `=ROUND(MEDIAN(A1:A5), 2)` 会把中位数保留两位小数。`ROUND` 的第二个参数为 -15 至 15 的整数，负数表示舍入到十位、百位等。单元格引用形成环时会显示 `#CYCLE!`，计算超过限制时显示 `#LIMIT!`。

聚合函数会忽略引用中的空白和非数值文本。若 A1 为空，A2 为文字，A3 为 6，`=COUNT(A1:A3)` 的结果为 1。`ROUND` 遇到正好一半时向远离零的方向舍入，例如 `=ROUND(-1.005, 2)` 得到 -1.01。

**格式与运行环境**

- `EDocumentEditor` 支持 DOCX 段落、基础文字样式、页眉页脚和矩形表格。单元格可跨行、跨列合并，支持多段文字和换行。导出时使用等宽列和统一边框。单表最多 63 列，每份文档按合并前的网格计算，最多 10,000 格。嵌套表格、不规则合并、嵌入图片和编号不保证保真。导入后请检查 `partialImport`，出现提示时另存副本。编辑内容含无法保存的表格结构时，保存会失败并保留已有文件。可用 `EPrintPreview` 检查分页再导出 PDF。
- `EFileExplorer` 只读浏览指定根目录。使用本地文件 URL，并在应用中明确选择根目录。`ESystemTrayIcon` 需要桌面环境提供系统托盘。
- `EBarcode` 默认使用 EAN-13。用 `format` 选择 `EAN-13`、`EAN-8` 或 `UPC-A`，分别输入 12、7 或 11 位数字即可补齐校验位，也可输入完整条码进行校验。用字符串传递数字以保留前导零。`ESignature` 保存手写笔迹图像。
- `EEquation` 支持上下标、分数、带指数的根式、希腊字母、常用函数和关系符号。例如 `\sqrt[3]{x}`、`\bar{y}`、`\underline{z}` 与 `\text{m/s}`。在 QML 或 C++ 字符串里需要把反斜杠写成 `\\`。`\text` 内只接受不含反斜杠或花括号的普通文字。遇到未支持的 TeX 指令时检查 `errorString`。
- `ELottie` 可播放实色、形状和空图层，支持关键帧与最多 32 级父子变换。每层可带一个闭合、不反转、完全不透明的静态加法蒙版。动态蒙版、遮罩图层和特效不受支持。父图层缺失或出现循环引用时加载失败。
- `EMapView` 显示本地 GeoJSON 点、线、多边形及对应的多对象类型，支持 `FeatureCollection` 和 `GeometryCollection`。坐标按经度、纬度排列。点标记优先显示 `properties.label`，其次是 `properties.name`。点击标记可通过 `markerClicked` 读取属性。隐藏图层会隐藏对应标记。组件不请求在线底图。
- `EPdfViewer` 优先使用 Qt PDF，在缺少原生后端时使用 Qt WebEngine。Qt 5 的 WebEngine 内置阅读器对跳页和缩放支持有限。请安装与编译工具链匹配的 Qt PDF 开发文件和 Qt WebEngine QML 模块。

## 6. 常见问题

| 现象 | 检查方式 |
| --- | --- |
| `module "EUI" is not installed` | 导入路径是否指向完整 `EUI/` 的父目录？目录里是否有 `qmldir`？ |
| 插件无法加载或提示 DLL 缺失 | 检查 Qt 版本、架构、编译器及 Debug/Release 一致；检查插件依赖和 Qt 运行库是否齐全 |
| 只复制了 QML，主题或工具不可用 | 复制完整构建产物，包含编译后的插件 |
| `cl`、`ninja` 或 Qt 找不到 | 使用 Developer PowerShell，确认工具在 PATH 中，并修正 `CMAKE_PREFIX_PATH` |
| 更新表格或树数组后 UI 不刷新 | 重新赋值一个新的 `model` 数组；避免只原地修改普通 JavaScript 数组 |
| 语言切换后业务文字未改变 | `ELocale` 只管理内置文本；给业务 `text` / `label` 添加应用自己的翻译绑定 |
| 选择文件后未上传 | 默认不会自动发送；配置 `action`，调用上传方法或启用 `autoUpload` |
| `EECharts` 提示软件后端不可用 | 移除 `QT_QUICK_BACKEND=software`，确认宿主初始化、图形后端及 WebEngine 模块 |
| 品牌图标或视频无法显示 | 检查 SVG 插件或 Multimedia 后端及支持的媒体格式 |
