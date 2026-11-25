#include "LibraryModel.h"

#include <QCollator>
#include <QFileInfo>
#include <QStandardPaths>
#include <algorithm>

static const QStringList kMediaSuffixes = {
    "mp4", "mkv", "avi", "mov", "webm", "flv", "wmv", "m4v", "mpg", "mpeg", "ts", "3gp", "ogv",
    "mp3", "flac", "wav", "ogg", "opus", "m4a", "aac", "wma", "aiff"
};

LibraryModel::LibraryModel(QObject *parent)
    : QAbstractListModel(parent)
{
    openSection(QStringLiteral("Videos"));
}

bool LibraryModel::isMediaFile(const QString &path)
{
    return kMediaSuffixes.contains(QFileInfo(path).suffix().toLower());
}

int LibraryModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : int(m_entries.size());
}

QVariant LibraryModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= m_entries.size())
        return {};
    const Entry &e = m_entries.at(index.row());
    switch (role) {
    case NameRole: return e.name;
    case PathRole: return e.path;
    case UrlRole: return QUrl::fromLocalFile(e.path);
    case IsDirRole: return e.isDir;
    case SizeRole: return e.size;
    }
    return {};
}

QHash<int, QByteArray> LibraryModel::roleNames() const
{
    return { { NameRole, "name" }, { PathRole, "path" }, { UrlRole, "url" },
             { IsDirRole, "isDir" }, { SizeRole, "size" } };
}

void LibraryModel::setFolder(const QString &path)
{
    navigate(path, true);
}

void LibraryModel::navigate(const QString &path, bool recordHistory)
{
    const QString clean = QDir::cleanPath(path);
    if (clean.isEmpty() || !QDir(clean).exists())
        return;

    if (recordHistory && clean != m_folder) {
        m_history = m_history.mid(0, m_historyPos + 1);
        m_history << clean;
        m_historyPos = int(m_history.size()) - 1;
        emit historyChanged();
    }
    m_folder = clean;
    reload();
    emit folderChanged();
}

void LibraryModel::reload()
{
    QDir dir(m_folder);
    QFileInfoList infos = dir.entryInfoList(QDir::Dirs | QDir::Files | QDir::NoDotAndDotDot);

    QList<Entry> list;
    for (const QFileInfo &fi : infos) {
        if (fi.fileName().startsWith('.'))
            continue;
        if (!fi.isDir() && !isMediaFile(fi.filePath()))
            continue;
        if (!m_filter.isEmpty() && !fi.fileName().contains(m_filter, Qt::CaseInsensitive))
            continue;
        list.append({ fi.fileName(), fi.filePath(), fi.isDir(), fi.size() });
    }

    QCollator collator;
    collator.setNumericMode(true);
    collator.setCaseSensitivity(Qt::CaseInsensitive);
    const bool asc = m_ascending;
    std::sort(list.begin(), list.end(), [&](const Entry &a, const Entry &b) {
        if (a.isDir != b.isDir)
            return a.isDir; // folders first
        const int c = collator.compare(a.name, b.name);
        return asc ? c < 0 : c > 0;
    });

    beginResetModel();
    m_entries = list;
    endResetModel();
    emit countChanged();
}

QStringList LibraryModel::breadcrumbs() const
{
    QStringList parts = m_folder.split('/', Qt::SkipEmptyParts);
    // Keep the trail short, like "Videos > Shows > The Wand > S01" in the design.
    if (parts.size() > 4)
        parts = parts.mid(parts.size() - 4);
    return parts;
}

void LibraryModel::goToCrumb(int index)
{
    const QStringList all = m_folder.split('/', Qt::SkipEmptyParts);
    const int offset = int(all.size()) - int(breadcrumbs().size());
    const int upTo = offset + index;
    QString path = m_folder.startsWith('/') ? QStringLiteral("/") : QString();
    path += all.mid(0, upTo + 1).join('/');
    navigate(path, true);
}

void LibraryModel::setFilter(const QString &f)
{
    if (f == m_filter)
        return;
    m_filter = f;
    reload();
    emit filterChanged();
}

void LibraryModel::setSortAscending(bool a)
{
    if (a == m_ascending)
        return;
    m_ascending = a;
    reload();
    emit sortChanged();
}

void LibraryModel::openSection(const QString &section)
{
    QStandardPaths::StandardLocation loc = QStandardPaths::HomeLocation;
    if (section == QLatin1String("Videos")) loc = QStandardPaths::MoviesLocation;
    else if (section == QLatin1String("Music")) loc = QStandardPaths::MusicLocation;
    else if (section == QLatin1String("Recent")) loc = QStandardPaths::DownloadLocation;
    openFolder(QStandardPaths::writableLocation(loc));
}

void LibraryModel::openFolder(const QString &path)
{
    navigate(path, true);
}

void LibraryModel::goBack()
{
    if (!canGoBack())
        return;
    --m_historyPos;
    emit historyChanged();
    navigate(m_history.at(m_historyPos), false);
}

void LibraryModel::goForward()
{
    if (!canGoForward())
        return;
    ++m_historyPos;
    emit historyChanged();
    navigate(m_history.at(m_historyPos), false);
}

QString LibraryModel::mediaAt(const QString &currentPath, int step) const
{
    QList<QString> files;
    for (const Entry &e : m_entries)
        if (!e.isDir)
            files << e.path;
    if (files.isEmpty())
        return {};
    const int i = int(files.indexOf(currentPath));
    if (i < 0)
        return files.first();
    const int next = i + step;
    return (next >= 0 && next < files.size()) ? files.at(next) : QString();
}

QString LibraryModel::nextMedia(const QString &currentPath) const { return mediaAt(currentPath, 1); }
QString LibraryModel::previousMedia(const QString &currentPath) const { return mediaAt(currentPath, -1); }
