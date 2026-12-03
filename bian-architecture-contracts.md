# معماری منطبق بر BIAN، تصمیمات معماری و قراردادهای سرویس (`TAS01A1`)

این مستند خروجی **فاز دوم (طراحی قراردادهای ماشینی منطبق بر BIAN)** و الگوی هدایت **فاز سوم (تولید کد سرویس مقید به مشخصات با `@SpecRef`)** از متدولوژی **CoreSpec** ) برای بازمهندسی ماژول میراثی [tas01a1.cob](tas01a1.cob) بر مبنای مشخصات [requirements.md](requirements.md) است.

---

## ۱. نگاشت ماژول میراثی به دامنه‌های سرویس مرجع BIAN

در `tas01a1.cob`، منطق ۶ دامنه مستقل بانکی در یک برنامه یکپارچه ۲۰٬۳۱۶ خطی درهم‌تنیده شده است. مطابق CoreSpec، این قابلیت‌ها به دامنه‌های استاندارد **BIAN Service Landscape** تفکیک و هم‌تراز می‌شوند:

| بخش/فایل در `tas01a1.cob` | دامنه سرویس مرجع BIAN | شیء کنترلی (Control Record) در BIAN | نیازمندی‌های مرتبط در EARS |
| :--- | :--- | :--- | :--- |
| فایل `etebar`، روال‌های `CreateModul`, `ChangeModul`, `DelEtebarVaAqsat` و عقود اسلامی | **Consumer Loan** / **Corporate Loan** | `LoanFacilityFulfillmentArrangement` | `REQ-TAS-001`..`012`, `REQ-TAS-024`..`029`, `REQ-TAS-042` |
| فایل‌های `aghsat`, `TmpAghsat` و فراخوانی `TAS01B1` (`Mohasebe`) | **Loan** (Behavior Qualifier: `RepaymentSchedule`) | `RepaymentScheduleModality` | `REQ-TAS-018`..`023` |
| فایل‌های `tabser`, `moarf` و روال `SharaetTahodDolat` | **Regulatory & Subsidy Compliance** (Loan Fulfillment Qualifier) | `GovernmentSubsidyTerms` | `REQ-TAS-030`..`033` |
| روال `wr-vasighe` (`VASBRS`)، فایل `NerkhFil` (`NoeVasMbl`) و `Shenase` | **Collateral Asset Administration** | `CollateralAssetAllocation` | `REQ-TAS-034` |
| فایل `kargozar` (`ReadFileKarg`)، کنترل رکن `CheckHadEtebar` و سهمیه عتبات | **Credit Facility / Party Credit Rating** | `CreditLineLimitCheck` | `REQ-TAS-035`..`038` |
| زیربرنامه `CUSTOMER`، فایل `master`، وب‌سرویس `B281` و فایل `LogEt` | **Party Reference Data** / **Financial Accounting** / **System Audit** | `CustomerReference`, `AccountingEntry`, `AuditTrail` | `REQ-TAS-013`..`017`, `REQ-TAS-039`..`041` |

```mermaid
flowchart LR
    Client["کانال شعبه / API Gateway"] -->|"OpenAPI 3.0 + Idempotency-Key"| LoanSvc["Consumer/Corporate Loan Service"]
    LoanSvc -->|"محاسبه دقیق BigDecimal"| SchedEngine["Amortization & Islamic Contract Engine"]
    LoanSvc -->|"اعتبارسنجی هویت"| PartySvc["Party Reference Data (CUSTOMER)"]
    LoanSvc -->|"تخصیص/آزادسازی وثیقه"| CollatSvc["Collateral Asset Admin (VASBRS)"]
    LoanSvc -->|"قفل ترتیبی و کنترل سقف"| LimitSvc["Credit Limit & Quota Service"]
    LoanSvc -->|"همگام‌سازی برخط"| CoreSync["Central Core Gateway (B281)"]
    LoanSvc -->|"AsyncAPI (Transactional Outbox)"| AuditBus["Audit & Accounting Event Stream (LogEt)"]
```

---

## ۲. تصمیمات کلیدی معماری (Architecture Decision Records - ADRs)

| شناسه ADR | تصمیم معماری | توجیه منطبق بر متدولوژی CoreSpec | پوشش شکاف / نیازمندی |
| :--- | :--- | :--- | :--- |
| **ADR-01** | **حساب اعشاری دقیق (`BigDecimal` با مقیاس `0` ریال)** | حذف کامل انواع ممیز شناور و سرریز فیلدهای `COMP-3` کوبول؛ انجام سرشکن قطعی گردکردن ریالی در قسط پایانی. | `REQ-TAS-021`, `REQ-TAS-042` |
| **ADR-02** | **تراکنش اتمیک واحد + الگوی Transactional Outbox** | رفع شکاف حذف/ثبت چندفایلی غیراتمیک بین قرارداد، جدول اقساط، ثبت ممیزی و همگام‌سازی وثایق و مرکز. | `REQ-TAS-010`, `REQ-TAS-041` |
| **ADR-03** | **الزام `Idempotency-Key` در تمامی عملیات تغییر وضعیت** | پیشگیری از ثبت مضاعف قرارداد یا فراخوانی تکراری وب‌سرویس مرکز در زمان خطاهای شبکه شعبه. | `REQ-TAS-011` |
| **ADR-04** | **قفل‌گذاری بدبینانه ترتیبی (Ordered Row Locks)** | حذف شرایط مسابقه (`READ WITH NO LOCK` در `tas01a1.cob`) هنگام کنترل سقف کارگزار و سهمیه‌های محدود با تضمین $P_{99} \le 100\text{ms}$. | `REQ-TAS-036`..`038`, `REQ-TAS-042` |
| **ADR-05** | **الگوی Strategy برای عقود اسلامی و حذف پارامترهای ناامن کلاینت** | جداسازی قواعد قرض‌الحسنه، مشارکت مدنی، مضاربه، اجاره به شرط تملیک و مرابحه در کلاس‌های سیاست‌گذاری مستقل و استعلام وضعیت سند حسابداری مستقیماً از دفترکل سرور. | `REQ-TAS-001`, `REQ-TAS-017`, `REQ-TAS-024`..`029` |

---

## ۳. قرارداد رابط OpenAPI 3.0.3 منطبق بر دامنه BIAN

```yaml
openapi: 3.0.3
info:
  title: BIAN-Aligned Consumer & Corporate Loan Fulfillment API (Modernized TAS01A1)
  version: 1.0.0
  description: Spec-Driven API derived from EARS requirements REQ-TAS-001..042
paths:
  /consumer-loan/facility-fulfillment/initiation:
    post:
      summary: Initiate loan contract and generate schedule (REQ-TAS-005..006, REQ-TAS-018..042)
      parameters:
        - name: Idempotency-Key
          in: header
          required: true
          schema:
            type: string
            format: uuid
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/LoanInitiationRequest'
      responses:
        '201':
          description: Loan contract created atomically with schedule and audit trail
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/LoanFulfillmentResponse'
        '409':
          description: Duplicate contract key or state conflict (REQ-TAS-006, REQ-TAS-011)
        '422':
          description: Validation, rounding balance, broker limit, or quota error (REQ-TAS-014..038)
        '502':
          description: Upstream central service B281 error/timeout; transaction rolled back (REQ-TAS-040)

  /consumer-loan/facility-fulfillment/{contractId}/update:
    put:
      summary: Update active pre-voucher loan contract (REQ-TAS-001..004, REQ-TAS-007, REQ-TAS-033)
      parameters:
        - name: contractId
          in: path
          required: true
          schema:
            type: string
            pattern: '^[0-9]{21}$'
        - name: Idempotency-Key
          in: header
          required: true
          schema:
            type: string
            format: uuid
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/LoanInitiationRequest'
      responses:
        '200':
          description: Contract and amortization schedule updated atomically
        '403':
          description: Blocked due to issued voucher, approved docs, or restructuring (REQ-TAS-001..004)
        '404':
          description: Loan contract not found (REQ-TAS-012)

  /consumer-loan/facility-fulfillment/{contractId}/control:
    delete:
      summary: Atomically terminate/delete pre-voucher loan and schedules (REQ-TAS-001..002, REQ-TAS-008..010)
      parameters:
        - name: contractId
          in: path
          required: true
          schema:
            type: string
            pattern: '^[0-9]{21}$'
        - name: Idempotency-Key
          in: header
          required: true
          schema:
            type: string
            format: uuid
        - name: confirmSchedulePurge
          in: query
          required: false
          schema:
            type: boolean
            default: false
      responses:
        '200':
          description: Contract, installments, collateral link, and quota released atomically
        '403':
          description: Cannot delete after accounting voucher issuance or restructuring (REQ-TAS-001..002)
        '409':
          description: Active installments exist and confirmSchedulePurge is false (REQ-TAS-009)

components:
  schemas:
    LoanInitiationRequest:
      type: object
      required: [regionCode, branchCode, contractTypeCode, customerAccountNo, approvedAmountRials, effectiveDateJalali]
      properties:
        regionCode: { type: integer, minimum: 1, maximum: 999 }
        branchCode: { type: integer, minimum: 1, maximum: 999999 }
        contractTypeCode:
          type: string
          enum: ["011", "012", "021", "022", "023", "024", "030", "031", "040", "041", "050", "060", "071", "072", "073", "074", "080", "095"]
        customerAccountNo: { type: string, pattern: '^[0-9]{10,16}$' }
        approvedAmountRials: { type: integer, minimum: 1, description: "Exact integer Rials (mapped to BigDecimal scale 0)" }
        advancePaymentRials: { type: integer, minimum: 0, default: 0 }
        annualRatePercent: { type: number, minimum: 0, maximum: 100 }
        installmentCount: { type: integer, minimum: 0, maximum: 360 }
        installmentIntervalMonths: { type: integer, minimum: 1, maximum: 12 }
        effectiveDateJalali: { type: string, pattern: '^[0-9]{8}$' }
        approvalTierCode: { type: integer, minimum: 0, maximum: 5 }
        brokerAccountNo: { type: string, pattern: '^[0-9]{11}$' }
        subsidyTerms:
          type: object
          properties:
            clauseCode: { type: string, pattern: '^[0-9]{5}$' }
            introducerCode: { type: string, pattern: '^[0-9]{4}$' }
            govRatePercent: { type: number, minimum: 0 }
            govPrincipalRials: { type: integer, minimum: 0 }
    LoanFulfillmentResponse:
      type: object
      required: [contractId, requestTrackingNo, centralRequestId, status]
      properties:
        contractId: { type: string }
        requestTrackingNo: { type: string }
        centralRequestId: { type: string }
        status: { type: string, enum: [DRAFT_PRE_VOUCHER, VOUCHER_ISSUED, DELETED] }
```

---

## ۴. قرارداد رویداد ممیزی و همگام‌سازی (AsyncAPI 3.0)

برای جایگزینی غیرمسدودکننده و تغییرناپذیر فایل `LogEt` (`REQ-TAS-041`):

```yaml
asyncapi: 3.0.0
info:
  title: Loan Lifecycle Audit & Domain Events
  version: 1.0.0
channels:
  loanFacilityAuditEvents:
    address: banking.loan.facility.audit.v1
    messages:
      LoanAuditEvent:
        payload:
          type: object
          required: [eventId, contractId, actionType, actorUserId, clientIp, occurredAt, afterSnapshot]
          properties:
            eventId: { type: string, format: uuid }
            contractId: { type: string, description: "Replaces LEkey-1 (26 chars)" }
            actionType: { type: string, enum: [INSERT, UPDATE, DELETE], description: "Maps I / U(O,N) / D in LogEt" }
            actorUserId: { type: string }
            clientIp: { type: string }
            programSource: { type: string, const: "LOAN-FULFILLMENT-SVC" }
            occurredAt: { type: string, format: date-time }
            beforeSnapshot: { type: object, nullable: true }
            afterSnapshot: { type: object, nullable: true }
```

---

## ۵. الگوی پیاده‌سازی سرویس با حاشیه‌نویسی ردیابی `@SpecRef` (فاز ۳ CoreSpec)

نمونه اسکلت سرویس بازمهندسی‌شده توسط **عامل کدنویس** که در آن هیچ منطق تجاری بدون پیوند صریح `@SpecRef` به [requirements.md](requirements.md) مجاز نیست:

```java
@Service
public class LoanFulfillmentService {

    @Transactional(isolation = Isolation.READ_COMMITTED, timeout = 2)
    @SpecRef({
        "REQ-TAS-001", "REQ-TAS-002", "REQ-TAS-008", "REQ-TAS-009",
        "REQ-TAS-010", "REQ-TAS-011", "REQ-TAS-012", "REQ-TAS-034",
        "REQ-TAS-039", "REQ-TAS-040", "REQ-TAS-041", "REQ-TAS-042"
    })
    public DeleteLoanResult deleteLoanFacility(
            String idempotencyKey,
            String contractId,
            boolean confirmSchedulePurge,
            AuditContext actor) {

        // [REQ-TAS-011] Idempotency guard prevents duplicate execution
        Optional<DeleteLoanResult> cached = idempotencyRepo.findDeleteResult(idempotencyKey);
        if (cached.isPresent()) {
            return cached.get();
        }

        // [REQ-TAS-012, REQ-TAS-042] Acquire pessimistic lock on contract record
        LoanContract contract = loanRepo.findByIdForUpdate(contractId)
                .orElseThrow(() -> new BusinessException("ERR_NOT_FOUND", "Contract not found"));

        // [REQ-TAS-001, REQ-TAS-017] State-Driven guard: block deletion if voucher issued or ledger non-zero
        if (contract.isVoucherIssued() || ledgerClient.hasNonZeroBalance(contract.getLoanAccountNo())) {
            throw new BusinessException("ERR_VOUCHER_ISSUED", "Cannot delete loan after voucher issuance");
        }

        // [REQ-TAS-002] State-Driven guard: block restructured contracts (181818, 191919, 999999)
        if (contract.isRestructured()) {
            throw new BusinessException("ERR_RESTRUCTURED", "Restructured contract cannot be deleted");
        }

        // [REQ-TAS-009] Unwanted-behaviour guard for existing installment schedule
        if (contract.hasInstallments() && !confirmSchedulePurge) {
            throw new BusinessException("ERR_HAS_SCHEDULE", "Installment purge confirmation required");
        }

        // [REQ-TAS-039, REQ-TAS-040] Central system sync (B281 replacement); rolls back on upstream failure
        if (contract.requiresCentralSync(centralConfig.getReferenceDate())) {
            centralLoanGateway.notifyTerminationOrThrow(contract);
        }

        // [REQ-TAS-008, REQ-TAS-010, REQ-TAS-034] Atomic multi-entity deletion & collateral release
        installmentRepo.deleteAllByContractId(contractId);
        if (contract.isAtabatScheme()) {
            quotaRepo.releaseAtabatQuota(contract.getCustomerNationalId(), contract.getSchemeSubCode());
        }
        if (contract.hasSecuritiesCollateral()) {
            collateralGateway.releaseCollateral(contract);
        }
        loanRepo.delete(contract);

        // [REQ-TAS-041] Ubiquitous immutable audit record
        auditOutbox.recordDelete(contractId, contract, actor);
        return idempotencyRepo.saveResult(idempotencyKey, DeleteLoanResult.ok(contractId));
    }
}
```
