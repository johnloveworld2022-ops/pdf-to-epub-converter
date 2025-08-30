#!/usr/bin/env python3
"""
OCR 功能测试工具
"""

import sys
import os

def test_ocr_dependencies():
    """测试 OCR 依赖是否正确安装"""
    print("🧪 测试 OCR 依赖...")
    
    # 测试 Tesseract
    try:
        import subprocess
        result = subprocess.run(['tesseract', '--version'], 
                              capture_output=True, text=True)
        if result.returncode == 0:
            print("✅ Tesseract 可用:", result.stdout.split('\n')[0])
        else:
            print("❌ Tesseract 不可用")
            return False
    except FileNotFoundError:
        print("❌ Tesseract 未安装")
        return False
    
    # 测试 Python 库
    try:
        import pytesseract
        print("✅ pytesseract 库可用")
    except ImportError:
        print("❌ pytesseract 库未安装")
        return False
    
    try:
        from PIL import Image
        print("✅ Pillow 库可用")
    except ImportError:
        print("❌ Pillow 库未安装")
        return False
    
    # 测试语言支持
    try:
        result = subprocess.run(['tesseract', '--list-langs'], 
                              capture_output=True, text=True)
        if result.returncode == 0:
            langs = result.stdout.strip().split('\n')[1:]  # 跳过第一行标题
            print(f"✅ 支持的语言: {', '.join(langs)}")
            
            if 'chi_sim' in langs:
                print("✅ 支持中文简体")
            else:
                print("⚠️ 不支持中文简体，建议安装: brew install tesseract-lang")
        else:
            print("⚠️ 无法获取语言列表")
    except Exception as e:
        print(f"⚠️ 语言检测失败: {e}")
    
    return True

def test_ocr_conversion():
    """测试 OCR 转换功能"""
    print("\n🧪 测试 OCR 转换功能...")
    
    # 检查是否有 PDF 文件可以测试
    test_files = []
    for file in os.listdir('.'):
        if file.endswith('.pdf'):
            test_files.append(file)
    
    if not test_files:
        print("❌ 没有找到 PDF 文件进行测试")
        print("请将一个 PDF 文件放在当前目录下，然后重新运行测试")
        return False
    
    # 使用第一个找到的 PDF 文件
    test_pdf = test_files[0]
    print(f"📖 使用测试文件: {test_pdf}")
    
    try:
        # 导入转换器
        sys.path.insert(0, 'epub_converter')
        from simple_pdf_to_epub import SimplePDFToEPUBConverter
        
        # 创建转换器（强制使用 OCR）
        converter = SimplePDFToEPUBConverter(test_pdf, use_ocr=True)
        
        # 执行转换
        output_file = converter.convert()
        
        # 检查输出文件
        if os.path.exists(output_file):
            file_size = os.path.getsize(output_file)
            print(f"✅ OCR 转换成功!")
            print(f"📁 输出文件: {output_file}")
            print(f"📏 文件大小: {file_size:,} 字节")
            return True
        else:
            print("❌ OCR 转换失败: 输出文件不存在")
            return False
            
    except Exception as e:
        print(f"❌ OCR 转换过程中出现错误: {e}")
        return False

def main():
    print("=" * 60)
    print("OCR 功能测试")
    print("=" * 60)
    
    # 测试依赖
    deps_ok = test_ocr_dependencies()
    
    if not deps_ok:
        print("\n❌ OCR 依赖测试失败")
        print("\n💡 安装建议:")
        print("  chmod +x epub_converter/install_ocr_deps.sh")
        print("  ./epub_converter/install_ocr_deps.sh")
        return
    
    # 测试转换功能
    conversion_ok = test_ocr_conversion()
    
    print("\n" + "=" * 60)
    
    if deps_ok and conversion_ok:
        print("🎉 OCR 功能测试通过！")
        print("\n使用方法:")
        print("  # 自动检测模式")
        print("  /usr/bin/python3 epub_converter/simple_pdf_to_epub.py your_file.pdf")
        print("  # 强制 OCR 模式")
        print("  /usr/bin/python3 epub_converter/simple_pdf_to_epub.py your_file.pdf --ocr")
        print("  # 图形界面（勾选 OCR 选项）")
        print("  /usr/bin/python3 epub_converter/simple_gui.py")
    else:
        print("⚠️ OCR 功能测试未完全通过，请检查上述错误信息")

if __name__ == '__main__':
    main()