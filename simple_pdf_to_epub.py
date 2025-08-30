#!/usr/bin/env python3
"""
简化版 PDF 转 EPUB 转换器
使用更可靠的方法进行转换
"""

import os
import sys
import argparse
import logging
from pathlib import Path
import re
from typing import List, Dict, Optional
import zipfile
import uuid
from datetime import datetime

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

try:
    import pytesseract
    from PIL import Image
    import io
    # 设置 tesseract 路径（Apple Silicon Mac）
    if os.path.exists('/opt/homebrew/bin/tesseract'):
        pytesseract.pytesseract.tesseract_cmd = '/opt/homebrew/bin/tesseract'
    elif os.path.exists('/usr/local/bin/tesseract'):
        pytesseract.pytesseract.tesseract_cmd = '/usr/local/bin/tesseract'
    OCR_AVAILABLE = True
except ImportError:
    OCR_AVAILABLE = False

# 设置日志
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

class SimplePDFToEPUBConverter:
    def __init__(self, pdf_path: str, output_path: Optional[str] = None, use_ocr: bool = False):
        self.pdf_path = Path(pdf_path)
        if not self.pdf_path.exists():
            raise FileNotFoundError(f"PDF 文件不存在: {pdf_path}")
        
        if output_path:
            self.output_path = Path(output_path)
        else:
            self.output_path = self.pdf_path.with_suffix('.epub')
        
        self.book_id = str(uuid.uuid4())
        self.pages_content = []
        self.use_ocr = use_ocr
        
        # 检查 OCR 依赖
        if use_ocr and not OCR_AVAILABLE:
            raise RuntimeError("OCR 功能需要安装 pytesseract 和 Pillow。请运行: pip install pytesseract Pillow")
        
    def extract_text_with_pymupdf(self) -> List[Dict]:
        """使用 PyMuPDF 提取文本"""
        logger.info("使用 PyMuPDF 提取文本...")
        pages_content = []
        
        try:
            doc = fitz.open(str(self.pdf_path))
            
            for page_num in range(len(doc)):
                page = doc[page_num]
                
                # 尝试不同的文本提取方法
                text = page.get_text()
                
                # 如果文本为空或看起来有编码问题，尝试其他方法
                if not text.strip() or self.has_encoding_issues(text):
                    # 尝试使用不同的文本提取选项
                    text = page.get_text("text")
                    if not text.strip() or self.has_encoding_issues(text):
                        # 尝试提取文本块
                        blocks = page.get_text("dict")
                        text = self.extract_text_from_blocks(blocks)
                
                if text and text.strip():
                    # 清理文本
                    text = self.clean_text(text)
                    # 再次检查是否有有效内容
                    if len(text.strip()) > 5:  # 至少要有5个字符
                        pages_content.append({
                            'page_num': page_num + 1,
                            'text': text,
                            'title': self.extract_title_from_page(text, page_num + 1)
                        })
                        logger.info(f"已处理第 {page_num + 1} 页")
                    else:
                        logger.warning(f"第 {page_num + 1} 页文本内容太少，跳过")
                else:
                    logger.warning(f"第 {page_num + 1} 页无法提取文本")
            
            doc.close()
            
        except Exception as e:
            logger.error(f"PyMuPDF 提取失败: {e}")
            raise
        
        return pages_content
    
    def has_encoding_issues(self, text: str) -> bool:
        """检查文本是否有编码问题"""
        if not text:
            return True
        
        # 检查是否包含大量乱码字符
        weird_chars = sum(1 for c in text if ord(c) > 65535 or (ord(c) < 32 and c not in '\n\r\t'))
        return weird_chars > len(text) * 0.3  # 如果超过30%是奇怪字符，认为有编码问题
    
    def extract_text_from_blocks(self, blocks_dict: dict) -> str:
        """从文本块字典中提取文本"""
        text_parts = []
        
        try:
            if 'blocks' in blocks_dict:
                for block in blocks_dict['blocks']:
                    if 'lines' in block:
                        for line in block['lines']:
                            if 'spans' in line:
                                line_text = ''
                                for span in line['spans']:
                                    if 'text' in span:
                                        line_text += span['text']
                                if line_text.strip():
                                    text_parts.append(line_text)
        except Exception as e:
            logger.warning(f"从文本块提取文本失败: {e}")
        
        return '\n'.join(text_parts)
    
    def extract_text_with_ocr(self) -> List[Dict]:
        """使用 OCR 从 PDF 图像中提取文本"""
        logger.info("使用 OCR 提取文本...")
        pages_content = []
        
        if not OCR_AVAILABLE:
            raise RuntimeError("OCR 功能不可用，请安装 pytesseract 和 Pillow")
        
        try:
            doc = fitz.open(str(self.pdf_path))
            
            for page_num in range(len(doc)):
                page = doc[page_num]
                logger.info(f"正在 OCR 处理第 {page_num + 1} 页...")
                
                # 将页面转换为图像
                mat = fitz.Matrix(2.0, 2.0)  # 提高分辨率以改善 OCR 效果
                pix = page.get_pixmap(matrix=mat)
                img_data = pix.tobytes("png")
                
                # 使用 PIL 打开图像
                image = Image.open(io.BytesIO(img_data))
                
                # 使用 Tesseract 进行 OCR
                try:
                    # 简化的OCR配置，避免引号问题
                    custom_config = r'--oem 3 --psm 6'
                    
                    # 尝试中英文混合识别
                    text = pytesseract.image_to_string(image, lang='chi_sim+eng', config=custom_config)
                    
                    # 如果中文识别失败，尝试只用英文
                    if not text.strip() or len(text.strip()) < 10:
                        text = pytesseract.image_to_string(image, lang='eng', config=custom_config)
                    
                    # 如果还是失败，尝试自动语言检测
                    if not text.strip() or len(text.strip()) < 5:
                        text = pytesseract.image_to_string(image)
                    
                except Exception as ocr_error:
                    logger.warning(f"第 {page_num + 1} 页 OCR 失败: {ocr_error}")
                    text = ""
                
                if text and text.strip():
                    # 清理 OCR 文本
                    text = self.clean_ocr_text(text)
                    if len(text.strip()) > 10:  # OCR 文本需要更多字符才认为有效
                        pages_content.append({
                            'page_num': page_num + 1,
                            'text': text,
                            'title': self.extract_title_from_page(text, page_num + 1)
                        })
                        logger.info(f"已完成第 {page_num + 1} 页 OCR 处理")
                    else:
                        logger.warning(f"第 {page_num + 1} 页 OCR 结果太少，跳过")
                else:
                    logger.warning(f"第 {page_num + 1} 页 OCR 无结果")
            
            doc.close()
            
        except Exception as e:
            logger.error(f"OCR 处理失败: {e}")
            raise
        
        return pages_content
    
    def clean_ocr_text(self, text: str) -> str:
        """清理 OCR 识别的文本"""
        if not text:
            return ""
        
        # OCR 特有的清理
        # 移除常见的 OCR 错误字符
        text = re.sub(r'[|\\]', '', text)  # 移除常见的误识别字符
        text = re.sub(r'\s+', ' ', text)   # 规范化空白字符
        text = re.sub(r'^\s*\d+\s*$', '', text, flags=re.MULTILINE)  # 移除单独的页码
        
        # 修复常见的 OCR 错误
        text = text.replace('rn', 'm')  # 常见的 OCR 错误
        text = text.replace('|', 'l')   # 竖线误识别为 l
        text = text.replace('0', 'O')   # 在某些上下文中修复数字0和字母O的混淆
        
        # 移除过短的行（可能是噪声）
        lines = text.split('\n')
        cleaned_lines = []
        for line in lines:
            line = line.strip()
            if len(line) > 2:  # 只保留长度大于2的行
                cleaned_lines.append(line)
        
        text = '\n'.join(cleaned_lines)
        
        # 规范化段落
        text = re.sub(r'\n\s*\n', '\n\n', text)
        
        return text.strip()
    
    def extract_text_with_pypdf2(self) -> List[Dict]:
        """使用 PyPDF2 提取文本"""
        logger.info("使用 PyPDF2 提取文本...")
        pages_content = []
        
        try:
            with open(self.pdf_path, 'rb') as file:
                pdf_reader = PyPDF2.PdfReader(file)
                
                for page_num, page in enumerate(pdf_reader.pages, 1):
                    try:
                        text = page.extract_text()
                        
                        # 检查文本质量
                        if text and text.strip() and len(text.strip()) > 5:
                            text = self.clean_text(text)
                            # 再次检查清理后的文本
                            if text.strip():
                                pages_content.append({
                                    'page_num': page_num,
                                    'text': text,
                                    'title': self.extract_title_from_page(text, page_num)
                                })
                                logger.info(f"已处理第 {page_num} 页")
                            else:
                                logger.warning(f"第 {page_num} 页清理后无有效文本")
                        else:
                            logger.warning(f"第 {page_num} 页文本内容不足")
                    except Exception as e:
                        logger.warning(f"第 {page_num} 页处理失败: {e}")
                        continue
                        
        except Exception as e:
            logger.error(f"PyPDF2 提取失败: {e}")
            raise
        
        return pages_content
    
    def extract_text_from_pdf(self) -> List[Dict]:
        """从 PDF 中提取文本内容"""
        pages_content = []
        
        # 如果强制使用 OCR
        if self.use_ocr:
            if OCR_AVAILABLE and PYMUPDF_AVAILABLE:
                return self.extract_text_with_ocr()
            else:
                raise RuntimeError("OCR 功能需要安装 PyMuPDF, pytesseract 和 Pillow")
        
        # 首先尝试常规文本提取
        if PYMUPDF_AVAILABLE:
            try:
                pages_content = self.extract_text_with_pymupdf()
                if pages_content:
                    logger.info("使用常规方法成功提取文本")
                    return pages_content
                else:
                    logger.warning("常规方法未提取到文本")
            except Exception as e:
                logger.warning(f"PyMuPDF 失败: {e}")
        
        if PYPDF2_AVAILABLE and not pages_content:
            try:
                pages_content = self.extract_text_with_pypdf2()
                if pages_content:
                    logger.info("使用 PyPDF2 成功提取文本")
                    return pages_content
                else:
                    logger.warning("PyPDF2 未提取到文本")
            except Exception as e:
                logger.warning(f"PyPDF2 失败: {e}")
        
        # 如果常规方法都失败了，且 OCR 可用，自动尝试 OCR
        if not pages_content and OCR_AVAILABLE and PYMUPDF_AVAILABLE:
            logger.info("常规文本提取失败，自动尝试 OCR...")
            try:
                pages_content = self.extract_text_with_ocr()
                if pages_content:
                    logger.info("OCR 成功提取文本")
                    return pages_content
            except Exception as e:
                logger.error(f"OCR 处理失败: {e}")
        
        if not pages_content:
            if not OCR_AVAILABLE:
                raise ValueError("无法从 PDF 中提取任何文本内容。这可能是扫描版 PDF，请安装 OCR 依赖：pip install pytesseract Pillow")
            else:
                raise ValueError("无法从 PDF 中提取任何文本内容")
        
        return pages_content
    
    def clean_text(self, text: str) -> str:
        """清理和格式化文本"""
        if not text:
            return ""
        
        # 尝试修复常见的编码问题
        try:
            # 如果文本看起来像是编码错误，尝试修复
            if self.has_encoding_issues(text):
                # 尝试不同的编码修复方法
                text = self.fix_encoding_issues(text)
        except Exception as e:
            logger.warning(f"编码修复失败: {e}")
        
        # 移除多余的空白字符
        text = re.sub(r'\s+', ' ', text)
        # 移除页眉页脚常见模式
        text = re.sub(r'^\d+\s*$', '', text, flags=re.MULTILINE)
        # 修复断行
        text = re.sub(r'(\w)-\s*\n(\w)', r'\1\2', text)
        # 规范化段落
        text = re.sub(r'\n\s*\n', '\n\n', text)
        
        # 移除控制字符，但保留换行和制表符
        text = ''.join(char for char in text if ord(char) >= 32 or char in '\n\r\t')
        
        return text.strip()
    
    def fix_encoding_issues(self, text: str) -> str:
        """尝试修复编码问题"""
        try:
            # 尝试将文本重新编码
            # 这是一个简单的修复方法，可能不适用于所有情况
            if isinstance(text, str):
                # 尝试通过 latin-1 重新解码
                try:
                    fixed_text = text.encode('latin-1').decode('utf-8')
                    return fixed_text
                except (UnicodeDecodeError, UnicodeEncodeError):
                    pass
                
                # 如果上面的方法失败，尝试其他编码
                encodings = ['utf-8', 'gbk', 'gb2312', 'big5']
                for encoding in encodings:
                    try:
                        fixed_text = text.encode('latin-1').decode(encoding)
                        return fixed_text
                    except (UnicodeDecodeError, UnicodeEncodeError):
                        continue
        except Exception:
            pass
        
        return text
    
    def extract_title_from_page(self, text: str, page_num: int) -> str:
        """从页面文本中提取标题"""
        lines = text.split('\n')
        
        # 查找可能的标题
        for line in lines[:3]:  # 只检查前3行
            line = line.strip()
            if line and len(line) < 80 and not line.isdigit():
                # 检查是否像标题
                if line[0].isupper() and not line.endswith('.'):
                    return line
        
        return f"第 {page_num} 页"
    
    def create_epub_structure(self) -> Dict:
        """创建 EPUB 文件结构"""
        book_title = self.pdf_path.stem.replace('_', ' ').replace('-', ' ').title()
        
        # EPUB 基本结构
        epub_structure = {
            'mimetype': 'application/epub+zip',
            'META-INF/container.xml': '''<?xml version="1.0" encoding="UTF-8"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
    <rootfiles>
        <rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/>
    </rootfiles>
</container>''',
            'OEBPS/content.opf': self.create_content_opf(book_title),
            'OEBPS/toc.ncx': self.create_toc_ncx(book_title),
            'OEBPS/stylesheet.css': '''
body {
    font-family: serif;
    line-height: 1.6;
    margin: 2em;
    color: #333;
}

h1 {
    color: #333;
    border-bottom: 2px solid #333;
    padding-bottom: 0.5em;
    margin-bottom: 1em;
}

h2 {
    color: #666;
    margin-top: 2em;
    margin-bottom: 1em;
}

p {
    margin: 1em 0;
    text-indent: 2em;
    text-align: justify;
}

.chapter-title {
    text-align: center;
    font-size: 1.5em;
    margin: 2em 0;
}
'''
        }
        
        return epub_structure
    
    def create_content_opf(self, book_title: str) -> str:
        """创建 content.opf 文件"""
        manifest_items = []
        spine_items = []
        
        # 添加样式表
        manifest_items.append('<item id="stylesheet" href="stylesheet.css" media-type="text/css"/>')
        
        # 添加章节文件
        for i, page_data in enumerate(self.pages_content, 1):
            chapter_id = f"chapter{i}"
            chapter_file = f"chapter{i}.xhtml"
            manifest_items.append(f'<item id="{chapter_id}" href="{chapter_file}" media-type="application/xhtml+xml"/>')
            spine_items.append(f'<itemref idref="{chapter_id}"/>')
        
        manifest = '\n        '.join(manifest_items)
        spine = '\n        '.join(spine_items)
        
        return f'''<?xml version="1.0" encoding="UTF-8"?>
<package version="2.0" xmlns="http://www.idpf.org/2007/opf" unique-identifier="bookid">
    <metadata xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:opf="http://www.idpf.org/2007/opf">
        <dc:title>{book_title}</dc:title>
        <dc:creator>PDF转换器</dc:creator>
        <dc:identifier id="bookid">{self.book_id}</dc:identifier>
        <dc:language>zh-CN</dc:language>
        <dc:date>{datetime.now().strftime('%Y-%m-%d')}</dc:date>
        <meta name="cover" content="cover"/>
    </metadata>
    <manifest>
        <item id="ncx" href="toc.ncx" media-type="application/x-dtbncx+xml"/>
        {manifest}
    </manifest>
    <spine toc="ncx">
        {spine}
    </spine>
</package>'''
    
    def create_toc_ncx(self, book_title: str) -> str:
        """创建 toc.ncx 文件"""
        nav_points = []
        
        for i, page_data in enumerate(self.pages_content, 1):
            nav_points.append(f'''
        <navPoint id="navpoint-{i}" playOrder="{i}">
            <navLabel>
                <text>{page_data['title']}</text>
            </navLabel>
            <content src="chapter{i}.xhtml"/>
        </navPoint>''')
        
        nav_map = ''.join(nav_points)
        
        return f'''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE ncx PUBLIC "-//NISO//DTD ncx 2005-1//EN" "http://www.daisy.org/z3986/2005/ncx-2005-1.dtd">
<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1">
    <head>
        <meta name="dtb:uid" content="{self.book_id}"/>
        <meta name="dtb:depth" content="1"/>
        <meta name="dtb:totalPageCount" content="0"/>
        <meta name="dtb:maxPageNumber" content="0"/>
    </head>
    <docTitle>
        <text>{book_title}</text>
    </docTitle>
    <navMap>{nav_map}
    </navMap>
</ncx>'''
    
    def create_chapter_xhtml(self, page_data: Dict, chapter_num: int) -> str:
        """创建章节 XHTML 文件"""
        content = page_data['text']
        title = page_data['title']
        
        # 将文本转换为段落
        paragraphs = content.split('\n\n')
        html_paragraphs = []
        
        for para in paragraphs:
            para = para.strip()
            if para:
                # 转义 HTML 特殊字符
                para = para.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')
                html_paragraphs.append(f'        <p>{para}</p>')
        
        paragraphs_html = '\n'.join(html_paragraphs)
        
        return f'''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.1//EN" "http://www.w3.org/TR/xhtml11/DTD/xhtml11.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
    <title>{title}</title>
    <link rel="stylesheet" type="text/css" href="stylesheet.css"/>
</head>
<body>
    <div class="chapter">
        <h1 class="chapter-title">{title}</h1>
{paragraphs_html}
    </div>
</body>
</html>'''
    
    def create_epub_file(self):
        """创建 EPUB 文件"""
        logger.info(f"创建 EPUB 文件: {self.output_path}")
        
        # 创建 EPUB 结构
        epub_structure = self.create_epub_structure()
        
        # 创建 ZIP 文件（EPUB 本质上是 ZIP 文件）
        with zipfile.ZipFile(self.output_path, 'w', zipfile.ZIP_DEFLATED) as epub_zip:
            # 添加 mimetype（必须是第一个文件，且不压缩）
            epub_zip.writestr('mimetype', epub_structure['mimetype'], compress_type=zipfile.ZIP_STORED)
            
            # 添加其他文件
            for file_path, content in epub_structure.items():
                if file_path != 'mimetype':
                    epub_zip.writestr(file_path, content)
            
            # 添加章节文件
            for i, page_data in enumerate(self.pages_content, 1):
                chapter_content = self.create_chapter_xhtml(page_data, i)
                epub_zip.writestr(f'OEBPS/chapter{i}.xhtml', chapter_content)
        
        logger.info(f"EPUB 文件创建完成: {self.output_path}")
    
    def convert(self) -> str:
        """执行转换"""
        logger.info(f"开始转换 {self.pdf_path} 到 {self.output_path}")
        
        try:
            # 1. 提取文本
            self.pages_content = self.extract_text_from_pdf()
            if not self.pages_content:
                raise ValueError("无法从 PDF 中提取任何文本内容")
            
            logger.info(f"成功提取了 {len(self.pages_content)} 页内容")
            
            # 2. 创建 EPUB 文件
            self.create_epub_file()
            
            logger.info(f"转换完成！输出文件: {self.output_path}")
            return str(self.output_path)
            
        except Exception as e:
            logger.error(f"转换失败: {e}")
            raise

def main():
    parser = argparse.ArgumentParser(description='简化版 PDF 转 EPUB 转换器')
    parser.add_argument('input', help='输入的 PDF 文件路径')
    parser.add_argument('-o', '--output', help='输出的 EPUB 文件路径（可选）')
    parser.add_argument('-v', '--verbose', action='store_true', help='显示详细日志')
    parser.add_argument('--ocr', action='store_true', help='强制使用 OCR 处理扫描版 PDF')
    
    args = parser.parse_args()
    
    if args.verbose:
        logging.getLogger().setLevel(logging.DEBUG)
    
    # 检查依赖
    if not PYMUPDF_AVAILABLE and not PYPDF2_AVAILABLE:
        print("❌ 错误: 需要安装 PyMuPDF 或 PyPDF2")
        print("安装命令:")
        print("  pip install PyMuPDF  # 推荐")
        print("  或")
        print("  pip install PyPDF2")
        sys.exit(1)
    
    try:
        converter = SimplePDFToEPUBConverter(args.input, args.output, use_ocr=args.ocr)
        output_file = converter.convert()
        print(f"✅ 转换成功！输出文件: {output_file}")
        
    except Exception as e:
        print(f"❌ 转换失败: {e}")
        if "OCR" in str(e):
            print("\n💡 提示: 如果这是扫描版 PDF，请安装 OCR 依赖：")
            print("  /usr/bin/python3 -m pip install --user pytesseract Pillow")
            print("  brew install tesseract")
            print("  然后使用 --ocr 参数重试")
        sys.exit(1)

if __name__ == '__main__':
    main()