#!/bin/bash

echo "🔍 检查PDF转EPUB转换器小程序项目状态..."
echo "=================================================="

# 项目基本信息
PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"
APPID="wx411064218ebcd85e"
ENV_ID="prod-3gfrhzbn539e80f0"

echo "📋 项目信息:"
echo "项目路径: $PROJECT_PATH"
echo "AppID: $APPID"
echo "环境ID: $ENV_ID"
echo ""

# 检查项目文件夹
if [ -d "$PROJECT_PATH" ]; then
    echo "✅ 项目文件夹存在"
else
    echo "❌ 项目文件夹不存在"
    exit 1
fi

# 检查关键文件
echo ""
echo "📁 检查关键文件:"

files=(
    "app.js"
    "app.json"
    "app.wxss"
    "project.config.json"
    "project.private.config.json"
    "pages/index/index.js"
    "pages/index/index.wxml"
    "pages/index/index.wxss"
    "cloudfunctions/convertPDF/index.js"
    "cloudfunctions/convertPDF/package.json"
)

for file in "${files[@]}"; do
    if [ -f "$PROJECT_PATH/$file" ]; then
        echo "✅ $file"
    else
        echo "❌ $file (缺失)"
    fi
done

# 检查微信开发者工具
echo ""
echo "🛠️ 检查微信开发者工具:"
if pgrep -f "wechatwebdevtools" > /dev/null; then
    echo "✅ 微信开发者工具正在运行"
else
    echo "❌ 微信开发者工具未运行"
fi

# 检查配置文件内容
echo ""
echo "⚙️ 检查配置:"
if [ -f "$PROJECT_PATH/project.config.json" ]; then
    CURRENT_APPID=$(grep -o '"appid": "[^"]*"' "$PROJECT_PATH/project.config.json" | cut -d'"' -f4)
    if [ "$CURRENT_APPID" = "$APPID" ]; then
        echo "✅ AppID配置正确: $CURRENT_APPID"
    else
        echo "❌ AppID配置错误: $CURRENT_APPID (应该是: $APPID)"
    fi
fi

if [ -f "$PROJECT_PATH/project.private.config.json" ]; then
    CURRENT_ENV=$(grep -o '"cloudbaseEnv": "[^"]*"' "$PROJECT_PATH/project.private.config.json" | cut -d'"' -f4)
    if [ "$CURRENT_ENV" = "$ENV_ID" ]; then
        echo "✅ 环境ID配置正确: $CURRENT_ENV"
    else
        echo "❌ 环境ID配置错误: $CURRENT_ENV (应该是: $ENV_ID)"
    fi
fi

echo ""
echo "🎯 下一步操作指南:"
echo "1️⃣ 在微信开发者工具中导入项目"
echo "   - 项目目录: $PROJECT_PATH"
echo "   - AppID: $APPID"
echo "   - ✅ 勾选'使用云服务'"
echo ""
echo "2️⃣ 配置云环境: $ENV_ID"
echo "3️⃣ 部署云函数: convertPDF"
echo "4️⃣ 编译并测试"
echo ""
echo "=================================================="