#!/bin/bash

echo "🔄 恢复云开发模式"
echo "================================"

PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"

cd "$PROJECT_PATH"

# 检查备份文件是否存在
if [ ! -f "app_cloud_backup.js" ]; then
    echo "❌ 未找到备份文件，无法恢复"
    exit 1
fi

# 恢复云开发版本
echo "🔄 恢复云开发版本..."
cp app_cloud_backup.js app.js
cp pages/index/index_cloud_backup.js pages/index/index.js
cp pages/index/index_cloud_backup.wxml pages/index/index.wxml

echo "✅ 恢复完成！"
echo ""
echo "🎯 现在需要："
echo "1. 配置云开发环境"
echo "2. 更新环境ID"
echo "3. 部署云函数"
echo ""
echo "📝 注意：需要正确配置云开发才能使用"
echo ""
echo "================================"