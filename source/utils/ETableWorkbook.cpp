#include <QFile>
#include <QHash>
#include <QBuffer>
#include <QSaveFile>
#include <QXmlStreamReader>
#include <QXmlStreamWriter>
#if QT_VERSION >= QT_VERSION_CHECK(6, 7, 0)
#include <QtCore/private/qzipreader_p.h>
#include <QtCore/private/qzipwriter_p.h>
#else
#include <QtGui/private/qzipreader_p.h>
#include <QtGui/private/qzipwriter_p.h>
#endif

#include "ETableIO.h"

namespace
{
QString columnName(int index)
{
    QString result;
    do
    {
        result.prepend(QChar('A' + index % 26));
        index = index / 26 - 1;
    } while (index >= 0);
    return result;
}

int columnIndex(const QString &reference, int row)
{
    int result = 0;
    int length = 0;
    for (const QChar character : reference)
    {
        if (character < 'A' || character > 'Z')
            break;
        ++length;
        result = result * 26 + character.unicode() - 'A' + 1;
        if (result > 16384)
            return -1;
    }
    return reference.mid(length) == QString::number(row) ? result - 1 : -1;
}

QVariantMap failure(const QString &message)
{
    return {{QStringLiteral("ok"), false}, {QStringLiteral("message"), message}};
}
}

QVariantMap ETableIO::writeWorkbook(const QUrl &url, const QVariantList &matrix) const
{
    if (!url.isLocalFile() || url.hasQuery() || url.hasFragment() || matrix.size() > 1048576)
        return failure(QStringLiteral("Specify a local XLSX file within worksheet limits"));
    QByteArray worksheet;
    QXmlStreamWriter xml(&worksheet);
    xml.writeStartDocument();
    xml.writeStartElement("worksheet");
    xml.writeDefaultNamespace("http://schemas.openxmlformats.org/spreadsheetml/2006/main");
    xml.writeStartElement("sheetData");
    for (int rowIndex = 0; rowIndex < matrix.size(); ++rowIndex)
    {
        const QVariantList row = matrix[rowIndex].toList();
        if (row.size() > 16384)
            return failure(QStringLiteral("The worksheet exceeds 16384 columns"));
        xml.writeStartElement("row");
        xml.writeAttribute("r", QString::number(rowIndex + 1));
        for (int index = 0; index < row.size(); ++index)
        {
            const QVariant value = row[index];
            xml.writeStartElement("c");
            xml.writeAttribute("r", columnName(index) + QString::number(rowIndex + 1));
            const int type = value.userType();
            if (type == QMetaType::Bool)
            {
                xml.writeAttribute("t", "b");
                xml.writeTextElement("v", value.toBool() ? "1" : "0");
            }
            else if (type == QMetaType::Int || type == QMetaType::UInt || type == QMetaType::LongLong
                     || type == QMetaType::ULongLong || type == QMetaType::Double || type == QMetaType::Float)
            {
                xml.writeTextElement("v", value.toString());
            }
            else
            {
                xml.writeAttribute("t", "inlineStr");
                xml.writeStartElement("is");
                xml.writeStartElement("t");
                xml.writeAttribute("xml:space", "preserve");
                const QString text = value.toString();
                if (!text.isValidUtf16())
                    return failure(QStringLiteral("Invalid Unicode in worksheet text"));
                xml.writeCharacters(text);
                xml.writeEndElement();
                xml.writeEndElement();
            }
            xml.writeEndElement();
        }
        xml.writeEndElement();
        if (worksheet.size() > 64 * 1024 * 1024)
            return failure(QStringLiteral("The worksheet exceeds 64 MiB"));
    }
    xml.writeEndElement();
    xml.writeEndElement();
    xml.writeEndDocument();
    if (xml.hasError())
        return failure(QStringLiteral("Invalid XML character in worksheet text"));
    // XML parsers normalize literal carriage returns to line feeds.
    worksheet.replace("\r", "&#13;");
    if (worksheet.size() > 64 * 1024 * 1024)
        return failure(QStringLiteral("The worksheet exceeds 64 MiB"));
    QBuffer buffer;
    buffer.open(QIODevice::WriteOnly);
    QZipWriter zip(&buffer);
    zip.addFile(
        "[Content_Types].xml",
        QByteArrayLiteral(
            "<?xml version=\"1.0\"?>"
            "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">"
            "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>"
            "<Default Extension=\"xml\" ContentType=\"application/xml\"/>"
            "<Override PartName=\"/xl/workbook.xml\" "
            "ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\"/>"
            "<Override PartName=\"/xl/worksheets/sheet1.xml\" "
            "ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/>"
            "</Types>"));
    zip.addFile(
        "_rels/.rels",
        QByteArrayLiteral(
            "<?xml version=\"1.0\"?>"
            "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
            "<Relationship Id=\"rId1\" "
            "Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" "
            "Target=\"xl/workbook.xml\"/>"
            "</Relationships>"));
    zip.addFile(
        "xl/workbook.xml",
        QByteArrayLiteral(
            "<?xml version=\"1.0\"?>"
            "<workbook xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\" "
            "xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\">"
            "<sheets>"
            "<sheet name=\"Table\" sheetId=\"1\" r:id=\"rId1\"/>"
            "</sheets>"
            "</workbook>"));
    zip.addFile(
        "xl/_rels/workbook.xml.rels",
        QByteArrayLiteral(
            "<?xml version=\"1.0\"?>"
            "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
            "<Relationship Id=\"rId1\" "
            "Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" "
            "Target=\"worksheets/sheet1.xml\"/>"
            "</Relationships>"));
    zip.addFile("xl/worksheets/sheet1.xml", worksheet);
    zip.close();
    if (zip.status() != QZipWriter::NoError)
        return failure(QStringLiteral("XLSX output failed"));
    QSaveFile file(url.toLocalFile());
    if (!file.open(QIODevice::WriteOnly) || file.write(buffer.data()) != buffer.data().size() || !file.commit())
        return failure(file.errorString());
    return {{QStringLiteral("ok"), true}};
}

QVariantMap ETableIO::readWorkbook(const QUrl &url) const
{
    if (!url.isLocalFile() || url.hasQuery() || url.hasFragment())
        return failure(QStringLiteral("A local XLSX file is required"));
    QFile file(url.toLocalFile());
    if (!file.open(QIODevice::ReadOnly))
        return failure(file.errorString());
    if (file.size() > 64 * 1024 * 1024)
        return failure(QStringLiteral("The input exceeds 64 MiB"));
    if (file.peek(4) != QByteArrayLiteral("PK\x03\x04"))
        return failure(QStringLiteral("Invalid XLSX ZIP signature"));
    QZipReader zip(&file);
    const auto entries = zip.fileInfoList();
    qint64 total = 0;
    if (entries.isEmpty() || entries.size() > 2048)
        return failure(QStringLiteral("Invalid or oversized XLSX archive"));
    for (const auto &entry : entries)
    {
        if (entry.size < 0 || entry.size > 64 * 1024 * 1024 || entry.isSymLink)
            return failure(QStringLiteral("Invalid XLSX archive entry"));
        total += entry.size;
    }
    if (total > 64 * 1024 * 1024)
        return failure(QStringLiteral("The decompressed workbook exceeds 64 MiB"));
    const QString relationNamespace =
        QStringLiteral("http://schemas.openxmlformats.org/officeDocument/2006/relationships");
    QHash<QString, QXmlStreamAttributes> relationships;
    QXmlStreamReader relations(zip.fileData("xl/_rels/workbook.xml.rels"));
    while (!relations.atEnd())
    {
        relations.readNext();
        if (relations.isStartElement() && relations.name() == QStringLiteral("Relationship"))
        {
            const auto attributes = relations.attributes();
            const auto id         = attributes.value("Id").toString();
            if (id.isEmpty() || relationships.contains(id))
                return failure(QStringLiteral("Invalid workbook relationships"));
            relationships.insert(id, attributes);
        }
    }
    if (relations.hasError())
        return failure(relations.errorString());
    QString sheet;
    QXmlStreamReader workbook(zip.fileData("xl/workbook.xml"));
    while (!workbook.atEnd())
    {
        workbook.readNext();
        if (!sheet.isEmpty() || !workbook.isStartElement() || workbook.name() != QStringLiteral("sheet"))
            continue;
        const auto id    = workbook.attributes().value(relationNamespace, QStringLiteral("id")).toString();
        const auto found = relationships.constFind(id);
        if (id.isEmpty() || found == relationships.cend() || found->value("Type").isEmpty())
            return failure(QStringLiteral("Invalid worksheet relationship"));
        if (found->value("Type") != relationNamespace + QStringLiteral("/worksheet"))
            continue;
        sheet = found->value("Target").toString();
        if (sheet.isEmpty() ||
            (found->hasAttribute("TargetMode") && found->value("TargetMode") != QStringLiteral("Internal")))
            return failure(QStringLiteral("No local worksheet found"));
        sheet = sheet.startsWith('/') ? sheet.mid(1) : "xl/" + sheet;
    }
    if (workbook.hasError())
        return failure(workbook.errorString());
    if (sheet.isEmpty() || sheet.contains(".."))
        return failure(QStringLiteral("No local worksheet found"));
    QStringList strings;
    const auto sharedBytes = zip.fileData("xl/sharedStrings.xml");
    QXmlStreamReader shared(sharedBytes);
    QString string;
    while (!shared.atEnd())
    {
        shared.readNext();
        if (shared.isStartElement() && shared.name() == QStringLiteral("si"))
            string.clear();
        else if (shared.isStartElement() && shared.name() == QStringLiteral("t"))
            string += shared.readElementText();
        else if (shared.isEndElement() && shared.name() == QStringLiteral("si"))
            strings.append(string);
    }
    if (!sharedBytes.isEmpty() && shared.hasError())
        return failure(shared.errorString());
    const QByteArray bytes = zip.fileData(sheet);
    if (bytes.isEmpty() || zip.status() != QZipReader::NoError)
        return failure(QStringLiteral("The worksheet is unavailable"));
    QXmlStreamReader xml(bytes);
    QVariantList matrix;
    QVariantList row;
    QString type;
    QString content;
    int column = -1;
    bool worksheet   = false;
    bool sheetData   = false;
    bool inSheetData = false;
    bool inRow       = false;
    while (!xml.atEnd())
    {
        xml.readNext();
        if (xml.tokenType() == QXmlStreamReader::DTD)
            return failure(QStringLiteral("DTD content is unsupported"));
        if (!worksheet && xml.isStartElement())
        {
            if (xml.name() != QStringLiteral("worksheet"))
                return failure(QStringLiteral("The selected part is not a worksheet"));
            worksheet = true;
        }
        else if (xml.isStartElement() && xml.name() == QStringLiteral("sheetData"))
        {
            if (sheetData)
                return failure(QStringLiteral("Duplicate worksheet data"));
            sheetData = inSheetData = true;
        }
        else if (xml.isEndElement() && xml.name() == QStringLiteral("sheetData"))
            inSheetData = false;
        else if (xml.isStartElement() && xml.name() == QStringLiteral("row"))
        {
            const auto reference = xml.attributes().value("r");
            const int index      = reference.isNull() ? matrix.size() + 1 : reference.toInt();
            if (!inSheetData || inRow || index > 1048576 || index <= matrix.size() ||
                (!reference.isNull() && reference != QString::number(index)))
                return failure(QStringLiteral("Invalid worksheet row"));
            row.clear();
            inRow = true;
            while (matrix.size() < index - 1)
                matrix.append(QVariant(QVariantList()));
        }
        else if (xml.isStartElement() && xml.name() == QStringLiteral("c"))
        {
            if (!inRow || column != -1)
                return failure(QStringLiteral("Invalid worksheet cell"));
            column = xml.attributes().hasAttribute("r")
                         ? columnIndex(xml.attributes().value("r").toString(), matrix.size() + 1)
                         : row.size();
            if (column < row.size() || column >= 16384)
                return failure(QStringLiteral("Invalid worksheet column"));
            type = xml.attributes().value("t").toString();
            content.clear();
        }
        else if (xml.isStartElement() && (xml.name() == QStringLiteral("v") || xml.name() == QStringLiteral("t")))
            content += xml.readElementText();
        else if (xml.isEndElement() && xml.name() == QStringLiteral("c"))
        {
            QVariant value = content;
            if (type == "s")
            {
                bool valid = false;
                const int index = content.toInt(&valid);
                if (!valid || index < 0 || index >= strings.size())
                    return failure(QStringLiteral("Invalid shared string index"));
                value = strings[index];
            }
            else if (type == "b" && !content.isEmpty())
            {
                if (content != "0" && content != "1" && content != "true" && content != "false")
                    return failure(QStringLiteral("Invalid boolean cell"));
                value = content == "1" || content == "true";
            }
            else if ((type.isEmpty() || type == "n") && !content.isEmpty())
            {
                bool valid = false;
                const double number = content.toDouble(&valid);
                if (!valid || !qIsFinite(number))
                    return failure(QStringLiteral("Invalid numeric cell"));
                value = number;
            }
            while (row.size() <= column)
                row.append(QVariant());
            row[column] = value;
            column      = -1;
        }
        else if (xml.isEndElement() && xml.name() == QStringLiteral("row"))
        {
            matrix.append(QVariant(row));
            inRow = false;
        }
    }
    if (xml.hasError())
        return failure(xml.errorString());
    if (!sheetData)
        return failure(QStringLiteral("The worksheet is missing its sheet data"));
    return {{QStringLiteral("ok"), true}, {QStringLiteral("matrix"), matrix}};
}
