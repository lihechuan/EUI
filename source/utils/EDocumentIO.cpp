#include <QImage>
#include <QBuffer>
#include <QPainter>
#include <QPrinter>
#include <QPageSize>
#include <QSaveFile>
#include <QPdfWriter>
#ifdef Q_OS_WASM
#include <QQmlEngine>
#endif
#include <QPrinterInfo>
#include <QTextDocument>
#include <QGuiApplication>
#ifdef Q_OS_WASM
#include <QQuickImageProvider>
#endif
#include <QAbstractTextDocumentLayout>

#include "EDocumentIO.h"

namespace
{
constexpr int EdgeMargin = 68;
constexpr int SideMargin = 56;
constexpr int PageWidth  = 794;
constexpr int PageHeight = 1123;

#ifdef Q_OS_WASM
// The Qt 5 WebAssembly network backend cannot load data URLs in a QML Image.
class PageImages : public QQuickImageProvider
{
public:
    PageImages();

    QImage requestImage(const QString &id, QSize *size, const QSize &) override;
};

PageImages::PageImages() : QQuickImageProvider(Image)
{
}

QImage PageImages::requestImage(const QString &id, QSize *size, const QSize &)
{
    const auto bytes = QByteArray::fromBase64(id.toLatin1(), QByteArray::Base64UrlEncoding);
    const auto image = QImage::fromData(bytes, "PNG");
    if (size)
        *size = image.size();
    return image;
}
#endif

class PrintDocument : public QTextDocument
{
protected:
    QVariant loadResource(int, const QUrl &) override;
};

QVariant PrintDocument::loadResource(int, const QUrl &)
{
    return {};
}

void drawPage(QPainter &painter, QTextDocument &text, const QVariantMap &content, int page)
{
    const int width  = PageWidth - 2 * SideMargin;
    const int height = PageHeight - 2 * EdgeMargin;
    const int origin = (page - 1) * height;
    painter.save();
    painter.setPen(QColor(80, 87, 98));
    QFont font;
    font.setPixelSize(13);
    painter.setFont(font);
    painter.drawText(QRect(SideMargin, 18, width, 30), Qt::AlignVCenter, content.value("header").toString());
    painter.drawText(QRect(SideMargin, PageHeight - 50, width - 95, 30), Qt::AlignVCenter,
                     content.value("footer").toString());
    painter.drawText(QRect(SideMargin, PageHeight - 50, width, 30), Qt::AlignVCenter | Qt::AlignRight,
                     QStringLiteral("%1 / %2").arg(page).arg(text.pageCount()));
    painter.translate(SideMargin, EdgeMargin - origin);
    const QRectF clip(0, origin, width, height);
    painter.setClipRect(clip);
    QAbstractTextDocumentLayout::PaintContext context;
    // Qt includes blocks touching the clip edge in the PDF text layer.
    context.clip = clip.adjusted(0, 0.01, 0, -0.01);
    context.palette.setColor(QPalette::Text, Qt::black);
    context.palette.setColor(QPalette::Base, Qt::white);
    text.documentLayout()->draw(&painter, context);
    painter.restore();
}

bool printDocument(QPagedPaintDevice &device, QTextDocument &text, const QVariantMap &content)
{
    device.setPageSize(QPageSize(QPageSize::A4));
    device.setPageMargins(QMarginsF(0, 0, 0, 0));
    QPainter painter;
    if (!painter.begin(&device))
        return false;
    for (int page = 1; page <= text.pageCount(); ++page)
    {
        if (page > 1 && !device.newPage())
            return false;
        const auto factor = qMin(device.width() / qreal(PageWidth), device.height() / qreal(PageHeight));
        painter.save();
        painter.scale(factor, factor);
        drawPage(painter, text, content, page);
        painter.restore();
    }
    return painter.end();
}
}

EDocumentIO::EDocumentIO(QObject *parent) : QObject(parent)
{
}

QVariantMap EDocumentIO::render(const QVariantMap &content, int page, qreal scale, const QUrl &output) const
{
    if (!qIsFinite(scale) || scale < 0.25 || scale > 3 || content.value("html").toString().size() > 4194304)
        return {};
    PrintDocument text;
    text.setDocumentMargin(0);
    text.setPageSize(QSizeF(PageWidth - 2 * SideMargin, PageHeight - 2 * EdgeMargin));
    text.setHtml(content.value("html").toString());
    const int pages = qMax(1, text.pageCount());
    if (pages > 2048)
        return {};
    const QString printerName = content.value("printer").toString();
    if (!output.isEmpty())
    {
        if (!output.isLocalFile() || output.hasQuery() || output.hasFragment() ||
            !output.toLocalFile().endsWith(QStringLiteral(".pdf"), Qt::CaseInsensitive))
            return {};
        QSaveFile target(output.toLocalFile());
        if (!target.open(QIODevice::WriteOnly))
            return {};
        {
            QPdfWriter writer(&target);
            writer.setResolution(96);
            if (!printDocument(writer, text, content))
                return {};
        }
        return {{"ok", target.commit()}, {"pages", pages}};
    }
    if (!printerName.isEmpty())
    {
        if (QGuiApplication::platformName() == QStringLiteral("offscreen") ||
            !QPrinterInfo::availablePrinterNames().contains(printerName))
            return {};
        QPrinter printer(QPrinter::HighResolution);
        printer.setPrinterName(printerName);
        return {{"ok", printDocument(printer, text, content)}, {"pages", pages}};
    }
    page = qBound(1, page, pages);
    QImage image(qRound(PageWidth * scale), qRound(PageHeight * scale), QImage::Format_RGB32);
    if (image.isNull())
        return {};
    image.fill(Qt::white);
    QPainter painter(&image);
    painter.scale(scale, scale);
    drawPage(painter, text, content, page);
    painter.end();
    QBuffer buffer;
    if (!buffer.open(QIODevice::WriteOnly) || !image.save(&buffer, "PNG"))
        return {};
#ifdef Q_OS_WASM
    auto *engine = qmlEngine(this);
    if (!engine)
        return {};
    if (!engine->imageProvider(QStringLiteral("euidocument")))
        engine->addImageProvider(QStringLiteral("euidocument"), new PageImages);
    const auto source = QStringLiteral("image://euidocument/") +
                        QString::fromLatin1(buffer.data().toBase64(QByteArray::Base64UrlEncoding));
#else
    const auto source = QStringLiteral("data:image/png;base64,") + QString::fromLatin1(buffer.data().toBase64());
#endif
    return {{"ok", true}, {"page", page}, {"pages", pages}, {"image", source}};
}
