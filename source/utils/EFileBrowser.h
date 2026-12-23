#pragma once

#include <QUrl>
#include <QObject>
#include <QVariantMap>

class EFileBrowser : public QObject
{
    Q_OBJECT

public:
    explicit EFileBrowser(QObject *parent = nullptr);

    Q_INVOKABLE QVariantMap inspect(const QUrl &root, const QUrl &location) const;
};
