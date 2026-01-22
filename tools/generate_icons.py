#!/usr/bin/env python3
"""
Generate app icons for different platforms from SVG source.
Requires: pip install cairosvg pillow
"""

import os
import sys
from pathlib import Path

try:
    import cairosvg
    from PIL import Image
except ImportError:
    print("Please install required packages:")
    print("  pip install cairosvg pillow")
    sys.exit(1)

# Icon sizes for different platforms
ANDROID_SIZES = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
}

IOS_SIZES = [16, 32, 64, 128, 256, 512, 1024]

MACOS_SIZES = [16, 32, 64, 128, 256, 512, 1024]

def generate_icon_from_svg(svg_path, output_path, size):
    """Generate PNG icon from SVG at specified size."""
    png_data = cairosvg.svg2png(url=svg_path, output_width=size, output_height=size)
    
    # Save PNG
    with open(output_path, 'wb') as f:
        f.write(png_data)
    
    print(f"Generated: {output_path} ({size}x{size})")

def main():
    project_root = Path(__file__).parent.parent
    svg_path = project_root / 'assets' / 'icon.svg'
    
    if not svg_path.exists():
        print(f"Error: SVG file not found at {svg_path}")
        sys.exit(1)
    
    # Generate Android icons
    print("Generating Android icons...")
    android_res = project_root / 'android' / 'app' / 'src' / 'main' / 'res'
    for folder, size in ANDROID_SIZES.items():
        folder_path = android_res / folder
        folder_path.mkdir(parents=True, exist_ok=True)
        output_path = folder_path / 'ic_launcher.png'
        generate_icon_from_svg(str(svg_path), str(output_path), size)
    
    # Generate iOS icons
    print("\nGenerating iOS icons...")
    ios_assets = project_root / 'ios' / 'Runner' / 'Assets.xcassets' / 'AppIcon.appiconset'
    ios_assets.mkdir(parents=True, exist_ok=True)
    
    for size in IOS_SIZES:
        output_path = ios_assets / f'app_icon_{size}.png'
        generate_icon_from_svg(str(svg_path), str(output_path), size)
    
    # Generate macOS icons
    print("\nGenerating macOS icons...")
    macos_assets = project_root / 'macos' / 'Runner' / 'Assets.xcassets' / 'AppIcon.appiconset'
    macos_assets.mkdir(parents=True, exist_ok=True)
    
    for size in MACOS_SIZES:
        output_path = macos_assets / f'app_icon_{size}.png'
        generate_icon_from_svg(str(svg_path), str(output_path), size)
    
    print("\n✅ All icons generated successfully!")

if __name__ == '__main__':
    main()
