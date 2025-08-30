#!/bin/bash

# PDF 转 EPUB 转换器启动脚本

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 显示标题
echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}    PDF 转 EPUB 转换器${NC}"
echo -e "${BLUE}================================${NC}"
echo ""

# 检查 Python
if ! command -v /usr/bin/python3 &> /dev/null; then
    echo -e "${RED}❌ Python3 未安装${NC}"
    echo "请先安装 Python3"
    exit 1
fi

# 检查依赖
echo -e "${YELLOW}🔍 检查依赖...${NC}"
/usr/bin/python3 -c "import fitz" 2>/dev/null
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ PyMuPDF 可用${NC}"
else
    /usr/bin/python3 -c "import PyPDF2" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ PyPDF2 可用${NC}"
    else
        echo -e "${YELLOW}⚠️  缺少必要的依赖${NC}"
        echo "是否现在安装依赖? (y/n)"
        read -r response
        if [[ "$response" =~ ^[Yy]$ ]]; then
            echo -e "${BLUE}📦 安装依赖...${NC}"
            chmod +x install_deps.sh
            ./install_deps.sh
            if [ $? -ne 0 ]; then
                echo -e "${RED}❌ 依赖安装失败${NC}"
                exit 1
            fi
        else
            echo -e "${RED}❌ 无法继续，请先安装依赖${NC}"
            exit 1
        fi
    fi
fi

echo ""

# 显示菜单
echo "请选择使用方式:"
echo "1) 图形界面 (推荐)"
echo "2) 命令行"
echo "3) 创建测试 PDF"
echo "4) 退出"
echo ""

while true; do
    read -p "请输入选择 (1-4): " choice
    case $choice in
        1)
            echo -e "${BLUE}🖥️  启动图形界面...${NC}"
            /usr/bin/python3 gui_converter.py
            break
            ;;
        2)
            echo -e "${BLUE}💻 命令行模式${NC}"
            echo ""
            echo "使用方法:"
            echo "  /usr/bin/python3 simple_pdf_to_epub.py <PDF文件>"
            echo "  /usr/bin/python3 simple_pdf_to_epub.py <PDF文件> -o <输出文件>"
            echo "  /usr/bin/python3 simple_pdf_to_epub.py <PDF文件> --verbose"
            echo ""
            echo "示例:"
            echo "  /usr/bin/python3 simple_pdf_to_epub.py 我的书.pdf"
            echo "  /usr/bin/python3 simple_pdf_to_epub.py 技术文档.pdf -o 文档.epub"
            echo ""
            
            # 询问是否直接转换文件
            echo "是否现在转换一个文件? (y/n)"
            read -r convert_now
            if [[ "$convert_now" =~ ^[Yy]$ ]]; then
                read -p "请输入 PDF 文件路径: " pdf_file
                if [ -f "$pdf_file" ]; then
                    echo -e "${BLUE}🔄 开始转换...${NC}"
                    /usr/bin/python3 simple_pdf_to_epub.py "$pdf_file" --verbose
                else
                    echo -e "${RED}❌ 文件不存在: $pdf_file${NC}"
                fi
            fi
            break
            ;;
        3)
            echo -e "${BLUE}📄 创建测试 PDF...${NC}"
            /usr/bin/python3 create_test_pdf.py
            break
            ;;
        4)
            echo -e "${GREEN}👋 再见!${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}❌ 无效选择，请输入 1-4${NC}"
            ;;
    esac
done

echo ""
echo -e "${GREEN}✨ 完成!${NC}"