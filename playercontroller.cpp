#include "playercontroller.h"
#include <QtCore/qcoreapplication_platform.h>
#include <QJniEnvironment>
#include <QMetaObject>
#include <QDebug>

PlayerController *PlayerController::s_instance = nullptr;

PlayerController::PlayerController(QObject *parent)
    : QObject(parent)
{
    s_instance = this;
}

PlayerController::~PlayerController()
{
    if (s_instance == this)
        s_instance = nullptr;
}

PlayerController *PlayerController::instance()
{
    return s_instance;
}

void PlayerController::playStream(const QString &url)
{
    qDebug() << "playStream:" << url;
    doStartPlayerActivity(url);
}

void PlayerController::stopStream()
{
    QJniObject::callStaticMethod<void>(
        "com/yourcompany/PlayerActivity",
        "releasePlayer",
        "()V");
}

void PlayerController::doStartPlayerActivity(const QString &url)
{
    QJniObject activity = QNativeInterface::QAndroidApplication::context();
    if (!activity.isValid()) {
        qWarning() << "Invalid activity context";
        return;
    }

    // 一次静态调用：Intent 构造全在 Java 侧
    QJniObject::callStaticMethod<void>(
        "com/yourcompany/PlayerActivity",
        "startFromQt",
        "(Landroid/app/Activity;Ljava/lang/String;)V",
        activity.object(),
        QJniObject::fromString(url).object());
}

// ============================================================
// ★ 新增：JNI 回调实现——Java 端 QtBridge.playerStatusChanged 的落地函数
// 函数名必须严格等于 Java_com_yourcompany_QtBridge_playerStatusChanged
// ============================================================
#include <jni.h>

extern "C" JNIEXPORT void JNICALL
Java_com_yourcompany_QtBridge_playerStatusChanged(JNIEnv *env, jobject /*thiz*/, jstring msg)
{
    if (!msg)
        return;

    const char *chars = env->GetStringUTFChars(msg, nullptr);
    const QString status = QString::fromUtf8(chars);
    env->ReleaseStringUTFChars(msg, chars);

    qDebug() << "player status from Java:" << status;

    // 切回 Qt 主线程发信号
    QMetaObject::invokeMethod(PlayerController::instance(),
                              "statusChanged",
                              Qt::QueuedConnection,
                              Q_ARG(QString, status));
}
