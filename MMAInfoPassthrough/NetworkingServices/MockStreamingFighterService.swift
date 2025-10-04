import Foundation
import Combine

final class MockStreamingFighterService {
    private let subject = PassthroughSubject<MMAFighter, Error>()
    private var cancellables = Set<AnyCancellable>()

    func streamFighters(interval: TimeInterval = 2.0) -> AnyPublisher<MMAFighter, Error> {
        // Load JSON
        guard let url = Bundle.main.url(forResource: "MMAFighters", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let response = try? JSONDecoder().decode(FightersResponse.self, from: data)
        else {
            return Fail(error: NSError(
                domain: "MockStreamingFighterService",
                code: 404,
                userInfo: [NSLocalizedDescriptionKey: "MMAFighters.json not found or invalid"]
            ))
            .eraseToAnyPublisher()
        }

        // Start emitting fighters one by one
        let fighters = response.fighters
        var index = 0

        Timer.publish(every: interval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if index < fighters.count {
                    self.subject.send(fighters[index])
                    index += 1
                } else {
                    self.subject.send(completion: .finished)
                }
            }
            .store(in: &cancellables)

        return subject.eraseToAnyPublisher()
    }
}
