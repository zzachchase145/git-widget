#if os(iOS)
import SwiftUI

extension View {
    // Keep short forms centred, but let the keyboard and larger type reduce the viewport.
    func phoneContent() -> some View {
        GeometryReader { viewport in
            ScrollView {
                self
                    .frame(maxWidth: 420)
                    .frame(maxWidth: .infinity, minHeight: viewport.size.height)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .multilineTextAlignment(.center)
        .buttonStyle(.bordered)
        .controlSize(.large)
    }
}
#endif
