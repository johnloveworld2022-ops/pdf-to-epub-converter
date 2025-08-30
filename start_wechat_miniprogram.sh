#!/bin/bash

# 微信小程序快速启动脚本

echo "🚀 启动PDF转EPUB转换器微信小程序项目..."

# 检查微信开发者工具是否安装
WECHAT_DEVTOOLS="/Applications/wechatwebdevtools.app"
if [ ! -d "$WECHAT_DEVTOOLS" ]; then
    echo "❌ 微信开发者工具未安装"
    echo "请从以下地址下载安装："
    echo "https://developers.weixin.qq.com/miniprogram/dev/devtools/download.html"
    exit 1
fi

echo "✅ 微信开发者工具已安装"

# 启动后端服务器
echo "🔧 启动后端服务器..."
cd wechat_miniprogram_server

# 检查虚拟环境
if [ ! -d "venv" ]; then
    echo "📦 创建Python虚拟环境..."
    python3 -m venv venv
    source venv/bin/activate
    pip install -r requirements.txt
    cp ../simple_pdf_to_epub.py .
else
    source venv/bin/activate
fi

# 启动Flask服务器（后台运行）
echo "🌐 启动API服务器..."
python3 app.py &
SERVER_PID=$!

# 等待服务器启动
sleep 3

# 检查服务器状态
if curl -s http://localhost:5000/api/status > /dev/null; then
    echo "✅ 后端服务器启动成功 (PID: $SERVER_PID)"
    echo "🌐 API地址: http://localhost:5000"
else
    echo "❌ 后端服务器启动失败"
    kill $SERVER_PID 2>/dev/null
    exit 1
fi

# 返回主目录
cd ..

# 打开微信开发者工具
echo "📱 启动微信开发者工具..."
open -a "wechatwebdevtools" wechat_miniprogram

echo ""
echo "🎉 启动完成！"
echo ""
echo "📋 下一步操作："
echo "1. 在微信开发者工具中登录你的微信账号"
echo "2. 如果是第一次打开，选择'导入项目'"
echo "3. 填入你的小程序AppID（如果没有，选择'测试号'）"
echo "4. 项目名称：PDF转EPUB转换器"
echo "5. 点击'导入'开始开发"
echo ""
echo "🔧 开发提示："
echo "- 修改 app.js 中的 serverUrl 为你的实际服务器地址"
echo "- 在微信公众平台配置服务器域名"
echo "- 测试转换功能是否正常"
echo ""
echo "🛑 停止服务："
echo "kill $SERVER_PID  # 停止后端服务器"
echo ""
echo "📞 如需帮助，请查看 WeChat_MiniProgram_Submission_Guide.md"

# 保存PID到文件，方便后续停止
echo $SERVER_PID > .server_pid

echo ""
echo "💡 提示：服务器在后台运行，关闭终端前请运行以下命令停止："
echo "kill \$(cat .server_pid)"