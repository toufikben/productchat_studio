# Store listing — ProductChat Studio (Google Play)

Ready-to-paste listing copy and the asset/declaration checklist. Prices are
proposed in `docs/PRICING.md`; the listing text below matches them.

## Listing identity

| Field | Value |
|---|---|
| App name (≤30 chars) | ProductChat Studio |
| Package | `com.productchat.aiphotostudio` |
| Category | Photography |
| Tags | Photo editor, Product photos, Background remover, AI tools |
| Contains ads | No |
| Content rating target | Everyone (photo editor; no user-generated content sharing, no chat with strangers) |
| Contact email | `www.toufik.bendjeddah@gmail.com` (entered in Store settings) |
| Privacy policy URL | `https://toufikben.github.io/productchat-policy/` (live, saved in App content) |

## Short description (≤80 chars)

EN: `AI product photos on-device: cut-outs, shadows, labels. No upload, no account.`
AR: `صور منتجات ذكية على هاتفك: قصّ وظلال ونصوص — دون رفع أو حساب.`

## Full description (EN)

```
Turn a phone snapshot into a store-ready product photo — without your
photos ever leaving the device.

ProductChat Studio runs its AI models entirely on your phone. No account,
no upload, no server. Your images stay yours.

WHAT IT DOES
• Remove background (U²-Net salient object; BiRefNet in Pro) and cut out a
  person (MediaPipe Selfie)
• Add a grounded contact shadow and replace the backdrop (white, grey,
  cream, charcoal…)
• Portrait blur from a real depth map (Depth-Anything-V2)
• Enhance, deblur (NAFNet), low-light lift (CPGA-Net), white balance
• Upscale 4× two ways — faithful (EDSR) or crisp (Real-ESRGAN)
• Straighten and fix the angle (M-LSD line detection)
• Read the label (PP-OCRv5), erase text, export a searchable image
• Tap-to-select: keep only the object you touch (Magic Touch)
• Auto-frame around the subject (UniSal saliency)
• Quality check: aesthetic + technical scores (NIMA)
• Prepare for sale: resize/pad any photo to Amazon, eBay, Etsy, Shopify
  or Walmart specs and verify it passes — in the same tap
• Extend the canvas with generated margins (MI-GAN)

PRIVATE BY DESIGN
Your photos are processed on this device and never leave it. There is no
account and nothing to sign into. Delete everything any time by clearing
the app. Model packs download once from Hugging Face; after that,
everything works offline.

Works in English and Arabic (full RTL interface).
```

## Full description (AR)

```
حوّل لقطة الهاتف إلى صورة منتج جاهزة للمتجر — دون أن تغادر صورك جهازك أبداً.

يعمل ProductChat Studio بنماذج ذكاء اصطناعي على هاتفك بالكامل. لا حساب،
لا رفع، لا خادم. صورك تبقى لك.

ماذا يفعل؟
• إزالة الخلفية (U²-Net للجسم البارز، وBiRefNet في Pro) وقصّ الشخص (MediaPipe Selfie)
• ظل واقعي واستبدال الخلفية (أبيض، رمادي، كريمي، فحمي…)
• تمويه بورتريه من خريطة عمق حقيقية (Depth-Anything-V2)
• تحسين وإزالة ضبابية (NAFNet)، ورفع إضاءة الليل (CPGA-Net)، وتوازن أبيض
• تكبير 4× بطريقتين — أمين (EDSR) أو حاد (Real-ESRGAN)
• استقامة وتصحيح زاوية (كشف خطوط M-LSD)
• قراءة الملصق ومسح النص وتصدير صورة قابلة للبحث (PP-OCRv5)
• اللمس للاختيار: أبقِ فقط ما تلمس (Magic Touch)
• قصّ تلقائي حول المنتج (UniSal)
• فحص جودة: درجتان جمالية وتقنية (NIMA)
• التحضير للبيع: مقاس أي متجر (أمازون، إي باي، إتسي، شوبيفاي، وولمارت)
  مع تحقق فوري أن الملف يمرّ
• توسيع اللوحة بهوامش مولّدة (MI-GAN)

خاص بالتصميم
تُعالج صورك على هذا الجهاز ولا تغادره أبداً. لا حساب ولا تسجيل دخول.
ويمكنك حذف كل شيء في أي وقت بمسح التطبيق. تُنزَّل حزم النماذج مرة واحدة،
ثم يعمل كل شيء دون اتصال.

يعمل بالعربية (واجهة كاملة من اليمين لليسار) والإنجليزية.
```

## Graphics checklist (Play specs)

| Asset | Spec | Status |
|---|---|---|
| App icon | 512×512 PNG | ✅ `store_assets/app_icon_512_final.png` (verified 512×512) |
| Feature graphic | 1024×500 JPEG/PNG | ✅ `store_assets/feature_graphic_1024x500_final.jpg` (verified 1024×500) |
| Phone screenshots | 1080×1920 recommended (min side 320px, max 3840px) | ⚠️ assemble from device captures — see below |
| Promo video | YouTube URL (optional) | ⏳ upload `reel_all.mp4` to YouTube, paste URL |

Screenshot set to upload (from physical-device captures, in order):
1. Onboarding privacy page (`docs/evidence/00_onboarding/en_5_privacy.png`)
2. Home / Quick Actions (`00-home` device capture)
3. Remove BG result (editor screen)
4. Replace background result
5. Erase text result
6. Prepare for sale verdict

Screenshots are 720×1604 device captures — accepted by Play (≥320px side).
For a crisper listing, re-capture at the phone's native resolution before
submission; do not upscale (it only blurs).

## Data safety (Play Console answers)

- **Data collected:** none. No accounts, no analytics SDKs, no ads SDKs
  (verified in `pubspec.yaml`: no Firebase/Analytics/AdMob/Crashlytics).
- **Data shared with third parties:** none.
- **Photos/videos:** processed **on-device only**; never uploaded. The app's
  only network traffic is downloading optional AI model packs from
  Hugging Face (`huggingface.co`) at the user's request from
  Settings → Model packs.
- **Deletion:** deleting app data / uninstalling removes everything,
  including downloaded models and edited copies in the app cache.
- **Encryption in transit:** model downloads use HTTPS.

## Declarations

- Ads: **No ads.**
- Target audience: 13+ (general), not directed at children.
- News / government affiliation: No.
- Photo picker permission: current Android Photo Picker (no broad
  storage access needed on modern Android).
- Account creation: **None** — the listing must not claim sign-in.

## Pre-submission checks

- [ ] Host `privacy-policy.html` and paste its URL.
- [ ] Confirm contact/support email.
- [ ] Upload production AAB signed with the upload key (see
      `RELEASE_SIGNING.md`); verify with `bundletool` / Play upload result.
- [ ] Closed testing track first (new personal accounts: 12 testers / 14 days
      requirement) before production access.
- [ ] In-app products created in Play Console with IDs
      `pro_monthly`, `pro_yearly`, `lifetime`, `credits_100`, `credits_500`,
      `credits_1200` (must match `AppConstants` exactly), prices per
      `docs/PRICING.md`.
- [ ] Data safety form filled per above; content rating questionnaire.
- [ ] Feature graphic + icon + screenshots uploaded; promo video URL added.
