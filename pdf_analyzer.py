#!/usr/bin/env python3
"""
PDF 文件分析工具
用于诊断为什么某些 PDF 无法提取文本
"""

import sys
import os
from pathlib import Path

try:
    import fitz  # PyMuPDF
    PYMUPDF_AVAILABLE = True
except ImportError:
    PYMUPDF_AVAILABLE = False

try:
    import PyPDF2
    PYPDF2_AVAILABLE = True
except ImportError:
    PYPDF2_AVAILABLE = False

def analyze_pdf_with_pymupdf(pdf_path):
    """使用 PyMuPDF 分析 PDF"""
    print("🔍 使用 PyMuPDF 分析...")
    
    try:
        doc = fitz.open(pdf_path)
        print(f"📄 PDF 信息:")
        print(f"   - 总页数: {len(doc)}")
        print(f"   - 是否加密: {doc.needs_pass}")
        print(f"   - 元数据: {doc.metadata}")
        
        text_pages = 0
        image_pages = 0
        
        for page_num in range(min(3, len(doc))):  # 只检查前3页
            page = doc[page_num]
            text = page.get_text()
            
            print(f"\n📖 第 {page_num + 1} 页分析:")
            print(f"   - 文本长度: {len(text)} 字符")
            
            if text.strip():
                text_pages += 1
                # 显示前100个字符
                preview = text.strip()[:100].replace('\n', ' ')
                print(f"   - 文本预览: {preview}...")
            else:
                image_pages += 1
                print("   - ⚠️ 此页无可提取文本")
            
            # 检查图像
            image_list = page.get_images()
            if image_list:
                print(f"   - 图像数量: {len(image_list)}")
            
            # 检查字体
            fonts = page.get_fonts()
            if fonts:
                print(f"   - 字体数量: {len(fonts)}")
        
        doc.close()
        
        print(f"\n📊 总结:")
        print(f"   - 包含文本的页面: {text_pages}")
        print(f"   - 无文本的页面: {image_pages}")
        
        if text_pages == 0:
            print("❌ 这是一个扫描版 PDF 或图片型 PDF，无法提取文本")
            return False
        else:
            print("✅ 这个 PDF 包含可提取的文本")
            return True
            
    except Exception as e:
        print(f"❌ PyMuPDF 分析失败: {e}")
        return False

def analyze_pdf_with_pypdf2(pdf_path):
    """使用 PyPDF2 分析 PDF"""
    print("\n🔍 使用 PyPDF2 分析...")
    
    try:
        with open(pdf_path, 'rb') as file:
            pdf_reader = PyPDF2.PdfReader(file)
            
            print(f"📄 PDF 信息:")
            print(f"   - 总页数: {len(pdf_reader.pages)}")
            print(f"   - 是否加密: {pdf_reader.is_encrypted}")
            
            if pdf_reader.metadata:
                print(f"   - 标题: {pdf_reader.metadata.get('/Title', 'N/A')}")
                print(f"   - 作者: {pdf_reader.metadata.get('/Author', 'N/A')}")
            
            text_pages = 0
            
            for page_num in range(min(3, len(pdf_reader.pages))):
                page = pdf_reader.pages[page_num]
                try:
                    text = page.extract_text()
                    print(f"\n📖 第 {page_num + 1} 页分析:")
                    print(f"   - 文本长度: {len(text)} 字符")
                    
                    if text.strip():
                        text_pages += 1
                        preview = text.strip()[:100].replace('\n', ' ')
                        print(f"   - 文本预览: {preview}...")
                    else:
                        print("   - ⚠️ 此页无可提取文本")
                        
                except Exception as e:
                    print(f"   - ❌ 页面处理失败: {e}")
            
            print(f"\n📊 总结:")
            print(f"   - 包含文本的页面: {text_pages}")
            
            if text_pages == 0:
                print("❌ PyPDF2 也无法提取文本")
                return False
            else:
                print("✅ PyPDF2 可以提取文本")
                return True
                
    except Exception as e:
        print(f"❌ PyPDF2 分析失败: {e}")
        return False

def suggest_solutions():
    """提供解决方案建议"""
    print("\n💡 解决方案建议:")
    print("1. 如果是扫描版 PDF:")
    print("   - 使用 OCR 工具先转换为文本型 PDF")
    print("   - 推荐工具: Adobe Acrobat, ABBYY FineReader")
    print("   - 在线工具: SmallPDF, ILovePDF 的 OCR 功能")
    
    print("\n2. 如果是加密 PDF:")
    print("   - 先解除密码保护")
    print("   - 使用 PDF 编辑器移除限制")
    
    print("\n3. 如果是特殊格式 PDF:")
    print("   - 尝试用其他 PDF 阅读器重新保存")
    print("   - 使用 PDF 打印功能重新生成")
    
    print("\n4. 测试用的文本型 PDF:")
    print("   - 可以使用我们生成的 test_sample.pdf 进行测试")
    print("   - 或者从网上下载一些技术文档 PDF")

def main():
    if len(sys.argv) != 2:
        print("使用方法: python3 pdf_analyzer.py <PDF文件路径>")
        sys.exit(1)
    
    pdf_path = sys.argv[1]
    
    if not os.path.exists(pdf_path):
        print(f"❌ 文件不存在: {pdf_path}")
        sys.exit(1)
    
    print(f"🔍 分析 PDF 文件: {pdf_path}")
    print("=" * 60)
    
    success = False
    
    if PYMUPDF_AVAILABLE:
        success = analyze_pdf_with_pymupdf(pdf_path)
    
    if PYPDF2_AVAILABLE and not success:
        success = analyze_pdf_with_pypdf2(pdf_path)
    
    if not PYMUPDF_AVAILABLE and not PYPDF2_AVAILABLE:
        print("❌ 没有可用的 PDF 处理库")
        print("请安装: pip install PyMuPDF 或 pip install PyPDF2")
        sys.exit(1)
    
    print("\n" + "=" * 60)
    
    if success:
        print("✅ 这个 PDF 应该可以转换为 EPUB")
    else:
        print("❌ 这个 PDF 无法转换为 EPUB")
        suggest_solutions()

if __name__ == '__main__':
    main()