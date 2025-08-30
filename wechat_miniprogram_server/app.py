#!/usr/bin/env python3
"""
微信小程序PDF转EPUB转换器后端服务
"""

from flask import Flask, request, jsonify, send_file
from flask_cors import CORS
import os
import uuid
import tempfile
import shutil
from datetime import datetime, timedelta
import threading
import time
import sys

# 导入我们的转换器
sys.path.append('..')
from simple_pdf_to_epub import SimplePDFToEPUBConverter

app = Flask(__name__)
CORS(app)

# 配置
UPLOAD_FOLDER = 'uploads'
OUTPUT_FOLDER = 'outputs'
MAX_FILE_SIZE = 50 * 1024 * 1024  # 50MB
ALLOWED_EXTENSIONS = {'pdf'}
FILE_RETENTION_DAYS = 7  # 文件保留天数

# 确保目录存在
os.makedirs(UPLOAD_FOLDER, exist_ok=True)
os.makedirs(OUTPUT_FOLDER, exist_ok=True)

def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

def cleanup_old_files():
    """清理过期文件"""
    cutoff_time = datetime.now() - timedelta(days=FILE_RETENTION_DAYS)
    
    for folder in [UPLOAD_FOLDER, OUTPUT_FOLDER]:
        for filename in os.listdir(folder):
            file_path = os.path.join(folder, filename)
            if os.path.isfile(file_path):
                file_time = datetime.fromtimestamp(os.path.getctime(file_path))
                if file_time < cutoff_time:
                    try:
                        os.remove(file_path)
                        print(f"删除过期文件: {file_path}")
                    except Exception as e:
                        print(f"删除文件失败: {e}")

def start_cleanup_scheduler():
    """启动文件清理调度器"""
    def cleanup_worker():
        while True:
            cleanup_old_files()
            time.sleep(24 * 60 * 60)  # 每24小时清理一次
    
    cleanup_thread = threading.Thread(target=cleanup_worker, daemon=True)
    cleanup_thread.start()

@app.route('/api/convert', methods=['POST'])
def convert_pdf():
    """PDF转EPUB转换接口"""
    try:
        # 检查文件是否存在
        if 'file' not in request.files:
            return jsonify({
                'success': False,
                'message': '没有上传文件'
            }), 400
        
        file = request.files['file']
        if file.filename == '':
            return jsonify({
                'success': False,
                'message': '没有选择文件'
            }), 400
        
        # 检查文件类型
        if not allowed_file(file.filename):
            return jsonify({
                'success': False,
                'message': '只支持PDF文件'
            }), 400
        
        # 检查文件大小
        file.seek(0, os.SEEK_END)
        file_size = file.tell()
        file.seek(0)
        
        if file_size > MAX_FILE_SIZE:
            return jsonify({
                'success': False,
                'message': f'文件大小超过限制({MAX_FILE_SIZE // 1024 // 1024}MB)'
            }), 400
        
        # 获取转换选项
        use_ocr = request.form.get('useOCR', 'false').lower() == 'true'
        
        # 生成唯一文件名
        file_id = str(uuid.uuid4())
        original_filename = file.filename
        input_filename = f"{file_id}_{original_filename}"
        output_filename = f"{file_id}_{os.path.splitext(original_filename)[0]}.epub"
        
        input_path = os.path.join(UPLOAD_FOLDER, input_filename)
        output_path = os.path.join(OUTPUT_FOLDER, output_filename)
        
        # 保存上传的文件
        file.save(input_path)
        
        # 执行转换
        try:
            converter = SimplePDFToEPUBConverter(
                pdf_path=input_path,
                output_path=output_path,
                use_ocr=use_ocr
            )
            
            result_path = converter.convert()
            
            # 生成下载URL
            download_url = f"{request.url_root}api/download/{output_filename}"
            
            return jsonify({
                'success': True,
                'message': '转换成功',
                'downloadUrl': download_url,
                'fileName': f"{os.path.splitext(original_filename)[0]}.epub",
                'fileId': file_id,
                'useOCR': use_ocr,
                'convertTime': datetime.now().isoformat()
            })
            
        except Exception as e:
            # 清理上传的文件
            if os.path.exists(input_path):
                os.remove(input_path)
            
            return jsonify({
                'success': False,
                'message': f'转换失败: {str(e)}'
            }), 500
    
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'服务器错误: {str(e)}'
        }), 500

@app.route('/api/download/<filename>')
def download_file(filename):
    """文件下载接口"""
    try:
        file_path = os.path.join(OUTPUT_FOLDER, filename)
        
        if not os.path.exists(file_path):
            return jsonify({
                'success': False,
                'message': '文件不存在或已过期'
            }), 404
        
        return send_file(
            file_path,
            as_attachment=True,
            download_name=filename.split('_', 1)[1] if '_' in filename else filename,
            mimetype='application/epub+zip'
        )
    
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'下载失败: {str(e)}'
        }), 500

@app.route('/api/status')
def status():
    """服务状态检查"""
    return jsonify({
        'success': True,
        'message': 'PDF转EPUB转换服务运行正常',
        'timestamp': datetime.now().isoformat(),
        'version': '1.0.0'
    })

@app.route('/api/cleanup', methods=['POST'])
def manual_cleanup():
    """手动清理过期文件"""
    try:
        cleanup_old_files()
        return jsonify({
            'success': True,
            'message': '清理完成'
        })
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'清理失败: {str(e)}'
        }), 500

@app.errorhandler(413)
def too_large(e):
    return jsonify({
        'success': False,
        'message': '文件过大'
    }), 413

@app.errorhandler(404)
def not_found(e):
    return jsonify({
        'success': False,
        'message': '接口不存在'
    }), 404

@app.errorhandler(500)
def internal_error(e):
    return jsonify({
        'success': False,
        'message': '服务器内部错误'
    }), 500

if __name__ == '__main__':
    # 启动文件清理调度器
    start_cleanup_scheduler()
    
    # 设置最大文件大小
    app.config['MAX_CONTENT_LENGTH'] = MAX_FILE_SIZE
    
    print("🚀 PDF转EPUB转换服务启动中...")
    print(f"📁 上传目录: {UPLOAD_FOLDER}")
    print(f"📁 输出目录: {OUTPUT_FOLDER}")
    print(f"📏 最大文件大小: {MAX_FILE_SIZE // 1024 // 1024}MB")
    print(f"🗂️  文件保留天数: {FILE_RETENTION_DAYS}天")
    
    # 启动服务器
    app.run(
        host='0.0.0.0',
        port=5000,
        debug=False,
        threaded=True
    )