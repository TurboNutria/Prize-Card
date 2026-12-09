/// The sheets the binder page opens, one at a time.
enum BinderDetailSheet: String, Identifiable {
    case addCards
    case cover
    case proxies

    var id: String { rawValue }
}
