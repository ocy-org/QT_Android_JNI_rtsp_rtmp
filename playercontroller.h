#ifndef PLAYERCONTROLLER_H
#define PLAYERCONTROLLER_H

#include <QObject>
#include <QJniObject>

class PlayerController : public QObject
{
    Q_OBJECT
public:
    explicit PlayerController(QObject *parent = nullptr);
    ~PlayerController() override;

    // QML 可调用方法
    Q_INVOKABLE void playStream(const QString &url);
    Q_INVOKABLE void stopStream();

    // 供 JNI 回调使用的单例指针
    static PlayerController *instance();

signals:
    // Java → Qt 的状态回传（QML 里 onStatusChanged 接收）
    void statusChanged(const QString &status);

private:
    void doStartPlayerActivity(const QString &url);

    static PlayerController *s_instance;
};

#endif // PLAYERCONTROLLER_H
