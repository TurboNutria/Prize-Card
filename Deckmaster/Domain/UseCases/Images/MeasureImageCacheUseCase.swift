struct MeasureImageCacheUseCase {
    private let images: any ImageCaching

    init(images: any ImageCaching) {
        self.images = images
    }

    func execute() async -> ImageDiskUsage {
        await images.diskUsage()
    }
}
