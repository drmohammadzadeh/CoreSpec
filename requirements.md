# مشخصات نیازمندی‌های EARS ماژول مدیریت تسهیلات (`TAS01A1`)

این سند بر اساس متدولوژی **CoreSpec** () و تحلیل مهندسی معکوس برنامه میراثی کوبول [tas01a1.cob](tas01a1.cob) تدوین شده است. تمامی نیازمندی‌ها بر پایه اصل **«تک‌محرک، تک‌پاسخ و تک‌شرط»** به صورت **۴۲ نیازمندی اتمیک** در قالب **الگوهای شش‌گانه مقید EARS**، با رعایت **قاعده زوج‌سازی اجباری رویداد و خطا (`WHEN–IF`)**، **قیود کمی کارایی** و **برچسب‌گذاری سه‌گانه اطمینان** استخراج و گروه‌بندی شده‌اند.

## راهنمای الگوها و برچسب‌های CoreSpec

- **الگوهای شش‌گانه EARS**: `Ubiquitous` (همه‌جاحاضر: باید همواره) | `WHEN` (رویدادمحور: هنگامی که) | `WHILE` (حالت‌محور: در حالی که) | `IF...THEN` (رفتار ناخواسته: اگر...آنگاه) | `WHERE` (ویژگی اختیاری: جایی که) | `Complex` (ترکیبی + قیود کمی کارایی).
- **برچسب‌های اطمینان**: `[CONFIRMED]` منطبق بر کد و قواعد شناختهشده بانکی | `[INFERRED]` قاعده تجاری پنهان کشف‌شده از کد (نیازمند تأیید تحلیلگر کسب‌وکار) | `[GAP]` شکاف معماری/ایمنی در کد قدیمی (نیازمند تصویب معمار سیستم در بازمهندسی).

---

## گروه ۱: چرخه حیات پرونده و نگهبان‌های وضعیت (Lifecycle & State Guards)

| شناسه و وضعیت | الگوی EARS | نیازمندی به زبان فارسی (کوتاه و اتمیک) | مشخصات معادل انگلیسی استاندارد EARS |
| :--- | :--- | :--- | :--- |
| `REQ-TAS-001` `[CONFIRMED]` | `WHILE` | در حالی که برای پرونده سند حسابداری صادر شده باشد (`tl02f55 != 0` یا `FlgSnd = 1`)، سرویس تسهیلات باید ویرایش و حذف پرونده را رد کند. | WHILE the loan file accounting voucher status is issued (`tl02f55 != 0` or `FlgSnd = 1`), the Loan Service SHALL reject any update or delete request. |
| `REQ-TAS-002` `[INFERRED]` | `WHILE` | در حالی که کد وضعیت پرونده نشان‌دهنده قرارداد امهالی باشد (`181818`، `191919` یا `999999`)، سرویس تسهیلات باید ویرایش و حذف پرونده را رد کند. | WHILE the loan restructuring marker (`tl02f83`) is `181818`, `191919`, or `999999`, the Loan Service SHALL reject any modification or deletion request. |
| `REQ-TAS-003` `[CONFIRMED]` | `WHILE` | در حالی که اسناد پرونده تأیید نهایی شده باشند (`tl02f79 = 'T'`)، سرویس تسهیلات باید درخواست اصلاح پرونده را رد کند. | WHILE the loan document verification flag is approved (`tl02f79 = 'T'`), the Loan Service SHALL reject modification requests. |
| `REQ-TAS-004` `[INFERRED]` | `WHILE` | در حالی که پرونده از نوع تقسیط بدهی (`tl02f81 = 9`) یا مهاجرتی خاص (`tl02f85 = 'M'`) باشد، سرویس باید پردازش عملیاتی شعبه روی آن را متوقف کند. | WHILE the loan file is flagged as debt-rescheduled (`tl02f81 = 9`) or special-migrated (`tl02f85 = 'M'`), the Loan Service SHALL block branch-level operational edits. |
| `REQ-TAS-005` `[CONFIRMED]` | `WHEN` | هنگامی که درخواست معتبر ایجاد پرونده دریافت شود، سرویس تسهیلات باید رکورد قرارداد را در مخزن قراردادها (`etebar`) ثبت کند. | WHEN a valid loan creation request is received, the Loan Service SHALL persist the contract record in the loan repository (`etebar`). |
| `REQ-TAS-006` `[CONFIRMED]` | `IF...THEN` | اگر کلید قرارداد هنگام ایجاد از پیش در مخزن `etebar` موجود باشد، آنگاه سرویس باید ثبت را لغو کرده و خطای تکرار قرارداد بازگرداند. | IF the contract key already exists in `etebar` during creation, THEN the Loan Service SHALL abort persistence and return a duplicate-contract error. |

---

## گروه ۲: اصلاح، حذف یکپارچه و یکپارچگی تراکنش (Update, Deletion & Atomicity)

| شناسه و وضعیت | الگوی EARS | نیازمندی به زبان فارسی (کوتاه و اتمیک) | مشخصات معادل انگلیسی استاندارد EARS |
| :--- | :--- | :--- | :--- |
| `REQ-TAS-007` `[CONFIRMED]` | `WHEN` | هنگامی که درخواست مجاز اصلاح پرونده تأیید شود، سرویس باید اطلاعات قرارداد (`etebar`) و اقساط وابسته (`aghsat`) را به‌روزرسانی کند. | WHEN an authorized loan modification request is confirmed, the Loan Service SHALL update the contract (`etebar`) and its associated installments (`aghsat`). |
| `REQ-TAS-008` `[CONFIRMED]` | `WHEN` | هنگامی که درخواست مجاز حذف پرونده فاقد قسط فعال (`tl02f23 = 0`) تأیید شود، سرویس باید رکورد قرارداد و اقساط غیرمساوی مرتبط را حذف کند. | WHEN an authorized deletion request for a loan without active schedules (`tl02f23 = 0`) is confirmed, the Loan Service SHALL delete the contract and related stage records. |
| `REQ-TAS-009` `[CONFIRMED]` | `IF...THEN` | اگر هنگام حذف پرونده، جدول اقساط برای قرارداد ثبت شده باشد (`tl02f23 != 0`)، آنگاه سرویس باید پیش از حذف قرارداد، حذف کامل اقساط را اجرا کند. | IF installment records exist (`tl02f23 != 0`) upon a loan deletion request, THEN the Loan Service SHALL require and execute full installment deletion prior to contract removal. |
| `REQ-TAS-010` `[GAP]` | `IF...THEN` | اگر در ثبت، اصلاح یا حذف چندمخزنی (`etebar`، `aghsat`، وثایق و سهمیه مرکز) خطایی رخ دهد، آنگاه سرویس باید کل تراکنش را اتمیک بازگردانی (Rollback) کند. | IF any persistence step fails across contract, installment, collateral, or quota repositories, THEN the Loan Service SHALL atomically roll back the entire transaction. |
| `REQ-TAS-011` `[GAP]` | `IF...THEN` | اگر درخواستی با کلید یکتای تکراری (`Idempotency-Key`) ارسال شود، آنگاه سرویس باید بدون اجرای مجدد، نتیجه قبلی را بازگرداند. | IF a loan operation request is received with a previously processed `Idempotency-Key`, THEN the Loan Service SHALL return the cached result without re-execution. |
| `REQ-TAS-012` `[CONFIRMED]` | `IF...THEN` | اگر پرونده مورد درخواست برای اصلاح یا حذف در مخزن یافت نشود (`Tstatus = '01'`)، آنگاه سرویس باید عملیات را متوقف و کد خطای عدم وجود بازگرداند. | IF the target contract key is not found during update or delete, THEN the Loan Service SHALL abort the operation and return a not-found error. |

---

## گروه ۳: اعتبارسنجی مشتری، حساب و شماره درخواست (Customer, Account & Request ID)

| شناسه و وضعیت | الگوی EARS | نیازمندی به زبان فارسی (کوتاه و اتمیک) | مشخصات معادل انگلیسی استاندارد EARS |
| :--- | :--- | :--- | :--- |
| `REQ-TAS-013` `[CONFIRMED]` | `WHEN` | هنگامی که شماره حساب مشتری وارد شود، سرویس باید اطلاعات هویتی و کد ملی مشتری را از سرویس مشتریان (`CUSTOMER`) بازیابی کند. | WHEN a customer account number is provided, the Loan Service SHALL retrieve and validate identity and national ID from the Customer Service (`CUSTOMER`). |
| `REQ-TAS-014` `[CONFIRMED]` | `IF...THEN` | اگر کد ملی یا وضعیت هویتی حساب مشتری نامعتبر باشد (`CUS-sw` در `{5,6,7,8}`)، آنگاه سرویس باید عملیات را رد و خطای نقص هویت صادر کند. | IF the customer identity status is invalid or missing (`CUS-sw` in `{5,6,7,8}`), THEN the Loan Service SHALL reject the request with an identity validation error. |
| `REQ-TAS-015` `[CONFIRMED]` | `WHEN` | هنگامی که قرارداد جدید بدون شماره درخواست قبلی ثبت شود، سرویس باید شماره درخواست یکتا از `ShmDrkhast` تخصیص داده و آن را مصرف‌شده علامت بزند. | WHEN a new loan contract without a prior request number is created, the Loan Service SHALL allocate the next unique request ID from `ShmDrkhast` and mark it used. |
| `REQ-TAS-016` `[CONFIRMED]` | `IF...THEN` | اگر شناسه پیگیری درخواست نامعتبر باشد (رد توسط ماژول `DARKHASTM`)، آنگاه سرویس باید ثبت پرونده را رد کند. | IF the external loan tracking request ID fails `DARKHASTM` validation, THEN the Loan Service SHALL reject contract registration. |
| `REQ-TAS-017` `[CONFIRMED]` | `WHILE` | در حالی که حساب تسهیلاتی در فایل `master` دارای مانده بدهی غیرصفر باشد، سرویس باید وضعیت پرونده را «سند صادرشده» (`tl02f55 = 2`) منظور کند. | WHILE the loan account balance in `master` is non-zero, the Loan Service SHALL enforce the loan status as voucher-issued (`tl02f55 = 2`). |

---

## گروه ۴: محاسبه اقساط، تقویم و سرشکن گردکردن (Installment Calculation & Rounding)

| شناسه و وضعیت | الگوی EARS | نیازمندی به زبان فارسی (کوتاه و اتمیک) | مشخصات معادل انگلیسی استاندارد EARS |
| :--- | :--- | :--- | :--- |
| `REQ-TAS-018` `[CONFIRMED]` | `WHEN` | هنگامی که تسهیلات اقساطی دارای مبلغ مصوب و تعداد اقساط معتبر باشد، سرویس باید جدول زمان‌بندی اقساط را محاسبه (`TAS01B1`) و ذخیره کند. | WHEN an installment-based loan has valid principal and installment count, the Loan Service SHALL compute (`TAS01B1`) and persist the amortization schedule. |
| `REQ-TAS-019` `[CONFIRMED]` | `IF...THEN` | اگر در تسهیلات اقساطی مبلغ مصوب یا تعداد اقساط صفر باشد، آنگاه سرویس باید محاسبه اقساط را متوقف و خطای ورودی صادر کند. | IF approved principal or installment count is zero for an installment loan, THEN the Loan Service SHALL abort schedule calculation and return a validation error. |
| `REQ-TAS-020` `[CONFIRMED]` | `WHERE` | جایی که بازپرداخت به صورت اقساط غیرمساوی یا مرحله‌ای انتخاب شود، سرویس باید مراحل بازپرداخت (حداکثر ۱۲ ردیف/مرحله) را دریافت و ثبت کند. | WHERE staged or unequal installment repayment is selected, the Loan Service SHALL capture and store up to 12 repayment stages in the schedule repository. |
| `REQ-TAS-021` `[CONFIRMED]` | `IF...THEN` | اگر مجموع اصل یا سود اقساط با کل مانده اصل یا سود مغایرت ریالی ناشی از گردکردن داشته باشد، آنگاه سرویس باید مابه‌التفاوت را در قسط آخر سرشکن و در صورت عدم توازن، ثبت را رد کند. | IF the sum of installment principals or profits differs from total principal or profit due to Rial rounding, THEN the Loan Service SHALL reconcile the residual in the final installment and reject unbalanced schedules. |
| `REQ-TAS-022` `[CONFIRMED]` | `WHEN` | هنگامی که تاریخ سررسید اقساط محاسبه می‌شود، سرویس باید تقویم شمسی و کبیسه بودن سال را (`FDKABISE` / `MKNEWDATE`) اعمال کند. | WHEN installment maturity dates are generated, the Loan Service SHALL apply Jalali calendar month lengths and leap-year rules (`FDKABISE` / `MKNEWDATE`). |
| `REQ-TAS-023` `[CONFIRMED]` | `IF...THEN` | اگر فاصله زمانی دوره اقساط بیش از ۱۲ ماه باشد (`t1a164-3 > 12`)، آنگاه سرویس باید شرایط اقساط را رد کند. | IF the installment period interval exceeds 12 months (`t1a164-3 > 12`), THEN the Loan Service SHALL reject the installment configuration. |

---

## گروه ۵: قواعد اختصاصی عقود اسلامی (Islamic Banking Contract Rules)

| شناسه و وضعیت | الگوی EARS | نیازمندی به زبان فارسی (کوتاه و اتمیک) | مشخصات معادل انگلیسی استاندارد EARS |
| :--- | :--- | :--- | :--- |
| `REQ-TAS-024` `[CONFIRMED]` | `WHERE` | جایی که عقد قرض‌الحسنه (`011` یا `012`) انتخاب شود، سرویس باید نرخ را به عنوان کارمزد ثبت کرده و سقف مبلغ و مدت طرح (حداکثر ۳۶ ماه در طرح‌های ماهانه) را اعمال کند. | WHERE Qard-al-Hasan (`011`, `012`) is selected, the Loan Service SHALL treat the rate as fee-only and enforce scheme-specific amount and 36-month duration caps. |
| `REQ-TAS-025` `[CONFIRMED]` | `WHERE` | جایی که عقد مشارکت مدنی (`021` تا `024`) انتخاب شود، سرویس باید درصد و مبلغ سهم بانک و شریک را محاسبه کند به طوری که جمع آن‌ها از کل سرمایه بیشتر نشود. | WHERE Civil Partnership (`021`–`024`) is selected, the Loan Service SHALL compute bank and partner share ratios and amounts without exceeding total approved capital. |
| `REQ-TAS-026` `[CONFIRMED]` | `WHERE` | جایی که عقد مضاربه (`050`) انتخاب شود، سرویس باید نسبت‌های تقسیم سود مضاربه و دوره سررسید غیرتقسیطی را دریافت و اعتبارسنجی کند. | WHERE Mudarabah (`050`) is selected, the Loan Service SHALL capture and validate profit-sharing ratios and maturity duration rules. |
| `REQ-TAS-027` `[CONFIRMED]` | `WHERE` | جایی که عقد اجاره به شرط تملیک (`071` تا `074`) انتخاب شود، سرویس باید نوع اموال (منقول/غیرمنقول در `tl02f46`) و مبلغ پیش‌دریافت را ثبت کند. | WHERE Lease-to-Own / Ijarah (`071`–`074`) is selected, the Loan Service SHALL record asset movability type (`tl02f46`) and advance payment deduction. |
| `REQ-TAS-028` `[INFERRED]` | `WHERE` | جایی که در عقد اجاره به شرط تملیک (`071`) شماره کارت سوخت خودرو ثبت شود، سرویس باید مشخصات استعلام سوخت را بازیابی و نرخ سود را ۱۲٪ تثبیت کند. | WHERE fuel-card vehicle financing is active under contract `071`, the Loan Service SHALL load vehicle inquiry data and fix the contract profit rate at 12%. |
| `REQ-TAS-029` `[CONFIRMED]` | `WHERE` | جایی که عقد مرابحه (`095`) یا اعتبار گردان (`041`) انتخاب شود، سرویس باید ردیف مصوبه (`CHEKKAR`/`CHEKHZN`)، کف نرخ (`nerkhmbl`) و حساب گردان (`Gardan`) را کنترل کند. | WHERE Murabaha (`095`) or Revolving Credit (`041`) is selected, the Loan Service SHALL validate approval resolution codes, minimum rate floors, and revolving account links. |

---

## گروه ۶: تسهیلات تبصره‌ای و تعهدات دولت (Subsidized Loans & Government Share)

| شناسه و وضعیت | الگوی EARS | نیازمندی به زبان فارسی (کوتاه و اتمیک) | مشخصات معادل انگلیسی استاندارد EARS |
| :--- | :--- | :--- | :--- |
| `REQ-TAS-030` `[CONFIRMED]` | `WHERE` | جایی که تسهیلات از نوع تبصره‌ای باشد، سرویس باید کد تبصره و دستگاه معرفی‌کننده را در جداول مرجع `tabser` و `moarf` اعتبارسنجی کند. | WHERE a budget-subsidized loan is selected, the Loan Service SHALL validate the statutory clause code (`tabser`) and introducing authority (`moarf`). |
| `REQ-TAS-031` `[CONFIRMED]` | `WHERE` | جایی که پرونده دارای تعهد دولت باشد، سرویس باید درصد سهم سود دولت (`100 * نرخ دولت / نرخ کل`)، مدت و مبلغ اصل/سود تعهد دولت را محاسبه و ثبت کند. | WHERE government subsidy applies, the Loan Service SHALL calculate government profit share percentage (`100 * govRate / totalRate`), commitment duration, and subsidy amounts. |
| `REQ-TAS-032` `[CONFIRMED]` | `IF...THEN` | اگر نرخ سود سهم دولت بیش از نرخ کل قرارداد یا مبلغ تعهد دولت بیش از خالص تسهیلات باشد، آنگاه سرویس باید ورودی تعهد دولت را رد کند. | IF the government profit rate exceeds the contract rate or government principal exceeds net loan amount, THEN the Loan Service SHALL reject the subsidy parameters. |
| `REQ-TAS-033` `[CONFIRMED]` | `WHILE` | در حالی که سند حسابداری تسهیلات صادر شده باشد (`tl02f55 != 0`)، سرویس باید تغییر شرایط و نرخ سهم تعهد دولت را مسدود کند. | WHILE the loan accounting voucher is issued (`tl02f55 != 0`), the Loan Service SHALL block modifications to government commitment terms and rates. |

---

## گروه ۷: وثایق، سقف اختیارات، کارگزاران و سهمیه‌ها (Collateral, Broker Limits & Quotas)

| شناسه و وضعیت | الگوی EARS | نیازمندی به زبان فارسی (کوتاه و اتمیک) | مشخصات معادل انگلیسی استاندارد EARS |
| :--- | :--- | :--- | :--- |
| `REQ-TAS-034` `[CONFIRMED]` | `WHEN` | هنگامی که پرونده مرابحه با وثیقه سهام/بورس ثبت، اصلاح یا حذف شود، سرویس باید وضعیت وثیقه را از طریق سرویس وثایق (`VASBRS`) همگام‌سازی کند. | WHEN a securities-backed Murabaha contract is created, updated, or deleted, the Loan Service SHALL synchronize collateral records via the Collateral Service (`VASBRS`). |
| `REQ-TAS-035` `[CONFIRMED]` | `IF...THEN` | اگر مبلغ مصوب تسهیلات از سقف اختیارات رکن تصویب‌کننده انتخابی (`tl08f12` تا `tl08f16`) بیشتر باشد، آنگاه سرویس باید ثبت را رد کند. | IF the approved loan amount exceeds the credit authority limit of the selected approval tier (`tl08f12`..`tl08f16`), THEN the Loan Service SHALL reject the request. |
| `REQ-TAS-036` `[CONFIRMED]` | `WHERE` | جایی که متقاضی کارگزار بازار سرمایه باشد (`kargozar`)، سرویس باید مجموع تسهیلات فعال کارگزار (`021` و `041` با `tl02f55 < 3`) را از سقف کل کارگزار (`mbl-had`) کسر کند. | WHERE the borrower is a capital-market broker (`kargozar`), the Loan Service SHALL compute available credit by deducting active `021`/`041` exposures from the broker ceiling (`mbl-had`). |
| `REQ-TAS-037` `[CONFIRMED]` | `IF...THEN` | اگر مبلغ تسهیلات درخواستی از سقف باقی‌مانده مجاز کارگزار (`mblhad - HadMasrafi`) بیشتر یا سقف باقی‌مانده صفر/منفی باشد، آنگاه سرویس باید درخواست را رد کند. | IF the requested facility amount exceeds the broker's remaining credit limit (`mblhad - HadMasrafi`) or remaining limit is non-positive, THEN the Loan Service SHALL reject the facility. |
| `REQ-TAS-038` `[INFERRED]` | `IF...THEN` | اگر در قرض‌الحسنه عتبات (`LcodG = 011`، کدهای `93` و `94`) مجموع فقرات ثبت‌شده بانک با احتساب پرونده جدید از ۲۰٬۰۰۰ فقره بگذرد، آنگاه سرویس باید ثبت را رد کند. | IF total bank-wide Atabat Qard-al-Hasan contracts (codes `93` and `94`) plus the new request exceed 20,000 cases, THEN the Loan Service SHALL reject registration. |

---

## گروه ۸: وب‌سرویس مرکز، ممیزی (Audit) و قیود غیرعملکردی (Central Sync, Audit & NFRs)

| شناسه و وضعیت | الگوی EARS | نیازمندی به زبان فارسی (کوتاه و اتمیک) | مشخصات معادل انگلیسی استاندارد EARS |
| :--- | :--- | :--- | :--- |
| `REQ-TAS-039` `[CONFIRMED]` | `WHEN` | هنگامی که تاریخ مؤثر قرارداد بزرگ‌تر یا مساوی تاریخ مرجع مرکز (`TarMarkaz`) و پرچم برخط فعال باشد، سرویس باید عملیات ایجاد، اصلاح یا حذف را از طریق وب‌سرویس `B281` با سامانه متمرکز همگام کند. | WHEN the contract effective date is on or after `TarMarkaz` and online sync is enabled, the Loan Service SHALL synchronize create, update, and delete operations via central service `B281`. |
| `REQ-TAS-040` `[CONFIRMED]` | `IF...THEN` | اگر فراخوانی وب‌سرویس مرکز (`B281`) با خطا (`ErrCode != 0`) یا انقضای زمان انتظار مواجه شود، آنگاه سرویس باید ثبت محلی را لغو و خطا را بازگرداند. | IF central web service `B281` returns a non-zero `ErrCode` or times out, THEN the Loan Service SHALL abort local persistence and return the upstream error. |
| `REQ-TAS-041` `[CONFIRMED]` | `Ubiquitous` | سرویس مدیریت تسهیلات باید در تمامی عملیات ایجاد (`I`)، اصلاح (`U` شامل تصویر قدیم `O` و جدید `N`) و حذف (`D`)، رکورد ممیزی کامل (کاربر، IP، زمان و داده) را در `LogEt` ثبت کند. | The Loan Service SHALL record an immutable audit log entry (user ID, IP, timestamp, before/after state) in `LogEt` for every create (`I`), update (`U`: `O`/`N`), and delete (`D`) operation. |
| `REQ-TAS-042` `[GAP]` | `Complex` | در حالی که بار سامانه تا ۱٬۵۰۰ تراکنش بر ثانیه است، هنگامی که عملیات تسهیلاتی اجرا می‌شود، سرویس باید مبالغ را با دقت `BigDecimal` (مقیاس ۰ ریال) و قفل ترتیبی ردیف‌ها زیر ۱۰۰ میلی‌ثانیه ($P_{99} \le 100\text{ms}$) نهایی کند. | WHILE operating at loads up to 1500 TPS, WHEN executing a loan transaction, the Loan Service SHALL process all amounts using exact `BigDecimal` (scale 0 Rials) with ordered row locks within 100ms at P99. |

---

## خلاصه آماری نیازمندی‌های استخراج‌شده

- **تعداد کل نیازمندی‌های اتمیک**: ۴۲ نیازمندی (`REQ-TAS-001` تا `REQ-TAS-042`) در ۸ گروه دامنه.
- **توزیع بر اساس الگوی EARS**: `WHEN` (۹ مورد) | `IF...THEN` (۱۴ مورد) | `WHERE` (۱۱ مورد) | `WHILE` (۶ مورد) | `Ubiquitous` (۱ مورد) | `Complex` (۱ مورد).
- **توزیع بر اساس برچسب اطمینان CoreSpec**: `[CONFIRMED]` (۳۵ مورد) | `[INFERRED]` (۴ مورد؛ نیازمند تأیید تحلیلگر کسب‌وکار) | `[GAP]` (۳ مورد؛ نیازمند اصلاح معماری در بازمهندسی).
- **اسناد مکمل**: [reverse-engineering-analysis.md](reverse-engineering-analysis.md) | [bian-architecture-contracts.md](bian-architecture-contracts.md) | [traceability-and-verification.md](traceability-and-verification.md) | [README.md](README.md)
