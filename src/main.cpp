#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setApplicationName("VLC Media Player");
    app.setOrganizationName("VLCRedesign");

    QQuickStyle::setStyle("Basic");

    QQmlApplicationEngine engine;
    // A file passed on the command line opens straight away.
    engine.setInitialProperties({ { "startupFile", app.arguments().value(1) } });
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.load(QUrl(QStringLiteral("qrc:/VLC/qml/Main.qml")));
    return app.exec();
}
