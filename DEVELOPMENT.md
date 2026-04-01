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

# Create Info.plist (replace VERSION with current version from VERSION file)
VERSION=$(cat VERSION | tr -d '[:space:]')
cat > Meridian.app/Contents/Info.plist << EOF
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
    <string>${VERSION}</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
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
- **Zero dependencies** — pure Apple frameworks

## Project Structure

```
meridian/
  Package.swift
  VERSION                         # Single source of truth for version
  Sources/
    MeridianCore/                 # Shared library
      AvailableZone.swift         # Timezone model and database (60+ zones)
      InputParser.swift           # Search and time conversion parser
      TimeFormatter.swift         # Time formatting utilities
      ZoneGroup.swift             # Zone grouping model
    Meridian/                     # Main app target
      MeridianApp.swift           # Entry point, AppDelegate, menu bar logic
      MeridianView.swift          # Main popover layout and navigation
      ClockStore.swift            # Data model, persistence, settings
      Views/
        AddZoneSheet.swift        # Timezone picker sheet
        DSTBadge.swift            # Daylight saving time indicator
        GlassAnalogClock.swift    # Miniature analog clock face
        GlassClockRow.swift       # Timezone row with swipe actions
        OnboardingView.swift      # First-launch onboarding flow
        QuickInputBar.swift       # Inline search and time conversion
        QuickTipsOverlay.swift    # Keyboard shortcuts overlay
        ZoneGroupHeader.swift     # Collapsible group headers
  assets/
    AppIcon.icns                  # App icon
    demo.png                      # Screenshot for README
  .github/workflows/
    release.yml                   # CI: build, bundle, DMG, GitHub release
  LICENSE
  README.md
  DEVELOPMENT.md
```
