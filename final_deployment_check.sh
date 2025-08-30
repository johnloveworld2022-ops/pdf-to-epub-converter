#!/bin/bash

echo "🔍 最终部署检查 - PDF转EPUB转换器小程序"
echo "=================================================="

# 项目信息
APPID="wx411064218ebcd85e"
ENV_ID="prod-3gfrhzbn539e80f0"
PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"

echo "📋 项目信息:"
echo "AppID: $APPID"
echo "环境ID: $ENV_ID"
echo "项目路径: $PROJECT_PATH"
echo ""

# 检查微信开发者工具是否运行
echo "🛠️ 检查微信开发者工具状态:"
if pgrep -f "wechatwebdevtools" > /dev/null; then
    echo "✅ 微信开发者工具正在运行"
    
    # 获取进程信息
    PROCESS_COUNT=$(pgrep -f "wechatwebdevtools" | wc -l)
    echo "   进程数量: $PROCESS_COUNT"
else
    echo "❌ 微信开发者工具未运行"
    echo "   请运行: open -a wechatwebdevtools"
fi

echo ""

# 检查项目文件完整性
echo "📁 检查项目文件完整性:"

# 主要文件列表
declare -a files=(
    "app.js"
    "app.json"
    "app.wxss"
    "project.config.json"
    "project.private.config.json"
    "pages/index/index.js"
    "pages/index/index.wxml"
    "pages/index/index.wxss"
    "pages/index/index.json"
    "cloudfunctions/convertPDF/index.js"
    "cloudfunctions/convertPDF/package.json"
)

missing_files=0
for file in "${files[@]}"; do
    if [ -f "$PROJECT_PATH/$file" ]; then
        echo "✅ $file"
    else
        echo "❌ $file (缺失)"
        ((missing_files++))
    fi
done

echo ""

# 检查配置文件内容
echo "⚙️ 检查配置文件:"

# 检查AppID
if [ -f "$PROJECT_PATH/project.config.json" ]; then
    CURRENT_APPID=$(grep -o '"appid": "[^"]*"' "$PROJECT_PATH/project.config.json" | cut -d'"' -f4)
    if [ "$CURRENT_APPID" = "$APPID" ]; then
        echo "✅ AppID配置正确: $CURRENT_APPID"
    else
        echo "❌ AppID配置错误: $CURRENT_APPID (应该是: $APPID)"
    fi
else
    echo "❌ project.config.json 不存在"
fi

# 检查环境ID
if [ -f "$PROJECT_PATH/project.private.config.json" ]; then
    CURRENT_ENV=$(grep -o '"cloudbaseEnv": "[^"]*"' "$PROJECT_PATH/project.private.config.json" | cut -d'"' -f4)
    if [ "$CURRENT_ENV" = "$ENV_ID" ]; then
        echo "✅ 环境ID配置正确: $CURRENT_ENV"
    else
        echo "❌ 环境ID配置错误: $CURRENT_ENV (应该是: $ENV_ID)"
    fi
else
    echo "❌ project.private.config.json 不存在"
fi

# 检查app.js中的环境配置
if [ -f "$PROJECT_PATH/app.js" ]; then
    if grep -q "$ENV_ID" "$PROJECT_PATH/app.js"; then
        echo "✅ app.js中环境ID配置正确"
    else
        echo "⚠️ app.js中可能需要更新环境ID"
    fi
else
    echo "❌ app.js 不存在"
fi

echo ""

# 检查云函数
echo "☁️ 检查云函数:"

CLOUD_FUNCTION_PATH="$PROJECT_PATH/cloudfunctions/convertPDF"
if [ -d "$CLOUD_FUNCTION_PATH" ]; then
    echo "✅ convertPDF云函数文件夹存在"
    
    if [ -f "$CLOUD_FUNCTION_PATH/index.js" ]; then
        echo "✅ index.js存在"
        
        # 检查文件大小
        FILE_SIZE=$(wc -c < "$CLOUD_FUNCTION_PATH/index.js")
        if [ $FILE_SIZE -gt 1000 ]; then
            echo "✅ index.js文件大小正常 (${FILE_SIZE} bytes)"
        else
            echo "⚠️ index.js文件可能不完整 (${FILE_SIZE} bytes)"
        fi
    else
        echo "❌ index.js不存在"
    fi
    
    if [ -f "$CLOUD_FUNCTION_PATH/package.json" ]; then
        echo "✅ package.json存在"
        
        # 检查依赖项
        if grep -q "wx-server-sdk" "$CLOUD_FUNCTION_PATH/package.json"; then
            echo "✅ wx-server-sdk依赖已配置"
        else
            echo "❌ 缺少wx-server-sdk依赖"
        fi
        
        if grep -q "pdf2json" "$CLOUD_FUNCTION_PATH/package.json"; then
            echo "✅ pdf2json依赖已配置"
        else
            echo "❌ 缺少pdf2json依赖"
        fi
        
        if grep -q "epub-gen" "$CLOUD_FUNCTION_PATH/package.json"; then
            echo "✅ epub-gen依赖已配置"
        else
            echo "❌ 缺少epub-gen依赖"
        fi
    else
        echo "❌ package.json不存在"
    fi
else
    echo "❌ convertPDF云函数文件夹不存在"
fi

echo ""

# 总结
echo "📊 检查总结:"
if [ $missing_files -eq 0 ]; then
    echo "✅ 所有必需文件都存在"
else
    echo "❌ 缺少 $missing_files 个文件"
fi

echo ""
echo "🎯 下一步操作:"
echo "1️⃣ 在微信开发者工具中导入项目"
echo "   项目路径: $PROJECT_PATH"
echo "2️⃣ 配置云环境: $ENV_ID"
echo "3️⃣ 部署云函数: convertPDF"
echo "4️⃣ 编译并测试"

echo ""
echo "🚀 如果一切正常，你可以："
echo "   - 在模拟器中测试PDF上传和转换"
echo "   - 检查云函数日志"
echo "   - 验证EPUB文件生成"

echo ""
echo "=================================================="