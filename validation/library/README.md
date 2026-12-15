# 全库回归检查

本目录的测试文件可随源码管理，覆盖 `qmldir` 中全部公开 QML 类型、两个可创建的 C++ 类型和 `EAnimation` 单例。QML 组件清单在运行时读取 `qmldir`，新增公开 QML 类型会自动进入检查，避免固定数量过期而漏测；新增 C++ 类型需要同步执行器清单。

## 执行

先构建与 Qt SDK 版本、架构一致的 EUI 插件。在启用 `EUI_BUILD_TESTS` 的完整本地构建中执行：

```powershell
ctest --test-dir build/qt6-verify -R '^EUI.LibraryRegression$' --output-on-failure
ctest --test-dir build/qt5-verify -R '^EUI.LibraryRegression$' --output-on-failure
```

需要 Python 3。

也可以直接运行，不依赖 CMake 注册：

```powershell
python validation/library/run.py `
  --runner build/qt-sdk/6.8.3/msvc2022_64/bin/qmltestrunner.exe `
  --qt-bin build/qt-sdk/6.8.3/msvc2022_64/bin `
  --imports bin/Qt6-Quick3D `
  --gallery-runner bin/Qt6-Quick3D/eui_gallery_tests.exe `
  --output build/library-validation/qt6
```

Qt 5.15.2 Win64 增加 `--qt5-interpreter`，避开该 SDK 已知的 JIT 问题。省略 `--gallery-runner` 时执行公开类型、边界条件、表单、窗口、交互与插槽回归；依赖 Gallery 图片资源的 PrimeVue 组件测试、桌面目录测试、导航像素测试和 Gallery 页面矩阵需要带资源及 `exampleCatalog` 上下文的 `eui_gallery_tests`。SDK 和输出路径可按本机配置修改。

在 Windows 上，背景捕获、Gallery 交互、PrimeVue 组件、导航像素和页面矩阵使用 `run_isolated_qml.py` 创建独立桌面。这些测试需要原生悬停或像素读取能力，不会切换用户桌面或显示前台窗口。其他套件使用 `offscreen`。运行器自动创建截图目录。独立桌面的默认超时为 300 秒，`EUI_QML_TIMEOUT` 可按调用方的测试时限设置；全库页面矩阵使用 890 秒。

使用 `run_full.py` 运行 CTest 清单：

```powershell
python validation/library/run_full.py `
  --build build/qt6-verify `
  --qt-bin build/qt-sdk/6.8.3/msvc2022_64/bin `
  --output build/library-validation/full-qt6
```

`--only` 筛选测试名，`--jobs` 设置并发数（默认 1）。运行器遵循 CTest 的工作目录、超时、`FAIL_REGULAR_EXPRESSION` 和 `RUN_SERIAL`；需要 Windows 原生平台的 QML 测试自动转到独立桌面。Qt 5、Qt 6 的完整回归应分别串行执行，避免系统剪贴板和共享缓存竞争。

新检出即使没有本地 `tests/` 目录，也会构建本目录的 Gallery 执行器并登记 `EUI.LibraryRegression`，可按上述命令在本地运行。

## 覆盖范围

- `tst_public_components.qml`：全部公开可创建类型的浅色/深色、中英文、320/640 宽度组合；0、1、320、1280 宽度切换；禁用、显示隐藏和销毁；声明了模型属性的组件检查 `null`、空数组与恢复原模型；`EAnimation` 全部 83 个效果及无效效果、空目标、停止恢复。
- `tst_slot_regressions.qml`：选择器、复选框组、标签输入和数字输入的自定义插槽尺寸；固定标签绑定恢复及销毁；列表点击转发、加载遮罩滚轮拦截；标签头像按需加载与清空；排程日/周/月切换语言；16 个示例在亮暗主题、中英文下的 64 项文字对比度检查。
- `tst_form_regressions.qml`：直接键和嵌套模型路径；异步校验正常完成、编辑和增删字段、重新校验、清空、重置、销毁及取消回调中的重入。取消的校验回调以 `false` 结束，过期结果不影响新校验。
- `tst_window_regressions.qml`：初始、动态添加、替换和移除标题栏时的宽度同步，以及旧宽度值或绑定恢复。
- `tst_calendar_regressions.qml`：日期范围按日包含完整首日与末日，范围端点带时分秒时保持相同边界，并拒绝范围外日期。
- `tst_ripple_regressions.qml`：零缩放和透明动画帧不绘制波纹，正常缩放保持可见；拒绝非有限坐标和禁用时的 pulse。
- `tst_border_beam_regressions.qml`：小数 outset 产生非整数画布尺寸时，同一动画帧反复绘制的像素保持不变，避免未完整清除的边缘叠色。
- `tst_deferred_regressions.qml`：显式 viewport 下，初始在视口外的 Deferred 与 AnimateOnScroll 随祖先移入、移出及再次进入时更新可见状态；同级 viewport 自身及其祖先移动时同步更新。
- `tst_backdrop_regressions.qml`：在 200% 缩放下检查 BackdropRenderer 的完整区域、偏移裁剪及超过采样上限的源图，避免把截图物理像素当作逻辑像素；在 Windows 独立桌面上检查完整截图。其他平台的 QtTest 无法读取像素时明确报告跳过。
- `tst_control_regressions.qml`：步骤条绑定与 Wizard 导航/重置、Anchor 清空目标、Card/Statistic/Collapse/Timeline 插槽移除/恢复、InfiniteScroll 加载边界与追加后的滚动位置、命令面板连续筛选与缩放、Image 错误占位、Terminal 异步完成单次通知和同步/异步输出转换失败后的恢复，以及 DynamicDialog 零/非零退出时长下的完成结果、快速重开、单次通知及保留内容时切换组件和参数。
- `tst_workbook_import.qml` 在测试输出目录读写 XLSX。执行器从图表页排在首位的工作簿生成空列、布尔值、重复坐标、行号不匹配和无效数字等样例，检查导入失败后保留原行、导出失败后保留原文件以及修正后重试。
- `tst_time_select.qml` 使用按键和焦点切换检查时间选项、非法输入恢复和通知次数。
- `tst_message_queue.qml` 检查消息和通知的重复键、分组、自定义内容、退出动画期间的键占用，以及点击或关闭回调抛错后的队列清理。
- `tst_switch_guard.qml` 覆盖开关的值映射、模型绑定、重复操作、回调内重试和异步校验取消，检查过期回调不会覆盖当前值。
- `tst_transfer_model.qml` 覆盖穿梭框的筛选异常、勾选同步、移动通知和排序，检查更新数据后绑定仍然有效，未加载的选中项保持原位。
- `tst_file_operations.qml` 在输出目录验证本地 URL、含 `#` 的文件名和导入、写入失败后的数据保护。上传覆盖自动队列、异步校验期间的忙碌状态、发送前取消、完成回调中的清理与重试，无需外部服务。
- `tst_desktop_gallery.qml`：按当前版本检查新组件标记和徽标，同时保留 1.3.0 的 26 个组件及全部示例验证。
- `tst_gallery_navigation.qml`：浅色/深色、中英文下比较导航区域实际像素与直接绘制到窗口的参考像素，防止离屏图层改变文字边缘渲染。
- `tst_gallery_matrix.qml`：全部非演示目录项在浅色/深色、1040/640 页面宽度下加载全部示例，检查尺寸、预览边界、渲染输出；代表页面另外检查连续缩放至 1920/2560；侧栏检查中英文、亮暗主题字体一致性，以及徽章/输入组合页面与菜单之间反复悬停后的文字像素。截图输出到 `build/library-validation/gallery-images/`。
- 复用 `validation/primevue` 中的功能与交互回归，包含选择/排序/拖动、禁用与只读、空值和越界、键盘焦点、滚动加载、弹窗确认/取消、富文本格式/撤销、排程/看板、图片操作等。

结果包括 QtTest 日志、`results.json` 和逐组件的 `component-coverage.csv`。运行器同时检查进程退出码和日志中的 QML 错误。
