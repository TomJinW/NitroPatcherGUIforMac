//
//  ContentView.swift
//  NitroPatcherGUIforMac
//
//  Created by Tom on 8/25/25.
//

import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var originalPath: String = ""
    @State private var patchPath: String = ""
    @State private var outputPath: String = ""
    @State private var isRunning: Bool = false
    @State private var buttonString: String = "开始"
    
    @State private var showingAlert = false
    @State private var alertText = ""

    private let labelWidth: CGFloat = 110
    
    func openFilePanel(title: String,
                       allowedExtensions exts: [String]) -> String? {
        let panel = NSOpenPanel()
        panel.title = title
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.allowedContentTypes = exts.compactMap { UTType(filenameExtension: $0) }
        return panel.runModal() == .OK ? panel.url?.path : nil
    }

    /// 保存文件
    func saveFilePanel(title: String,
                       suggestedName: String,
                       allowedExtension ext: String) -> String? {
        let panel = NSSavePanel()
        panel.title = title
        panel.nameFieldStringValue = suggestedName
        panel.allowedContentTypes = [UTType(filenameExtension: ext)].compactMap { $0 }
        return panel.runModal() == .OK ? panel.url?.path : nil
    }
    
    
    func runTool(arguments: [String]) throws -> (exitCode: Int32, stdout: String, stderr: String) {
        guard let url = Bundle.main.url(forAuxiliaryExecutable: "NitroPatcherCli") else {
            throw NSError(domain: "App", code: 1, userInfo: [NSLocalizedDescriptionKey: "找不到嵌入的可执行文件"])
        }

        let task = Process()
        task.executableURL = url
        task.arguments = arguments

        let outPipe = Pipe()
        let errPipe = Pipe()
        task.standardOutput = outPipe
        task.standardError  = errPipe

        try task.run()
        task.waitUntilExit()

        let stdout = String(data: outPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        let stderr = String(data: errPipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
        return (task.terminationStatus, stdout, stderr)
    }
    
    var body: some View {

        VStack(spacing: 8) {
            // 三行输入
            LabeledPathRow(title: "原始 ROM：",
                           text: $originalPath,
                           labelWidth: labelWidth) {
                if let path = openFilePanel(title: "选择原始 .nds ROM",
                                            allowedExtensions: ["nds"]) {
                    originalPath = path
                }
            }

            LabeledPathRow(title: "补丁包：",
                           text: $patchPath,
                           labelWidth: labelWidth) {
                if let path = openFilePanel(title: "选择 .xzp 补丁文件",
                                            allowedExtensions: ["xzp"]) {
                    patchPath = path
                }
            }

            LabeledPathRow(title: "输出 ROM：",
                           text: $outputPath,
                           labelWidth: labelWidth) {
                if let path = saveFilePanel(title: "选择输出 ROM 路径",
                                            suggestedName: "patched.nds",
                                            allowedExtension: "nds") {
                    outputPath = path
                }
            }

            // 大按钮
            Button {
                // 这里可以调用实际的打补丁逻辑
                // demo：只做校验并弹窗
                guard !originalPath.isEmpty,
                      !patchPath.isEmpty,
                      !outputPath.isEmpty else {
                    alertText = "请先选择三项路径后再开始。"
                    showingAlert = true
                    return
                }
                buttonString = "运行中..."
                isRunning = true
                DispatchQueue.global().async {
                    do {
                        let result = try runTool(arguments: [originalPath,patchPath,outputPath])
                        alertText = result.stdout + "\n" + result.stderr
                    }catch{
                        alertText = "运行出错：\(error)"
                    }
                    DispatchQueue.main.async {
                        buttonString = "开始"
                        showingAlert = true
                        isRunning = false
                    }
                }
                
                
            } label: {
                Text(buttonString)
                    .font(.system(size: 24, weight: .semibold))
                    .frame(width: 200, height: 64)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
            .disabled(originalPath.isEmpty || patchPath.isEmpty || outputPath.isEmpty || isRunning)

//            Spacer()

            // 底部作者/版本
            VStack {
                Text("界面作者: Tom  版本: \(appVersionString()) https://github.com/TomJinW/NitroPatcherGUIforMac")
                    .foregroundColor(.secondary)
                    .font(.system(size: 14))
                Text("NitroPatcherCli 作者:Xzonn  版本: 1.6.0 https://github.com/Xzonn/NitroPatcher")
                    .foregroundColor(.secondary)
                    .font(.system(size: 14))
            }
        }
//        .padding(24)
        .alert("提示", isPresented: $showingAlert) {
            Button("好", role: .cancel) {}
        } message: {
            Text(alertText)
        }
    }
    
    func appVersionString() -> String {
        let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        return v ?? "1.0.0"
    }
}


struct LabeledPathRow: View {
    let title: String
    @Binding var text: String
    let labelWidth: CGFloat
    var browseAction: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Text(title)
                .frame(width: labelWidth, alignment: .trailing)
                .font(.title3)

            TextField("", text: $text)
                .textFieldStyle(.roundedBorder)
                .font(.title3)
                .frame(minHeight: 40)

            Button("…", action: browseAction)
                .font(.title2)
                .frame(width: 54, height: 40)
                .buttonStyle(.bordered)
        }
    }
}

#Preview {
    ContentView()
}
