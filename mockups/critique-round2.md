# Vital mock-ups: critique, round 2

## Verdict
1. Dark Today, Vitals and onboarding 01–04 are near award level. Detail screens, Settings and all of Light still read as a polished dark-mode template.
2. The numbers contradict themselves on several screens, which undoes the "honest instrument" promise.
3. The orb is meant to be the one memorable thing, but it reads as a pastel sticker. Stones and icon are below Oura/Opal craft.
4. Glass isn't glass: cards are flat grey slabs, and the tab bar has no fade mask.
5. Light mode fails contrast in a dozen small places, and several required screens and states are missing.

## Top 10 fixes (by impact)
1. **Make the data agree.**
   - 11: Recovery 78 against range 45–72, but the knob sits at 72. Put the knob past the range and label it ABOVE.
   - 08: the insight says HRV is "above your 30-day range", but 62 is inside 44–66. Change it to "above your 30-day average".
   - 04: "4.1 million steps" since 2019 is about 1,600 a day against an 8,410 baseline. Use about 21 million.
   - 13: Heart health has a yellow ring with "LOOKING GOOD" in green, and Activity's ring says 46 while its bars say 5.4–6.3. Make the rings band-coloured and on the same scale as the bars.
2. **Rebuild the orb.**
   - Remove the 1px grey outline.
   - Add a 3pt Fresnel rim (white 25%).
   - Make the specular a crisp 18% ellipse.
   - Use an angular gradient so peach and mint stop mixing to mud.
   - Shift towards peach when Vitality is low (07 looks the same as 06).
   - On Today, drop the sun disc behind the orb so there's one light source.
3. **Make glass real.**
   - Cards: white 6% fill, plus a 1px top stroke fading from white 12% to 0.
   - Tab bar: real blur, plus a 72pt bottom fade mask. Content ("6", "79") ghosts through it on 06, 11 and 13.
4. **Stop the wraps and orphans.** Put a non-breaking space between number and unit.
   - Shorten "5/5 in range" (11) and "1 OUTSIDE" (07).
   - Fix "3 / bpm" (06), "151 / bpm" (10) and "Effort / 6.2" (15 lock widget).
   - 12: narrow the sparklines from about 130pt to 72pt so the titles and "14.6 br/min" fit on one line.
5. **Fix Light contrast.**
   - Use the DESIGN.md inks for status words and icons: HRV "OPTIMAL", Temp "IN RANGE", "1 OUTSIDE RANGE" (#C9A24A is about 2.3:1), and the Steps and Units chips.
   - Timeline score blocks: white numerals.
   - Off toggles: track black 12%.
   - Widgets: frosted at 72%, not pure white.
6. **Make the rings legible and consistent.**
   - Light 06/07: the numbers sit on mountain ridges. Add a centre disc (frosted white 70%; #0E1216 at 55% for Dark night).
   - Give all three rings the same glow (now only Recovery glows).
   - Draw the Effort range arc on the track at 28%. Floating outside, it looks misregistered.
7. **Effort has no unit.** Add "/10" at 40% size in caption colour on Today, Vitals, the detail screen and the widgets.
8. **Mock what's missing.**
   - Generic Metric detail: 7D/30D/90D/1Y, baseline band, About text, source caption.
   - Downsell.
   - Milestone reveal.
   - "Your night is still being written", the no-permission state, and the calibrating orb.
   - Light app icon: the Light home screen in 15 shows a blank tile.
   - 08: the contributor rows need their tiny range bars.
9. **Charts.**
   - 08/09: tooltip pills float top-right. Anchor each above its bar with a 1pt stem.
   - 10: the "6.2" and "78%" labels collide with the dots. Offset them 6pt right.
   - 08: bars go khaki. Use the band colour at 45% with today at 100%, and add a dashed average line at 61.
10. **Art.**
    - Stones: flat single-hue faces in three cut styles look like clip-art. Use one light direction, one facet family and iridescent edges.
    - Scene foregrounds look like rounded "fingers". Make the ridges sharper and asymmetric.
    - Light scenes fade to pure white. Fade to Mist #F2F1EC.
    - Icon: the black ridge covers about 45% of the tile and turns to mud at 60px. Lower it to 30%, scale the orb to 42% of the width, and give the ridge a teal rim.

## Per-screen notes

**01 Welcome**
- [should] "Tap to continue" is easy to miss. Use the GlowButton from 02–04.
- [should] Too much empty space. Move the line up to 40pt under the glow.

**02 Conversation**
- [should] "Let's make it beautiful" is vague and about the app. Make the line about the user.
- [nit] The faded lines are blurred past the 2pt spec. The chip glow is a third glow on the screen.

**03 Permission**
- [must] There are two CTAs ("Allow" in the mock and "Continue"). Rename Continue to "Connect Apple Health".
- [should] The arrow ends on the card border, not on Allow.
- [nit] The double outline is heavy. Keep one.

**04 Reveal**
- [must] The steps figure (fix 1).
- [should] "with your iPhone nearby" sounds like surveillance.
- [nit] The cropped ghost digits look like a glitch in a still frame.

**05 Paywall**
- [should] The plan cards are unequal widths. Make them equal and add "Save 50%".
- [should] The small print is centred over three lines (on the cheap list). Left-align it.
- [nit] "finally in focus" is generic.

**06 Today dawn**
- [should] The trend strip has no baseline. Add "30-day 54".
- [should] The Health Monitor tile has an empty bottom. Add the five checks.
- [nit] "Jordan" is orphaned on its own line.

**07 Today night**
- [must] The Light "1 OUTSIDE RANGE" wraps and fails contrast.
- [should] Stars cross the date label and the status bar. Mask them.
- [should] The pattern differs from 06 ("5/5 metrics" vs "4/5 within range"). Pick one.

**08 Recovery**
- [must] The insight contradiction and the missing range bars.
- [nit] "84 %" vs "78%". In Light, the ring glow looks like a smudge.

**09 Sleep**
- [should] The hero ring is 137pt here but 220pt on 08 and 10. Pick one.
- [should] The hypnogram axis isn't time-proportional, and Deep sits at about 2:1 on the card. Lift it to #3A5BD0.

**10 Effort**
- [should] Zones 2 and 3 are the same blue. Use the teal→coral ramp.
- [nit] Mixed delta formats ("48% above" vs "40 more").

**11 Vitals**
- [should] The temp, steps and weight washes go muddy in Dark. Drop them to 16% over #1A2027.
- [should] The tagline is marketing. Make it data: "All nine in your usual range."
- [nit] The VO₂ slider sits about 7pt right of the others.

**12 Health Monitor**
- [should] Wrapping titles and units (fix 4).
- [nit] "Last night · Tue, Mar 10" should be "Night of Mon, Mar 9".

**13 Trends**
- [should] The arc, orb and glow make three gradients. Make the arc a single hue (white 40%).
- [should] "‹ ›" reads as a pager. Use outward "← →".
- [should] Two bubbles touch, and no locked stone is shown even though the shelf says "5 of 6".

**14 Settings**
- [must] The × overlaps the orb.
- [should] Fifteen tinted icon chips make it read as an iOS Settings clone. Use monochrome icons.
- [should] "Apps can't see what you've shared" is wrong. Use "Apple doesn't let Vital see which types you allowed."

**15 Widgets**
- [must] The bottom 45% of the medium widget is empty. Centre it or add an HRV/RHR line.
- [must] The Light app icon is missing.
- [nit] The lock and home screens are joined with a hard seam.
