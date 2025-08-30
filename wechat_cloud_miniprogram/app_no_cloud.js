// app.js - 无云开发版本
App({
  onLaunch() {
    console.log('小程序启动 - 测试版本')
    
    // 暂时不初始化云开发，避免上传失败
    console.log('当前使用测试版本，暂不支持云开发功能')

    // 展示本地存储能力
    const logs = wx.getStorageSync('logs') || []
    logs.unshift(Date.now())
    wx.setStorageSync('logs', logs)

    // 登录
    wx.login({
      success: res => {
        console.log('登录成功', res.code)
      }
    })
  },
  
  globalData: {
    userInfo: null,
    isTestMode: true // 标记为测试模式
  }
})