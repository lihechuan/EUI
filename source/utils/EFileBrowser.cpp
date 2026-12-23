#include <QDir>
#include <QFile>
#include <QFileInfo>
#ifdef Q_OS_WIN
#include <filesystem>
#endif

#include "EFileBrowser.h"

namespace
{
QString canonical(const QUrl &url)
{
    if (!url.isLocalFile() || url.hasQuery() || url.hasFragment() || !QDir::isAbsolutePath(url.toLocalFile()))
        return {};
#ifdef Q_OS_WIN
    // QFileInfo may leave an intermediate NTFS junction unresolved.
    std::error_code error;
    const auto path = std::filesystem::canonical(url.toLocalFile().toStdWString(), error);
    return error ? QString() : QDir::fromNativeSeparators(QString::fromStdWString(path.wstring()));
#else
    return QFileInfo(url.toLocalFile()).canonicalFilePath();
#endif
}

bool contains(const QDir &root, const QString &path)
{
    if (path.isEmpty())
        return false;
    const auto relative = root.relativeFilePath(path);
    return !QDir::isAbsolutePath(relative) && relative != QStringLiteral("..") &&
           !relative.startsWith(QStringLiteral("../"));
}
}

EFileBrowser::EFileBrowser(QObject *parent) : QObject(parent)
{
}

QVariantMap EFileBrowser::inspect(const QUrl &root, const QUrl &location) const
{
    const auto base = canonical(root);
    const auto path = location.isEmpty() ? base : canonical(location);
    const QDir directory(base);
    if (base.isEmpty() || !directory.exists() || !contains(directory, path))
        return {};
    const QFileInfo target(path);
    if (!target.isReadable())
        return {};
    if (target.isFile())
    {
        QFile file(path);
        if (!file.open(QIODevice::ReadOnly))
            return {};
        const QByteArray data = file.read(65536);
        if (file.error() != QFileDevice::NoError)
            return {};
        const bool binary = data.contains('\0');
        return {{"file", true}, {"url", QUrl::fromLocalFile(path)}, {"binary", binary}, {"size", target.size()},
                {"truncated", !file.atEnd()}, {"text", binary ? QString() : QString::fromUtf8(data)}};
    }
    if (!target.isDir())
        return {};
    const QDir folder(path);
    const auto items = folder.entryInfoList(QDir::Dirs | QDir::Files | QDir::NoDotAndDotDot | QDir::Readable,
                                            QDir::Name | QDir::IgnoreCase | QDir::DirsFirst);
    QVariantList entries;
    for (const auto &item : items)
    {
        if (item.isSymLink() || item.isJunction() || !contains(directory, item.canonicalFilePath()))
            continue;
        const auto url = QUrl::fromLocalFile(item.absoluteFilePath());
        entries.append(QVariantMap{{"label", item.fileName()}, {"id", url.toString()}, {"url", url},
                                   {"directory", item.isDir()}, {"isLeaf", !item.isDir()},
                                   {"size", item.isFile() ? item.size() : qint64(0)}});
    }
    const auto parent = target.absolutePath();
    return {{"entries", entries}, {"path", QDir::toNativeSeparators(path)}, {"url", QUrl::fromLocalFile(path)},
            {"parentUrl", path != base && contains(directory, parent) ? QUrl::fromLocalFile(parent) : QUrl()}};
}
