// 简化调试版本 - 减少代码大小
const app = getApp()

Page({
  data: {
    selectedFile: null,
    useOCR: false,
    isConverting: false,
    progress: 0,
    statusMessage: '选择PDF文件开始转换（简化调试）',
    debugLog: ''
  },

  onLoad() {
    this.log('页面加载开始')
    
    // 检查云开发
    if (wx.cloud) {
      this.log('✅ wx.cloud 可用')
      const env = app.globalData.cloudEnvId
      this.log(`环境ID: ${env}`)
    } else {
      this.log('❌ wx.cloud 不可用')
    }
    
    this.setData({
      statusMessage: '欢迎使用PDF转EPUB转换器（简化调试）'
    })
  },

  // 简化的日志记录
  log(message) {
    const time = new Date().toLocaleTimeString()
    const logEntry = `${time}: ${message}`
    console.log(logEntry)
    
    const currentLog = this.data.debugLog
    const newLog = logEntry + '\n' + currentLog
    this.setData({
      debugLog: newLog.substring(0, 500) // 限制日志长度
    })
  },

  // 选择文件
  chooseFile() {
    this.log('开始选择文件')
    
    const that = this
    wx.chooseMessageFile({
      count: 1,
      type: 'file',
      extension: ['pdf'],
      success(res) {
        that.log('✅ 文件选择成功')
        const file = res.tempFiles[0]
        
        if (file.size > 50 * 1024 * 1024) {
          that.log('❌ 文件过大')
          wx.showToast({
            title: '文件过大',
            icon: 'none'
          })
          return
        }
        
        that.setData({
          selectedFile: {
            name: file.name,
            path: file.path,
            size: file.size
          },
          statusMessage: '文件已选择'
        })
        
        that.log(`文件: ${file.name}`)
      },
      fail(err) {
        that.log(`❌ 选择失败: ${err.errMsg}`)
        wx.showToast({
          title: '选择文件失败',
          icon: 'none'
        })
      }
    })
  },

  // 切换OCR
  toggleOCR(e) {
    this.setData({
      useOCR: e.detail.value
    })
    this.log(`OCR: ${e.detail.value}`)
  },

  // 开始转换
  startConvert() {
    this.log('开始转换')
    
    if (!this.data.selectedFile) {
      this.log('❌ 未选择文件')
      wx.showToast({
        title: '请先选择PDF文件',
        icon: 'none'
      })
      return
    }

    this.setData({
      isConverting: true,
      progress: 0,
      statusMessage: '正在上传文件...'
    })

    this.uploadFile()
  },

  // 上传文件
  uploadFile() {
    this.log('开始上传')
    
    if (!wx.cloud) {
      this.log('❌ wx.cloud 不可用')
      this.handleError('云开发不可用')
      return
    }
    
    const that = this
    const fileName = `pdf_${Date.now()}_${this.data.selectedFile.name}`
    
    this.log(`上传: uploads/${fileName}`)
    
    wx.cloud.uploadFile({
      cloudPath: `uploads/${fileName}`,
      filePath: this.data.selectedFile.path,
      success: res => {
        that.log(`✅ 上传成功: ${res.fileID}`)
        that.setData({
          progress: 50,
          statusMessage: '开始转换...'
        })
        that.callFunction(res.fileID, fileName)
      },
      fail: err => {
        that.log(`❌ 上传失败: ${err.errMsg}`)
        that.handleError('上传失败')
      }
    })
  },

  // 调用云函数
  callFunction(fileID, fileName) {
    this.log('调用云函数')
    
    const that = this
    const params = {
      fileID: fileID,
      fileName: fileName,
      useOCR: this.data.useOCR
    }
    
    this.log(`参数: ${JSON.stringify(params)}`)
    
    wx.cloud.callFunction({
      name: 'convertPDF',
      data: params,
      success: res => {
        that.log('✅ 云函数成功')
        
        if (res.result && res.result.success) {
          that.log(`✅ 转换成功`)
          that.setData({
            progress: 100,
            statusMessage: res.result.message || '转换完成！'
          })
          
          wx.showModal({
            title: '转换完成',
            content: res.result.message,
            showCancel: false
          })
        } else {
          const errorMsg = (res.result && res.result.message) || '转换失败'
          that.log(`❌ 转换失败: ${errorMsg}`)
          that.handleError(errorMsg)
        }
      },
      fail: err => {
        that.log(`❌ 云函数失败: ${err.errMsg}`)
        that.handleError('云函数调用失败')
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
    this.log(`❌ 错误: ${message}`)
    
    wx.showToast({
      title: '转换失败，请重试',
      icon: 'none'
    })
    
    this.setData({
      isConverting: false,
      statusMessage: '转换失败，请重试'
    })
  },

  // 显示日志
  showLog() {
    wx.showModal({
      title: '调试日志',
      content: this.data.debugLog || '暂无日志',
      showCancel: false
    })
  },

  // 清除文件
  clearFile() {
    this.setData({
      selectedFile: null,
      statusMessage: '选择PDF文件开始转换'
    })
    this.log('清除文件')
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