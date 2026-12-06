/// Browsing images download again when needed. The art of the trainer's own
/// cards stays, and the collection is not affected.
struct ClearImageCacheUseCase {
    private let images: any ImageCaching

    init(images: any ImageCaching) {
        self.images = images
    }

    func execute() {
        images.removeBrowsingImages()
    }
}
