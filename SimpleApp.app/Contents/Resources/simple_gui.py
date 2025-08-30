#!/usr/bin/env python3
"""
简化版 PDF 转 EPUB 转换器 - 简单图形界面
"""

import tkinter as tk
from tkinter import filedialog, messagebox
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

class SimplePDFToEPUBGUI:
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("PDF 转 EPUB 转换器")
        self.root.geometry("700x600")
        
        # 确保窗口显示在前台
        self.root.lift()
        self.root.attributes('-topmost', True)
        self.root.after_idle(self.root.attributes, '-topmost', False)
        
        self.setup_ui()
        
    def setup_ui(self):
        # 主容器
        main_container = tk.Frame(self.root, bg='white')
        main_container.pack(fill=tk.BOTH, expand=True, padx=20, pady=20)
        
        # 标题
        title = tk.Label(main_container, 
                        text="PDF 转 EPUB 转换器", 
                        font=('Arial', 20, 'bold'), 
                        fg='navy', bg='white')
        title.pack(pady=(0, 30))
        
        # 输入文件区域
        input_section = tk.Frame(main_container, bg='white')
        input_section.pack(fill=tk.X, pady=10)
        
        tk.Label(input_section, 
                text="1. 选择要转换的 PDF 文件:", 
                font=('Arial', 14), bg='white').pack(anchor=tk.W)
        
        input_file_frame = tk.Frame(input_section, bg='white')
        input_file_frame.pack(fill=tk.X, pady=10)
        
        self.input_var = tk.StringVar()
        self.input_entry = tk.Entry(input_file_frame, 
                                   textvariable=self.input_var, 
                                   font=('Arial', 12), 
                                   width=50)
        self.input_entry.pack(side=tk.LEFT, fill=tk.X, expand=True, padx=(0, 10))
        
        self.browse_input_btn = tk.Button(input_file_frame, 
                                         text="浏览 PDF 文件", 
                                         command=self.select_input_file,
                                         bg='lightblue', 
                                         font=('Arial', 12),
                                         width=15)
        self.browse_input_btn.pack(side=tk.RIGHT)
        
        # OCR 选项区域
        ocr_section = tk.Frame(main_container, bg='white')
        ocr_section.pack(fill=tk.X, pady=10)
        
        self.ocr_var = tk.BooleanVar()
        ocr_check = tk.Checkbutton(ocr_section, 
                                  text="使用 OCR 处理扫描版 PDF（需要安装额外依赖）", 
                                  variable=self.ocr_var,
                                  font=('Arial', 12), 
                                  bg='white')
        ocr_check.pack(anchor=tk.W)
        
        # 输出文件区域
        output_section = tk.Frame(main_container, bg='white')
        output_section.pack(fill=tk.X, pady=10)
        
        tk.Label(output_section, 
                text="2. 选择输出位置 (可选，默认与 PDF 同目录):", 
                font=('Arial', 14), bg='white').pack(anchor=tk.W)
        
        output_file_frame = tk.Frame(output_section, bg='white')
        output_file_frame.pack(fill=tk.X, pady=10)
        
        self.output_var = tk.StringVar()
        self.output_entry = tk.Entry(output_file_frame, 
                                    textvariable=self.output_var, 
                                    font=('Arial', 12), 
                                    width=50)
        self.output_entry.pack(side=tk.LEFT, fill=tk.X, expand=True, padx=(0, 10))
        
        self.browse_output_btn = tk.Button(output_file_frame, 
                                          text="选择保存位置", 
                                          command=self.select_output_file,
                                          bg='lightgreen', 
                                          font=('Arial', 12),
                                          width=15)
        self.browse_output_btn.pack(side=tk.RIGHT)
        
        # 转换按钮
        self.convert_btn = tk.Button(main_container, 
                                    text="开始转换", 
                                    command=self.start_conversion,
                                    bg='red', fg='white', 
                                    font=('Arial', 16, 'bold'),
                                    height=2, width=20)
        self.convert_btn.pack(pady=30)
        
        # 状态显示
        self.status_var = tk.StringVar(value="准备就绪 - 请选择 PDF 文件")
        status_label = tk.Label(main_container, 
                               textvariable=self.status_var, 
                               font=('Arial', 12), 
                               fg='blue', bg='white')
        status_label.pack(pady=10)
        
        # 日志区域
        log_frame = tk.LabelFrame(main_container, 
                                 text="转换日志", 
                                 font=('Arial', 12), 
                                 bg='white')
        log_frame.pack(fill=tk.BOTH, expand=True, pady=20)
        
        # 文本框和滚动条
        text_container = tk.Frame(log_frame, bg='white')
        text_container.pack(fill=tk.BOTH, expand=True, padx=10, pady=10)
        
        self.log_text = tk.Text(text_container, 
                               height=10, 
                               font=('Courier', 10), 
                               wrap=tk.WORD,
                               bg='black', fg='green')
        
        scrollbar = tk.Scrollbar(text_container, command=self.log_text.yview)
        self.log_text.configure(yscrollcommand=scrollbar.set)
        
        self.log_text.pack(side=tk.LEFT, fill=tk.BOTH, expand=True)
        scrollbar.pack(side=tk.RIGHT, fill=tk.Y)
        
        # 初始日志消息
        self.log_message("欢迎使用 PDF 转 EPUB 转换器！")
        self.log_message("请选择一个 PDF 文件开始转换。")
        
    def select_input_file(self):
        """选择输入 PDF 文件"""
        filename = filedialog.askopenfilename(
            title="选择 PDF 文件",
            filetypes=[("PDF files", "*.pdf"), ("All files", "*.*")]
        )
        if filename:
            self.input_var.set(filename)
            self.log_message(f"已选择输入文件: {os.path.basename(filename)}")
            
            # 自动设置输出文件名
            if not self.output_var.get():
                output_path = Path(filename).with_suffix('.epub')
                self.output_var.set(str(output_path))
                self.log_message(f"自动设置输出文件: {os.path.basename(str(output_path))}")
    
    def select_output_file(self):
        """选择输出 EPUB 文件"""
        filename = filedialog.asksaveasfilename(
            title="保存 EPUB 文件",
            defaultextension=".epub",
            filetypes=[("EPUB files", "*.epub"), ("All files", "*.*")]
        )
        if filename:
            self.output_var.set(filename)
            self.log_message(f"已设置输出文件: {os.path.basename(filename)}")
    
    def log_message(self, message):
        """在日志文本框中添加消息"""
        self.log_text.insert(tk.END, f"[{self.get_time()}] {message}\n")
        self.log_text.see(tk.END)
        self.root.update_idletasks()
    
    def get_time(self):
        """获取当前时间字符串"""
        from datetime import datetime
        return datetime.now().strftime("%H:%M:%S")
    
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
        
        # 禁用转换按钮
        self.convert_btn.config(state='disabled', text='转换中...')
        self.status_var.set("正在转换，请稍候...")
        
        # 清空日志
        self.log_text.delete(1.0, tk.END)
        self.log_message("开始转换过程...")
        
        # 在新线程中执行转换
        thread = threading.Thread(target=self.convert_file, 
                                 args=(input_file, output_file))
        thread.daemon = True
        thread.start()
    
    def convert_file(self, input_file, output_file):
        """在后台线程中执行文件转换"""
        try:
            self.root.after(0, self.log_message, f"输入文件: {input_file}")
            self.root.after(0, self.log_message, f"输出文件: {output_file}")
            
            # 创建转换器
            use_ocr = self.ocr_var.get()
            converter = SimplePDFToEPUBConverter(input_file, output_file, use_ocr=use_ocr)
            
            if use_ocr:
                self.root.after(0, self.log_message, "已启用 OCR 模式，处理可能需要较长时间...")
            
            # 执行转换
            result_file = converter.convert()
            
            # 转换完成
            self.root.after(0, self.conversion_completed, result_file, None)
            
        except Exception as e:
            # 转换失败
            self.root.after(0, self.conversion_completed, None, str(e))
    
    def conversion_completed(self, result_file, error):
        """转换完成后的处理"""
        # 启用转换按钮
        self.convert_btn.config(state='normal', text='开始转换')
        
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
    
    def run(self):
        """运行应用"""
        self.root.mainloop()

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
    
    # 创建并运行应用
    app = SimplePDFToEPUBGUI()
    app.run()

if __name__ == '__main__':
    main()