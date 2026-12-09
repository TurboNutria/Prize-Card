/// What the watch does with what arrives from the iPhone.
protocol WatchConnectionReceiving: AnyObject {
    func receive(_ snapshot: WatchSnapshot)
    func receiveThumbnail(cardID: String)
    /// The link opened, or the iPhone came within reach: time to send and ask.
    func connectionBecameReady() async
}
