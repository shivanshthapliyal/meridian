# Development Guide

## Requirements

- macOS 26.0 (Tahoe) or later
- Swift 6.2
- Xcode 26+ or Swift toolchain 6.2+

## Build

```bash
git clone https://github.com/shivanshthapliyal/meridian.git
cd meridian
swift build -c release
```

The binary will be at `.build/release/Meridian`.

## Create an app bundle

After building, create a proper macOS app bundle for Finder/Launchpad integration:

```bash
# Create bundle structure
mkdir -p Meridian.app/Contents/MacOS
mkdir -p Meridian.app/Contents/Resources

# Copy binary
cp .build/release/Meridian Meridian.app/Contents/MacOS/Meridian

# Create Info.plist
cat > Meridian.app/Contents/Info.plist << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>Meridian</string>
    <key>CFBundleIdentifier</key>
    <string>com.shivanshthapliyal.meridian</string>
    <key>CFBundleName</key>
    <string>Meridian</string>
    <key>CFBundleVersion</key>
    <string>1.0.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>26.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
</dict>
</plist>
EOF

# Copy app icon
cp assets/AppIcon.icns Meridian.app/Contents/Resources/AppIcon.icns
```

Then either:
- **Double-click** `Meridian.app` to run
- **Move** it to `/Applications` for permanent installation
- **Add to Login Items** via right-click menu or System Settings

## Tech Stack

- **Swift 6.2** with Swift Package Manager
- **SwiftUI** with Liquid Glass effects (macOS 26+)
- **AppKit** for menu bar integration and popover management
- **ServiceManagement** for Launch at Login
- **No dependencies** — pure Apple frameworks, ~600 KB binary

## Project Structure

```
meridian/
  Package.swift
  Sources/Meridian/
    MeridianApp.swift     # Entry point, AppDelegate, menu bar logic
    MeridianView.swift    # All SwiftUI views (popover, clock rows, add sheet)
    ClockStore.swift      # Data model, timezone database, persistence
  assets/
    AppIcon.icns          # App icon
    demo.gif              # Demo animation for README
  LICENSE
  README.md
  DEVELOPMENT.md
```
