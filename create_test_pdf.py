#!/usr/bin/env python3
"""
创建一个测试用的 PDF 文件
"""

def create_text_based_pdf():
    """创建一个基于文本的简单 PDF"""
    
    # 使用更简单的方法创建 PDF
    try:
        from reportlab.pdfgen import canvas
        from reportlab.lib.pagesizes import letter
        
        filename = 'test_book.pdf'
        c = canvas.Canvas(filename, pagesize=letter)
        
        # 第一页
        c.drawString(100, 750, "测试电子书")
        c.drawString(100, 720, "第一章：开始")
        c.drawString(100, 690, "这是第一章的内容。")
        c.drawString(100, 660, "我们将在这里介绍基本概念。")
        c.drawString(100, 630, "这个测试文档用来验证 PDF 转 EPUB 的功能。")
        
        c.showPage()  # 新页面
        
        # 第二页
        c.drawString(100, 750, "第二章：进阶内容")
        c.drawString(100, 720, "这是第二章的内容。")
        c.drawString(100, 690, "在这一章中，我们将深入探讨更多细节。")
        c.drawString(100, 660, "包括各种复杂的概念和实际应用。")
        
        c.showPage()  # 新页面
        
        # 第三页
        c.drawString(100, 750, "第三章：总结")
        c.drawString(100, 720, "这是最后一章。")
        c.drawString(100, 690, "我们在这里总结前面学到的所有内容。")
        c.drawString(100, 660, "希望这个转换器能够正常工作！")
        
        c.save()
        print(f"✅ 创建了测试 PDF: {filename}")
        return filename
        
    except ImportError:
        print("⚠️ reportlab 未安装，创建简单的文本文件代替...")
        return create_simple_text_file()

def create_simple_text_file():
    """创建一个简单的文本文件作为测试"""
    filename = 'test_book.txt'
    content = """测试电子书

第一章：开始

这是第一章的内容。
我们将在这里介绍基本概念。
这个测试文档用来验证 PDF 转 EPUB 的功能。

第二章：进阶内容

这是第二章的内容。
在这一章中，我们将深入探讨更多细节。
包括各种复杂的概念和实际应用。

第三章：总结

这是最后一章。
我们在这里总结前面学到的所有内容。
希望这个转换器能够正常工作！
"""
    
    with open(filename, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print(f"✅ 创建了测试文本文件: {filename}")
    print("注意: 这是文本文件，不是 PDF。请使用真实的 PDF 文件进行测试。")
    return filename

if __name__ == '__main__':
    create_text_based_pdf()