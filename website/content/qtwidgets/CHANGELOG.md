# 更新记录 / Changelog

## 2026-12-23 · 1.5.0

1. 新增 52 个组件，涵盖动态表单、电子表格、文档编辑、甘特图、地图和多文档工作区。
2. 为颜色选择器和文字增加渐变效果，为统计数值增加动画，为浮动按钮组增加圆弧布局。
3. 支持 DOCX 表格与合并单元格读写、PDF 导出、跨工作表公式，以及 EAN-13、EAN-8 和 UPC-A 条码生成。
4. Gallery 增加 264 个示例，更新中英文组件说明和 API 文档。
5. 修复组织图在节点宽度变化时的标题裁剪和对齐问题。

English: Add 52 components for dynamic forms, spreadsheets, document editing, Gantt charts, maps and desktop workspaces. Add gradients to the color picker and text, animate statistic values and arrange floating buttons along an arc. Support merged DOCX table cells, PDF export, cross-sheet formulas and EAN-13, EAN-8 and UPC-A barcodes. Add 264 Gallery examples and update the Chinese and English component and API documentation. Correct title clipping and alignment when organization chart nodes change width.

## 2026-12-21 · 1.4.1

1. 减少 Gallery 启动时加载的示例数据，缩短打开概览和直接进入组件页的等待时间。
2. 改进 Windows 下小字号中文的清晰度，修正链接、图标名称和多行文本在窄窗口中的裁剪与换行。
3. 调整表格、日程、任务看板和图表的示例布局，补齐表格头像资源。修正树与表格的延迟加载和引导步骤的点击行为。
4. 统一侧栏定位、示例卡片间距和中英文界面文字，更新对应的 C++ 示例及接口说明。
5. 新增 Windows 和 macOS 的 Gallery 安装包与免安装包，应用内更新改用 Qt Widgets 独立发行版。

English: Load less example data at startup so the Gallery opens the overview and individual components faster. Improve small Chinese text on Windows and fix clipping and wrapping of links, icon names and multiline text in narrow windows. Refine table, scheduler, task board and chart examples and include the table avatar assets. Fix lazy loading in trees and tables and click handling in guided tours. Align sidebar positioning, example spacing and bilingual labels with the other editions. Update the corresponding C++ examples and API descriptions. Add Gallery installers and portable archives for Windows and macOS. Check for updates in the Qt Widgets repository.

## 2026-12-15 · 1.4.0

1. 修复消息和通知在创建内容期间再次打开、切换宿主窗口或销毁管理器后，队列上限和卡片位置不正确的问题。
2. 修正窄窗口下日期面板、日程和向导的按钮对齐，调整颜色面板渐变和头像、徽标的绘制。文件选择和标签输入框内的图标按下时不再出现额外的矩形底色。
3. Gallery 调整中英文属性说明、默认值和窄窗口布局，支持选中复制。修正滑块百分比示例和可复制代码的取值范围。

English: Fixed message and notification limits and placement during nested creation, window changes and manager destruction. Improved button alignment in narrow date panels, schedulers and wizards, refined gradients and avatar and badge painting, and removed the extra pressed background from picker and tag input icons. The Gallery now provides selectable bilingual property descriptions and defaults in a responsive layout. Corrected percentage ranges in slider examples and their source snippets.

## 2026-12-14 · 1.4.0

1. 开关在禁用、重新赋值或更换校验回调后忽略过期结果。时间选择器仅接受列表内的输入，按回车后移走焦点不会重复确认。
2. 穿梭框支持重新映射数据字段，刷新时保留仍有效的勾选项。上传队列在取消单个文件、重试或清理成功项后可继续处理其他文件。
3. 表格批量插入时检查重复和缺失的行键。删除重复键或父子行时只处理一次，整批删除可一次撤销。文件操作拒绝带查询参数或片段的本地文件地址。

English: Switches ignore stale validation callbacks. Editable time selectors accept listed times and avoid duplicate confirmations. Transfer lists keep valid checks when data changes and support field remapping. Upload queues continue after individual cancellations and cleanup. Tables validate row keys and undo batch removals in one step. Local file operations reject URLs with queries or fragments.

## 2026-12-11 · 1.4.0

1. 支持通过 CMake 安装可迁移的 SDK。同一 Qt Kit 的 Debug 和 Release 库可以共存，缺少目标配置时可回退到 Release。通过 `add_subdirectory` 接入时默认只构建组件库。
2. 修复图表在配置报错或等待渲染时清空后仍显示旧内容的问题。日历使用自定义表头时隐藏日期面板原有分隔线。
3. 表格拒绝不支持的导出格式并保留原文件。图片预览支持保存经过百分号编码或 Base64 编码的图片数据。

English: Added relocatable CMake SDK installs with separate Debug and Release archives and a Release fallback. Subdirectory builds now omit the Gallery by default. Fixed chart clearing after rendering errors and during pending updates, and removed stale calendar dividers. Unsupported table exports preserve existing files. Image preview downloads support percent-encoded and Base64 data.

## 2026-12-10 · 1.4.0

1. 调整按钮加载动画和浮动按钮阴影，修复下拉菜单销毁后仍收到事件的问题。
2. 修正级联选择、日期时间选择和提及输入框的默认尺寸。树筛选后没有可见行时显示空状态。
3. 修正空容器、工具栏和向导的初始布局。再次点击日程的当前视图会保留选中状态。

English: Updated button loading animations and floating button shadows. Fixed event handling during dropdown destruction. Corrected sizing for cascaders, date and time pickers, mentions, empty containers, toolbars and wizards. Trees show an empty state when filters hide every row. Clicking the active scheduler view keeps it selected.

## 2026-11-11 · 1.3.2

1. 提供 C++/Qt Widgets 实现的 EUI 原生组件和支持类，以及独立的 Gallery。
2. 提供支持 Qt 5.15 和 Qt 6 的 C++17 静态库，可通过 CMake 链接 `EUI::Widgets`。
3. 中英文 Gallery 包含 152 个组件页面和 864 组交互示例，支持切换明暗主题、查看接口声明和复制 C++ 源码。

English:

1. Provide native EUI components and support classes implemented in C++ with Qt Widgets, along with a standalone Gallery.
2. Provide a C++17 static library for Qt 5.15 and Qt 6 that applications can link through the `EUI::Widgets` CMake target.
3. The bilingual Gallery includes 152 component pages and 864 interactive examples with light and dark themes, API declarations and copyable C++ code.
