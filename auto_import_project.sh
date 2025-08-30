#!/bin/bash

# 自动导入微信小程序项目脚本

echo "🚀 自动导入PDF转EPUB转换器小程序项目..."

# 项目信息
APPID="wx411064218ebcd85e"
ENV_ID="prod-3gfrhzbn539e80f0"
PROJECT_NAME="PDF转EPUB转换器"
PROJECT_PATH="$(pwd)/wechat_cloud_miniprogram"

echo "📋 项目信息:"
echo "AppID: $APPID"
echo "环境ID: $ENV_ID"
echo "项目名称: $PROJECT_NAME"
echo "项目路径: $PROJECT_PATH"

# 检查项目文件夹是否存在
if [ ! -d "$PROJECT_PATH" ]; then
    echo "❌ 错误: 项目文件夹不存在: $PROJECT_PATH"
    exit 1
fi

echo "✅ 项目文件夹存在"

# 检查微信开发者工具是否安装
WECHAT_DEVTOOLS="/Applications/wechatwebdevtools.app"
if [ ! -d "$WECHAT_DEVTOOLS" ]; then
    echo "❌ 微信开发者工具未安装"
    echo "请从以下地址下载安装："
    echo "https://developers.weixin.qq.com/miniprogram/dev/devtools/download.html"
    
    # 尝试自动打开下载页面
    open "https://developers.weixin.qq.com/miniprogram/dev/devtools/download.html"
    exit 1
fi

echo "✅ 微信开发者工具已安装"

# 检查项目配置文件
CONFIG_FILE="$PROJECT_PATH/project.config.json"
if [ ! -f "$CONFIG_FILE" ]; then
    echo "❌ 项目配置文件不存在: $CONFIG_FILE"
    exit 1
fi

echo "✅ 项目配置文件存在"

# 验证配置文件中的AppID
if grep -q "$APPID" "$CONFIG_FILE"; then
    echo "✅ AppID配置正确"
else
    echo "❌ AppID配置不正确，正在修复..."
    sed -i '' "s/\"appid\": \"[^\"]*\"/\"appid\": \"$APPID\"/" "$CONFIG_FILE"
    echo "✅ AppID已更新"
fi

# 验证app.js中的环境ID
APP_JS="$PROJECT_PATH/app.js"
if grep -q "$ENV_ID" "$APP_JS"; then
    echo "✅ 环境ID配置正确"
else
    echo "❌ 环境ID配置不正确，正在修复..."
    sed -i '' "s/env: '[^']*'/env: '$ENV_ID'/" "$APP_JS"
    echo "✅ 环境ID已更新"
fi

# 创建导入配置文件
IMPORT_CONFIG="$PROJECT_PATH/.import_config"
cat > "$IMPORT_CONFIG" << EOF
{
  "appid": "$APPID",
  "projectname": "$PROJECT_NAME",
  "setting": {
    "urlCheck": true,
    "es6": true,
    "enhance": true,
    "postcss": true,
    "minified": true,
    "newFeature": true,
    "coverView": true,
    "nodeModules": false,
    "autoAudits": false,
    "showShadowRootInWxmlPanel": true,
    "scopeDataCheck": false,
    "uglifyFileName": false,
    "checkInvalidKey": true,
    "checkSiteMap": true,
    "uploadWithSourceMap": true,
    "compileHotReLoad": false,
    "useMultiFrameRuntime": true,
    "useApiHook": true,
    "babelSetting": {
      "ignore": [],
      "disablePlugins": [],
      "outputPath": ""
    },
    "useIsolateContext": true,
    "userConfirmedBundleSwitch": false,
    "packNpmManually": false,
    "packNpmRelationList": [],
    "minifyWXSS": true
  },
  "compileType": "miniprogram",
  "libVersion": "2.19.4",
  "cloudfunctionRoot": "cloudfunctions/",
  "condition": {},
  "editorSetting": {
    "tabIndent": "insertSpaces",
    "tabSize": 2
  }
}
EOF

echo "✅ 导入配置文件已创建"

# 启动微信开发者工具并尝试导入项目
echo "🚀 启动微信开发者工具..."

# 使用命令行工具导入项目
CLI_TOOL="$WECHAT_DEVTOOLS/Contents/MacOS/cli"
if [ -f "$CLI_TOOL" ]; then
    echo "📱 使用命令行工具导入项目..."
    
    # 尝试使用CLI导入
    "$CLI_TOOL" -o "$PROJECT_PATH" --login --compile
    
    if [ $? -eq 0 ]; then
        echo "✅ 项目导入成功！"
    else
        echo "⚠️ CLI导入可能失败，手动打开开发者工具..."
        open -a "wechatwebdevtools" "$PROJECT_PATH"
    fi
else
    echo "📱 直接打开微信开发者工具..."
    open -a "wechatwebdevtools" "$PROJECT_PATH"
fi

# 等待一下让工具启动
sleep 3

echo ""
echo "🎉 导入过程已启动！"
echo ""
echo "📋 如果微信开发者工具打开了，请按以下步骤操作："
echo ""
echo "1️⃣ 如果看到登录界面，请用微信扫码登录"
echo "2️⃣ 如果看到项目选择界面："
echo "   - 项目目录已自动填入: $PROJECT_PATH"
echo "   - AppID: $APPID"
echo "   - 项目名称: $PROJECT_NAME"
echo "   - ✅ 勾选'使用云服务'"
echo "   - 点击'导入'"
echo ""
echo "3️⃣ 导入成功后："
echo "   - 点击工具栏的'云开发'按钮"
echo "   - 选择环境: $ENV_ID"
echo "   - 等待环境初始化完成"
echo ""
echo "4️⃣ 部署云函数："
echo "   - 右键 cloudfunctions/convertPDF"
echo "   - 选择'上传并部署：云端安装依赖'"
echo ""
echo "5️⃣ 测试项目："
echo "   - 点击'编译'按钮"
echo "   - 在模拟器中测试功能"
echo ""
echo "🔧 如果遇到问题："
echo "- 确保使用正确的微信账号登录"
echo "- 确认AppID和环境ID正确"
echo "- 重启微信开发者工具"
echo ""
echo "📞 需要帮助时，请提供："
echo "- 具体错误信息"
echo "- 操作步骤截图"
echo "- 我会立即协助解决"
echo ""
echo "🎯 你的项目信息："
echo "AppID: $APPID"
echo "环境ID: $ENV_ID"
echo "项目路径: $PROJECT_PATH"