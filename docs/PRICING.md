# Pricing — free / paid plans (APPROVED, implemented Dec 2026)

Competitor prices researched 2026-12-09 from public pricing pages:

| | Free tier | Paid (entry) | Paid (upper) |
|---|---|---|---|
| **Photoroom** | 100 exports/mo, **personal use only** | Pro **$12.99/mo** or **$7.50/mo billed yearly ($90/yr)** — 8,000 credits, 1,000 exports | Max $34.99 / $250yr; Ultra $99 / $990yr |
| **Pixelcut (Pixa)** | ~3 bg removals/day, **personal use only** | Pro **$9.99/mo** or **~$4.99–8/mo billed yearly ($60–96/yr)** — 600 credits, 1,000 batch | Business $24–30/mo |
| **ProductChat Studio (ours)** | **30 ops/mo, watermarked** | Pro **$4.99/mo** or **$9.99/yr** — unlimited, no watermark | Lifetime **$19.99 once** |

## Why we can undercut — honestly

- **Zero marginal cost.** Competitors pay per-image GPU inference on
  servers. Our models run on the user's phone: processing a photo costs us
  nothing. The only costs are the $25 Play registration (once), support
  time, and optional model hosting (Hugging Face, free tier).
- **No server = no credit anxiety.** Their credit pools exist to meter
  GPU bills. Ours would only meter local battery/CPU, so Pro is simply
  "no watermark, unlimited" — implemented by charging Pro nothing in
  `OperationGate` (previously Pro spent a credits balance that started
  at zero: paying twice for the same thing).
- **No subscription trap.** Both competitors' reviews carry renewal/trial
  complaints. The yearly plan costs two months ($9.99 for 12), and
  Lifetime at $19.99 once is a differentiator money can't easily copy.

## Plans (as implemented)

### Free — $0
- All tools except the two Pro-only ops (`conversational`, `inpaint`)
  in `OperationGate.proOnlyOps`.
- **30 operations/month** (`AppConstants.freeMonthlyQuota`), then the
  paywall. One slot per operation (the weighted table in costOf()
  prices Pro's old credit spend; Free counts operations).
- Watermarked exports (text outputs exempt — there is nowhere to hide
  a brand in words); embedded searchable text is re-embedded after
  watermarking so the file stays useful.
- 7-day Pro trial for new users (`TrialService`), granted locally,
  auto-expires, never touches a paid entitlement. No card, no
  auto-charge trap.

### Pro — $4.99/month or $9.99/year
- No watermark. **Unlimited operations, no credit spend.**
- Everything offline; privacy features are never paywalled.

### Lifetime — $19.99 once
- Pro forever. ~2× the yearly plan: a seller who stays 2+ years saves
  money; we get cash up front. Neither competitor offers lifetime.

### Credit packs ($4.99 / $19.99 / $39.99) — silent legacy option
- Still purchasable (IDs already in code) but spent nowhere after the
  OperationGate fix. Keep the products creatable in Play Console so
  existing IDs stay valid; do not promote them on the paywall.

## Play Console products to create (exact IDs — must match code)

| Product ID | Type | Price (US) |
|---|---|---|
| `pro_monthly` | subscription (monthly) | $4.99 |
| `pro_yearly` | subscription (yearly) | $9.99 |
| `lifetime` | one-time | $19.99 |
| `credits_100` | consumable | $4.99 |
| `credits_500` | consumable | $19.99 |
| `credits_1200` | consumable | $39.99 |

Fallback display prices in `AppConstants.fallbackPrices` and
`BillingService._productAmount` already match. If Play Console prices
differ by region, fallbacks are display-only.

### Do NOT add a Play free trial to the subscription

The 7-day trial is granted **locally** (`TrialService` →
`ProService.activateLocalTrial`, no card, no auto-charge). Play's own
"Free trial" offer on `pro_monthly` would stack on top of it: a user who
takes the local trial and then subscribes would receive a second free
week, and the two expiry clocks disagree. Leave the Play subscription
with **no** introductory offer; the trial is already in the app.
