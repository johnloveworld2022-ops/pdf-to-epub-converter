// utils/config.js
// 小程序配置文件

const config = {
  // API服务器地址（需要替换为实际地址）
  serverUrl: 'https://your-api-domain.com/api',
  
  // 文件上传配置
  upload: {
    maxSize: 50 * 1024 * 1024, // 50MB
    allowedTypes: ['pdf'],
    timeout: 60000 // 60秒超时
  },
  
  // 转换配置
  convert: {
    defaultOCR: false,
    retryTimes: 3,
    retryDelay: 2000
  },
  
  // 存储配置
  storage: {
    historyKey: 'convertHistory',
    maxHistoryItems: 20,
    cacheExpiry: 7 * 24 * 60 * 60 * 1000 // 7天
  },
  
  // 分享配置
  share: {
    title: 'PDF转EPUB转换器',
    desc: '快速将PDF转换为EPUB电子书格式',
    imageUrl: '/images/share-icon.png'
  }
}

module.exports = config