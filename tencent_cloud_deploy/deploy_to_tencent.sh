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
