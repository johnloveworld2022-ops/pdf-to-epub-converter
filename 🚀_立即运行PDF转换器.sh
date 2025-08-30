#!/bin/bash

echo "🚀 PDF转EPUB转换器 - 立即运行"
echo "================================"

# 检查系统环境
echo "📋 检查系统环境..."
echo "系统: $(uname -s)"
echo "Python版本: $(/usr/bin/python3 --version)"

echo ""
echo "🎯 你有以下运行选项："
echo ""

# 选项1：运行已编译的macOS应用
echo "选项1: 运行macOS原生应用（推荐）"
echo "   特点: 最简单，双击即可运行"
echo "   命令: open SimpleApp.app"
echo ""

# 选项2：运行Python GUI版本
echo "选项2: 运行Python图形界面版本"
echo "   特点: 功能丰富，可自定义"
echo "   需要: 安装Python依赖"
echo ""

# 选项3：命令行版本
echo "选项3: 命令行版本"
echo "   特点: 适合批量处理"
echo "   用法: python3 simple_pdf_to_epub.py input.pdf"
echo ""

echo "🎯 推荐使用选项1 - macOS原生应用"
echo "这是最简单的方式，无需安装任何依赖！"
echo ""

read -p "请选择运行方式 (1/2/3): " choice

case $choice in
    1)
        echo "🚀 启动macOS原生应用..."
        open SimpleApp.app
        echo "✅ 应用已启动！"
        echo "📱 如果应用没有出现，请检查Dock栏或按Cmd+Tab切换"
        ;;
    2)
        echo "🔧 准备Python环境..."
        echo "正在检查依赖..."
        
        # 检查是否需要安装依赖
        /usr/bin/python3 -c "import tkinter" 2>/dev/null
        if [ $? -eq 0 ]; then
            echo "✅ tkinter 可用"
        else
            echo "❌ tkinter 不可用，请安装"
            exit 1
        fi
        
        /usr/bin/python3 -c "import fitz" 2>/dev/null
        if [ $? -eq 0 ]; then
            echo "✅ PyMuPDF 可用"
        else
            echo "⚠️ PyMuPDF 不可用，尝试安装..."
            pip3 install PyMuPDF
        fi
        
        echo "🚀 启动Python GUI版本..."
        /usr/bin/python3 simple_gui.py
        ;;
    3)
        echo "📋 命令行版本使用说明："
        echo "用法: /usr/bin/python3 simple_pdf_to_epub.py <PDF文件路径>"
        echo "示例: /usr/bin/python3 simple_pdf_to_epub.py ~/Desktop/test.pdf"
        echo ""
        echo "请手动运行上述命令"
        ;;
    *)
        echo "❌ 无效选择，请重新运行脚本"
        exit 1
        ;;
esac

echo ""
echo "🎉 运行完成！"
echo "📞 如有问题，请告诉我具体的错误信息"
echo "================================"