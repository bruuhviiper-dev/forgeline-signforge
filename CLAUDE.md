# SignForge — CLAUDE.md

App 5 da linha Forgeline Labs: Document Signing & Signature Manager.

**Package:** `com.forgelinelabs.signforge`
**Accent color:** `#7C3AED` (purple)
**Free tier:** 3 document signings per day
**Pro features:** Unlimited signing, multiple signature profiles, PDF form filling, export

## IAP products (criar no Play Console)
| Product ID | Tipo |
|-----------|------|
| `signforge_pro` | Assinatura — Weekly + Annual com trial 7 dias |
| `signforge_pro_lifetime` | In-app não-consumível (compra única) |

## Stack
Flutter · Material 3 · Inter (google_fonts) · Provider · GoRouter ·
sqflite · in_app_purchase · pdf · printing · image_picker · file_picker ·
permission_handler · flutter_local_notifications

## Fases

| # | Fase | Status |
|---|------|--------|
| 1 | Foundation — pubspec, tema, billing, router, onboarding, home stub | ✅ FEITO |
| 2 | Armazenamento — modelo SignedDocument, sqflite schema, home library CRUD | ✅ FEITO |
| 3 | Core feature — canvas assinatura (draw/type/capture), overlay no PDF/imagem | ✅ FEITO |
| 4 | Exportação — PDF export, share_plus, MediaStore | ✅ FEITO |
| 5 | Billing — PurchaseService completo, paywall, trial 7d, notificação lembrete | ✅ FEITO |
| 6 | Features Pro — múltiplos perfis de assinatura, Signatures tab, ProGate | ✅ FEITO |
| 7 | Polimento — acessibilidade (Semantics), R8 proguard rules | ✅ FEITO |
| 8 | Release — AAB assinado, delivery package, flutter analyze limpo | — |
| 9 | Template — atualizar skill + moreApps nos outros apps da linha | — |

## Repositório
GitHub: https://github.com/bruuhviiper-dev/forgeline-signforge (criar antes do Phase 1 commit)

## Keystore (criar antes do Phase 8)
- alias: `signforge-upload`
- arquivo: `android/app/upload-keystore.jks`
- key.properties em `android/key.properties` (gitignored)
