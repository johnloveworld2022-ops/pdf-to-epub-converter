#!/bin/bash

echo "🚀 安装 OCR 依赖..."

# 检查 Python
if ! command -v /usr/bin/python3 &> /dev/null; then
    echo "❌ Python3 未安装"
    exit 1
fi

echo "✅ Python3 已安装: $(/usr/bin/python3 --version)"

# 检查 Homebrew
if ! command -v brew &> /dev/null; then
    echo "❌ Homebrew 未安装，正在安装..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

echo "✅ Homebrew 可用"

# 安装 Tesseract OCR 引擎
echo "📦 安装 Tesseract OCR 引擎..."
brew install tesseract

# 安装中文语言包
echo "📦 安装中文语言包..."
brew install tesseract-lang

# 安装 Python 依赖
echo "📦 安装 Python OCR 库..."
/usr/bin/python3 -m pip install --user pytesseract Pillow

# 验证安装
echo "🔍 验证安装..."

# 检查 Tesseract
if command -v tesseract &> /dev/null; then
    echo "✅ Tesseract 安装成功: $(tesseract --version | head -1)"
else
    echo "❌ Tesseract 安装失败"
    exit 1
fi

# 检查 Python 库
/usr/bin/python3 -c "import pytesseract, PIL; print('✅ Python OCR 库安装成功')" 2>/dev/null
if [ $? -ne 0 ]; then
    echo "❌ Python OCR 库安装失败"
    exit 1
fi

# 检查语言支持
echo "📋 可用的 OCR 语言:"
tesseract --list-langs

echo ""
echo "🎉 OCR 依赖安装完成！"
echo ""
echo "使用方法："
echo "  # 自动检测是否需要 OCR"
echo "  /usr/bin/python3 simple_pdf_to_epub.py input.pdf"
echo ""
echo "  # 强制使用 OCR"
echo "  /usr/bin/python3 simple_pdf_to_epub.py input.pdf --ocr"
echo ""
echo "  # 详细模式 + OCR"
echo "  /usr/bin/python3 simple_pdf_to_epub.py input.pdf --ocr --verbose"