# 更新记录 / Changelog

## 2026-12-23 · 1.5.0

1. 新增 52 个组件，涵盖动态表单、电子表格、文档编辑、甘特图、地图和多文档工作区。
2. 为颜色选择器和文字增加渐变效果，为统计数值增加动画，为浮动按钮组增加圆弧布局。
3. 支持 DOCX 表格与合并单元格读写、PDF 导出、跨工作表公式，以及 EAN-13、EAN-8 和 UPC-A 条码生成。
4. Gallery 增加 264 个示例，更新中英文组件说明和 API 文档。
5. 让同一 QML 引擎内的相对时间组件共用时钟。

1. Add 52 components for dynamic forms, spreadsheets, document editing, Gantt charts, maps and desktop workspaces.
2. Add gradients to the color picker and text, animate statistic values and arrange floating buttons along an arc.
3. Support merged DOCX table cells, PDF export, cross-sheet formulas and EAN-13, EAN-8 and UPC-A barcodes.
4. Add 264 Gallery examples and update the Chinese and English component and API documentation.
5. Share a clock across relative time components in the same QML engine.

## 2026-12-21 · 1.4.1

1. 修复表格和树在更换数据或加载函数后仍显示旧请求结果的问题。表格加载失败后支持重试，树节点加载完成后按最新勾选状态联动。
2. 保留预设页码，修正日期与时间范围和颜色透明度的初始显示。修复引导步骤切换目标后的定位和点击问题。
3. 修正二维码的模块排列和边界处理，改进瀑布流布局在窗口缩放和内容替换后的列宽与位置计算。
4. 修复背景模糊时相邻颜色通道相互影响的问题，调整示例源码高亮、侧栏定位和中英文布局。

1. Ignore stale table and tree responses after the model or loader changes. Allow retries after failed table loads and apply the current parent selection to newly loaded tree nodes.
2. Preserve the initial page number and show date ranges, time ranges and opacity correctly. Fix positioning and click handling when a tour changes targets.
3. Correct QR code module placement and bounds. Recalculate masonry column widths and item positions when the window or content changes.
4. Keep color channels separate during background blur and improve source highlighting, sidebar positioning and bilingual layouts in the Gallery.

## 2026-12-15 · 1.4.0

1. 每个 QML 引擎独立管理服务，重复初始化时保留未指定的设置和应用字体。打包资源兼容 Qt 6.12 的属性覆盖规则。
2. 修复树表格编辑和选择后行标识丢失的问题。导入 XLSX 时按标签顺序跳过图表页，保留单元格中的换行，导入失败时保留原有数据。
3. 修复上传队列取消、重试和替换文件时的状态同步，图片下载失败时保留目标文件。改进开关异步校验、穿梭框绑定和日期面板导航。
4. 修复消息和通知关闭后仍占位、侧栏和提示在窗口卸载后弹出的问题。修正图表错误恢复、背景模糊任务退出和窗口边缘缩放。
5. Gallery 切换语言和页面时同步更新示例与接口说明。测试程序检查退出阶段的错误，并单独运行性能测试。

1. Isolate services per QML engine, preserve application fonts and unspecified settings on repeated initialization, and bundle property overrides for Qt 6.12.
2. Preserve tree row identity during editing and selection. Skip chart sheets in workbook tab order, retain line breaks within cells and keep existing rows when an import fails.
3. Keep upload state consistent through cancellation, retries and file replacement. Preserve existing files after failed downloads and improve switch validation, transfer bindings and calendar navigation.
4. Release closed message and notification slots and avoid opening detached overlays. Fix chart recovery, blur worker shutdown and window resizing.
5. Refresh Gallery examples and API details during navigation and language changes. Check for errors during shutdown and run timing tests separately.

## 2026-12-14 · 1.4.0

1. 修复可编辑时间选择器在选中选项后失焦时重复提交的问题。穿梭框的自定义筛选函数抛出异常时仅隐藏出错的行。
2. 补充日期面板的键盘导航、月份和季度切换及树表格筛选测试。
3. 中英文指南补充多引擎初始化、开关异步校验、穿梭框绑定、工作簿导入、文件上传和图片下载说明。

1. Prevent duplicate submissions when an editable time selector loses focus and limit a custom transfer filter error to the affected row.
2. Cover keyboard navigation, month and quarter selection, and filtering in tree tables.
3. Document engine initialization, asynchronous switch validation, transfer bindings, workbook imports, uploads and image downloads in both guides.

## 2026-12-12 · 1.4.0

1. 补充 CSV 和矩阵导入的缺列测试，确认不完整的行会被拒绝。
2. 补充深层树表格的编辑回归测试，检查更新事件返回的模型与表格当前模型一致。

1. Verify that CSV and matrix imports reject rows with missing columns.
2. Check that editing a deeply nested row sends the current table model to change handlers.

## 2026-12-11 · 1.4.0

1. 修正头像组折叠计数的位置和整体宽度，并在图表无法使用软件渲染时提示如何切换渲染后端。
2. 源码包补齐启动脚本和演示动图，隔离 setuptools 构建目录，避免影响资源构建脚本。

1. Align the collapsed avatar count and explain how to switch rendering backends when charts cannot run in software mode.
2. Include the launcher and demo animations in source distributions and separate setuptools outputs from the resource build script.

## 2026-12-10 · 1.4.0

1. 修复鼠标从悬浮按钮移入菜单时菜单提前收起的问题，并让命令面板随内容调整高度。
2. 折叠面板和时间线支持 Qt 序列模型。Gallery 中的滑块示例与复制出的代码统一采用 0 到 100 的范围。

1. Keep floating menus open while the pointer moves between buttons and resize the command palette to fit its contents.
2. Accept Qt sequences in Collapse and Timeline and use the same 0 to 100 slider range in the Gallery and its examples.

## 2026-11-11 · 1.3.3

1. 保留 `ESteps.active` 的有效绑定，使 Wizard 在导航、完成、重置和替换模型后同步步骤条。
2. 修复 Anchor 清空滚动目标后保留旧选中项及访问空对象的问题。
3. 修复 Card、Statistic 移除插槽后保留旧尺寸及重新启用时的绑定循环。
4. 同步原版 DynamicDialog 的完成结果与延迟回调生命周期修复。
5. 同步 CommandPalette 连续筛选与缩放后的列表高度修复。
6. 修复 Image 错误占位 Loader 的绑定循环和 Qt 6 预览事件参数警告，更新打包的组件资源。
7. 修复 Collapse 和 Timeline 移除内容插槽后残留旧高度及恢复时的 Loader 绑定循环。
8. 修复 InfiniteScroll 到达加载距离边界时未触发加载的问题。
9. 修复 Terminal 异步处理器重复回调时覆盖首次结果并重复发送完成通知，以及输出转换失败后一直处于忙碌状态的问题。
10. 修复 Calendar 范围比较包含时分秒时排除首日或末日的问题，统一按日判断范围边界。
11. 修复 Ripple 在零缩放首帧仍绘制孤立像素的问题。
12. 修复 BorderBeam 在小数尺寸或高 DPI 下反复绘制时边缘颜色残留、逐渐加深的问题。
13. 修复 Deferred 和 AnimateOnScroll 初始位于显式视口外时，随祖先移动进入视口后仍不更新，以及同级视口或其祖先移动后可见状态未更新的问题。
14. 修复 DynamicDialog 保留内容后切换组件时使用新参数重复创建旧组件的问题。
15. 为 Windows 源码启动的 Gallery 设置独立任务栏应用标识，并补充 Qt Creator 运行配置说明。

1. Preserve ESteps bindings so Wizard navigation, completion, reset, and model replacement keep the step indicator synchronized.
2. Clear Anchor selection safely when its scroll target is removed.
3. Fix stale Card and Statistic slot sizes and Loader binding loops when restoring custom content.
4. Keep DynamicDialog completion results correct during closing and reopening, and guard deferred callbacks.
5. Update CommandPalette height after batched filtering and resizing.
6. Fix Image placeholder Loader binding loops and Qt 6 preview event-parameter warnings, and refresh bundled resources.
7. Fix stale Collapse and Timeline content heights and Loader binding loops when restoring delegates.
8. Trigger InfiniteScroll loading at the distance boundary.
9. Keep Terminal completion single-shot and finish commands with an error when output cannot be converted to text.
10. Keep Calendar range boundaries inclusive for the entire first and last days.
11. Hide Ripple at zero scale to avoid a stray pixel on its initial frame.
12. Prevent BorderBeam edge colors from accumulating on fractional canvas sizes or high DPI.
13. Track ancestor, explicit viewport, and viewport ancestor movement in Deferred and AnimateOnScroll.
14. Avoid recreating retained DynamicDialog content with mismatched component parameters.
15. Give Windows source launches a dedicated Gallery taskbar identity and document the Qt Creator run configuration.

## 2026-10-22 · 1.3.2

1. 提供 Python/PySide6 实现的 EUI 支持类，以及独立保存的 QML 组件和 Gallery。
2. 提供 Python wheel、源码包，以及 Windows x64、macOS Intel、macOS Apple Silicon 的 Gallery 安装包和免安装包构建流程。
3. 提供与 EUI 对应的中英文首页、使用指南、组件示例和贡献说明。
4. 修复小数像素宽度的输入框附加区域导致边框混色的问题。
5. 缓存默认字体配置，减少组件加载期间重复查询系统字体。

1. Provide EUI support classes implemented in Python/PySide6, with independent copies of the QML components and Gallery.
2. Add Python wheel/source distributions and Gallery installer/portable builds for Windows x64, macOS Intel, and macOS Apple Silicon.
3. Provide English and Chinese project pages, usage guides, component examples, and contribution guidelines corresponding to EUI.
4. Fix input addon border blending when content has a fractional pixel width.
5. Cache default font configuration to reduce repeated system font queries while loading components.
