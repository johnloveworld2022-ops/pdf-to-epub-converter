// 修复版优化云函数 - 基于工作版本添加纠错功能
const cloud = require('wx-server-sdk')

cloud.init({
  env: cloud.DYNAMIC_CURRENT_ENV
})

// 常见OCR错误纠正字典（精简版）
const simpleCorrections = {
  // 数字字母混淆
  '0': 'O',
  'O': '0',
  '1': 'l',
  'l': '1',
  '5': 'S',
  'S': '5',
  
  // 标点符号规范化
  '。': '.',
  '，': ',',
  '？': '?',
  '！': '!',
  
  // 全角转半角（常见的）
  '０': '0', '１': '1', '２': '2', '３': '3', '４': '4',
  '５': '5', '６': '6', '７': '7', '８': '8', '９': '9'
}

// 简单文本纠错函数
function simpleCorrectText(text) {
  if (!text || typeof text !== 'string') {
    return text
  }
  
  let correctedText = text
  
  // 应用简单纠错
  for (const [wrong, correct] of Object.entries(simpleCorrections)) {
    correctedText = correctedText.replace(new RegExp(wrong, 'g'), correct)
  }
  
  // 基本格式修复
  correctedText = correctedText
    .replace(/\s+/g, ' ')  // 合并多个空格
    .trim()                // 去除首尾空格
  
  return correctedText
}

// 计算简单的纠错统计
function countCorrections(original, corrected) {
  let corrections = 0
  const minLength = Math.min(original.length, corrected.length)
  
  for (let i = 0; i < minLength; i++) {
    if (original[i] !== corrected[i]) {
      corrections++
    }
  }
  
  return corrections
}

// 云函数入口函数
exports.main = async (event, context) => {
  console.log('=== 优化版云函数开始执行 ===')
  console.log('接收参数:', event)
  
  try {
    const { fileID, fileName, useOCR = false } = event
    
    console.log('开始处理文件:', { fileID, fileName, useOCR })
    
    // 模拟文本提取（包含一些常见错误）
    const originalText = `这是一个测试文本，包含一些0CR错误，比如数字0被识别为字母O，还有一些标点符号问题。需要进行纠错处理。`
    
    // 应用文本纠错
    const correctedText = simpleCorrectText(originalText)
    
    // 计算纠错统计
    const corrections = countCorrections(originalText, correctedText)
    
    // 计算质量评分
    const qualityScore = Math.max(0, 100 - corrections * 2)
    
    console.log('纠错完成:', {
      original: originalText,
      corrected: correctedText,
      corrections: corrections,
      qualityScore: qualityScore
    })
    
    // 返回优化结果
    const result = {
      success: true,
      message: '转换成功（优化版）',
      outputFileID: 'optimized_output_' + Date.now(),
      outputFileName: fileName.replace('.pdf', '_optimized.epub'),
      useOCR: useOCR,
      convertTime: new Date().toISOString(),
      
      // 新增的优化信息
      qualityScore: qualityScore,
      corrections: corrections,
      originalText: originalText,
      correctedText: correctedText,
      improvements: [
        '修复了OCR识别错误',
        '规范化了标点符号',
        '优化了文本格式'
      ]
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