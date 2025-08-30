#!/bin/bash

echo "🚀 自动部署PDF转EPUB转换器小程序"
echo "=================================================="

# 项目配置
APPID="wx99b2a6108bfadb4c"
ENV_ID="cloud1-5gfc33bm2cb7e549"
PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"
WECHAT_DEVTOOLS="/Applications/wechatwebdevtools.app"

echo "📋 部署信息:"
echo "AppID: $APPID"
echo "环境ID: $ENV_ID"
echo "项目路径: $PROJECT_PATH"
echo ""

# 检查微信开发者工具
if [ ! -d "$WECHAT_DEVTOOLS" ]; then
    echo "❌ 微信开发者工具未安装"
    exit 1
fi

echo "✅ 微信开发者工具已安装"

# 检查项目目录
if [ ! -d "$PROJECT_PATH" ]; then
    echo "❌ 项目目录不存在: $PROJECT_PATH"
    exit 1
fi

echo "✅ 项目目录存在"

cd "$PROJECT_PATH"

# 第1步：启动微信开发者工具并导入项目
echo ""
echo "🔄 第1步：启动微信开发者工具..."

# 关闭可能已经运行的微信开发者工具
pkill -f "wechatwebdevtools" 2>/dev/null || true
sleep 2

# 启动微信开发者工具
echo "📱 启动微信开发者工具..."
open -a "wechatwebdevtools" "$PROJECT_PATH"

echo "⏳ 等待工具启动..."
sleep 5

# 等待用户确认导入
echo ""
echo "🎯 请在微信开发者工具中完成以下操作："
echo "1️⃣ 确认项目信息："
echo "   - 项目目录: $PROJECT_PATH"
echo "   - AppID: $APPID"
echo "   - 项目名称: PDF转EPUB转换器"
echo "   - ✅ 勾选'使用云服务'"
echo "2️⃣ 点击'导入'按钮"
echo ""
read -p "项目导入完成后，按回车键继续..."

# 第2步：等待云开发配置
echo ""
echo "🔄 第2步：配置云开发环境..."
echo "🎯 请在微信开发者工具中完成以下操作："
echo "1️⃣ 点击工具栏的'云开发'按钮（☁️图标）"
echo "2️⃣ 选择环境: $ENV_ID"
echo "3️⃣ 等待环境初始化完成"
echo ""
read -p "云开发环境配置完成后，按回车键继续..."

# 第3步：部署云函数
echo ""
echo "🔄 第3步：部署云函数..."
echo "🎯 请在微信开发者工具中完成以下操作："
echo "1️⃣ 在左侧文件树找到 'cloudfunctions/convertPDF'"
echo "2️⃣ 右键点击 'convertPDF' 文件夹"
echo "3️⃣ 选择'上传并部署：云端安装依赖'"
echo "4️⃣ 等待部署完成（约2-3分钟）"
echo "5️⃣ 看到'部署成功'提示"
echo ""
read -p "云函数部署完成后，按回车键继续..."

# 第4步：编译和测试
echo ""
echo "🔄 第4步：编译和测试..."
echo "🎯 请在微信开发者工具中完成以下操作："
echo "1️⃣ 点击'编译'按钮"
echo "2️⃣ 在模拟器中测试功能："
echo "   - 点击'选择PDF文件'"
echo "   - 选择一个PDF文件"
echo "   - 点击'开始转换'"
echo "   - 验证转换过程正常"
echo "   - 确认能下载EPUB文件"
echo ""
read -p "功能测试完成后，按回车键继续..."

# 第5步：上传代码
echo ""
echo "🔄 第5步：上传代码..."
echo "🎯 请在微信开发者工具中完成以下操作："
echo "1️⃣ 点击工具栏的'上传'按钮"
echo "2️⃣ 填写版本信息："
echo "   - 版本号: 1.0.0"
echo "   - 项目备注: PDF转EPUB转换器首个版本"
echo "3️⃣ 点击'上传'"
echo "4️⃣ 等待上传完成"
echo ""
read -p "代码上传完成后，按回车键继续..."

# 第6步：提交审核指导
echo ""
echo "🔄 第6步：提交审核..."
echo "🎯 请按以下步骤提交审核："
echo ""
echo "1️⃣ 打开微信公众平台："
echo "   https://mp.weixin.qq.com/"
echo ""
echo "2️⃣ 登录你的小程序账号"
echo ""
echo "3️⃣ 进入'版本管理' → '开发版本'"
echo ""
echo "4️⃣ 找到刚上传的版本，点击'提交审核'"
echo ""
echo "5️⃣ 填写审核信息："
echo "   - 功能页面: pages/index/index"
echo "   - 功能描述: PDF文件转换为EPUB电子书格式的工具"
echo "   - 服务类别: 工具 > 效率"
echo ""
echo "6️⃣ 提交审核并等待结果"
echo ""

# 自动打开微信公众平台
echo "🌐 正在打开微信公众平台..."
open "https://mp.weixin.qq.com/"

echo ""
echo "🎉 部署流程完成！"
echo ""
echo "📊 部署总结："
echo "✅ 项目已配置正式环境"
echo "✅ 微信开发者工具已启动"
echo "✅ 部署步骤已指导完成"
echo "✅ 微信公众平台已打开"
echo ""
echo "⏰ 预期时间线："
echo "- 审核等待: 1-7天"
echo "- 审核通过后: 立即上线"
echo ""
echo "📞 如有问题，随时联系我！"
echo ""
echo "=================================================="