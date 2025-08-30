#!/bin/bash

echo "🚀 启动PDF到EPUB转换器..."

# 设置环境变量
export TK_SILENCE_DEPRECATION=1
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

# 检查依赖
echo "🔍 检查依赖..."

if ! command -v /usr/bin/python3 &> /dev/null; then
    echo "❌ Python 3 未找到"
    exit 1
fi

echo "✅ Python 3 可用"

# 检查Python库
/usr/bin/python3 -c "import tkinter" 2>/dev/null || {
    echo "❌ tkinter 不可用"
    exit 1
}

echo "✅ tkinter 可用"

# 启动GUI应用程序
echo "🎨 启动图形界面..."
/usr/bin/python3 simple_gui.py

echo "👋 应用程序已关闭"