import Foundation

/// What the free version and the full version open.
struct Access: Equatable {
    let isFull: Bool

    func categoryOpen(_ order: Int) -> Bool { isFull || AppConfig.freeCategories.contains(order) }
    /// "What the book says" and the history of a name.
    func detailOpen(_ e: NameEntry) -> Bool { categoryOpen(e.themeOrder) }
    /// The number of names in the free categories.
    static func freeCount(_ catalog: NameCatalog) -> Int {
        catalog.entries.filter { AppConfig.freeCategories.contains($0.themeOrder) }.count
    }
}

/// The purchase, as the rest of the app sees it.
enum PurchaseState: Equatable {
    case unknown, free, full
    var isFull: Bool { self == .full }

    /// The state after the store reports the products the person owns.
    static func from(ownedProductIDs: Set<String>) -> PurchaseState {
        ownedProductIDs.contains(AppConfig.fullVersionProductID) ? .full : .free
    }
}
