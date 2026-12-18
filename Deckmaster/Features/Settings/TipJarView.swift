import StoreKit
import SwiftUI

struct TipJarView: View {
    private enum Phase {
        case loading, unavailable, ready([Product]), message(LocalizedStringResource)
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.purchase) private var purchase
    @State private var state = Phase.loading
    @State private var buying: String?
    @State private var attempt = 0

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(.settingsTipsIntro)
                }
                Section {
                    switch state {
                    case .loading:
                        ProgressView()
                    case .unavailable:
                        Text(.settingsTipsUnavailable)
                        Button(.settingsTipsRetry) { attempt += 1 }
                    case .ready(let products):
                        ForEach(products) { product in
                            Button {
                                buying = product.id
                                Task { await tip(product) }
                            } label: {
                                HStack {
                                    Text(product.displayName)
                                    Spacer()
                                    if buying == product.id {
                                        ProgressView().controlSize(.small)
                                    }
                                    Text(product.displayPrice).bold()
                                }
                                .contentShape(Rectangle())
                            }
                            .disabled(buying != nil)
                        }
                    case .message(let message):
                        Text(message)
                    }
                }
            }
            .themedGroupedList()
            .navigationTitle(.settingsTipsTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonDoneButton) { dismiss() }
                }
            }
            .task(id: attempt) {
                state = .loading
                let products = try? await TipJar.products()
                guard !Task.isCancelled else { return }
                if let products, !products.isEmpty {
                    state = .ready(products)
                } else {
                    state = .unavailable
                }
            }
        }
        #if os(macOS)
        .frame(width: 440, height: 360)
        #endif
    }

    private func tip(_ product: Product) async {
        defer { buying = nil }
        do {
            switch try await purchase(product) {
            case .success(let result):
                state = await TipJar.finish(result) ? .message(.settingsTipsThanks) : .message(.settingsTipsFailed)
            case .pending:
                state = .message(.settingsTipsPending)
            case .userCancelled:
                break
            @unknown default:
                state = .message(.settingsTipsFailed)
            }
        } catch {
            state = .message(.settingsTipsFailed)
        }
    }
}
