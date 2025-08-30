#!/bin/bash

echo "🔧 使用简化调试版本"
echo "================================"

PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"
PAGE_PATH="$PROJECT_PATH/pages/index"

cd "$PAGE_PATH"

# 使用简化调试版本
echo "🔄 切换到简化调试版本..."
cp index_simple_debug.js index.js
cp index_simple_debug.wxml index.wxml

echo "✅ 简化调试版本已启用"
echo ""
echo "🎯 简化版本特点："
echo "- 代码更精简，避免大小警告"
echo "- 保留核心调试功能"
echo "- 实时显示关键日志"
echo "- 精确定位问题位置"
echo ""
echo "🔍 修复的问题："
echo "- 启用了组件按需注入"
echo "- 减少了代码包大小"
echo "- 优化了性能配置"
echo ""
echo "🚀 下一步："
echo "1. 在微信开发者工具中重新编译"
echo "2. 检查编译警告是否减少"
echo "3. 测试转换功能"
echo "4. 查看调试日志"
echo ""
echo "================================"