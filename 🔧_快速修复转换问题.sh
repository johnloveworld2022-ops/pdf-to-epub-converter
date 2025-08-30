#!/bin/bash

echo "🔧 快速修复转换失败问题"
echo "================================"

PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"
CLOUD_FUNC_PATH="$PROJECT_PATH/cloudfunctions/convertPDF"

echo "📋 修复方案："
echo "使用简化版云函数，移除可能导致问题的依赖"
echo ""

cd "$CLOUD_FUNC_PATH"

# 备份原文件
echo "📦 备份原文件..."
cp index.js index_original.js
cp package.json package_original.json

# 使用简化版本
echo "🔄 使用简化版本..."
cp index_simple.js index.js
cp package_simple.json package.json

echo "✅ 文件已更新"
echo ""
echo "🎯 下一步操作："
echo "1. 在微信开发者工具中重新部署云函数："
echo "   - 右键 cloudfunctions/convertPDF"
echo "   - 选择'上传并部署：云端安装依赖'"
echo ""
echo "2. 等待部署完成后重新测试转换功能"
echo ""
echo "3. 如果简化版本正常工作，说明问题在于PDF处理库"
echo ""
echo "🔙 如需恢复原版本："
echo "   cp index_original.js index.js"
echo "   cp package_original.json package.json"
echo ""
echo "================================"