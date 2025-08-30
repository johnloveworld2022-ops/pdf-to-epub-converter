// 云函数入口文件
const cloud = require('wx-server-sdk')
const fs = require('fs')
const path = require('path')
const os = require('os')

cloud.init({
  env: cloud.DYNAMIC_CURRENT_ENV
})

// 云函数入口函数
exports.main = async (event, context) => {
  const wxContext = cloud.getWXContext()
  
  try {
    const { fileID, fileName, useOCR = false } = event
    
    console.log('开始转换PDF:', { fileID, fileName, useOCR })
    
    // 1. 从云存储下载文件
    const downloadResult = await cloud.downloadFile({
      fileID: fileID
    })
    
    if (!downloadResult.buffer) {
      throw new Error('文件下载失败')
    }
    
    // 2. 保存到临时目录
    const tempDir = os.tmpdir()
    const inputPath = path.join(tempDir, `input_${Date.now()}.pdf`)
    const outputPath = path.join(tempDir, `output_${Date.now()}.epub`)
    
    fs.writeFileSync(inputPath, downloadResult.buffer)
    
    // 3. 调用转换逻辑
    const convertResult = await convertPDFToEPUB(inputPath, outputPath, useOCR)
    
    if (!convertResult.success) {
      throw new Error(convertResult.error || '转换失败')
    }
    
    // 4. 读取转换后的文件
    const epubBuffer = fs.readFileSync(outputPath)
    
    // 5. 上传到云存储
    const outputFileName = fileName.replace('.pdf', '.epub')
    const uploadResult = await cloud.uploadFile({
      cloudPath: `outputs/${outputFileName}`,
      fileContent: epubBuffer
    })
    
    // 6. 清理临时文件
    try {
      fs.unlinkSync(inputPath)
      fs.unlinkSync(outputPath)
    } catch (e) {
      console.warn('清理临时文件失败:', e)
    }
    
    // 7. 返回结果
    return {
      success: true,
      message: '转换成功',
      outputFileID: uploadResult.fileID,
      outputFileName: outputFileName,
      useOCR: useOCR,
      convertTime: new Date().toISOString()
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

// PDF转EPUB转换函数
async function convertPDFToEPUB(inputPath, outputPath, useOCR) {
  try {
    // 这里需要实现PDF到EPUB的转换逻辑
    // 由于云函数环境限制，我们需要使用纯JavaScript实现或调用在线API
    
    // 方案1: 使用pdf2pic + epub-gen (纯JS实现)
    const result = await convertWithJavaScript(inputPath, outputPath, useOCR)
    
    return {
      success: true,
      outputPath: outputPath
    }
    
  } catch (error) {
    console.error('转换过程出错:', error)
    return {
      success: false,
      error: error.message
    }
  }
}

// 使用JavaScript库进行转换
async function convertWithJavaScript(inputPath, outputPath, useOCR) {
  // 这里实现基于JavaScript的PDF转换逻辑
  // 由于云函数环境的限制，我们需要使用适合的库
  
  const PDFParser = require('pdf2json')
  const Epub = require('epub-gen')
  
  return new Promise((resolve, reject) => {
    const pdfParser = new PDFParser()
    
    pdfParser.on('pdfParser_dataError', errData => {
      reject(new Error(`PDF解析失败: ${errData.parserError}`))
    })
    
    pdfParser.on('pdfParser_dataReady', pdfData => {
      try {
        // 提取文本内容
        const pages = []
        
        pdfData.formImage.Pages.forEach((page, pageIndex) => {
          let pageText = ''
          
          if (page.Texts) {
            page.Texts.forEach(text => {
              if (text.R) {
                text.R.forEach(run => {
                  if (run.T) {
                    pageText += decodeURIComponent(run.T) + ' '
                  }
                })
              }
            })
          }
          
          if (pageText.trim()) {
            pages.push({
              title: `第 ${pageIndex + 1} 页`,
              content: pageText.trim()
            })
          }
        })
        
        if (pages.length === 0) {
          reject(new Error('PDF中没有找到文本内容'))
          return
        }
        
        // 生成EPUB
        const option = {
          title: '转换的电子书',
          author: 'PDF转换器',
          content: pages.map(page => ({
            title: page.title,
            data: `<h1>${page.title}</h1><p>${page.content.replace(/\n/g, '</p><p>')}</p>`
          }))
        }
        
        new Epub(option, outputPath).promise.then(() => {
          resolve({ success: true })
        }).catch(err => {
          reject(new Error(`EPUB生成失败: ${err.message}`))
        })
        
      } catch (error) {
        reject(new Error(`处理PDF数据失败: ${error.message}`))
      }
    })
    
    pdfParser.loadPDF(inputPath)
  })
}