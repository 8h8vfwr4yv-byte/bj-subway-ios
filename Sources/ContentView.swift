import SwiftUI

struct ContentView: View {
    @State private var reloadToken = 0

    var body: some View {
        ZStack(alignment: .top) {
            WebView(reloadToken: reloadToken)
                .ignoresSafeArea()

            HStack(spacing: 12) {
                Text("北京地铁快速换乘")
                    .font(.headline)
                    .lineLimit(1)

                Spacer()

                Button {
                    reloadToken += 1
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.body.weight(.semibold))
                }
                .buttonStyle(.glass)
                .accessibilityLabel("重新加载")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .glassEffect(in: .rect(cornerRadius: 22))
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
    }
}
