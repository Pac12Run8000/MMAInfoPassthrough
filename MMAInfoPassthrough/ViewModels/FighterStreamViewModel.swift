import SwiftUI
import Combine

final class FighterStreamViewModel: ObservableObject {
    @Published var fighters: [MMAFighter] = []

    private let service = MockStreamingFighterService()
    private var cancellables = Set<AnyCancellable>()

    func startStreaming() {
        service.streamFighters(interval: 3.0)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { print("Stream completed:", $0) },
                receiveValue: { [weak self] fighter in
                    self?.fighters.append(fighter)
                }
            )
            .store(in: &cancellables)
    }
}
