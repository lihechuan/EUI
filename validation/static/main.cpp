#include <QFile>
#include <QFont>
#include <QQmlEngine>
#include <QQmlComponent>
#include <QScopedPointer>
#include <QGuiApplication>

int main(int argc, char *argv[])
{
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
    if (qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE"))
        qputenv("QT_QUICK_CONTROLS_STYLE", "Basic");
#endif
    QGuiApplication application(argc, argv);
    if (!QFile::exists(QStringLiteral(":/qt-project.org/imports/EUI.1/qmldir")))
        return 1;
    QFont hostFont = application.font();
    for (int i = 0; i < 2; ++i)
    {
        hostFont.setPixelSize(21 + i);
        application.setFont(hostFont);
        QQmlEngine engine;
        QQmlComponent component(&engine);
        component.setData("import EUI 1.0\nEButton { text: ELocale.language }", QUrl());
        QScopedPointer<QObject> button(component.create());
        if (!button || button->property("text").toString().isEmpty())
        {
            qCritical() << "EButton failed to initialize on engine" << i << component.errors();
            return 1;
        }
        if (application.font().pixelSize() != hostFont.pixelSize())
        {
            qCritical() << "EUI replaced the host font on engine" << i;
            return 4;
        }
    }
    if (!QFile::exists(QStringLiteral(":/qt/qml/EUI/charts/echarts.min.js")))
        return 2;
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
    if (!QFile::exists(QStringLiteral(":/qt/qml/EUI/Shaders/theme-switch.frag.qsb")))
        return 3;
#endif
    return 0;
}
