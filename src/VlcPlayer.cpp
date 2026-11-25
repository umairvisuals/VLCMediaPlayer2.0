#include "VlcPlayer.h"

#include <QQuickWindow>
#include <QSGSimpleTextureNode>
#include <QSGTexture>
#include <vlc/vlc.h>

VlcPlayer::VlcPlayer(QQuickItem *parent)
    : QQuickItem(parent)
{
    setFlag(ItemHasContents, true);

    const char *args[] = { "--no-xlib", "--quiet" };
    m_instance = libvlc_new(2, args);
    if (m_instance) {
        m_player = libvlc_media_player_new(m_instance);
        libvlc_video_set_callbacks(m_player, &VlcPlayer::lockCb, &VlcPlayer::unlockCb,
                                   &VlcPlayer::displayCb, this);
        libvlc_video_set_format_callbacks(m_player, &VlcPlayer::formatCb, &VlcPlayer::cleanupCb);
        libvlc_audio_set_volume(m_player, m_volume);
    }

    m_timer.setInterval(100);
    connect(&m_timer, &QTimer::timeout, this, &VlcPlayer::poll);
    m_timer.start();
}

VlcPlayer::~VlcPlayer()
{
    m_timer.stop();
    release();
}

void VlcPlayer::release()
{
    if (m_player) {
        libvlc_media_player_stop(m_player);
        libvlc_media_player_release(m_player);
        m_player = nullptr;
    }
    if (m_instance) {
        libvlc_release(m_instance);
        m_instance = nullptr;
    }
}

// ---- libvlc video callbacks ---------------------------------------------

unsigned VlcPlayer::formatCb(void **opaque, char *chroma, unsigned *w, unsigned *h,
                             unsigned *pitches, unsigned *lines)
{
    auto *self = static_cast<VlcPlayer *>(*opaque);
    memcpy(chroma, "RV32", 4);
    pitches[0] = *w * 4;
    lines[0] = *h;

    QMutexLocker lock(&self->m_frameMutex);
    self->m_frameW = *w;
    self->m_frameH = *h;
    self->m_buffer.assign(size_t(*w) * *h * 4, 0);
    self->m_frameReady = false;
    return 1;
}

void VlcPlayer::cleanupCb(void *) {}

void *VlcPlayer::lockCb(void *opaque, void **planes)
{
    auto *self = static_cast<VlcPlayer *>(opaque);
    self->m_frameMutex.lock();
    *planes = self->m_buffer.data();
    return nullptr;
}

void VlcPlayer::unlockCb(void *opaque, void *, void *const *)
{
    static_cast<VlcPlayer *>(opaque)->m_frameMutex.unlock();
}

void VlcPlayer::displayCb(void *opaque, void *)
{
    auto *self = static_cast<VlcPlayer *>(opaque);
    self->m_frameReady = true;
    QMetaObject::invokeMethod(self, [self] { self->update(); }, Qt::QueuedConnection);
}

// ---- scene graph --------------------------------------------------------

QSGNode *VlcPlayer::updatePaintNode(QSGNode *old, UpdatePaintNodeData *)
{
    auto *node = static_cast<QSGSimpleTextureNode *>(old);

    QImage frame;
    {
        QMutexLocker lock(&m_frameMutex);
        if (m_frameReady && m_frameW && m_frameH) {
            frame = QImage(m_buffer.data(), int(m_frameW), int(m_frameH), int(m_frameW * 4),
                           QImage::Format_RGB32)
                        .copy();
        }
    }

    if (frame.isNull()) {
        if (!m_active) {
            delete node;
            return nullptr;
        }
        return node; // keep the last frame while paused or buffering
    }

    if (!node) {
        node = new QSGSimpleTextureNode;
        node->setOwnsTexture(true);
        node->setFiltering(QSGTexture::Linear);
    }
    node->setTexture(window()->createTextureFromImage(frame));

    // Fit the video inside the item and keep its aspect ratio.
    const QSizeF area = boundingRect().size();
    QSizeF size(frame.width(), frame.height());
    size.scale(area, Qt::KeepAspectRatio);
    node->setRect(QRectF((area.width() - size.width()) / 2, (area.height() - size.height()) / 2,
                         size.width(), size.height()));
    return node;
}

// ---- state --------------------------------------------------------------

void VlcPlayer::poll()
{
    if (!m_player)
        return;

    const libvlc_state_t state = libvlc_media_player_get_state(m_player);
    const bool playing = state == libvlc_Playing;
    const bool active = state == libvlc_Opening || state == libvlc_Buffering
                        || state == libvlc_Playing || state == libvlc_Paused;
    const bool ended = state == libvlc_Ended;

    if (playing != m_playing) { m_playing = playing; emit playingChanged(); }
    if (active != m_active) { m_active = active; emit activeChanged(); update(); }
    if (ended != m_ended) { m_ended = ended; emit endedChanged(); }

    const qint64 length = qMax<qint64>(0, libvlc_media_player_get_length(m_player));
    if (length != m_length) { m_length = length; emit lengthChanged(); }

    if (active) {
        m_time = qMax<qint64>(0, libvlc_media_player_get_time(m_player));
        m_position = double(libvlc_media_player_get_position(m_player));
        emit positionChanged();
    } else if (ended) {
        m_time = m_length;
        m_position = 1.0;
        emit positionChanged();
    }
}

void VlcPlayer::setSource(const QUrl &url)
{
    if (!m_player || url.isEmpty())
        return;
    m_source = url;

    libvlc_media_t *media = url.isLocalFile()
        ? libvlc_media_new_path(m_instance, url.toLocalFile().toUtf8().constData())
        : libvlc_media_new_location(m_instance, url.toString().toUtf8().constData());
    if (!media)
        return;

    libvlc_media_player_set_media(m_player, media);
    libvlc_media_release(media);

    {
        QMutexLocker lock(&m_frameMutex);
        m_frameReady = false;
    }
    m_position = 0;
    m_time = 0;
    emit sourceChanged();
    emit positionChanged();
    libvlc_media_player_play(m_player);
}

void VlcPlayer::play()
{
    if (!m_player)
        return;
    if (m_ended && !m_source.isEmpty()) {
        const QUrl again = m_source;
        setSource(again);
    } else {
        libvlc_media_player_play(m_player);
    }
}

void VlcPlayer::pause()
{
    if (m_player && m_playing)
        libvlc_media_player_set_pause(m_player, 1);
}

void VlcPlayer::togglePause()
{
    if (!m_player)
        return;
    if (m_playing)
        libvlc_media_player_set_pause(m_player, 1);
    else
        play();
}

void VlcPlayer::stop()
{
    if (!m_player)
        return;
    libvlc_media_player_stop(m_player);
    QMutexLocker lock(&m_frameMutex);
    m_frameReady = false;
}

void VlcPlayer::seek(double position)
{
    if (m_player && m_active)
        libvlc_media_player_set_position(m_player, float(qBound(0.0, position, 1.0)));
}

void VlcPlayer::skip(int milliseconds)
{
    if (m_player && m_active)
        libvlc_media_player_set_time(m_player, qMax<qint64>(0, m_time + milliseconds));
}

void VlcPlayer::setVolume(int v)
{
    v = qBound(0, v, 100);
    if (v == m_volume)
        return;
    m_volume = v;
    if (m_player)
        libvlc_audio_set_volume(m_player, v);
    emit volumeChanged();
}

void VlcPlayer::setMuted(bool m)
{
    if (m == m_muted)
        return;
    m_muted = m;
    if (m_player)
        libvlc_audio_set_mute(m_player, m ? 1 : 0);
    emit mutedChanged();
}

void VlcPlayer::setRate(double rate)
{
    if (m_player)
        libvlc_media_player_set_rate(m_player, float(rate));
}

// ---- tracks -------------------------------------------------------------

static QStringList describe(libvlc_track_description_t *list)
{
    // Entries look like "<id>|<name>", so QML can pass the id back.
    QStringList out;
    for (auto *t = list; t; t = t->p_next)
        out << QStringLiteral("%1|%2").arg(t->i_id).arg(QString::fromUtf8(t->psz_name));
    if (list)
        libvlc_track_description_list_release(list);
    return out;
}

QStringList VlcPlayer::audioTracks() const
{
    return m_player ? describe(libvlc_audio_get_track_description(m_player)) : QStringList();
}

QStringList VlcPlayer::subtitleTracks() const
{
    return m_player ? describe(libvlc_video_get_spu_description(m_player)) : QStringList();
}

void VlcPlayer::setAudioTrack(int id)
{
    if (m_player)
        libvlc_audio_set_track(m_player, id);
}

void VlcPlayer::setSubtitleTrack(int id)
{
    if (m_player)
        libvlc_video_set_spu(m_player, id);
}

bool VlcPlayer::loadSubtitleFile(const QUrl &file)
{
    if (!m_player || !file.isLocalFile())
        return false;
    return libvlc_video_set_subtitle_file(m_player, file.toLocalFile().toUtf8().constData()) != 0;
}
