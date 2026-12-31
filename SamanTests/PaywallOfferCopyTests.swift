import Foundation
import RevenueCat
import Testing
@testable import Saman

struct PaywallOfferCopyTests {
    private let twoWeekTrial = PaywallFreeTrialOffer(
        durationValue: 2,
        durationUnit: .week,
        numberOfPeriods: 1
    )

    @Test func eligibleTrialUsesStoreDurationInTheCallToAction() {
        #expect(
            PaywallOfferCopy.callToAction(eligibleTrial: twoWeekTrial)
                == "Start 2-week free trial"
        )
        #expect(
            PaywallOfferCopy.callToAction(eligibleTrial: nil)
                == FreeLimits.paywallCallToAction
        )
        #expect(FreeLimits.paywallCallToAction == "Get Samaan Pro")
    }

    @Test func eligibleTrialDisclosesPricePeriodAndCancelAnytime() {
        let monthly = PaywallOfferCopy.renewalDisclaimer(
            eligibleTrial: twoWeekTrial,
            localizedPrice: "$7.99",
            billingPeriod: .month
        )
        #expect(monthly == "2 weeks free, then $7.99 / month. Subscription renews automatically. Cancel anytime.")

        let yearly = PaywallOfferCopy.renewalDisclaimer(
            eligibleTrial: twoWeekTrial,
            localizedPrice: "$59.99",
            billingPeriod: .year
        )
        #expect(yearly == "2 weeks free, then $59.99 / year. Subscription renews automatically. Cancel anytime.")
    }

    @Test func notEligibleKeepsCurrentRenewalCopy() {
        #expect(
            PaywallOfferCopy.renewalDisclaimer(
                eligibleTrial: nil,
                localizedPrice: "$7.99",
                billingPeriod: .month
            ) == FreeLimits.paywallRenewalDisclaimer
        )
        #expect(
            FreeLimits.paywallRenewalDisclaimer
                == "Subscription renews automatically. Cancel anytime."
        )
    }

    @Test func trialCopyIsWithheldWithoutAStorePrice() {
        #expect(
            PaywallOfferCopy.renewalDisclaimer(
                eligibleTrial: twoWeekTrial,
                localizedPrice: nil,
                billingPeriod: .month
            ) == FreeLimits.paywallRenewalDisclaimer
        )
    }

    @Test func durationComesFromPeriodAndNumberOfPeriods() {
        let fourteenDays = PaywallFreeTrialOffer(
            durationValue: 14,
            durationUnit: .day,
            numberOfPeriods: 1
        )
        #expect(fourteenDays.hyphenatedDuration == "14-day")
        #expect(fourteenDays.spokenDuration == "14 days")

        let twoWeeksAsOneWeekTwice = PaywallFreeTrialOffer(
            durationValue: 1,
            durationUnit: .week,
            numberOfPeriods: 2
        )
        #expect(twoWeeksAsOneWeekTwice.hyphenatedDuration == "2-week")
        #expect(PaywallOfferCopy.callToAction(eligibleTrial: twoWeeksAsOneWeekTwice) == "Start 2-week free trial")
    }

    @Test func onlyEligibleStatusShowsTrialCopy() {
        #expect(IntroEligibilityStatus.eligible.isEligible)
        #expect(!IntroEligibilityStatus.ineligible.isEligible)
        #expect(!IntroEligibilityStatus.unknown.isEligible)
        #expect(!IntroEligibilityStatus.noIntroOfferExists.isEligible)
        #expect(PaywallOfferCopy.eligibleFreeTrial(discount: nil, eligibility: .eligible) == nil)
        #expect(PaywallOfferCopy.eligibleFreeTrial(discount: nil, eligibility: .ineligible) == nil)
        #expect(PaywallOfferCopy.eligibleFreeTrial(discount: nil, eligibility: .unknown) == nil)
        #expect(PaywallOfferCopy.eligibleFreeTrial(discount: nil, eligibility: nil) == nil)
    }

    @Test func previewLaunchArgumentsSelectTrialStates() {
        #expect(
            PaywallPreviewConfiguration.fromLaunchArguments(["-PaywallPreviewTrialEligible"])
                == PaywallPreviewConfiguration(trialEligible: true)
        )
        #expect(
            PaywallPreviewConfiguration.fromLaunchArguments(["-PaywallPreviewTrialIneligible"])
                == PaywallPreviewConfiguration(trialEligible: false)
        )
        #expect(PaywallPreviewConfiguration.fromLaunchArguments(["-UITesting"]) == nil)
    }

    @Test func paywallReadsIntroOfferAndEligibility() throws {
        let paywall = try String(
            contentsOf: URL(fileURLWithPath: #filePath)
                .deletingLastPathComponent()
                .deletingLastPathComponent()
                .appendingPathComponent("Saman/Features/Settings/PaywallView.swift"),
            encoding: .utf8
        )
        #expect(paywall.contains("introductoryDiscount"))
        #expect(paywall.contains("introOfferEligibility"))
        #expect(paywall.contains("PaywallOfferCopy.callToAction"))
        #expect(paywall.contains("PaywallOfferCopy.renewalDisclaimer"))
        #expect(!paywall.contains("Start 2-week free trial"))
    }

    @Test func trialCopyDoesNotUseEmDashesOrInventClaims() {
        let strings = [
            PaywallOfferCopy.callToAction(eligibleTrial: twoWeekTrial),
            PaywallOfferCopy.renewalDisclaimer(
                eligibleTrial: twoWeekTrial,
                localizedPrice: "$7.99",
                billingPeriod: .month
            ),
            PaywallOfferCopy.callToAction(eligibleTrial: nil),
            PaywallOfferCopy.renewalDisclaimer(
                eligibleTrial: nil,
                localizedPrice: "$7.99",
                billingPeriod: .month
            ),
        ]
        for string in strings {
            #expect(!string.contains("—"))
            #expect(!string.lowercased().contains("saman pantry"))
            #expect(!string.contains("Pantry Pro"))
        }
    }
}
