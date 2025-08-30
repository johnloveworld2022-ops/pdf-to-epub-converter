#!/bin/bash

echo "🔄 切换到测试模式（无云开发）"
echo "================================"

PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"

cd "$PROJECT_PATH"

# 备份当前文件
echo "📦 备份当前文件..."
cp app.js app_cloud_backup.js
cp pages/index/index.js pages/index/index_cloud_backup.js
cp pages/index/index.wxml pages/index/index_cloud_backup.wxml

# 切换到测试版本
echo "🔄 切换到测试版本..."
cp app_no_cloud.js app.js
cp pages/index/index_no_cloud.js pages/index/index.js
cp pages/index/index_no_cloud.wxml pages/index/index.wxml

echo "✅ 切换完成！"
echo ""
echo "🎯 现在可以："
echo "1. 在微信开发者工具中重新编译"
echo "2. 测试文件选择功能"
echo "3. 模拟转换过程"
echo ""
echo "📝 注意：这是测试模式，不会进行实际转换"
echo ""
echo "🔙 如需恢复云开发版本，运行："
echo "   ./恢复云开发模式.sh"
echo ""
echo "================================"