#!/bin/bash

# 创建简单的可运行macOS应用程序

echo "🚀 创建简单的PDF到EPUB转换器应用..."

APP_NAME="PDF to EPUB Converter"
APP_DIR="SimpleApp.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

# 清理并创建目录
rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

echo "📝 创建Info.plist..."
cat > "$CONTENTS_DIR/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>PDFConverter</string>
    <key>CFBundleIdentifier</key>
    <string>com.local.PDFtoEPUBConverter</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>PDF to EPUB Converter</string>
    <key>CFBundleDisplayName</key>
    <string>PDF to EPUB Converter</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>10.15</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>CFBundleDocumentTypes</key>
    <array>
        <dict>
            <key>CFBundleTypeExtensions</key>
            <array>
                <string>pdf</string>
            </array>
            <key>CFBundleTypeName</key>
            <string>PDF Document</string>
            <key>CFBundleTypeRole</key>
            <string>Viewer</string>
            <key>LSHandlerRank</key>
            <string>Alternate</string>
        </dict>
    </array>
</dict>
</plist>
EOF

echo "📦 复制转换器脚本..."
cp simple_pdf_to_epub.py "$RESOURCES_DIR/"

echo "🔧 创建启动脚本..."
cat > "$MACOS_DIR/PDFConverter" << 'EOF'
#!/bin/bash

# 获取应用程序路径
APP_PATH="$(dirname "$0")/.."
RESOURCES_PATH="$APP_PATH/Resources"

# 设置环境变量
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

# 检查Python
if ! command -v /usr/bin/python3 &> /dev/null; then
    osascript -e 'display alert "Python Required" message "Python 3 is required to run this application." buttons {"OK"} default button "OK"'
    exit 1
fi

# 启动GUI
cd "$RESOURCES_PATH"
export TK_SILENCE_DEPRECATION=1
/usr/bin/python3 simple_gui.py
EOF

chmod +x "$MACOS_DIR/PDFConverter"

echo "📱 复制GUI脚本..."
cp simple_gui.py "$RESOURCES_DIR/"

echo "✅ 简单应用程序创建完成！"
echo "📁 应用程序位置: $APP_DIR"
echo ""
echo "🚀 测试应用程序:"
echo "open '$APP_DIR'"