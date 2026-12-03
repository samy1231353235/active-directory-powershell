# Design and limitations

- AD groups centralize Windows access membership. Sales receives views and an order procedure; managers receive catalogue DML and stock updates.
- HR receives SELECT, INSERT and UPDATE, not an explicit DELETE denial in its own schema.
- DBA receives db_owner in this teaching lab, not a least-privilege production model.
- The report suggests the application can execute the order procedure; the final permissions and T5 output instead show denial. This case study follows those recorded results.
- The order-detail view includes customer email; do not assume it anonymizes personal data.
- DENY has exceptions; do not claim it always overrides GRANT.
- Revalidate effective login and user identity within every test context; historical headers report sa.
- Plaintext credentials in the original scripts are excluded. Rotate any that are still used.
