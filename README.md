# PDF to EPUB Converter

一个功能强大的 PDF 转 EPUB 转换器，支持多种转换模式和图形界面。

## 功能特点

- 🔄 **多种转换模式**：支持普通 PDF 和扫描版 PDF（OCR）转换
- 🖥️ **图形界面**：提供简洁易用的 GUI 界面
- 📱 **多平台支持**：支持 macOS、Windows 和 Linux
- ⚡ **批量转换**：支持批量处理多个 PDF 文件
- 🎯 **高质量输出**：优化的 EPUB 格式输出

## 快速开始

### 环境要求

- Python 3.7+
- 必要的 Python 包（见 requirements.txt）

### 安装依赖

```bash
pip install -r requirements.txt
```

### 使用方法

#### 1. 图形界面模式（推荐）

```bash
python pdf_to_epub_gui.py
```

#### 2. 命令行模式

```bash
python simple_pdf_to_epub.py input.pdf output.epub
```

#### 3. OCR 模式（处理扫描版 PDF）

```bash
python ocr_pdf_to_epub.py input.pdf output.epub
```

## 项目结构

```
pdf-to-epub-converter/
├── pdf_to_epub_gui.py          # 主要的图形界面程序
├── simple_pdf_to_epub.py       # 简单的命令行转换器
├── ocr_pdf_to_epub.py          # OCR 转换器
├── gui_converter.py            # GUI 转换器
├── requirements.txt            # 依赖包列表
├── README.md                   # 项目说明
└── docs/                       # 文档目录
```

## 贡献

欢迎提交 Issue 和 Pull Request！

## 许可证

MIT License

## 作者

johnloveworld2022@gmail.com