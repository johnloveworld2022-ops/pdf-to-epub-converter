#!/usr/bin/env python3
"""
PDF to EPUB Converter
一个将 PDF 文件转换为 EPUB 格式的工具

依赖库：
- PyPDF2: 用于读取 PDF 文件
- ebooklib: 用于创建 EPUB 文件
- Pillow: 用于图像处理
- pdfplumber: 用于更好的 PDF 文本提取

安装命令：
pip install PyPDF2 ebooklib Pillow pdfplumber
"""

import os
import sys
import argparse
import logging
from pathlib import Path
import re
from typing import List, Dict, Optional

try:
    import PyPDF2
    import pdfplumber
    from ebooklib import epub
    from PIL import Image
    import io
except ImportError as e:
    print(f"缺少必要的库: {e}")
    print("请运行: pip install PyPDF2 ebooklib Pillow pdfplumber")
    sys.exit(1)

# 设置日志
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

class PDFToEPUBConverter:
    def __init__(self, pdf_path: str, output_path: Optional[str] = None):
        self.pdf_path = Path(pdf_path)
        if not self.pdf_path.exists():
            raise FileNotFoundError(f"PDF 文件不存在: {pdf_path}")
        
        if output_path:
            self.output_path = Path(output_path)
        else:
            self.output_path = self.pdf_path.with_suffix('.epub')
        
        self.book = epub.EpubBook()
        self.chapters = []
        self.images = []
        
    def extract_text_from_pdf(self) -> List[Dict]:
        """从 PDF 中提取文本内容"""
        logger.info("开始提取 PDF 文本...")
        pages_content = []
        
        try:
            with pdfplumber.open(self.pdf_path) as pdf:
                for page_num, page in enumerate(pdf.pages, 1):
                    text = page.extract_text()
                    if text:
                        # 清理文本
                        text = self.clean_text(text)
                        pages_content.append({
                            'page_num': page_num,
                            'text': text,
                            'title': self.extract_title_from_page(text, page_num)
                        })
                        logger.info(f"已处理第 {page_num} 页")
        except Exception as e:
            logger.error(f"使用 pdfplumber 提取文本失败: {e}")
            # 回退到 PyPDF2
            return self.extract_text_with_pypdf2()
        
        return pages_content
    
    def extract_text_with_pypdf2(self) -> List[Dict]:
        """使用 PyPDF2 作为备用方案提取文本"""
        logger.info("使用 PyPDF2 提取文本...")
        pages_content = []
        
        with open(self.pdf_path, 'rb') as file:
            pdf_reader = PyPDF2.PdfReader(file)
            
            for page_num, page in enumerate(pdf_reader.pages, 1):
                text = page.extract_text()
                if text:
                    text = self.clean_text(text)
                    pages_content.append({
                        'page_num': page_num,
                        'text': text,
                        'title': self.extract_title_from_page(text, page_num)
                    })
        
        return pages_content
    
    def clean_text(self, text: str) -> str:
        """清理和格式化文本"""
        # 移除多余的空白字符
        text = re.sub(r'\s+', ' ', text)
        # 移除页眉页脚常见模式
        text = re.sub(r'^\d+\s*$', '', text, flags=re.MULTILINE)
        # 修复断行
        text = re.sub(r'(\w)-\s*\n(\w)', r'\1\2', text)
        # 规范化段落
        text = re.sub(r'\n\s*\n', '\n\n', text)
        
        return text.strip()
    
    def extract_title_from_page(self, text: str, page_num: int) -> str:
        """从页面文本中提取标题"""
        lines = text.split('\n')
        
        # 查找可能的标题（通常是较短的行，且在页面开头）
        for line in lines[:5]:  # 只检查前5行
            line = line.strip()
            if line and len(line) < 100 and not line.isdigit():
                # 检查是否像标题（首字母大写，不以句号结尾等）
                if line[0].isupper() and not line.endswith('.'):
                    return line
        
        return f"第 {page_num} 页"
    
    def extract_images_from_pdf(self) -> List[Dict]:
        """从 PDF 中提取图像（简化版本）"""
        logger.info("开始提取图像...")
        images = []
        
        try:
            with open(self.pdf_path, 'rb') as file:
                pdf_reader = PyPDF2.PdfReader(file)
                
                for page_num, page in enumerate(pdf_reader.pages, 1):
                    if '/XObject' in page['/Resources']:
                        xObject = page['/Resources']['/XObject'].get_object()
                        
                        for obj in xObject:
                            if xObject[obj]['/Subtype'] == '/Image':
                                try:
                                    size = (xObject[obj]['/Width'], xObject[obj]['/Height'])
                                    data = xObject[obj].get_data()
                                    
                                    # 尝试创建图像
                                    if xObject[obj]['/ColorSpace'] == '/DeviceRGB':
                                        mode = "RGB"
                                    else:
                                        mode = "P"
                                    
                                    img = Image.frombytes(mode, size, data)
                                    
                                    # 保存图像信息
                                    img_name = f"image_{page_num}_{len(images)}.png"
                                    img_buffer = io.BytesIO()
                                    img.save(img_buffer, format='PNG')
                                    
                                    images.append({
                                        'name': img_name,
                                        'data': img_buffer.getvalue(),
                                        'page_num': page_num
                                    })
                                    
                                except Exception as e:
                                    logger.warning(f"无法提取第 {page_num} 页的图像: {e}")
                                    continue
        except Exception as e:
            logger.warning(f"图像提取失败: {e}")
        
        logger.info(f"共提取了 {len(images)} 张图像")
        return images
    
    def create_epub_metadata(self):
        """创建 EPUB 元数据"""
        # 从 PDF 文件名生成标题
        title = self.pdf_path.stem.replace('_', ' ').replace('-', ' ').title()
        
        self.book.set_identifier('pdf_to_epub_converter')
        self.book.set_title(title)
        self.book.set_language('zh-CN')
        self.book.add_author('PDF转换器')
        self.book.add_metadata('DC', 'description', f'从 {self.pdf_path.name} 转换而来')
    
    def create_chapters_from_pages(self, pages_content: List[Dict]):
        """从页面内容创建章节"""
        logger.info("创建 EPUB 章节...")
        
        # 可以根据需要调整章节分割策略
        # 这里简单地将每页作为一个章节，或者合并多页为一个章节
        
        current_chapter_content = []
        current_chapter_title = "开始"
        chapter_num = 1
        
        for page_data in pages_content:
            page_text = page_data['text']
            page_title = page_data['title']
            
            # 检查是否应该开始新章节（基于标题模式）
            if self.is_new_chapter(page_text, page_title):
                # 保存当前章节
                if current_chapter_content:
                    self.create_chapter(current_chapter_title, current_chapter_content, chapter_num)
                    chapter_num += 1
                
                # 开始新章节
                current_chapter_title = page_title
                current_chapter_content = [page_text]
            else:
                current_chapter_content.append(page_text)
        
        # 保存最后一个章节
        if current_chapter_content:
            self.create_chapter(current_chapter_title, current_chapter_content, chapter_num)
    
    def is_new_chapter(self, page_text: str, page_title: str) -> bool:
        """判断是否应该开始新章节"""
        # 简单的章节检测逻辑
        chapter_keywords = ['第', '章', 'Chapter', 'CHAPTER', '目录']
        
        for keyword in chapter_keywords:
            if keyword in page_title[:20]:  # 只检查标题前20个字符
                return True
        
        return False
    
    def create_chapter(self, title: str, content_list: List[str], chapter_num: int):
        """创建单个章节"""
        chapter_id = f'chapter_{chapter_num}'
        chapter_file = f'chapter_{chapter_num}.xhtml'
        
        # 合并内容
        content = '\n\n'.join(content_list)
        
        # 创建 HTML 内容
        html_content = f'''<?xml version='1.0' encoding='utf-8'?>
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
    <title>{title}</title>
    <style>
        body {{ font-family: serif; line-height: 1.6; margin: 2em; }}
        h1 {{ color: #333; border-bottom: 2px solid #333; padding-bottom: 0.5em; }}
        p {{ margin: 1em 0; text-indent: 2em; }}
    </style>
</head>
<body>
    <h1>{title}</h1>
    <div>
        {self.format_content_as_html(content)}
    </div>
</body>
</html>'''
        
        chapter = epub.EpubHtml(title=title, file_name=chapter_file, lang='zh-CN')
        chapter.content = html_content
        
        self.book.add_item(chapter)
        self.chapters.append(chapter)
        
        logger.info(f"已创建章节: {title}")
    
    def format_content_as_html(self, content: str) -> str:
        """将文本内容格式化为 HTML"""
        # 将段落转换为 HTML
        paragraphs = content.split('\n\n')
        html_paragraphs = []
        
        for para in paragraphs:
            para = para.strip()
            if para:
                # 转义 HTML 特殊字符
                para = para.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')
                html_paragraphs.append(f'<p>{para}</p>')
        
        return '\n'.join(html_paragraphs)
    
    def add_images_to_epub(self, images: List[Dict]):
        """将图像添加到 EPUB"""
        for img_data in images:
            img_item = epub.EpubImage()
            img_item.file_name = f"images/{img_data['name']}"
            img_item.media_type = 'image/png'
            img_item.content = img_data['data']
            
            self.book.add_item(img_item)
            self.images.append(img_item)
    
    def create_table_of_contents(self):
        """创建目录"""
        self.book.toc = [(epub.Link(chapter.file_name, chapter.title, chapter.id), []) 
                         for chapter in self.chapters]
        
        # 添加导航文件
        self.book.add_item(epub.EpubNcx())
        self.book.add_item(epub.EpubNav())
    
    def create_spine(self):
        """创建书脊（阅读顺序）"""
        self.book.spine = ['nav'] + self.chapters
    
    def convert(self) -> str:
        """执行转换"""
        logger.info(f"开始转换 {self.pdf_path} 到 {self.output_path}")
        
        try:
            # 1. 创建元数据
            self.create_epub_metadata()
            
            # 2. 提取文本
            pages_content = self.extract_text_from_pdf()
            if not pages_content:
                raise ValueError("无法从 PDF 中提取任何文本内容")
            
            # 3. 创建章节
            self.create_chapters_from_pages(pages_content)
            
            # 4. 提取图像（可选）
            try:
                images = self.extract_images_from_pdf()
                if images:
                    self.add_images_to_epub(images)
            except Exception as e:
                logger.warning(f"图像提取失败，继续处理文本: {e}")
            
            # 5. 创建目录和书脊
            self.create_table_of_contents()
            self.create_spine()
            
            # 6. 保存 EPUB 文件
            epub.write_epub(str(self.output_path), self.book, {})
            
            logger.info(f"转换完成！输出文件: {self.output_path}")
            return str(self.output_path)
            
        except Exception as e:
            logger.error(f"转换失败: {e}")
            raise

def main():
    parser = argparse.ArgumentParser(description='PDF 转 EPUB 转换器')
    parser.add_argument('input', help='输入的 PDF 文件路径')
    parser.add_argument('-o', '--output', help='输出的 EPUB 文件路径（可选）')
    parser.add_argument('-v', '--verbose', action='store_true', help='显示详细日志')
    
    args = parser.parse_args()
    
    if args.verbose:
        logging.getLogger().setLevel(logging.DEBUG)
    
    try:
        converter = PDFToEPUBConverter(args.input, args.output)
        output_file = converter.convert()
        print(f"✅ 转换成功！输出文件: {output_file}")
        
    except Exception as e:
        print(f"❌ 转换失败: {e}")
        sys.exit(1)

if __name__ == '__main__':
    main()