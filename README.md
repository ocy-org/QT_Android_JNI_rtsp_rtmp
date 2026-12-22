# Qt RTSP/RTMP 播放器（Qt for Android）

基于 **Qt 6.8 (QML) + Media3/ExoPlayer** 的 Android 视频流播放器。
QML 负责交互界面，播放由 Android 原生 ExoPlayer 全屏渲染，支持 **RTSP** 与 **RTMP** 两种协议拉流。

## RTSP/RTMP流媒体通信结构

PC端-RTSP/RTMP推流应用 -----> mediamtx流媒体服务器工具 <-------> 安卓端 RTSP/RTMP 播放器 <br>
【PC端-RTSP/RTMP推流应用】之前有分享的QT桌面应用，【mediamtx流媒体服务器工具】是一个开源的工具，我分享有博文：
https://blog.csdn.net/liangyuna8787/article/details/169463601?spm=1001.2014.3001.5502 <br>

### PC端-RTSP/RTMP推流应用

<img width="465" height="343" alt="image" src="https://github.com/user-attachments/assets/6be66f9e-a2ce-4bdf-a125-15b8a18873df" />
代码项目地址：https://github.com/ocy-org/FFmpeg-rtsprtmp/tree/main/Rtspclient

### PC端-RTSP/RTMP推流应用

https://gitcode.com/GitHub_Trending/me/mediamtx?utm_source=highlight_word_gitcode&word=mediamtx&isLogin=1&from_link=1c794f7728f55d241373118f34ea9fe0
git上的一个开源项目，支持多种流媒体协议。
<img width="1134" height="178" alt="image" src="https://github.com/user-attachments/assets/a640bf1b-5417-490c-8acb-97091106d71e" />

## 功能特性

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

- Qt 6.8+（含 Android 套件）
- Android SDK 35 + 配套 NDK
- JDK 17、Gradle AGP 8.10.1

**步骤**

1. Qt Creator 打开 `CMakeLists.txt`，选择 Android Kit（arm64-v8a / x86_64）
2. 首次构建自动下载 Media3 依赖
3. 部署到真机/模拟器运行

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

## 🐛 调试与排错

```bash
adb logcat -s QtPlayer default qt.main QtNative
```

| 现象 | 原因 | 处理 |
| :--- | :--- | :--- |
| 点播放无反应 | QML 实例化方式与 C++ 注册方式不匹配 | 用 `PlayerController { id: player }`，勿依赖 setContextProperty |
| `No implementation found for ...playerStatusChanged` | C++ 导出函数名与 Java 包名/类名不一致 | 核对 `Java_com_yourcompany_QtBridge_playerStatusChanged` |
| 原生播放页打开即崩 | Manifest 缺 `configChanges`，prepare 时旋转重建 | 补齐 configChanges 配置 |
| 状态回传后 UI 未更新 | 回调未切回 Qt 主线程 | 确认使用 `Qt::QueuedConnection` + `QMetaObject::invokeMethod` |
| RTMP 连接失败 | 服务器未开 1935 端口 / 无推流 | 先用 ffplay 验证服务器侧 |
| `ClassNotFoundException: RtmpDataSource` | 依赖未添加或未 Gradle Sync | 检查 build.gradle 并同步 |

## 🗺️ 后续路线（阶段二）

- 真嵌入 QML：`SurfaceTexture` → 自定义 `QQuickItem` 渲染，视频作为 QML Item（九宫格监控、Qt 控件悬浮于视频之上）
- 断流自动重连
- 多路播放
- 录屏 / 抓帧

## 📄 许可

仅用于内部学习与项目开发。
