// 简化版app.js - 用于测试
App({
  onLaunch() {
    console.log('小程序启动')
    
    // 暂时注释掉云开发初始化，先测试基本功能
    /*
    if (!wx.cloud) {
      console.error('请使用 2.2.3 或以上的基础库以使用云能力')
    } else {
      wx.cloud.init({
        env: 'prod-3gfrhzbn539e80f0',
        traceUser: true,
      })
    }
    */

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
    userInfo: null
  }
})