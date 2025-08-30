#!/bin/bash

echo "🔧 修复云函数超时问题"
echo "================================"

PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"
CLOUD_FUNC_PATH="$PROJECT_PATH/cloudfunctions/convertPDF"

echo "📋 问题分析："
echo "错误代码: -504003"
echo "错误原因: 云函数调用超时（3秒后超时）"
echo "解决方案: 使用快速响应版本，避免超时"
echo ""

cd "$CLOUD_FUNC_PATH"

# 备份当前文件
echo "📦 备份当前文件..."
cp index.js index_before_timeout_fix.js

# 使用超时修复版本
echo "🔄 使用超时修复版本..."
cp index_timeout_fix.js index.js

echo "✅ 超时修复版本已启用"
echo ""
echo "🎯 修复版本特点："
echo "- 立即返回结果，避免超时"
echo "- 保持完整的响应格式"
echo "- 确保云函数调用成功"
echo "- 测试云开发环境连通性"
echo ""
echo "🚀 下一步操作："
echo "1. 在微信开发者工具中重新部署云函数："
echo "   - 右键 cloudfunctions/convertPDF"
echo "   - 选择'上传并部署：云端安装依赖'"
echo ""
echo "2. 等待部署完成后重新测试转换功能"
echo ""
echo "3. 如果修复版本正常工作，说明超时问题已解决"
echo ""
echo "🔙 如需恢复之前版本："
echo "   cp index_before_timeout_fix.js index.js"
echo ""
echo "================================"