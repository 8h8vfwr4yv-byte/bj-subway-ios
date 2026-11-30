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
    @State private var enteredGuide = false

    var body: some View {
        ZStack {
            if enteredGuide {
                GuideView(onReplay: {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        enteredGuide = false
                    }
                })
                .transition(.opacity)
            } else {
                SimView(onEnter: {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        enteredGuide = true
                    }
                })
                .transition(.opacity)
            }
        }
    }
}
