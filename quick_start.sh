#!/bin/bash

echo "🚀 PDF to EPUB Converter - 快速启动"
echo "=================================="

# 检查 Python 版本
python3 --version

echo ""
echo "📦 安装依赖包..."
pip3 install -r requirements.txt

echo ""
echo "🎯 选择运行模式："
echo "1. 图形界面模式 (推荐)"
echo "2. 命令行模式"
echo "3. OCR 模式"

read -p "请选择 (1-3): " choice

case $choice in
    1)
        echo "🖥️ 启动图形界面..."
        python3 pdf_to_epub_gui.py
        ;;
    2)
        echo "💻 启动命令行模式..."
        echo "用法: python3 simple_pdf_to_epub.py input.pdf output.epub"
        ;;
    3)
        echo "🔍 启动 OCR 模式..."
        echo "用法: python3 ocr_pdf_to_epub.py input.pdf output.epub"
        ;;
    *)
        echo "❌ 无效选择"
        ;;
esac