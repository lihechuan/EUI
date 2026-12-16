#include <QDir>
#include <QFile>
#include <QtTest>
#include <QProcess>
#include <QSysInfo>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonObject>
#include <QJsonDocument>
#include <QTemporaryDir>
#include <QStandardPaths>
#include <QCoreApplication>
#include <QCryptographicHash>
#include <QProcessEnvironment>

#include "Example3DRuntime.h"

class MacRuntimeTest : public QObject
{
    Q_OBJECT

private slots:
    void installBundle();
};

void MacRuntimeTest::installBundle()
{
    QTemporaryDir payload;
    QVERIFY(payload.isValid());
    const auto data = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    QVERIFY2(data.startsWith(qEnvironmentVariable("EUI_MAC_RUNTIME_TEST_HOME") + QLatin1Char('/')), qPrintable(data));
    const QString contents = QStringLiteral("EUI Gallery.app/Contents/");
    const auto entry       = contents + QStringLiteral("MacOS/example");
    const auto config      = contents + QStringLiteral("Resources/qt.conf");
    const auto core        = contents + QStringLiteral("Frameworks/QtCore.framework/Versions/");
    const auto quick       = contents + QStringLiteral("Frameworks/QtQuick3D.framework/Versions/A/QtQuick3D");
    const auto digest      = [](const QByteArray &bytes)
    { return QString::fromLatin1(QCryptographicHash::hash(bytes, QCryptographicHash::Sha256).toHex()); };
    QJsonArray files;
    for (const auto &path : {entry, config, core + QStringLiteral("A/QtCore"), quick})
    {
        const bool executable = path == entry;
        const QByteArray bytes =
            executable ? QByteArray("#!/bin/sh\nwhile [ \"$1\" != --quick3d-ready-file ]; do\n"
                                    "  [ \"$#\" -gt 0 ] || exit 1\n  shift\ndone\nprintf ready > \"$2\"\nsleep 1\n")
                       : QByteArray("fixture");
        QFile file(payload.filePath(path));
        QVERIFY(QDir().mkpath(QFileInfo(file).path()));
        QVERIFY(file.open(QIODevice::WriteOnly));
        QCOMPARE(file.write(bytes), qint64(bytes.size()));
        files.append(QJsonObject{
            {"path", path}, {"size", int(bytes.size())}, {"sha256", digest(bytes)}, {"executable", executable}});
    }
    const auto link = core + QStringLiteral("Current");
    files.append(QJsonObject{{"path", link}, {"link", "A"}, {"size", 0}, {"sha256", digest({})}});
    const auto arch     = QSysInfo::currentCpuArchitecture() == QStringLiteral("arm64") ? "arm64" : "x64";
    const auto manifest = QJsonDocument(QJsonObject{{"schema", 1},
                                                    {"platform", "macos"},
                                                    {"architecture", arch},
                                                    {"entry", entry},
                                                    {"galleryVersion", EUI_GALLERY_VERSION},
                                                    {"galleryRevision", EUI_GALLERY_REVISION},
                                                    {"files", files}})
                              .toJson();
    QFile file(payload.filePath(QStringLiteral("manifest.json")));
    QVERIFY(file.open(QIODevice::WriteOnly));
    QCOMPARE(file.write(manifest), qint64(manifest.size()));
    file.close();

    Example3DRuntime runtime(nullptr, payload.path());
    QSignalSpy ready(&runtime, &Example3DRuntime::handoffReady);
    runtime.install(QStringLiteral("en"), false);
    QTRY_VERIFY(!runtime.busy());
    QVERIFY2(ready.count() == 1, qPrintable(runtime.error()));
    const QDir installed(data + QStringLiteral("/EUI/Quick3D/") + digest(manifest));
    QVERIFY(QFileInfo(installed.filePath(entry)).isExecutable());
    QVERIFY(!QFileInfo(installed.filePath(config)).isExecutable());
    QVERIFY(QFileInfo(installed.filePath(link)).isSymLink());
    const auto binary = QFileInfo(installed.filePath(core + QStringLiteral("A/QtCore")));
    QVERIFY(binary.isFile());
    QCOMPARE(QFileInfo(installed.filePath(link + QStringLiteral("/QtCore"))).canonicalFilePath(),
             binary.canonicalFilePath());
}

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    if (qEnvironmentVariableIsSet("EUI_MAC_RUNTIME_TEST_HOME"))
    {
        QStandardPaths::setTestModeEnabled(true);
        MacRuntimeTest test;
        return QTest::qExec(&test, argc, argv);
    }

    // Foundation can shorten /private/var to /var. Use the build directory for a stable home before startup.
    QTemporaryDir home(QDir::current().filePath(QStringLiteral("eui-home-XXXXXX")));
    if (!home.isValid())
        return 1;
    const auto path = QFileInfo(home.path()).canonicalFilePath();
    if (path.isEmpty())
        return 1;
    auto environment = QProcessEnvironment::systemEnvironment();
    environment.insert(QStringLiteral("HOME"), path);
    environment.insert(QStringLiteral("CFFIXED_USER_HOME"), path);
    environment.insert(QStringLiteral("EUI_MAC_RUNTIME_TEST_HOME"), path);
    QProcess child;
    child.setProcessEnvironment(environment);
    child.setProcessChannelMode(QProcess::ForwardedChannels);
    child.start(app.applicationFilePath(), app.arguments().mid(1));
    if (!child.waitForFinished(20000) || child.exitStatus() != QProcess::NormalExit)
        return 1;
    return child.exitCode();
}

#include "tst_macos_runtime.moc"
