# دليل إعداد نماذج الذكاء الاصطناعي

## المشكلة التي تم إصلاحها

كان التطبيق يتجمد ويخرج عند الضغط على أزرار الذكاء الاصطناعي (BG, Smart Product Photo, Enhance) بسبب:

1. **معالجة الصور الثقيلة على الـ UI thread الرئيسي** - تسبب ANR (Application Not Responding)
2. **عدم وجود حراسة عند غياب النموذج** - الوصول إلى جلسة ONNX غير مهيأة يرمي استثناءً غير معالج
3. **رسائل خطأ غير واضحة** لا توجّه المستخدم إلى كيفية تحميل النماذج المطلوبة

## الإصلاحات المطبقة

### 1. نقل المعالجة إلى Background Thread

تم تعديل `SeikaChannel.kt` لنقل جميع عمليات معالجة الصور الثقيلة (BG removal, Inpainting, Upscaling) إلى خيوط منفصلة بدلاً من الـ UI thread الرئيسي، مع إعادة النتائج عبر `Handler(Looper.getMainLooper()).post`. هذا يمنع التجميد والخروج المفاجئ.

### 2. فحص حالة النماذج قبل المعالجة

قبل بدء أي عملية ONNX، الكود الآن يتحقق من أن الجلسة محمّلة ويرجع خطأ `MODEL_NOT_LOADED` بدل الانهيار:
- **LaMa**: مطلوب لـ Inpainting بالقناع
- **Real-ESRGAN**: مطلوب لـ Upscale
- **PatchMatch**: يعمل بدون نماذج (خوارزمية Kotlin صرفة)
- **BiRefNet**: مطلوب لإزالة الخلفية Balanced/Best

### 3. رسائل خطأ واضحة

عندما يكون النموذج غير محمل، تظهر رسالة واضحة في التطبيق:
```
"LaMa model is not loaded. Please go to Settings > Models to download it first."
"Real-ESRGAN model is not loaded. Please go to Settings > Models to download it first."
```

### 4. حماية الصور الصغيرة

فحص `IMAGE_TOO_SMALL` قبل PatchMatch (الحد الأدنى 3×3 بكسل) بدل رمي `IllegalArgumentException`.

## كيفية تحميل النماذج

1. افتح التطبيق
2. اذهب إلى **Settings** (الإعدادات)
3. اختر **Models** (النماذج)
4. اضغط على **Download** بجانب كل نموذج تريد تحميله

## أحجام النماذج (المعتمدة في شاشة Models)

| النموذج | الحجم | الاستخدام |
|---------|-------|-----------|
| LaMa | ~103 MB | Inpainting بالقناع |
| Real-ESRGAN | ~64 MB | Upscale ×2/×4 |
| BiRefNet Lite | ~109 MB | إزالة خلفية عالية الجودة |

الإجمالي لجميع النماذج: **~276 MB** (لا يجب تحميلها كلها — حمّل فقط ما تحتاجه).

## الميزات التي تعمل بدون نماذج

الميزات التالية **تعمل فوراً** بدون الحاجة لتحميل نماذج:

- **Remove BG (Fast)** - خوارزمية PatchMatch المدمجة في Kotlin
- **Smart Analysis** - تحليل محلي للصورة (سطوع، دقة، تعقيد الخلفية)
- **Shadow** - إضافة ظلال محلية
- **Relight** - تصحيح الإضاءة المحلي
- **Colorize** - تلوين محلي
- **Export** - تصدير محلي

## الميزات التي تحتاج نماذج

- **Remove BG (Balanced/Best)** - تحتاج BiRefNet Lite (~109 MB)
- **Inpaint بالقناع** - يحتاج LaMa (~103 MB)
- **Enhance/Upscale ×4 في شاشة الدردشة (Smart Product Photo)** - يحتاج Real-ESRGAN (~64 MB)
- **التحسين الأساسي ×2 في المحرر** - محلي بدون نموذج

## استهلاك الرصيد (من الكود الفعلي)

| العملية | التكلفة | يحتاج نموذجاً |
|---------|--------|--------------|
| Remove BG (Fast) | 1 credit | لا |
| Remove BG (Balanced/Best) | 1 credit | نعم (BiRefNet) |
| Inpaint بالقناع | 3 credits | نعم (LaMa) |
| Enhance/Upscale ×4 (الدردشة) | 2 credits | نعم (Real-ESRGAN) |
| Shadow | 1 credit | لا |
| Relight | 2 credits | لا |
| Export | 0 | لا |

ملاحظة: مستخدمو Pro لا يُخصم من رصيدهم.

## ملاحظات مهمة

1. **النماذج تُحمّل مرة واحدة فقط** - بعد التحميل، تبقى متاحة حتى تحذفها
2. **التحقق من SHA-256** - التطبيق يتحقق من سلامة كل نموذج بعد التحميل
3. **المساحة المطلوبة** - تأكد من وجود مساحة كافية (إجمالي ~276 MB لجميع النماذج)
4. **التحميل يستغرق وقتاً** - اعتماداً على سرعة الإنترنت

## استكشاف الأخطاء

### خطأ "MODEL_NOT_LOADED"
- الحل: اذهب إلى Settings > Models وحمّل النموذج المطلوب (LaMa أو Real-ESRGAN أو BiRefNet)

### التطبيق يتجمد أثناء المعالجة
- تم إصلاحه! المعالجة الآن في background thread مع إعادة النتيجة للـ UI thread
- إذا استمرت المشكلة، أعد تشغيل التطبيق

### خطأ "SHA-256 mismatch"
- الملف تالف أو التحميل لم يكتمل
- الحل: احذف النموذج وأعد تحميله

### خطأ "Image is too small"
- الصورة أصغر من 3×3 بكسل؛ استخدم صورة أكبر

## للمطورين

الكود المعدل:
- `SeikaChannel.kt`: نقل `handleRemoveBg` و`handleInpaint` و`handleUpscale` إلى `Thread { }.start()` + حراسات `MODEL_NOT_LOADED` و`IMAGE_TOO_SMALL`
- `ai_service.dart`: تمرير `MODEL_NOT_LOADED` و`IMAGE_TOO_SMALL` برسائل مستخدم واضحة
- `seika_service.dart`: فحص حالة نموذج LaMa قبل الاستدعاء
