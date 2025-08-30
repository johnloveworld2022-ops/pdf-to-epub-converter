#!/usr/bin/env python3
"""
PDF 转 EPUB 转换器 - 图形界面版本
"""

import tkinter as tk
from tkinter import filedialog, messagebox, ttk
import threading
import os
import sys
from pathlib import Path

# 导入转换器
try:
    from simple_pdf_to_epub import SimplePDFToEPUBConverter
except ImportError:
    messagebox.showerror("错误", "请确保 simple_pdf_to_epub.py 文件在同一目录下")
    sys.exit(1)

class PDFToEPUBGUI:
    def __init__(self, root):
        self.root = root
        self.root.title("PDF 转 EPUB 转换器")
        self.root.geometry("600x500")
        self.root.resizable(True, True)
        
        # 确保窗口在前台显示
        self.root.lift()
        self.root.attributes('-topmost', True)
        self.root.after_idle(self.root.attributes, '-topmost', False)
        
        self.setup_ui()
        
    def setup_ui(self):
        # 主框架
        main_frame = ttk.Frame(self.root, padding="20")
        main_frame.pack(fill=tk.BOTH, expand=True)
        
        # 配置网格权重
        self.root.columnconfigure(0, weight=1)
        self.root.rowconfigure(0, weight=1)
        
        # 标题
        title_label = tk.Label(main_frame, text="PDF 转 EPUB 转换器", 
                              font=('Arial', 18, 'bold'), fg='blue')
        title_label.pack(pady=(0, 20))
        
        # 输入文件选择框架
        input_frame = tk.Frame(main_frame)
        input_frame.pack(fill=tk.X, pady=10)
        
        tk.Label(input_frame, text="选择 PDF 文件:", font=('Arial', 12)).pack(anchor=tk.W)
        
        input_file_frame = tk.Frame(input_frame)
        input_file_frame.pack(fill=tk.X, pady=5)
        
        self.input_var = tk.StringVar()
        input_entry = tk.Entry(input_file_frame, textvariable=self.input_var, font=('Arial', 11))
        input_entry.pack(side=tk.LEFT, fill=tk.X, expand=True, padx=(0, 10))
        
        input_button = tk.Button(input_file_frame, text="浏览...", 
                                command=self.select_input_file, 
                                bg='lightblue', font=('Arial', 11))
        input_button.pack(side=tk.RIGHT)
        
        # 输出文件选择框架
        output_frame = tk.Frame(main_frame)
        output_frame.pack(fill=tk.X, pady=10)
        
        tk.Label(output_frame, text="输出 EPUB 文件:", font=('Arial', 12)).pack(anchor=tk.W)
        
        output_file_frame = tk.Frame(output_frame)
        output_file_frame.pack(fill=tk.X, pady=5)
        
        self.output_var = tk.StringVar()
        output_entry = tk.Entry(output_file_frame, textvariable=self.output_var, font=('Arial', 11))
        output_entry.pack(side=tk.LEFT, fill=tk.X, expand=True, padx=(0, 10))
        
        output_button = tk.Button(output_file_frame, text="浏览...", 
                                 command=self.select_output_file,
                                 bg='lightblue', font=('Arial', 11))
        output_button.pack(side=tk.RIGHT)
        
        # 转换按钮
        self.convert_button = tk.Button(main_frame, text="开始转换", 
                                       command=self.start_conversion,
                                       bg='green', fg='white', 
                                       font=('Arial', 14, 'bold'),
                                       height=2)
        self.convert_button.pack(pady=20)
        
        # 进度条
        self.progress = ttk.Progressbar(main_frame, mode='indeterminate')
        self.progress.pack(fill=tk.X, pady=(0, 10))
        
        # 日志文本框
        log_frame = tk.LabelFrame(main_frame, text="转换日志", font=('Arial', 12))
        log_frame.pack(fill=tk.BOTH, expand=True, pady=(10, 0))
        
        # 创建文本框和滚动条
        text_frame = tk.Frame(log_frame)
        text_frame.pack(fill=tk.BOTH, expand=True, padx=5, pady=5)
        
        self.log_text = tk.Text(text_frame, height=8, wrap=tk.WORD, font=('Courier', 10))
        scrollbar = tk.Scrollbar(text_frame, orient=tk.VERTICAL, command=self.log_text.yview)
        self.log_text.configure(yscrollcommand=scrollbar.set)
        
        self.log_text.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        scrollbar.pack(side=tk.RIGHT, fill=tk.Y)
        
        # 状态栏
        self.status_var = tk.StringVar(value="就绪 - 请选择 PDF 文件开始转换")
        status_bar = tk.Label(main_frame, textvariable=self.status_var, 
                             relief=tk.SUNKEN, anchor=tk.W, 
                             bg='lightgray', font=('Arial', 10))
        status_bar.pack(fill=tk.X, pady=(10, 0))
        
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
            self.root.after(0, self.log_message, f"开始转换: {input_file}")
            self.root.after(0, self.log_message, f"输出文件: {output_file}")
            
            # 创建转换器
            converter = SimplePDFToEPUBConverter(input_file, output_file)
            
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
                    if sys.platform == "darwin":  # macOS
                        os.system(f"open '{os.path.dirname(result_file)}'")
                    elif sys.platform == "win32":  # Windows
                        os.startfile(os.path.dirname(result_file))
                    else:  # Linux
                        os.system(f"xdg-open '{os.path.dirname(result_file)}'")
                except Exception as e:
                    self.log_message(f"无法打开文件夹: {e}")

def main():
    # 检查依赖
    try:
        import fitz
    except ImportError:
        try:
            import PyPDF2
        except ImportError:
            root = tk.Tk()
            root.withdraw()
            messagebox.showerror("缺少依赖", 
                               "缺少必要的库。请运行以下命令安装依赖:\n\n"
                               "/usr/bin/python3 -m pip install --user PyMuPDF\n"
                               "或\n"
                               "/usr/bin/python3 -m pip install --user PyPDF2")
            return
    
    # 创建主窗口
    root = tk.Tk()
    app = PDFToEPUBGUI(root)
    
    # 运行应用
    root.mainloop()

if __name__ == '__main__':
    main()