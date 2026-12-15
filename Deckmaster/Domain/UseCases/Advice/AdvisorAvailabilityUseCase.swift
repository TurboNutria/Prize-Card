/// Whether Apple Intelligence can explain suggestions and advise on this device.
struct AdvisorAvailabilityUseCase {
    let advisor: any DeckAdvising

    func execute() -> AdvisorAvailability {
        advisor.availability
    }
}
