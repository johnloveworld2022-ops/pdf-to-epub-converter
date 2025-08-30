#!/bin/bash

# 微信小程序后端部署脚本

echo "🚀 部署PDF转EPUB转换服务..."

# 检查Python环境
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 未安装"
    exit 1
fi

echo "✅ Python 3 可用"

# 创建虚拟环境
if [ ! -d "venv" ]; then
    echo "📦 创建虚拟环境..."
    python3 -m venv venv
fi

# 激活虚拟环境
source venv/bin/activate

# 安装依赖
echo "📦 安装Python依赖..."
pip install -r requirements.txt

# 检查Tesseract OCR
if ! command -v tesseract &> /dev/null; then
    echo "⚠️  Tesseract OCR 未安装，OCR功能将不可用"
    echo "安装命令: brew install tesseract tesseract-lang"
else
    echo "✅ Tesseract OCR 可用"
fi

# 创建必要目录
mkdir -p uploads outputs logs

# 复制转换器脚本
cp ../simple_pdf_to_epub.py .

echo "✅ 部署完成！"
echo ""
echo "🚀 启动服务:"
echo "  开发模式: python3 app.py"
echo "  生产模式: gunicorn -w 4 -b 0.0.0.0:5000 app:app"
echo ""
echo "🌐 服务地址: http://localhost:5000"
echo "📋 状态检查: http://localhost:5000/api/status"