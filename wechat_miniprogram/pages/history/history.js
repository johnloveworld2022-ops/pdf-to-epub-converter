// pages/history/history.js
Page({
  data: {
    historyList: [],
    isEmpty: true
  },

  onLoad() {
    this.loadHistory()
  },

  onShow() {
    this.loadHistory()
  },

  // 加载转换历史
  loadHistory() {
    const history = wx.getStorageSync('convertHistory') || []
    this.setData({
      historyList: history,
      isEmpty: history.length === 0
    })
  },

  // 重新下载文件
  redownloadFile(e) {
    const item = e.currentTarget.dataset.item
    wx.navigateTo({
      url: `/pages/result/result?fileUrl=${encodeURIComponent(item.downloadUrl)}&fileName=${encodeURIComponent(item.outputFileName)}`
    })
  },

  // 删除历史记录
  deleteHistoryItem(e) {
    const index = e.currentTarget.dataset.index
    const that = this
    
    wx.showModal({
      title: '确认删除',
      content: '确定要删除这条转换记录吗？',
      success(res) {
        if (res.confirm) {
          const historyList = that.data.historyList
          historyList.splice(index, 1)
          
          wx.setStorageSync('convertHistory', historyList)
          that.setData({
            historyList: historyList,
            isEmpty: historyList.length === 0
          })
          
          wx.showToast({
            title: '删除成功',
            icon: 'success'
          })
        }
      }
    })
  },

  // 清空所有历史
  clearAllHistory() {
    const that = this
    wx.showModal({
      title: '确认清空',
      content: '确定要清空所有转换历史吗？此操作不可恢复。',
      success(res) {
        if (res.confirm) {
          wx.removeStorageSync('convertHistory')
          that.setData({
            historyList: [],
            isEmpty: true
          })
          
          wx.showToast({
            title: '清空成功',
            icon: 'success'
          })
        }
      }
    })
  },

  // 分享历史记录
  shareHistory(e) {
    const item = e.currentTarget.dataset.item
    wx.showShareMenu({
      withShareTicket: true,
      menus: ['shareAppMessage', 'shareTimeline']
    })
  },

  // 格式化时间显示
  formatTime(timeString) {
    const now = new Date()
    const time = new Date(timeString)
    const diff = now - time
    
    if (diff < 60000) { // 1分钟内
      return '刚刚'
    } else if (diff < 3600000) { // 1小时内
      return Math.floor(diff / 60000) + '分钟前'
    } else if (diff < 86400000) { // 1天内
      return Math.floor(diff / 3600000) + '小时前'
    } else if (diff < 604800000) { // 1周内
      return Math.floor(diff / 86400000) + '天前'
    } else {
      return time.toLocaleDateString()
    }
  },

  // 开始新的转换
  startNewConvert() {
    wx.switchTab({
      url: '/pages/index/index'
    })
  }
})