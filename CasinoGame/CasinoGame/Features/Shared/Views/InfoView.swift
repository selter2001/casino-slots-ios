import SwiftUI

struct InfoView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // App name and version
                VStack(spacing: 8) {
                    Text("Casino Game")
                        .font(Theme.titleFont)
                        .foregroundStyle(Theme.gold)

                    Text("Version \(Theme.appVersion)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 24)

                Divider()
                    .background(Theme.gold.opacity(0.3))
                    .padding(.horizontal)

                // Legal Disclaimer
                VStack(alignment: .leading, spacing: 12) {
                    Text("Legal Disclaimer")
                        .font(.headline)
                        .foregroundStyle(Theme.gold)

                    Text(Theme.disclaimerFull)
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: Theme.cornerRadius)
                        .fill(Theme.backgroundLight)
                )
                .padding(.horizontal)

                // Age Rating
                VStack(alignment: .leading, spacing: 12) {
                    Text("Age Rating")
                        .font(.headline)
                        .foregroundStyle(Theme.gold)

                    Text("This app is rated 17+ and contains Simulated Gambling content.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: Theme.cornerRadius)
                        .fill(Theme.backgroundLight)
                )
                .padding(.horizontal)

                // Privacy
                VStack(alignment: .leading, spacing: 12) {
                    Text("Privacy")
                        .font(.headline)
                        .foregroundStyle(Theme.gold)

                    Text("This app does not collect, store, or share any personal data. All game data is stored locally on your device.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: Theme.cornerRadius)
                        .fill(Theme.backgroundLight)
                )
                .padding(.horizontal)

                Spacer(minLength: 24)
            }
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}
