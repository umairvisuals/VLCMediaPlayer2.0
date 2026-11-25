#include "AppSettings.h"

AppSettings::AppSettings(QObject *parent)
    : QObject(parent)
    , m_store(QStringLiteral("VLCRedesign"), QStringLiteral("settings"))
{
    m_accentIndex = m_store.value("accentIndex", 0).toInt();
    m_themeMode = m_store.value("themeMode", "Dark").toString();
    m_confirmDialogs = m_store.value("confirmDialogs", false).toBool();
    m_checkUpdates = m_store.value("checkUpdates", false).toBool();
    m_developerMode = m_store.value("developerMode", false).toBool();
    m_saveLog = m_store.value("saveLog", true).toBool();
    m_logFile = m_store.value("logFile").toString();
    m_logDetails = m_store.value("logDetails", "Errors only").toString();
    m_volume = m_store.value("volume", 80).toInt();
}
