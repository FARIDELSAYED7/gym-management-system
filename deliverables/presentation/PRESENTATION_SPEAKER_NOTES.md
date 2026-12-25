# Speaker Notes

## Slide 01
Farid Elsayed Ahmed Gharib

الفكرة هنا إن المشروع system بيدير الجيم من platform واحدة لتلات roles. يعني الـMember والـTrainer والـAdmin كل واحد له تجربته. خلينا نبدأ بالمشكلة.

سؤال: هو ده website بس؟

إجابة: لا، ده role-based system فيه workflows و business rules.

## Slide 02
Farid Elsayed Ahmed Gharib

المشكلة إن الاشتراكات والمدفوعات والمواعيد ممكن تبقى منفصلة. مثلاً عضو دفع والاشتراك لسه متحدثش. ودي مشاكل بنصمم لحلها، مش نتائج بحث مقاس. طب هنحلها إزاي؟

سؤال: أهم challenge إيه؟

إجابة: الـconsistency بين الدفع والاشتراك والحجز.

## Slide 03
Farid Elsayed Ahmed Gharib

الحل platform واحدة بتلات experiences. الـMember يتابع ويحجز، والـTrainer يدير availability، والـAdmin يأكد الدفع. خلينا نشوف رحلة كل واحد.

سؤال: ليه فصلتوا الـroles؟

إجابة: عشان كل user ياخد الصلاحيات اللي تخص مسؤوليته بس.

## Slide 04
Farid Elsayed Ahmed Gharib

دي journeys توضيحية. مثلاً العضو يشوف session ويطلب booking، والمدرب يشوف المتسند له. ومن هنا بنجمع الـcapabilities.

سؤال: الـjourneys اتعملها test؟

إجابة: مش بنقول كده؛ الـprototype connections مش متحققين بالكامل.

## Slide 05
Farid Elsayed Ahmed Gharib

بنقسم الوظائف لـMembership و Training و Administration و Governance. الشاشة دي concept مش implementation. وبعدها نشوف هننظم ده تقنياً إزاي.

سؤال: إيه المقصود بـGovernance؟

إجابة: صلاحيات وقواعد وحماية records.

## Slide 06
Farid Elsayed Ahmed Gharib

دي proposed architecture. الـView تعرض، والـViewModel يدير الـstate، والـRepository يكلم Supabase، والـbackend يفرض الصلاحيات. مثلاً الحجز يعدي بالطبقات دي. ومن هنا ندخل على الداتا.

سؤال: ليه Repository Pattern؟

إجابة: بيفصل data access عن UI وبيسهل الاختبار.

## Slide 07
Farid Elsayed Ahmed Gharib

الموديل ده conceptual. عندنا 9 core tables في الـSRS، لكن الرسمة مش الـschema الفعلية. مثلاً الدفع مرتبط باشتراك، والتاريخ لازم يفضل محفوظ. دلوقتي عبد الرحمن هيشرح القواعد.

سؤال: يعني إيه referential integrity؟

إجابة: إن أي reference يشاور على record موجود وصحيح.

## Slide 08
Abdelrhman Mahmoud Mohamed Selim

المهم هنا إن الاشتراك ميبقاش Active غير بعد Admin يأكد Paid. والحجز بيتشيك على المواعيد والتعارض. شرط العضوية وسلوك Failed لسه proposals. طب لو اتنين حجزوا مع بعض؟

سؤال: ينفع يبقى عندي اشتراكين Pending؟

إجابة: لا، واحد بس Active أو Pending.

## Slide 09
Abdelrhman Mahmoud Mohamed Selim

لو A و B شافوا نفس الـslot فاضي، ممكن الاتنين يحجزوا. الاقتراح backend recheck مع transaction و constraint. وده يودينا للـsecurity.

سؤال: هل transaction لوحدها كفاية؟

إجابة: مش دايماً؛ محتاجين locking أو constraint أو isolation level مناسب.

## Slide 10
Abdelrhman Mahmoud Mohamed Selim

الـAuthentication بيعرف أنت مين، والـAuthorization بيحدد تقدر تعمل إيه. مثلاً إخفاء زرار التأكيد مش كفاية؛ لازم الـbackend يرفض. بعدها نشوف التصميم.

سؤال: دور RLS إيه؟

إجابة: يقيد الـrows على مستوى الـdatabase حسب الـpolicies.

## Slide 11
Abdelrhman Mahmoud Mohamed Selim

بنستخدم نفس الألوان والخط والـcomponents للتلات roles. الـinventory فيه 94 mobile screens، والشاشات هنا illustrative. وورا الـUI فيه engineering artifacts.

سؤال: دي screenshots من Figma؟

إجابة: لا، دي concepts بنفس design direction.

## Slide 12
Abdelrhman Mahmoud Mohamed Selim

عندنا 38 functional requirements و 12 business rules و 8 use cases. بنربط الـrequirement بالتصميم وبعدين test. الاختبارات مخططة ومش بندعي إنها خلصت. ونختم بالصورة الكاملة.

سؤال: يعني إيه traceability؟

إجابة: نقدر نتتبع كل requirement لحد design و test case.

## Slide 13
Abdelrhman Mahmoud Mohamed Selim

باختصار، system واحد بيربط membership و training و payments و operations بقواعد وصلاحيات واضحة. شكراً، ومستنيين أسئلتكم.

سؤال: إيه الخطوة الجاية؟

إجابة: نأكد القرارات المفتوحة، وبعدين نتحقق من التنفيذ بالاختبارات.
