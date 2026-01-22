#!/bin/bash

# Fix SDWebImage isHighDynamicRange compatibility issue
METADATA_FILE="Pods/SDWebImage/SDWebImage/Core/UIImage+Metadata.m"

if [ -f "$METADATA_FILE" ]; then
    echo "Fixing SDWebImage compatibility issue..."
    sed -i '' 's/\.isHighDynamicRange/.sd_isHighDynamicRange/g' "$METADATA_FILE"
    echo "✅ Fixed SDWebImage compatibility issue"
else
    echo "⚠️  SDWebImage file not found. Run 'pod install' first."
fi
