#pragma once

#include <QAbstractListModel>
#include <QDir>
#include <QQmlEngine>
#include <QUrl>

// Lists the folders and media files inside one folder, like the library grid in the design.
class LibraryModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QString folder READ folder WRITE setFolder NOTIFY folderChanged)
    Q_PROPERTY(QStringList breadcrumbs READ breadcrumbs NOTIFY folderChanged)
    Q_PROPERTY(int count READ rowCount NOTIFY countChanged)
    Q_PROPERTY(bool canGoBack READ canGoBack NOTIFY historyChanged)
    Q_PROPERTY(bool canGoForward READ canGoForward NOTIFY historyChanged)
    Q_PROPERTY(QString filter READ filter WRITE setFilter NOTIFY filterChanged)
    Q_PROPERTY(bool sortAscending READ sortAscending WRITE setSortAscending NOTIFY sortChanged)

public:
    enum Roles { NameRole = Qt::UserRole + 1, PathRole, UrlRole, IsDirRole, SizeRole };

    explicit LibraryModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = {}) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    QString folder() const { return m_folder; }
    void setFolder(const QString &path);
    QStringList breadcrumbs() const;
    bool canGoBack() const { return m_historyPos > 0; }
    bool canGoForward() const { return m_historyPos < m_history.size() - 1; }
    QString filter() const { return m_filter; }
    void setFilter(const QString &f);
    bool sortAscending() const { return m_ascending; }
    void setSortAscending(bool a);

    Q_INVOKABLE void openSection(const QString &section); // Home, Videos, Music, ...
    Q_INVOKABLE void openFolder(const QString &path);
    Q_INVOKABLE void goBack();
    Q_INVOKABLE void goForward();
    Q_INVOKABLE void goToCrumb(int index);
    Q_INVOKABLE QString nextMedia(const QString &currentPath) const;
    Q_INVOKABLE QString previousMedia(const QString &currentPath) const;
    Q_INVOKABLE static bool isMediaFile(const QString &path);

signals:
    void folderChanged();
    void countChanged();
    void historyChanged();
    void filterChanged();
    void sortChanged();

private:
    struct Entry { QString name; QString path; bool isDir; qint64 size; };
    void reload();
    void navigate(const QString &path, bool recordHistory);
    QString mediaAt(const QString &currentPath, int step) const;

    QString m_folder;
    QList<Entry> m_entries;
    QStringList m_history;
    int m_historyPos = -1;
    QString m_filter;
    bool m_ascending = true;
};
