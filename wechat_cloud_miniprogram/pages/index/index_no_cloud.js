// pages/index/index.js - 无云开发测试版本
const app = getApp()

Page({
  data: {
    selectedFile: null,
    useOCR: false,
    isConverting: false,
    progress: 0,
    statusMessage: '选择PDF文件开始转换（测试模式）',
    supportedFormats: ['pdf'],
    isTestMode: true
  },

  onLoad() {
    // 页面加载时的初始化
    this.setData({
      statusMessage: '欢迎使用PDF转EPUB转换器（测试模式）'
    })
  },

  // 选择文件
  chooseFile() {
    const that = this
    wx.chooseMessageFile({
      count: 1,
      type: 'file',
      extension: ['pdf'],
      success(res) {
        const file = res.tempFiles[0]
        if (file.size > 50 * 1024 * 1024) { // 50MB限制
          wx.showToast({
            title: '文件过大，请选择小于50MB的文件',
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
          statusMessage: '文件已选择，点击转换按钮开始（测试模式）'
        })
        
        wx.showToast({
          title: '文件选择成功',
          icon: 'success'
        })
      },
      fail(err) {
        console.error('选择文件失败', err)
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
  },

  // 开始转换（测试模式）
  startConvert() {
    if (!this.data.selectedFile) {
      wx.showToast({
        title: '请先选择PDF文件',
        icon: 'none'
      })
      return
    }

    // 测试模式：模拟转换过程
    this.simulateConvert()
  },

  // 模拟转换过程
  simulateConvert() {
    const that = this
    
    this.setData({
      isConverting: true,
      progress: 0,
      statusMessage: '正在模拟转换过程...'
    })

    // 模拟上传进度
    let progress = 0
    const timer = setInterval(() => {
      progress += 10
      that.setData({
        progress: progress,
        statusMessage: `转换进度: ${progress}%`
      })

      if (progress >= 100) {
        clearInterval(timer)
        that.setData({
          isConverting: false,
          statusMessage: '转换完成！（测试模式）'
        })
        
        wx.showModal({
          title: '转换完成',
          content: `文件 "${that.data.selectedFile.name}" 转换完成！\n\n注意：这是测试模式，实际转换需要配置云开发环境。`,
          showCancel: false,
          confirmText: '知道了'
        })
        
        // 保存测试记录
        that.saveTestHistory()
      }
    }, 300)
  },

  // 保存测试记录
  saveTestHistory() {
    const history = wx.getStorageSync('testHistory') || []
    const record = {
      id: Date.now(),
      fileName: this.data.selectedFile.name,
      convertTime: new Date().toLocaleString(),
      useOCR: this.data.useOCR,
      status: '测试完成'
    }
    
    history.unshift(record)
    // 只保留最近10条记录
    if (history.length > 10) {
      history.splice(10)
    }
    
    wx.setStorageSync('testHistory', history)
  },

  // 查看测试历史
  viewHistory() {
    const history = wx.getStorageSync('testHistory') || []
    if (history.length === 0) {
      wx.showToast({
        title: '暂无测试记录',
        icon: 'none'
      })
      return
    }
    
    let content = '最近的测试记录：\n\n'
    history.slice(0, 5).forEach((item, index) => {
      content += `${index + 1}. ${item.fileName}\n   ${item.convertTime}\n\n`
    })
    
    wx.showModal({
      title: '测试历史',
      content: content,
      showCancel: false,
      confirmText: '知道了'
    })
  },

  // 清除选择的文件
  clearFile() {
    this.setData({
      selectedFile: null,
      progress: 0,
      statusMessage: '选择PDF文件开始转换（测试模式）'
    })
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