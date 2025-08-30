#!/usr/bin/env python3
"""
PDF 诊断工具 - 分析PDF文件并推荐最佳转换方法
"""

import os
import sys
from pathlib import Path

def diagnose_pdf(pdf_path):
    """诊断PDF文件并给出转换建议"""
    
    print(f"🔍 诊断PDF文件: {pdf_path}")
    print("=" * 60)
    
    pdf_path = Path(pdf_path)
    if not pdf_path.exists():
        print(f"❌ 文件不存在: {pdf_path}")
        return False
    
    print(f"📁 文件大小: {pdf_path.stat().st_size / 1024 / 1024:.2f} MB")
    
    # 检查依赖
    print("\n📦 检查依赖:")
    
    try:
        import fitz
        print("✅ PyMuPDF 可用")
        pymupdf_available = True
    except ImportError:
        print("❌ PyMuPDF 不可用")
        pymupdf_available = False
    
    try:
        import PyPDF2
        print("✅ PyPDF2 可用")
        pypdf2_available = True
    except ImportError:
        print("❌ PyPDF2 不可用")
        pypdf2_available = False
    
    try:
        import pytesseract
        from PIL import Image
        # 设置 tesseract 路径
        if os.path.exists('/opt/homebrew/bin/tesseract'):
            pytesseract.pytesseract.tesseract_cmd = '/opt/homebrew/bin/tesseract'
        elif os.path.exists('/usr/local/bin/tesseract'):
            pytesseract.pytesseract.tesseract_cmd = '/usr/local/bin/tesseract'
        print("✅ OCR (pytesseract) 可用")
        ocr_available = True
    except ImportError:
        print("❌ OCR (pytesseract) 不可用")
        ocr_available = False
    
    if not (pymupdf_available or pypdf2_available):
        print("\n❌ 错误: 需要安装 PyMuPDF 或 PyPDF2")
        print("安装命令: /usr/bin/python3 -m pip install --user PyMuPDF")
        return False
    
    # 分析PDF内容
    print("\n📄 分析PDF内容:")
    
    if pymupdf_available:
        try:
            import fitz
            doc = fitz.open(str(pdf_path))
            total_pages = len(doc)
            print(f"📖 总页数: {total_pages}")
            
            text_pages = 0
            image_pages = 0
            mixed_pages = 0
            
            # 分析前5页来判断PDF类型
            sample_pages = min(5, total_pages)
            
            for page_num in range(sample_pages):
                page = doc[page_num]
                
                # 检查文本内容
                text = page.get_text().strip()
                text_length = len(text)
                
                # 检查图像内容
                image_list = page.get_images()
                image_count = len(image_list)
                
                print(f"  第{page_num + 1}页: 文本{text_length}字符, {image_count}个图像")
                
                if text_length > 50:  # 有足够的文本
                    if image_count > 0:
                        mixed_pages += 1
                    else:
                        text_pages += 1
                elif image_count > 0:  # 主要是图像
                    image_pages += 1
                else:
                    print(f"    ⚠️ 第{page_num + 1}页似乎是空页面")
            
            doc.close()
            
            print(f"\n📊 页面类型分析 (前{sample_pages}页):")
            print(f"  📝 文本页面: {text_pages}")
            print(f"  🖼️  图像页面: {image_pages}")
            print(f"  📝🖼️ 混合页面: {mixed_pages}")
            
            # 给出建议
            print("\n💡 转换建议:")
            
            if text_pages >= sample_pages * 0.8:  # 80%以上是文本页面
                print("✅ 这是文本PDF，使用常规转换:")
                print("   /usr/bin/python3 simple_pdf_to_epub.py input.pdf")
                
            elif image_pages >= sample_pages * 0.8:  # 80%以上是图像页面
                if ocr_available:
                    print("🔍 这是扫描版PDF，需要使用OCR:")
                    print("   /usr/bin/python3 simple_pdf_to_epub.py input.pdf --ocr")
                else:
                    print("❌ 这是扫描版PDF，但OCR不可用")
                    print("   请先安装OCR依赖: ./install_ocr_deps.sh")
                    
            else:  # 混合类型
                print("📝🖼️ 这是混合类型PDF，建议:")
                print("   1. 先尝试常规转换: /usr/bin/python3 simple_pdf_to_epub.py input.pdf")
                if ocr_available:
                    print("   2. 如果失败，使用OCR: /usr/bin/python3 simple_pdf_to_epub.py input.pdf --ocr")
                else:
                    print("   2. 如果失败，请安装OCR依赖后重试")
            
            # 测试实际提取
            print("\n🧪 测试文本提取:")
            doc = fitz.open(str(pdf_path))
            first_page = doc[0]
            sample_text = first_page.get_text()[:200]  # 前200字符
            
            if sample_text.strip():
                print("✅ 可以提取文本:")
                print(f"   预览: {repr(sample_text[:100])}...")
            else:
                print("❌ 无法提取文本，这确实是扫描版PDF")
                if ocr_available:
                    print("   建议使用 --ocr 参数")
                else:
                    print("   请先安装OCR依赖")
            
            doc.close()
            
        except Exception as e:
            print(f"❌ 分析失败: {e}")
            return False
    
    print("\n" + "=" * 60)
    return True

def main():
    if len(sys.argv) != 2:
        print("用法: python3 diagnose_pdf.py <PDF文件路径>")
        sys.exit(1)
    
    pdf_path = sys.argv[1]
    success = diagnose_pdf(pdf_path)
    sys.exit(0 if success else 1)

if __name__ == '__main__':
    main()