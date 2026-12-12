# Pricing proposal — free / paid plans vs. competitors

Researched 2026-12-09 from the competitors' public pricing pages.
Our code already contains fallback prices (`lib/core/constants.dart`:
Pro monthly $4.99, Pro yearly $29.99, Lifetime $79.99, credit packs
$4.99/$19.99/$39.99) — this proposal keeps them, with two adjustments
flagged at the end.

## Competitor prices (US, checked Dec 2026)

| | Free tier | Paid (entry) | Paid (upper) |
|---|---|---|---|
| **Photoroom** | 100 exports/mo, **personal use only** | Pro **$12.99/mo** or **$7.50/mo billed yearly ($90/yr)** — 8,000 credits, 1,000 exports | Max $34.99 / $250yr; Ultra $99 / $990yr |
| **Pixelcut (Pixa)** | ~3 bg removals/day, **personal use only** | Pro **$9.99/mo** or **~$4.99–8/mo billed yearly ($60–96/yr)** — 600 credits, 1,000 batch | Business $24–30/mo |
| **ProductChat Studio (proposed)** | Real quota, watermarked | Pro **$4.99/mo** or **$29.99/yr ($2.50/mo)** | Lifetime **$79.99 once** |

Sources: photoroom.com/pricing (Pro $12.99 / $7.50×12), help.photoroom.com
plans article (Free = 100 exports, personal only); pixelcut.ai/pricing via
multiple Dec-2026 reviews (Pro $9.99/mo, annual $59.99–95.88).

## Why we can undercut — honestly

- **Zero marginal cost.** Competitors pay per-image GPU inference on
  servers. Our models run on the user's phone: processing a photo costs us
  nothing. The only costs are the $25 Play registration (once), support
  time, and optional model hosting (Hugging Face, free tier).
- **No server = no credit anxiety.** Their credit pools exist to meter
  GPU bills. Ours would only meter local battery/CPU, so Pro can simply be
  "no watermark, generous quota" instead of a credit casino.
- **No subscription trap.** Both competitors' reviews carry renewal/trial
  complaints. A visible **Lifetime** option at $79.99 is a differentiator
  money can't easily copy without cannibalising their MRR.

## Proposed plans

### Free — $0
- All 24 tools usable (models are local files; gating them behind a paywall
  they already downloaded would be hostile and pointless).
- **Watermark** on exports (already implemented for the free tier).
- Monthly quota by operation weight (credits exist in code):
  **recommend raising `freeMonthlyQuota` from 3 to 30 weighted ops/month**
  (one-line constant change). 3/month is far below both competitors' free
  tiers (Photoroom 100 exports/mo; Pixelcut ~3/day ≈ 90/mo) and reads as a
  demo, not a product. 30 weighted ops ≈ 15–30 photos/month — generous
  enough to judge the app, small enough that sellers upgrade.
- Standard model packs included; BiRefNet-class heavy packs still gated by
  the 8GB RAM floor in the spec, not by payment.

### Pro — $4.99/month or $29.99/year
- No watermark.
- Quota raised to **300 weighted ops/month** (recommend a Pro quota
  constant; gates already exist in `OperationGate`).
- Everything in Free, forever, offline.
- Price logic: $29.99/yr is **half of Pixelcut's cheapest annual ($59.99)**
  and **a third of Photoroom Pro ($90)** — the "cheapest serious Pro in the
  category" claim is literally true and checkable on their pricing pages.

### Lifetime — $79.99 once
- Pro forever, no renewal, no trial traps. Priced at ~2.7× the yearly plan:
  a seller who stays 3+ years saves money; we get cash up front and a
  loyal reviewer who tells other sellers.
- This is the headline differentiator: neither Photoroom nor Pixelcut
  offers lifetime at any price.

### Credit packs (existing, keep)
- 100 credits $4.99 / 500 credits $19.99 / 1200 credits $39.99 — for users
  who refuse subscriptions but burst process a catalog. Same IDs already
  in `AppConstants` (`iapCredits100/500/1200`).

## What NOT to do

- Don't copy the credit-pool theatre (8,000 credits that core tools don't
  consume): our costs don't need it, and users resent it.
- Don't gate the privacy features (offline, no upload) behind payment:
  privacy is the product's reason to exist; gating it destroys the pitch.
- Don't run a "free trial" that auto-charges: the complaint pattern
  against Pixelcut is consistent and avoidable. Lifetime + cheap yearly
  is the honest alternative.

## Implementation touchpoints (when approved)

1. `AppConstants.freeMonthlyQuota`: 3 → 30 (Free), add a Pro quota path in
   `OperationGate` (currently Pro is quota-free once `isPro`).
2. Play Console: create products `pro_monthly` ($4.99), `pro_yearly`
   ($29.99), `lifetime` ($79.99), `credits_100` ($4.99), `credits_500`
   ($19.99), `credits_1200` ($39.99) — IDs already match the code.
3. Fallback prices already in `constants.dart` match the above; if Play
   Console prices differ by region, the fallbacks are display-only.
