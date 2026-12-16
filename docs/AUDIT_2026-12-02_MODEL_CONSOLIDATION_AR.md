# ProductChat Studio — تقرير تدقيق الكود وخطة دمج النماذج

التاريخ: 2026-12-02
المستودع: `toufikben/productchat_studio` @ `c717b6e` (2026-09-30)
النطاق: تدقيق وظيفي كامل (Dart + جسور Android Kotlin الأصلية) + مقترح تقليص عدد النماذج.
جميع الأحجام وقيم SHA-256 أدناه أُعيد التحقق منها مقابل واجهة Hugging Face API الحيّة في هذا التاريخ.

---

## القسم الأول — تقرير العيوب

### P0 — عيوب حاجزة / تُشحن معطوبة

| # | الموقع | العيب | الأثر |
|---|---|---|---|
| 1 | `lib/core/feature_flags.dart` مقابل `docs/MODEL_INVENTORY.md` و`AI_HANDOFF.md` | الميزات `miGan` و`lamaInpaint` و`realEsrgan` في حالة `beta` (أي مُفعّلة). لكن `MODEL_INVENTORY` يقول إن وقت تشغيل MI-GAN «غير مُثبَّت»، و`AI_HANDOFF` يقول يجب إبقاء MI-GAN معطّلاً لحين الحصول على إذن تجاري. | المستخدم يستطيع تفعيل عمليات لا يمكن أن تنجح. تعارض مباشر بين الكود والتوثيق. |
| 2 | `lib/features/settings/models_screen.dart:33` (`kModels`) | مركز النماذج يعرض 3 نماذج فقط (`lama`, `real_esrgan`, `birefnet`). MI-GAN وMODNet غائبان. | لا يوجد أي مسار في الواجهة لتنزيل MI-GAN، رغم أن `FeatureFlags.miGan` مُفعّل و`DeviceTierService` يختار MI-GAN للأجهزة high/medium. ميزة مسدودة الطريق. |
| 3 | `lib/services/ai/migan_service.dart` | يقرأ ملف النموذج من القرص مباشرة. يتجاوز `ModelManager` بالكامل — لا تحقق SHA-256، ولا معالجة `.part`، ولا فحص جاهزية. | ملف نموذج تالف أو ناقص أو خبيث يُنفَّذ بصمت. كل النماذج الأخرى تمر عبر `ModelManager.isReady()`. |
| 4 | `android/.../native/BiRefNetChannel.kt` | `handleRemoveBg` يُشغّل استدلال ONNX على خيط استدعاء MethodChannel نفسه. `SeikaChannel` بشكل صحيح يُنشئ `Thread` منفصلاً. | إزالة خلفية بدقة 1024×1024 على نموذج بحجم 109 MB تحجب خيط المنصّة → تقطيع في الواجهة أو ANR. وهذه أكثر عملية AI استخداماً في التطبيق. |
| 5 | `lib/features/chat/chat_controller.dart` (`_dispatch`) مقابل `lib/services/ai_service.dart` (`apply`) | `EditOp.enhance` في المحادثة يستدعي `UpscaleService.upscale(factor: 4)`، بينما `AiService.apply` يستخدم `BasicEnhanceService` (bicubic + unsharp). | نيّة مستخدم واحدة تنتج نتيجتين مختلفتين تماماً حسب الشاشة التي دخل منها. |
| 6 | `android/.../native/SeikaChannel.kt` (`runEsrgan`) | وسيط `factor` القادم من Dart يُتجاهل؛ النموذج ثابت على x4. أبعاد المخرجات لا تُتحقق مقابل المعامل المطلوب. | `upscale(factor: 2)` يُرجع 4× بصمت. أي مستدعٍ يحسب ميزانية الذاكرة على 2× يحصل على 4×. |
| 7 | `lib/services/ai_service.dart:438` و`lib/services/compliance_service.dart:244` | صنفان مختلفان باسم `ExportService` بسلوك مختلف؛ المستهلكون يغطّون ذلك بـ `hide ExportService` على الاستيرادات. | دلالتا تصدير في تطبيق واحد. أي مستدعٍ جديد يختار بصمت ما يحلّه ترتيب الاستيراد. |

### P1 — عيوب وظيفية / منطقية

| # | الموقع | العيب |
|---|---|---|
| 8 | `lib/services/smart_product_photo_engine.dart` (`_plan`) | الشرط `crop: image.productCoverage < 0.35` يتحقق في عملي كل صورة ذات تغطية منخفضة؛ وخطوة `enhance` مرتبة *بعد* `crop`، فتُنجز أعمال التفاصيل على بكسلات تُهمَل بعدها. ويمكن جدولة `removeBackground` و`replaceBackground` معاً → تمريرتا فصل كاملتان لعملية واحدة. |
| 9 | `SeikaChannel.runLaMa` | `LAMA_SIZE` مثبّت على 512. أي إدخال ليس 512 يُصغَّر (فقدان جودة ثم تكبير عكسي). القناع يُثنَّى عند `lum > 128` بلا تنعيم حواف → خطوط فصل ظاهرة على الشعر والحواف الناعمة. |
| 10 | `feature_flags.dart` (`conversationalEdit` = `comingSoon`) مقابل `chat_controller.dart` و`EditOp.conversational` | المسار موصول بالكامل لكنه محجوب بـ `comingSoon`؛ الوصول إليه يُنتج خطأ عاماً بدلاً من رسالة «غير متاح بعد» التي يَعِد بها مستوى العلم. |
| 11 | `lib/services/ai_service.dart:503,517` (`removeBgQuality`) + `lib/core/constants.dart:9-10` | `removeBgQuality` (`fast`/`balanced`/`best`) لا يُضبط إلا من `developer_screen.dart` — لم يُوصَل أبداً من واجهة المنتج. و`creditsPerBackgroundPro` (2) و`creditsPerBackgroundUltra` (3) مُعرَّفان ولا يُشار إليهما في أي مكان؛ لا يُحصَّل إلا `creditsPerBackgroundFast` (1). تسعير ثلاثي مُعلَن، وتنفيذ أحادي. |
| 12 | `MainActivity.kt` (`registerSafely`) | القناتان `com.productchat/modnet` و`com.productchat/mobilesam` مُسجَّلتان؛ والبحث لا يجد أي مستدعٍ من Dart لأيّ منهما. سطح أصلي ميت، ووزن إضافي في APK، وسطح هجوم إضافي. |
| 13 | `lib/services/device_tier_service.dart:130` | الفئة low تختار `'modnet'` — لكن لا شيء يستدعي قناة MODNet. أجهزة الفئة المنخفضة تنتهي بلا نموذج على الإطلاق. |
| 14 | `lib/services/` (`ShadowService`, `RelightService`, `ColorizeService`, `AIDescriptionService`) | ليست ذكاءً اصطناعياً. إزاحة قناة ألفا بـ box-blur تُقدَّم كـ«ظل»؛ ومصفوفة ألوان ثابتة كـ«إضاءة»؛ وLUT ثابت كـ«تلوين»؛ واستدلالات سطوع/لون كـ«وصف بالذكاء الاصطناعي». تُباع للمستخدم كميزات مدعومة بنماذج. |
| 15 | `docs/MODEL_LICENSES.md` | LaMa وMI-GAN دُرِّبا على Places2، وشروطها غير تجارية. والوثيقة نفسها تحمل ملاحظة «LICENSE NOT VERIFIED independently». خطر ترخيص على إعادة البيع التجاري بالنسبة لنموذجي الـ inpainting. |

### P2 — عيوب بنيوية / واجهة

| # | الموقع | العيب |
|---|---|---|
| 16 | `lib/widgets/` | 12 ملفاً صورياً بحجم 28 بايت بالضبط، كلٌّ منها يعيد تصدير `app_widgets.dart` فقط: `action_chip`, `app_icons`, `before_after_slider`, `credits_pill`, `dialogs`, `empty_state`, `gradient_button`, `image_preview`, `modern_card`, `offline_banner`, `share_button`, `undo_redo_bar`. طبقة توجيه ميتة؛ كل استيراد كذبة عن مكان القطعة الفعلي. |
| 17 | `lib/models/edit_result.dart` (45 B)، `lib/services/marketplace_service.dart` (114 B)، `lib/services/notification_service.dart` (67 B)، `lib/services/platform/analytics_service.dart` (99 B)، `lib/models/recipe.dart` (180 B)، `lib/models/platform_spec.dart` (400 B) | ملفات شبه فارغة. و`marketplace_service.dart` يكرّر صنفاً معرَّفاً أصلاً في `marketplace_screen.dart:245`. |
| 18 | `lib/core/feature_flags.dart` + `lib/ui/productchat_ui_overhaul.dart:17` | صنفان غير مترابطين باسم `FeatureFlags`. أحدهما سجل مستويات، والآخر مجموعة `const bool`. مصدران متعارضان لحقيقة «هل هذه الميزة مُفعّلة». |
| 19 | `lib/core/constants.dart:21` | الاسم البديل `creditsPerBackground = creditsPerBackgroundFast` يُبقي نموذج تسعير ثلاثي ميتاً حيّاً. |

### عيوب شاملة

- `minSdk 24`، `compileSdk/targetSdk 36`، ولا `abiFilters` → تُشحن كل معماريات ABI، ويعمل ONNX Runtime على 32-بت أيضاً. أي انتقال إلى LiteRT يفرض `minSdk 30` + `arm64-v8a` فقط (انظر القسم الثالث).
- إجمالي تنزيل النماذج حالياً: **318.9 MB** عبر 4 ملفات قابلة للتنزيل.

---

## القسم الثاني — مرشّحات النماذج المتحقَّقة

### 2.1 التقطيع / إزالة الخلفية

| النموذج | الترخيص | الحجم (متحقَّق) | SHA-256 | التشغيل | ملاحظة |
|---|---|---|---|---|---|
| **BiRefNet-lite fp16** (موجود في التطبيق) | MIT | 114,538,221 B | `d39b897c…ec402` | ONNX، يعمل اليوم | يُبقى. إدخال/إخراج 1024². |
| **BEN2 Base fp16** `onnx-community/BEN2-ONNX` | MIT | 219,121,675 B | `dfdc25f4…5cedf1` | ONNX | أفضل تقطيع للشعر والمنتجات (confidence-guided). أكبر بـ 104 MB من BiRefNet-lite. |
| **ORMBG fp16** `onnx-community/ormbg-ONNX` | Apache-2.0 | 88,117,930 B | `06e4236d…3cf57` | ONNX | معمارية ISNet، **مُحسَّن لصور الأشخاص** — نطاق خاطئ للمنتجات. مرفوض. |
| MODNet (أصلي، غير مستخدم) | Apache-2.0 | ~25 MB | — | ONNX | صفر مستدعين. يُحذف. |

**الحكم:** BiRefNet-lite يبقى النموذج الوحيد للتقطيع. BEN2 ترقية اختيارية للجودة فقط إذا كان الـ 104 MB الإضافية مقبولة.

### 2.2 الـ Inpainting / إزالة العناصر

| النموذج | الترخيص | الحجم (متحقَّق) | SHA-256 | التشغيل | زمن الاستجابة |
|---|---|---|---|---|---|
| **MI-GAN pipeline v2 ONNX** | MIT | ~28.1 MB | `6f1f3530…8c40b` | ONNX، minSdk 24 | مُكتفٍ بذاته: صورة + قناع uint8 → uint8 RGB، أبعاد ديناميكية H/W، وقص/تحجيم/تنعيم داخلي. لا حاجة لمعالجة مسبقة في Kotlin. |
| **MI-GAN LiteRT fp16** `litert-community/MI-GAN-512-Places2-LiteRT` | MIT | 16,312,640 B | `ef53f8dc…63c25f` | LiteRT | **~6 ms** على Pixel 8a GPU. يتطلب minSdk 30 + arm64-v8a. XNNPACK لا يملك مسار CPU — GPU إلزامي. |
| LaMa fp16 (الحالي) | Apache-2.0 | 107,762,632 B | `37f2e488…7fb4ea` | ONNX | 512 مثبّت، بلا تنعيم، وخطر ترخيص Places2. **يُحذف.** |
| `qualcomm/LaMa-Dilated` | — | 174 MB | — | QNN/TFLite | أكبر من LaMa بلا فائدة. مرفوض. |
| `qualcomm/AOT-GAN` | — | 58 MB | — | ONNX | مُدرَّب على وجوه (CelebAHQ). نطاق خاطئ. مرفوض. |

**الحكم:** نموذج inpainting واحد، لا اثنان. يُختار حسب تحمّل `minSdk` (القسم الثالث).

### 2.3 التكبير / استعادة التفاصيل

| النموذج | الترخيص | الحجم (متحقَّق) | SHA-256 | ملاحظة |
|---|---|---|---|---|
| **Real-ESRGAN-general-x4v3 fp16** `skillsafe-ai/realesr-general-x4v3` | BSD-3-Clause | **2,445,496 B** | `8dedfc4b…133a67` | SRVGGNetCompact، 1.21 مليون معامل، أبعاد ديناميكية H/W، opset 17. **أصغر 30× من النموذج الحالي 67 MB.** |
| Real-ESRGAN-general-x4v3 fp32 | BSD-3-Clause | 4,866,428 B | `a946f7a9…4a00e` | يُستخدم إذا سبّب fp16 تدرّجاً لونياً. |
| **NERVE 4x** `Phips/NERVE` | Apache-2.0 | 7,212,448 B | `9701ff48…f9e3d3` | 1.8 مليون معامل، بيانات تدريب CC0 — أنظف ترخيص على الإطلاق. ONNX + ncnn fp16. لديه وضع استعادة `OTF_gan`. |
| SPAN `spanx4_ch48` | Apache-2.0 | 0.9 MB fp16 | — | الأسرع، الأقل جودة. |
| Real-ESRGAN x4plus (الحالي) | BSD-3 | 67,051,616 B | `5c586662…b89c033` | يُستبدل. |

**الحكم:** استبدال x4plus بـ general-x4v3. من 67 MB إلى 2.33 MB، وx4v3 هو النموذج *الأفضل* للصور الواقعية (نسخة general/denoise؛ أما x4plus فيُفرط في الحدّة).

### 2.4 العمق (يُفعّل إضاءة وظلاً حقيقيين)

| النموذج | الترخيص | الحجم | التشغيل |
|---|---|---|---|
| **Depth-Anything-V2-Small fp16** `onnx-community/depth-anything-v2-small` | Apache-2.0 | 49.6 MB (`model_int8.onnx` بـ 27.3 MB، `model_q4f16.onnx` بـ 19.1 MB) | ONNX |

هذه هي القطعة المفقودة: بوجود خريطة عمق، تصبح الإضاءة والظل **حسابات تظليل حتمية** (Lambert + إسقاط ظل تلامسي) بدلاً من مصفوفات ألوان مزيفة — بلا نموذج انتشار، وبلا IC-Light بحجم 1.7 GB.

### 2.5 طبقة تحليلات اختيارية

| النموذج | الترخيص | الحجم (متحقَّق) | SHA-256 | يحلّ محل |
|---|---|---|---|---|
| **NIMA aesthetic fp16** `litert-community/NIMA-LiteRT` | Apache-2.0 | 6,448,632 B | `a5051a0f…bcb9320` | «تحليل الجودة» الاستدلالي |
| **NIMA technical fp16** | Apache-2.0 | 6,449,632 B | `34fe245d…b81f0fa` | «الحدّة/الضوضاء» الاستدلالي |
| **DDColor-tiny fp16** `edgetools/ddcolor` | Apache-2.0 | 135,444,402 B | `2653da00…5e82e6` | `ColorizeService` القائم على LUT ثابت |
| **SmolVLM2-500M** `litert-community/SmolVLM2-500M` | Apache-2.0 | 363 MB int4 | المستودع `0243cfa3…99260` | محلّل `_parse` الكلمي + `AIDescriptionService` |

حزمة `flutter_edge_ai` 2.8.0 + `flutter_edge_ai_litertlm` 1.22.1 (على pub.dev) تُشغّل ملفات `.litertlm` على Android/iOS/سطح المكتب عبر FFI. أندرويد يتطلب **minSdk 30 وarm64-v8a فقط**.

### 2.6 مرفوضة صراحةً

| النموذج | السبب |
|---|---|
| RMBG-2.0 (BRIA) | أوزان غير تجارية. |
| DreamLite (ByteDance) | CC BY-NC 4.0. مضبوط أصلاً على `dreamLiteEnabled = false`. |
| `mlfarinha/pixlrelight` | CC BY-NC 4.0. |
| SDMatte / LiteSDMatte | نقطة تحقق بحجم 12.2 GB — مستحيل على الهاتف. |
| IC-Light / إضاءة SD1.5 | UNet بحجم 0.86–1.7 GB. تجاوزه العمق + التظليل. |
| FLUX.2 klein 4B، Z-Image 6B، OmniGen2، Qwen-Image-Edit 20B، Step1X-Edit | ذاكرة VRAM بين 13 و31 GB. للخوادم فقط. |
| Bonsai Image (FLUX.2 ثلاثي) | 126 ثانية لكل صورة، وذروة 5 GB. |
| Mobile-O-0.5B | ترخيص غير متحقَّق؛ موحّد T2I+تحرير لكن ~2 GB. |
| BlazeEdit (Google، 195 M) | أفضل توافق تصوّري (290 ms على Edge TPU، بلا مُرمِّز نصي) لكن **لا أوزان عامة**. يُراقَب. |

---

## القسم الثالث — المعمارية المستهدفة المقترحة

### الخيار A — ONNX فقط (موصى به)

يُبقي `minSdk 24`، وكل معماريات ABI، وكل جسور Kotlin الحالية. بلا وقت تشغيل جديد.

| # | النموذج | الحجم | يخدم |
|---|---|---|---|
| 1 | BiRefNet-lite fp16 (يُبقى) | 114.5 MB | إزالة الخلفية، و**مصدر القناع للظل والإضاءة** |
| 2 | MI-GAN pipeline v2 ONNX | 28.1 MB | inpainting / إزالة عناصر (يستبدل MI-GAN + LaMa) |
| 3 | Real-ESRGAN-general-x4v3 fp16 | 2.4 MB | تكبير + استعادة تفاصيل (يستبدل x4plus) |
| 4 | Depth-Anything-V2-Small fp16 | 49.6 MB | إضاءة حقيقية، ظل تلامسي، وعمق ميداني اختياري |

**تنزيل النواة: ~195 MB** (كان 318.9 MB، أي −39%).
**عدد النماذج: من 6 إلى 4.** المحذوفة: LaMa (107.8 MB)، Real-ESRGAN-x4plus (67 MB)، MODNet (25 MB غير مستخدم). ويبقى PatchMatch كبديل مجاني خوارزمي.

### الخيار B — LiteRT أولاً (الأسرع، دعم أجهزة أضيق)

- MI-GAN LiteRT بـ 16.3 MB عند ~6 ms على GPU، وNIMA LiteRT بـ 12.9 MB، وSmolVLM2-500M بـ 363 MB عبر `flutter_edge_ai`.
- التكلفة: **minSdk من 24 إلى 30**، و**arm64-v8a فقط**. والتقطيع لا يملك نسخة LiteRT → وقتا تشغيل مختلطان (ONNX + LiteRT) ومديرا نماذج.

**التوصية: الخيار A.** الخيار B يشتري ~50 ms في الـ inpainting مقابل تفرّع في وقت التشغيل واقتطاع من دعم الأجهزة.

### تغطية الوظائف

| الوظيفة | اليوم | الخيار A | التغطية |
|---|---|---|---|
| إزالة الخلفية | BiRefNet | BiRefNet | ✅ |
| إزالة العناصر / inpainting | MI-GAN + LaMa | MI-GAN | ✅ |
| التحسين | مزيّف (bicubic + unsharp) | ESRGAN-x4v3 + unsharp | ✅ حقيقي |
| التكبير | x4plus (67 MB) | x4v3 (2.4 MB) | ✅ أفضل وأصغر 30× |
| الإضاءة | مصفوفة ألوان مزيّفة | عمق + تظليل Lambert | ✅ حقيقي |
| الظل | box-blur مزيّف | قناع + إسقاط عمق | ✅ حقيقي |
| التلوين | LUT مزيّف | *(اختياري: DDColor بـ 129 MB)* | ⚠️ اختياري |
| تحليل الجودة | استدلالات | *(اختياري: NIMA بـ 12.9 MB)* | ⚠️ اختياري |
| الوصف / فهم اللغة | محلّل `_parse` الكلمي | *(اختياري: SmolVLM2 بـ 363 MB)* | ⚠️ اختياري |
| التصدير / الدفعات / الوصفات / الامتثال / مطابقة المنتج / قص الحدود | حتمية | حتمية | ✅ بلا تغيير |

نماذج النواة الأربعة تغطي **6 من 9** وظائف AI باستدلال حقيقي (67%)، والطبقة الاختيارية ترفعها إلى 100%.

---

## القسم الرابع — ملاحظات الترحيل

1. `migan_pipeline_v2.onnx` يحتاج عقد جسر Kotlin جديداً: صورة + قناع كموترات uint8 داخلاً، وRGB uint8 خارجاً، بأبعاد ديناميكية H/W. يمكن تبسيط `MIGanChannel.kt` — وإسقاط كل المعالجة المسبقة.
2. استبدال ESRGAN مباشر: نفس توقيع `runEsrgan`، لكن **يجب احترام `factor`** والتحقق من حجم المخرجات (العيب #6).
3. إصلاح خيط BiRefNet (العيب #4) مستقل عن اختيار النموذج — يُنجز أولاً.
4. نموذج العمق يضيف جسراً واحداً؛ والتظليل يُنفَّذ في Dart أو في fragment shader، بلا نموذج إضافي.
5. يجب إعادة كتابة `MIGanService` فوق `ModelManager` (العيب #3) قبل تثبيت أي استبدال للنماذج.
6. إذا اعتُمدت DDColor / NIMA / SmolVLM2، فيجب أن تكون **تنزيلاً عند الطلب، ولا تُضمَّن في الحزمة أبداً**، ومحجوبة خلف مدخلات `FeatureFlags` حقيقية مع صف في مركز النماذج لكل منها (يعالج العيب #2 بنيوياً).
