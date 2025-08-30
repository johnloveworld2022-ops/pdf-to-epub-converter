#!/bin/bash

# 为John配置微信小程序项目

echo "🚀 为John配置PDF转EPUB转换器微信小程序..."

# 用户信息
USER_NAME="john198044"
USER_EMAIL="johnloveworld2022@gmail.com"
CLOUD_PROVIDER="腾讯云"

echo "👤 用户信息:"
echo "  用户名: $USER_NAME"
echo "  邮箱: $USER_EMAIL"
echo "  云服务商: $CLOUD_PROVIDER"

# 更新项目配置
echo "📝 更新项目配置..."

# 更新project.config.json
cat > wechat_miniprogram/project.config.json << EOF
{
  "description": "PDF转EPUB转换器微信小程序 - by $USER_NAME",
  "packOptions": {
    "ignore": [],
    "include": []
  },
  "setting": {
    "bundle": false,
    "userConfirmedBundleSwitch": false,
    "urlCheck": true,
    "scopeDataCheck": false,
    "coverView": true,
    "es6": true,
    "postcss": true,
    "compileHotReLoad": false,
    "lazyloadPlaceholderEnable": false,
    "preloadBackgroundData": false,
    "minified": true,
    "autoAudits": false,
    "newFeature": false,
    "uglifyFileName": false,
    "uploadWithSourceMap": true,
    "useIsolateContext": true,
    "nodeModules": false,
    "enhance": true,
    "useMultiFrameRuntime": true,
    "useApiHook": true,
    "useApiHostProcess": true,
    "showShadowRootInWxmlPanel": true,
    "packNpmManually": false,
    "enableEngineNative": false,
    "packNpmRelationList": [],
    "minifyWXSS": true,
    "showES6CompileOption": false,
    "minifyWXML": true
  },
  "compileType": "miniprogram",
  "libVersion": "2.19.4",
  "appid": "请在微信公众平台获取AppID后替换",
  "projectname": "PDF转EPUB转换器",
  "condition": {},
  "editorSetting": {
    "tabIndent": "insertSpaces",
    "tabSize": 2
  }
}
EOF

# 创建腾讯云部署配置
echo "☁️ 创建腾讯云部署配置..."
mkdir -p tencent_cloud_deploy

cat > tencent_cloud_deploy/deploy_to_tencent.sh << 'EOF'
#!/bin/bash

# 腾讯云部署脚本

echo "☁️ 部署到腾讯云..."

# 检查腾讯云CLI是否安装
if ! command -v tccli &> /dev/null; then
    echo "📦 安装腾讯云CLI..."
    pip3 install tccli
fi

echo "🔧 配置腾讯云CLI..."
echo "请运行以下命令配置腾讯云CLI:"
echo "tccli configure"
echo "需要提供:"
echo "- SecretId: 在腾讯云控制台获取"
echo "- SecretKey: 在腾讯云控制台获取"
echo "- Region: ap-beijing (或其他区域)"

# 创建CVM实例配置
cat > cvm_config.json << 'EOFCVM'
{
  "InstanceType": "S5.SMALL1",
  "ImageId": "img-eb30mz89",
  "SystemDisk": {
    "DiskType": "CLOUD_PREMIUM",
    "DiskSize": 50
  },
  "InternetAccessible": {
    "InternetChargeType": "TRAFFIC_POSTPAID_BY_HOUR",
    "InternetMaxBandwidthOut": 10,
    "PublicIpAssigned": true
  },
  "InstanceName": "pdf-epub-converter",
  "LoginSettings": {
    "Password": "YourPassword123!"
  },
  "SecurityGroupIds": ["sg-xxxxxxxx"],
  "InstanceCount": 1
}
EOFCVM

echo "✅ 腾讯云配置文件已创建"
echo "📋 下一步:"
echo "1. 在腾讯云控制台创建CVM实例"
echo "2. 配置安全组开放5000端口"
echo "3. 安装Python和依赖"
echo "4. 部署应用程序"
EOF

chmod +x tencent_cloud_deploy/deploy_to_tencent.sh

# 创建域名购买指南
cat > domain_purchase_guide.md << 'EOF'
# 域名购买和配置指南

## 🌐 推荐域名

基于你的项目，推荐以下域名：

### 主域名选择：
- `pdftoepub.com` - 直接明了
- `pdf2epub.net` - 简短易记
- `convertpdf.app` - 功能导向
- `johnconvert.com` - 个人品牌

### 中文域名（可选）：
- `pdf转换.com`
- `电子书转换.net`

## 💰 价格参考（腾讯云）

| 域名后缀 | 首年价格 | 续费价格 |
|---------|---------|---------|
| .com    | ¥55     | ¥69     |
| .net    | ¥69     | ¥89     |
| .app    | ¥89     | ¥199    |
| .cn     | ¥29     | ¥35     |

## 📋 购买步骤

### 1. 访问腾讯云域名注册
https://dnspod.cloud.tencent.com/

### 2. 搜索域名
输入你想要的域名，检查可用性

### 3. 购买域名
- 选择注册年限（建议1-3年）
- 填写域名信息
- 完成支付

### 4. 域名解析配置
```
记录类型: A
主机记录: @
记录值: 你的服务器IP
TTL: 600
```

```
记录类型: A  
主机记录: api
记录值: 你的服务器IP
TTL: 600
```

### 5. SSL证书申请
- 在腾讯云SSL证书管理申请免费证书
- 或使用Let's Encrypt免费证书

## 🎯 推荐方案

**域名**: `pdftoepub.com` (¥55/年)
**子域名**: `api.pdftoepub.com` (API服务)
**SSL**: 腾讯云免费证书

总成本: ¥55/年 + 服务器费用
EOF

echo "✅ 项目配置完成！"
echo ""
echo "📋 接下来需要做的："
echo ""
echo "1️⃣ 获取微信小程序AppID:"
echo "   - 访问 https://mp.weixin.qq.com/"
echo "   - 使用微信扫码登录"
echo "   - 注册小程序账号"
echo "   - 获取AppID"
echo ""
echo "2️⃣ 购买域名:"
echo "   - 查看 domain_purchase_guide.md"
echo "   - 推荐: pdftoepub.com"
echo "   - 在腾讯云购买"
echo ""
echo "3️⃣ 创建腾讯云服务器:"
echo "   - 运行 tencent_cloud_deploy/deploy_to_tencent.sh"
echo "   - 配置CVM实例"
echo "   - 部署后端服务"
echo ""
echo "🎯 完成后请告诉我:"
echo "   - AppID: wxxxxxxxxxxx"
echo "   - 域名: your-domain.com"
echo "   - 服务器IP: xxx.xxx.xxx.xxx"
echo ""
echo "然后我会帮你完成最终配置和提交审核！"