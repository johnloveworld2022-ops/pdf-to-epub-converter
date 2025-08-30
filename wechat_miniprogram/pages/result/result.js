// pages/result/result.js
Page({
  data: {
    fileUrl: '',
    fileName: '',
    downloadProgress: 0,
    isDownloading: false
  },

  onLoad(options) {
    this.setData({
      fileUrl: decodeURIComponent(options.fileUrl || ''),
      fileName: decodeURIComponent(options.fileName || 'converted.epub')
    })
  },

  // 下载文件
  downloadFile() {
    const that = this
    
    wx.showLoading({
      title: '准备下载...'
    })

    this.setData({
      isDownloading: true,
      downloadProgress: 0
    })

    const downloadTask = wx.downloadFile({
      url: this.data.fileUrl,
      success(res) {
        if (res.statusCode === 200) {
          // 保存到本地
          wx.saveFile({
            tempFilePath: res.tempFilePath,
            success(saveRes) {
              wx.hideLoading()
              wx.showToast({
                title: '下载完成',
                icon: 'success'
              })
              
              // 可以选择打开文件或分享
              that.showFileActions(saveRes.savedFilePath)
            },
            fail() {
              wx.hideLoading()
              wx.showToast({
                title: '保存失败',
                icon: 'none'
              })
            }
          })
        }
      },
      fail() {
        wx.hideLoading()
        wx.showToast({
          title: '下载失败',
          icon: 'none'
        })
        that.setData({
          isDownloading: false
        })
      }
    })

    // 监听下载进度
    downloadTask.onProgressUpdate((res) => {
      that.setData({
        downloadProgress: res.progress
      })
    })
  },

  // 显示文件操作选项
  showFileActions(filePath) {
    const that = this
    wx.showActionSheet({
      itemList: ['分享给朋友', '保存到相册', '用其他应用打开'],
      success(res) {
        switch(res.tapIndex) {
          case 0:
            that.shareFile(filePath)
            break
          case 1:
            that.saveToAlbum(filePath)
            break
          case 2:
            that.openWithOtherApp(filePath)
            break
        }
      }
    })
  },

  // 分享文件
  shareFile(filePath) {
    wx.shareFileMessage({
      filePath: filePath,
      fileName: this.data.fileName,
      success() {
        wx.showToast({
          title: '分享成功',
          icon: 'success'
        })
      },
      fail() {
        wx.showToast({
          title: '分享失败',
          icon: 'none'
        })
      }
    })
  },

  // 保存到相册（如果是图片格式）
  saveToAlbum(filePath) {
    wx.showToast({
      title: 'EPUB文件已保存到本地',
      icon: 'success'
    })
  },

  // 用其他应用打开
  openWithOtherApp(filePath) {
    wx.openDocument({
      filePath: filePath,
      fileType: 'epub',
      success() {
        console.log('打开文档成功')
      },
      fail() {
        wx.showToast({
          title: '暂无支持的应用',
          icon: 'none'
        })
      }
    })
  },

  // 重新转换
  convertAgain() {
    wx.navigateBack()
  },

  // 查看转换历史
  viewHistory() {
    wx.switchTab({
      url: '/pages/history/history'
    })
  },

  // 复制下载链接
  copyDownloadLink() {
    wx.setClipboardData({
      data: this.data.fileUrl,
      success() {
        wx.showToast({
          title: '链接已复制',
          icon: 'success'
        })
      }
    })
  }
})