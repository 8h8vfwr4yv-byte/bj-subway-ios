import SwiftUI

enum SimState {
    case idle
    case running
    case done
}

struct SimView: View {
    var onEnter: () -> Void

    @State private var state: SimState = .idle
    @State private var stepIndex = 0
    @State private var progress = 0.0
    @State private var showSettings = false
    @State private var showAbout = false
    @State private var respringing = false

    private let steps = [
        "正在寻找漏洞…",
        "正在绕过签名检查…",
        "正在注入插件…",
        "正在安装 Sileo…",
        "正在重启 SpringBoard…",
    ]

    var body: some View {
        ZStack {
            background
            ScrollView {
                VStack(spacing: 22) {
                    header
                    menuCard
                    jailbreakArea
                    if state == .done {
                        slogan
                    }
                }
                .frame(maxWidth: 560)
                .padding(.horizontal, 20)
                .padding(.vertical, 28)
                .frame(maxWidth: .infinity)
            }
            if respringing {
                respringOverlay
            }
        }
        .sheet(isPresented: $showSettings) { SimSettingsSheet() }
        .sheet(isPresented: $showAbout) { SimAboutSheet() }
    }

    private var background: some View {
        LinearGradient(
            colors: [
                Color(red: 0.00, green: 0.72, blue: 0.45),
                Color(red: 0.00, green: 0.55, blue: 0.55),
                Color(red: 0.02, green: 0.35, blue: 0.45),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("Dopamine")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("iOS 15.0 - 27.3 (A9-A20)")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
            Text("整活模拟器 · 不真越狱")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.65))
        }
        .padding(.top, 24)
    }

    private var menuCard: some View {
        VStack(spacing: 0) {
            menuRow(icon: "gearshape.fill", title: "设置", chevron: true) {
                showSettings = true
            }
            Divider().overlay(.white.opacity(0.25))
            menuRow(icon: "arrow.clockwise", title: "重启 SpringBoard", chevron: false) {
                fakeRespring()
            }
            Divider().overlay(.white.opacity(0.25))
            menuRow(icon: "arrow.counterclockwise.circle.fill", title: "重启用户空间", chevron: false) {
                fakeRespring()
            }
            Divider().overlay(.white.opacity(0.25))
            menuRow(icon: "info.circle.fill", title: "关于", chevron: true) {
                showAbout = true
            }
        }
        .padding(.horizontal, 6)
        .glassEffect(in: .rect(cornerRadius: 22))
    }

    private func menuRow(icon: String, title: String, chevron: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.body)
                    .frame(width: 26)
                Text(title)
                    .font(.body)
                Spacer()
                if chevron {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .opacity(0.6)
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 15)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var jailbreakArea: some View {
        switch state {
        case .idle:
            Button {
                startFakeJailbreak()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "lock.open.fill")
                    Text("越狱")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            .buttonStyle(.glassProminent)
            .tint(.white.opacity(0.35))
            .foregroundStyle(.white)
        case .running:
            VStack(spacing: 10) {
                ProgressView(value: progress)
                    .tint(.white)
                Text(steps[min(stepIndex, steps.count - 1)])
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(18)
            .glassEffect(in: .rect(cornerRadius: 20))
        case .done:
            HStack(spacing: 8) {
                Image(systemName: "lock.open.fill")
                Text("已越狱")
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundStyle(.white.opacity(0.85))
            .glassEffect(in: .rect(cornerRadius: 20))
        }
    }

    private var slogan: some View {
        Text("有福我享，没福我硬抢，爱你老己❤️！")
            .font(.headline)
            .foregroundStyle(.white)
            .multilineTextAlignment(.center)
            .padding(.top, 10)
            .transition(.opacity.combined(with: .move(edge: .bottom)))
    }

    private var respringOverlay: some View {
        ZStack {
            Color.black.opacity(0.92)
            VStack(spacing: 14) {
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.4)
                Text("正在重启…（假的）")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .ignoresSafeArea()
        .transition(.opacity)
    }

    private func startFakeJailbreak() {
        state = .running
        stepIndex = 0
        progress = 0
        Task {
            for i in steps.indices {
                stepIndex = i
                withAnimation(.linear(duration: 1.1)) {
                    progress = Double(i + 1) / Double(steps.count)
                }
                try? await Task.sleep(nanoseconds: 1_150_000_000)
            }
            withAnimation {
                state = .done
            }
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            onEnter()
        }
    }

    private func fakeRespring() {
        withAnimation { respringing = true }
        Task {
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            withAnimation { respringing = false }
        }
    }
}

struct SimSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var fakeInject = true
    @State private var fakeHide = false
    @State private var actingLevel = 0.8

    var body: some View {
        NavigationStack {
            Form {
                Section("越狱设置（模拟）") {
                    Toggle("假装注入插件", isOn: $fakeInject)
                    Toggle("假装隐藏越狱", isOn: $fakeHide)
                }
                Section("演技强度") {
                    Slider(value: $actingLevel, in: 0...1)
                    Text("演技越强，进度条越像真的。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}

struct SimAboutSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                Image(systemName: "theatermasks.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(Color(red: 0.00, green: 0.60, blue: 0.48))
                Text("这是一个假越狱模拟器")
                    .font(.title3.bold())
                Text("点什么都不会真的越狱，不会装插件，也不会改系统。演完就进地铁换乘指南，图一乐。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Spacer()
            }
            .padding(24)
            .navigationTitle("关于")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}
