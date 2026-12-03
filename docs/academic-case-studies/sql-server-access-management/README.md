# SQL Server Access Management — Active Directory and least privilege

Academic project · 420-4R1 · May 2026 · Collège de Maisonneuve

The completed BoutiqueXcel lab documents a Windows domain controller and a domain-joined SQL Server 2019 server. Four Windows AD groups and a separate SQL application login were mapped to database principals across three schemas: Catalogue, Ventes and RH. Permissions use views, stored procedures, GRANT, DENY and a database owner role.

```mermaid
flowchart LR
 AD[Active Directory] --> G[Four Windows security groups]
 G --> SQL[SQL Server 2019]
 APP[Application SQL login] --> SQL
 SQL --> C[Catalogue]
 SQL --> V[Ventes]
 SQL --> R[RH]
```

Five original validation files dated May 24, 2026 record seven checks each. Their headers identify the tested principal as sa; the role names follow the filenames and test plan, not independently verified session identity. No new tests were executed.

- [Original permissions excerpt](scripts/04_permissions_excerpt.sql)
- [35 historical authorization outcomes](evidence/validation-matrix.md)
- [Technical notes and limitations](docs/technical-notes.md)

Only sanitized statements and summaries are published. The instructor-supplied schema, provisioning scripts containing credentials, raw reports and row-level personal data are omitted. Use an authorized isolated lab. Portfolio documentation AI-assisted.