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
