import Foundation

/// Original, hand-written insight lines. Voice: warm, precise, short, second person; never alarmist or
/// preachy; no exclamation marks; always tied to the user's own numbers through placeholders.
///
/// Placeholders: {name} {recovery} {sleep} {effort} {rangeLow} {rangeHigh} {hrv} {hrvBaseline} {rhr}
/// {rhrBaseline} {resp} {respBaseline} {asleep} {need} {shortfall} {bedtime} {streak} {Metric} {metric}
/// {outsideDays} {steps} {stepsBaseline} {nightsLeft} {vitality} {sleepAverage} {recoveryAverage} {effortAverage}
public enum InsightLibrary {
    public static let templates: [InsightTemplate] = daily + recovery + sleep + effort + trends + pending + calibrating

    // MARK: Daily headline

    static let daily: [InsightTemplate] = [
        // Out-of-range vitals win the morning.
        InsightTemplate("daily.vitals.a", .dailyHeadline, when: InsightCondition(outsideVitals: true), priority: 2,
                        headline: "{Metric} is outside your usual range today.",
                        body: "One morning like this often follows a late night, travel or a hard session. Your other numbers give it context."),
        InsightTemplate("daily.vitals.b", .dailyHeadline, when: InsightCondition(outsideVitals: true), priority: 2,
                        headline: "A quieter signal from your body.",
                        body: "Your {metric} sits outside your usual range this morning. A gentler day gives it room to settle."),
        InsightTemplate("daily.vitals.persist.a", .dailyHeadline, when: InsightCondition(outsideVitals: true, minOutsideDays: 3), priority: 3,
                        headline: "{Metric} has been outside your usual range for {outsideDays} days.",
                        body: "Rest, fluids and an earlier night often help. If this continues, consider checking in with a doctor."),
        InsightTemplate("daily.vitals.persist.b", .dailyHeadline, when: InsightCondition(outsideVitals: true, minOutsideDays: 3), priority: 3,
                        headline: "{outsideDays} mornings outside your usual range.",
                        body: "Your {metric} hasn't settled back yet. If this continues, consider checking in with a doctor."),

        // Thriving
        InsightTemplate("daily.thriving.thriving", .dailyHeadline, when: InsightCondition(recoveryBand: .thriving, sleepBand: .thriving),
                        headline: "A full night and a ready body.",
                        body: "Recovery is {recovery}% and sleep scored {sleep}. Today has room for something demanding."),
        InsightTemplate("daily.thriving.up", .dailyHeadline, when: InsightCondition(recoveryBand: .thriving, trend: .up),
                        headline: "Recovery has climbed this week.",
                        body: "Today's {recovery}% continues a rise across the last seven days. What you've been doing is landing."),
        InsightTemplate("daily.thriving.rhr", .dailyHeadline, when: InsightCondition(recoveryBand: .thriving, rhrBelowBaseline: true),
                        headline: "Your heart did less work overnight.",
                        body: "Resting heart rate settled at {rhr} bpm against your usual {rhrBaseline}. A good sign the day is yours."),
        InsightTemplate("daily.thriving.shortnight", .dailyHeadline, when: InsightCondition(recoveryBand: .thriving, sleepBand: .low),
                        headline: "Recovered, even on a short night.",
                        body: "Recovery reads {recovery}% after {asleep} of sleep. Your body coped well; tonight is the chance to catch up."),
        InsightTemplate("daily.thriving.hrv", .dailyHeadline, when: InsightCondition(recoveryBand: .thriving),
                        headline: "Recovery is {recovery}% this morning.",
                        body: "HRV is {hrv} ms against your usual {hrvBaseline} ms. There's capacity to spend today."),
        InsightTemplate("daily.thriving.flat", .dailyHeadline, when: InsightCondition(recoveryBand: .thriving, trend: .flat),
                        headline: "Steady and strong.",
                        body: "A {recovery}% morning in a week that has held level. Consistency like this is the quiet kind of progress."),
        InsightTemplate("daily.thriving.down", .dailyHeadline, when: InsightCondition(recoveryBand: .thriving, trend: .down),
                        headline: "A strong morning in a softer week.",
                        body: "Recovery is {recovery}%, well clear of the last few days. Use it, and leave a little in reserve."),

        // Steady
        InsightTemplate("daily.steady.plain", .dailyHeadline, when: InsightCondition(recoveryBand: .steady),
                        headline: "A middle-of-the-road morning.",
                        body: "Recovery is {recovery}%, close to your usual. An ordinary day's load suits it."),
        InsightTemplate("daily.steady.short", .dailyHeadline, when: InsightCondition(recoveryBand: .steady, sleepShort: true),
                        headline: "Short on sleep, steady underneath.",
                        body: "You slept {asleep} against a need of {need}. Recovery held at {recovery}%, so ease into the morning."),
        InsightTemplate("daily.steady.up", .dailyHeadline, when: InsightCondition(recoveryBand: .steady, trend: .up),
                        headline: "Heading in the right direction.",
                        body: "Recovery is {recovery}% and your past week has been trending up. The rhythm is working."),
        InsightTemplate("daily.steady.down", .dailyHeadline, when: InsightCondition(recoveryBand: .steady, trend: .down),
                        headline: "A little flatter than last week.",
                        body: "Recovery at {recovery}% continues a gentle slide. An earlier night is the simplest way to turn it."),
        InsightTemplate("daily.steady.goodsleep", .dailyHeadline, when: InsightCondition(recoveryBand: .steady, sleepBand: .thriving),
                        headline: "Good sleep, body still catching up.",
                        body: "Sleep scored {sleep} while recovery sits at {recovery}%. Some mornings the body trails the night by a day."),
        InsightTemplate("daily.steady.hrv", .dailyHeadline, when: InsightCondition(recoveryBand: .steady),
                        headline: "Close to your baseline.",
                        body: "HRV is {hrv} ms, near your 30-day median of {hrvBaseline} ms. Nothing to push against, nothing to hold back for."),
        InsightTemplate("daily.steady.flat", .dailyHeadline, when: InsightCondition(recoveryBand: .steady, trend: .flat),
                        headline: "An even keel.",
                        body: "Recovery has stayed in the same band all week, {recovery}% today. Predictable is good."),

        // Low
        InsightTemplate("daily.low.plain", .dailyHeadline, when: InsightCondition(recoveryBand: .low),
                        headline: "Recovery is low today.",
                        body: "At {recovery}%, take it slow; nothing needs proving today."),
        InsightTemplate("daily.low.lowsleep", .dailyHeadline, when: InsightCondition(recoveryBand: .low, sleepBand: .low),
                        headline: "A rough night shows up here.",
                        body: "Sleep scored {sleep} and recovery followed at {recovery}%. Lighter plans and an early night give both room to rebound."),
        InsightTemplate("daily.low.rhr", .dailyHeadline, when: InsightCondition(recoveryBand: .low, rhrBelowBaseline: false),
                        headline: "Your heart is working harder at rest.",
                        body: "Resting heart rate is {rhr} bpm, above your usual {rhrBaseline}. A slower day lets it come back down."),
        InsightTemplate("daily.low.down", .dailyHeadline, when: InsightCondition(recoveryBand: .low, trend: .down),
                        headline: "A few heavy days in a row.",
                        body: "Recovery has eased lower across the week, to {recovery}% today. Rest counts as training too."),
        InsightTemplate("daily.low.up", .dailyHeadline, when: InsightCondition(recoveryBand: .low, trend: .up),
                        headline: "Low today, rising overall.",
                        body: "Recovery is {recovery}%, but your week is still trending up. One soft morning doesn't undo that."),
        InsightTemplate("daily.low.goodsleep", .dailyHeadline, when: InsightCondition(recoveryBand: .low, sleepBand: .thriving),
                        headline: "Slept well, yet running low.",
                        body: "Sleep scored {sleep}, but recovery is {recovery}%. Stress, travel or a late meal can do this. Go gently."),

        // Rhythm
        InsightTemplate("daily.streak.a", .dailyHeadline, when: InsightCondition(minBedtimeStreak: 7),
                        headline: "{streak} bedtimes within half an hour.",
                        body: "Your body notices that kind of rhythm. It tends to show up in your sleep and HRV first."),
        InsightTemplate("daily.streak.b", .dailyHeadline, when: InsightCondition(minBedtimeStreak: 5),
                        headline: "Your bedtime has found its rhythm.",
                        body: "{streak} nights in a row within 30 minutes of each other. Tonight's window opens around {bedtime}."),

        // Any state
        InsightTemplate("daily.any.scores", .dailyHeadline,
                        headline: "Here's how your night landed.",
                        body: "Sleep {sleep}, recovery {recovery}%. Both measured against your own last 30 days."),
        InsightTemplate("daily.any.asleep", .dailyHeadline,
                        headline: "Your numbers, this morning.",
                        body: "You slept {asleep}, and recovery is {recovery}%."),
        InsightTemplate("daily.any.name", .dailyHeadline,
                        headline: "{name}, recovery is {recovery}% today.",
                        body: "That's measured against your own 30-day baseline of HRV and resting heart rate."),
        InsightTemplate("daily.any.plain", .dailyHeadline,
                        headline: "Today, measured against you.",
                        body: "Every number here compares you with your own recent baseline, never anyone else's."),
    ]

    // MARK: Recovery detail

    static let recovery: [InsightTemplate] = [
        InsightTemplate("recovery.thriving", .recoveryDetail, when: InsightCondition(recoveryBand: .thriving),
                        headline: "Ready for a full day.",
                        body: "Recovery is {recovery}%, in your Thriving band. HRV and resting heart rate carry most of that weight."),
        InsightTemplate("recovery.steady", .recoveryDetail, when: InsightCondition(recoveryBand: .steady),
                        headline: "Somewhere in the middle.",
                        body: "At {recovery}%, your body is close to its usual state. An ordinary day fits."),
        InsightTemplate("recovery.low", .recoveryDetail, when: InsightCondition(recoveryBand: .low),
                        headline: "Your body is asking for a lighter day.",
                        body: "Recovery is {recovery}%. Easy movement and an early night usually bring it back within a day or two."),
        InsightTemplate("recovery.hrv.up", .recoveryDetail, when: InsightCondition(hrvAboveBaseline: true),
                        headline: "HRV is above your usual.",
                        body: "{hrv} ms this morning against a 30-day median of {hrvBaseline} ms. Your body had a calm night."),
        InsightTemplate("recovery.hrv.down", .recoveryDetail, when: InsightCondition(hrvAboveBaseline: false),
                        headline: "HRV is a little under your usual.",
                        body: "{hrv} ms against your median of {hrvBaseline} ms. Hard training, alcohol or a late meal can all nudge it down."),
        InsightTemplate("recovery.rhr.low", .recoveryDetail, when: InsightCondition(rhrBelowBaseline: true),
                        headline: "A calmer heart at rest.",
                        body: "Resting heart rate is {rhr} bpm, under your usual {rhrBaseline}. That usually means a good recovery."),
        InsightTemplate("recovery.rhr.high", .recoveryDetail, when: InsightCondition(rhrBelowBaseline: false),
                        headline: "Resting heart rate is up a touch.",
                        body: "{rhr} bpm against your usual {rhrBaseline}. It often settles after a lighter day."),
        InsightTemplate("recovery.trend.up", .recoveryDetail, when: InsightCondition(trend: .up),
                        headline: "Recovery is trending up.",
                        body: "Your seven-day average is higher than the week before. Today: {recovery}%."),
        InsightTemplate("recovery.trend.down", .recoveryDetail, when: InsightCondition(trend: .down),
                        headline: "Recovery has dipped this week.",
                        body: "Today's {recovery}% follows a softer seven days. Sleep is the quickest lever you have."),
        InsightTemplate("recovery.any", .recoveryDetail,
                        headline: "Recovery compares you with you.",
                        body: "It weighs HRV, resting heart rate, last night's sleep and breathing rate against your own 30-day baseline."),
    ]

    // MARK: Sleep detail

    static let sleep: [InsightTemplate] = [
        InsightTemplate("sleep.thriving", .sleepDetail, when: InsightCondition(sleepBand: .thriving),
                        headline: "A night that did its job.",
                        body: "You slept {asleep} against a need of {need}. Nights like this are what the score is built around."),
        InsightTemplate("sleep.steady", .sleepDetail, when: InsightCondition(sleepBand: .steady),
                        headline: "A fair night.",
                        body: "Sleep scored {sleep}, with {asleep} asleep against a need of {need}."),
        InsightTemplate("sleep.low", .sleepDetail, when: InsightCondition(sleepBand: .low),
                        headline: "A short or broken night.",
                        body: "Sleep scored {sleep} with {asleep} asleep. Winding down around {bedtime} tonight gives you a fair shot at catching up."),
        InsightTemplate("sleep.short", .sleepDetail, when: InsightCondition(sleepShort: true),
                        headline: "Under your need.",
                        body: "You slept {asleep}, about {shortfall} short of your {need} need. Tonight's suggestion folds that in."),
        InsightTemplate("sleep.streak", .sleepDetail, when: InsightCondition(minBedtimeStreak: 3),
                        headline: "Consistent bedtimes, {streak} nights running.",
                        body: "Regular timing is one of the steadiest levers on sleep quality, and yours is holding."),
        InsightTemplate("sleep.bedtime", .sleepDetail,
                        headline: "Tonight's window opens at {bedtime}.",
                        body: "That's your usual wake time, minus your {need} need and a few minutes to drift off."),
        InsightTemplate("sleep.need", .sleepDetail,
                        headline: "Your need tonight is {need}.",
                        body: "It starts from your base need and adds a little after hard days or short nights."),
        InsightTemplate("sleep.any", .sleepDetail,
                        headline: "Sleep, scored against your own nights.",
                        body: "Duration, efficiency, timing, restorative stages and interruptions all feed the score."),
    ]

    // MARK: Effort detail

    static let effort: [InsightTemplate] = [
        InsightTemplate("effort.below", .effortDetail, when: InsightCondition(effort: .below),
                        headline: "Room left in today.",
                        body: "Effort is {effort}%, under today's suggested {rangeLow}–{rangeHigh}%. A walk or an easy session would close the gap."),
        InsightTemplate("effort.within", .effortDetail, when: InsightCondition(effort: .within),
                        headline: "Right where today wanted you.",
                        body: "Effort is {effort}%, inside the suggested {rangeLow}–{rangeHigh}% for your recovery."),
        InsightTemplate("effort.above", .effortDetail, when: InsightCondition(effort: .above),
                        headline: "You went past today's range.",
                        body: "Effort reached {effort}%, above the suggested {rangeLow}–{rangeHigh}%. An early night helps you absorb it."),
        InsightTemplate("effort.above.low", .effortDetail, when: InsightCondition(recoveryBand: .low, effort: .above),
                        headline: "A big day on a low-recovery morning.",
                        body: "Effort hit {effort}% while recovery was {recovery}%. Give tomorrow a softer start."),
        InsightTemplate("effort.within.thriving", .effortDetail, when: InsightCondition(recoveryBand: .thriving, effort: .within),
                        headline: "Good use of a strong morning.",
                        body: "You put {effort}% of effort into a Thriving day, inside the suggested range."),
        InsightTemplate("effort.steps", .effortDetail,
                        headline: "{steps} steps so far.",
                        body: "Your 30-day average is {stepsBaseline} a day."),
        InsightTemplate("effort.any", .effortDetail,
                        headline: "Effort follows the load on your heart.",
                        body: "Minutes in higher heart-rate zones count for more, so a short hard session can match a long easy one."),
    ]

    // MARK: Trends story

    static let trends: [InsightTemplate] = [
        InsightTemplate("trends.sleepup.rhrdown", .trendsStory, when: InsightCondition(sleepTrend: .up, rhrTrend: .down),
                        headline: "Your sleep has been steadier this month, and your resting heart rate has followed it down.",
                        body: "Sleep averaged {sleepAverage} over 30 days, and recovery {recoveryAverage}%."),
        InsightTemplate("trends.recovery.up", .trendsStory, when: InsightCondition(trend: .up),
                        headline: "Recovery has risen over the last month.",
                        body: "Your 30-day average is {recoveryAverage}%, higher than the month before. The work is showing up."),
        InsightTemplate("trends.recovery.down", .trendsStory, when: InsightCondition(trend: .down),
                        headline: "A heavier month for recovery.",
                        body: "Recovery averaged {recoveryAverage}%, a little under the month before. Sleep and lighter weeks tend to bring it back."),
        InsightTemplate("trends.flat", .trendsStory, when: InsightCondition(trend: .flat),
                        headline: "A steady month.",
                        body: "Recovery held around {recoveryAverage}% and sleep around {sleepAverage}. Stability is its own kind of progress."),
        InsightTemplate("trends.sleep.up", .trendsStory, when: InsightCondition(sleepTrend: .up),
                        headline: "Sleep is on the rise.",
                        body: "Your sleep score averaged {sleepAverage} this month, up on the month before."),
        InsightTemplate("trends.sleep.down", .trendsStory, when: InsightCondition(sleepTrend: .down),
                        headline: "Sleep has slipped a little.",
                        body: "The last 30 days averaged {sleepAverage}, under the month before. Bedtime consistency is the easiest place to begin."),
        InsightTemplate("trends.rhr.down", .trendsStory, when: InsightCondition(rhrTrend: .down),
                        headline: "Your resting heart rate is drifting down.",
                        body: "It has eased lower than the month before, often a sign of improving fitness."),
        InsightTemplate("trends.vitality", .trendsStory,
                        headline: "Vitality sits at {vitality}.",
                        body: "It blends 30 days of sleep, recovery, steps and VO₂ max into one long-view number."),
        InsightTemplate("trends.any", .trendsStory,
                        headline: "Your story, ninety days at a time.",
                        body: "Trends look past single days to show where your sleep, heart and activity are heading."),
    ]

    // MARK: Night pending

    static let pending: [InsightTemplate] = [
        InsightTemplate("pending.a", .nightPending,
                        headline: "Your night is still being written.",
                        body: "Scores arrive once your wearable shares this morning's sleep."),
        InsightTemplate("pending.b", .nightPending,
                        headline: "Sleep data on its way.",
                        body: "Last night hasn't synced yet. It usually lands a few minutes after you wake."),
        InsightTemplate("pending.name", .nightPending,
                        headline: "{name}, your night is still syncing.",
                        body: "Recovery and sleep will appear here as soon as it arrives."),
    ]

    // MARK: Calibrating

    static let calibrating: [InsightTemplate] = [
        InsightTemplate("calibrating.a", .calibrating,
                        headline: "Getting to know you.",
                        body: "{nightsLeft} and your scores begin. Until then, every night builds your baseline."),
        InsightTemplate("calibrating.b", .calibrating,
                        headline: "Calibrating your baseline.",
                        body: "Scores compare you with you, so they need a few nights first. {nightsLeft} to go."),
        InsightTemplate("calibrating.c", .calibrating,
                        headline: "Learning your rhythm.",
                        body: "Each night you sleep with your wearable sharpens the picture."),
    ]
}
