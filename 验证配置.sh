#!/bin/bash

echo "🔍 验证小程序配置"
echo "================================"

PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"
EXPECTED_APPID="wx99b2a6108bfadb4c"
EXPECTED_ENV="cloud1-5gfc33bm2cb7e549"

cd "$PROJECT_PATH"

echo "📋 检查配置文件..."

# 检查AppID
CURRENT_APPID=$(grep -o '"appid": "[^"]*"' project.config.json | cut -d'"' -f4)
if [ "$CURRENT_APPID" = "$EXPECTED_APPID" ]; then
    echo "✅ AppID配置正确: $CURRENT_APPID"
else
    echo "❌ AppID配置错误: $CURRENT_APPID (应该是: $EXPECTED_APPID)"
fi

# 检查环境ID
if grep -q "$EXPECTED_ENV" app.js; then
    echo "✅ app.js中环境ID配置正确: $EXPECTED_ENV"
else
    echo "❌ app.js中环境ID配置错误"
fi

if grep -q "$EXPECTED_ENV" project.private.config.json; then
    echo "✅ 私有配置中环境ID正确: $EXPECTED_ENV"
else
    echo "❌ 私有配置中环境ID错误"
fi

# 检查关键文件
echo ""
echo "📁 检查关键文件..."
files=(
    "app.js"
    "app.json"
    "project.config.json"
    "project.private.config.json"
    "pages/index/index.js"
    "pages/index/index.wxml"
    "cloudfunctions/convertPDF/index.js"
    "cloudfunctions/convertPDF/package.json"
)

for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file"
    else
        echo "❌ $file (缺失)"
    fi
done

# 检查云函数代码
echo ""
echo "☁️ 检查云函数..."
if [ -f "cloudfunctions/convertPDF/index.js" ]; then
    if grep -q "wx-server-sdk" "cloudfunctions/convertPDF/index.js"; then
        echo "✅ 云函数代码包含wx-server-sdk"
    else
        echo "❌ 云函数代码缺少wx-server-sdk"
    fi
    
    if grep -q "convertPDFToEPUB" "cloudfunctions/convertPDF/index.js"; then
        echo "✅ 云函数包含转换逻辑"
    else
        echo "❌ 云函数缺少转换逻辑"
    fi
fi

echo ""
echo "🎯 配置总结:"
echo "AppID: $CURRENT_APPID"
echo "环境ID: $EXPECTED_ENV"
echo "项目路径: $PROJECT_PATH"

echo ""
echo "🚀 下一步:"
echo "1. 在微信开发者工具中重新导入项目"
echo "2. 使用AppID: $EXPECTED_APPID"
echo "3. 配置云环境: $EXPECTED_ENV"
echo "4. 部署云函数并测试"

echo ""
echo "================================"