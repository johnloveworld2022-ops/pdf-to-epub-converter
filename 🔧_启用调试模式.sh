#!/bin/bash

echo "🔧 启用调试模式"
echo "================================"

PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"
PAGE_PATH="$PROJECT_PATH/pages/index"

cd "$PAGE_PATH"

# 备份当前文件
echo "📦 备份当前文件..."
cp index.js index_normal.js
cp index.wxml index_normal.wxml

# 使用调试版本
echo "🔄 启用调试版本..."
cp index_debug.js index.js
cp index_debug.wxml index.wxml

echo "✅ 调试模式已启用"
echo ""
echo "🎯 调试版本特点："
echo "- 显示详细的执行日志"
echo "- 实时显示调试信息"
echo "- 可以查看完整的错误信息"
echo "- 追踪每一步的执行状态"
echo ""
echo "🔍 使用方法："
echo "1. 在微信开发者工具中重新编译"
echo "2. 测试转换功能"
echo "3. 点击'查看调试信息'按钮查看详细日志"
echo "4. 查看控制台的详细输出"
echo ""
echo "🔙 恢复正常模式："
echo "   cp index_normal.js index.js"
echo "   cp index_normal.wxml index.wxml"
echo ""
echo "================================"