# Appwrite schema (Phase 1)

Database: `ehtemadat`

| Collection | Attributes |
|---|---|
| categories | name_ar, name_en, sort |
| companies | name_ar, name_en, brand, logo_file, owner_user_id, status(pending/approved) |
| approvals | company_id, category_id, products_ar, products_en, expiry (datetime), renewing (bool), certificate_file, product_image, source_note |
| distributors | company_id, name, governorates[] , phones[], lat, lng, address, owner_user_id, status |
| prices | approval_id, distributor_id, price, updated_at |
| ads | company_id, image, link, placement, starts_at, ends_at, status |
| subscriptions | user_id, plan, status, activation_code, starts_at, ends_at, instapay_receipt_file |
| profiles | user_id, role(engineer/contractor/distributor/admin), name, phone |

Rules: only `admin` can set `status=approved` (final approval before publishing).
Distributors write only to rows where `owner_user_id == their id`.
Realtime: subscribe to `approvals`, `prices`, `ads` from app and web.
