#pragma once

#include <QUrl>
#include <QObject>
#include <QVariantMap>

class EDocumentIO : public QObject
{
    Q_OBJECT

public:
    explicit EDocumentIO(QObject *parent = nullptr);

    Q_INVOKABLE QVariantMap readDocx(const QUrl &url) const;
    Q_INVOKABLE QVariantMap writeDocx(const QUrl &url, const QVariantMap &content) const;
    Q_INVOKABLE QVariantMap render(const QVariantMap &content, int page, qreal scale, const QUrl &output) const;
};
