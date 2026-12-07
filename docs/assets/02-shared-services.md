# Module 2: Shared Services Improvement Plan

## 1. Objective

Finish and harden documents, notifications and e-signatures as reusable services for every later module.

## 2. Current Baseline

- Storage abstractions exist for local, memory and S3-compatible providers.
- Document versioning, legal holds, purge approval, antivirus, integrity verification and access logs exist.
- Notification templates, preferences, email/SMS/push adapters and reminder rules exist.
- E-signature requests, public signer links, signing and PDF sealing exist.
- Frontend documents, notifications, reminders, preferences and public signing routes exist but need an end-to-end completeness pass.

## 3. Required Improvements

1. Verify the production storage adapter does not leak signed URLs or bypass document permissions.
2. Complete metadata search, retention dates and category management.
3. Verify background virus and integrity jobs have retry, dead-letter and alert behavior.
4. Verify purge is still blocked by legal hold and executes exactly once after two approvals.
5. Complete notification locale/template fallback and channel opt-out behavior.
6. Replace SMS/push stubs for production only after provider credentials and tenant policies are configured.
7. Complete reminder scheduling coverage for document expiry and future investor/product/contract dates.
8. Harden public signature tokens against replay and verify all signers complete before sealing.
9. Ensure sealed PDFs and certificates become immutable document versions with full audit access.

## 4. Concrete File Targets

- `lergga-server/src/core/storage/`
- `lergga-server/src/core/antivirus/`
- `lergga-server/src/modules/documents/`
- `lergga-server/src/modules/notifications/`
- `lergga-server/src/modules/reminders/`
- `lergga-server/src/modules/signatures/`
- `lergga-server/migrations/008_documents_and_versioning.cjs`
- `lergga-server/migrations/009_document_legal_holds_and_purge.cjs`
- `lergga-server/migrations/010_document_antivirus_and_integrity.cjs`
- `lergga-server/migrations/011_notifications_and_templates.cjs`
- `lergga-server/migrations/013_reminder_rules.cjs`
- `lergga-server/migrations/017_signature_requests_and_signers.cjs`
- Frontend document, notification and signature pages/components.

## 5. Step Sequence

1. P2.S1 Finish storage configuration, key layout and provider health checks.
2. P2.S2 Complete document repository and immutable version behavior.
3. P2.S3 Finish entity access resolvers, confidentiality and legal holds.
4. P2.S4 Verify antivirus and hash re-verification jobs with failure queues.
5. P2.S5 Harden template rendering, delivery state and retry behavior.
6. P2.S6 Complete real SMS/push adapter configuration and diagnostics.
7. P2.S7 Add and test remaining reminder trigger providers.
8. P2.S8 Run the full sequential signature workflow with PDF sealing.
9. P2.S9 Complete document, notification, reminder and signature screens.

## 6. Tests

- Storage traversal, signed-URL expiry, MIME/magic-byte mismatch and provider switching.
- Document isolation, immutable versions, access logs and legal hold/purge invariants.
- Antivirus quarantine/release and integrity mismatch alerting.
- Notification idempotency, opt-out, mandatory override, retries and delivery status.
- Reminder dedupe across repeated evaluations.
- Signature token replay/tampering, signer order and final immutable sealed version.

## 7. Gate P2

A human uploads, versions, signs and downloads a file, sends test email, verifies SMS/push diagnostics, and confirms access logs and quarantine behavior.
