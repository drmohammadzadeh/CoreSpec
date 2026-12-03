# ماتریس ردیابی دوطرفه، آزمون‌های مستقل Gherkin و بسته شواهد تصدیق (`TAS01A1`)

این مستند خروجی **گام چهارم مهندسی معکوس (ثبت پیوندهای ردیابی و الگوی `Spec-Delta`)** و **فاز چهارم چرخه حیات CoreSpec (آزمون رفتاری مستقل Gherkin و جدول شواهد تصدیق)** منطبق بر  برای برنامه [tas01a1.cob](tas01a1.cob) و مشخصات [requirements.md](requirements.md) است.

---

## ۱. ماتریس ردیابی دوطرفه و جدول شواهد تصدیق (جدول ۶ مقاله)

این جدول هر ۴۲ نیازمندی اتمیک EARS را از کد میراثی کوبول تا قرارداد سرویس BIAN (`@SpecRef`) و سناریوهای آزمون مستقل Gherkin ردیابی می‌کند:

| شناسه نیازمندی | الگوی EARS | برچسب منشأ | روال و خطوط مرجع در [tas01a1.cob](tas01a1.cob) | دامنه سرویس BIAN / نشانگر `@SpecRef` | سناریوی آزمون Gherkin |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `REQ-TAS-001` | `WHILE` | `[CONFIRMED]` | `MainModul` (`L2099-L2145`), `ChangeModul` (`L16164`) | `LoanFulfillmentService` | `SCN-01: Reject update/delete after voucher` |
| `REQ-TAS-002` | `WHILE` | `[INFERRED]` | `MainModul` (`L2070-L2077`, `L2130-L2136`) | `LoanFulfillmentService` | `SCN-02: Block restructured contract codes` |
| `REQ-TAS-003` | `WHILE` | `[CONFIRMED]` | `MainModul` (`L2103-L2107`) | `LoanFulfillmentService` | `SCN-01: Reject update on approved docs` |
| `REQ-TAS-004` | `WHILE` | `[INFERRED]` | `r-etebar` (`L16744-L16759`) | `LoanFulfillmentService` | `SCN-02: Block migrated/rescheduled flags` |
| `REQ-TAS-005` | `WHEN` | `[CONFIRMED]` | `CreateModul` (`L2153-L2225`), `WrtEtebarVaAqsat` (`L2711-L2774`) | `POST /initiation` | `SCN-03: Create valid loan contract` |
| `REQ-TAS-006` | `IF...THEN` | `[CONFIRMED]` | `WrtEtebarVaAqsat` (`L2827-L2831`), `wr-etebar` (`L17357`) | `POST /initiation` | `SCN-03: Reject duplicate contract key` |
| `REQ-TAS-007` | `WHEN` | `[CONFIRMED]` | `ChangeModul` (`L16195-L16207`), `RewrEtebarVaAqsat` (`L16264`) | `PUT /{contractId}/update` | `SCN-04: Update pre-voucher contract` |
| `REQ-TAS-008` | `WHEN` | `[CONFIRMED]` | `DelEtebarVaAqsat` (`L16306-L16395`) | `DELETE /{contractId}/control` | `SCN-05: Atomic delete of loan & stages` |
| `REQ-TAS-009` | `IF...THEN` | `[CONFIRMED]` | `DelEtebarVaAqsat` (`L16398-L16475`), `del-aghsat` (`L16414`) | `DELETE /{contractId}/control` | `SCN-05: Require schedule purge before delete` |
| `REQ-TAS-010` | `IF...THEN` | `[GAP - Fixed]` | `WrtEtebarVaAqsat` (`L2760`), `DelEtebarVaAqsat` (`L16354-L16395`) | `@Transactional` ACID Boundary | `SCN-06: Atomic rollback on multi-store failure` |
| `REQ-TAS-011` | `IF...THEN` | `[GAP - Fixed]` | `WrtEtebarVaAqsat` (`L2711`), `CallWs-Send-Recevie` (`L19428`) | `IdempotencyInterceptor` | `SCN-07: Idempotent replay on duplicate UUID` |
| `REQ-TAS-012` | `IF...THEN` | `[CONFIRMED]` | `ChangeModul` (`L16213`), `DelEtebarVaAqsat` (`L16407`) | `LoanFulfillmentService` | `SCN-04: Return 404 on missing contract` |
| `REQ-TAS-013` | `WHEN` | `[CONFIRMED]` | `HesabMoshIn` (`L3698`), `ChangeModul` (`L16032-L16042`) | `PartyReferenceAdapter` | `SCN-03: Validate customer via Party Service` |
| `REQ-TAS-014` | `IF...THEN` | `[CONFIRMED]` | `ChangeModul` (`L16037-L16072`), `DelEtebarVaAqsat` (`L16349`) | `PartyReferenceAdapter` | `SCN-03: Reject invalid customer national ID` |
| `REQ-TAS-015` | `WHEN` | `[CONFIRMED]` | `ReadAndUpDat-ShmDarkhast` (`L15850`), `WrtEtebarVaAqsat` (`L2754`) | `RequestSequenceService` | `SCN-03: Allocate unique request sequence` |
| `REQ-TAS-016` | `IF...THEN` | `[CONFIRMED]` | `DarkhastNoIn` (`L3217`), `FormValidationChek` (`L10261`) | `RequestValidationService` | `SCN-03: Reject invalid tracking number` |
| `REQ-TAS-017` | `WHILE` | `[CONFIRMED]` | `ChangeModul` (`L15969-L16025`) | `LedgerBalanceGuard` | `SCN-01: Enforce voucher status on non-zero ledger` |
| `REQ-TAS-018` | `WHEN` | `[CONFIRMED]` | `Mohasebe` (`L17783-L17820`) | `AmortizationEngine` | `SCN-08: Generate installment schedule` |
| `REQ-TAS-019` | `IF...THEN` | `[CONFIRMED]` | `Mohasebe` (`L17789-L17798`) | `AmortizationEngine` | `SCN-08: Reject zero principal or count` |
| `REQ-TAS-020` | `WHERE` | `[CONFIRMED]` | `DefineSharaetAqsat` (`L12836`), `AqsatGheirYeksanIn` (`L13361`) | `StagedSchedulePolicy` | `SCN-08: Store up to 12 unequal stages` |
| `REQ-TAS-021` | `IF...THEN` | `[CONFIRMED]` | `DefineSharaetAqsat` (`L12937-L12985`), `EslahMablagh` (`L13155`) | `AmortizationRoundingPolicy` | `SCN-08: Reconcile Rial rounding in last installment` |
| `REQ-TAS-022` | `WHEN` | `[CONFIRMED]` | `AvalGhest` (`L11528`), `MakeDate-Sarresid` (`L13352`) | `JalaliCalendarService` | `SCN-08: Leap-year Jalali maturity dates` |
| `REQ-TAS-023` | `IF...THEN` | `[CONFIRMED]` | `FormValidationChek` (`L10033`) | `AmortizationEngine` | `SCN-08: Reject interval > 12 months` |
| `REQ-TAS-024` | `WHERE` | `[CONFIRMED]` | `SharaetSoodIn` (`L18908`), `FormValidationChek` (`L9497-L9590`) | `QardAlHasanStrategy` | `SCN-09: Qard-al-Hasan fee & 36-month cap` |
| `REQ-TAS-025` | `WHERE` | `[CONFIRMED]` | `DarsadMosharekatIn` (`L14197-L14275`) | `CivilPartnershipStrategy` | `SCN-09: Partnership share ratio cap` |
| `REQ-TAS-026` | `WHERE` | `[CONFIRMED]` | `SharaetMozarebeIn` (`L14378-L14407`) | `MudarabahStrategy` | `SCN-09: Mudarabah profit-sharing validation` |
| `REQ-TAS-027` | `WHERE` | `[CONFIRMED]` | `NoeAmvalSel` (`L12784`), `PishDary` (`L10511`) | `IjarahStrategy` | `SCN-09: Lease asset type & advance deduction` |
| `REQ-TAS-028` | `WHERE` | `[INFERRED]` | `ReadSukht` (`L2535`), `SharaetSoodIn` (`L19011-L19016`) | `IjarahFuelCardPolicy` | `SCN-09: Fuel-card fixed 12% rate` |
| `REQ-TAS-029` | `WHERE` | `[CONFIRMED]` | `ReadFileNerkhMbl` (`L2373`), `FormValidationChek` (`L9823-L9945`) | `MurabahaAndRevolvingStrategy` | `SCN-09: Murabaha resolution & floor rate` |
| `REQ-TAS-030` | `WHERE` | `[CONFIRMED]` | `TabsreIn` (`L12510`), `MoarefIn` (`L12617`), `tabser-rout` (`L17826`) | `SubsidyComplianceService` | `SCN-10: Validate statutory clause & introducer` |
| `REQ-TAS-031` | `WHERE` | `[CONFIRMED]` | `DarSadDolat` (`L12402-L12495`), `SharaetTahodDolat` (`L19153`) | `SubsidyComplianceService` | `SCN-10: Compute government subsidy share` |
| `REQ-TAS-032` | `IF...THEN` | `[CONFIRMED]` | `SahmSoodDolat` (`L12395`), `MblTahod` (`L12463-L12475`) | `SubsidyComplianceService` | `SCN-10: Reject gov rate > total rate` |
| `REQ-TAS-033` | `WHILE` | `[CONFIRMED]` | `DataInputModul` (`L2940-L2960`, `L3090-L3120`) | `SubsidyComplianceService` | `SCN-10: Block subsidy edit after voucher` |
| `REQ-TAS-034` | `WHEN` | `[CONFIRMED]` | `wr-vasighe` (`L17344-L17355`), `NerkhFil` (`L381-L383`) | `CollateralAssetAdapter` | `SCN-06: Sync securities collateral` |
| `REQ-TAS-035` | `IF...THEN` | `[CONFIRMED]` | `CheckHadEtebar` (`L12740-L12771`) | `ApprovalAuthorityGuard` | `SCN-11: Reject amount above tier limit` |
| `REQ-TAS-036` | `WHERE` | `[CONFIRMED]` | `ReadFileKarg` (`L2302-L2370`) | `BrokerCreditLimitService` | `SCN-11: Calculate active broker exposure` |
| `REQ-TAS-037` | `IF...THEN` | `[CONFIRMED]` | `HesabMoshIn` (`L3923`), `FldValidationChek` (`L6226`, `L8267`) | `BrokerCreditLimitService` | `SCN-11: Reject broker limit breach` |
| `REQ-TAS-038` | `IF...THEN` | `[INFERRED]` | `ZakhireShavad` (`L2591-L2620`) | `SchemeQuotaService` | `SCN-11: Reject Atabat quota > 20,000` |
| `REQ-TAS-039` | `WHEN` | `[CONFIRMED]` | `CallWs-Send-Recevie` (`L19366`), `CallWs-TarMarkaz` (`L19455`) | `CentralCoreGateway` | `SCN-12: Sync lifecycle op with B281` |
| `REQ-TAS-040` | `IF...THEN` | `[CONFIRMED]` | `CallWs-Send-Recevie` (`L19436-L19451`), `CallWs-TarMarkaz` (`L19472`) | `CentralCoreGateway` | `SCN-12: Abort local write on B281 error` |
| `REQ-TAS-041` | `Ubiquitous` | `[CONFIRMED]` | `WriteOnLogEt` (`L16538-L16619`) | `AuditOutboxService` | `SCN-03..05: Immutable audit trail` |
| `REQ-TAS-042` | `Complex` | `[GAP - Fixed]` | جایگزینی `COMP-3` و `READ WITH NO LOCK` (`L2335`) | `OrderedLock & BigDecimal` | `SCN-13: 1500 TPS concurrency & P99 <= 100ms` |

---

## ۲. سناریوهای آزمون رفتاری مستقل Gherkin (تفکیک شناختی آزمونگر از کدنویس)

بر اساس اصل **تفکیک شناختی (بخش ۲.۴.۱ مقاله)**، این سناریوها توسط **عامل آزمونگر مستقل** صرفاً از روی سند [requirements.md](requirements.md) و بدون مشاهده کد پیاده‌سازی تدوین شده‌اند:

```gherkin
Feature: BIAN Consumer & Corporate Loan Lifecycle Management (REQ-TAS-001..042)

  Scenario: SCN-01 Reject modification or deletion after accounting voucher issuance [REQ-TAS-001, REQ-TAS-017]
    Given loan contract "001000100095000001001" exists with voucher status ISSUED ("tl02f55 = 2")
    When a modification or deletion request with key "UUID-DEL-01" is submitted for "001000100095000001001"
    Then the service SHALL reject the request with status 403 and error "ERR_VOUCHER_ISSUED"
    And the loan contract and installment records SHALL remain unchanged

  Scenario: SCN-06 Atomic rollback when multi-repository deletion fails midway [REQ-TAS-008, REQ-TAS-010, REQ-TAS-034]
    Given pre-voucher securities-backed Murabaha contract "001000100095000001002" exists with 12 installments
    And the Collateral Service ("VASBRS") is unavailable and returns a failure
    When a deletion request with key "UUID-DEL-02" and confirmSchedulePurge=true is submitted
    Then the service SHALL abort the transaction and return an error
    And contract "001000100095000001002" SHALL still exist in the loan repository
    And all 12 installment records SHALL remain intact without partial deletion

  Scenario: SCN-07 Idempotent replay on duplicate request key [REQ-TAS-005, REQ-TAS-011, REQ-TAS-041]
    Given loan creation request with Idempotency-Key "UUID-CRT-01" for 500000000 Rials has already succeeded
    When the identical loan creation request with Idempotency-Key "UUID-CRT-01" is sent again
    Then the service SHALL return the cached contractId without creating a second contract
    And no duplicate central sync ("B281") or duplicate audit log entry SHALL be created

  Scenario: SCN-08 Reconcile Rial rounding residual in final installment [REQ-TAS-018, REQ-TAS-021, REQ-TAS-042]
    Given a valid Murabaha loan request of 100000000 Rials over 3 monthly installments at 23% annual rate
    When the amortization schedule is calculated using exact BigDecimal scale 0 arithmetic
    Then installments 1 and 2 SHALL have equal integer Rial amounts
    And installment 3 SHALL absorb the exact Rial rounding residual so sum of principal equals 100000000 Rials

  Scenario: SCN-10 Government subsidy calculation and rate ceiling guard [REQ-TAS-030, REQ-TAS-031, REQ-TAS-032]
    Given a subsidized Lease-to-Own ("071") loan with total profit rate 18% and valid clause in "tabser"
    When government profit rate share is submitted as 20%
    Then the service SHALL reject the request because government rate exceeds total contract rate
    When government profit rate share is corrected to 9%
    Then government share percentage SHALL be calculated as exactly 50%

  Scenario: SCN-11 Broker credit ceiling enforcement under concurrent requests [REQ-TAS-036, REQ-TAS-037, REQ-TAS-042]
    Given capital-market broker "10020030040" has total ceiling 50000000000 Rials and active exposure 45000000000 Rials
    When two concurrent revolving credit ("041") requests of 4000000000 Rials each arrive simultaneously
    Then ordered pessimistic row locks SHALL serialize the credit check within 100ms at P99
    And exactly one request SHALL succeed leaving 1000000000 Rials available
    And the second request SHALL be rejected with broker limit exceeded error

  Scenario: SCN-12 Abort local persistence when central web service B281 fails [REQ-TAS-039, REQ-TAS-040]
    Given central reference date "TarMarkaz" is "14050101" and loan effective date is "14050912"
    And central web service "B281" returns ErrCode 91 (timeout)
    When a loan creation request with key "UUID-CRT-99" is submitted
    Then local contract persistence SHALL be aborted
    And no orphaned contract or installment record SHALL exist locally
```

---

## ۳. الگوی مدیریت تغییرات آتی با «مشخصات-دلتا» (`Spec-Delta`)

مطابق بخش ۲.۳.۴ و بخش ۴ مقاله، پس از استقرار مبنای مشخصات (`Baseline`)، هیچ ویرایش مستقیمی روی کد مجاز نیست و هرگونه تغییر بخشنامه‌ای بانک مرکزی از طریق بسته **`Spec-Delta`** اعمال می‌شود. نمونه:

```markdown
### Spec-Delta: SD-1405-01 (بخشنامه اصلاح سقف قرض‌الحسنه ازدواج/ویژه)
- **نیازمندی هدف**: `REQ-TAS-024`
- **وضعیت پیشین**: سقف مبلغ ثابت `3,000,000,000` ریال و مدت `36` ماه در کد (`FormValidationChek:L9500`).
- **تغییر مشخصات (EARS Delta)**:
  WHERE Qard-al-Hasan (`011`) scheme `5/17` is selected, the Loan Service SHALL validate principal and duration caps dynamically from the Central Policy Parameter Table effective on `effectiveDateJalali`.
- **اقلام متأثر در زنجیره ردیابی**:
  1. به‌روزرسانی `REQ-TAS-024` در [requirements.md](requirements.md)
  2. افزودن خطای `ERR_SCHEME_CAP_EXCEEDED` به [bian-architecture-contracts.md](bian-architecture-contracts.md)
  3. بازتولید متد `@SpecRef("REQ-TAS-024")` در `QardAlHasanStrategy`
  4. به‌روزرسانی سناریوی `SCN-09` در Gherkin و تأیید درگاه کنترل انسانی (QA Gate)
```

---

## ۴. چک‌لیست درگاه‌های کنترل انسانی (Human Control Gates — جدول ۴ مقاله)

| فاز مهندسی | نقش انسانی مسئول | عامل هوش مصنوعی همکار | معیار عبور از درگاه کنترل انسانی (Gate Criteria) | وضعیت فعلی |
| :--- | :--- | :--- | :--- | :--- |
| **مهندسی معکوس** | معمار سیستم | عامل بررسی کد میراثی | بازبینی ۴ قاعده `[INFERRED]`، تعیین تکلیف ۴ استعلام `[NEEDS CLARIFICATION]` و تصویب راهکار ۳ شکاف `[GAP]` در [reverse-engineering-analysis.md](reverse-engineering-analysis.md). | آماده بازبینی معمار |
| **مهندسی نیازمندی‌ها** | تحلیلگر کسب‌وکار | عامل مهندس نیازمندی | تأیید صحت تجاری ۴۲ بند EARS و زوج‌سازی کامل خطاهای `IF...THEN` در [requirements.md](requirements.md). | آماده تصویب تحلیلگر |
| **طراحی و ساخت** | توسعه‌دهنده ارشد | عامل معمار و کدنویس | بازبینی قرارداد OpenAPI/BIAN، استراتژی قفل ترتیبی، `BigDecimal` و کامل بودن `@SpecRef` در [bian-architecture-contracts.md](bian-architecture-contracts.md). | آماده پیاده‌سازی |
| **تضمین کیفیت** | مهندس تضمین کیفیت (QA) | عامل آزمونگر مستقل | اجرای سناریوهای مستقل Gherkin و تست هم‌زمانی ۱٬۵۰۰ TPS بدون دسترسی آزمونگر به کد منبع و امضای جدول شواهد بالا. | آماده اجرای آزمون |
