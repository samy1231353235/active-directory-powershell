# Active Directory Automation — PowerShell

Academic lab · Collège de Maisonneuve · 2026

Automates account provisioning, organizational units, security-group membership, account expiration and coordinator reporting.

## Historical lab results
- 202 accounts across 17 organizational units.
- 19 coordinators reported.
- Department groups and account expiration checks.

These figures describe the original academic exercise, not a fresh execution of the revised script.

## Workflow
```mermaid
flowchart LR
 A[CSV input] --> B[Validate records] --> C[Create OUs and groups] --> D[Provision accounts] --> E[Assign memberships and expiration] --> F[Verify and report]
```

## Files
- `creationTP1-merrouchi.ps1`: provisioning and verification.
- `rapportTP1-merrouchi.ps1`: coordinator report.
- `examples/enseignants.example.csv`: synthetic sample only.

## Safe lab usage
Requires Windows Server, ActiveDirectory PowerShell module and delegated permissions in an isolated `test.local` domain. The report uses C:\temp; create that directory if needed.

```powershell
# Validate the synthetic input without modifying AD:
.\creationTP1-merrouchi.ps1 -CsvPath .\examples\enseignants.example.csv
# Only in an authorized isolated lab:
.\creationTP1-merrouchi.ps1 -CsvPath .\examples\enseignants.example.csv -Apply
```

The December 2026 portfolio revision replaces predictable passwords with cryptographically generated passwords. New accounts remain disabled until an administrator sets a unique temporary password and enables them through an approved process. No passwords are printed or saved. Existing account memberships and expiry dates may change when Apply is supplied; use a clean lab and review inputs.

Keep reports local: they may contain personal data. The original CSV is not distributed. The old password formula may remain in history; never reuse credentials derived from it.

The revised script has not been executed against an AD domain. It is not production-grade provisioning. Portfolio documentation and safety revisions prepared with AI assistance.

## Related academic case studies

Additional independent labs, documented separately from this repository's original project:

- [Splunk — Active Directory Audit and Windows Monitoring](https://github.com/samy1231353235/splunk-active-directory-monitoring)
- [SQL Server — AD-based access management](docs/academic-case-studies/sql-server-access-management/README.md)

## Validation

The PowerShell parser and the synthetic CSV preview can be run offline without an Active Directory connection. The historical SQL results still require revalidation under the actual test principals. See [security notes](SECURITY.md).
