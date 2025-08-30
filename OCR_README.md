# OCR 功能使用指南

现在 PDF 转 EPUB 转换器支持 OCR（光学字符识别）功能，可以处理扫描版 PDF！

## 🚀 快速开始

### 1. 安装 OCR 依赖

```bash
chmod +x epub_converter/install_ocr_deps.sh
./epub_converter/install_ocr_deps.sh
```

这个脚本会自动安装：
- Tesseract OCR 引擎
- 中文语言包
- Python OCR 库（pytesseract, Pillow）

### 2. 测试 OCR 功能

```bash
/usr/bin/python3 epub_converter/test_ocr.py
```

### 3. 使用 OCR 转换

#### 命令行使用：

```bash
# 自动检测模式（推荐）
# 先尝试常规文本提取，失败后自动使用 OCR
/usr/bin/python3 epub_converter/simple_pdf_to_epub.py scanned.pdf

# 强制 OCR 模式
/usr/bin/python3 epub_converter/simple_pdf_to_epub.py scanned.pdf --ocr

# 详细模式 + OCR
/usr/bin/python3 epub_converter/simple_pdf_to_epub.py scanned.pdf --ocr --verbose
```

#### 图形界面使用：

```bash
/usr/bin/python3 epub_converter/simple_gui.py
```

在图形界面中：
1. 选择 PDF 文件
2. 勾选"使用 OCR 处理扫描版 PDF"选项
3. 点击"开始转换"

## 📋 支持的功能

### OCR 语言支持
- **中文简体** (chi_sim)
- **英文** (eng)
- **自动语言检测**

### 智能处理模式
1. **自动检测模式**：先尝试常规文本提取，失败后自动使用 OCR
2. **强制 OCR 模式**：直接使用 OCR 处理所有页面
3. **混合语言识别**：支持中英文混合文档

### OCR 优化
- 提高图像分辨率以改善识别效果
- 智能文本清理和错误修正
- 过滤噪声和无效内容

## 🔧 故障排除

### 常见问题

#### 1. "tesseract: command not found"
```bash
# 安装 Tesseract
brew install tesseract
```

#### 2. "No module named 'pytesseract'"
```bash
# 安装 Python 库
/usr/bin/python3 -m pip install --user pytesseract Pillow
```

#### 3. 中文识别效果不好
```bash
# 安装中文语言包
brew install tesseract-lang

# 检查是否安装成功
tesseract --list-langs | grep chi
```

#### 4. OCR 速度慢
- OCR 处理比常规文本提取慢很多，这是正常的
- 可以先用小文件测试
- 考虑只对确实需要 OCR 的文件使用此功能

### 性能优化建议

1. **文件预处理**：
   - 确保 PDF 图像清晰
   - 避免倾斜或模糊的扫描件

2. **选择合适的模式**：
   - 文本型 PDF：使用默认模式
   - 扫描版 PDF：使用 OCR 模式
   - 混合 PDF：使用自动检测模式

3. **批量处理**：
   - 对于大量文件，考虑分批处理
   - 使用详细模式监控进度

## 📊 OCR 质量评估

### 适合 OCR 的 PDF：
- ✅ 清晰的扫描文档
- ✅ 标准字体的文本
- ✅ 良好的对比度
- ✅ 正确的页面方向

### 不适合 OCR 的 PDF：
- ❌ 手写文档
- ❌ 模糊或低分辨率图像
- ❌ 复杂的版面布局
- ❌ 艺术字体或装饰性文字

## 🎯 使用建议

1. **首次使用**：先用测试文件验证 OCR 功能
2. **文档类型**：根据 PDF 类型选择合适的处理模式
3. **质量检查**：转换后检查 EPUB 内容质量
4. **性能考虑**：OCR 处理时间较长，请耐心等待

## 📝 更新日志

### v2.0.0 - OCR 支持
- ✅ 添加 Tesseract OCR 集成
- ✅ 支持中英文混合识别
- ✅ 自动检测扫描版 PDF
- ✅ 智能文本清理和优化
- ✅ 图形界面 OCR 选项
- ✅ 完整的依赖安装脚本

现在您可以处理各种类型的 PDF 文件了！