# 图标生成说明

## 已创建的文件

1. **assets/icon.svg** - SVG 格式的图标源文件（紫色背景，白色音符）
2. **assets/icon.png** - PNG 格式的图标（1024x1024）
3. **tools/generate_icons.py** - Python 脚本用于生成不同尺寸的图标

## 使用 flutter_launcher_icons 生成图标（推荐）

1. 确保已安装依赖：
   ```bash
   flutter pub get
   ```

2. 运行图标生成命令：
   ```bash
   flutter pub run flutter_launcher_icons
   ```

这将自动为 Android、iOS 和 macOS 生成所有需要的图标尺寸。

## 手动生成图标

如果需要手动生成，可以使用提供的 Python 脚本：

1. 安装依赖：
   ```bash
   pip3 install cairosvg pillow
   ```

2. 运行脚本：
   ```bash
   python3 tools/generate_icons.py
   ```

## 图标设计

图标采用紫色渐变背景（#9333EA），带有两个白色音符，符合 Groove Music 播放器的风格。

## 注意事项

- 确保 `assets/icon.png` 文件存在（1024x1024 像素）
- 如果图标没有自动生成，可以手动将 `assets/icon.png` 复制到相应的平台目录
