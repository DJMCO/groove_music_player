#!/bin/bash

# Initialize git repository, commit changes, and create tag v0.5

set -e

echo "🔧 Initializing Git repository..."

# Initialize git if not already initialized
if [ ! -d .git ]; then
    git init
    echo "✅ Git repository initialized"
else
    echo "✅ Git repository already exists"
fi

# Add all files
echo ""
echo "📦 Staging all files..."
git add -A

# Show status
echo ""
echo "📋 Files to be committed:"
git status --short | head -20

# Commit
echo ""
echo "💾 Committing changes..."
git commit -m "feat: Groove Music Player v0.5

主要功能:
- 支持打开本地音乐文件和文件夹
- 支持导入和读取歌词文件(.lrc)和封面图片
- 改进元数据读取，支持获取歌手名称等信息
- 实现播放列表功能
- 实现循环播放和随机播放模式
- 添加音乐播放器图标
- 修复 iOS 和 Android 平台构建问题
- 支持 macOS、iOS、Android 多平台"

echo "✅ Changes committed"

# Create tag
echo ""
echo "🏷️  Creating tag v0.5..."
git tag -a v0.5 -m "Release v0.5: 完整功能版本

主要功能:
- 音乐播放控制
- 文件夹和文件导入
- 歌词和封面支持
- 播放列表管理
- 循环和随机播放
- 多平台支持 (macOS/iOS/Android)"

echo "✅ Tag v0.5 created"

# Show summary
echo ""
echo "📊 Summary:"
echo "  Latest commit:"
git log --oneline -1
echo ""
echo "  Tags:"
git tag -l
echo ""
echo "🎉 Git repository initialized and tagged successfully!"
