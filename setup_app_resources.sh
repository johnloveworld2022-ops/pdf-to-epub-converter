#!/bin/bash

# 设置macOS应用程序资源脚本

echo "🚀 设置PDF到EPUB转换器应用程序资源..."

APP_PROJECT_DIR="PDFtoEPUBConverter"
RESOURCES_DIR="$APP_PROJECT_DIR/PDFtoEPUBConverter"

# 创建必要的目录
mkdir -p "$RESOURCES_DIR/Resources"
mkdir -p "$RESOURCES_DIR/Preview Content"

echo "📁 复制Python转换器脚本..."
# 复制Python转换器到应用资源
cp simple_pdf_to_epub.py "$RESOURCES_DIR/Resources/"

echo "🎨 创建应用图标..."
# 创建应用图标集
mkdir -p "$RESOURCES_DIR/Assets.xcassets/AppIcon.appiconset"

# 创建图标内容配置
cat > "$RESOURCES_DIR/Assets.xcassets/AppIcon.appiconset/Contents.json" << 'EOF'
{
  "images" : [
    {
      "filename" : "icon_16x16.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "16x16"
    },
    {
      "filename" : "icon_16x16@2x.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "16x16"
    },
    {
      "filename" : "icon_32x32.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "32x32"
    },
    {
      "filename" : "icon_32x32@2x.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "32x32"
    },
    {
      "filename" : "icon_128x128.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "128x128"
    },
    {
      "filename" : "icon_128x128@2x.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "128x128"
    },
    {
      "filename" : "icon_256x256.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "256x256"
    },
    {
      "filename" : "icon_256x256@2x.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "256x256"
    },
    {
      "filename" : "icon_512x512.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "512x512"
    },
    {
      "filename" : "icon_512x512@2x.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "512x512"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
EOF

# 创建颜色资源
mkdir -p "$RESOURCES_DIR/Assets.xcassets/AccentColor.colorset"
cat > "$RESOURCES_DIR/Assets.xcassets/AccentColor.colorset/Contents.json" << 'EOF'
{
  "colors" : [
    {
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
EOF

# 创建Assets.xcassets的Contents.json
cat > "$RESOURCES_DIR/Assets.xcassets/Contents.json" << 'EOF'
{
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
EOF

# 创建Preview Assets
cat > "$RESOURCES_DIR/Preview Content/Preview Assets.xcassets/Contents.json" << 'EOF'
{
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
EOF

echo "📦 创建依赖安装脚本..."
# 创建依赖安装脚本
cat > "$RESOURCES_DIR/Resources/install_dependencies.sh" << 'EOF'
#!/bin/bash

# 安装应用程序依赖

echo "安装PDF到EPUB转换器依赖..."

# 检查并安装Python依赖
/usr/bin/python3 -m pip install --user PyMuPDF pytesseract Pillow

# 检查并安装Tesseract OCR
if ! command -v /opt/homebrew/bin/tesseract &> /dev/null; then
    echo "安装Tesseract OCR..."
    if command -v /opt/homebrew/bin/brew &> /dev/null; then
        /opt/homebrew/bin/brew install tesseract tesseract-lang
    else
        echo "请先安装Homebrew，然后运行: brew install tesseract tesseract-lang"
    fi
fi

echo "依赖安装完成！"
EOF

chmod +x "$RESOURCES_DIR/Resources/install_dependencies.sh"

echo "✅ 应用程序资源设置完成！"
echo ""
echo "📋 下一步："
echo "1. 在Xcode中打开 $APP_PROJECT_DIR/PDFtoEPUBConverter.xcodeproj"
echo "2. 设置开发团队和Bundle Identifier"
echo "3. 添加应用图标（可选）"
echo "4. 构建和测试应用"
echo "5. 准备App Store提交"
echo ""
echo "💡 提示："
echo "- 确保在项目设置中添加Python脚本到Bundle Resources"
echo "- 配置代码签名用于分发"
echo "- 测试沙盒环境下的文件访问权限"