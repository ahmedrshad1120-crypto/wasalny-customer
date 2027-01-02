# إعداد إشعارات وصلني الخلفية (FCM)

## حالة التنفيذ
- تم إنشاء جدول `public.push_devices` لحفظ رموز أجهزة FCM مع RLS بحيث يدير كل مستخدم أجهزته فقط.
- تم إنشاء Edge Function باسم `send-wasalny-push`.
- تم إعداد PostgreSQL triggers لإرسال أحداث إنشاء الرحلة وقبولها وتأكيد الدفع حتى لو كان التطبيق مغلقًا.
- تم إنشاء قنوات Android منفصلة وثلاث نغمات WAV محلية أثناء بناء APK.
- يتطلب الإرسال الفعلي إضافة إعداد Firebase وبيانات اعتماد FCM الموضحة أدناه.

## 1) تطبيق Android داخل Firebase
أنشئ مشروع Firebase ثم أضف تطبيق Android باستخدام معرّف الحزمة:
`com.wasalny.wasalny_customer`

نزّل ملف `google-services.json` وضع محتواه كاملًا في GitHub:
Repository → Settings → Secrets and variables → Actions → New repository secret

اسم السر:
`FIREBASE_GOOGLE_SERVICES_JSON`

يجب أن تكون قيمة السر هي محتوى ملف JSON نفسه، وليس مسار الملف.

## 2) بيانات إرسال FCM إلى Supabase
من Firebase Console → Project settings → Service accounts:
- أنشئ مفتاح Service Account بصيغة JSON واحفظه في مكان آمن.
- تأكد من تفعيل Firebase Cloud Messaging API.
- امنح حساب الخدمة دور Firebase Cloud Messaging API Admin (`roles/firebasecloudmessaging.admin`).

في Supabase Dashboard → Project Settings → Edge Functions → Secrets أضف:
- Name: `FCM_SERVICE_ACCOUNT_JSON`
- Value: محتوى ملف Service Account JSON كاملًا.

لا تضع ملف Service Account في GitHub أو داخل تطبيق Android أو في المحادثة. مكانه الوحيد هو أسرار Supabase.

## 3) البناء
بعد إضافة GitHub secret `FIREBASE_GOOGLE_SERVICES_JSON`، أعد تشغيل GitHub Actions workflow:
`Build Wasalny Android APK`

سيضيف البناء Firebase Gradle plugin وملف الإعداد تلقائيًا، ثم يفعّل تسجيل FCM للأجهزة.

## 4) الأحداث
- إنشاء رحلة جديدة: إشعار السائقين المعتمدين الذين أرسلوا موقع حضور حديثًا.
- قبول الرحلة: إشعار العميل.
- تسجيل الدفع بحالة `paid`: إشعار العميل والسائق.

يجب السماح بإشعارات Android من إعدادات الهاتف. القنوات الصوتية الثلاث تُنشأ عند أول تشغيل للتطبيق، وقد يحتاج حذف القناة القديمة من إعدادات Android وإعادة فتح التطبيق عند اختبار تغيير صوتها.
