#!/bin/bash

# 微信云开发小程序配置脚本

echo "☁️ 配置微信云开发小程序..."

# 检查参数
if [ $# -lt 2 ]; then
    echo "❌ 使用方法: $0 <AppID> <环境ID>"
    echo "示例: $0 wx1234567890abcdef pdf-converter-xxxxx"
    exit 1
fi

APPID=$1
ENV_ID=$2

echo "📋 配置信息:"
echo "AppID: $APPID"
echo "环境ID: $ENV_ID"

# 验证AppID格式
if [[ ! $APPID =~ ^wx[a-zA-Z0-9]{16}$ ]]; then
    echo "⚠️  警告: AppID格式可能不正确，应该是wx开头的18位字符"
fi

# 更新项目配置
echo "📝 更新项目配置..."

# 更新project.config.json
sed -i '' "s/请在微信公众平台获取AppID后替换/$APPID/g" wechat_cloud_miniprogram/project.config.json

# 更新app.js中的环境ID
sed -i '' "s/your-env-id/$ENV_ID/g" wechat_cloud_miniprogram/app.js

# 更新云函数中的环境配置
if [ -f "wechat_cloud_miniprogram/cloudfunctions/convertPDF/index.js" ]; then
    echo "📦 更新云函数配置..."
    # 云函数会自动使用当前环境，无需特别配置
fi

echo "✅ 配置更新完成！"

# 创建部署检查清单
cat > cloud_deployment_checklist.md << EOF
# 微信云开发部署检查清单

## ✅ 已完成配置

- [x] AppID: $APPID
- [x] 环境ID: $ENV_ID
- [x] 项目配置文件更新完成

## 📋 下一步操作

### 1. 在微信开发者工具中
- [ ] 导入项目: wechat_cloud_miniprogram
- [ ] 填入AppID: $APPID
- [ ] 选择云开发环境: $ENV_ID
- [ ] 等待环境初始化完成

### 2. 部署云函数
- [ ] 右键 cloudfunctions/convertPDF
- [ ] 选择"上传并部署：云端安装依赖"
- [ ] 等待部署完成
- [ ] 在云开发控制台测试云函数

### 3. 测试功能
- [ ] 在开发者工具中编译运行
- [ ] 测试文件上传功能
- [ ] 测试PDF转换功能
- [ ] 测试文件下载功能
- [ ] 真机测试（扫码预览）

### 4. 提交审核
- [ ] 点击"上传"代码
- [ ] 版本号: 1.0.0
- [ ] 在微信公众平台提交审核
- [ ] 填写功能页面信息

## 🔧 云开发控制台地址

访问: https://console.cloud.tencent.com/tcb
- 查看环境: $ENV_ID
- 监控资源使用情况
- 查看云函数日志
- 管理云存储文件

## 📊 免费额度监控

当前免费额度:
- 云函数: 1GB/月
- 数据库: 2GB存储
- 云存储: 5GB存储
- 流量: 1000GB/月

## 🚨 注意事项

1. 确保在微信开发者工具中选择了正确的云环境
2. 云函数部署时选择"云端安装依赖"
3. 测试时注意查看控制台日志
4. 提交审核前确保所有功能正常

## 📞 如需帮助

如果遇到问题，请提供:
- AppID: $APPID
- 环境ID: $ENV_ID
- 具体错误信息
- 操作步骤

祝你部署顺利！🎉
EOF

echo "📋 创建了部署检查清单: cloud_deployment_checklist.md"

# 创建快速测试脚本
cat > test_cloud_functions.sh << EOF
#!/bin/bash

echo "🧪 测试云开发功能..."

echo "📱 在微信开发者工具中测试:"
echo "1. 确保选择了云环境: $ENV_ID"
echo "2. 点击编译"
echo "3. 测试文件上传功能"
echo "4. 查看云开发控制台日志"

echo ""
echo "☁️ 云开发控制台:"
echo "https://console.cloud.tencent.com/tcb"

echo ""
echo "📋 检查项目:"
echo "- AppID: $APPID"
echo "- 环境ID: $ENV_ID"
echo "- 云函数: convertPDF"
EOF

chmod +x test_cloud_functions.sh

echo "✅ 配置完成！"
echo ""
echo "📋 下一步操作:"
echo "1. 在微信开发者工具中导入项目"
echo "2. 部署云函数"
echo "3. 运行测试: ./test_cloud_functions.sh"
echo "4. 查看检查清单: cat cloud_deployment_checklist.md"
echo ""
echo "🎯 关键信息:"
echo "AppID: $APPID"
echo "环境ID: $ENV_ID"
echo "项目目录: wechat_cloud_miniprogram"