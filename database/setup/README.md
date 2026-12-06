# ExamSecure - Phase III Database Setup

**Course:** INSY 8311 - Database Development with PL/SQL  
**Student:** Turinimana Emanuel (ID 28026)  
**Group:** monday  
**Project:** ExamSecure

## Oracle PDB configuration

| Item | Value |
|---|---|
| Oracle version | Oracle AI Database 26ai Free |
| PDB name | `monday_28026_turinimana_exa_db` |
| Admin user | `turinimana_admin` |
| Data tablespace | `examsecure_data` - 100 MB, autoextend 10 MB, max 1 GB |
| Index tablespace | `examsecure_idx` - 50 MB, autoextend 10 MB, max 500 MB |
| Temporary tablespace | `examsecure_temp` - 50 MB, autoextend 10 MB, max 500 MB |
| EM Express port | 5526 |

The PDB name is 30 characters, so the project name is shortened to `exa`.
The SQL scripts use local Oracle data-file paths; adjust them if your Oracle
installation stores database files elsewhere.

## Run the scripts

Run these scripts in order as SYSDBA:

1. [`01_create_pdb.sql`](./01_create_pdb.sql) - creates, opens, and saves the PDB state.
2. [`02_create_user.sql`](./02_create_user.sql) - grants the DBA role to the PDB admin user.
3. [`03_tablespaces.sql`](./03_tablespaces.sql) - creates the data, index, and temporary tablespaces.
4. [`04_archive_log.sql`](./04_archive_log.sql) - checks the CDB archive log mode and documents the local-only steps.
5. [`05_verify.sql`](./05_verify.sql) - verifies the PDB, user, tablespaces, and archive log mode.

Before running `01_create_pdb.sql`, replace `REPLACE_WITH_STRONG_PASSWORD` with
a private, strong password. Do not commit the real password.

## Screenshots and query output

The following captures show the PDB in SQL Developer and include the desktop
date/time where visible.

### Admin user and tablespace query

![Admin user and tablespace query output](../../screenshots/admin_tablespaces.png)

### Tablespace quotas

![Admin tablespace quotas](../../screenshots/tablespace_quotas.png)

### Tablespace size and autoextend verification

![Tablespace sizes, autoextend, and maximum sizes](../../screenshots/tablespace_configuration.png)

### Tablespace datafile in the DBA panel

![PDB datafile in SQL Developer DBA panel](../../screenshots/tablespace_datafile.png)

### PDB verification output

![PDB verification query output](../../screenshots/pdb_verification_output.png)

### Archive log mode check

![Archive log mode query output](../../screenshots/archive_log_verification.png)

Archive logging is a CDB-level setting, not a PDB-level setting. The screenshot
records the local database output; enabling archive logging requires SYSDBA
access and restarting the CDB in mount mode.

## EM Express availability

EM Express was configured on HTTPS port 5526, but the local URL
`https://localhost:5526/em` returned HTTP 501 ("Not Implemented"). Therefore,
the screenshots above are SQL Developer evidence, not successful EM Express
screenshots.
