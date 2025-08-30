#!/usr/bin/env python3
"""
测试 OCR 设置是否正确
"""

import os
import sys

def test_ocr_setup():
    print("🔍 测试 OCR 设置...")
    print("=" * 50)
    
    # 测试基本导入
    try:
        import pytesseract
        from PIL import Image
        print("✅ pytesseract 和 PIL 导入成功")
    except ImportError as e:
        print(f"❌ 导入失败: {e}")
        return False
    
    # 检查 tesseract 路径
    tesseract_paths = [
        '/opt/homebrew/bin/tesseract',
        '/usr/local/bin/tesseract',
        '/usr/bin/tesseract'
    ]
    
    tesseract_found = False
    for path in tesseract_paths:
        if os.path.exists(path):
            print(f"✅ 找到 tesseract: {path}")
            pytesseract.pytesseract.tesseract_cmd = path
            tesseract_found = True
            break
    
    if not tesseract_found:
        print("❌ 未找到 tesseract 可执行文件")
        return False
    
    # 测试 tesseract 版本
    try:
        version = pytesseract.get_tesseract_version()
        print(f"✅ Tesseract 版本: {version}")
    except Exception as e:
        print(f"❌ 获取版本失败: {e}")
        return False
    
    # 测试支持的语言
    try:
        languages = pytesseract.get_languages()
        print(f"✅ 支持的语言数量: {len(languages)}")
        
        # 检查重要语言
        important_langs = ['eng', 'chi_sim', 'chi_tra']
        for lang in important_langs:
            if lang in languages:
                print(f"  ✅ {lang} 支持")
            else:
                print(f"  ❌ {lang} 不支持")
    except Exception as e:
        print(f"❌ 获取语言列表失败: {e}")
        return False
    
    # 测试转换器导入
    try:
        from simple_pdf_to_epub import SimplePDFToEPUBConverter, OCR_AVAILABLE
        print(f"✅ 转换器导入成功，OCR 可用: {OCR_AVAILABLE}")
    except ImportError as e:
        print(f"❌ 转换器导入失败: {e}")
        return False
    
    print("=" * 50)
    print("🎉 OCR 设置测试完成！")
    
    if OCR_AVAILABLE:
        print("\n💡 现在你可以:")
        print("  1. 使用 GUI: /usr/bin/python3 simple_gui.py")
        print("  2. 命令行转换: /usr/bin/python3 simple_pdf_to_epub.py input.pdf --ocr")
        print("  3. 自动检测: /usr/bin/python3 simple_pdf_to_epub.py input.pdf")
    
    return OCR_AVAILABLE

if __name__ == '__main__':
    success = test_ocr_setup()
    sys.exit(0 if success else 1)