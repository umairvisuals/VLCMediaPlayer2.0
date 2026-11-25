#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QSettings>

// Settings from the "Global Settings" dialog that are saved between runs.
class AppSettings : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(int accentIndex READ accentIndex WRITE setAccentIndex NOTIFY accentIndexChanged)
    Q_PROPERTY(QString themeMode READ themeMode WRITE setThemeMode NOTIFY themeModeChanged)
    Q_PROPERTY(bool confirmDialogs READ confirmDialogs WRITE setConfirmDialogs NOTIFY confirmDialogsChanged)
    Q_PROPERTY(bool checkUpdates READ checkUpdates WRITE setCheckUpdates NOTIFY checkUpdatesChanged)
    Q_PROPERTY(bool developerMode READ developerMode WRITE setDeveloperMode NOTIFY developerModeChanged)
    Q_PROPERTY(bool saveLog READ saveLog WRITE setSaveLog NOTIFY saveLogChanged)
    Q_PROPERTY(QString logFile READ logFile WRITE setLogFile NOTIFY logFileChanged)
    Q_PROPERTY(QString logDetails READ logDetails WRITE setLogDetails NOTIFY logDetailsChanged)
    Q_PROPERTY(int volume READ volume WRITE setVolume NOTIFY volumeChanged)

public:
    explicit AppSettings(QObject *parent = nullptr);

#define PROP(type, name, Name)                                      \
    type name() const { return m_##name; }                          \
    void set##Name(const type &v) {                                 \
        if (v == m_##name) return;                                  \
        m_##name = v;                                               \
        m_store.setValue(QStringLiteral(#name), v);                 \
        emit name##Changed();                                       \
    }
    PROP(int, accentIndex, AccentIndex)
    PROP(QString, themeMode, ThemeMode)
    PROP(bool, confirmDialogs, ConfirmDialogs)
    PROP(bool, checkUpdates, CheckUpdates)
    PROP(bool, developerMode, DeveloperMode)
    PROP(bool, saveLog, SaveLog)
    PROP(QString, logFile, LogFile)
    PROP(QString, logDetails, LogDetails)
    PROP(int, volume, Volume)
#undef PROP

signals:
    void accentIndexChanged();
    void themeModeChanged();
    void confirmDialogsChanged();
    void checkUpdatesChanged();
    void developerModeChanged();
    void saveLogChanged();
    void logFileChanged();
    void logDetailsChanged();
    void volumeChanged();

private:
    QSettings m_store;
    int m_accentIndex;
    QString m_themeMode;
    bool m_confirmDialogs;
    bool m_checkUpdates;
    bool m_developerMode;
    bool m_saveLog;
    QString m_logFile;
    QString m_logDetails;
    int m_volume;
};
