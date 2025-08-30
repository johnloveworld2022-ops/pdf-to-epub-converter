#!/bin/bash

# PDF到EPUB转换器 命令行启动脚本

echo "📚 PDF到EPUB转换器 - 命令行版本"
echo "=================================="

# 检查参数
if [ $# -eq 0 ]; then
    echo "用法: $0 <PDF文件路径> [输出路径] [选项]"
    echo ""
    echo "选项:"
    echo "  --ocr     强制使用OCR处理扫描版PDF"
    echo "  --verbose 显示详细日志"
    echo ""
    echo "示例:"
    echo "  $0 document.pdf"
    echo "  $0 document.pdf output.epub"
    echo "  $0 scanned.pdf --ocr"
    echo "  $0 document.pdf output.epub --verbose"
    exit 1
fi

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
echo "🔄 开始转换..."
echo ""

# 执行转换
$PYTHON simple_pdf_to_epub.py "$@"