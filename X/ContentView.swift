//
//  ContentView.swift
//  X
//
//  Created by 陈亿强 on 2025/7/1.
//

import SwiftUI

struct ContentView: View {
    @State private var timer: Timer? = nil
    @State private var timeElapsed: Int = 0
    @State private var isRunning: Bool = false
    @State private var selectedType: String = "学习"
    @State private var newType: String = ""
    @State private var types: [String] = ["学习", "运动", "工作", "休息", "娱乐"]
    @State private var stats: [String: Int] = [:]
    @Namespace private var timerAnim
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.15), Color.white]), startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 24) {
                GroupBox(label: Label("类型选择与添加", systemImage: "tag").font(.headline)) {
                    HStack {
                        Picker("类型", selection: $selectedType) {
                            ForEach(types, id: \.self) { type in
                                Text(type)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .frame(width: 100)
                        TextField("新类型", text: $newType)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 100)
                        Button {
                            let trimmed = newType.trimmingCharacters(in: .whitespaces)
                            guard !trimmed.isEmpty, !types.contains(trimmed) else { return }
                            types.append(trimmed)
                            newType = ""
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.blue)
                    }
                    .padding(.vertical, 4)
                }
                .padding(.horizontal)
                
                GroupBox(label: Label("计时器", systemImage: "timer").font(.headline)) {
                    VStack(spacing: 12) {
                        Text(timeString(from: timeElapsed))
                            .font(.system(size: 56, weight: .bold, design: .monospaced))
                            .foregroundColor(.blue)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.7))
                            .cornerRadius(16)
                            .shadow(color: .blue.opacity(0.08), radius: 8, x: 0, y: 4)
                            .animation(.easeInOut, value: timeElapsed)
                        HStack(spacing: 24) {
                            Button(action: startTimer) {
                                Label("开始", systemImage: "play.fill")
                                    .frame(width: 70)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.blue)
                            .disabled(isRunning)
                            Button(action: pauseTimer) {
                                Label("暂停", systemImage: "pause.fill")
                                    .frame(width: 70)
                            }
                            .buttonStyle(.bordered)
                            .tint(.orange)
                            .disabled(!isRunning)
                            Button(action: stopTimer) {
                                Label("停止", systemImage: "stop.fill")
                                    .frame(width: 70)
                            }
                            .buttonStyle(.bordered)
                            .tint(.red)
                            .disabled(!isRunning && timeElapsed == 0)
                        }
                        .font(.title3)
                        .padding(.top, 4)
                    }
                    .padding(.vertical, 8)
                }
                .padding(.horizontal)
                
                GroupBox(label: Label("统计信息", systemImage: "chart.bar").font(.headline)) {
                    if stats.values.reduce(0, +) == 0 {
                        Text("暂无统计数据")
                            .foregroundColor(.secondary)
                            .padding(.vertical, 8)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(types, id: \.self) { type in
                                    let seconds = stats[type] ?? 0
                                    if seconds > 0 {
                                        VStack(spacing: 8) {
                                            Image(systemName: icon(for: type))
                                                .font(.title2)
                                                .foregroundColor(.blue)
                                            Text(type)
                                                .font(.headline)
                                            Text(timeString(from: seconds))
                                                .font(.system(.body, design: .monospaced))
                                                .foregroundColor(.primary)
                                        }
                                        .padding()
                                        .background(Color.white.opacity(0.85))
                                        .cornerRadius(14)
                                        .shadow(color: .gray.opacity(0.08), radius: 6, x: 0, y: 2)
                                    }
                                }
                            }
                            .padding(.vertical, 8)
                        }
                    }
                }
                .padding(.horizontal)
                Spacer()
            }
            .padding(.top, 24)
        }
    }
    
    func timeString(from seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
    
    func startTimer() {
        if !isRunning {
            isRunning = true
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                timeElapsed += 1
            }
        }
    }
    
    func pauseTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
        if timeElapsed > 0 {
            stats[selectedType, default: 0] += timeElapsed
        }
        timeElapsed = 0
        isRunning = false
    }
    
    func icon(for type: String) -> String {
        switch type {
        case "学习": return "book.fill"
        case "运动": return "figure.walk"
        case "工作": return "laptopcomputer"
        case "休息": return "bed.double.fill"
        case "娱乐": return "gamecontroller.fill"
        default: return "tag.fill"
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
