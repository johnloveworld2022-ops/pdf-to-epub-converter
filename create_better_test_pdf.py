#!/usr/bin/env python3
"""
创建一个更好的测试 PDF 文件，包含正确的中文编码
"""

def create_simple_text_pdf():
    """创建一个简单的文本 PDF，避免编码问题"""
    
    content = """Test PDF Document

Chapter 1: Introduction

This is the first chapter of our test document.
We will introduce basic concepts here.
This test document is used to verify the PDF to EPUB conversion functionality.

Chapter 2: Advanced Content

This is the second chapter.
In this chapter, we will explore more details.
Including various complex concepts and practical applications.

Chapter 3: Summary

This is the final chapter.
We summarize all the content learned before.
Hope this converter works properly!

The End

This is a test PDF file created for testing the PDF to EPUB converter.
It contains English text to avoid encoding issues.
"""
    
    # 写入文本文件
    with open('epub_converter/test_english.txt', 'w', encoding='utf-8') as f:
        f.write(content)
    
    print("✅ 创建了英文测试文本文件: test_english.txt")
    print("注意: 这是文本文件，不是 PDF。")
    print("建议使用在线工具将此文本转换为 PDF，或者使用包含英文文本的 PDF 进行测试。")
    
    return 'test_english.txt'

def create_html_version():
    """创建 HTML 版本，可以打印为 PDF"""
    
    html_content = """<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Test Document</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; line-height: 1.6; }
        h1 { color: #333; border-bottom: 2px solid #333; }
        h2 { color: #666; margin-top: 30px; }
        p { margin: 15px 0; }
    </style>
</head>
<body>
    <h1>Test PDF Document</h1>
    
    <h2>Chapter 1: Introduction</h2>
    <p>This is the first chapter of our test document.</p>
    <p>We will introduce basic concepts here.</p>
    <p>This test document is used to verify the PDF to EPUB conversion functionality.</p>
    
    <h2>Chapter 2: Advanced Content</h2>
    <p>This is the second chapter.</p>
    <p>In this chapter, we will explore more details.</p>
    <p>Including various complex concepts and practical applications.</p>
    
    <h2>Chapter 3: Summary</h2>
    <p>This is the final chapter.</p>
    <p>We summarize all the content learned before.</p>
    <p>Hope this converter works properly!</p>
    
    <h2>The End</h2>
    <p>This is a test PDF file created for testing the PDF to EPUB converter.</p>
    <p>It contains English text to avoid encoding issues.</p>
</body>
</html>"""
    
    with open('epub_converter/test_document.html', 'w', encoding='utf-8') as f:
        f.write(html_content)
    
    print("✅ 创建了 HTML 测试文件: test_document.html")
    print("您可以在浏览器中打开此文件，然后打印为 PDF 进行测试。")
    
    return 'test_document.html'

if __name__ == '__main__':
    create_simple_text_pdf()
    create_html_version()
    
    print("\n📝 使用建议:")
    print("1. 打开 test_document.html 在浏览器中")
    print("2. 使用浏览器的打印功能，选择'保存为 PDF'")
    print("3. 使用生成的 PDF 文件测试转换器")
    print("4. 或者从网上下载一些英文技术文档 PDF 进行测试")