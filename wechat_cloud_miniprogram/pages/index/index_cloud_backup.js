// pages/index/index.js
const app = getApp()

Page({
  data: {
    selectedFile: null,
    useOCR: false,
    isConverting: false,
    progress: 0,
    statusMessage: '选择PDF文件开始转换',
    supportedFormats: ['pdf']
  },

  onLoad() {
    // 页面加载时的初始化
    this.setData({
      statusMessage: '欢迎使用PDF转EPUB转换器'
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
          statusMessage: '文件已选择，点击转换按钮开始'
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

  // 开始转换
  startConvert() {
    if (!this.data.selectedFile) {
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

    this.uploadToCloud()
  },

  // 上传文件到云存储并调用云函数转换
  uploadToCloud() {
    const that = this
    const fileName = `pdf_${Date.now()}_${this.data.selectedFile.name}`
    
    // 上传文件到云存储
    wx.cloud.uploadFile({
      cloudPath: `uploads/${fileName}`,
      filePath: this.data.selectedFile.path,
      success: res => {
        console.log('文件上传成功', res.fileID)
        that.setData({
          progress: 50,
          statusMessage: '文件上传完成，开始转换...'
        })
        
        // 调用云函数进行转换
        that.callConvertFunction(res.fileID, fileName)
      },
      fail: err => {
        console.error('文件上传失败', err)
        wx.showToast({
          title: '文件上传失败',
          icon: 'none'
        })
        that.setData({
          isConverting: false,
          statusMessage: '上传失败，请重试'
        })
      }
    })
  },

  // 调用云函数进行转换
  callConvertFunction(fileID, fileName) {
    const that = this
    
    wx.cloud.callFunction({
      name: 'convertPDF',
      data: {
        fileID: fileID,
        fileName: fileName,
        useOCR: this.data.useOCR
      },
      success: res => {
        console.log('转换成功', res.result)
        if (res.result.success) {
          that.setData({
            progress: 100,
            statusMessage: '转换完成！'
          })
          
          // 保存转换历史
          that.saveConvertHistory(res.result)
          
          // 跳转到结果页面
          wx.navigateTo({
            url: `/pages/result/result?fileID=${encodeURIComponent(res.result.outputFileID)}&fileName=${encodeURIComponent(res.result.outputFileName)}`
          })
        } else {
          throw new Error(res.result.message || '转换失败')
        }
      },
      fail: err => {
        console.error('转换失败', err)
        wx.showToast({
          title: '转换失败，请重试',
          icon: 'none'
        })
        that.setData({
          isConverting: false,
          statusMessage: '转换失败，请重试'
        })
      },
      complete: () => {
        that.setData({
          isConverting: false
        })
      }
    })
  },

  // 保存转换历史
  saveConvertHistory(result) {
    const history = wx.getStorageSync('convertHistory') || []
    const record = {
      id: Date.now(),
      fileName: this.data.selectedFile.name,
      convertTime: new Date().toLocaleString(),
      useOCR: this.data.useOCR,
      outputFileID: result.outputFileID,
      outputFileName: result.outputFileName
    }
    
    history.unshift(record)
    // 只保留最近20条记录
    if (history.length > 20) {
      history.splice(20)
    }
    
    wx.setStorageSync('convertHistory', history)
  },

  // 清除选择的文件
  clearFile() {
    this.setData({
      selectedFile: null,
      statusMessage: '选择PDF文件开始转换'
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