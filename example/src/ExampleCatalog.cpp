#include <QFile>
#include <QDebug>
#include <cstddef>
#include <QJsonObject>
#include <QJsonDocument>
#include <QJsonParseError>

#include "ExampleCatalog.h"

namespace
{
struct Entry
{
    const char *index;
    const char *source;
    const char *chinese;
    const char *english;
    bool demo = false;
    const char *introducedIn = "";
};

struct Group
{
    std::size_t count;
    const char *index;
    const Entry *items;
    const char *chinese;
    const char *english;
};

constexpr Entry OtherItems[] = {
    {"EDivider", "OtherExamples.qml", "分割线", "Divider"},
    {"EWatermark", "OtherExamples.qml", "水印", "Watermark"},
};

constexpr Entry ConfigItems[] = {
    {"ESettingCard", "DesktopExamples.qml", "设置卡片", "Settings card", false, "1.5.0"},
    {"EApp", "AntDesignExamples.qml", "应用上下文", "Application context"},
    {"EConfigProvider", "LayoutExamples.qml", "全局配置", "Config provider"},
};

constexpr Entry VisualItems[] = {
    {"EShadow", "VisualEffectsExamples.qml", "阴影", "Shadow"},
    {"EAnimation", "AnimationExamples.qml", "动画", "Animation"},
    {"EAcrylic", "VisualEffectsExamples.qml", "亚克力", "Acrylic"},
    {"EClip", "VisualEffectsExamples.qml", "圆角裁剪", "Rounded clip"},
    {"EBorderBeam", "AntDesignExamples.qml", "边框流光", "Border beam"},
    {"EImageCropper", "DesktopExamples.qml", "图片裁剪", "Image cropper", false, "1.5.0"},
    {"ELottie", "DesktopExamples.qml", "Lottie 动画", "Lottie animation", false, "1.5.0"},
    {"ERipple", "PrimeVueExamples.qml", "涟漪", "Ripple", false, "1.3.0"},
    {"EParallaxView", "VisualEffectsExamples.qml", "视差滚动", "Parallax view"},
    {"EAnimateOnScroll", "PrimeVueExamples.qml", "滚动动画", "Animate on scroll", false, "1.3.0"},
    {"TokyoScene", "Quick3DExamples.qml", "3D 动画", "3D animation", true},
};

constexpr Entry FeedbackItems[] = {
    {"EAlert", "OverlayExamples.qml", "提示", "Alert"},
    {"EDrawer", "OverlayExamples.qml", "抽屉", "Drawer"},
    {"EDialog", "OverlayExamples.qml", "对话框", "Dialog"},
    {"ELoading", "FeedbackExamples.qml", "加载", "Loading"},
    {"EPopover", "OverlayExamples.qml", "弹出框", "Popover"},
    {"EMessage", "FeedbackExamples.qml", "消息提示", "Message"},
    {"EToolTip", "FeedbackExamples.qml", "文字提示", "Tooltip"},
    {"EPopconfirm", "OverlayExamples.qml", "气泡确认", "Popconfirm"},
    {"EStatusBar", "DesktopExamples.qml", "窗口状态栏", "Status bar", false, "1.5.0"},
    {"ETrigger", "DesktopExamples.qml", "弹层触发器", "Popup trigger", false, "1.5.0"},
    {"ELoadingBar", "DesktopExamples.qml", "加载进度条", "Loading bar", false, "1.5.0"},
    {"ENotification", "OverlayExamples.qml", "通知", "Notification"},
    {"EMarquee", "DesktopExamples.qml", "滚动公告", "Scrolling announcement", false, "1.5.0"},
    {"EMessageBox", "ExtendedFeedbackExamples.qml", "消息弹窗", "Message box"},
    {"EDialogService", "PrimeVueExamples.qml", "弹窗服务", "Dialog service", false, "1.3.0"},
    {"EDynamicDialog", "PrimeVueExamples.qml", "动态弹窗", "Dynamic dialog", false, "1.3.0"},
};

constexpr Entry NavigationItems[] = {
    {"EMenu", "OtherExamples.qml", "菜单", "Menu"},
    {"ETabs", "NavigationExamples.qml", "标签页", "Tabs"},
    {"ERibbon", "DesktopExamples.qml", "功能区", "Ribbon", false, "1.5.0"},
    {"ESteps", "NavigationExamples.qml", "步骤条", "Steps"},
    {"EMenuBar", "NavigationExamples.qml", "菜单栏", "Menu bar"},
    {"EAffix", "ExtendedNavigationExamples.qml", "固钉", "Affix"},
    {"EDropdown", "NavigationExamples.qml", "下拉菜单", "Dropdown"},
    {"EAnchor", "ExtendedNavigationExamples.qml", "锚点", "Anchor"},
    {"EBreadcrumb", "NavigationExamples.qml", "面包屑", "Breadcrumb"},
    {"EDock", "PrimeVueExamples.qml", "停靠栏", "Dock", false, "1.3.0"},
    {"EBacktop", "ExtendedNavigationExamples.qml", "回到顶部", "Backtop"},
    {"EWizard", "DesktopExamples.qml", "步骤向导", "Wizard", false, "1.2.0"},
    {"EPageHeader", "ExtendedNavigationExamples.qml", "页头", "Page header"},
    {"ESidebar", "PrimeVueExamples.qml", "侧边导航", "Sidebar", false, "1.3.0"},
    {"EBottomNavigation", "DesktopExamples.qml", "底部导航", "Bottom navigation", false, "1.5.0"},
    {"EMegaMenu", "PrimeVueExamples.qml", "多列菜单", "Mega menu", false, "1.3.0"},
    {"ECommandPalette", "DesktopExamples.qml", "命令面板", "Command palette", false, "1.2.0"},
};

constexpr Entry BasicItems[] = {
    {"EIcon", "BasicExamples.qml", "图标", "Icon"},
    {"EText", "BasicExamples.qml", "文本", "Text"},
    {"ELink", "LayoutExamples.qml", "链接", "Link"},
    {"ERow", "LayoutExamples.qml", "栅格布局", "Grid"},
    {"ESpace", "LayoutExamples.qml", "间距", "Space"},
    {"EButton", "BasicExamples.qml", "按钮", "Button"},
    {"EFlex", "AntDesignExamples.qml", "弹性布局", "Flex"},
    {"EAppBar", "LayoutExamples.qml", "窗口操作栏", "App bar"},
    {"ESplitter", "LayoutExamples.qml", "分隔面板", "Splitter"},
    {"EScrollbar", "LayoutExamples.qml", "滚动条", "Scrollbar"},
    {"EContainer", "LayoutExamples.qml", "布局容器", "Container"},
    {"ETypography", "LayoutExamples.qml", "排版", "Typography"},
    {"EHighlight", "DesktopExamples.qml", "关键词高亮", "Highlight", false, "1.5.0"},
    {"EResizeBox", "DesktopExamples.qml", "尺寸调节", "Resize box", false, "1.5.0"},
    {"EKbd", "DesktopExamples.qml", "快捷键展示", "Keyboard shortcut", false, "1.5.0"},
    {"EButtonGroup", "DesktopExamples.qml", "按钮组", "Button group", false, "1.5.0"},
    {"EFloatButton", "AntDesignExamples.qml", "悬浮按钮", "Float button"},
    {"EOverflowList", "DesktopExamples.qml", "溢出列表", "Overflow list", false, "1.5.0"},
    {"ESplitterPanel", "LayoutExamples.qml", "分隔面板项", "Splitter panel"},
    {"EDragMove", "DesktopExamples.qml", "可拖动容器", "Draggable container", false, "1.5.0"},
    {"EToolBar", "DesktopExamples.qml", "工具栏", "Toolbar", false, "1.2.0"},
    {"EStaggeredLayout", "LayoutExamples.qml", "瀑布布局", "Staggered layout"},
    {"EFieldset", "PrimeVueExamples.qml", "字段分组", "Fieldset", false, "1.3.0"},
    {"EFocusTrap", "PrimeVueExamples.qml", "焦点约束", "Focus trap", false, "1.3.0"},
};

constexpr Entry ExtensionsItems[] = {
    {"ESpinBox", "FormExamples.qml", "数值调节", "Spinbox"},
    {"EFormItem", "FormExamples.qml", "表单项", "Form item"},
    {"ERectangle", "BasicExamples.qml", "矩形", "Rectangle"},
    {"EGantt", "DesktopExamples.qml", "甘特图", "Gantt chart", false, "1.5.0"},
    {"EMapView", "DesktopExamples.qml", "地图视图", "Map view", false, "1.5.0"},
    {"ETextArea", "BasicExamples.qml", "多行输入", "Text area"},
    {"EListItem", "AntDesignExamples.qml", "列表项", "List item"},
    {"ETextButton", "BasicExamples.qml", "文字按钮", "Text button"},
    {"EFlexItem", "AntDesignExamples.qml", "弹性布局项", "Flex item"},
    {"EPivotPanel", "DesktopExamples.qml", "透视表", "Pivot table", false, "1.5.0"},
    {"ERadioButton", "FormExamples.qml", "单选按钮", "Radio button"},
    {"EThemeSwitch", "FormExamples.qml", "主题切换", "Theme switch"},
    {"ECodeEditor", "DesktopExamples.qml", "代码编辑器", "Code editor", false, "1.5.0"},
    {"EPdfViewer", "DesktopExamples.qml", "PDF 阅读器", "PDF viewer", false, "1.5.0"},
    {"ESpreadsheet", "DesktopExamples.qml", "电子表格", "Spreadsheet", false, "1.5.0"},
    {"EDiagram", "DesktopExamples.qml", "流程图编辑器", "Diagram editor", false, "1.5.0"},
    {"ERotatingIcon", "BasicExamples.qml", "旋转图标", "Rotating icon"},
    {"ECopyableText", "BasicExamples.qml", "可复制文本", "Copyable text"},
    {"EDiffViewer", "DesktopExamples.qml", "文本差异查看器", "Diff viewer", false, "1.5.0"},
    {"EDockManager", "DesktopExamples.qml", "可停靠工作区", "Dock manager", false, "1.5.0"},
    {"EPrintPreview", "DesktopExamples.qml", "打印预览", "Print preview", false, "1.5.0"},
    {"ECheckBoxButton", "FormExamples.qml", "多选按钮", "Checkbox button"},
    {"ERadioGroup", "ExtendedFormExamples.qml", "单选框组", "Radio group"},
    {"EFileExplorer", "DesktopExamples.qml", "嵌入式文件浏览器", "File explorer", false, "1.5.0"},
    {"ECircleProgress", "FeedbackExamples.qml", "环形进度", "Circle progress"},
    {"ESystemTrayIcon", "DesktopExamples.qml", "系统托盘", "System tray icon", false, "1.5.0"},
    {"EMdiArea", "DesktopExamples.qml", "多文档工作区", "Multiple document area", false, "1.5.0"},
    {"ECheckBoxGroup", "ExtendedFormExamples.qml", "多选框组", "Checkbox group"},
    {"EDashboardLayout", "DesktopExamples.qml", "仪表板布局", "Dashboard layout", false, "1.5.0"},
    {"EDocumentEditor", "DesktopExamples.qml", "分页文档编辑器", "Document editor", false, "1.5.0"},
    {"EAdvancedRectangle", "BasicExamples.qml", "高级矩形", "Advanced rectangle"},
    {"EFloatButtonGroup", "AntDesignExamples.qml", "悬浮按钮组", "Float button group"},
};

constexpr Entry FormItems[] = {
    {"EForm", "FormExamples.qml", "表单", "Form"},
    {"EInput", "FormExamples.qml", "输入框", "Input"},
    {"ERadio", "FormExamples.qml", "单选框", "Radio"},
    {"ESlider", "FormExamples.qml", "滑块", "Slider"},
    {"ESwitch", "FormExamples.qml", "开关", "Switch"},
    {"ERate", "SelectionExamples.qml", "评分", "Rate"},
    {"ECheckBox", "FormExamples.qml", "多选框", "Checkbox"},
    {"ESelect", "SelectionExamples.qml", "选择器", "Select"},
    {"EUpload", "ExtendedFormExamples.qml", "上传", "Upload"},
    {"EMention", "ExtendedFormExamples.qml", "提及", "Mention"},
    {"EChatInput", "DesktopExamples.qml", "消息输入", "Chat input", false, "1.5.0"},
    {"ECaptcha", "ExtendedFormExamples.qml", "图片验证码", "Captcha"},
    {"ETransfer", "ExtendedFormExamples.qml", "穿梭框", "Transfer"},
    {"ECascader", "ExtendedFormExamples.qml", "级联选择", "Cascader"},
    {"ESchemaForm", "DesktopExamples.qml", "配置表单", "Schema form", false, "1.5.0"},
    {"EFontPicker", "DesktopExamples.qml", "字体选择器", "Font picker", false, "1.5.0"},
    {"EInputTag", "ExtendedFormExamples.qml", "标签输入", "Input tag"},
    {"EKnob", "PrimeVueExamples.qml", "旋钮", "Knob", false, "1.3.0"},
    {"EDatePicker", "SelectionExamples.qml", "日期选择", "Date picker"},
    {"EInputOtp", "ExtendedFormExamples.qml", "验证码输入", "Input OTP"},
    {"ERangeInput", "DesktopExamples.qml", "双端范围输入", "Range input", false, "1.5.0"},
    {"ESignature", "DesktopExamples.qml", "手写签名板", "Signature pad", false, "1.5.0"},
    {"ETimePicker", "SelectionExamples.qml", "时间选择", "Time picker"},
    {"EWheelPicker", "DesktopExamples.qml", "多列滚轮选择", "Wheel picker", false, "1.5.0"},
    {"EBlockEditor", "DesktopExamples.qml", "块级文档编辑器", "Block editor", false, "1.5.0"},
    {"EFormList", "DesktopExamples.qml", "动态表单行", "Dynamic form rows", false, "1.5.0"},
    {"EPropertyGrid", "DesktopExamples.qml", "属性检查器", "Property grid", false, "1.5.0"},
    {"ECascaderPanel", "DesktopExamples.qml", "级联面板", "Cascader panel", false, "1.5.0"},
    {"ELabel", "PrimeVueExamples.qml", "关联标签", "Label", false, "1.3.0"},
    {"ETimeSelect", "ExtendedFormExamples.qml", "时间下拉", "Time select"},
    {"ETreeSelect", "ExtendedFormExamples.qml", "树形选择", "Tree select"},
    {"EAutocomplete", "SelectionExamples.qml", "自动补全", "Autocomplete"},
    {"EColorPicker", "ExtendedFormExamples.qml", "颜色选择", "Color picker"},
    {"EFilterBuilder", "DesktopExamples.qml", "条件构建器", "Filter builder", false, "1.5.0"},
    {"ERangeSlider", "ExtendedFormExamples.qml", "范围滑块", "Range slider"},
    {"EListbox", "PrimeVueExamples.qml", "列表框", "Listbox", false, "1.3.0"},
    {"EDatePickerPanel", "SelectionExamples.qml", "日期面板", "Date picker panel"},
    {"EShortcutPicker", "ExtendedFormExamples.qml", "快捷键", "Shortcut picker"},
    {"EDateTimePicker", "ExtendedFormExamples.qml", "日期时间", "Date time picker"},
    {"EIftaLabel", "PrimeVueExamples.qml", "内嵌标签", "Ifta label", false, "1.3.0"},
    {"EFilePicker", "DesktopExamples.qml", "文件选择", "File picker", false, "1.2.0"},
    {"EFloatLabel", "PrimeVueExamples.qml", "浮动标签", "Float label", false, "1.3.0"},
    {"EInputGroup", "PrimeVueExamples.qml", "输入组合", "Input group", false, "1.3.0"},
    {"EMultiColumnSelect", "DesktopExamples.qml", "多列下拉选择", "Multi-column select", false, "1.5.0"},
    {"ETextEditor", "PrimeVueExamples.qml", "富文本编辑", "Text editor", false, "1.3.0"},
    {"EColorPickerPanel", "ExtendedFormExamples.qml", "颜色面板", "Color picker panel"},
    {"EFolderPicker", "DesktopExamples.qml", "目录选择", "Folder picker", false, "1.2.0"},
};

constexpr Entry DataItems[] = {
    {"ETag", "DataExamples.qml", "标签", "Tag"},
    {"ECard", "DataExamples.qml", "卡片", "Card"},
    {"EBadge", "DataExamples.qml", "徽章", "Badge"},
    {"ETable", "DataExamples.qml", "表格", "Table"},
    {"ETree", "DataExamples.qml", "树形控件", "Tree"},
    {"EEmpty", "DataExamples.qml", "空状态", "Empty"},
    {"EAvatar", "DataExamples.qml", "头像", "Avatar"},
    {"EList", "AntDesignExamples.qml", "列表", "List"},
    {"EComment", "DesktopExamples.qml", "评论", "Comment", false, "1.5.0"},
    {"ESkeleton", "DataExamples.qml", "骨架屏", "Skeleton"},
    {"EChart", "ExtendedDataExamples.qml", "图表", "Chart"},
    {"EImage", "ExtendedDataExamples.qml", "图片", "Image"},
    {"ETour", "ExtendedDataExamples.qml", "漫游引导", "Tour"},
    {"EBarcode", "DesktopExamples.qml", "一维条码", "Barcode", false, "1.5.0"},
    {"EPagination", "DataExamples.qml", "分页", "Pagination"},
    {"EResult", "ExtendedDataExamples.qml", "结果", "Result"},
    {"EEquation", "DesktopExamples.qml", "数学公式", "Equation", false, "1.5.0"},
    {"EProgress", "FeedbackExamples.qml", "进度条", "Progress"},
    {"ETagGroup", "DesktopExamples.qml", "标签组", "Tag group", false, "1.5.0"},
    {"EChatView", "DesktopExamples.qml", "会话列表", "Chat view", false, "1.5.0"},
    {"EQRCode", "ExtendedDataExamples.qml", "二维码", "QR code"},
    {"EAvatarGroup", "DataExamples.qml", "头像组", "Avatar group"},
    {"EListy", "AntDesignExamples.qml", "虚拟列表", "Virtual list"},
    {"ECalendar", "ExtendedDataExamples.qml", "日历", "Calendar"},
    {"ECarousel", "ExtendedDataExamples.qml", "走马灯", "Carousel"},
    {"ELogViewer", "DesktopExamples.qml", "日志查看器", "Log viewer", false, "1.5.0"},
    {"EUndoView", "DesktopExamples.qml", "撤销历史", "Undo history", false, "1.5.0"},
    {"ESkeletonItem", "DataExamples.qml", "骨架项", "Skeleton item"},
    {"ETimeline", "ExtendedDataExamples.qml", "时间线", "Timeline"},
    {"ECollapse", "ExtendedDataExamples.qml", "折叠面板", "Collapse"},
    {"EMediaPlayer", "MediaExamples.qml", "媒体播放器", "Media player"},
    {"EStatistic", "ExtendedDataExamples.qml", "统计", "Statistic"},
    {"ECountdown", "ExtendedDataExamples.qml", "倒计时", "Countdown"},
    {"EChip", "PrimeVueExamples.qml", "胶囊标签", "Chip", false, "1.3.0"},
    {"ESegmented", "ExtendedDataExamples.qml", "分段控制", "Segmented"},
    {"EJsonViewer", "DesktopExamples.qml", "JSON 查看器", "JSON viewer", false, "1.5.0"},
    {"ERelativeTime", "DesktopExamples.qml", "相对时间", "Relative time", false, "1.5.0"},
    {"EStatusView", "ExtendedDataExamples.qml", "状态视图", "Status view"},
    {"ECompare", "PrimeVueExamples.qml", "对比", "Compare", false, "1.3.0"},
    {"EImageViewer", "ExtendedDataExamples.qml", "图片预览", "Image viewer"},
    {"EDescriptions", "ExtendedDataExamples.qml", "描述列表", "Descriptions"},
    {"EInplace", "PrimeVueExamples.qml", "原位编辑", "Inplace", false, "1.3.0"},
    {"EMarkdown", "DesktopExamples.qml", "Markdown 阅读器", "Markdown reader", false, "1.5.0"},
    {"ETerminal", "PrimeVueExamples.qml", "终端", "Terminal", false, "1.3.0"},
    {"ECodeView", "DesktopExamples.qml", "代码展示", "Code view", false, "1.2.0"},
    {"EECharts", "EEChartsExamples.qml", "Apache ECharts", "Apache ECharts"},
    {"EOrgChart", "PrimeVueExamples.qml", "组织图", "Org chart", false, "1.3.0"},
    {"EDeferred", "PrimeVueExamples.qml", "延迟加载", "Deferred", false, "1.3.0"},
    {"EScheduler", "PrimeVueExamples.qml", "排程", "Scheduler", false, "1.3.0"},
    {"EInfiniteScroll", "ExtendedDataExamples.qml", "无限滚动", "Infinite scroll"},
    {"EOrderList", "PrimeVueExamples.qml", "排序列表", "Order list", false, "1.3.0"},
    {"ETaskBoard", "PrimeVueExamples.qml", "任务看板", "Task board", false, "1.3.0"},
    {"EMeterGroup", "PrimeVueExamples.qml", "分段计量", "Meter group", false, "1.3.0"},
};

constexpr Group Groups[] = {
    {sizeof(BasicItems) / sizeof(Entry), "basic", BasicItems, "基础组件", "Basic components"},
    {sizeof(ConfigItems) / sizeof(Entry), "config", ConfigItems, "配置组件", "Configuration"},
    {sizeof(FormItems) / sizeof(Entry), "form", FormItems, "表单组件", "Form components"},
    {sizeof(DataItems) / sizeof(Entry), "data", DataItems, "数据展示", "Data display"},
    {sizeof(NavigationItems) / sizeof(Entry), "navigation", NavigationItems, "导航组件", "Navigation"},
    {sizeof(FeedbackItems) / sizeof(Entry), "feedback", FeedbackItems, "反馈组件", "Feedback"},
    {sizeof(OtherItems) / sizeof(Entry), "other", OtherItems, "其他组件", "Other components"},
    {sizeof(VisualItems) / sizeof(Entry), "visual", VisualItems, "视觉效果", "Visual effects"},
    {sizeof(ExtensionsItems) / sizeof(Entry), "extensions", ExtensionsItems, "EUI 扩展", "EUI extensions"},
};
}

ExampleCatalog::ExampleCatalog(QObject *parent) : QObject(parent)
{
    QFile file(QStringLiteral(":/example/data/component-api.json"));
    if (file.open(QIODevice::ReadOnly))
    {
        QJsonParseError error;
        const auto document = QJsonDocument::fromJson(file.readAll(), &error);
        if (error.error == QJsonParseError::NoError && document.isObject())
            m_documentation = document.object().toVariantMap();
        else
            qWarning() << "Invalid component documentation:" << error.errorString();
    }
    else
        qWarning() << "Cannot load component documentation:" << file.errorString();
    rebuild();
}

QVariantList ExampleCatalog::groups() const
{
    return m_groups;
}

bool ExampleCatalog::quick3DAvailable() const
{
#ifdef EUI_HAS_QUICK3D
    return true;
#else
    return false;
#endif
}

QString ExampleCatalog::quick3DSource(const QString &fileName) const
{
    if (fileName != QStringLiteral("TokyoView.qml") && fileName != QStringLiteral("TokyoScene.qml")
        && fileName != QStringLiteral("assets/LittlestTokyo.qml"))
        return QString();
    QFile file(QStringLiteral(":/example/quick3d-source/") + fileName + QStringLiteral(".txt"));
    return file.open(QIODevice::ReadOnly) ? QString::fromUtf8(file.readAll()) : QString();
}

void ExampleCatalog::setLocale(QObject *locale)
{
    if (m_locale == locale)
        return;
    if (m_locale)
        disconnect(m_locale, nullptr, this, nullptr);
    m_locale = locale;
    if (m_locale)
    {
        connect(m_locale, SIGNAL(languageChanged()), this, SLOT(rebuild()));
        connect(m_locale,
                &QObject::destroyed,
                this,
                [this]()
                {
                    m_locale = nullptr;
                    rebuild();
                });
    }
    rebuild();
}

QVariant ExampleCatalog::find(const QString &index) const
{
    for (const auto &group : m_groups)
    {
        const auto items = group.toMap().value(QStringLiteral("children")).toList();
        for (const auto &item : items)
        {
            if (item.toMap().value(QStringLiteral("index")).toString() == index)
                return item;
        }
    }
    return QVariant::fromValue(static_cast<QObject *>(nullptr));
}

QVariantList ExampleCatalog::filtered(const QString &query) const
{
    const QString term = query.trimmed();
    if (term.isEmpty())
        return m_groups;

    QVariantList results;
    for (std::size_t groupIndex = 0; groupIndex < sizeof(Groups) / sizeof(Group); ++groupIndex)
    {
        const Group &definition = Groups[groupIndex];
        QVariantMap group       = m_groups.at(static_cast<int>(groupIndex)).toMap();
        const bool groupMatches = QString::fromUtf8(definition.chinese).contains(term, Qt::CaseInsensitive) ||
                                  QString::fromUtf8(definition.english).contains(term, Qt::CaseInsensitive);
        const QVariantList items = group.value(QStringLiteral("children")).toList();
        QVariantList matches;
        for (std::size_t index = 0; index < definition.count; ++index)
        {
            const Entry &entry = definition.items[index];
            if (groupMatches || QString::fromUtf8(entry.index).contains(term, Qt::CaseInsensitive) ||
                QString::fromUtf8(entry.chinese).contains(term, Qt::CaseInsensitive) ||
                QString::fromUtf8(entry.english).contains(term, Qt::CaseInsensitive))
                matches.append(items.at(static_cast<int>(index)));
        }
        if (!matches.isEmpty())
        {
            group.insert(QStringLiteral("children"), matches);
            results.append(group);
        }
    }
    return results;
}

QVariantList ExampleCatalog::breadcrumb(const QString &index) const
{
    const bool chinese = m_locale && m_locale->property("language").toString() == QStringLiteral("zh");
    QVariantList path{QString::fromUtf8(chinese ? "组件目录" : "Components")};
    for (const auto &group : m_groups)
    {
        const QVariantMap category = group.toMap();
        for (const auto &item : category.value(QStringLiteral("children")).toList())
        {
            const QVariantMap entry = item.toMap();
            if (entry.value(QStringLiteral("index")).toString() == index)
            {
                path.append(category.value(QStringLiteral("text")));
                path.append(entry.value(QStringLiteral("label")));
                return path;
            }
        }
    }
    return path;
}

QVariantMap ExampleCatalog::documentation(const QString &index) const
{
    QVariantMap result     = m_documentation.value(index).toMap();
    const QString language = m_locale && m_locale->property("language").toString() == QStringLiteral("zh")
                                 ? QStringLiteral("zh")
                                 : QStringLiteral("en");
    QVariantList properties;
    for (const auto &value : result.value(QStringLiteral("properties")).toList())
    {
        QVariantMap row = value.toMap();
        row.insert(QStringLiteral("defaultValue"), row.take(QStringLiteral("default")).toMap().value(language));
        row.insert(QStringLiteral("description"), row.value(QStringLiteral("description")).toMap().value(language));
        row.insert(QStringLiteral("details"), row.value(QStringLiteral("details")).toMap().value(language).toString());
        properties.append(row);
    }
    result.insert(QStringLiteral("properties"), properties);
    return result;
}

void ExampleCatalog::rebuild()
{
    const bool chinese = m_locale && m_locale->property("language").toString() == QStringLiteral("zh");
    QVariantList groups;
    for (const auto &definition : Groups)
    {
        QVariantList items;
        for (std::size_t index = 0; index < definition.count; ++index)
        {
            const Entry &entry  = definition.items[index];
            const QString name  = QString::fromUtf8(entry.index);
            const QString label = QString::fromUtf8(chinese ? entry.chinese : entry.english);
            const QString introducedIn = QString::fromLatin1(entry.introducedIn);
            items.append(QVariantMap{
                {QStringLiteral("isNew"), introducedIn == QStringLiteral(EUI_GALLERY_VERSION)},
                {QStringLiteral("introducedIn"), introducedIn},
                {QStringLiteral("demo"), entry.demo},
                {QStringLiteral("index"), name},
                {QStringLiteral("label"), label},
                {QStringLiteral("text"), label},
                {QStringLiteral("source"), QString::fromUtf8(entry.source)},
            });
        }
        groups.append(QVariantMap{
            {QStringLiteral("index"), QString::fromUtf8(definition.index)},
            {QStringLiteral("text"), QString::fromUtf8(chinese ? definition.chinese : definition.english)},
            {QStringLiteral("children"), items},
        });
    }
    if (m_groups == groups)
        return;
    m_groups = groups;
    emit groupsChanged();
}
