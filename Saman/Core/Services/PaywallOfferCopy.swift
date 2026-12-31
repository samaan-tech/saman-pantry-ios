import Foundation
import RevenueCat

/// Billing period used in paywall trial disclosure. Values come from StoreKit
/// subscription periods, not from hard-coded plan names.
enum PaywallBillingPeriod: Equatable, Sendable {
    case day
    case week
    case month
    case year

    init(_ unit: SubscriptionPeriod.Unit) {
        switch unit {
        case .day: self = .day
        case .week: self = .week
        case .month: self = .month
        case .year: self = .year
        @unknown default: self = .month
        }
    }

    var singularNoun: String {
        switch self {
        case .day: return "day"
        case .week: return "week"
        case .month: return "month"
        case .year: return "year"
        }
    }

    func noun(for count: Int) -> String {
        count == 1 ? singularNoun : "\(singularNoun)s"
    }
}

/// Free-trial intro offer shown on the paywall. Duration comes from the
/// StoreKit introductory discount (`subscriptionPeriod` × `numberOfPeriods`).
struct PaywallFreeTrialOffer: Equatable, Sendable {
    var durationValue: Int
    var durationUnit: PaywallBillingPeriod
    var numberOfPeriods: Int

    var totalUnits: Int {
        max(durationValue, 0) * max(numberOfPeriods, 1)
    }

    /// "2-week", "14-day", "1-month".
    var hyphenatedDuration: String {
        "\(totalUnits)-\(durationUnit.singularNoun)"
    }

    /// "2 weeks", "1 day", "1 month".
    var spokenDuration: String {
        "\(totalUnits) \(durationUnit.noun(for: totalUnits))"
    }

    init(durationValue: Int, durationUnit: PaywallBillingPeriod, numberOfPeriods: Int = 1) {
        self.durationValue = durationValue
        self.durationUnit = durationUnit
        self.numberOfPeriods = numberOfPeriods
    }

    /// Preview / screenshot fixture matching the live 2-week App Store offer.
    /// Live paywall copy reads the real StoreKit discount instead.
    static let previewTwoWeeks = PaywallFreeTrialOffer(
        durationValue: 2,
        durationUnit: .week,
        numberOfPeriods: 1
    )

    init?(discount: StoreProductDiscount) {
        guard discount.paymentMode == .freeTrial else { return nil }
        self.init(
            durationValue: discount.subscriptionPeriod.value,
            durationUnit: PaywallBillingPeriod(discount.subscriptionPeriod.unit),
            numberOfPeriods: discount.numberOfPeriods
        )
        guard totalUnits > 0 else { return nil }
    }
}

/// Paywall CTA and renewal copy. Eligible free trials use StoreKit duration
/// and localized price. Everyone else keeps the existing subscribe copy.
enum PaywallOfferCopy {
    static func callToAction(eligibleTrial: PaywallFreeTrialOffer?) -> String {
        guard let eligibleTrial else { return FreeLimits.paywallCallToAction }
        return "Start \(eligibleTrial.hyphenatedDuration) free trial"
    }

    static func renewalDisclaimer(
        eligibleTrial: PaywallFreeTrialOffer?,
        localizedPrice: String?,
        billingPeriod: PaywallBillingPeriod?
    ) -> String {
        guard
            let eligibleTrial,
            let localizedPrice,
            let billingPeriod,
            !localizedPrice.isEmpty
        else { return FreeLimits.paywallRenewalDisclaimer }
        let duration = eligibleTrial.spokenDuration.capitalizedFirstLetter
        return "\(duration) free, then \(localizedPrice) / \(billingPeriod.singularNoun). Subscription renews automatically. Cancel anytime."
    }

    /// Trial UI is shown only when RevenueCat reports `.eligible` and the
    /// product's introductory discount is a free trial. Unknown, ineligible,
    /// and missing-offer states keep the current subscribe copy.
    static func eligibleFreeTrial(
        discount: StoreProductDiscount?,
        eligibility: IntroEligibilityStatus?
    ) -> PaywallFreeTrialOffer? {
        guard eligibility?.isEligible == true else { return nil }
        guard let discount else { return nil }
        return PaywallFreeTrialOffer(discount: discount)
    }
}

private extension String {
    var capitalizedFirstLetter: String {
        guard let first else { return self }
        return String(first).uppercased() + dropFirst()
    }
}
