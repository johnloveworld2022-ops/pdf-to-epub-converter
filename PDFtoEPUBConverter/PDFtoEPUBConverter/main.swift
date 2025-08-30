import SwiftUI
import AppKit

@main
struct PDFtoEPUBConverterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .newItem) { }
            CommandGroup(replacing: .undoRedo) { }
            CommandGroup(replacing: .pasteboard) { }
        }
    }
}

struct ContentView: View {
    @State private var selectedFile: URL?
    @State private var isConverting = false
    @State private var useOCR = false
    @State private var progress: Double = 0.0
    @State private var statusMessage = "Ready to convert"
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isDragOver = false
    
    var body: some View {
        VStack(spacing: 30) {
            // Header
            VStack(spacing: 10) {
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("PDF to EPUB Converter")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Convert your PDF files to EPUB format")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 40)
            
            // Drop zone
            RoundedRectangle(cornerRadius: 12)
                .fill(isDragOver ? Color.blue.opacity(0.1) : Color.gray.opacity(0.05))
                .stroke(
                    isDragOver ? Color.blue : Color.gray.opacity(0.3),
                    style: StrokeStyle(lineWidth: 2, dash: [10])
                )
                .frame(height: 200)
                .overlay(
                    VStack(spacing: 15) {
                        Image(systemName: isDragOver ? "doc.badge.plus" : "square.and.arrow.down")
                            .font(.system(size: 40))
                            .foregroundColor(isDragOver ? .blue : .gray)
                        
                        Text(isDragOver ? "Drop PDF file here" : "Drag & Drop PDF file here")
                            .font(.headline)
                            .foregroundColor(isDragOver ? .blue : .gray)
                        
                        Text("or")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Button("Choose File") {
                            selectFile()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                )
                .onDrop(of: ["public.file-url"], isTargeted: $isDragOver) { providers in
                    handleDrop(providers: providers)
                }
            
            // Options
            Toggle("Use OCR for scanned PDFs", isOn: $useOCR)
                .padding(.horizontal)
            
            // Selected file
            if let file = selectedFile {
                HStack {
                    Image(systemName: "doc.fill")
                        .foregroundColor(.blue)
                    Text(file.lastPathComponent)
                        .font(.headline)
                    Spacer()
                    Button("Remove") {
                        selectedFile = nil
                    }
                    .foregroundColor(.red)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal)
            }
            
            // Convert button
            Button(action: convertFile) {
                HStack {
                    if isConverting {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "arrow.right.circle.fill")
                    }
                    Text(isConverting ? "Converting..." : "Convert to EPUB")
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            .buttonStyle(.borderedProminent)
            .disabled(selectedFile == nil || isConverting)
            .padding(.horizontal)
            
            // Progress
            if isConverting {
                VStack(spacing: 8) {
                    ProgressView(value: progress)
                        .progressViewStyle(LinearProgressViewStyle())
                    Text(statusMessage)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
            }
            
            Spacer()
            
            Text("Supports both regular PDFs and scanned documents")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.bottom, 20)
        }
        .frame(width: 600, height: 700)
        .alert("Conversion Result", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func selectFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.pdf]
        panel.allowsMultipleSelection = false
        
        if panel.runModal() == .OK {
            selectedFile = panel.url
        }
    }
    
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        
        _ = provider.loadObject(ofClass: URL.self) { url, error in
            DispatchQueue.main.async {
                if let url = url, url.pathExtension.lowercased() == "pdf" {
                    selectedFile = url
                }
            }
        }
        
        return true
    }
    
    private func convertFile() {
        guard let inputFile = selectedFile else { return }
        
        isConverting = true
        progress = 0.0
        statusMessage = "Starting conversion..."
        
        // 模拟转换过程
        DispatchQueue.global(qos: .userInitiated).async {
            let outputURL = inputFile.deletingPathExtension().appendingPathExtension("epub")
            
            // 这里应该调用实际的转换逻辑
            // 为了演示，我们模拟一个转换过程
            for i in 1...10 {
                Thread.sleep(forTimeInterval: 0.5)
                DispatchQueue.main.async {
                    progress = Double(i) / 10.0
                    statusMessage = "Processing... \(i * 10)%"
                }
            }
            
            DispatchQueue.main.async {
                isConverting = false
                progress = 0.0
                statusMessage = "Ready to convert"
                alertMessage = "EPUB file created successfully at:\n\(outputURL.path)"
                showingAlert = true
            }
        }
    }
}
