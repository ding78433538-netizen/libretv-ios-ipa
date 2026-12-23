import SwiftUI
import WebKit

@main
struct LibreTVApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @AppStorage("libretv.serverURL") private var serverURL = ""
    @State private var showingSettings = false
    @State private var reloadToken = UUID()

    private var validURL: URL? {
        let trimmed = serverURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let candidate = trimmed.contains("://") ? trimmed : "https://\(trimmed)"
        guard let url = URL(string: candidate),
              let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              url.host != nil else {
            return nil
        }
        return url
    }

    var body: some View {
        Group {
            if let url = validURL {
                ZStack(alignment: .bottomTrailing) {
                    WebView(url: url, reloadToken: reloadToken)
                        .ignoresSafeArea(edges: .bottom)

                    HStack(spacing: 10) {
                        Button {
                            reloadToken = UUID()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .frame(width: 42, height: 42)
                        }
                        .accessibilityLabel("重新加载")

                        Button {
                            showingSettings = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .frame(width: 42, height: 42)
                        }
                        .accessibilityLabel("设置服务器")
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .background(.black.opacity(0.55), in: Capsule())
                    .padding(.trailing, 16)
                    .padding(.bottom, 18)
                }
            } else {
                ServerSettingsView(serverURL: $serverURL)
            }
        }
        .sheet(isPresented: $showingSettings) {
            NavigationStack {
                ServerSettingsView(serverURL: $serverURL)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("完成") { showingSettings = false }
                        }
                    }
            }
        }
    }
}

struct ServerSettingsView: View {
    @Binding var serverURL: String
    @State private var draft = ""
    @State private var errorMessage: String?

    var body: some View {
        Form {
            Section {
                TextField("https://你的-libretv-地址", text: $draft)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .keyboardType(.URL)

                Button("保存并打开") {
                    save()
                }
                .font(.headline)
            } header: {
                Text("LibreTV 服务器")
            } footer: {
                Text("填写你自己部署的 LibreTV 网址。LibreTV 是服务端应用，IPA 本身不内置服务器和视频源。")
            }

            if let errorMessage {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("LibreTV")
        .onAppear {
            draft = serverURL
        }
    }

    private func save() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        let candidate = trimmed.contains("://") ? trimmed : "https://\(trimmed)"
        guard let url = URL(string: candidate),
              let scheme = url.scheme?.lowercased(),
              ["http", "https"].contains(scheme),
              url.host != nil else {
            errorMessage = "网址格式不正确，请检查后重试。"
            return
        }
        errorMessage = nil
        serverURL = candidate
    }
}

struct WebView: UIViewRepresentable {
    let url: URL
    let reloadToken: UUID

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.allowsInlineMediaPlayback = true
        configuration.allowsPictureInPictureMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.websiteDataStore = .default()

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.load(URLRequest(url: url))
        context.coordinator.loadedURL = url
        context.coordinator.reloadToken = reloadToken
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        if context.coordinator.loadedURL != url {
            context.coordinator.loadedURL = url
            context.coordinator.reloadToken = reloadToken
            webView.load(URLRequest(url: url))
        } else if context.coordinator.reloadToken != reloadToken {
            context.coordinator.reloadToken = reloadToken
            webView.reload()
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        var loadedURL: URL?
        var reloadToken: UUID?
    }
}
