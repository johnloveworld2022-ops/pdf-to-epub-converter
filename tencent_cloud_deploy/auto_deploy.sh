#!/bin/bash

# 腾讯云自动部署脚本 - PDF转EPUB转换器

echo "☁️ 腾讯云自动部署开始..."

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 检查参数
if [ $# -lt 3 ]; then
    echo -e "${RED}❌ 使用方法: $0 <服务器IP> <用户名> <密码> [域名]${NC}"
    echo "示例: $0 123.456.789.0 root mypassword pdftoepub.com"
    exit 1
fi

SERVER_IP=$1
USERNAME=$2
PASSWORD=$3
DOMAIN=${4:-""}

echo -e "${BLUE}📋 部署信息:${NC}"
echo "服务器IP: $SERVER_IP"
echo "用户名: $USERNAME"
echo "域名: $DOMAIN"

# 检查SSH连接
echo -e "${YELLOW}🔍 检查服务器连接...${NC}"
sshpass -p "$PASSWORD" ssh -o StrictHostKeyChecking=no "$USERNAME@$SERVER_IP" "echo '连接成功'" || {
    echo -e "${RED}❌ 无法连接到服务器，请检查IP、用户名和密码${NC}"
    exit 1
}

echo -e "${GREEN}✅ 服务器连接正常${NC}"

# 创建部署脚本
cat > deploy_script.sh << 'EOF'
#!/bin/bash

echo "🚀 开始服务器配置..."

# 更新系统
apt update && apt upgrade -y

# 安装必要软件
apt install -y python3 python3-pip python3-venv nginx supervisor git curl

# 安装Tesseract OCR
apt install -y tesseract-ocr tesseract-ocr-chi-sim tesseract-ocr-chi-tra

# 创建应用目录
mkdir -p /opt/pdf-converter
cd /opt/pdf-converter

# 创建Python虚拟环境
python3 -m venv venv
source venv/bin/activate

# 安装Python依赖
pip install Flask==2.3.3 Flask-CORS==4.0.0 PyMuPDF==1.23.8 pytesseract==0.3.10 Pillow==10.0.1 gunicorn==21.2.0

echo "✅ 基础环境配置完成"
EOF

# 上传并执行部署脚本
echo -e "${YELLOW}📦 上传部署脚本...${NC}"
sshpass -p "$PASSWORD" scp deploy_script.sh "$USERNAME@$SERVER_IP:/tmp/"
sshpass -p "$PASSWORD" ssh "$USERNAME@$SERVER_IP" "chmod +x /tmp/deploy_script.sh && /tmp/deploy_script.sh"

# 上传应用代码
echo -e "${YELLOW}📁 上传应用代码...${NC}"
cd ../wechat_miniprogram_server

# 创建临时目录并复制文件
mkdir -p temp_deploy
cp app.py temp_deploy/
cp requirements.txt temp_deploy/
cp ../simple_pdf_to_epub.py temp_deploy/

# 上传文件
sshpass -p "$PASSWORD" scp -r temp_deploy/* "$USERNAME@$SERVER_IP:/opt/pdf-converter/"

# 清理临时文件
rm -rf temp_deploy

# 配置应用服务
cat > app_config.sh << EOF
#!/bin/bash

cd /opt/pdf-converter
source venv/bin/activate

# 创建必要目录
mkdir -p uploads outputs logs

# 创建Gunicorn配置
cat > gunicorn.conf.py << 'EOFGUNICORN'
bind = "0.0.0.0:5000"
workers = 4
worker_class = "sync"
worker_connections = 1000
timeout = 300
keepalive = 2
max_requests = 1000
max_requests_jitter = 100
preload_app = True
daemon = False
user = "root"
group = "root"
tmp_upload_dir = None
logfile = "/opt/pdf-converter/logs/gunicorn.log"
loglevel = "info"
access_log_format = '%(h)s %(l)s %(u)s %(t)s "%(r)s" %(s)s %(b)s "%(f)s" "%(a)s"'
accesslog = "/opt/pdf-converter/logs/access.log"
errorlog = "/opt/pdf-converter/logs/error.log"
EOFGUNICORN

# 创建Supervisor配置
cat > /etc/supervisor/conf.d/pdf-converter.conf << 'EOFSUPERVISOR'
[program:pdf-converter]
command=/opt/pdf-converter/venv/bin/gunicorn -c /opt/pdf-converter/gunicorn.conf.py app:app
directory=/opt/pdf-converter
user=root
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/opt/pdf-converter/logs/supervisor.log
environment=PATH="/opt/pdf-converter/venv/bin"
EOFSUPERVISOR

# 重启Supervisor
supervisorctl reread
supervisorctl update
supervisorctl start pdf-converter

echo "✅ 应用服务配置完成"
EOF

# 上传并执行应用配置
sshpass -p "$PASSWORD" scp app_config.sh "$USERNAME@$SERVER_IP:/tmp/"
sshpass -p "$PASSWORD" ssh "$USERNAME@$SERVER_IP" "chmod +x /tmp/app_config.sh && /tmp/app_config.sh"

# 配置Nginx
if [ -n "$DOMAIN" ]; then
    echo -e "${YELLOW}🌐 配置Nginx和域名...${NC}"
    
    cat > nginx_config.sh << EOF
#!/bin/bash

# 创建Nginx配置
cat > /etc/nginx/sites-available/pdf-converter << 'EOFNGINX'
server {
    listen 80;
    server_name $DOMAIN api.$DOMAIN;
    
    # 重定向到HTTPS
    return 301 https://\$server_name\$request_uri;
}

server {
    listen 443 ssl http2;
    server_name $DOMAIN api.$DOMAIN;
    
    # SSL配置 (需要上传证书文件)
    # ssl_certificate /etc/nginx/ssl/cert.pem;
    # ssl_certificate_key /etc/nginx/ssl/key.pem;
    
    # 临时配置，使用自签名证书
    ssl_certificate /etc/ssl/certs/ssl-cert-snakeoil.pem;
    ssl_certificate_key /etc/ssl/private/ssl-cert-snakeoil.key;
    
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers ECDHE-RSA-AES128-GCM-SHA256:ECDHE-RSA-AES256-GCM-SHA384;
    ssl_prefer_server_ciphers off;
    
    # API代理
    location /api/ {
        proxy_pass http://127.0.0.1:5000/api/;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_read_timeout 300;
        proxy_connect_timeout 300;
        proxy_send_timeout 300;
        client_max_body_size 50M;
    }
    
    # 静态文件
    location / {
        root /var/www/html;
        index index.html;
        try_files \$uri \$uri/ =404;
    }
}
EOFNGINX

# 启用站点
ln -sf /etc/nginx/sites-available/pdf-converter /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default

# 测试配置
nginx -t && systemctl reload nginx

# 创建简单的首页
mkdir -p /var/www/html
cat > /var/www/html/index.html << 'EOFHTML'
<!DOCTYPE html>
<html>
<head>
    <title>PDF转EPUB转换器API</title>
    <meta charset="utf-8">
</head>
<body>
    <h1>PDF转EPUB转换器API服务</h1>
    <p>API服务正在运行中...</p>
    <p><a href="/api/status">检查API状态</a></p>
</body>
</html>
EOFHTML

echo "✅ Nginx配置完成"
EOF

    sshpass -p "$PASSWORD" scp nginx_config.sh "$USERNAME@$SERVER_IP:/tmp/"
    sshpass -p "$PASSWORD" ssh "$USERNAME@$SERVER_IP" "chmod +x /tmp/nginx_config.sh && /tmp/nginx_config.sh"
fi

# 配置防火墙
echo -e "${YELLOW}🔥 配置防火墙...${NC}"
cat > firewall_config.sh << 'EOF'
#!/bin/bash

# 安装UFW防火墙
apt install -y ufw

# 配置防火墙规则
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 5000/tcp

# 启用防火墙
ufw --force enable

echo "✅ 防火墙配置完成"
EOF

sshpass -p "$PASSWORD" scp firewall_config.sh "$USERNAME@$SERVER_IP:/tmp/"
sshpass -p "$PASSWORD" ssh "$USERNAME@$SERVER_IP" "chmod +x /tmp/firewall_config.sh && /tmp/firewall_config.sh"

# 测试服务
echo -e "${YELLOW}🧪 测试服务...${NC}"
sleep 5

# 测试API服务
if sshpass -p "$PASSWORD" ssh "$USERNAME@$SERVER_IP" "curl -s http://localhost:5000/api/status" | grep -q "success"; then
    echo -e "${GREEN}✅ API服务运行正常${NC}"
else
    echo -e "${RED}❌ API服务可能有问题${NC}"
fi

# 清理临时文件
rm -f deploy_script.sh app_config.sh nginx_config.sh firewall_config.sh

echo -e "${GREEN}🎉 部署完成！${NC}"
echo ""
echo -e "${BLUE}📋 部署信息总结:${NC}"
echo "服务器IP: $SERVER_IP"
echo "API地址: http://$SERVER_IP:5000/api/status"
if [ -n "$DOMAIN" ]; then
    echo "域名: https://$DOMAIN"
    echo "API域名: https://api.$DOMAIN"
fi
echo ""
echo -e "${YELLOW}📝 下一步:${NC}"
echo "1. 如果有域名，请配置DNS解析指向服务器IP"
echo "2. 申请并安装SSL证书"
echo "3. 更新小程序配置中的服务器地址"
echo "4. 测试完整功能"
echo ""
echo -e "${BLUE}🔧 管理命令:${NC}"
echo "查看服务状态: supervisorctl status"
echo "重启服务: supervisorctl restart pdf-converter"
echo "查看日志: tail -f /opt/pdf-converter/logs/supervisor.log"