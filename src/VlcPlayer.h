#pragma once

#include <QImage>
#include <QMutex>
#include <QQuickItem>
#include <QTimer>
#include <QUrl>
#include <vector>

struct libvlc_instance_t;
struct libvlc_media_player_t;

// A Qt Quick item that plays media through libvlc and draws the video frames.
class VlcPlayer : public QQuickItem
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QUrl source READ source WRITE setSource NOTIFY sourceChanged)
    Q_PROPERTY(bool playing READ playing NOTIFY playingChanged)
    Q_PROPERTY(bool active READ active NOTIFY activeChanged)
    Q_PROPERTY(double position READ position NOTIFY positionChanged)
    Q_PROPERTY(qint64 time READ time NOTIFY positionChanged)
    Q_PROPERTY(qint64 length READ length NOTIFY lengthChanged)
    Q_PROPERTY(int volume READ volume WRITE setVolume NOTIFY volumeChanged)
    Q_PROPERTY(bool muted READ muted WRITE setMuted NOTIFY mutedChanged)
    Q_PROPERTY(bool ended READ ended NOTIFY endedChanged)

public:
    explicit VlcPlayer(QQuickItem *parent = nullptr);
    ~VlcPlayer() override;

    QUrl source() const { return m_source; }
    void setSource(const QUrl &url);
    bool playing() const { return m_playing; }
    bool active() const { return m_active; }
    double position() const { return m_position; }
    qint64 time() const { return m_time; }
    qint64 length() const { return m_length; }
    int volume() const { return m_volume; }
    void setVolume(int v);
    bool muted() const { return m_muted; }
    void setMuted(bool m);
    bool ended() const { return m_ended; }

    Q_INVOKABLE void play();
    Q_INVOKABLE void pause();
    Q_INVOKABLE void togglePause();
    Q_INVOKABLE void stop();
    Q_INVOKABLE void seek(double position);
    Q_INVOKABLE void skip(int milliseconds);
    Q_INVOKABLE QStringList audioTracks() const;
    Q_INVOKABLE QStringList subtitleTracks() const;
    Q_INVOKABLE void setAudioTrack(int id);
    Q_INVOKABLE void setSubtitleTrack(int id);
    Q_INVOKABLE bool loadSubtitleFile(const QUrl &file);
    Q_INVOKABLE void setRate(double rate);

signals:
    void sourceChanged();
    void playingChanged();
    void activeChanged();
    void positionChanged();
    void lengthChanged();
    void volumeChanged();
    void mutedChanged();
    void endedChanged();

protected:
    QSGNode *updatePaintNode(QSGNode *old, UpdatePaintNodeData *) override;

private:
    // libvlc callbacks (run on libvlc threads)
    static unsigned formatCb(void **opaque, char *chroma, unsigned *w, unsigned *h,
                             unsigned *pitches, unsigned *lines);
    static void cleanupCb(void *opaque);
    static void *lockCb(void *opaque, void **planes);
    static void unlockCb(void *opaque, void *picture, void *const *planes);
    static void displayCb(void *opaque, void *picture);

    void poll();
    void release();

    libvlc_instance_t *m_instance = nullptr;
    libvlc_media_player_t *m_player = nullptr;
    QTimer m_timer;

    QMutex m_frameMutex;
    std::vector<uchar> m_buffer;
    unsigned m_frameW = 0, m_frameH = 0;
    bool m_frameReady = false;

    QUrl m_source;
    bool m_playing = false;
    bool m_active = false;
    bool m_ended = false;
    bool m_muted = false;
    double m_position = 0.0;
    qint64 m_time = 0;
    qint64 m_length = 0;
    int m_volume = 80;
};
