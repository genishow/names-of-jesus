import StoreKit
import SwiftUI

/// The one purchase that opens the full version. All the store code is here, so a yearly plan can be added later.
@MainActor
final class PurchaseStore: ObservableObject {
    @Published private(set) var state: PurchaseState = .unknown
    /// The price the store returns. The app never writes a price itself.
    @Published private(set) var price: String?
    @Published private(set) var busy = false
    /// Set for a moment after a purchase, to say thank you.
    @Published var justUnlocked = false

    private var product: Product?
    private var updates: Task<Void, Never>?

    var isFull: Bool { state.isFull }
    var access: Access { Access(isFull: isFull) }

    init() {
        if Launch.isUITest || Launch.isUnitTest {
            state = Launch.full ? .full : .free
            return
        }
        updates = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let t) = result { await t.finish() }
                await self?.refresh()
            }
        }
        Task { await load() }
    }

    deinit { updates?.cancel() }

    func load() async {
        await refresh()
        if product == nil {
            product = try? await Product.products(for: [AppConfig.fullVersionProductID]).first
            price = product?.displayPrice
        }
    }

    /// Reads what the person owns. A failure leaves the app quietly on the free version.
    func refresh() async {
        var owned = Set<String>()
        for await result in Transaction.currentEntitlements {
            if case .verified(let t) = result, t.revocationDate == nil { owned.insert(t.productID) }
        }
        let was = state
        state = PurchaseState.from(ownedProductIDs: owned)
        if was == .free && state == .full { justUnlocked = true }
    }

    func buy() async {
        guard !busy else { return }
        if product == nil { await load() }
        guard let product else { return }
        busy = true
        defer { busy = false }
        guard let result = try? await product.purchase() else { return }
        if case .success(let verification) = result, case .verified(let t) = verification {
            await t.finish()
            await refresh()
        }
    }

    func restore() async {
        guard !busy else { return }
        busy = true
        defer { busy = false }
        try? await AppStore.sync()
        await refresh()
    }
}
