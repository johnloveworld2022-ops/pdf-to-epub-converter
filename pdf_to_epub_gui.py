#!/usr/bin/env python3
"""
PDF to EPUB Converter - GUI Version
带图形界面的 PDF 转 EPUB 转换器
"""

import tkinter as tk
from tkinter import filedialog, messagebox, ttk
import threading
import os
import sys
from pathlib import Path

# 导入转换器
try:
    from pdf_to_epub_converter import PDFToEPUBConverter
except ImportError:
    messagebox.showerror("错误", "请确保 pdf_to_epub_converter.py 文件在同一目录下")
    sys.exit(1)

class PDFToEPUBGUI:
    def __init__(self, root):
        self.root = root
        self.root.title("PDF 转 EPUB 转换器")
        self.root.geometry("600x400")
        self.root.resizable(True, True)
        
        # 设置样式
        style = ttk.Style()
        style.theme_use('clam')
        
        self.setup_ui()
        
    def setup_ui(self):
        # 主框架
        main_frame = ttk.Frame(self.root, padding="20")
        main_frame.grid(row=0, column=0, sticky=(tk.W, tk.E, tk.N, tk.S))
        
        # 配置网格权重
        self.root.columnconfigure(0, weight=1)
        self.root.rowconfigure(0, weight=1)
        main_frame.columnconfigure(1, weight=1)
        
        # 标题
        title_label = ttk.Label(main_frame, text="PDF 转 EPUB 转换器", 
                               font=('Arial', 16, 'bold'))
        title_label.grid(row=0, column=0, columnspan=3, pady=(0, 20))
        
        # 输入文件选择
        ttk.Label(main_frame, text="选择 PDF 文件:").grid(row=1, column=0, sticky=tk.W, pady=5)
        
        self.input_var = tk.StringVar()
        input_entry = ttk.Entry(main_frame, textvariable=self.input_var, width=50)
        input_entry.grid(row=1, column=1, sticky=(tk.W, tk.E), padx=(10, 10), pady=5)
        
        input_button = ttk.Button(main_frame, text="浏览...", command=self.select_input_file)
        input_button.grid(row=1, column=2, pady=5)
        
        # 输出文件选择
        ttk.Label(main_frame, text="输出 EPUB 文件:").grid(row=2, column=0, sticky=tk.W, pady=5)
        
        self.output_var = tk.StringVar()
        output_entry = ttk.Entry(main_frame, textvariable=self.output_var, width=50)
        output_entry.grid(row=2, column=1, sticky=(tk.W, tk.E), padx=(10, 10), pady=5)
        
        output_button = ttk.Button(main_frame, text="浏览...", command=self.select_output_file)
        output_button.grid(row=2, column=2, pady=5)
        
        # 选项框架
        options_frame = ttk.LabelFrame(main_frame, text="转换选项", padding="10")
        options_frame.grid(row=3, column=0, columnspan=3, sticky=(tk.W, tk.E), pady=20)
        options_frame.columnconfigure(0, weight=1)
        
        # 详细日志选项
        self.verbose_var = tk.BooleanVar()
        verbose_check = ttk.Checkbutton(options_frame, text="显示详细转换过程", 
                                       variable=self.verbose_var)
        verbose_check.grid(row=0, column=0, sticky=tk.W)
        
        # 提取图像选项
        self.extract_images_var = tk.BooleanVar(value=True)
        images_check = ttk.Checkbutton(options_frame, text="尝试提取图像", 
                                      variable=self.extract_images_var)
        images_check.grid(row=1, column=0, sticky=tk.W)
        
        # 转换按钮
        self.convert_button = ttk.Button(main_frame, text="开始转换", 
                                        command=self.start_conversion,
                                        style='Accent.TButton')
        self.convert_button.grid(row=4, column=0, columnspan=3, pady=20)
        
        # 进度条
        self.progress = ttk.Progressbar(main_frame, mode='indeterminate')
        self.progress.grid(row=5, column=0, columnspan=3, sticky=(tk.W, tk.E), pady=(0, 10))
        
        # 日志文本框
        log_frame = ttk.LabelFrame(main_frame, text="转换日志", padding="5")
        log_frame.grid(row=6, column=0, columnspan=3, sticky=(tk.W, tk.E, tk.N, tk.S), pady=(10, 0))
        log_frame.columnconfigure(0, weight=1)
        log_frame.rowconfigure(0, weight=1)
        main_frame.rowconfigure(6, weight=1)
        
        # 创建文本框和滚动条
        self.log_text = tk.Text(log_frame, height=10, wrap=tk.WORD)
        scrollbar = ttk.Scrollbar(log_frame, orient=tk.VERTICAL, command=self.log_text.yview)
        self.log_text.configure(yscrollcommand=scrollbar.set)
        
        self.log_text.grid(row=0, column=0, sticky=(tk.W, tk.E, tk.N, tk.S))
        scrollbar.grid(row=0, column=1, sticky=(tk.N, tk.S))
        
        # 状态栏
        self.status_var = tk.StringVar(value="就绪")
        status_bar = ttk.Label(main_frame, textvariable=self.status_var, 
                              relief=tk.SUNKEN, anchor=tk.W)
        status_bar.grid(row=7, column=0, columnspan=3, sticky=(tk.W, tk.E), pady=(10, 0))
        
    def select_input_file(self):
        """选择输入 PDF 文件"""
        filename = filedialog.askopenfilename(
            title="选择 PDF 文件",
            filetypes=[("PDF files", "*.pdf"), ("All files", "*.*")]
        )
        if filename:
            self.input_var.set(filename)
            # 自动设置输出文件名
            if not self.output_var.get():
                output_path = Path(filename).with_suffix('.epub')
                self.output_var.set(str(output_path))
    
    def select_output_file(self):
        """选择输出 EPUB 文件"""
        filename = filedialog.asksaveasfilename(
            title="保存 EPUB 文件",
            defaultextension=".epub",
            filetypes=[("EPUB files", "*.epub"), ("All files", "*.*")]
        )
        if filename:
            self.output_var.set(filename)
    
    def log_message(self, message):
        """在日志文本框中添加消息"""
        self.log_text.insert(tk.END, message + "\n")
        self.log_text.see(tk.END)
        self.root.update_idletasks()
    
    def start_conversion(self):
        """开始转换过程"""
        input_file = self.input_var.get().strip()
        output_file = self.output_var.get().strip()
        
        # 验证输入
        if not input_file:
            messagebox.showerror("错误", "请选择输入的 PDF 文件")
            return
        
        if not os.path.exists(input_file):
            messagebox.showerror("错误", "输入的 PDF 文件不存在")
            return
        
        if not output_file:
            messagebox.showerror("错误", "请指定输出的 EPUB 文件路径")
            return
        
        # 禁用转换按钮，启动进度条
        self.convert_button.config(state='disabled')
        self.progress.start()
        self.status_var.set("正在转换...")
        
        # 清空日志
        self.log_text.delete(1.0, tk.END)
        
        # 在新线程中执行转换
        thread = threading.Thread(target=self.convert_file, 
                                 args=(input_file, output_file))
        thread.daemon = True
        thread.start()
    
    def convert_file(self, input_file, output_file):
        """在后台线程中执行文件转换"""
        try:
            self.log_message(f"开始转换: {input_file}")
            self.log_message(f"输出文件: {output_file}")
            
            # 创建转换器
            converter = PDFToEPUBConverter(input_file, output_file)
            
            # 设置日志回调（如果需要的话）
            if self.verbose_var.get():
                self.log_message("详细模式已启用")
            
            # 执行转换
            result_file = converter.convert()
            
            # 转换完成
            self.root.after(0, self.conversion_completed, result_file, None)
            
        except Exception as e:
            # 转换失败
            self.root.after(0, self.conversion_completed, None, str(e))
    
    def conversion_completed(self, result_file, error):
        """转换完成后的处理"""
        # 停止进度条，启用转换按钮
        self.progress.stop()
        self.convert_button.config(state='normal')
        
        if error:
            self.status_var.set("转换失败")
            self.log_message(f"❌ 转换失败: {error}")
            messagebox.showerror("转换失败", f"转换过程中出现错误:\n{error}")
        else:
            self.status_var.set("转换完成")
            self.log_message(f"✅ 转换成功!")
            self.log_message(f"输出文件: {result_file}")
            
            # 询问是否打开输出文件夹
            if messagebox.askyesno("转换完成", 
                                  f"转换成功!\n\n输出文件: {result_file}\n\n是否打开文件所在文件夹?"):
                try:
                    if sys.platform == "win32":
                        os.startfile(os.path.dirname(result_file))
                    elif sys.platform == "darwin":  # macOS
                        os.system(f"open '{os.path.dirname(result_file)}'")
                    else:  # Linux
                        os.system(f"xdg-open '{os.path.dirname(result_file)}'")
                except Exception as e:
                    self.log_message(f"无法打开文件夹: {e}")

def main():
    # 检查依赖
    try:
        import PyPDF2
        import pdfplumber
        from ebooklib import epub
        from PIL import Image
    except ImportError as e:
        root = tk.Tk()
        root.withdraw()  # 隐藏主窗口
        messagebox.showerror("缺少依赖", 
                           f"缺少必要的库: {e}\n\n"
                           "请运行以下命令安装依赖:\n"
                           "pip install PyPDF2 ebooklib Pillow pdfplumber\n\n"
                           "或者运行 install_dependencies.sh 脚本")
        return
    
    # 创建主窗口
    root = tk.Tk()
    app = PDFToEPUBGUI(root)
    
    # 设置窗口图标（如果有的话）
    try:
        # 这里可以设置应用图标
        # root.iconbitmap('icon.ico')
        pass
    except:
        pass
    
    # 运行应用
    root.mainloop()

if __name__ == '__main__':
    main()