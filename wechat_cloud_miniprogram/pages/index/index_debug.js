// 调试版本的index.js - 添加详细日志
const app = getApp()

Page({
  data: {
    selectedFile: null,
    useOCR: false,
    isConverting: false,
    progress: 0,
    statusMessage: '选择PDF文件开始转换',
    supportedFormats: ['pdf'],
    debugInfo: [] // 添加调试信息
  },

  onLoad() {
    console.log('=== 页面加载开始 ===')
    this.addDebugInfo('页面加载开始')
    
    // 检查云开发初始化状态
    if (wx.cloud) {
      console.log('✅ wx.cloud 可用')
      this.addDebugInfo('✅ wx.cloud 可用')
      
      // 获取云开发环境信息
      try {
        const env = app.globalData.cloudEnvId
        console.log('云环境ID:', env)
        this.addDebugInfo(`云环境ID: ${env}`)
      } catch (e) {
        console.error('获取环境ID失败:', e)
        this.addDebugInfo(`❌ 获取环境ID失败: ${e.message}`)
      }
    } else {
      console.error('❌ wx.cloud 不可用')
      this.addDebugInfo('❌ wx.cloud 不可用')
    }
    
    this.setData({
      statusMessage: '欢迎使用PDF转EPUB转换器（调试模式）'
    })
  },

  // 添加调试信息
  addDebugInfo(info) {
    const debugInfo = this.data.debugInfo
    debugInfo.unshift(`${new Date().toLocaleTimeString()}: ${info}`)
    if (debugInfo.length > 10) {
      debugInfo.pop()
    }
    this.setData({ debugInfo })
  },

  // 选择文件
  chooseFile() {
    console.log('=== 开始选择文件 ===')
    this.addDebugInfo('开始选择文件')
    
    const that = this
    wx.chooseMessageFile({
      count: 1,
      type: 'file',
      extension: ['pdf'],
      success(res) {
        console.log('文件选择成功:', res)
        that.addDebugInfo('✅ 文件选择成功')
        
        const file = res.tempFiles[0]
        if (file.size > 50 * 1024 * 1024) {
          wx.showToast({
            title: '文件过大，请选择小于50MB的文件',
            icon: 'none'
          })
          that.addDebugInfo('❌ 文件过大')
          return
        }
        
        that.setData({
          selectedFile: {
            name: file.name,
            path: file.path,
            size: file.size
          },
          statusMessage: '文件已选择，点击转换按钮开始'
        })
        
        that.addDebugInfo(`文件信息: ${file.name} (${file.size} bytes)`)
      },
      fail(err) {
        console.error('选择文件失败:', err)
        that.addDebugInfo(`❌ 选择文件失败: ${err.errMsg}`)
        wx.showToast({
          title: '选择文件失败',
          icon: 'none'
        })
      }
    })
  },

  // 切换OCR选项
  toggleOCR(e) {
    this.setData({
      useOCR: e.detail.value
    })
    this.addDebugInfo(`OCR选项: ${e.detail.value}`)
  },

  // 开始转换
  startConvert() {
    console.log('=== 开始转换 ===')
    this.addDebugInfo('开始转换')
    
    if (!this.data.selectedFile) {
      wx.showToast({
        title: '请先选择PDF文件',
        icon: 'none'
      })
      this.addDebugInfo('❌ 未选择文件')
      return
    }

    this.setData({
      isConverting: true,
      progress: 0,
      statusMessage: '正在上传文件...'
    })

    this.uploadToCloud()
  },

  // 上传文件到云存储并调用云函数转换
  uploadToCloud() {
    console.log('=== 开始上传到云存储 ===')
    this.addDebugInfo('开始上传到云存储')
    
    const that = this
    const fileName = `pdf_${Date.now()}_${this.data.selectedFile.name}`
    
    // 检查wx.cloud是否可用
    if (!wx.cloud) {
      console.error('❌ wx.cloud 不可用')
      this.addDebugInfo('❌ wx.cloud 不可用')
      this.handleError('云开发不可用')
      return
    }
    
    console.log('准备上传文件:', {
      cloudPath: `uploads/${fileName}`,
      filePath: this.data.selectedFile.path
    })
    this.addDebugInfo(`上传路径: uploads/${fileName}`)
    
    // 上传文件到云存储
    wx.cloud.uploadFile({
      cloudPath: `uploads/${fileName}`,
      filePath: this.data.selectedFile.path,
      success: res => {
        console.log('✅ 文件上传成功:', res)
        that.addDebugInfo(`✅ 文件上传成功: ${res.fileID}`)
        
        that.setData({
          progress: 50,
          statusMessage: '文件上传完成，开始转换...'
        })
        
        // 调用云函数进行转换
        that.callConvertFunction(res.fileID, fileName)
      },
      fail: err => {
        console.error('❌ 文件上传失败:', err)
        that.addDebugInfo(`❌ 文件上传失败: ${err.errMsg}`)
        that.handleError('文件上传失败: ' + err.errMsg)
      }
    })
  },

  // 调用云函数进行转换
  callConvertFunction(fileID, fileName) {
    console.log('=== 调用云函数 ===')
    this.addDebugInfo('调用云函数 convertPDF')
    
    const that = this
    
    const params = {
      fileID: fileID,
      fileName: fileName,
      useOCR: this.data.useOCR
    }
    
    console.log('云函数参数:', params)
    this.addDebugInfo(`云函数参数: ${JSON.stringify(params)}`)
    
    wx.cloud.callFunction({
      name: 'convertPDF',
      data: params,
      success: res => {
        console.log('✅ 云函数调用成功:', res)
        that.addDebugInfo('✅ 云函数调用成功')
        
        if (res.result && res.result.success) {
          that.addDebugInfo(`✅ 转换成功: ${res.result.message}`)
          that.setData({
            progress: 100,
            statusMessage: res.result.message || '转换完成！'
          })
          
          wx.showModal({
            title: '转换完成',
            content: res.result.message + '\n\n' + (res.result.note || ''),
            showCancel: false,
            confirmText: '知道了'
          })
        } else {
          const errorMsg = (res.result && res.result.message) || '转换失败'
          that.addDebugInfo(`❌ 转换失败: ${errorMsg}`)
          that.handleError(errorMsg)
        }
      },
      fail: err => {
        console.error('❌ 云函数调用失败:', err)
        that.addDebugInfo(`❌ 云函数调用失败: ${err.errMsg}`)
        that.handleError('云函数调用失败: ' + err.errMsg)
      },
      complete: () => {
        that.setData({
          isConverting: false
        })
      }
    })
  },

  // 错误处理
  handleError(message) {
    console.error('处理错误:', message)
    this.addDebugInfo(`❌ 错误: ${message}`)
    
    wx.showToast({
      title: '转换失败，请重试',
      icon: 'none'
    })
    
    this.setData({
      isConverting: false,
      statusMessage: '转换失败，请重试'
    })
  },

  // 查看调试信息
  showDebugInfo() {
    const debugText = this.data.debugInfo.join('\n')
    wx.showModal({
      title: '调试信息',
      content: debugText || '暂无调试信息',
      showCancel: false,
      confirmText: '知道了'
    })
  },

  // 清除选择的文件
  clearFile() {
    this.setData({
      selectedFile: null,
      statusMessage: '选择PDF文件开始转换'
    })
    this.addDebugInfo('清除选择的文件')
  },

  // 格式化文件大小
  formatFileSize(bytes) {
    if (bytes === 0) return '0 B'
    const k = 1024
    const sizes = ['B', 'KB', 'MB', 'GB']
    const i = Math.floor(Math.log(bytes) / Math.log(k))
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i]
  }
})