import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @StateObject private var converter = PDFConverter()
    @State private var isDragOver = false
    @State private var showingFilePicker = false
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var alertTitle = ""
    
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
                
                Text("Convert your PDF files to EPUB format with OCR support")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 40)
            
            // Main conversion area
            VStack(spacing: 20) {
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
                                showingFilePicker = true
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    )
                    .onDrop(of: [UTType.pdf], isTargeted: $isDragOver) { providers in
                        handleDrop(providers: providers)
                    }
                
                // Options
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Toggle("Use OCR for scanned PDFs", isOn: $converter.useOCR)
                        Spacer()
                        Image(systemName: "info.circle")
                            .foregroundColor(.blue)
                            .help("Enable OCR to extract text from scanned PDF images")
                    }
                    
                    if converter.useOCR {
                        Text("OCR will process images in PDF to extract text. This may take longer.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal)
                
                // Selected file info
                if let selectedFile = converter.selectedFile {
                    HStack {
                        Image(systemName: "doc.fill")
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(selectedFile.lastPathComponent)
                                .font(.headline)
                            
                            Text(formatFileSize(getFileSize(url: selectedFile)))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button("Remove") {
                            converter.selectedFile = nil
                        }
                        .buttonStyle(.borderless)
                        .foregroundColor(.red)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                }
                
                // Convert button
                Button(action: {
                    Task {
                        await convertFile()
                    }
                }) {
                    HStack {
                        if converter.isConverting {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "arrow.right.circle.fill")
                        }
                        
                        Text(converter.isConverting ? "Converting..." : "Convert to EPUB")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                }
                .buttonStyle(.borderedProminent)
                .disabled(converter.selectedFile == nil || converter.isConverting)
                
                // Progress
                if converter.isConverting {
                    VStack(spacing: 8) {
                        ProgressView(value: converter.progress)
                            .progressViewStyle(LinearProgressViewStyle())
                        
                        Text(converter.statusMessage)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            // Footer
            Text("Supports both regular PDFs and scanned documents with OCR")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.bottom, 20)
        }
        .frame(width: 600, height: 700)
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [UTType.pdf],
            allowsMultipleSelection: false
        ) { result in
            handleFileSelection(result: result)
        }
        .alert(alertTitle, isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        
        provider.loadItem(forTypeIdentifier: UTType.pdf.identifier, options: nil) { item, error in
            DispatchQueue.main.async {
                if let url = item as? URL {
                    converter.selectedFile = url
                } else if let data = item as? Data {
                    // Handle data if needed
                }
            }
        }
        
        return true
    }
    
    private func handleFileSelection(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            if let url = urls.first {
                converter.selectedFile = url
            }
        case .failure(let error):
            showAlert(title: "Error", message: "Failed to select file: \(error.localizedDescription)")
        }
    }
    
    private func convertFile() async {
        guard let inputFile = converter.selectedFile else { return }
        
        do {
            let outputURL = try await converter.convertPDFToEPUB(inputURL: inputFile)
            showAlert(title: "Success", message: "EPUB file created successfully at:\n\(outputURL.path)")
        } catch {
            showAlert(title: "Conversion Failed", message: error.localizedDescription)
        }
    }
    
    private func showAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showingAlert = true
    }
    
    private func getFileSize(url: URL) -> Int64 {
        do {
            let resources = try url.resourceValues(forKeys: [.fileSizeKey])
            return Int64(resources.fileSize ?? 0)
        } catch {
            return 0
        }
    }
    
    private func formatFileSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}

#Preview {
    ContentView()
}