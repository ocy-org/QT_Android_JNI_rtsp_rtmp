# Qt RTSP/RTMP 播放器（Qt for Android）

基于 **Qt 6.8 (QML) + Media3/ExoPlayer** 的 Android 视频流播放器。这是一个简单的案例，QT android 通过JNI调用3个JAVA接口，实现调用ExoPlayer显示RTSP/RTMP流媒体的功能。<br>
QML 负责交互界面，播放由 Android 原生 ExoPlayer 全屏渲染，支持 **RTSP** 与 **RTMP** 两种协议拉流。<br>

## 效果图
<img width="1080" height="2280" alt="51152189991b0b646e98ddfa7960d1ae" src="https://github.com/user-attachments/assets/4f4d2dca-fb88-474a-852b-cc436935fb32" /><br>

## RTSP/RTMP流媒体通信结构

PC端-RTSP/RTMP推流应用 -----> mediamtx流媒体服务器工具 <-------> 安卓端 RTSP/RTMP 播放器 <br>
【PC端-RTSP/RTMP推流应用】之前有分享的QT桌面应用，【mediamtx流媒体服务器工具】是一个开源的工具，我分享有博文：<br>
https://blog.csdn.net/liangyuna8787/article/details/169463601?spm=1001.2014.3001.5502 <br>

### PC端-RTSP/RTMP推流应用

<img width="465" height="343" alt="image" src="https://github.com/user-attachments/assets/6be66f9e-a2ce-4bdf-a125-15b8a18873df" /><br>
代码项目地址：https://github.com/ocy-org/FFmpeg-rtsprtmp/tree/main/Rtspclient<br>

### PC端-RTSP/RTMP推流应用

https://gitcode.com/GitHub_Trending/me/mediamtx?utm_source=highlight_word_gitcode&word=mediamtx&isLogin=1&from_link=1c794f7728f55d241373118f34ea9fe0<br>
git上的一个开源项目，支持多种流媒体协议。<br>
<img width="1134" height="178" alt="image" src="https://github.com/user-attachments/assets/a640bf1b-5417-490c-8acb-97091106d71e" /><br>

## 安卓端 RTSP/RTMP 播放器 功能特性

- 🎛️ QML 配置界面：协议下拉框（RTSP/RTMP）、服务器 IP、端口、流路径、URL 实时预览
- 🔄 端口自动跟随协议：RTSP → 8554，RTMP → 1935（手动修改过端口则不覆盖）
- ■ 手动停止 + 返回键自动释放播放器资源

## 🏗️ 项目结构

```
QtRtspPlayer/
├── CMakeLists.txt                  # CMake 构建（含 Android 包名/源目录配置）
├── main.cpp                        # 入口：qmlRegisterType 注册 PlayerController
├── playercontroller.h/.cpp         # C++ 控制器 + JNI 桥（双向）
├── Main.qml                        # QML 界面（协议/IP/端口/路径/播放按钮/状态栏）
└── android/
    ├── AndroidManifest.xml         # 权限、双 Activity 声明、自定义 Application
    ├── build.gradle                # Media3 依赖（1.11.1 全家桶）
    └── src/com/yourcompany/
        ├── QtApplication.java      # 应用入口，注入 ApplicationContext 到 QtBridge
        ├── QtBridge.java           # native 方法声明（状态回调）
        └── PlayerActivity.java     # ExoPlayer 播放 Activity（RTSP/RTMP 分流）
```

## 🔄 核心流程

```
QML(播放) → PlayerController.playStream() [Q_INVOKABLE]
  → QJniObject 调 Java PlayerActivity.startFromQt(activity, url)
  → Intent 启动原生全屏 Activity
  → ExoPlayer 按 URL scheme 选数据源
     ├─ rtsp:// → RtspMediaSource (media3-exoplayer-rtsp)
     └─ rtmp:// → RtmpDataSource (media3-datasource-rtmp)
  → prepare + setPlayWhenReady(true)
  → 播放状态经 QtBridge.playerStatusChanged（JNI 回调）
  → C++ 导出函数 → QueuedConnection 切回主线程
  → statusChanged 信号 → QML 状态栏实时显示
```

停止/返回键 → `releasePlayer()` 释放 ExoPlayer → `finish()` 销毁 Activity。

## 🔌 三个跨语言桥接点（修改时务必保持一致）

| 方向 | 机制 | 强约束 |
| :--- | :--- | :--- |
| QML → C++ | `qmlRegisterType<PlayerController>` | QML 中用 `PlayerController { id: player }` 实例化（**不是** `setContextProperty`），调用方法需 `Q_INVOKABLE` |
| C++ → Java | `QJniObject::callStaticMethod` | 类路径 `com/yourcompany/PlayerActivity`、方法名、JNI 签名 `(Landroid/app/Activity;Ljava/lang/String;)V` 逐字符匹配 |
| Java → C++ | JNI 导出函数 | `Java_com_yourcompany_QtBridge_playerStatusChanged` 名称必须与 Java 包名.类名.方法名完全对应；单例 `s_instance` 必须非空 |

## ⚙️ Android 关键配置

| 配置项 | 位置 | 说明 |
| :--- | :--- | :--- |
| 应用入口 `com.yourcompany.QtApplication` | AndroidManifest.xml | 必须替换默认 Application，否则 QtBridge 上下文注入不生效 |
| 权限 | AndroidManifest.xml | INTERNET / ACCESS_NETWORK_STATE / ACCESS_WIFI_STATE |
| PlayerActivity | AndroidManifest.xml | `exported="false"`、横屏 `screenOrientation="landscape"`、`configChanges` 防旋转重建崩溃 |
| Media3 依赖（版本严格一致 1.11.1） | build.gradle | media3-exoplayer / exoplayer-rtsp / media3-ui / **media3-datasource-rtmp** |
| Maven 镜像 | build.gradle | 阿里云 google / central 仓库，加速依赖下载 |

## 🛠️ 构建运行

**环境要求**

- Qt 6.10（含 Android 套件）
- Android SDK 35 + 配套 NDK
- JDK 17、Gradle AGP 8.10.1

**服务器准备**（任选其一）

| 协议 | 服务端 | 默认端口 |
| :--- | :--- | :--- |
| RTSP | MediaMTX / rtsp-simple-server | 8554 |
| RTMP | SRS / nginx-rtmp / MediaMTX | 1935 |

快速验证服务器侧流：

```bash
ffplay rtsp://<ip>:8554/live
ffplay rtmp://<ip>:1935/live
```

## 📋 使用方法

1. 下拉框选协议（RTSP/RTMP，端口自动切换）
2. 填服务器 IP 和流路径（默认 `192.168.10.51:8554/live`）
3. 点【▶ 播放】→ 跳转原生全屏播放
4. 【■ 停止】或按返回键退出并释放资源

