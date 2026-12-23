#include <QFile>
#include <QRect>
#include <QColor>
#include <QBuffer>
#include <QVector>
#include <QFileInfo>
#include <QSaveFile>
#include <QTextBlock>
#include <QTextTable>
#include <QTextCursor>
#include <QTextDocument>
#include <QXmlStreamReader>
#include <QXmlStreamWriter>
#if QT_VERSION >= QT_VERSION_CHECK(6, 7, 0)
#include <QtCore/private/qzipreader_p.h>
#include <QtCore/private/qzipwriter_p.h>
#else
#include <QtGui/private/qzipreader_p.h>
#include <QtGui/private/qzipwriter_p.h>
#endif

#include "EDocumentIO.h"

namespace
{
const QString WordNs = QStringLiteral("http://schemas.openxmlformats.org/wordprocessingml/2006/main");
const QString RelNs  = QStringLiteral("http://schemas.openxmlformats.org/officeDocument/2006/relationships");

bool localDocx(const QUrl &url)
{
    return url.isLocalFile() && !url.hasQuery() && !url.hasFragment() &&
           url.toLocalFile().endsWith(QStringLiteral(".docx"), Qt::CaseInsensitive);
}

void writeRun(QXmlStreamWriter &xml, const QString &text, const QTextCharFormat &format)
{
    xml.writeStartElement("w:r");
    xml.writeStartElement("w:rPr");
    if (format.fontWeight() >= QFont::Bold)
        xml.writeEmptyElement("w:b");
    if (format.fontItalic())
        xml.writeEmptyElement("w:i");
    if (format.fontUnderline())
    {
        xml.writeEmptyElement("w:u");
        xml.writeAttribute("w:val", "single");
    }
    if (format.fontStrikeOut())
        xml.writeEmptyElement("w:strike");
    if (format.fontPointSize() > 0)
    {
        xml.writeEmptyElement("w:sz");
        xml.writeAttribute("w:val", QString::number(qRound(format.fontPointSize() * 2)));
    }
    if (format.foreground().style() == Qt::SolidPattern)
    {
        xml.writeEmptyElement("w:color");
        xml.writeAttribute("w:val", format.foreground().color().name().mid(1));
    }
    xml.writeEndElement();
    const auto lines = text.split(QChar::LineSeparator);
    for (int i = 0; i < lines.size(); ++i)
    {
        if (i)
            xml.writeEmptyElement("w:br");
        xml.writeStartElement("w:t");
        xml.writeAttribute("xml:space", "preserve");
        xml.writeCharacters(lines.at(i));
        xml.writeEndElement();
    }
    xml.writeEndElement();
}

QByteArray band(const QString &tag, const QString &value)
{
    QByteArray result;
    QXmlStreamWriter xml(&result);
    xml.writeStartDocument();
    xml.writeStartElement(tag);
    xml.writeNamespace(WordNs, "w");
    xml.writeStartElement("w:p");
    writeRun(xml, value, QTextCharFormat());
    xml.writeEndDocument();
    return result;
}

bool writeParagraph(QXmlStreamWriter &xml, const QTextBlock &block)
{
    if (block.textList() || block.text().contains(QChar::ObjectReplacementCharacter))
        return false;
    xml.writeStartElement("w:p");
    xml.writeStartElement("w:pPr");
    const auto alignment = block.blockFormat().alignment();
    xml.writeEmptyElement("w:jc");
    xml.writeAttribute("w:val",
                       alignment & Qt::AlignHCenter   ? "center"
                       : alignment & Qt::AlignRight   ? "right"
                       : alignment & Qt::AlignJustify ? "both"
                                                      : "left");
    if (block.blockFormat().pageBreakPolicy() & QTextFormat::PageBreak_AlwaysBefore)
        xml.writeEmptyElement("w:pageBreakBefore");
    xml.writeEndElement();
    for (auto it = block.begin(); !it.atEnd(); ++it)
        writeRun(xml, it.fragment().text(), it.fragment().charFormat());
    xml.writeEndElement();
    return true;
}

bool writeTable(QXmlStreamWriter &xml, const QTextTable &table)
{
    xml.writeStartElement("w:tbl");
    xml.writeStartElement("w:tblPr");
    xml.writeStartElement("w:tblBorders");
    for (const auto *edge : {"top", "left", "bottom", "right", "insideH", "insideV"})
    {
        xml.writeEmptyElement(QStringLiteral("w:") + edge);
        xml.writeAttribute("w:val", "single");
        xml.writeAttribute("w:sz", "4");
    }
    xml.writeEndElement();
    xml.writeEndElement();
    xml.writeStartElement("w:tblGrid");
    for (int col = 0; col < table.columns(); ++col)
    {
        xml.writeEmptyElement("w:gridCol");
        xml.writeAttribute("w:w", QString::number(9000 / table.columns()));
    }
    xml.writeEndElement();
    for (int row = 0; row < table.rows(); ++row)
    {
        xml.writeStartElement("w:tr");
        for (int col = 0; col < table.columns(); ++col)
        {
            const auto cell = table.cellAt(row, col);
            if (cell.column() != col)
                continue;
            xml.writeStartElement("w:tc");
            if (cell.columnSpan() > 1 || cell.rowSpan() > 1)
            {
                xml.writeStartElement("w:tcPr");
                if (cell.columnSpan() > 1)
                {
                    xml.writeEmptyElement("w:gridSpan");
                    xml.writeAttribute("w:val", QString::number(cell.columnSpan()));
                }
                if (cell.rowSpan() > 1)
                {
                    xml.writeEmptyElement("w:vMerge");
                    xml.writeAttribute("w:val", cell.row() == row ? "restart" : "continue");
                }
                xml.writeEndElement();
            }
            if (cell.row() != row)
            {
                xml.writeEmptyElement("w:p");
                xml.writeEndElement();
                continue;
            }
            for (auto it = cell.begin(); it != cell.end(); ++it)
            {
                if (it.currentFrame() || !writeParagraph(xml, it.currentBlock()))
                    return false;
            }
            xml.writeEndElement();
        }
        xml.writeEndElement();
    }
    xml.writeEndElement();
    return true;
}

QByteArray body(const QString &html)
{
    QTextDocument document;
    document.setHtml(html);
    QByteArray data;
    QXmlStreamWriter xml(&data);
    xml.writeStartDocument();
    xml.writeStartElement("w:document");
    xml.writeNamespace(WordNs, "w");
    xml.writeNamespace(RelNs, "r");
    xml.writeStartElement("w:body");
    int cells       = 0;
    bool afterTable = false;
    for (auto it = document.rootFrame()->begin(); !it.atEnd(); ++it)
    {
        if (auto *frame = it.currentFrame())
        {
            const auto *table = qobject_cast<QTextTable *>(frame);
            if (!table || table->columns() <= 0 || table->columns() > 63 ||
                table->rows() > (10000 - cells) / table->columns() || !writeTable(xml, *table))
                return {};
            cells += table->rows() * table->columns();
            afterTable = true;
            continue;
        }
        const auto block = it.currentBlock();
        if ((!afterTable || !block.text().isEmpty() || block.blockFormat().pageBreakPolicy()) &&
            !writeParagraph(xml, block))
            return {};
        afterTable = false;
    }
    xml.writeStartElement("w:sectPr");
    for (const auto &part : {QStringLiteral("header"), QStringLiteral("footer")})
    {
        xml.writeEmptyElement("w:" + part + "Reference");
        xml.writeAttribute("w:type", "default");
        xml.writeAttribute("r:id", part);
    }
    xml.writeEmptyElement("w:pgSz");
    xml.writeAttribute("w:w", "11906");
    xml.writeAttribute("w:h", "16838");
    xml.writeEndDocument();
    return xml.hasError() ? QByteArray() : data;
}

QString bandText(const QByteArray &data)
{
    QXmlStreamReader xml(data);
    QString text;
    while (!xml.atEnd())
    {
        xml.readNext();
        if (xml.isStartElement() && xml.namespaceUri() == WordNs && xml.name() == QStringLiteral("t"))
            text += xml.readElementText();
    }
    return text;
}

struct TableGrid
{
    int rows    = 0;
    int columns = 0;
    QVector<QRect> cells;
};

QVector<TableGrid> tableGrids(const QByteArray &data)
{
    QXmlStreamReader xml(data);
    QVector<TableGrid> result;
    QVector<int> starts(63, -1);
    TableGrid *grid = nullptr;
    QString merge;
    int column = 0;
    int width  = 1;
    int total  = 0;
    while (!xml.atEnd())
    {
        xml.readNext();
        if (xml.isDTD())
            return {};
        if ((!xml.isStartElement() && !xml.isEndElement()) || xml.namespaceUri() != WordNs)
            continue;
        const auto tag = xml.name();
        if (xml.isStartElement())
        {
            if (tag == QStringLiteral("tbl"))
            {
                if (grid)
                    return {};
                result.append(TableGrid());
                grid = &result.last();
                starts.fill(-1);
            }
            if (!grid)
                continue;
            if (tag == QStringLiteral("tr"))
                column = 0;
            else if (tag == QStringLiteral("tc"))
            {
                width = 1;
                merge.clear();
            }
            else if (tag == QStringLiteral("gridSpan"))
                width = xml.attributes().value(WordNs, "val").toInt();
            else if (tag == QStringLiteral("vMerge"))
            {
                merge = xml.attributes().value(WordNs, "val").toString();
                if (merge.isEmpty())
                    merge = "continue";
                if (merge != "restart" && merge != "continue")
                    return {};
            }
            else if (tag == QStringLiteral("hMerge") || tag == QStringLiteral("gridBefore") ||
                     tag == QStringLiteral("gridAfter"))
                return {};
        }
        else if (grid && tag == QStringLiteral("tc"))
        {
            if (width < 1 || width > 63 - column || (total += width) > 10000)
                return {};
            // A continuation must match the full width of the preceding merged cell.
            if (merge == "continue")
            {
                if (starts[column] < 0)
                    return {};
                auto &origin = grid->cells[starts[column]];
                if (origin.width() != width || origin.bottom() + 1 != grid->rows)
                    return {};
                origin.setBottom(grid->rows);
            }
            else
                starts[column] = merge == "restart" ? grid->cells.size() : -1;
            grid->cells.append(QRect(column, grid->rows, width, merge == "continue" ? 0 : 1));
            column += width;
        }
        else if (grid && tag == QStringLiteral("tr"))
        {
            if (!column || (grid->rows && grid->columns != column))
                return {};
            grid->columns = column;
            ++grid->rows;
        }
        else if (grid && tag == QStringLiteral("tbl"))
        {
            if (!grid->rows)
                return {};
            grid = nullptr;
        }
    }
    return result;
}

bool readBody(const QByteArray &data, QTextDocument &document, bool &partial)
{
    QXmlStreamReader xml(data);
    QTextCursor cursor(&document);
    QTextCharFormat format;
    const auto grids      = tableGrids(data);
    const TableGrid *grid = nullptr;
    QTextTable *table     = nullptr;
    int index             = 0;
    int cell              = 0;
    bool first            = true;
    int depth             = 0;
    while (!xml.atEnd())
    {
        xml.readNext();
        if (xml.isDTD())
            return false;
        if (xml.isEndElement())
        {
            if (table && xml.namespaceUri() == WordNs && xml.name() == QStringLiteral("tbl"))
            {
                if (cell != grid->cells.size())
                    return false;
                for (const auto &area : grid->cells)
                    if (area.height() > 0 && (area.width() > 1 || area.height() > 1))
                        table->mergeCells(area.y(), area.x(), area.height(), area.width());
                cursor.setPosition(table->lastPosition() + 1);
                table = nullptr;
                first = false;
            }
            --depth;
        }
        if (!xml.isStartElement())
            continue;
        if (++depth > 96)
            return false;
        if (xml.namespaceUri() != WordNs)
            continue;
        const QString tag = xml.name().toString();
        const QString val = xml.attributes().value(WordNs, "val").toString();
        const bool on     = val != "0" && val != "false" && val != "none" && val != "off";
        if (tag == "tbl")
        {
            if (index >= grids.size())
            {
                partial = true;
                continue;
            }
            grid = &grids.at(index++);
            QTextTableFormat style;
            style.setCellPadding(3);
            style.setCellSpacing(0);
            style.setBorder(1);
            // Qt 6.8 can drop collapsed table borders after a round trip through HTML.
            style.setBorderCollapse(false);
            style.setBorderStyle(QTextFrameFormat::BorderStyle_Solid);
            table = cursor.insertTable(grid->rows, grid->columns, style);
            cell  = 0;
        }
        else if (table && tag == "tc")
        {
            if (cell >= grid->cells.size())
                return false;
            const auto &area = grid->cells.at(cell++);
            cursor           = table->cellAt(area.y(), area.x()).firstCursorPosition();
            first            = true;
        }
        else if (tag == "p")
        {
            if (!first)
                cursor.insertBlock(QTextBlockFormat());
            first = false;
        }
        else if (tag == "r")
            format = QTextCharFormat();
        else if (tag == "b")
            format.setFontWeight(on ? QFont::Bold : QFont::Normal);
        else if (tag == "i")
            format.setFontItalic(on);
        else if (tag == "u")
            format.setFontUnderline(on);
        else if (tag == "strike")
            format.setFontStrikeOut(on);
        else if (tag == "color" && val.size() == 6 && QColor("#" + val).isValid())
            format.setForeground(QColor("#" + val));
        else if (tag == "sz" && val.toInt() > 0 && val.toInt() <= 400)
            format.setFontPointSize(val.toInt() * 0.5);
        else if (tag == "jc" || tag == "pageBreakBefore")
        {
            auto block = cursor.blockFormat();
            if (tag == "pageBreakBefore")
                block.setPageBreakPolicy(on ? QTextFormat::PageBreak_AlwaysBefore : QTextFormat::PageBreak_Auto);
            else
                block.setAlignment(val == "right"    ? Qt::AlignRight
                                   : val == "center" ? Qt::AlignHCenter
                                   : val == "both"   ? Qt::AlignJustify
                                                     : Qt::AlignLeft);
            cursor.setBlockFormat(block);
        }
        else if (tag == "br" && xml.attributes().value(WordNs, "type") == QStringLiteral("page"))
        {
            auto block = cursor.blockFormat();
            block.setPageBreakPolicy(QTextFormat::PageBreak_AlwaysBefore);
            cursor.insertBlock(block, format);
        }
        else if (tag == "tab" || tag == "br")
            cursor.insertText(tag == "tab" ? QChar('\t') : QChar(QChar::LineSeparator), format);
        else if (tag == "t")
        {
            const auto text = xml.readElementText();
            if (table && cell && !grid->cells.at(cell - 1).height() && !text.isEmpty())
                partial = true;
            cursor.insertText(text, format);
            --depth;
        }
        else if (tag == "tblStyle" || tag == "shd" || tag == "textDirection" || tag == "drawing" || tag == "object" ||
                 tag == "hyperlink" || tag == "numPr" || tag == "pStyle" || tag == "rStyle" || tag == "fldChar" ||
                 tag == "del" || tag == "pict")
            partial = true;
    }
    return !xml.hasError() && !first;
}
}

QVariantMap EDocumentIO::readDocx(const QUrl &url) const
{
    if (!localDocx(url))
        return {};
    QFile file(url.toLocalFile());
    if (!file.open(QIODevice::ReadOnly) || file.size() > 64 * 1024 * 1024)
        return {};
    if (file.peek(4) != QByteArrayLiteral("PK\x03\x04"))
        return {};
    QZipReader zip(&file);
    const auto files = zip.fileInfoList();
    if (files.isEmpty() || files.size() > 2048)
        return {};
    qint64 size = 0;
    for (const auto &entry : files)
    {
        if (entry.isSymLink || entry.size < 0 || entry.size > 32 * 1024 * 1024)
            return {};
        size += entry.size;
    }
    if (size > 64 * 1024 * 1024)
        return {};
    const auto bytes = zip.fileData("word/document.xml");
    if (bytes.isEmpty() || bytes.size() > 4 * 1024 * 1024)
        return {};
    QTextDocument document;
    bool partial = false;
    if (!readBody(bytes, document, partial))
        return {};
    return {{"ok", true},
            {"html", document.toHtml()},
            {"partial", partial},
            {"header", bandText(zip.fileData("word/header1.xml"))},
            {"footer", bandText(zip.fileData("word/footer1.xml"))}};
}

QVariantMap EDocumentIO::writeDocx(const QUrl &url, const QVariantMap &content) const
{
    const auto html = content.value("html").toString();
    if (!localDocx(url) || html.size() > 4194304 ||
        (QFileInfo::exists(url.toLocalFile()) && !content.value("overwrite").toBool()))
        return {};
    const auto bytes = body(html);
    if (bytes.isEmpty() || bytes.size() > 4194304)
        return {};
    QBuffer buffer;
    buffer.open(QIODevice::WriteOnly);
    QZipWriter zip(&buffer);
    zip.addFile("[Content_Types].xml",
                "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">"
                "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>"
                "<Default Extension=\"xml\" ContentType=\"application/xml\"/>"
                "<Override PartName=\"/word/document.xml\" "
                "ContentType=\"application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml\"/>"
                "<Override PartName=\"/word/header1.xml\" "
                "ContentType=\"application/vnd.openxmlformats-officedocument.wordprocessingml.header+xml\"/>"
                "<Override PartName=\"/word/footer1.xml\" "
                "ContentType=\"application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml\"/>"
                "</Types>");
    zip.addFile("_rels/.rels",
                "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
                "<Relationship Id=\"doc\" Target=\"word/document.xml\" "
                "Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\"/>"
                "</Relationships>");
    zip.addFile("word/_rels/document.xml.rels",
                "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
                "<Relationship Id=\"header\" Target=\"header1.xml\" "
                "Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/header\"/>"
                "<Relationship Id=\"footer\" Target=\"footer1.xml\" "
                "Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer\"/>"
                "</Relationships>");
    zip.addFile("word/document.xml", bytes);
    zip.addFile("word/header1.xml", band("w:hdr", content.value("header").toString()));
    zip.addFile("word/footer1.xml", band("w:ftr", content.value("footer").toString()));
    zip.close();
    if (zip.status() != QZipWriter::NoError)
        return {};
    QSaveFile file(url.toLocalFile());
    if (!file.open(QIODevice::WriteOnly) || file.write(buffer.data()) != buffer.size() || !file.commit())
        return {};
    return {{"ok", true}};
}
