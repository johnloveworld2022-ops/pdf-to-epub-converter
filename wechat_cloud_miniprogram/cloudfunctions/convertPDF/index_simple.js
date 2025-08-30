// 简化版云函数 - 用于测试基本功能
const cloud = require('wx-server-sdk')

cloud.init({
  env: cloud.DYNAMIC_CURRENT_ENV
})

// 云函数入口函数
exports.main = async (event, context) => {
  console.log('云函数被调用，参数：', event)
  
  try {
    const { fileID, fileName, useOCR = false } = event
    
    console.log('开始处理文件:', { fileID, fileName, useOCR })
    
    // 模拟处理过程
    console.log('模拟文件下载...')
    await sleep(1000) // 等待1秒
    
    console.log('模拟文件转换...')
    await sleep(2000) // 等待2秒
    
    console.log('模拟文件上传...')
    await sleep(1000) // 等待1秒
    
    // 返回模拟结果
    const result = {
      success: true,
      message: '转换成功（测试模式）',
      outputFileID: 'test_output_file_id',
      outputFileName: fileName.replace('.pdf', '.epub'),
      useOCR: useOCR,
      convertTime: new Date().toISOString(),
      note: '这是测试模式，实际未进行PDF转换'
    }
    
    console.log('返回结果:', result)
    return result
    
  } catch (error) {
    console.error('云函数执行失败:', error)
    return {
      success: false,
      message: error.message || '转换失败',
      error: error.toString()
    }
  }
}

// 辅助函数：延时
function sleep(ms) {
  return new Promise(resolve => setTimeout(resolve, ms))
}