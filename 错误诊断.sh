#!/bin/bash

echo "🔍 微信小程序错误诊断工具"
echo "=================================================="

# 检查微信开发者工具状态
echo "🛠️ 检查微信开发者工具:"
if pgrep -f "wechatwebdevtools" > /dev/null; then
    echo "✅ 微信开发者工具正在运行"
    
    # 检查工具版本
    TOOL_PATH="/Applications/wechatwebdevtools.app"
    if [ -d "$TOOL_PATH" ]; then
        echo "✅ 工具路径正确"
        
        # 尝试获取版本信息
        VERSION_FILE="$TOOL_PATH/Contents/Resources/package.nw/package.json"
        if [ -f "$VERSION_FILE" ]; then
            VERSION=$(grep -o '"version": "[^"]*"' "$VERSION_FILE" | cut -d'"' -f4)
            echo "📱 工具版本: $VERSION"
        fi
    fi
else
    echo "❌ 微信开发者工具未运行"
    echo "   请运行: open -a wechatwebdevtools"
fi

echo ""

# 检查项目文件
PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"
echo "📁 检查项目文件:"
echo "项目路径: $PROJECT_PATH"

if [ ! -d "$PROJECT_PATH" ]; then
    echo "❌ 项目目录不存在"
    exit 1
fi

echo "✅ 项目目录存在"

# 检查关键文件
declare -a critical_files=(
    "app.js"
    "app.json"
    "project.config.json"
    "pages/index/index.js"
    "pages/index/index.wxml"
)

echo ""
echo "📋 检查关键文件:"
for file in "${critical_files[@]}"; do
    if [ -f "$PROJECT_PATH/$file" ]; then
        echo "✅ $file"
    else
        echo "❌ $file (缺失)"
    fi
done

# 检查app.json语法
echo ""
echo "🔍 检查app.json语法:"
if [ -f "$PROJECT_PATH/app.json" ]; then
    if python3 -m json.tool "$PROJECT_PATH/app.json" > /dev/null 2>&1; then
        echo "✅ app.json语法正确"
    else
        echo "❌ app.json语法错误"
        echo "详细错误:"
        python3 -m json.tool "$PROJECT_PATH/app.json" 2>&1 | head -5
    fi
fi

# 检查project.config.json语法
echo ""
echo "🔍 检查project.config.json语法:"
if [ -f "$PROJECT_PATH/project.config.json" ]; then
    if python3 -m json.tool "$PROJECT_PATH/project.config.json" > /dev/null 2>&1; then
        echo "✅ project.config.json语法正确"
        
        # 检查AppID配置
        APPID=$(grep -o '"appid": "[^"]*"' "$PROJECT_PATH/project.config.json" | cut -d'"' -f4)
        echo "📱 当前AppID: $APPID"
        
        if [ "$APPID" = "wx411064218ebcd85e" ]; then
            echo "⚠️ 警告: 这个AppID不是小程序类型"
            echo "   建议使用测试号或注册新的小程序AppID"
        fi
    else
        echo "❌ project.config.json语法错误"
        echo "详细错误:"
        python3 -m json.tool "$PROJECT_PATH/project.config.json" 2>&1 | head -5
    fi
fi

# 检查云函数
echo ""
echo "☁️ 检查云函数:"
CLOUD_FUNC_PATH="$PROJECT_PATH/cloudfunctions/convertPDF"
if [ -d "$CLOUD_FUNC_PATH" ]; then
    echo "✅ convertPDF云函数目录存在"
    
    if [ -f "$CLOUD_FUNC_PATH/index.js" ]; then
        echo "✅ index.js存在"
        
        # 检查JavaScript语法
        if node -c "$CLOUD_FUNC_PATH/index.js" 2>/dev/null; then
            echo "✅ index.js语法正确"
        else
            echo "❌ index.js语法错误"
            echo "详细错误:"
            node -c "$CLOUD_FUNC_PATH/index.js" 2>&1 | head -3
        fi
    else
        echo "❌ index.js不存在"
    fi
    
    if [ -f "$CLOUD_FUNC_PATH/package.json" ]; then
        echo "✅ package.json存在"
        
        # 检查package.json语法
        if python3 -m json.tool "$CLOUD_FUNC_PATH/package.json" > /dev/null 2>&1; then
            echo "✅ package.json语法正确"
        else
            echo "❌ package.json语法错误"
        fi
    else
        echo "❌ package.json不存在"
    fi
else
    echo "❌ convertPDF云函数目录不存在"
fi

# 检查网络连接
echo ""
echo "🌐 检查网络连接:"
if ping -c 1 mp.weixin.qq.com > /dev/null 2>&1; then
    echo "✅ 微信服务器连接正常"
else
    echo "❌ 无法连接微信服务器"
    echo "   请检查网络连接"
fi

# 检查Node.js环境
echo ""
echo "🔧 检查开发环境:"
if command -v node > /dev/null 2>&1; then
    NODE_VERSION=$(node --version)
    echo "✅ Node.js已安装: $NODE_VERSION"
else
    echo "❌ Node.js未安装"
fi

if command -v npm > /dev/null 2>&1; then
    NPM_VERSION=$(npm --version)
    echo "✅ npm已安装: $NPM_VERSION"
else
    echo "❌ npm未安装"
fi

echo ""
echo "=================================================="
echo "🎯 诊断完成！"
echo ""
echo "📞 如果发现问题，请："
echo "1. 截图错误信息"
echo "2. 告诉我具体在哪一步出错"
echo "3. 提供上面的诊断结果"
echo ""
echo "我会立即帮你解决！"
echo "=================================================="