import Foundation
import SwiftUI

@MainActor
class PDFConverter: ObservableObject {
    @Published var selectedFile: URL?
    @Published var isConverting = false
    @Published var progress: Double = 0.0
    @Published var statusMessage = ""
    @Published var useOCR = false
    
    private let pythonScriptPath: String
    
    init() {
        // Get the path to the embedded Python script
        if let scriptPath = Bundle.main.path(forResource: "simple_pdf_to_epub", ofType: "py") {
            self.pythonScriptPath = scriptPath
        } else {
            // Fallback to bundled script location
            self.pythonScriptPath = Bundle.main.bundlePath + "/Contents/Resources/simple_pdf_to_epub.py"
        }
    }
    
    func convertPDFToEPUB(inputURL: URL) async throws -> URL {
        isConverting = true
        progress = 0.0
        statusMessage = "Preparing conversion..."
        
        defer {
            isConverting = false
            progress = 0.0
            statusMessage = ""
        }
        
        // Create output URL
        let outputURL = inputURL.deletingPathExtension().appendingPathExtension("epub")
        
        // Prepare Python command
        var arguments = [
            "/usr/bin/python3",
            pythonScriptPath,
            inputURL.path,
            "-o", outputURL.path
        ]
        
        if useOCR {
            arguments.append("--ocr")
        }
        
        arguments.append("--verbose")
        
        statusMessage = "Starting conversion..."
        progress = 0.1
        
        return try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/python3")
            process.arguments = Array(arguments.dropFirst())
            
            let pipe = Pipe()
            process.standardOutput = pipe
            process.standardError = pipe
            
            let outputHandle = pipe.fileHandleForReading
            
            // Monitor output for progress updates
            outputHandle.readabilityHandler = { handle in
                let data = handle.availableData
                if !data.isEmpty {
                    let output = String(data: data, encoding: .utf8) ?? ""
                    DispatchQueue.main.async {
                        self.parseProgressFromOutput(output)
                    }
                }
            }
            
            process.terminationHandler = { process in
                outputHandle.readabilityHandler = nil
                
                DispatchQueue.main.async {
                    if process.terminationStatus == 0 {
                        self.progress = 1.0
                        self.statusMessage = "Conversion completed!"
                        continuation.resume(returning: outputURL)
                    } else {
                        let error = NSError(
                            domain: "PDFConverterError",
                            code: Int(process.terminationStatus),
                            userInfo: [NSLocalizedDescriptionKey: "Conversion failed with exit code \(process.terminationStatus)"]
                        )
                        continuation.resume(throwing: error)
                    }
                }
            }
            
            do {
                try process.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    private func parseProgressFromOutput(_ output: String) {
        let lines = output.components(separatedBy: .newlines)
        
        for line in lines {
            // Parse progress from log messages
            if line.contains("正在 OCR 处理第") || line.contains("已处理第") {
                // Extract page numbers for progress calculation
                if let pageMatch = line.range(of: #"第 (\d+) 页"#, options: .regularExpression) {
                    let pageStr = String(line[pageMatch]).replacingOccurrences(of: "第 ", with: "").replacingOccurrences(of: " 页", with: "")
                    if let pageNum = Int(pageStr) {
                        // Estimate progress based on page number (assuming ~280 pages total)
                        let estimatedProgress = min(0.9, Double(pageNum) / 280.0)
                        progress = estimatedProgress
                        statusMessage = "Processing page \(pageNum)..."
                    }
                }
            } else if line.contains("成功提取了") {
                progress = 0.95
                statusMessage = "Creating EPUB file..."
            } else if line.contains("转换完成") {
                progress = 1.0
                statusMessage = "Conversion completed!"
            } else if line.contains("ERROR") || line.contains("失败") {
                statusMessage = "Error occurred during conversion"
            }
        }
    }
}

// MARK: - Error Types
enum PDFConverterError: LocalizedError {
    case fileNotFound
    case conversionFailed(String)
    case pythonNotFound
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "PDF file not found"
        case .conversionFailed(let message):
            return "Conversion failed: \(message)"
        case .pythonNotFound:
            return "Python interpreter not found"
        }
    }
}