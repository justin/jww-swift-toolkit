import Testing
import JWWNetworking

struct RetryPolicyDelayTests {
    @Test
    func testExponentialDelayStartsAtOneAndRespectsCap() throws {
        let policy = try RetryPolicy(schedule: .exponential(initialDelay: 2, multiplier: 2, maximumDelay: 5))
        #expect((1...4).map { policy.delay(retry: $0) } == [2, 4, 5, 5])
    }

    @Test
    func testDelayUsesFirstIntervalForNonpositiveRetries() throws {
        let policy = try RetryPolicy(schedule: .intervals([2, 4]))
        #expect(policy.delay(retry: Int.min) == 2)
        #expect(policy.delay(retry: 0) == 2)
    }

    @Test
    func testDelaySamplesJitterWithinBounds() throws {
        let policy = try RetryPolicy(schedule: .fixed(10), jitterFraction: 0.2)
        let delays = (1...100).map { _ in policy.delay(retry: 1) }
        #expect(delays.allSatisfy { (8...12).contains($0) })
        #expect(Set(delays).count > 1)
    }
}
