# Active Directory Administration — PowerShell

PowerShell automation for Active Directory administration. School project (Collège de Maisonneuve, DEC in IT Infrastructure and Network Security).

## What it does

- Creates 202 user accounts in 17 organizational units from a CSV file
- Creates security groups and assigns users to them
- Generates a report for the 19 coordinators

## Files

- `creationTP1-merrouchi.ps1` — creates users, groups and OUs from the CSV
- `rapportTP1-merrouchi.ps1` — generates the coordinators report

## Usage

Prerequisites: Windows Server 2022, domain `test.local`, ActiveDirectory module, administrator rights.

```powershell
.\creationTP1-merrouchi.ps1
.\rapportTP1-merrouchi.ps1
```

Edit the CSV path, the domain name and the root OU at the top of the script before running it.

## Notes

- The source CSV (`enseignantsTP.csv`) is **not** included: it contains real personal data. The script expects a CSV with the columns used in the lab (first name, last name, employee number, department, phone extension, birth year/month).
- Passwords are generated from a documented lab pattern and users must change their password at first logon (`ChangePasswordAtLogon`). This is a school lab pattern, not a production password policy.
