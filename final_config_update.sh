#!/bin/bash

# 最终配置更新脚本

echo "🔧 最终配置更新..."

# 检查参数
if [ $# -lt 2 ]; then
    echo "❌ 使用方法: $0 <AppID> <域名> [服务器IP]"
    echo "示例: $0 wx1234567890abcdef pdftoepub.com 123.456.789.0"
    exit 1
fi

APPID=$1
DOMAIN=$2
SERVER_IP=${3:-""}

echo "📋 配置信息:"
echo "AppID: $APPID"
echo "域名: $DOMAIN"
echo "服务器IP: $SERVER_IP"

# 更新小程序配置
echo "📱 更新小程序配置..."

# 更新project.config.json
sed -i '' "s/请在微信公众平台获取AppID后替换/$APPID/g" wechat_miniprogram/project.config.json

# 更新app.js中的服务器地址
if [ -n "$DOMAIN" ]; then
    SERVER_URL="https://api.$DOMAIN/api"
else
    SERVER_URL="http://$SERVER_IP:5000/api"
fi

sed -i '' "s|https://your-server.com/api|$SERVER_URL|g" wechat_miniprogram/app.js

# 更新config.js
sed -i '' "s|https://your-api-domain.com/api|$SERVER_URL|g" wechat_miniprogram/utils/config.js

echo "✅ 小程序配置更新完成"

# 创建提交检查清单
cat > submission_checklist.md << EOF
# 微信小程序提交检查清单

## ✅ 已完成配置

- [x] AppID: $APPID
- [x] 域名: $DOMAIN
- [x] 服务器地址: $SERVER_URL
- [x] 小程序代码配置完成

## 📋 提交前检查

### 1. 功能测试
- [ ] 文件上传功能正常
- [ ] PDF转换功能正常
- [ ] OCR功能正常（如果需要）
- [ ] 文件下载功能正常
- [ ] 历史记录功能正常

### 2. 微信公众平台配置
- [ ] 服务器域名配置完成
  - request合法域名: https://api.$DOMAIN
  - uploadFile合法域名: https://api.$DOMAIN
  - downloadFile合法域名: https://api.$DOMAIN
- [ ] 业务域名配置（如需要）
- [ ] 小程序基本信息完善

### 3. 代码上传
- [ ] 在微信开发者工具中上传代码
- [ ] 版本号: 1.0.0
- [ ] 版本描述: 初始版本，支持PDF转EPUB转换

### 4. 提交审核
- [ ] 填写功能页面信息
- [ ] 提供测试账号（如需要）
- [ ] 选择合适的服务类目
- [ ] 提交审核

## 🎯 审核要点

### 功能完整性
- 转换功能必须正常工作
- 用户界面友好易用
- 错误处理完善

### 内容合规
- 不涉及敏感内容
- 符合微信小程序规范
- 用户隐私保护

### 性能稳定
- 无崩溃和卡顿
- 响应速度合理
- 内存使用正常

## 📞 联系信息

如有问题，请联系：
- 邮箱: johnloveworld2022@gmail.com
- 微信: john198044

## 🚀 预计审核时间

- 提交审核: 即时
- 微信审核: 1-7个工作日
- 审核通过后即可发布

祝你审核顺利！🎉
EOF

echo "📋 创建了提交检查清单: submission_checklist.md"

# 创建快速测试脚本
cat > test_miniprogram.sh << EOF
#!/bin/bash

echo "🧪 测试微信小程序功能..."

# 测试API服务
echo "测试API服务状态..."
curl -s "$SERVER_URL/status" | jq . || echo "API服务可能有问题"

echo ""
echo "📱 在微信开发者工具中测试:"
echo "1. 打开微信开发者工具"
echo "2. 导入项目: wechat_miniprogram"
echo "3. 填入AppID: $APPID"
echo "4. 点击编译"
echo "5. 测试文件上传和转换功能"

echo ""
echo "🌐 浏览器测试API:"
echo "访问: $SERVER_URL/status"
EOF

chmod +x test_miniprogram.sh

echo "✅ 配置更新完成！"
echo ""
echo "📋 下一步操作:"
echo "1. 运行测试: ./test_miniprogram.sh"
echo "2. 查看检查清单: cat submission_checklist.md"
echo "3. 在微信开发者工具中测试小程序"
echo "4. 配置微信公众平台域名"
echo "5. 提交审核"
echo ""
echo "🎯 关键配置信息:"
echo "AppID: $APPID"
echo "API地址: $SERVER_URL"
echo "域名: $DOMAIN"