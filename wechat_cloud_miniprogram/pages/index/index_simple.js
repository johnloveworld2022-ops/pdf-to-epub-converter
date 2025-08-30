// 简化版index.js - 用于测试基本功能
Page({
  data: {
    message: 'PDF转EPUB转换器',
    status: '准备就绪',
    logs: []
  },

  onLoad() {
    console.log('页面加载')
    this.setData({
      logs: (wx.getStorageSync('logs') || []).map(log => {
        return new Date(log).toLocaleString()
      })
    })
  },

  // 简单的测试按钮
  onTestClick() {
    console.log('测试按钮点击')
    this.setData({
      status: '测试功能正常！'
    })
    
    wx.showToast({
      title: '功能正常',
      icon: 'success'
    })
  },

  // 选择文件（暂时只是模拟）
  onChooseFile() {
    console.log('选择文件')
    
    wx.chooseMessageFile({
      count: 1,
      type: 'file',
      success: (res) => {
        console.log('文件选择成功', res)
        this.setData({
          status: `已选择文件: ${res.tempFiles[0].name}`
        })
      },
      fail: (err) => {
        console.error('文件选择失败', err)
        this.setData({
          status: '文件选择失败'
        })
      }
    })
  }
})