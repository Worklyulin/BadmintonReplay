# BadmintonReplay — 开发环境配置指南

## 1. 克隆项目

```bash
git clone git@github.com:Worklyulin/BadmintonReplay.git
cd BadmintonReplay
```

---

## 2. Windows 配置

### 2.1 安装 Flutter SDK

```bash
# 方式一：Git 克隆（推荐）
cd %USERPROFILE%
git clone https://github.com/flutter/flutter.git -b stable --depth 1

# 添加到系统环境变量 PATH
# 变量名: Path
# 追加: %USERPROFILE%\flutter\bin
```

### 2.2 安装 Android Studio

1. 下载安装 Android Studio
2. 首次启动，Setup Wizard 一路 Next（会自动下载 Android SDK）
3. 手动安装缺失的 SDK 组件：
   - **SDK Manager → SDK Platforms**: 勾选 Android 15 (API 35)，点 Apply
   - **SDK Manager → SDK Tools**: 勾选 NDK、Android SDK Command-line Tools、Android Emulator
4. 设置系统环境变量（Windows 搜索"环境变量"）：
   ```
   变量名: ANDROID_HOME
   变量值: C:\Users\<你的用户名>\AppData\Local\Android\Sdk
   ```
   在 `Path` 中追加：
   ```
   %ANDROID_HOME%\platform-tools
   %ANDROID_HOME%\emulator
   ```

### 2.3 开启开发者模式

Windows 设置 → 更新和安全 → 开发者选项 → **开启开发者模式**（Flutter 需要符号链接权限）

### 2.4 创建模拟器（可选，调试用）

在 Android Studio 中：
1. 右侧工具栏 → **Device Manager** → Create device
2. 选 Pixel 6 → 系统镜像选 API 35（Google APIs）→ 下载并创建

命令行方式（如果 Android Studio 已装好 SDK）：
```bash
flutter emulators --create --name Pixel6
flutter emulators --launch Pixel6
```

### 2.5 安装依赖 & 运行

```bash
cd BadmintonReplay
flutter pub get
flutter run          # 连接模拟器或真机后运行
flutter build apk --debug   # 仅编译 APK，不运行
```

---

## 3. macOS 配置

### 3.1 安装 Flutter SDK

```bash
cd ~
git clone https://github.com/flutter/flutter.git -b stable --depth 1

# 添加到 PATH（~/.zshrc 或 ~/.bash_profile）
echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### 3.2 安装 Xcode（iOS 开发必需）

App Store 搜索安装 **Xcode**（约 12GB，需提前留好空间）。

首次启动同意协议并安装额外组件。

```bash
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
sudo xcodebuild -runFirstLaunch
```

### 3.3 安装 Android Studio（Android 开发）

同 Windows 2.2 节。macOS 上环境变量配置在 `~/.zshrc`：
```bash
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
```

### 3.4 安装 CocoaPods（iOS 依赖管理）

```bash
sudo gem install cocoapods
```

### 3.5 安装依赖 & 运行

```bash
cd BadmintonReplay
flutter pub get

# iOS
cd ios && pod install && cd ..
flutter run -d ios

# Android
flutter run -d android

# iOS 模拟器列表
flutter emulators
```

---

## 4. 验证环境

```bash
flutter doctor
```

确认所有检查项都是绿色✓。常见需处理：
- `Android license status unknown` → 运行 `flutter doctor --android-licenses` 一路 y
- `CocoaPods not installed` → `sudo gem install cocoapods`

---

## 5. 项目结构速览

```
BadmintonReplay/
├── lib/
│   ├── main.dart                         # 入口
│   ├── screens/player_screen.dart         # 主播放页
│   ├── widgets/
│   │   ├── video_player_widget.dart       # 视频播放器 + 左右触控区
│   │   └── timeline_widget.dart           # 时间轴 + 发球标记
│   ├── models/serve_marker.dart           # 数据模型
│   ├── services/motion_detector.dart      # 运动检测算法
│   └── database/database_helper.dart      # SQLite 数据库
├── android/                              # Android 原生工程
├── ios/                                  # iOS 原生工程
├── pubspec.yaml                          # Flutter 依赖
└── docs/
    ├── SETUP.md                          # 本文件
    └── design/2026-06-15-...-design.md   # 产品设计文档
```

---

## 6. 开发工作流

```bash
# 启动开发（带热重载）
flutter run

# 热重载：按 r
# 热重启：按 R
# 查看日志：按 L（或看终端输出）

# 代码检查
flutter analyze

# 编译 APK
flutter build apk --debug

# 编译 iOS（仅 macOS）
flutter build ios --debug --no-codesign
```

---

## 7. 已知问题 & 解决方案

### Windows：Gradle 编译失败

如果遇到 `AndroidSdkHandler` 或 NDK 相关错误，删除所有 Gradle 缓存后重试：
```bash
flutter clean
rm -rf ~/.gradle/caches
flutter build apk --debug
```

### Windows：Kotlin 增量编译缓存损坏

在 `android/gradle.properties` 中添加：
```
kotlin.incremental=false
```

### macOS：iOS 模拟器无法启动

```bash
# 重置模拟器
xcrun simctl erase all

# 列出可用模拟器
xcrun simctl list devices
```

### 视频播放：Android 模拟器上视频不显示

模拟器上的视频解码可能有问题，建议用真机测试视频播放功能。

---

## 8. 测试 Demo

App 内置 Demo 模式，点击"加载 Demo"即可用测试视频 + 预置标记点体验完整交互，无需导入视频。

Demo 标记点数据在 `lib/screens/player_screen.dart` 的 `_demoMarkers` 常量中。
