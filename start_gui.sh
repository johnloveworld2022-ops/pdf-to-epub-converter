#!/bin/bash

# PDF到EPUB转换器 GUI启动脚本

echo "🚀 启动PDF到EPUB转换器..."

# 设置环境变量以消除Tk警告
export TK_SILENCE_DEPRECATION=1

# 检查Python（优先使用系统Python以避免架构问题）
if command -v /usr/bin/python3 &> /dev/null; then
    PYTHON="/usr/bin/python3"
elif command -v python3 &> /dev/null; then
    PYTHON="python3"
else
    echo "❌ 错误: 未找到Python3"
    exit 1
fi

echo "📍 使用Python: $PYTHON"

# 检查依赖
echo "🔍 检查依赖..."
$PYTHON -c "import tkinter; print('✅ tkinter 可用')" 2>/dev/null || {
    echo "❌ tkinter 不可用，请安装"
    exit 1
}

# 启动GUI
echo "🎨 启动图形界面..."
$PYTHON simple_gui.py

echo "👋 转换器已关闭"