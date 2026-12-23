#pragma once

#include <QUrl>
#include <QSizeF>
#include <QObject>
#include <QVariantList>

class QPdfDocument;

class EPdfPages : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool supported READ supported CONSTANT)

public:
    explicit EPdfPages(QObject *parent = nullptr);

    bool supported() const;
    Q_INVOKABLE int open(const QUrl &file);
    Q_INVOKABLE QSizeF size(int page) const;
    Q_INVOKABLE QString image(int page, int width) const;
    Q_INVOKABLE QVariantList search(const QString &text) const;

private:
    QPdfDocument *document_ = nullptr;
};
