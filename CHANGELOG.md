# 更新记录 / Changelog

记录各版本的功能、修复和兼容性变化。

Features, fixes, and compatibility changes for each version.

## 2026-12-24 · 1.5.1

1. 优化按钮、标签、表单和菜单的字号、文字对比度与对齐方式，统一单行和多行输入框的字数统计。
2. 窄窗口下优先显示完整页码，修复表格筛选后出现空页以及外部页码与分页栏不同步的问题。
3. 选项重排后保留选中值，修复动态表单切换记录或重置后联动选项未刷新的问题。
4. 修复只读、禁用和加载期间仍能清空输入、修改数值或选中禁用项的问题。
5. 忽略过期请求和组件销毁后的异步结果，修复对话框和抽屉重复触发关闭回调、立即重开时内容消失或焦点丢失的问题。
6. 修复电子表格的小数舍入、空白和文本引用计算，以及透视表同名列覆盖行名称的问题。
7. 条件构建器按行类型创建编辑控件，缩短页面打开时间。补齐 Gallery 和官网的双语属性说明。

English: Improve font sizing, contrast and alignment in controls. Count Unicode code points consistently in single-line and multiline inputs. Keep page numbers readable in narrow layouts and synchronize pagination after filtering. Preserve selections when options change and refresh dependent fields when a form resets or switches records. Respect read-only, disabled and loading states during mouse and keyboard input. Ignore stale responses and callbacks after a control is destroyed. Prevent duplicate close callbacks and fix blank content and lost focus when dialogs or drawers reopen immediately. Correct spreadsheet rounding and aggregation of blank and text cells. Preserve pivot table row labels when column names collide. Load only the editors each filter row needs and update bilingual API descriptions in the Gallery and on the website.

## 2026-12-23 · 1.5.0

1. 新增 52 个组件，涵盖动态表单、电子表格、文档编辑、甘特图、地图和多文档工作区。
2. 为颜色选择器和文字增加渐变效果，为统计数值增加动画，为浮动按钮组增加圆弧布局。
3. 支持 DOCX 表格与合并单元格读写、PDF 导出、跨工作表公式，以及 EAN-13、EAN-8 和 UPC-A 条码生成。
4. Gallery 增加 264 个示例，更新中英文组件说明和 API 文档。
5. 修复官网在线示例的打印预览空白和连续单击被误判为双击的问题。

English: Add 52 components for dynamic forms, spreadsheets, document editing, Gantt charts, maps and desktop workspaces. Add gradients to the color picker and text, animate statistic values and arrange floating buttons along an arc. Support merged DOCX table cells, PDF export, cross-sheet formulas and EAN-13, EAN-8 and UPC-A barcodes. Add 264 Gallery examples and update the Chinese and English component and API documentation. Fix blank print previews and incorrect double-click detection in the online QML examples.

## 2026-12-21 · 1.4.1

1. 修复表格和树在更换数据或加载函数后仍显示旧请求结果的问题。表格加载失败后可重新展开行重试，树节点加载完成后按最新勾选状态联动。
2. 修复分页初始页码被重置、日期与时间范围显示不完整、颜色选择器首次打开时透明度不正确的问题。
3. 图片预览和分段选择器支持 C++ 的 `QStringList`。修复引导步骤切换目标后仍跟随旧目标滚动的问题。
4. 调整 Gallery 的侧栏定位、图标网格和窄窗口布局。滚动动画示例随界面语言切换。

English: Ignore stale table and tree responses after the model or loader changes. Retry failed table loads on expansion and apply the current parent selection to newly loaded tree nodes. Preserve the initial page number, display both ends of date and time ranges and show the correct opacity when the color picker opens. Accept C++ `QStringList` values in image previews and segmented controls. Keep tours attached to the current target when scrolling. Improve sidebar positioning, icon grids and narrow layouts in the Gallery. Localize the scroll animation examples.

## 2026-12-15 · 1.4.0

1. Gallery 的 API 表支持选中复制，窄窗口中说明自动换行到属性下方。补充或改写 103 个组件的 523 项属性说明。
2. 修复切页或卸载窗口后侧栏和提示框仍尝试弹出的问题，去除文件选择和标签清空按钮按下时多余的背景色块。
3. 修复穿梭框更新模型后丢失勾选和排序、消息与通知关闭后占位的问题。改进分隔条、树节点和窗口标题栏的尺寸同步。
4. 兼容 Qt 6.12 对同名属性的覆盖规则。Windows 下使用 Qt 5 构建时，可通过 `EUI_OPENSSL_DIR` 指定 OpenSSL 运行库目录。

English: Makes Gallery API text selectable and moves descriptions below their fields on narrow screens. Revises 523 property descriptions for 103 components. Prevents delayed overlays from opening after navigation or window removal and removes extra pressed backgrounds from inline buttons. Preserves transfer selections and ordering, releases closed message and notification slots, and fixes splitter, tree and window layout updates. Supports Qt 6.12 property overrides and an explicit OpenSSL directory for Qt 5 on Windows.

## 2026-12-14 · 1.4.0

1. 静态 SDK 支持在同一目录安装多种构建配置，并适配单线程 WebAssembly 工程。
2. 上传在异步校验和发送前均可取消。取消、移除和重试时保留队列中的其他文件，旧请求的回调不会覆盖新状态。
3. 修复开关异步校验过期后覆盖新值、时间输入失焦后重复提交以及穿梭框单行筛选异常影响整栏的问题。
4. 表格导出、打印和图片保存失败时保留原文件。同步修订开关和上传组件的 API 与官网信号说明。

English: Supports multiple static SDK configurations in one prefix and single-threaded WebAssembly consumers. Keeps upload queues intact across asynchronous validation, cancellation, removal and retry. Rejects stale switch callbacks, prevents duplicate time submissions and isolates transfer filter errors to one row. Preserves existing files when exports, printing or image saves fail. Updates the switch and upload API references.

## 2026-12-12 · 1.4.0

1. XLSX 导入保留合法的空单元格、布尔值和换行，跳过排在数据表之前的图表页。
2. 拒绝重复坐标、行号不匹配和无效数字等异常数据。导入失败后保留原表格，修正文件后可以重试。

English: Preserves blank cells, booleans and line breaks when importing XLSX files and skips leading chart sheets. Rejects duplicate cells, inconsistent row numbers and invalid numbers without replacing the current rows, so a corrected file can be imported again.

## 2026-12-11 · 1.4.0

1. 新增可安装和迁移的静态 QML 插件，外部工程可通过 `find_package(EUI)` 链接 `EUI::Plugin`。Gallery 默认从应用目录加载动态插件，初始化引擎时保留宿主字体。
2. 修复树形表格编辑与选择时原始行对象丢失的问题，校正头像组折叠计数和间距布局的尺寸。
3. 修复日期面板的键盘导航和选区更新，并允许图表在配置错误后清空并重新绘制。

English: Adds an installable, relocatable static QML plugin for CMake consumers through EUI::Plugin. Loads dynamic Gallery plugins locally and preserves the host font. Keeps tree table row identity during edits and selection, corrects avatar and spacing measurements, fixes date panel keyboard navigation and selection, and lets charts recover from invalid options.

## 2026-12-10 · 1.4.0

1. 日期、时间和选择控件按需创建弹层内容，减少表单首次加载开销。修正输入框前后插槽的像素对齐和命令面板高度。
2. 修复鼠标从悬浮按钮移入菜单时菜单提前收起、重复点击日程当前视图时选中状态丢失的问题。
3. 修正 Gallery 滑块示例的百分比范围，补充 Windows 窗口边缘缩放与 macOS 运行库安装检查。

English: Defers popup content for date, time and select controls, aligns input addons and sizes the command palette to its contents. Keeps floating menus open when the pointer enters them and preserves the active scheduler view on repeated clicks. Corrects slider example ranges and adds Windows resize and macOS runtime installation checks.

## 2026-11-11 · 1.3.3

1. 保留 `ESteps.active` 的有效绑定，使 Wizard 在前进、后退、完成、重置和替换模型后同步步骤条。
2. 修复 Anchor 清空滚动目标后保留旧选中项及访问空对象的问题。
3. 修复 Card 和 Statistic 移除内容槽后保留旧尺寸，以及重新启用插槽时的 Loader 绑定循环。
4. 修复 DynamicDialog 零时长退出时先回传拒绝结果的问题，并保护延迟完成回调中的对象生命周期。
5. 修复 CommandPalette 连续筛选后立即缩放时使用旧列表高度的问题。
6. 修复 Image 切换错误占位内容时的 Loader 绑定循环，并显式声明预览键盘和滚轮事件参数，消除 Qt 6 参数注入警告。
7. 修复 Collapse 和 Timeline 移除内容插槽后残留旧高度及恢复时的 Loader 绑定循环。
8. 修复 InfiniteScroll 到达加载距离边界时未触发加载的问题。
9. 修复 Terminal 异步处理器重复回调时覆盖首次结果并重复发送完成通知，以及输出转换失败后一直处于忙碌状态的问题。
10. 修复高 DPI 软件渲染下背景采样与圆角裁剪使用错误区域，导致内容被放大或偏移的问题。
11. 修复 Calendar 范围比较包含时分秒时排除首日或末日的问题，统一按日判断范围边界。
12. 修复 Ripple 在零缩放首帧仍绘制孤立像素的问题。
13. 修复 BorderBeam 在小数尺寸或高 DPI 下反复绘制时边缘颜色残留、逐渐加深的问题。
14. 修复 Deferred 和 AnimateOnScroll 初始位于显式视口外时，随祖先移动进入视口后仍不更新，以及同级视口或其祖先移动后可见状态未更新的问题。
15. 修复 DynamicDialog 保留内容后切换组件时使用新参数重复创建旧组件的问题。

English: Keeps DynamicDialog component and parameter updates together so switching retained content does not recreate the old component with new parameters. Makes Deferred and AnimateOnScroll track movement of their ancestors, explicit viewports, and viewport ancestors. Prevents BorderBeam edge pixels from accumulating on repeated paints with fractional canvas sizes or high DPI. Hides the Ripple wave at zero scale to avoid a stray pixel on its initial frame. Keeps Calendar range boundaries inclusive for the entire first and last calendar days. Fixes backdrop sampling and rounded clipping using the wrong source region on high-DPI software rendering. Keeps Terminal asynchronous completion results and notifications single-shot, and completes commands with an error when their output cannot be converted to text. Fixes missed InfiniteScroll loads at the distance boundary, stale Collapse and Timeline content heights after delegate removal, and Loader binding loops when restoring these delegates. Preserves valid step bindings so Wizard navigation, completion, reset, and model changes keep the step indicator synchronized. Clears Anchor selection safely when its target is removed. Removes stale Card and Statistic slot sizes and reactivation binding loops. Keeps DynamicDialog completion results correct with zero-duration exits and guards deferred callbacks. Updates CommandPalette height after batched filtering and resizing. Removes Image error-delegate Loader binding loops and Qt 6 preview event-parameter warnings.

## 2026-10-20 · 1.3.2

1. 修复表单异步校验在重新校验、修改输入、清除、重置或销毁后仍等待旧结果的问题，避免过期回调覆盖当前校验状态。
2. 修复表单设置包含点号的字段名时误改嵌套数据的问题，优先匹配已存在的完整字段名。
3. 修复应用窗口动态替换或移除操作栏后宽度绑定未正确恢复的问题。
4. 改善 Gallery 左侧导航菜单文字的渲染清晰度，修复离屏图层导致的文字边缘锯齿。

English: Fixes asynchronous form validation remaining pending or applying stale results after revalidation, input changes, clearing, resetting, or destruction. Makes form setters prefer existing literal field names containing dots over nested paths. Restores width bindings when application window bars are replaced or removed. Improves Gallery sidebar text clarity by removing the offscreen layer that caused jagged text edges.

## 2026-10-15 · 1.3.1

1. 为头像、轮播、图片预览、上传、对比及视觉效果示例接入本地图片资源。
2. 修复 macOS 从图形界面准备 Qt 6 运行环境时无法找到 CMake 或 Ninja 的问题。
3. Qt 6 准备阶段使用循环进度条，进入安装后显示实际百分比，并完善中英文提示。
4. 修复循环进度条到达右端时整体跳回左端的问题，使移出与进入的部分连续衔接。
5. 图片预览仅在打开并启用缩略图时加载缩略图；错误示例改为点击后触发，避免打开页面时产生缺失图片警告。

English: Adds bundled local images to Gallery examples. Fixes CMake and Ninja discovery when preparing the Qt 6 runtime from macOS GUI applications. Shows indeterminate progress during runtime preparation and measured progress during installation. Makes linear indeterminate progress wrap continuously between the right and left edges. Defers preview thumbnails until needed and triggers the image error example only on request.

## 2026-10-15 · 1.3.0

1. 新增浮动标签、内嵌标签、关联标签、输入组合、旋钮和列表框。
2. 新增图片与内容对比、排序列表、组织图、分段计量和胶囊标签。
3. 新增字段分组、视口延迟加载、原位编辑、滚动动画、涟漪和焦点约束。
4. 新增停靠栏、多列菜单、响应式侧边导航、动态弹窗服务和交互终端。
5. 新增排程、任务看板和富文本编辑器，支持事件移动、任务拖拽及文本格式编辑。
6. 为既有组件增加密码强度与规则提示、穿梭框排序与跨栏拖动、右键坐标定位，以及图片缩略图、翻转和原图保存。
7. Gallery 增加 26 个组件入口和 149 个功能展示，同步中英文 API、类型提示及使用说明。
8. 修复自定义插槽尺寸循环、组件销毁及空数据异常、菜单弹窗时序、排程语言切换和深色示例文字对比度，完善 Qt 6 信号处理兼容性。
9. 优化无头像标签的加载开销。

English: Adds 26 public types covering field labels, grouped inputs, knobs, list boxes, content comparison, ordering, organization charts, meters, chips, containers, effects, focus management, navigation, dynamic dialogs, a terminal, a scheduler, a task board, and rich text editing. Extends password feedback, transfer ordering and dragging, context menu positioning, and image preview and saving. Gallery adds 149 runnable scenarios with bilingual API and usage documentation. Fixes slot sizing loops, lifecycle and null-data errors, popup timing, scheduler localization, dark-theme contrast, and Qt 6 signal handlers. Avoids unnecessary avatar loading in tags.

## 2026-10-15 · 1.2.0

1. 新增 `EFilePicker`、`EFolderPicker`，支持打开文件、多选、保存位置和目录选择。
2. 新增 `EToolBar`，支持操作排列、分隔、可切换操作、Qt Action 和溢出菜单。
3. 新增 `ECodeView`，支持 QML / JavaScript 高亮、行号、选择、滚动和源码复制；Gallery 源码面板复用该组件。
4. 新增 `ECommandPalette`，支持快捷键打开、搜索和键盘执行命令。
5. 新增 `EWizard`，支持步骤页面保留、前后导航、同步及异步离开校验。
6. Gallery 导航、总览和详情标记本版本新增组件，总览集中展示新增入口。
7. 修复 Qt 6 输入框、表单和穿梭框的尺寸绑定循环，以及 C++ 列表在表格、树选择器和级联选择器中的兼容问题。
8. 补齐更新空闲状态的中英文文案，修复数值输入框的按钮边界和开关销毁后的延迟回调。
9. 规避 Qt 5.15.2 Windows x64 的 JIT 异常表写入和嵌套异步创建崩溃，该环境下 Gallery 使用同步页面加载。
10. 修复 Qt 6 表格按行对象展开和选择器索引同步、抽屉拖动缩放、点击菜单意外关闭及图表加载事件参数兼容问题。

English: Adds file/folder pickers, a toolbar with overflow and Qt Action support, a reusable code view, a command palette, and a wizard with synchronous/asynchronous navigation validation. Gallery navigation, overview, and detail pages identify components introduced in the current version. Fixes Qt 6 sizing loops and C++ list compatibility in tables, tree selectors, and cascaders; fills the idle update translations, corrects spin-box bounds and deferred switch callbacks, and avoids the Qt 5.15.2 Windows x64 JIT unwind-table and nested asynchronous creation crashes by loading Gallery pages synchronously on that platform. Also fixes Qt 6 row-object expansion, selector index synchronization, drawer resizing, click-triggered menus closing unexpectedly, and chart loading-event parameters.

## 2026-10-13 · 1.1.0

- 新增 `EAnimation` 单例，提供 `play(target, effect, options)` 一行调用和 `stop(target)` 停止重置。
- 提供 83 个动画预设，覆盖淡入淡出、滑动、缩放、旋转与滚动、弹跳、翻转、强调反馈和快速倾斜滑动；保留已有布局及属性绑定。
- Gallery 新增动画页面，支持分类筛选、时长与距离调整、预览和复制源码；同步中英文使用说明。
- 为 EUI 自身代码添加 MIT 许可证，整理第三方许可和版权声明。
- 在中英文首页添加安装版、免安装版和 SHA-256 下载入口。
- 补齐贡献指南、Bug / 功能请求模板和 PR 模板。

English: Adds the `EAnimation` singleton with one-line playback and stop/reset, 83 animation presets that preserve layout and property bindings, and a Gallery page with category filters, timing/distance controls, previews, and copyable source. Includes bilingual animation documentation, the EUI MIT license and third-party notices, bilingual downloads and compatibility information, and contribution and feedback templates.

## 2026-10-13 · 1.0.0

- 首次发布 Windows x64 Gallery 安装版、免安装 ZIP 和 SHA-256 校验文件。
- Gallery 提供组件交互示例、源码复制、中英文切换和明暗主题。
- 提供中英文接入和组件使用指南。

English: First Windows x64 Gallery installer and portable release, with checksums, interactive component examples, source copying, language/theme switching, and bilingual integration and component usage guides.
