#if canImport(UIKit) && !os(watchOS)
import UIKit
import Combine
import Testing
@testable import JWWUIKit

@MainActor
struct UIControlEventPublisherTests {
    @Test
    func testDeliveryRespectsRequestedAndReturnedDemand() {
        let control = TestControl()
        let subscriber = EventSubscriber()
        control.publisher(for: .valueChanged).receive(subscriber: subscriber)

        control.sendActions(for: .valueChanged)
        #expect(subscriber.eventCount == 0)

        subscriber.subscription?.request(.max(1))
        control.sendActions(for: .valueChanged)
        control.sendActions(for: .valueChanged)
        control.sendActions(for: .valueChanged)
        #expect(subscriber.eventCount == 2)

        subscriber.subscription?.request(.unlimited)
        control.sendActions(for: .valueChanged)
        control.sendActions(for: .valueChanged)
        subscriber.subscription?.cancel()
        control.sendActions(for: .valueChanged)
        #expect(subscriber.eventCount == 4)
    }

    // Package tests have no UIApplication to dispatch registered target actions.
    private final class TestControl: UIControl {
        override func sendAction(_ action: Selector, to target: Any?, for event: UIEvent?) {
            _ = (target as AnyObject).perform(action)
        }
    }

    private final class EventSubscriber: Subscriber {
        typealias Input = Void
        typealias Failure = Never

        var subscription: (any Subscription)?
        var eventCount = 0

        func receive(subscription: any Subscription) {
            self.subscription = subscription
        }

        func receive(_ input: Void) -> Subscribers.Demand {
            eventCount += 1
            return eventCount == 1 ? .max(1) : .none
        }

        func receive(completion: Subscribers.Completion<Never>) {}
    }
}
#endif
