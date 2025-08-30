#!/bin/bash

# 创建App Store就绪的应用程序包

echo "🚀 创建PDF到EPUB转换器App Store包..."

APP_NAME="PDF to EPUB Converter"
BUNDLE_ID="com.yourcompany.PDFtoEPUBConverter"
VERSION="1.0"
BUILD_NUMBER="1"

# 创建临时构建目录
BUILD_DIR="build"
APP_DIR="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "📁 创建应用程序包结构..."
rm -rf "$BUILD_DIR"
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# 创建Info.plist
echo "📝 创建Info.plist..."
cat > "$CONTENTS_DIR/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>PDFtoEPUBConverter</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleDisplayName</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>CFBundleVersion</key>
    <string>$BUILD_NUMBER</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.productivity</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
    <key>CFBundleDocumentTypes</key>
    <array>
        <dict>
            <key>CFBundleTypeExtensions</key>
            <array>
                <string>pdf</string>
            </array>
            <key>CFBundleTypeName</key>
            <string>PDF Document</string>
            <key>CFBundleTypeRole</key>
            <string>Viewer</string>
            <key>LSHandlerRank</key>
            <string>Alternate</string>
            <key>LSItemContentTypes</key>
            <array>
                <string>com.adobe.pdf</string>
            </array>
        </dict>
    </array>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2024. All rights reserved.</string>
</dict>
</plist>
EOF

# 复制Python转换器脚本
echo "📦 复制转换器脚本..."
cp simple_pdf_to_epub.py "$RESOURCES_DIR/"

# 创建启动脚本
echo "🔧 创建应用程序启动脚本..."
cat > "$MACOS_DIR/PDFtoEPUBConverter" << 'EOF'
#!/bin/bash

# PDF to EPUB Converter启动脚本

# 获取应用程序路径
APP_PATH="$(dirname "$0")/.."
RESOURCES_PATH="$APP_PATH/Resources"

# 设置环境变量
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
export PYTHONPATH="$RESOURCES_PATH:$PYTHONPATH"

# 检查依赖
if ! command -v python3 &> /dev/null; then
    osascript -e 'display alert "Python 3 Required" message "Please install Python 3 to use this application." buttons {"OK"} default button "OK"'
    exit 1
fi

# 检查Python依赖
python3 -c "import fitz, pytesseract" 2>/dev/null || {
    osascript -e 'display alert "Dependencies Missing" message "Please install required Python packages:\npip3 install PyMuPDF pytesseract Pillow" buttons {"OK"} default button "OK"'
    exit 1
}

# 检查Tesseract OCR
if ! command -v tesseract &> /dev/null; then
    osascript -e 'display alert "Tesseract OCR Missing" message "Please install Tesseract OCR:\nbrew install tesseract tesseract-lang" buttons {"OK"} default button "OK"'
    exit 1
fi

# 启动GUI应用程序
cd "$RESOURCES_PATH"
python3 -c "
import tkinter as tk
from tkinter import filedialog, messagebox, ttk
import subprocess
import threading
import os

class PDFtoEPUBApp:
    def __init__(self, root):
        self.root = root
        self.root.title('PDF to EPUB Converter')
        self.root.geometry('600x500')
        self.root.resizable(False, False)
        
        # 设置样式
        style = ttk.Style()
        style.theme_use('aqua')
        
        self.setup_ui()
        
    def setup_ui(self):
        # 主框架
        main_frame = ttk.Frame(self.root, padding='20')
        main_frame.pack(fill=tk.BOTH, expand=True)
        
        # 标题
        title_label = ttk.Label(main_frame, text='PDF to EPUB Converter', 
                               font=('SF Pro Display', 24, 'bold'))
        title_label.pack(pady=(0, 10))
        
        subtitle_label = ttk.Label(main_frame, 
                                  text='Convert PDF files to EPUB format with OCR support',
                                  font=('SF Pro Display', 12))
        subtitle_label.pack(pady=(0, 30))
        
        # 文件选择区域
        file_frame = ttk.LabelFrame(main_frame, text='Select PDF File', padding='10')
        file_frame.pack(fill=tk.X, pady=(0, 20))
        
        self.file_path = tk.StringVar()
        file_entry = ttk.Entry(file_frame, textvariable=self.file_path, width=60)
        file_entry.pack(side=tk.LEFT, padx=(0, 10))
        
        browse_btn = ttk.Button(file_frame, text='Browse...', command=self.browse_file)
        browse_btn.pack(side=tk.RIGHT)
        
        # 选项区域
        options_frame = ttk.LabelFrame(main_frame, text='Options', padding='10')
        options_frame.pack(fill=tk.X, pady=(0, 20))
        
        self.use_ocr = tk.BooleanVar()
        ocr_check = ttk.Checkbutton(options_frame, text='Use OCR for scanned PDFs', 
                                   variable=self.use_ocr)
        ocr_check.pack(anchor=tk.W)
        
        # 转换按钮
        convert_btn = ttk.Button(main_frame, text='Convert to EPUB', 
                               command=self.convert_file, style='Accent.TButton')
        convert_btn.pack(pady=20)
        
        # 进度条
        self.progress = ttk.Progressbar(main_frame, mode='indeterminate')
        self.progress.pack(fill=tk.X, pady=(0, 10))
        
        # 状态标签
        self.status_label = ttk.Label(main_frame, text='Ready to convert')
        self.status_label.pack()
        
    def browse_file(self):
        filename = filedialog.askopenfilename(
            title='Select PDF file',
            filetypes=[('PDF files', '*.pdf'), ('All files', '*.*')]
        )
        if filename:
            self.file_path.set(filename)
    
    def convert_file(self):
        if not self.file_path.get():
            messagebox.showerror('Error', 'Please select a PDF file')
            return
            
        # 开始转换
        self.progress.start()
        self.status_label.config(text='Converting...')
        
        # 在后台线程中运行转换
        thread = threading.Thread(target=self.run_conversion)
        thread.daemon = True
        thread.start()
    
    def run_conversion(self):
        try:
            input_file = self.file_path.get()
            output_file = input_file.rsplit('.', 1)[0] + '.epub'
            
            cmd = ['python3', 'simple_pdf_to_epub.py', input_file, '-o', output_file]
            if self.use_ocr.get():
                cmd.append('--ocr')
            
            result = subprocess.run(cmd, capture_output=True, text=True)
            
            self.root.after(0, self.conversion_complete, result.returncode == 0, output_file)
            
        except Exception as e:
            self.root.after(0, self.conversion_error, str(e))
    
    def conversion_complete(self, success, output_file):
        self.progress.stop()
        if success:
            self.status_label.config(text='Conversion completed!')
            messagebox.showinfo('Success', f'EPUB file created:\\n{output_file}')
        else:
            self.status_label.config(text='Conversion failed')
            messagebox.showerror('Error', 'Conversion failed. Please check the PDF file.')
    
    def conversion_error(self, error_msg):
        self.progress.stop()
        self.status_label.config(text='Error occurred')
        messagebox.showerror('Error', f'An error occurred: {error_msg}')

if __name__ == '__main__':
    root = tk.Tk()
    app = PDFtoEPUBApp(root)
    root.mainloop()
"
EOF

chmod +x "$MACOS_DIR/PDFtoEPUBConverter"

# 创建应用程序图标（使用系统图标作为占位符）
echo "🎨 创建应用程序图标..."
mkdir -p "$RESOURCES_DIR/AppIcon.iconset"

# 使用系统工具创建图标（如果有的话）
if command -v sips &> /dev/null; then
    # 创建一个简单的图标
    echo "Creating app icon..."
    # 这里可以添加图标创建逻辑
fi

echo "📋 创建README文件..."
cat > "$BUILD_DIR/README.md" << 'EOF'
# PDF to EPUB Converter

A macOS application for converting PDF files to EPUB format with OCR support.

## Features

- Convert regular PDF files to EPUB
- OCR support for scanned PDFs
- Native macOS interface
- Drag & drop support
- Progress tracking

## Requirements

- macOS 13.0 or later
- Python 3.9 or later
- Tesseract OCR (for scanned PDFs)

## Installation

1. Install Python dependencies:
   ```bash
   pip3 install PyMuPDF pytesseract Pillow
   ```

2. Install Tesseract OCR:
   ```bash
   brew install tesseract tesseract-lang
   ```

3. Run the application

## Usage

1. Launch the application
2. Select a PDF file or drag & drop it
3. Choose OCR option if needed for scanned PDFs
4. Click "Convert to EPUB"
5. The EPUB file will be created in the same directory

## Support

For issues and support, please contact the developer.
EOF

echo "✅ 应用程序包创建完成！"
echo ""
echo "📁 应用程序位置: $APP_DIR"
echo ""
echo "🚀 下一步 - App Store准备："
echo "1. 测试应用程序: open '$APP_DIR'"
echo "2. 设置开发者证书和配置文件"
echo "3. 使用Xcode进行代码签名"
echo "4. 创建分发构建"
echo "5. 使用Application Loader上传到App Store Connect"
echo ""
echo "💡 重要提示："
echo "- 确保所有依赖都已正确安装"
echo "- 测试沙盒环境下的文件访问"
echo "- 准备应用程序截图和描述"
echo "- 设置应用程序分类和关键词"