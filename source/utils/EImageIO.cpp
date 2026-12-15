#include <QFile>
#include <QTimer>
#include <QPointer>
#include <QFileInfo>
#include <QSaveFile>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QNetworkAccessManager>

#include "EImageIO.h"

EImageIO::EImageIO(QObject *parent) : QObject(parent), network_(new QNetworkAccessManager(this))
{
}

bool EImageIO::busy() const
{
    return busy_;
}

bool EImageIO::complete(const QUrl &destination, const QByteArray &data, QString error)
{
    if (error.isEmpty())
    {
        QSaveFile file(destination.toLocalFile());
        if (!file.open(QIODevice::WriteOnly) || file.write(data) != data.size() || !file.commit())
            error = file.errorString();
    }
    if (busy_)
    {
        busy_ = false;
        QPointer<EImageIO> guard(this);
        emit busyChanged();
        if (!guard)
            return false;
    }
    if (!error.isEmpty())
    {
        emit failed(error);
        return false;
    }
    emit saved(destination);
    return true;
}

bool EImageIO::save(const QUrl &source, const QUrl &destination)
{
    if (busy_ || !source.isValid() || !destination.isLocalFile() || destination.hasQuery()
        || destination.hasFragment() || !QFileInfo(destination.toLocalFile()).isAbsolute())
    {
        emit failed(QStringLiteral("invalid-source-or-destination"));
        return false;
    }
    if (source.isLocalFile() || source.scheme() == QStringLiteral("qrc"))
    {
        QFile file(source.isLocalFile() ? source.toLocalFile() : QLatin1Char(':') + source.path());
        if (!file.open(QIODevice::ReadOnly))
        {
            emit failed(file.errorString());
            return false;
        }
        return complete(destination, file.readAll());
    }
    if (source.scheme() == QStringLiteral("data"))
    {
        const QByteArray encoded = source.toEncoded(QUrl::RemoveFragment);
        const auto comma         = encoded.indexOf(',');
        if (comma >= 0)
        {
            auto payload = QByteArray::fromPercentEncoding(encoded.mid(comma + 1));
            if (!encoded.left(comma).toLower().endsWith(";base64"))
                return complete(destination, payload);
            for (char space : QByteArrayLiteral(" \t\n\f\r"))
                payload.replace(space, "");
            const auto decoded = QByteArray::fromBase64Encoding(payload, QByteArray::AbortOnBase64DecodingErrors);
            if (decoded && payload.size() % 4 != 1)
                return complete(destination, decoded.decoded);
        }
        emit failed(QStringLiteral("invalid-data-url"));
        return false;
    }
    if (source.scheme() != QStringLiteral("http") && source.scheme() != QStringLiteral("https"))
    {
        emit failed(QStringLiteral("unsupported-source-scheme"));
        return false;
    }
    QNetworkRequest request(source);
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);
    auto *reply = network_->get(request);
    auto *timeout = new QTimer(reply);
    timeout->setSingleShot(true);
    timeout->start(30000);
    connect(timeout, &QTimer::timeout, reply, &QNetworkReply::abort);
    connect(reply, &QNetworkReply::downloadProgress, this, &EImageIO::progress);
    connect(reply,
            &QNetworkReply::finished,
            this,
            [this, reply, destination]()
            {
                reply->deleteLater();
                if (reply->error() == QNetworkReply::NoError)
                    complete(destination, reply->readAll());
                else
                    complete(destination, {}, reply->errorString());
            });
    busy_ = true;
    emit busyChanged();
    return true;
}
