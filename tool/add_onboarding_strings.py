# -*- coding: utf-8 -*-
"""Add the first-run onboarding strings to every ARB file, safely.

Existing-tooling hazard this works around: appending keys before the closing
brace of an ARB leaves a missing or trailing comma, and a Python json load/dump
round-trip would reformat the whole file and destroy the diff. So this inserts
the new entries immediately before the final closing brace, with a comma placed
correctly, and never touches anything else.

Arabic is written first and the rest are translated; every locale must get a real
translation because the UI resolves these through AppLocalizations, never a
fallback sentence.
"""

import io
import os
import re

BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "lib", "l10n")

# key -> {locale: text}
STRINGS = {
    "obSkip": {
        "en": "Skip",
        "ar": "تخطّي",
        "de": "Überspringen",
        "es": "Omitir",
        "fr": "Passer",
        "hi": "छोड़ें",
        "id": "Lewati",
        "it": "Salta",
        "ja": "スキップ",
        "ko": "건너뛰기",
        "pt": "Pular",
        "ru": "Пропустить",
        "tr": "Atla",
        "ur": "چھوڑیں",
        "fa": "رد کردن",
        "zh": "跳过",
    },
    "obNext": {
        "en": "Next",
        "ar": "التالي",
        "de": "Weiter",
        "es": "Siguiente",
        "fr": "Suivant",
        "hi": "आगे",
        "id": "Lanjut",
        "it": "Avanti",
        "ja": "次へ",
        "ko": "다음",
        "pt": "Próximo",
        "ru": "Далее",
        "tr": "İleri",
        "ur": "آگے",
        "fa": "بعدی",
        "zh": "下一步",
    },
    "obBack": {
        "en": "Back",
        "ar": "رجوع",
        "de": "Zurück",
        "es": "Atrás",
        "fr": "Retour",
        "hi": "पीछे",
        "id": "Kembali",
        "it": "Indietro",
        "ja": "戻る",
        "ko": "뒤로",
        "pt": "Voltar",
        "ru": "Назад",
        "tr": "Geri",
        "ur": "واپس",
        "fa": "بازگشت",
        "zh": "返回",
    },
    "obStart": {
        "en": "Start creating",
        "ar": "ابدأ الآن",
        "de": "Loslegen",
        "es": "Empezar",
        "fr": "Commencer",
        "hi": "शुरू करें",
        "id": "Mulai",
        "it": "Inizia",
        "ja": "はじめる",
        "ko": "시작하기",
        "pt": "Começar",
        "ru": "Начать",
        "tr": "Başla",
        "ur": "شروع کریں",
        "fa": "شروع",
        "zh": "开始",
    },

    # ── Page 1: what the app is ──
    "obP1Title": {
        "en": "Your product photos, done properly",
        "ar": "صور منتجاتك، باحتراف",
        "de": "Deine Produktfotos, richtig gemacht",
        "es": "Tus fotos de producto, bien hechas",
        "fr": "Vos photos produit, bien faites",
        "hi": "आपकी प्रोडक्ट फ़ोटो, बेहतर तरीके से",
        "id": "Foto produk Anda, dibuat rapi",
        "it": "Le tue foto prodotto, fatte bene",
        "ja": "商品写真を、きちんと",
        "ko": "제품 사진을 제대로",
        "pt": "Suas fotos de produto, bem feitas",
        "ru": "Фотографии товара — как надо",
        "tr": "Ürün fotoğrafların, hakkıyla",
        "ur": "آپ کی پروڈکٹ تصاویر، بہترین انداز میں",
        "fa": "عکس محصولات شما، درست و حرفه‌ای",
        "zh": "把你的商品照片做到位",
    },
    "obP1Body": {
        "en": "Twenty tools in one app: cut out a subject, clean up the background, "
              "fix the light, read a label, or resize for a marketplace — all "
              "without editing skills.",
        "ar": "عشرون أداة في تطبيق واحد: اقصص المنتج، نظّف الخلفية، صحّح الإضاءة، "
              "اقرأ الملصق، أو جهّز الصورة لمتجر — كل هذا دون خبرة في التصميم.",
        "de": "Zwanzig Werkzeuge in einer App: freistellen, Hintergrund aufräumen, "
              "Licht korrigieren, Etikett lesen oder für einen Marktplatz zuschneiden — "
              "ganz ohne Designkenntnisse.",
        "es": "Veinte herramientas en una app: recorta el producto, limpia el fondo, "
              "corrige la luz, lee una etiqueta o ajusta el tamaño para una tienda, "
              "sin saber de diseño.",
        "fr": "Vingt outils dans une seule app : détourer, nettoyer le fond, "
              "corriger la lumière, lire une étiquette ou recadrer pour une "
              "place de marché — sans compétences en design.",
        "hi": "एक ऐप में बीस टूल: प्रोडक्ट काटें, बैकग्राउंड साफ़ करें, रोशनी ठीक करें, "
              "लेबल पढ़ें या मार्केटप्लेस के लिए आकार बदलें — बिना डिज़ाइन जाने।",
        "id": "Dua puluh alat dalam satu aplikasi: potong produk, bersihkan latar, "
              "perbaiki cahaya, baca label, atau sesuaikan ukuran untuk marketplace — "
              "tanpa perlu keahlian desain.",
        "it": "Venti strumenti in una sola app: ritaglia il prodotto, pulisci lo sfondo, "
              "correggi la luce, leggi un'etichetta o adatta la misura per un marketplace — "
              "senza saper progettare.",
        "ja": "20のツールを1つのアプリに。切り抜き、背景の整理、明るさ補正、ラベルの読み取り、"
              "マーケットプレイス向けのサイズ調整まで、デザインの知識なしで。",
        "ko": "한 앱에 스무 가지 도구. 제품 오리기, 배경 정리, 조명 보정, 라벨 읽기, "
              "마켓플레이스용 크기 조정까지 디자인 지식 없이.",
        "pt": "Vinte ferramentas num só app: recorte o produto, limpe o fundo, "
              "corrija a luz, leia um rótulo ou ajuste o tamanho para um marketplace — "
              "sem saber design.",
        "ru": "Двадцать инструментов в одном приложении: вырезать товар, очистить фон, "
              "исправить свет, прочитать этикетку или подогнать размер под маркетплейс — "
              "без навыков дизайна.",
        "tr": "Tek uygulamada yirmi araç: ürünü kes, arka planı temizle, ışığı düzelt, "
              "etiketi oku veya pazaryeri için boyutlandır — tasarım bilgisi olmadan.",
        "ur": "ایک ہی ایپ میں بیس ٹولز: پروڈکٹ کاٹیں، پس منظر صاف کریں، روشنی درست کریں، "
              "لیبل پڑھیں یا مارکیٹ پلیس کے لیے سائز بنائیں — ڈیزائن کے بغیر۔",
        "fa": "بیست ابزار در یک برنامه: جدا کردن محصول، پاک‌سازی پس‌زمینه، اصلاح نور، "
              "خواندن برچسب یا تغییر اندازه برای فروشگاه — بدون دانش طراحی.",
        "zh": "一个应用里二十种工具：抠出商品、清理背景、修正光线、读取标签，或按平台尺寸调整——无需设计基础。",
    },

    # ── Page 2: how to use ──
    "obP2Title": {
        "en": "Pick a photo, then tap a tool",
        "ar": "اختر صورة، ثم اضغط أداة",
        "de": "Foto wählen, dann Werkzeug antippen",
        "es": "Elige una foto y toca una herramienta",
        "fr": "Choisissez une photo, puis touchez un outil",
        "hi": "फ़ोटो चुनें, फिर कोई टूल दबाएँ",
        "id": "Pilih foto, lalu ketuk alat",
        "it": "Scegli una foto, poi tocca uno strumento",
        "ja": "写真を選び、ツールをタップ",
        "ko": "사진을 고르고 도구를 누르세요",
        "pt": "Escolha uma foto e toque numa ferramenta",
        "ru": "Выберите фото и нажмите инструмент",
        "tr": "Fotoğraf seç, sonra bir araca dokun",
        "ur": "تصویر منتخب کریں، پھر کوئی ٹول دبائیں",
        "fa": "یک عکس انتخاب کنید، سپس یک ابزار را بزنید",
        "zh": "选择照片，然后点一个工具",
    },
    "obP2Body": {
        "en": "Start from the home screen. Each tile runs one job, shows the "
              "result, and keeps the original safe, so you can compare before "
              "and after and undo anything you dislike.",
        "ar": "ابدأ من الشاشة الرئيسية. كل زر يقوم بمهمة واحدة، يعرض النتيجة، "
              "ويحتفظ بالأصل كما هو، لتقارن قبل وبعد وترجع عن أي تعديل لا يعجبك.",
        "de": "Starte auf dem Startbildschirm. Jede Kachel erledigt eine Aufgabe, "
              "zeigt das Ergebnis und lässt das Original unangetastet — so kannst du "
              "vergleichen und rückgängig machen.",
        "es": "Empieza en la pantalla de inicio. Cada botón hace una tarea, muestra "
              "el resultado y mantiene el original intacto, para comparar y deshacer.",
        "fr": "Commencez sur l'écran d'accueil. Chaque bouton fait une tâche, montre "
              "le résultat et garde l'original intact, pour comparer et annuler.",
        "hi": "होम स्क्रीन से शुरू करें। हर बटन एक काम करता है, नतीजा दिखाता है और "
              "मूल सुरक्षित रखता है, ताकि आप तुलना कर सकें और बदलाव हटा सकें।",
        "id": "Mulai dari layar utama. Setiap tombol mengerjakan satu tugas, "
              "menampilkan hasil, dan menjaga aslinya, jadi Anda bisa membandingkan "
              "dan membatalkan.",
        "it": "Parti dalla schermata iniziale. Ogni pulsante fa un lavoro, mostra "
              "il risultato e tiene l'originale intatto, così puoi confrontare e annullare.",
        "ja": "ホーム画面から始めます。各ボタンは1つの作業を行い、結果を見せ、元の写真はそのまま残すので、"
              "見比べて取り消せます。",
        "ko": "홈 화면에서 시작하세요. 각 버튼은 한 가지 작업을 하고 결과를 보여 주며 원본은 그대로 두어 "
              "비교하고 되돌릴 수 있습니다.",
        "pt": "Comece na tela inicial. Cada botão faz uma tarefa, mostra o resultado "
              "e mantém o original intacto, para comparar e desfazer.",
        "ru": "Начните с главного экрана. Каждая кнопка делает одно дело, показывает "
              "результат и сохраняет оригинал — можно сравнить и отменить.",
        "tr": "Ana ekrandan başla. Her düğme tek bir iş yapar, sonucu gösterir ve "
              "orijinali korur; böylece karşılaştırıp geri alabilirsin.",
        "ur": "ہوم اسکرین سے شروع کریں۔ ہر بٹن ایک کام کرتا ہے، نتیجہ دکھاتا ہے اور "
              "اصل محفوظ رکھتا ہے، تاکہ آپ موازنہ کریں اور واپس لے سکیں۔",
        "fa": "از صفحه اصلی شروع کنید. هر دکمه یک کار انجام می‌دهد، نتیجه را نشان می‌دهد "
              "و اصل را دست‌نخورده نگه می‌دارد تا مقایسه و بازگردانی ممکن باشد.",
        "zh": "从主屏幕开始。每个按钮只做一件事，展示结果并保留原图，方便你对比和撤销。",
    },

    # ── Page 3: local AI / offline ──
    "obP3Title": {
        "en": "It works without internet",
        "ar": "يعمل بدون إنترنت",
        "de": "Es funktioniert ohne Internet",
        "es": "Funciona sin internet",
        "fr": "Ça marche sans internet",
        "hi": "यह इंटरनेट के बिना चलता है",
        "id": "Bekerja tanpa internet",
        "it": "Funziona senza internet",
        "ja": "インターネットなしで動きます",
        "ko": "인터넷 없이 작동합니다",
        "pt": "Funciona sem internet",
        "ru": "Работает без интернета",
        "tr": "İnternet olmadan çalışır",
        "ur": "یہ انٹرنیٹ کے بغیر چلتا ہے",
        "fa": "بدون اینترنت کار می‌کند",
        "zh": "没有网络也能用",
    },
    "obP3Body": {
        "en": "The AI models run on this phone. After the one-time download, "
              "editing works on a plane, in a shop basement, anywhere. Your batch "
              "of photos will not stall because the signal dropped.",
        "ar": "نماذج الذكاء الاصطناعي تعمل داخل الهاتف. بعد تنزيلها مرة واحدة، "
              "يعمل التعديل في الطائرة، أو في قبو متجر، أو في أي مكان. لن تتوقف "
              "دفعة الصور لأن الشبكة انقطعت.",
        "de": "Die KI-Modelle laufen auf diesem Telefon. Nach dem einmaligen "
              "Download funktioniert das Bearbeiten im Flugzeug, im Ladenkeller, "
              "überall — ohne dass ein Verbindungsabbruch die Arbeit stoppt.",
        "es": "Los modelos de IA funcionan en este teléfono. Tras la descarga única, "
              "puedes editar en un avión, en un sótano o donde sea, sin que un corte "
              "de señal detenga el trabajo.",
        "fr": "Les modèles d'IA tournent sur ce téléphone. Après le téléchargement "
              "unique, l'édition marche dans l'avion, en sous-sol, partout — sans "
              "que la perte de signal bloque le travail.",
        "hi": "AI मॉडल इसी फ़ोन पर चलते हैं। एक बार डाउनलोड के बाद, संपादन हवाई जहाज़ में, "
              "दुकान के तहखाने में, कहीं भी काम करता है। सिग्नल जाने से काम नहीं रुकेगा।",
        "id": "Model AI berjalan di ponsel ini. Setelah unduhan sekali, pengeditan "
              "bekerja di pesawat, di basement toko, di mana saja — tanpa terhenti "
              "karena sinyal hilang.",
        "it": "I modelli AI girano su questo telefono. Dopo il download una tantum, "
              "modifichi in aereo, in un seminterrato, ovunque — senza che la perdita "
              "di segnale blocchi il lavoro.",
        "ja": "AIモデルはこの端末で動きます。一度ダウンロードすれば、飛行機の中でも、"
              "店の地下でも、どこでも編集できます。電波が切れても作業は止まりません。",
        "ko": "AI 모델이 이 휴대폰에서 실행됩니다. 한 번만 내려받으면 비행기 안에서도, "
              "가게 지하에서도 어디서든 편집됩니다. 신호가 끊겨도 작업이 멈추지 않습니다.",
        "pt": "Os modelos de IA rodam neste telefone. Depois do download único, "
              "você edita no avião, num subsolo, em qualquer lugar — sem que a falta "
              "de sinal pare o trabalho.",
        "ru": "Модели ИИ работают на этом телефоне. После однократной загрузки "
              "редактирование работает в самолёте, в подвале магазина, где угодно — "
              "потеря сигнала не остановит работу.",
        "tr": "Yapay zekâ modelleri bu telefonda çalışır. Tek seferlik indirmeden "
              "sonra uçakta, dükkânın bodrumunda, her yerde düzenleme yapılır; "
              "sinyal gidince iş durmaz.",
        "ur": "AI ماڈلز اسی فون پر چلتے ہیں۔ ایک بار ڈاؤن لوڈ کے بعد، تدوین ہوائی جہاز میں، "
              "دکان کے تہہ خانے میں، ہر جگہ کام کرتی ہے۔ سگنل جانے سے کام نہیں رکتا۔",
        "fa": "مدل‌های هوش مصنوعی روی همین گوشی اجرا می‌شوند. پس از یک بار دانلود، "
              "ویرایش در هواپیما، زیرزمین مغازه یا هر جا کار می‌کند و قطع شبکه کار را متوقف نمی‌کند.",
        "zh": "AI 模型就在这台手机上运行。一次下载之后，飞机上、店里地下室、任何地方都能修图，信号断了也不会中断。",
    },

    # ── Page 4: quality / speed ──
    "obP4Title": {
        "en": "Real results, not filters",
        "ar": "نتائج حقيقية، ليست فلاتر",
        "de": "Echte Ergebnisse, keine Filter",
        "es": "Resultados reales, no filtros",
        "fr": "De vrais résultats, pas des filtres",
        "hi": "असली नतीजे, फ़िल्टर नहीं",
        "id": "Hasil nyata, bukan filter",
        "it": "Risultati veri, non filtri",
        "ja": "フィルターではなく、本物の仕上がり",
        "ko": "필터가 아닌 실제 결과",
        "pt": "Resultados reais, não filtros",
        "ru": "Настоящий результат, а не фильтры",
        "tr": "Filtre değil, gerçek sonuç",
        "ur": "اصلی نتائج، فلٹرز نہیں",
        "fa": "نتیجه واقعی، نه فیلتر",
        "zh": "真正处理，不是滤镜",
    },
    "obP4Body": {
        "en": "Cut-outs are separated from the background by a segmentation model, "
              "the background blur follows real depth, and photos can be upscaled "
              "with detail restored. Nothing here is a colour overlay.",
        "ar": "يُفصل المنتج عن الخلفية بنموذج تقطيع حقيقي، وتمويه الخلفية يتبع العمق "
              "الفِعلي، ويمكن تكبير الصورة مع استعادة التفاصيل. لا شيء هنا مجرد "
              "طبقة لون.",
        "de": "Freisteller trennt ein Segmentierungsmodell vom Hintergrund, die "
              "Hintergrundunschärfe folgt echter Tiefe, und Fotos lassen sich mit "
              "zurückgeholten Details vergrößern. Nichts davon ist ein Farbfilter.",
        "es": "El recorte lo separa un modelo de segmentación, el desenfoque sigue "
              "la profundidad real y las fotos se amplían recuperando detalle. Nada "
              "de esto es una capa de color.",
        "fr": "Le détourage est fait par un modèle de segmentation, le flou suit la "
              "profondeur réelle et les photos s'agrandissent avec le détail "
              "restauré. Rien ici n'est un calque de couleur.",
        "hi": "कट-आउट को असली सेगमेंटेशन मॉडल अलग करता है, बैकग्राउंड ब्लर असली गहराई "
              "का पालन करता है, और फ़ोटो को ब्यौरे के साथ बड़ा किया जा सकता है। "
              "यहाँ कोई रंग परत नहीं है।",
        "id": "Potongan dipisahkan model segmentasi, buram latar mengikuti kedalaman "
              "nyata, dan foto bisa diperbesar dengan detail kembali. Tidak ada yang "
              "hanya lapisan warna.",
        "it": "Il ritaglio è separato da un modello di segmentazione, lo sfocato "
              "segue la profondità reale e le foto si ingrandiscono recuperando "
              "dettaglio. Niente qui è un livello di colore.",
        "ja": "切り抜きはセグメンテーションモデルが背景から分離し、背景ぼかしは実際の奥行きに従い、"
              "写真は細部を取り戻して拡大できます。色をかぶせるだけの処理はしていません。",
        "ko": "오리기는 세그멘테이션 모델이 배경에서 분리하고, 배경 흐림은 실제 깊이를 따르며, "
              "사진은 세부를 되살려 확대됩니다. 색을 덮는 처리만 하는 것이 아닙니다.",
        "pt": "O recorte é separado por um modelo de segmentação, o desfoque segue a "
              "profundidade real e as fotos são ampliadas com detalhe restaurado. "
              "Nada aqui é uma camada de cor.",
        "ru": "Вырезание делает модель сегментации, размытие следует реальной глубине, "
              "а фото увеличиваются с восстановлением деталей. Ничего из этого не "
              "цветная плёнка.",
        "tr": "Kesme işini segmentasyon modeli yapar, arka plan bulanıklığı gerçek "
              "derinliği izler ve fotoğraflar detay geri kazanılarak büyütülür. "
              "Burada hiçbir şey renk katmanı değil.",
        "ur": "کٹ آؤٹ کو اصلی سیگمنٹیشن ماڈل پس منظر سے الگ کرتا ہے، پس منظر کا دھندلاہٹ "
              "اصل گہرائی کی پیروی کرتا ہے، اور تصاویر تفصیل بحال کر کے بڑی کی جا سکتی ہیں۔",
        "fa": "جدا کردن محصول با مدل سگمنتیشن انجام می‌شود، محو پس‌زمینه از عمق واقعی "
              "پیروی می‌کند و عکس‌ها با بازیابی جزئیات بزرگ می‌شوند. هیچ‌کدام لایه رنگ نیست.",
        "zh": "抠图由分割模型完成，背景虚化跟随真实景深，照片可以放大并恢复细节。这里没有一个是叠颜色。",
    },

    # ── Page 5: privacy ──
    "obP5Title": {
        "en": "Your photos never leave your phone",
        "ar": "صورك لا تخرج من هاتفك أبداً",
        "de": "Deine Fotos verlassen das Telefon nie",
        "es": "Tus fotos nunca salen del teléfono",
        "fr": "Vos photos ne quittent jamais le téléphone",
        "hi": "आपकी फ़ोटो फ़ोन से कभी नहीं जातीं",
        "id": "Foto Anda tidak pernah keluar dari ponsel",
        "it": "Le tue foto non lasciano mai il telefono",
        "ja": "写真が端末の外に出ることはありません",
        "ko": "사진은 휴대폰을 떠나지 않습니다",
        "pt": "Suas fotos nunca saem do telefone",
        "ru": "Ваши фото не покидают телефон",
        "tr": "Fotoğrafların telefondan asla çıkmaz",
        "ur": "آپ کی تصاویر کبھی فون سے باہر نہیں جاتیں",
        "fa": "عکس‌های شما هرگز از گوشی خارج نمی‌شوند",
        "zh": "你的照片永远不离开手机",
    },
    "obP5Body": {
        "en": "No account, no upload, no server. We do not collect, store or sell "
              "your images or your data. Everything stays on this device, and you "
              "can delete it all by clearing the app.",
        "ar": "لا حساب، لا رفع، لا سيرفر. نحن لا نجمع صورك ولا بياناتك ولا نخزّنها "
              "ولا نبيعها. كل شيء يبقى على هذا الجهاز، ويمكنك حذفه كله بمحو بيانات "
              "التطبيق.",
        "de": "Kein Konto, kein Upload, kein Server. Wir sammeln, speichern oder "
              "verkaufen weder deine Bilder noch deine Daten. Alles bleibt auf "
              "diesem Gerät und lässt sich mit dem Löschen der App entfernen.",
        "es": "Sin cuenta, sin subida, sin servidor. No recopilamos, guardamos ni "
              "vendemos tus imágenes ni tus datos. Todo se queda en este dispositivo "
              "y puedes borrarlo limpiando la app.",
        "fr": "Pas de compte, pas d'envoi, pas de serveur. Nous ne collectons, ne "
              "stockons ni ne vendons vos images ou vos données. Tout reste sur cet "
              "appareil et se supprime en effaçant l'app.",
        "hi": "न खाता, न अपलोड, न सर्वर। हम आपकी तस्वीरें या डेटा न इकट्ठा करते हैं, "
              "न संग्रहीत करते हैं, न बेचते हैं। सब कुछ इसी डिवाइस पर रहता है और ऐप "
              "का डेटा मिटाकर हटाया जा सकता है।",
        "id": "Tanpa akun, tanpa unggah, tanpa server. Kami tidak mengumpulkan, "
              "menyimpan, atau menjual gambar atau data Anda. Semua tetap di perangkat "
              "ini dan bisa dihapus dengan menghapus data aplikasi.",
        "it": "Niente account, niente upload, niente server. Non raccogliamo, "
              "conserviamo né vendiamo le tue immagini o i tuoi dati. Tutto resta "
              "su questo dispositivo e si cancella azzerando i dati dell'app.",
        "ja": "アカウントなし、アップロードなし、サーバーなし。画像やデータを集めたり、保存したり、"
              "売ったりしません。すべてこの端末の中に残り、アプリのデータを消せば削除できます。",
        "ko": "계정도, 업로드도, 서버도 없습니다. 이미지와 데이터를 수집·저장·판매하지 않습니다. "
              "모든 것은 이 기기에 남으며 앱 데이터를 지우면 삭제됩니다.",
        "pt": "Sem conta, sem envio, sem servidor. Não recolhemos, guardamos nem "
              "vendemos suas imagens ou seus dados. Tudo fica neste dispositivo e "
              "pode ser apagado limpando os dados do app.",
        "ru": "Без аккаунта, без загрузки, без сервера. Мы не собираем, не храним и "
              "не продаём ваши изображения и данные. Всё остаётся на этом устройстве "
              "и удаляется очисткой данных приложения.",
        "tr": "Hesap yok, yükleme yok, sunucu yok. Görsellerini veya verilerini "
              "toplamıyor, saklamıyor, satmıyoruz. Her şey bu cihazda kalır ve "
              "uygulama verisini temizleyince silinir.",
        "ur": "نہ اکاؤنٹ، نہ اپ لوڈ، نہ سرور۔ ہم آپ کی تصاویر یا ڈیٹا جمع، محفوظ یا فروخت "
              "نہیں کرتے۔ سب کچھ اسی ڈیوائس پر رہتا ہے اور ایپ کا ڈیٹا مٹا کر حذف ہو جاتا ہے۔",
        "fa": "بدون حساب، بدون آپلود، بدون سرور. تصاویر یا داده‌های شما را جمع، نگه‌داری "
              "یا فروش نمی‌کنیم. همه‌چیز روی همین دستگاه می‌ماند و با پاک کردن داده‌های "
              "برنامه حذف می‌شود.",
        "zh": "不需要账号，不上传，没有服务器。我们不收集、不存储、不售卖你的图片或数据。一切都在本机，清除应用数据即可全部删除。",
    },

    # ── Privacy pledge bullets (the dedicated privacy page) ──
    "obPrivB1": {
        "en": "No image ever leaves this device",
        "ar": "لا صورة تخرج من هذا الجهاز",
        "de": "Kein Bild verlässt dieses Gerät",
        "es": "Ninguna imagen sale de este dispositivo",
        "fr": "Aucune image ne quitte cet appareil",
        "hi": "कोई तस्वीर इस डिवाइस से बाहर नहीं जाती",
        "id": "Tidak ada gambar yang keluar dari perangkat ini",
        "it": "Nessuna immagine lascia questo dispositivo",
        "ja": "画像がこの端末の外に出ることはありません",
        "ko": "어떤 이미지도 이 기기를 떠나지 않습니다",
        "pt": "Nenhuma imagem sai deste dispositivo",
        "ru": "Ни одно изображение не покидает это устройство",
        "tr": "Hiçbir görsel bu cihazdan çıkmaz",
        "ur": "کوئی تصویر اس ڈیوائس سے باہر نہیں جاتی",
        "fa": "هیچ تصویری از این دستگاه خارج نمی‌شود",
        "zh": "任何图片都不会离开这台设备",
    },
    "obPrivB2": {
        "en": "No account and no sign-in required",
        "ar": "لا حساب ولا تسجيل دخول مطلوب",
        "de": "Kein Konto und keine Anmeldung nötig",
        "es": "Sin cuenta y sin inicio de sesión",
        "fr": "Aucun compte, aucune connexion requise",
        "hi": "कोई खाता और कोई साइन-इन ज़रूरी नहीं",
        "id": "Tanpa akun dan tanpa masuk",
        "it": "Nessun account e nessun accesso richiesto",
        "ja": "アカウントもログインも不要",
        "ko": "계정도 로그인도 필요 없습니다",
        "pt": "Sem conta e sem início de sessão",
        "ru": "Без аккаунта и без входа",
        "tr": "Hesap ve giriş gerekmez",
        "ur": "نہ اکاؤنٹ اور نہ سائن اِن ضروری",
        "fa": "بدون حساب و بدون ورود",
        "zh": "无需账号，无需登录",
    },
    "obPrivB3": {
        "en": "We do not sell or share your data",
        "ar": "لا نبيع بياناتك ولا نشاركها",
        "de": "Wir verkaufen oder teilen deine Daten nicht",
        "es": "No vendemos ni compartimos tus datos",
        "fr": "Nous ne vendons ni ne partageons vos données",
        "hi": "हम आपका डेटा न बेचते हैं न साझा करते हैं",
        "id": "Kami tidak menjual atau membagikan data Anda",
        "it": "Non vendiamo né condividiamo i tuoi dati",
        "ja": "データを販売・共有しません",
        "ko": "데이터를 판매하거나 공유하지 않습니다",
        "pt": "Não vendemos nem partilhamos os seus dados",
        "ru": "Мы не продаём и не передаём ваши данные",
        "tr": "Verilerini satmıyor veya paylaşmıyoruz",
        "ur": "ہم آپ کا ڈیٹا نہ بیچتے ہیں نہ شیئر کرتے ہیں",
        "fa": "داده‌های شما را نمی‌فروشیم و به اشتراک نمی‌گذاریم",
        "zh": "我们不出售、不共享你的数据",
    },
    "obPrivB4": {
        "en": "You can delete everything at any time",
        "ar": "يمكنك حذف كل شيء في أي وقت",
        "de": "Du kannst alles jederzeit löschen",
        "es": "Puedes borrarlo todo cuando quieras",
        "fr": "Vous pouvez tout supprimer à tout moment",
        "hi": "आप कभी भी सब कुछ हटा सकते हैं",
        "id": "Anda bisa menghapus semuanya kapan saja",
        "it": "Puoi cancellare tutto in qualsiasi momento",
        "ja": "いつでもすべて削除できます",
        "ko": "언제든 모두 삭제할 수 있습니다",
        "pt": "Pode apagar tudo a qualquer momento",
        "ru": "Вы можете удалить всё в любой момент",
        "tr": "Her şeyi istediğin zaman silebilirsin",
        "ur": "آپ کسی بھی وقت سب کچھ حذف کر سکتے ہیں",
        "fa": "هر زمان می‌توانید همه چیز را حذف کنید",
        "zh": "你可以随时删除所有内容",
    },
    "obPrivReadFull": {
        "en": "Read the full privacy policy",
        "ar": "اقرأ سياسة الخصوصية كاملة",
        "de": "Vollständige Datenschutzerklärung lesen",
        "es": "Leer la política de privacidad completa",
        "fr": "Lire la politique de confidentialité complète",
        "hi": "पूरी गोपनीयता नीति पढ़ें",
        "id": "Baca kebijakan privasi lengkap",
        "it": "Leggi l'informativa completa",
        "ja": "プライバシーポリシー全文を読む",
        "ko": "개인정보 처리방침 전문 보기",
        "pt": "Ler a política de privacidade completa",
        "ru": "Читать полную политику конфиденциальности",
        "tr": "Gizlilik politikasının tamamını oku",
        "ur": "مکمل پرائیویسی پالیسی پڑھیں",
        "fa": "سیاست حریم خصوصی کامل را بخوانید",
        "zh": "阅读完整隐私政策",
    },
}

LOCALES = ["en", "ar", "de", "es", "fr", "hi", "id", "it", "ja", "ko", "pt",
           "ru", "tr", "ur", "fa", "zh"]


def escape(text: str) -> str:
    """JSON string body, no surrounding quotes."""
    return (text.replace("\\", "\\\\").replace('"', '\\"')
                .replace("\n", "\\n"))


def add_to_file(locale: str) -> None:
    path = os.path.join(BASE, "app_%s.arb" % locale)
    if not os.path.exists(path):
        print("  skip missing", locale)
        return
    with io.open(path, encoding="utf-8") as f:
        raw = f.read()

    present = [k for k in STRINGS if '"%s"' % k in raw]
    if len(present) == len(STRINGS):
        print("  %s: all present" % locale)
        return

    # Build the block. Each key gets the locale's string.
    lines = []
    for key, by_locale in STRINGS.items():
        if '"%s"' % key in raw:
            continue
        text = by_locale.get(locale) or by_locale["en"]
        lines.append('  "%s": "%s"' % (key, escape(text)))

    body = ",\n".join(lines)
    if not body:
        print("  %s: nothing to add" % locale)
        return

    # Insert before the final closing brace. The file's last non-space char is
    # `}`; the char before it is either `}` (a metadata object) or a value.
    idx = raw.rstrip().rfind("}")
    before = raw[:idx].rstrip()
    after = raw[idx:]

    # Decide the separator: if the preceding construct is an object that itself
    # ends in `}`, a comma is required; if it already ends with a comma, do not
    # double it.
    if before.endswith(","):
        new = before + "\n" + body + "\n" + after
    elif before.endswith("{"):
        # empty object body
        new = before + "\n" + body + "\n" + after
    else:
        new = before + ",\n" + body + "\n" + after

    with io.open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(new)
    print("  %s: added %d" % (locale, len(lines)))


def main() -> None:
    import json
    print("adding onboarding strings")
    for loc in LOCALES:
        add_to_file(loc)
    print("\nverifying every file parses")
    bad = 0
    for loc in LOCALES:
        path = os.path.join(BASE, "app_%s.arb" % loc)
        if not os.path.exists(path):
            continue
        try:
            with io.open(path, encoding="utf-8") as f:
                data = json.load(f)
            missing = [k for k in STRINGS if k not in data]
            if missing:
                print("  %s: MISSING %s" % (loc, missing))
                bad += 1
            else:
                print("  %s: ok (%d keys)" % (loc, len(data)))
        except Exception as e:
            print("  %s: PARSE FAIL %s" % (loc, e))
            bad += 1
    if bad:
        raise SystemExit("%d file(s) bad" % bad)


main()
