#!/bin/bash

echo "🚀 安装 PDF 转 EPUB 转换器依赖..."

# 检查 Python
if ! command -v /usr/bin/python3 &> /dev/null; then
    echo "❌ Python3 未安装"
    exit 1
fi

echo "✅ Python3 已安装: $(/usr/bin/python3 --version)"

# 安装 PyMuPDF (推荐)
echo "📦 安装 PyMuPDF..."
/usr/bin/python3 -m pip install --user PyMuPDF

if [ $? -eq 0 ]; then
    echo "✅ PyMuPDF 安装成功"
else
    echo "⚠️ PyMuPDF 安装失败，尝试安装 PyPDF2..."
    /usr/bin/python3 -m pip install --user PyPDF2
    if [ $? -eq 0 ]; then
        echo "✅ PyPDF2 安装成功"
    else
        echo "❌ 依赖安装失败"
        exit 1
    fi
fi

echo ""
echo "🎉 依赖安装完成！"
echo ""
echo "使用方法："
echo "  /usr/bin/python3 simple_pdf_to_epub.py input.pdf"
echo "  /usr/bin/python3 simple_pdf_to_epub.py input.pdf -o output.epub"
echo "  /usr/bin/python3 simple_pdf_to_epub.py input.pdf --verbose"