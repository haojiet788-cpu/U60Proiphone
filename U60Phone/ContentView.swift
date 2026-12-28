import SwiftUI

struct ContentView: View {
    /// 路由器地址（不含 http://），默认 U60 Pro OpenU60 面板
    @AppStorage("routerAddress") private var routerAddress: String = "192.168.0.1:9090"

    @State private var canGoBack = false
    @State private var isLoading = false
    @State private var loadFailed = false
    @State private var action: WebView.WebAction?
    @State private var showSettings = false
    /// 地址变更后递增，强制重建 WebView 加载新地址
    @State private var reloadToken = 0

    private var panelURL: URL {
        let trimmed = routerAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        let withScheme = trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://")
            ? trimmed : "http://" + trimmed
        return URL(string: withScheme) ?? URL(string: "http://192.168.0.1:9090")!
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                WebView(url: panelURL,
                        canGoBack: $canGoBack,
                        isLoading: $isLoading,
                        loadFailed: $loadFailed,
                        action: $action)
                    .id(reloadToken)

                if loadFailed {
                    failureView
                } else if isLoading {
                    ProgressView()
                        .scaleEffect(1.4)
                        .padding(16)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
            }

            Divider()
            toolbar
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(routerAddress: $routerAddress) {
                loadFailed = false
                reloadToken += 1
            }
        }
    }

    private var failureView: some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 52))
                .foregroundStyle(.secondary)
            Text("打不开 U60 面板")
                .font(.title3.bold())
            Text("请确认：\n1. iPhone 已连上 U60 Pro 的 Wi-Fi\n2. U60 已开机，OpenU60 正常运行\n3. 首次打开时已允许「本地网络」权限\n（设置 → 隐私与安全性 → 本地网络）")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Text("当前地址：\(panelURL.absoluteString)")
                .font(.footnote)
                .foregroundStyle(.tertiary)
            Button {
                action = .home
            } label: {
                Label("重试", systemImage: "arrow.clockwise")
                    .frame(minWidth: 120)
            }
            .buttonStyle(.borderedProminent)
            Button("修改路由器地址") {
                showSettings = true
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }

    private var toolbar: some View {
        HStack {
            toolbarButton(title: "后退", icon: "chevron.left", enabled: canGoBack) {
                action = .back
            }
            Spacer()
            toolbarButton(title: "首页", icon: "house", enabled: true) {
                action = .home
            }
            Spacer()
            toolbarButton(title: "刷新", icon: "arrow.clockwise", enabled: true) {
                action = .reload
            }
            Spacer()
            toolbarButton(title: "设置", icon: "gearshape", enabled: true) {
                showSettings = true
            }
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
    }

    private func toolbarButton(title: String, icon: String, enabled: Bool,
                               perform: @escaping () -> Void) -> some View {
        Button(action: perform) {
            VStack(spacing: 2) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(title)
                    .font(.caption2)
            }
        }
        .disabled(!enabled)
    }
}

struct SettingsView: View {
    @Binding var routerAddress: String
    var onSave: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var draft: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("192.168.0.1:9090", text: $draft)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                } header: {
                    Text("路由器地址")
                } footer: {
                    Text("不用填 http://。默认是 U60 Pro 的 OpenU60 面板地址 192.168.0.1:9090。如果你在面板里改过路由器网段，改成新地址即可。")
                }
                Section {
                    Button("恢复默认地址") {
                        draft = "192.168.0.1:9090"
                    }
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            routerAddress = trimmed
                            onSave()
                        }
                        dismiss()
                    }
                }
            }
            .onAppear { draft = routerAddress }
        }
        .presentationDetents([.medium])
    }
}
