# PDF to EPUB Converter - App Store提交指南

## 📋 概述

这份指南将帮助你将PDF到EPUB转换器应用程序提交到Mac App Store。

## 🎯 应用程序信息

- **应用名称**: PDF to EPUB Converter
- **类别**: 生产力工具 (Productivity)
- **最低系统要求**: macOS 13.0+
- **主要功能**: PDF转EPUB，OCR支持，拖拽操作

## 📦 准备工作

### 1. 开发者账户设置

1. **Apple Developer Program**
   - 确保你有有效的Apple Developer账户
   - 费用：$99/年

2. **App Store Connect**
   - 登录 [App Store Connect](https://appstoreconnect.apple.com)
   - 创建新的应用程序记录

### 2. 证书和配置文件

1. **开发证书**
   ```bash
   # 在Keychain Access中创建证书签名请求
   # 在Developer Portal中创建Mac App Distribution证书
   ```

2. **App ID**
   - Bundle ID: `com.yourcompany.PDFtoEPUBConverter`
   - 启用App Sandbox
   - 启用File Access (User Selected Files)

3. **配置文件**
   - 创建Mac App Store分发配置文件

### 3. 应用程序配置

#### Info.plist 关键设置
```xml
<key>LSApplicationCategoryType</key>
<string>public.app-category.productivity</string>

<key>NSHumanReadableCopyright</key>
<string>Copyright © 2024 Your Company. All rights reserved.</string>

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
    </dict>
</array>
```

#### Entitlements (沙盒权限)
```xml
<key>com.apple.security.app-sandbox</key>
<true/>
<key>com.apple.security.files.user-selected.read-write</key>
<true/>
<key>com.apple.security.files.downloads.read-write</key>
<true/>
```

## 🎨 应用程序资源

### 1. 应用图标
创建以下尺寸的图标：
- 16x16, 32x32, 128x128, 256x256, 512x512
- 每个尺寸需要1x和2x版本
- 格式：PNG，无透明度

### 2. 截图要求
- **必需截图**：至少1张，最多10张
- **尺寸**：1280x800, 1440x900, 2560x1600, 2880x1800
- **格式**：PNG或JPEG
- **内容**：展示应用主要功能

### 3. 应用预览视频（可选）
- 时长：15-30秒
- 格式：MOV或MP4
- 分辨率：与截图相同

## 📝 App Store Connect设置

### 1. 应用信息
```
名称: PDF to EPUB Converter
副标题: Convert PDFs to EPUB with OCR
类别: 生产力工具
```

### 2. 应用描述
```
PDF to EPUB Converter是一款强大而易用的macOS应用程序，专为将PDF文档转换为EPUB电子书格式而设计。

主要功能：
• 快速转换PDF到EPUB格式
• OCR支持，处理扫描版PDF
• 拖拽操作，简单易用
• 实时转换进度显示
• 支持中英文文档
• 原生macOS界面设计

适用场景：
• 电子书制作
• 文档格式转换
• 学术资料整理
• 数字化文档管理

系统要求：
• macOS 13.0或更高版本
• Python 3.9+（自动检测）
• 支持Apple Silicon和Intel处理器
```

### 3. 关键词
```
PDF, EPUB, 转换器, OCR, 电子书, 文档, 转换, 生产力, 工具
```

### 4. 支持URL和隐私政策
- **支持URL**: 你的支持页面
- **隐私政策**: 必需，说明数据处理方式

## 🔧 构建和签名

### 1. Xcode项目设置
```bash
# 1. 打开Xcode项目
open PDFtoEPUBConverter/PDFtoEPUBConverter.xcodeproj

# 2. 设置Team和Bundle Identifier
# 3. 选择Mac App Store配置文件
# 4. 设置版本号和构建号
```

### 2. 构建Archive
```bash
# 在Xcode中：
# Product → Archive
# 或使用命令行：
xcodebuild -project PDFtoEPUBConverter.xcodeproj -scheme PDFtoEPUBConverter -configuration Release archive -archivePath build/PDFtoEPUBConverter.xcarchive
```

### 3. 导出应用程序
```bash
# 在Organizer中选择Archive
# 点击"Distribute App"
# 选择"Mac App Store"
# 选择配置文件和证书
# 导出.pkg文件
```

## 📤 提交流程

### 1. 使用Transporter上传
```bash
# 下载并安装Transporter
# 或使用命令行工具
xcrun altool --upload-app -f YourApp.pkg -t osx -u your-apple-id -p your-app-specific-password
```

### 2. App Store Connect审核
1. 在App Store Connect中选择构建版本
2. 填写"What's New in This Version"
3. 设置价格（免费或付费）
4. 选择发布方式
5. 提交审核

## ✅ 审核准备清单

### 技术要求
- [ ] 应用程序在沙盒环境中正常运行
- [ ] 所有功能都经过测试
- [ ] 没有崩溃或严重错误
- [ ] 符合macOS Human Interface Guidelines
- [ ] 正确处理文件权限

### 内容要求
- [ ] 应用描述准确
- [ ] 截图展示实际功能
- [ ] 没有误导性内容
- [ ] 符合App Store Review Guidelines

### 法律要求
- [ ] 隐私政策完整
- [ ] 版权信息正确
- [ ] 第三方库许可证合规
- [ ] 出口合规性声明

## 🚨 常见问题和解决方案

### 1. 沙盒权限问题
```
问题：应用无法访问文件
解决：确保entitlements文件包含正确的文件访问权限
```

### 2. Python依赖问题
```
问题：Python库在沙盒中不可用
解决：将Python库打包到应用程序包中，或使用系统Python
```

### 3. OCR功能问题
```
问题：Tesseract在沙盒中无法运行
解决：考虑使用Vision框架替代Tesseract，或申请特殊权限
```

### 4. 代码签名问题
```
问题：签名验证失败
解决：检查证书有效性，确保使用正确的配置文件
```

## 📊 发布后管理

### 1. 监控指标
- 下载量和安装量
- 用户评分和评论
- 崩溃报告
- 性能指标

### 2. 更新发布
- 定期更新修复bug
- 添加新功能
- 保持与最新macOS兼容

### 3. 用户支持
- 及时回复用户评论
- 提供技术支持
- 收集用户反馈

## 💡 优化建议

### 1. 性能优化
- 优化转换速度
- 减少内存使用
- 改善用户体验

### 2. 功能增强
- 支持更多格式
- 批量转换功能
- 云存储集成

### 3. 本地化
- 多语言支持
- 本地化截图
- 区域特定功能

## 📞 支持资源

- [App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [macOS Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/macos)
- [App Store Connect Help](https://help.apple.com/app-store-connect/)
- [Developer Forums](https://developer.apple.com/forums/)

---

**注意**: 这个指南提供了基本框架，具体实施时需要根据你的实际情况调整。App Store审核过程可能需要1-7天，请耐心等待。