#!/bin/bash

echo "🔨 构建PDF到EPUB转换器..."

# 使用Swift Package Manager构建
swift build -c release

echo "✅ 构建完成！"
echo "📁 可执行文件位置: .build/release/PDFtoEPUBConverter"

# 运行应用程序
echo "🚀 启动应用程序..."
.build/release/PDFtoEPUBConverter
