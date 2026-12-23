#include <QQmlContext>
#include <QLibraryInfo>
#include <QFontDatabase>
#include <QVersionNumber>
#include <QGuiApplication>

#include "EUI.h"
#include "enum/EIcons.h"
#include "enum/EStyle.h"
#include "config/ELocale.h"
#include "layout/ELayout.h"
#include "utils/EImageIO.h"
#include "utils/ETableIO.h"
#include "enum/EPlacement.h"
#include "utils/EPdfPages.h"
#include "utils/EAnimation.h"
#include "utils/ECodeTools.h"
#include "utils/EDataUtils.h"
#include "enum/EOrientation.h"
#include "utils/EDocumentIO.h"
#include "utils/RandomUtils.h"
#include "config/EValueUtils.h"
#include "style/theme/ETheme.h"
#include "utils/EFileBrowser.h"
#include "utils/ETextDocument.h"
#include "config/EDefaultConfig.h"
#include "enum/EValidationState.h"
#include "utils/EFilePickerUtils.h"
#include "component/EFileUploader.h"
#include "component/EChartRenderer.h"
#include "component/EEChartsBridge.h"
#include "component/EMasonryLayout.h"
#include "component/EWindowActions.h"
#include "component/EQrCodeRenderer.h"
#include "component/EShadowRenderer.h"
#include "component/ECaptchaRenderer.h"
#include "component/EBackdropRenderer.h"
#include "state/EComponentStateObject.h"
#include "component/EAdvancedRectangle.h"
#include "component/EWatermarkRenderer.h"
#include "style/palettes/EPaletteManager.h"

namespace
{
struct QmlType
{
    const char *name;
    const char *path;
};

const QmlType PrivateTypes[] = {
    {"ColorSquare", "controls/private/ColorSquare.qml"},
    {"DragGesture", "controls/private/DragGesture.qml"},
    {"MessageCard", "controls/private/MessageCard.qml"},
    {"PickerPopup", "controls/private/PickerPopup.qml"},
    {"SliderTrack", "controls/private/SliderTrack.qml"},
    {"FieldSurface", "controls/private/FieldSurface.qml"},
    {"ScrollHandle", "controls/private/ScrollHandle.qml"},
    {"SliderHandle", "controls/private/SliderHandle.qml"},
    {"TransferPanel", "controls/private/TransferPanel.qml"},
    {"OptionDelegate", "controls/private/OptionDelegate.qml"},
    {"NotificationCard", "controls/private/NotificationCard.qml"},
};

const QmlType PublicTypes[] = {
    {"ETag", "controls/data/ETag.qml"},
    {"ECol", "controls/basic/ECol.qml"},
    {"EKbd", "controls/basic/EKbd.qml"},
    {"ERow", "controls/basic/ERow.qml"},
    {"EApp", "controls/config/EApp.qml"},
    {"ECard", "controls/data/ECard.qml"},
    {"EChip", "controls/data/EChip.qml"},
    {"EForm", "controls/form/EForm.qml"},
    {"EKnob", "controls/form/EKnob.qml"},
    {"EList", "controls/data/EList.qml"},
    {"ERate", "controls/form/ERate.qml"},
    {"ETour", "controls/data/ETour.qml"},
    {"ETree", "controls/data/ETree.qml"},
    {"EFlex", "controls/basic/EFlex.qml"},
    {"EIcon", "controls/basic/EIcon.qml"},
    {"ELink", "controls/basic/ELink.qml"},
    {"EMain", "controls/basic/EMain.qml"},
    {"EText", "controls/basic/EText.qml"},
    {"EBadge", "controls/data/EBadge.qml"},
    {"EChart", "controls/data/EChart.qml"},
    {"EEmpty", "controls/data/EEmpty.qml"},
    {"EGantt", "controls/data/EGantt.qml"},
    {"EImage", "controls/data/EImage.qml"},
    {"EInput", "controls/form/EInput.qml"},
    {"ELabel", "controls/form/ELabel.qml"},
    {"EListy", "controls/data/EListy.qml"},
    {"ERadio", "controls/form/ERadio.qml"},
    {"ETable", "controls/data/ETable.qml"},
    {"EAside", "controls/basic/EAside.qml"},
    {"EClip", "controls/effects/EClip.qml"},
    {"ESpace", "controls/basic/ESpace.qml"},
    {"EAvatar", "controls/data/EAvatar.qml"},
    {"ELottie", "controls/data/ELottie.qml"},
    {"EQRCode", "controls/data/EQRCode.qml"},
    {"EResult", "controls/data/EResult.qml"},
    {"ESelect", "controls/form/ESelect.qml"},
    {"ESlider", "controls/form/ESlider.qml"},
    {"ESwitch", "controls/form/ESwitch.qml"},
    {"EUpload", "controls/form/EUpload.qml"},
    {"EAppBar", "controls/basic/EAppBar.qml"},
    {"EButton", "controls/basic/EButton.qml"},
    {"EFooter", "controls/basic/EFooter.qml"},
    {"EHeader", "controls/basic/EHeader.qml"},
    {"EBarcode", "controls/data/EBarcode.qml"},
    {"ECaptcha", "controls/form/ECaptcha.qml"},
    {"EComment", "controls/data/EComment.qml"},
    {"ECompare", "controls/data/ECompare.qml"},
    {"EDiagram", "controls/data/EDiagram.qml"},
    {"EDock", "controls/navigation/EDock.qml"},
    {"EECharts", "controls/data/EECharts.qml"},
    {"EInplace", "controls/data/EInplace.qml"},
    {"EListbox", "controls/form/EListbox.qml"},
    {"EMapView", "controls/data/EMapView.qml"},
    {"EMarquee", "controls/data/EMarquee.qml"},
    {"EMention", "controls/form/EMention.qml"},
    {"EMenu", "controls/navigation/EMenu.qml"},
    {"ESpinBox", "controls/form/ESpinBox.qml"},
    {"ETabs", "controls/navigation/ETabs.qml"},
    {"EAlert", "controls/indicator/EAlert.qml"},
    {"ERipple", "controls/effects/ERipple.qml"},
    {"EShadow", "controls/effects/EShadow.qml"},
    {"EToolBar", "controls/basic/EToolBar.qml"},
    {"EAffix", "controls/navigation/EAffix.qml"},
    {"ECalendar", "controls/data/ECalendar.qml"},
    {"ECarousel", "controls/data/ECarousel.qml"},
    {"ECascader", "controls/form/ECascader.qml"},
    {"EChatView", "controls/data/EChatView.qml"},
    {"ECheckBox", "controls/form/ECheckBox.qml"},
    {"ECodeView", "controls/data/ECodeView.qml"},
    {"ECollapse", "controls/data/ECollapse.qml"},
    {"EDeferred", "controls/data/EDeferred.qml"},
    {"EDivider", "controls/others/EDivider.qml"},
    {"EEquation", "controls/data/EEquation.qml"},
    {"EFormItem", "controls/form/EFormItem.qml"},
    {"EFormList", "controls/form/EFormList.qml"},
    {"EInputOtp", "controls/form/EInputOtp.qml"},
    {"EInputTag", "controls/form/EInputTag.qml"},
    {"EListItem", "controls/data/EListItem.qml"},
    {"EMarkdown", "controls/data/EMarkdown.qml"},
    {"EMdiArea", "controls/layout/EMdiArea.qml"},
    {"EOrgChart", "controls/data/EOrgChart.qml"},
    {"ESkeleton", "controls/data/ESkeleton.qml"},
    {"ESteps", "controls/navigation/ESteps.qml"},
    {"ETagGroup", "controls/data/ETagGroup.qml"},
    {"ETerminal", "controls/data/ETerminal.qml"},
    {"ETimeline", "controls/data/ETimeline.qml"},
    {"ETransfer", "controls/form/ETransfer.qml"},
    {"EUndoView", "controls/data/EUndoView.qml"},
    {"EAcrylic", "controls/effects/EAcrylic.qml"},
    {"EDialog", "controls/indicator/EDialog.qml"},
    {"EDragMove", "controls/basic/EDragMove.qml"},
    {"EDrawer", "controls/indicator/EDrawer.qml"},
    {"EFieldset", "controls/basic/EFieldset.qml"},
    {"EFlexItem", "controls/basic/EFlexItem.qml"},
    {"ESplitter", "controls/basic/ESplitter.qml"},
    {"ETextArea", "controls/basic/ETextArea.qml"},
    {"EAnchor", "controls/navigation/EAnchor.qml"},
    {"EChatInput", "controls/form/EChatInput.qml"},
    {"ECountdown", "controls/data/ECountdown.qml"},
    {"EHighlight", "controls/data/EHighlight.qml"},
    {"EIftaLabel", "controls/form/EIftaLabel.qml"},
    {"ELogViewer", "controls/data/ELogViewer.qml"},
    {"EOrderList", "controls/data/EOrderList.qml"},
    {"EPdfViewer", "controls/data/EPdfViewer.qml"},
    {"ERibbon", "controls/navigation/ERibbon.qml"},
    {"EScheduler", "controls/data/EScheduler.qml"},
    {"ESegmented", "controls/data/ESegmented.qml"},
    {"ESignature", "controls/form/ESignature.qml"},
    {"EStatistic", "controls/data/EStatistic.qml"},
    {"ETaskBoard", "controls/data/ETaskBoard.qml"},
    {"EWizard", "controls/navigation/EWizard.qml"},
    {"EContainer", "controls/basic/EContainer.qml"},
    {"EFocusTrap", "controls/basic/EFocusTrap.qml"},
    {"ELoading", "controls/indicator/ELoading.qml"},
    {"EMessage", "controls/indicator/EMessage.qml"},
    {"EPopover", "controls/indicator/EPopover.qml"},
    {"ERectangle", "controls/basic/ERectangle.qml"},
    {"EResizeBox", "controls/basic/EResizeBox.qml"},
    {"EScrollbar", "controls/basic/EScrollbar.qml"},
    {"EToolTip", "controls/indicator/EToolTip.qml"},
    {"ETrigger", "controls/indicator/ETrigger.qml"},
    {"EBacktop", "controls/navigation/EBacktop.qml"},
    {"ECodeEditor", "controls/data/ECodeEditor.qml"},
    {"EDatePicker", "controls/form/EDatePicker.qml"},
    {"EDiffViewer", "controls/data/EDiffViewer.qml"},
    {"EFilePicker", "controls/form/EFilePicker.qml"},
    {"EFloatLabel", "controls/form/EFloatLabel.qml"},
    {"EFontPicker", "controls/form/EFontPicker.qml"},
    {"EInputGroup", "controls/form/EInputGroup.qml"},
    {"EJsonViewer", "controls/data/EJsonViewer.qml"},
    {"EMenuBar", "controls/navigation/EMenuBar.qml"},
    {"EMeterGroup", "controls/data/EMeterGroup.qml"},
    {"EPagination", "controls/data/EPagination.qml"},
    {"EPivotPanel", "controls/data/EPivotPanel.qml"},
    {"ERadioGroup", "controls/form/ERadioGroup.qml"},
    {"ERangeInput", "controls/form/ERangeInput.qml"},
    {"ESchemaForm", "controls/form/ESchemaForm.qml"},
    {"ESidebar", "controls/navigation/ESidebar.qml"},
    {"EStatusBar", "controls/layout/EStatusBar.qml"},
    {"EStatusView", "controls/data/EStatusView.qml"},
    {"ETextEditor", "controls/form/ETextEditor.qml"},
    {"ETimePicker", "controls/form/ETimePicker.qml"},
    {"ETimeSelect", "controls/form/ETimeSelect.qml"},
    {"ETreeSelect", "controls/form/ETreeSelect.qml"},
    {"EWatermark", "controls/others/EWatermark.qml"},
    {"EProgress", "controls/indicator/EProgress.qml"},
    {"ETextButton", "controls/basic/ETextButton.qml"},
    {"ETypography", "controls/basic/ETypography.qml"},
    {"EAvatarGroup", "controls/data/EAvatarGroup.qml"},
    {"EBlockEditor", "controls/data/EBlockEditor.qml"},
    {"EButtonGroup", "controls/form/EButtonGroup.qml"},
    {"EColorPicker", "controls/form/EColorPicker.qml"},
    {"EDropdown", "controls/navigation/EDropdown.qml"},
    {"EImageViewer", "controls/data/EImageViewer.qml"},
    {"EMediaPlayer", "controls/data/EMediaPlayer.qml"},
    {"EMegaMenu", "controls/navigation/EMegaMenu.qml"},
    {"ERadioButton", "controls/form/ERadioButton.qml"},
    {"ERangeSlider", "controls/form/ERangeSlider.qml"},
    {"ESettingCard", "controls/form/ESettingCard.qml"},
    {"ESpreadsheet", "controls/data/ESpreadsheet.qml"},
    {"EThemeSwitch", "controls/form/EThemeSwitch.qml"},
    {"EWheelPicker", "controls/form/EWheelPicker.qml"},
    {"EBorderBeam", "controls/effects/EBorderBeam.qml"},
    {"EFloatButton", "controls/basic/EFloatButton.qml"},
    {"EAutocomplete", "controls/form/EAutocomplete.qml"},
    {"EDescriptions", "controls/data/EDescriptions.qml"},
    {"EDockManager", "controls/layout/EDockManager.qml"},
    {"EFileExplorer", "controls/data/EFileExplorer.qml"},
    {"EFolderPicker", "controls/form/EFolderPicker.qml"},
    {"EImageCropper", "controls/data/EImageCropper.qml"},
    {"EPrintPreview", "controls/data/EPrintPreview.qml"},
    {"EPropertyGrid", "controls/data/EPropertyGrid.qml"},
    {"ERelativeTime", "controls/data/ERelativeTime.qml"},
    {"ESkeletonItem", "controls/data/ESkeletonItem.qml"},
    {"ECopyableText", "controls/basic/ECopyableText.qml"},
    {"ELoadingBar", "controls/indicator/ELoadingBar.qml"},
    {"EMessageBox", "controls/indicator/EMessageBox.qml"},
    {"EOverflowList", "controls/basic/EOverflowList.qml"},
    {"EPopconfirm", "controls/indicator/EPopconfirm.qml"},
    {"ERotatingIcon", "controls/basic/ERotatingIcon.qml"},
    {"EBreadcrumb", "controls/navigation/EBreadcrumb.qml"},
    {"ECascaderPanel", "controls/form/ECascaderPanel.qml"},
    {"ECheckBoxGroup", "controls/form/ECheckBoxGroup.qml"},
    {"EFilterBuilder", "controls/data/EFilterBuilder.qml"},
    {"EPageHeader", "controls/navigation/EPageHeader.qml"},
    {"EParallaxView", "controls/effects/EParallaxView.qml"},
    {"ESplitterPanel", "controls/basic/ESplitterPanel.qml"},
    {"ECheckBoxButton", "controls/form/ECheckBoxButton.qml"},
    {"EDateTimePicker", "controls/form/EDateTimePicker.qml"},
    {"EDocumentEditor", "controls/data/EDocumentEditor.qml"},
    {"EInfiniteScroll", "controls/data/EInfiniteScroll.qml"},
    {"EShortcutPicker", "controls/form/EShortcutPicker.qml"},
    {"ENotification", "controls/indicator/ENotification.qml"},
    {"EConfigProvider", "controls/config/EConfigProvider.qml"},
    {"EDatePickerPanel", "controls/form/EDatePickerPanel.qml"},
    {"ESystemTrayIcon", "controls/others/ESystemTrayIcon.qml"},
    {"EDialogService", "controls/indicator/EDialogService.qml"},
    {"EDynamicDialog", "controls/indicator/EDynamicDialog.qml"},
    {"EStaggeredLayout", "controls/basic/EStaggeredLayout.qml"},
    {"EColorPickerPanel", "controls/form/EColorPickerPanel.qml"},
    {"EDashboardLayout", "controls/layout/EDashboardLayout.qml"},
    {"EAnimateOnScroll", "controls/effects/EAnimateOnScroll.qml"},
    {"ECircleProgress", "controls/indicator/ECircleProgress.qml"},
    {"EFloatButtonGroup", "controls/basic/EFloatButtonGroup.qml"},
    {"ECommandPalette", "controls/navigation/ECommandPalette.qml"},
    {"EMultiColumnSelect", "controls/form/EMultiColumnSelect.qml"},
    {"EApplicationWindow", "controls/basic/EApplicationWindow.qml"},
    {"EBottomNavigation", "controls/navigation/EBottomNavigation.qml"},
};
}

void EUI::registerTypes(QQmlEngine *engine)
{
    initializeEngine(engine, uri_);
    registerTypes(uri_);
}

void EUI::registerTypes(const char *uri) const
{
    int major = major_;
    int minor = minor_;
    qmlRegisterType<EComponentStateObject>(uri, major, minor, "EComponentStateObject");
    qmlRegisterType<EAdvancedRectangle>(uri, major, minor, "EAdvancedRectangle");
    qmlRegisterType<ECodeTools>("EUI.Private", major, minor, "CodeTools");
    qmlRegisterType<EFilePickerUtils>("EUI.Private", major, minor, "PickerFileUtils");
    qmlRegisterType<EDocumentIO>("EUI.Private", major, minor, "DocumentIO");
    qmlRegisterType<EFileBrowser>("EUI.Private", major, minor, "FileBrowser");
    qmlRegisterType<EPdfPages>("EUI.Private", major, minor, "PdfPages");
    qmlRegisterType<EImageIO>("EUI.Private", major, minor, "ImageIO");
    qmlRegisterType<ETextDocument>("EUI.Private", major, minor, "TextDocument");
    qmlRegisterType<EFileUploader>("EUI.Private", major, minor, "FileUploader");
    qmlRegisterType<EShadowRenderer>("EUI.Private", major, minor, "ShadowRenderer");
    qmlRegisterType<EBackdropRenderer>("EUI.Private", major, minor, "BackdropRenderer");
    qmlRegisterType<EWatermarkRenderer>("EUI.Private", major, minor, "WatermarkRenderer");
    qmlRegisterType<EQrCodeRenderer>("EUI.Private", major, minor, "QrCodeRenderer");
    qmlRegisterType<EChartRenderer>("EUI.Private", major, minor, "ChartRenderer");
    qmlRegisterType<EMasonryLayout>("EUI.Private", major, minor, "MasonryLayout");
    qmlRegisterType<ECaptchaRenderer>("EUI.Private", major, minor, "CaptchaRenderer");
    qmlRegisterType<EWindowActions>("EUI.Private", major, minor, "WindowActions");
    qmlRegisterType<EEChartsBridge>("EUI.Private", major, minor, "EChartsBridge");
    qmlRegisterSingletonType(QUrl(QStringLiteral("qrc:/qt/qml/EUI/controls/private/RelativeClock.qml")),
                             "EUI.Private",
                             major,
                             minor,
                             "RelativeClock");
    qmlRegisterModule("EUI.Private", major, minor);

    qmlRegisterSingletonType<EAnimation>(uri,
                                        major,
                                        minor,
                                        "EAnimation",
                                        [](QQmlEngine *engine, QJSEngine *) -> QObject *
                                        {
                                            return new EAnimation(engine);
                                        });

    // A plugin built with an older Qt 6 SDK may run on a newer engine.
    const bool explicitOverrides = QLibraryInfo::version() >= QVersionNumber(6, 12);
    for (const auto &type : PublicTypes)
    {
        QString path = QString::fromLatin1(type.path);
        if (explicitOverrides && (qstrcmp(type.name, "ETransfer") == 0 || qstrcmp(type.name, "ETreeSelect") == 0
                                  || qstrcmp(type.name, "EUpload") == 0))
            path.replace(QStringLiteral(".qml"), QStringLiteral(".qt612.qml"));
        qmlRegisterType(QUrl(QStringLiteral("qrc:/qt/qml/EUI/") + path), uri, major, minor, type.name);
    }
    for (const auto &type : PrivateTypes)
        qmlRegisterType(QUrl(QStringLiteral("qrc:/qt/qml/EUI/") + QString::fromLatin1(type.path)),
                        "EUI.Private",
                        major,
                        minor,
                        type.name);

    qmlRegisterUncreatableMetaObject(
        EIcons::staticMetaObject, uri, major, minor, "EIcons", "Access to enums & flags only");
    qmlRegisterUncreatableMetaObject(
        EOrientation::staticMetaObject, uri, major, minor, "EOrientation", "Access to enums & flags only");
    qmlRegisterUncreatableMetaObject(
        EPlacement::staticMetaObject, uri, major, minor, "EPlacement", "Access to enums & flags only");
    qmlRegisterUncreatableMetaObject(
        EStyle::staticMetaObject, uri, major, minor, "EStyle", "Access to enums & flags only");
    qmlRegisterUncreatableMetaObject(
        EValidationState::staticMetaObject, uri, major, minor, "EValidationState", "Access to enums & flags only");
    qmlRegisterModule(uri, major, minor);
}

void EUI::initializeEngine(QQmlEngine *engine, [[maybe_unused]] const char *uri)
{
    EDefaultConfig *defs = EDefaultConfig::getInstance();
    if (!qGuiApp->property("_euiFontInitialized").toBool())
    {
        qGuiApp->setProperty("_euiFontInitialized", true);
        QFont font = QFontDatabase::systemFont(QFontDatabase::GeneralFont);
        if (QGuiApplication::font() == font)
        {
            font.setFamily(defs->primaryFontFamily());
            font.setPixelSize(defs->fontPixelSize());
            QGuiApplication::setFont(font);
        }
    }

    ETheme *theme                   = ETheme::getInstance();
    ELayout *layout                 = ELayout::getInstance();
    RandomUtils *random             = RandomUtils::getInstance();
    EPaletteManager *paletteManager = EPaletteManager::getInstance();
    EDataUtils *dataUtils           = new EDataUtils(engine);

    engine->rootContext()->setContextProperty("ELocale", ELocale::getInstance());
    engine->rootContext()->setContextProperty("EDataUtils", dataUtils);
    engine->rootContext()->setContextProperty("ETableIO", new ETableIO(engine));
    engine->rootContext()->setContextProperty("EValueUtils", new EValueUtils(engine));
    engine->rootContext()->setContextProperty("ETheme", theme);
    engine->rootContext()->setContextProperty("ELayout", layout);
    engine->rootContext()->setContextProperty("RandomUtils", random);
    engine->rootContext()->setContextProperty("EDefaultConfig", defs);
    engine->rootContext()->setContextProperty("EPaletteManager", paletteManager);

    // Shared JavaScript libraries do not inherit QML context properties.
    engine->globalObject().setProperty(QStringLiteral("EDataUtils"), engine->newQObject(dataUtils));
}
