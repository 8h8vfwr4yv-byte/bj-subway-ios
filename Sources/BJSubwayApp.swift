import SwiftUI

@main
struct BJSubwayApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
    @AppStorage("isFakeJailbroken") private var isFakeJailbroken = false

    var body: some View {
        ZStack {
            if isFakeJailbroken {
                GuideView(onReplay: {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        isFakeJailbroken = false
                    }
                })
                .transition(.opacity)
            } else {
                SimView(onEnter: {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        isFakeJailbroken = true
                    }
                })
                .transition(.opacity)
            }
        }
    }
}
