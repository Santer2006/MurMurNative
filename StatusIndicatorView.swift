import SwiftUI

struct StatusIndicatorView: View {
    var isRegistered: Bool = false
    var missedCalls: Int = 0
    var newMessages: Int = 0

    // колбэки для кликов
    var onMissedCallsTap: (() -> Void)? = nil
    var onMessagesTap:   (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(isRegistered ? Color.green : Color.gray.opacity(0.6))
                .frame(width: 10, height: 10)

            if missedCalls > 0 {
                Button(action: { onMissedCallsTap?() }) {
                    badge(icon: "phone.down.fill", text: "\(missedCalls)", tint: .red)
                }
                .buttonStyle(.plain)
            }

            if newMessages > 0 {
                Button(action: { onMessagesTap?() }) {
                    badge(icon: "envelope.fill", text: "\(newMessages)", tint: .blue)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .opacity(0.7)
        )
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
        )
    }

    @ViewBuilder
    private func badge(icon: String, text: String, tint: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
            Text(text)
                .font(.caption2).fontWeight(.semibold)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 8)
        .frame(height: 18)
        .background(Capsule().fill(tint.opacity(0.85)))
        .overlay(Capsule().stroke(.white.opacity(0.15), lineWidth: 0.5))
        .shadow(radius: 3, y: 1)
    }
}
