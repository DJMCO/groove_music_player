# Groove Music Player

一个使用 Flutter 开发的音乐播放器应用，支持 macOS、Android 和 iOS 三个平台。界面和功能仿照微软的 Groove 音乐播放器。

## 功能特性

- 🎵 音乐播放控制（播放、暂停、上一首、下一首）
- 📱 多平台支持（macOS、Android、iOS）
- 🎨 现代化的深色主题 UI
- 🔍 搜索功能（搜索歌曲、艺术家、专辑）
- 📊 播放进度显示和控制
- 🎼 音乐列表展示
- 🎧 专辑封面显示（支持占位符）

## 技术栈

- **Flutter**: 跨平台框架
- **just_audio**: 音频播放引擎
- **provider**: 状态管理
- **on_audio_query**: Android 音乐库查询
- **permission_handler**: 权限管理

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── models/
│   └── song.dart            # 歌曲数据模型
├── providers/
│   └── music_provider.dart  # 音乐状态管理
├── services/
│   ├── music_service.dart   # 音乐播放服务
│   └── music_library_service.dart  # 音乐库服务
├── screens/
│   └── home_screen.dart     # 主界面
└── widgets/
    ├── now_playing_bar.dart # 正在播放栏
    └── song_list_item.dart  # 歌曲列表项
```

## 安装和运行

### 前置要求

- Flutter SDK (3.10.4 或更高版本)
- Dart SDK
- 对于 macOS: Xcode
- 对于 Android: Android Studio
- 对于 iOS: Xcode 和 CocoaPods

### 安装依赖

```bash
cd groove_music_player
flutter pub get
```

### 运行应用

**macOS:**
```bash
flutter run -d macos
```

**Android:**
```bash
flutter run -d android
```

**iOS:**
```bash
flutter run -d ios
```

## 平台特定说明

### Android

应用需要以下权限：
- `READ_EXTERNAL_STORAGE`: 读取外部存储中的音乐文件
- `READ_MEDIA_AUDIO`: 读取音频文件（Android 13+）
- `WAKE_LOCK`: 保持设备唤醒以播放音乐
- `FOREGROUND_SERVICE`: 前台服务支持

### iOS

需要在 `Info.plist` 中添加：
- `NSAppleMusicUsageDescription`: 访问音乐库的权限说明

### macOS

需要在 `Info.plist` 中添加：
- `NSAppleMusicUsageDescription`: 访问音乐库的权限说明
- `NSDesktopFolderUsageDescription`: 访问音乐文件的权限说明

应用会自动扫描以下目录：
- `~/Music`
- `~/Downloads`

## 使用说明

1. **首次启动**: 应用会自动请求必要的权限并扫描设备上的音乐文件
2. **播放音乐**: 点击歌曲列表中的任意歌曲开始播放
3. **搜索**: 使用顶部搜索框搜索歌曲、艺术家或专辑
4. **播放控制**: 使用底部播放栏控制播放、暂停、上一首、下一首
5. **进度控制**: 点击进度条可以跳转到指定位置

## 开发计划

- [ ] 播放列表功能
- [ ] 艺术家和专辑视图
- [ ] 随机播放和重复播放模式
- [ ] 歌词显示
- [ ] 均衡器
- [ ] 主题切换（浅色/深色）
- [ ] 音乐文件元数据读取和显示

## 许可证

MIT License

## 贡献

欢迎提交 Issue 和 Pull Request！
