#include <QBuffer>
#include <QFileInfo>
#ifdef EUI_HAS_PDF
#include <QtPdf/qpdfdocument.h>
#endif

#include "EPdfPages.h"

EPdfPages::EPdfPages(QObject *parent) : QObject(parent)
{
#ifdef EUI_HAS_PDF
    document_ = new QPdfDocument(this);
#endif
}

bool EPdfPages::supported() const
{
    return document_ != nullptr;
}

int EPdfPages::open(const QUrl &file)
{
#ifdef EUI_HAS_PDF
    document_->close();
    if (!file.isLocalFile() || file.hasQuery() || file.hasFragment() ||
        !file.toLocalFile().endsWith(QStringLiteral(".pdf"), Qt::CaseInsensitive) ||
        !QFileInfo(file.toLocalFile()).isFile())
        return 0;
    document_->load(file.toLocalFile());
    return document_->pageCount();
#else
    Q_UNUSED(file)
    return 0;
#endif
}

QSizeF EPdfPages::size(int page) const
{
#ifdef EUI_HAS_PDF
    if (page > 0 && page <= document_->pageCount())
    {
#if QT_VERSION >= QT_VERSION_CHECK(6, 0, 0)
        return document_->pagePointSize(page - 1);
#else
        return document_->pageSize(page - 1);
#endif
    }
#else
    Q_UNUSED(page)
#endif
    return {};
}

QString EPdfPages::image(int page, int width) const
{
#ifdef EUI_HAS_PDF
    const QSizeF points = size(page);
    if (points.isEmpty() || width <= 0)
        return {};
    const auto scale = qMin(qBound(1, width, 2400) / points.width(), 3200.0 / points.height());
    const auto image = document_->render(page - 1, (points * scale).toSize());
    QBuffer buffer;
    if (image.isNull() || !buffer.open(QIODevice::WriteOnly) || !image.save(&buffer, "PNG"))
        return {};
    return QStringLiteral("data:image/png;base64,") + QString::fromLatin1(buffer.data().toBase64());
#else
    Q_UNUSED(page)
    Q_UNUSED(width)
    return {};
#endif
}

QVariantList EPdfPages::search(const QString &text) const
{
    QVariantList pages;
#ifdef EUI_HAS_PDF
    if (!text.isEmpty())
    {
        for (int i = 0; i < document_->pageCount(); ++i)
            if (document_->getAllText(i).text().contains(text, Qt::CaseInsensitive))
                pages.append(i + 1);
    }
#else
    Q_UNUSED(text)
#endif
    return pages;
}
