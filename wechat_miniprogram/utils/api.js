// utils/api.js
// API请求工具

const config = require('./config.js')

/**
 * 发起网络请求
 */
function request(options) {
  return new Promise((resolve, reject) => {
    wx.request({
      url: `${config.serverUrl}${options.url}`,
      method: options.method || 'GET',
      data: options.data || {},
      header: {
        'Content-Type': 'application/json',
        ...options.header
      },
      timeout: options.timeout || 30000,
      success: (res) => {
        if (res.statusCode === 200) {
          resolve(res.data)
        } else {
          reject(new Error(`请求失败: ${res.statusCode}`))
        }
      },
      fail: (err) => {
        reject(new Error(`网络错误: ${err.errMsg}`))
      }
    })
  })
}

/**
 * 上传文件并转换
 */
function uploadAndConvert(filePath, useOCR = false, onProgress) {
  return new Promise((resolve, reject) => {
    const uploadTask = wx.uploadFile({
      url: `${config.serverUrl}/convert`,
      filePath: filePath,
      name: 'file',
      formData: {
        'useOCR': useOCR.toString()
      },
      timeout: 300000, // 5分钟超时
      success: (res) => {
        try {
          const data = JSON.parse(res.data)
          if (data.success) {
            resolve(data)
          } else {
            reject(new Error(data.message || '转换失败'))
          }
        } catch (e) {
          reject(new Error('响应数据格式错误'))
        }
      },
      fail: (err) => {
        reject(new Error(`上传失败: ${err.errMsg}`))
      }
    })

    // 监听上传进度
    if (onProgress) {
      uploadTask.onProgressUpdate(onProgress)
    }

    return uploadTask
  })
}

/**
 * 检查服务状态
 */
function checkStatus() {
  return request({
    url: '/status',
    method: 'GET'
  })
}

/**
 * 下载文件
 */
function downloadFile(fileUrl, onProgress) {
  return new Promise((resolve, reject) => {
    const downloadTask = wx.downloadFile({
      url: fileUrl,
      timeout: 300000, // 5分钟超时
      success: (res) => {
        if (res.statusCode === 200) {
          resolve(res.tempFilePath)
        } else {
          reject(new Error(`下载失败: ${res.statusCode}`))
        }
      },
      fail: (err) => {
        reject(new Error(`下载失败: ${err.errMsg}`))
      }
    })

    // 监听下载进度
    if (onProgress) {
      downloadTask.onProgressUpdate(onProgress)
    }

    return downloadTask
  })
}

module.exports = {
  request,
  uploadAndConvert,
  checkStatus,
  downloadFile
}