import SwiftUI

struct SpinButton: View {
    let isEnabled: Bool
    let isSpinning: Bool
    let action: () -> Void

    var body: some View {
        Button {
            HapticManager.shared.prepare()
            HapticManager.shared.spinStart()
            SoundManager.shared.spinStart()
            action()
        } label: {
            Text(isSpinning ? "SPINNING..." : "SPIN")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(width: 200, height: 56)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(isEnabled ? Theme.buttonGradient : LinearGradient(colors: [.gray], startPoint: .top, endPoint: .bottom))
                )
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.5)
        .scaleEffect(isSpinning ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSpinning)
    }
}
