// 快速纠错优化 - 可以立即集成到现有云函数中
const cloud = require('wx-server-sdk')

cloud.init({
  env: cloud.DYNAMIC_CURRENT_ENV
})

// 常见OCR错误纠正字典
const ocrCorrections = {
  // 数字字母混淆
  '0': 'O',
  'O': '0',
  '1': 'l',
  'l': '1',
  '5': 'S',
  'S': '5',
  '6': 'G',
  'G': '6',
  '8': 'B',
  'B': '8',
  
  // 中文常见错误
  '的地': '的',
  '在再': '在',
  '做作': '做',
  '己已': '已',
  '向像': '向',
  
  // 标点符号规范化
  '。': '.',
  '，': ',',
  '？': '?',
  '！': '!',
  '：': ':',
  '；': ';',
  '"': '"',
  '"': '"',
  ''': "'",
  ''': "'",
  
  // 全角半角转换
  '０': '0', '１': '1', '２': '2', '３': '3', '４': '4',
  '５': '5', '６': '6', '７': '7', '８': '8', '９': '9',
  'Ａ': 'A', 'Ｂ': 'B', 'Ｃ': 'C', 'Ｄ': 'D', 'Ｅ': 'E',
  'Ｆ': 'F', 'Ｇ': 'G', 'Ｈ': 'H', 'Ｉ': 'I', 'Ｊ': 'J',
  'Ｋ': 'K', 'Ｌ': 'L', 'Ｍ': 'M', 'Ｎ': 'N', 'Ｏ': 'O',
  'Ｐ': 'P', 'Ｑ': 'Q', 'Ｒ': 'R', 'Ｓ': 'S', 'Ｔ': 'T',
  'Ｕ': 'U', 'Ｖ': 'V', 'Ｗ': 'W', 'Ｘ': 'X', 'Ｙ': 'Y', 'Ｚ': 'Z'
}

// 基于规则的文本纠错
function correctText(text) {
  if (!text || typeof text !== 'string') {
    return text
  }
  
  let correctedText = text
  
  // 1. 应用OCR纠错字典
  for (const [wrong, correct] of Object.entries(ocrCorrections)) {
    const regex = new RegExp(wrong, 'g')
    correctedText = correctedText.replace(regex, correct)
  }
  
  // 2. 修复常见的OCR错误模式
  correctedText = correctedText
    // 修复数字和字母粘连
    .replace(/(\d+)([a-zA-Z])/g, '$1 $2')
    .replace(/([a-zA-Z])(\d+)/g, '$1 $2')
    
    // 修复中文和英文粘连
    .replace(/([\u4e00-\u9fa5])([a-zA-Z])/g, '$1 $2')
    .replace(/([a-zA-Z])([\u4e00-\u9fa5])/g, '$1 $2')
    
    // 修复标点符号问题
    .replace(/([。！？])([^\s])/g, '$1 $2')
    .replace(/([.!?])([^\s])/g, '$1 $2')
    
    // 合并多个空格
    .replace(/\s+/g, ' ')
    
    // 移除行首行尾空格
    .trim()
  
  // 3. 修复常见的中文语法错误
  correctedText = fixChineseGrammar(correctedText)
  
  return correctedText
}

// 中文语法纠错
function fixChineseGrammar(text) {
  const grammarRules = [
    // 的地得用法
    { pattern: /(\w+)的(\w*[行走跑跳说唱写画])/g, replacement: '$1地$2' },
    { pattern: /(\w+)地(\w*[人物事情东西])/g, replacement: '$1的$2' },
    
    // 在再用法
    { pattern: /再(\w*[这那里哪])/g, replacement: '在$1' },
    { pattern: /在(\w*[次回来去])/g, replacement: '再$1' },
    
    // 做作用法
    { pattern: /作(\w*[饭菜事情工作])/g, replacement: '做$1' },
    { pattern: /做(\w*[文章诗词])/g, replacement: '作$1' }
  ]
  
  let correctedText = text
  grammarRules.forEach(rule => {
    correctedText = correctedText.replace(rule.pattern, rule.replacement)
  })
  
  return correctedText
}

// 文本质量评估
function assessTextQuality(originalText, correctedText) {
  const corrections = countCorrections(originalText, correctedText)
  const specialCharRatio = countSpecialChars(correctedText) / correctedText.length
  const readabilityScore = calculateReadability(correctedText)
  
  return {
    corrections: corrections,
    specialCharRatio: specialCharRatio,
    readabilityScore: readabilityScore,
    overallScore: Math.max(0, 100 - corrections * 2 - specialCharRatio * 50)
  }
}

// 计算纠正次数
function countCorrections(original, corrected) {
  let corrections = 0
  const minLength = Math.min(original.length, corrected.length)
  
  for (let i = 0; i < minLength; i++) {
    if (original[i] !== corrected[i]) {
      corrections++
    }
  }
  
  return corrections + Math.abs(original.length - corrected.length)
}

// 计算特殊字符比例
function countSpecialChars(text) {
  const specialChars = text.match(/[^\u4e00-\u9fa5a-zA-Z0-9\s.,!?;:'"()]/g)
  return specialChars ? specialChars.length : 0
}

// 计算可读性分数
function calculateReadability(text) {
  const sentences = text.split(/[。！？.!?]/).filter(s => s.trim().length > 0)
  const avgSentenceLength = text.length / sentences.length
  
  // 简单的可读性评分：句子长度适中得分高
  if (avgSentenceLength < 10) return 60
  if (avgSentenceLength < 30) return 90
  if (avgSentenceLength < 50) return 70
  return 50
}

// 优化版云函数主函数
exports.main = async (event, context) => {
  try {
    const { fileID, fileName, useOCR = false } = event
    
    console.log('开始优化版PDF转换:', { fileID, fileName, useOCR })
    
    // 模拟PDF文本提取（实际应用中替换为真实的PDF处理）
    const extractedText = `这是一个测试文本，包含一些0CR错误，比如数字0被识别为字母O，还有一些标点符号问题。需要进行纠错处理。`
    
    // 应用文本纠错
    const correctedText = correctText(extractedText)
    
    // 评估文本质量
    const qualityAssessment = assessTextQuality(extractedText, correctedText)
    
    console.log('文本纠错完成:', {
      original: extractedText,
      corrected: correctedText,
      quality: qualityAssessment
    })
    
    // 生成EPUB（简化版）
    const epubContent = generateSimpleEPUB(correctedText, fileName)
    
    // 模拟上传到云存储
    const outputFileName = fileName.replace('.pdf', '_corrected.epub')
    
    return {
      success: true,
      message: '转换成功（已优化纠错）',
      outputFileID: 'demo_corrected_' + Date.now(),
      outputFileName: outputFileName,
      qualityScore: qualityAssessment.overallScore,
      corrections: qualityAssessment.corrections,
      originalText: extractedText,
      correctedText: correctedText,
      improvements: [
        '修复了OCR识别错误',
        '规范化了标点符号',
        '修复了中英文粘连',
        '改进了语法错误'
      ]
    }
    
  } catch (error) {
    console.error('转换失败:', error)
    return {
      success: false,
      message: error.message || '转换失败',
      error: error.toString()
    }
  }
}

// 生成简单的EPUB内容
function generateSimpleEPUB(text, title) {
  const chapters = text.split(/\n\s*\n/).filter(chapter => chapter.trim().length > 0)
  
  return {
    title: title.replace('.pdf', ''),
    author: 'PDF转换器',
    chapters: chapters.map((content, index) => ({
      title: `第${index + 1}章`,
      content: content.trim()
    })),
    metadata: {
      corrected: true,
      processingDate: new Date().toISOString()
    }
  }
}

module.exports = {
  correctText,
  assessTextQuality,
  fixChineseGrammar
}