import Combine
import NetworkLayer

func firstValue<Output>(
    _ publisher: AnyPublisher<Output, NetworkError>
) async throws -> Output {
    for try await value in publisher.values {
        return value
    }
    throw CancellationError()
}
