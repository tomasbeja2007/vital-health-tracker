# Known risks

Anything not 100% certain to compile or behave, with file:line and the likely fix.

## Phase 1
- Mock-up typography is rendered with stand-in fonts on non-Apple machines (Inter, Roboto Condensed). On a Mac/iPhone the real SF Pro is used, so widths differ slightly; the SwiftUI app uses SF Pro natively.
- `mockups/shared.css` uses `:has()` and CSS `mask-composite` (glass rim, ring sizing): fine in current Safari/Chrome, may render plainly in older browsers. Mock-up only.
