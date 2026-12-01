# تجهيز بيئة بناء تطبيق الزهراء

أضيف سكربت `tools/setup_and_build.sh` لتثبيت Android SDK Command Line Tools وAndroid API 35 وBuild Tools 35.0.0 وGradle 8.9 ثم فحص المشروع وبناء APK تجريبي في أمر واحد على نظام Linux متصل بالإنترنت.

التشغيل على جهاز Linux به Java 17 وNode.js وPython 3 وcurl وunzip:

```bash
bash tools/setup_and_build.sh
```

الملف الناتج بعد نجاح البناء: `app/build/outputs/apk/debug/app-debug.apk`.

**الوضع الفعلي هنا:** لم تُثبَّت الأدوات ولم يُبنَ APK لأن بيئة التنفيذ لا تستطيع الوصول إلى خوادم Google أو Gradle (فشل DNS). هذا السكربت لم يُختبر تنزيله وبناؤه فعليًا. يوجد كذلك workflow لـGitHub Actions في `.github/workflows/build-apk.yml`.

**تنبيه:** البناء وحده لا يثبت أن ربط Supabase وتسجيل الأطفال والعمليات المالية تعمل؛ يلزم اختبارها قبل التشغيل الفعلي.
