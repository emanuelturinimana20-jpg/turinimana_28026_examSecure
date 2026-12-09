# ExamSecure Live Dashboard

**Student:** Turinimana Emanuel (ID 28026)

**Group:** monday

**Project PDB:** `monday_28026_turinimana_exa_db`

## What it does

This Streamlit dashboard is designed to connect to the ExamSecure Oracle PDB
using `python-oracledb` in thin mode. It displays the loaded student-performance
record count, average final grade, pass rate (G3 >= 10/20), school summaries,
filterable source records, and recent Phase VI policy-audit events. It reads
the current database each time the page loads or the refresh button is used;
it does not use a mock dataset or write to Oracle.

The source is historical Portuguese student-performance data. `record_id`
identifies an imported source row, not a real student. There are no exam
dates, attendance events, or live cheating detections in this dataset, so the
dashboard does not claim to monitor those events.

## Tools

- Python 3.10 or later
- Streamlit (`streamlit` package)
- pandas
- Oracle Database Python Driver (`oracledb`, thin mode)
- Oracle Database listener reachable from the computer running Streamlit

The dependency ranges are listed in `requirements.txt`. To record the exact
installed versions for a demonstration, run:

```powershell
python --version
python -m pip show streamlit pandas oracledb
```

The local development environment currently reports Python 3.14.6,
Streamlit 1.61.1, pandas 3.0.5, and python-oracledb 3.4.2.

## Database access

Use the dedicated `EXAMSECURE_RO` database account with
`EXAMSECURE_READONLY_ROLE`; do not use `TURINIMANA_ADMIN` for the dashboard.
The account needs `CREATE SESSION` and SELECT privileges on the owner tables
and `EXAMSECURE_AUDIT_LOG`, as established by the Phase VI read-only role.
Do not grant INSERT, UPDATE, DELETE, or access to the Phase VI test-date
controls to the dashboard account. The application uses only fixed SELECT
statements and binds data values; schedule rules remain enforced inside
Oracle for other callers.

Before using the account, verify its grants in SQL Developer or run the
existing `tests/phase6/03_privilege_test.sql` as that account. The password
must remain private and must never be committed.

## Install and run on Windows

Open PowerShell in this `innovation` folder. Install the dependencies:

```powershell
python -m pip install -r requirements.txt
```

Set the connection settings in that PowerShell window. Use the secure
credential prompt for your password; do not put it in a command, send it in
chat, or commit it:

```powershell
$env:DB_USER = "EXAMSECURE_RO"
$env:DB_HOST = "127.0.0.1"
$env:DB_PORT = "1521"
$env:DB_SERVICE_NAME = "monday_28026_turinimana_exa_db"
$credential = Get-Credential -UserName $env:DB_USER -Message "Oracle credentials"
$env:DB_PASSWORD = $credential.GetNetworkCredential().Password
Remove-Variable credential
```

Change `DB_HOST` if Oracle runs on another machine and use the exact service
name configured for the project PDB. The dashboard independently checks
`SYS_CONTEXT('USERENV', 'CON_NAME')` after connecting and refuses to display
data unless the active container is the named project PDB.

Run the application:

```powershell
python -m streamlit run app.py --server.address 127.0.0.1
```

Open the local URL printed by Streamlit. Select filters or use **Refresh live
data** to rerun the read-only queries. Stop the local server with `Ctrl+C`.
The environment variables last only for the current PowerShell window.

The application code and local startup have been checked, but it is not
connected to the PDB until the local credentials are set and a successful
dashboard session is captured.

## Screenshots and evidence

Capture genuine screenshots from the running dashboard after it displays
`monday_28026_turinimana_exa_db`. Save them in `innovation/screenshots/`.
Include the live KPI and school summary, the record filters/results, and the
Phase VI audit view with recent event details. Include the desktop date/time
where practical. Do not create or alter screenshots to imply a database
connection or result that did not occur.

## Limitations

This is a read-only class demonstration, not a production deployment. The
password is supplied through local process environment variables; use a
managed secret store and encrypted transport for a deployed application.
Audit events shown here are Phase VI trigger-policy attempts. Oracle
privilege errors rejected before a table trigger runs require database
auditing and will not appear in this trigger log.
