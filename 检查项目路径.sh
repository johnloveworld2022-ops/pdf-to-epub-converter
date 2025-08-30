#!/bin/bash

echo "🔍 检查项目路径和文件"
echo "================================"

PROJECT_PATH="/Users/mac/Documents/kiro-coding/epub_converter/wechat_cloud_miniprogram"

echo "📋 项目信息:"
echo "完整路径: $PROJECT_PATH"
echo ""

# 检查路径是否存在
if [ -d "$PROJECT_PATH" ]; then
    echo "✅ 项目路径存在"
    
    # 显示路径内容
    echo ""
    echo "📁 项目文件夹内容:"
    ls -la "$PROJECT_PATH" | head -10
    
    # 检查关键文件
    echo ""
    echo "🔍 关键文件检查:"
    
    key_files=(
        "app.js"
        "app.json"
        "project.config.json"
        "pages/index/index.js"
        "cloudfunctions/convertPDF/index.js"
    )
    
    for file in "${key_files[@]}"; do
        if [ -f "$PROJECT_PATH/$file" ]; then
            echo "✅ $file"
        else
            echo "❌ $file (缺失)"
        fi
    done
    
    echo ""
    echo "🎯 在微信开发者工具中使用这个路径:"
    echo "$PROJECT_PATH"
    
else
    echo "❌ 项目路径不存在: $PROJECT_PATH"
    echo ""
    echo "🔍 让我们找找项目在哪里..."
    
    # 搜索可能的位置
    possible_paths=(
        "/Users/mac/epub_converter/wechat_cloud_miniprogram"
        "/Users/mac/Desktop/epub_converter/wechat_cloud_miniprogram"
        "/Users/mac/Downloads/epub_converter/wechat_cloud_miniprogram"
    )
    
    for path in "${possible_paths[@]}"; do
        if [ -d "$path" ]; then
            echo "✅ 找到项目: $path"
        fi
    done
fi

echo ""
echo "📱 复制这个路径到微信开发者工具:"
echo "$PROJECT_PATH"
echo ""
echo "🎯 或者手动导航到:"
echo "Users → mac → Documents → kiro-coding → epub_converter → wechat_cloud_miniprogram"
echo ""
echo "================================"