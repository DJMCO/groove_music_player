#!/bin/bash

# Build script for all platforms (Release)
# Usage: ./build_release.sh

set -e

echo "🚀 Starting release builds for all platforms..."
echo ""

# Clean and get dependencies
echo "📦 Cleaning and getting dependencies..."
flutter clean
flutter pub get

# Build macOS
echo ""
echo "🍎 Building macOS Release..."
flutter build macos --release
if [ $? -eq 0 ]; then
    echo "✅ macOS build successful!"
    echo "   Output: build/macos/Build/Products/Release/groove_music_player.app"
else
    echo "❌ macOS build failed!"
    exit 1
fi

# Build iOS
echo ""
echo "📱 Building iOS Release..."
flutter build ios --release --no-codesign
if [ $? -eq 0 ]; then
    echo "✅ iOS build successful!"
    echo "   Output: build/ios/iphoneos/Runner.app"
else
    echo "❌ iOS build failed!"
    exit 1
fi

# Build Android APK
echo ""
echo "🤖 Building Android APK Release..."
flutter build apk --release
if [ $? -eq 0 ]; then
    echo "✅ Android APK build successful!"
    echo "   Output: build/app/outputs/flutter-apk/app-release.apk"
else
    echo "❌ Android APK build failed!"
    exit 1
fi

# Build Android App Bundle (optional, for Play Store)
echo ""
echo "📦 Building Android App Bundle Release..."
flutter build appbundle --release
if [ $? -eq 0 ]; then
    echo "✅ Android App Bundle build successful!"
    echo "   Output: build/app/outputs/bundle/release/app-release.aab"
else
    echo "⚠️  Android App Bundle build failed (this is optional)"
fi

echo ""
echo "🎉 All builds completed successfully!"
echo ""
echo "Build outputs:"
echo "  macOS: build/macos/Build/Products/Release/groove_music_player.app"
echo "  iOS:   build/ios/iphoneos/Runner.app"
echo "  Android APK: build/app/outputs/flutter-apk/app-release.apk"
echo "  Android AAB: build/app/outputs/bundle/release/app-release.aab"
