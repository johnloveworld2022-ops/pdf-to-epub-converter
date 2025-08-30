#!/usr/bin/env python3
"""
强制OCR转换脚本 - 专门处理扫描版PDF
"""

import sys
import os
from pathlib import Path

def force_ocr_convert(pdf_path, output_path=None):
    """强制使用OCR转换PDF"""
    
    print(f"🔍 强制OCR转换: {pdf_path}")
    print("=" * 50)
    
    # 检查文件
    pdf_path = Path(pdf_path)
    if not pdf_path.exists():
        print(f"❌ 文件不存在: {pdf_path}")
        return False
    
    # 检查OCR依赖
    try:
        import pytesseract
        from PIL import Image
        import fitz
        
        # 设置 tesseract 路径
        if os.path.exists('/opt/homebrew/bin/tesseract'):
            pytesseract.pytesseract.tesseract_cmd = '/opt/homebrew/bin/tesseract'
        elif os.path.exists('/usr/local/bin/tesseract'):
            pytesseract.pytesseract.tesseract_cmd = '/usr/local/bin/tesseract'
        
        print("✅ OCR 依赖检查通过")
        
    except ImportError as e:
        print(f"❌ OCR 依赖缺失: {e}")
        print("请运行: ./install_ocr_deps.sh")
        return False
    
    # 导入转换器
    try:
        from simple_pdf_to_epub import SimplePDFToEPUBConverter
        print("✅ 转换器导入成功")
    except ImportError as e:
        print(f"❌ 转换器导入失败: {e}")
        return False
    
    # 执行转换
    try:
        print("🚀 开始OCR转换...")
        converter = SimplePDFToEPUBConverter(
            pdf_path=str(pdf_path),
            output_path=output_path,
            use_ocr=True  # 强制使用OCR
        )
        
        output_file = converter.convert()
        print(f"✅ 转换成功！")
        print(f"📁 输出文件: {output_file}")
        return True
        
    except Exception as e:
        print(f"❌ 转换失败: {e}")
        
        # 提供详细的错误诊断
        if "tesseract" in str(e).lower():
            print("\n💡 Tesseract 相关错误，请检查:")
            print("  1. 是否正确安装: /opt/homebrew/bin/tesseract --version")
            print("  2. 是否安装语言包: /opt/homebrew/bin/brew install tesseract-lang")
            
        elif "pillow" in str(e).lower() or "image" in str(e).lower():
            print("\n💡 图像处理错误，请检查:")
            print("  1. 是否安装Pillow: /usr/bin/python3 -m pip install --user Pillow")
            
        elif "memory" in str(e).lower():
            print("\n💡 内存不足，请尝试:")
            print("  1. 关闭其他应用程序")
            print("  2. 处理较小的PDF文件")
            
        else:
            print(f"\n💡 其他错误，详细信息: {e}")
            
        return False

def main():
    if len(sys.argv) < 2:
        print("用法:")
        print("  python3 force_ocr_convert.py <PDF文件> [输出文件]")
        print("")
        print("示例:")
        print("  python3 force_ocr_convert.py document.pdf")
        print("  python3 force_ocr_convert.py document.pdf output.epub")
        sys.exit(1)
    
    pdf_path = sys.argv[1]
    output_path = sys.argv[2] if len(sys.argv) > 2 else None
    
    success = force_ocr_convert(pdf_path, output_path)
    sys.exit(0 if success else 1)

if __name__ == '__main__':
    main()