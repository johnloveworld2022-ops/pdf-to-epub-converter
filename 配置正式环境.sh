#!/bin/bash

echo "🚀 配置正式小程序环境"
echo "================================"

# 项目信息
NEW_APPID="wx99b2a6108bfadb4c"
NEW_ENV_ID="cloud1-5gfc33bm2cb7e549"
PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"

echo "📋 配置信息:"
echo "AppID: $NEW_APPID"
echo "环境ID: $NEW_ENV_ID"
echo "项目路径: $PROJECT_PATH"
echo ""

cd "$PROJECT_PATH"

# 1. 恢复云开发版本
echo "🔄 恢复云开发版本..."
if [ -f "app_cloud_backup.js" ]; then
    cp app_cloud_backup.js app.js
    cp pages/index/index_cloud_backup.js pages/index/index.js
    cp pages/index/index_cloud_backup.wxml pages/index/index.wxml
    echo "✅ 已恢复云开发版本"
else
    echo "⚠️ 未找到备份，使用当前版本"
fi

# 2. 更新project.config.json中的AppID
echo "📝 更新AppID配置..."
sed -i '' "s/\"appid\": \"[^\"]*\"/\"appid\": \"$NEW_APPID\"/" project.config.json
echo "✅ AppID已更新为: $NEW_APPID"

# 3. 更新app.js中的环境ID
echo "📝 更新环境ID配置..."
sed -i '' "s/env: '[^']*'/env: '$NEW_ENV_ID'/" app.js
sed -i '' "s/cloudEnvId: '[^']*'/cloudEnvId: '$NEW_ENV_ID'/" app.js
echo "✅ 环境ID已更新为: $NEW_ENV_ID"

# 4. 更新project.private.config.json中的环境ID
echo "📝 更新私有配置..."
if [ -f "project.private.config.json" ]; then
    sed -i '' "s/\"cloudbaseEnv\": \"[^\"]*\"/\"cloudbaseEnv\": \"$NEW_ENV_ID\"/" project.private.config.json
    echo "✅ 私有配置已更新"
else
    # 创建私有配置文件
    cat > project.private.config.json << EOF
{
  "description": "项目私有配置文件",
  "projectname": "PDF转EPUB转换器",
  "setting": {
    "compileHotReLoad": true
  },
  "cloudfunctionRoot": "cloudfunctions/",
  "cloudbaseRoot": "cloudbase/",
  "cloudbaseEnv": "$NEW_ENV_ID"
}
EOF
    echo "✅ 私有配置文件已创建"
fi

echo ""
echo "🎉 配置完成！"
echo ""
echo "🎯 下一步操作："
echo "1️⃣ 在微信开发者工具中重新导入项目"
echo "   - 使用新的AppID: $NEW_APPID"
echo "   - 确保勾选'使用云服务'"
echo ""
echo "2️⃣ 配置云开发环境"
echo "   - 点击'云开发'按钮"
echo "   - 选择环境: $NEW_ENV_ID"
echo ""
echo "3️⃣ 部署云函数"
echo "   - 右键 cloudfunctions/convertPDF"
echo "   - 选择'上传并部署：云端安装依赖'"
echo ""
echo "4️⃣ 编译测试"
echo "   - 点击'编译'按钮"
echo "   - 测试PDF上传和转换功能"
echo ""
echo "5️⃣ 提交审核"
echo "   - 点击'上传'按钮"
echo "   - 填写版本信息"
echo "   - 提交审核"
echo ""
echo "================================"