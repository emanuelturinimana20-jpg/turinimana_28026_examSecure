# Phase VI - SQL Trace and TKPROF

Run both scripts in the `monday_28026_turinimana_exa_db` PDB as
`TURINIMANA_ADMIN`. Each script sets a distinct `TRACEFILE_IDENTIFIER`
(`EXAMSECURE_T1` or `EXAMSECURE_T2`) before tracing, so each workload is
written to its own trace file even when SQL Developer reuses a database
session. The scripts print the Oracle session SID and trace-file path; verify
that the two paths contain their corresponding identifiers and differ.

1. Connect as `TURINIMANA_ADMIN` to the project PDB, then run
   `01_trace_index_lookup.sql`. It traces a single result lookup.
2. Record the `Default Trace File` path printed at the end.
3. Run `02_trace_school_summary.sql` (it sets its own trace identifier and
   traces the school summary).
4. Record its trace-file path.
5. Confirm the two trace-file paths differ and contain `EXAMSECURE_T1` and
   `EXAMSECURE_T2`, respectively. If not, do not treat them as separate traces.
6. On the Oracle database host, format each trace file with TKPROF:

   ```text
   tkprof <transaction-1-trace-file> trace/phase6_transaction1.prf sys=no sort=exeela,fchela
   tkprof <transaction-2-trace-file> trace/phase6_transaction2.prf sys=no sort=exeela,fchela
   ```

   Use the host shell's normal quoting for paths that contain spaces. Keep the
   original trace files outside Git if they contain environment details; commit
   the two TKPROF reports after reviewing and redacting any sensitive values.

7. Compare the parse, execute, and fetch counts and elapsed/CPU times for the
   main SQL statements in both reports. The first workload is a point lookup;
   the second joins and aggregates the student and result rows. Record the
   actual TKPROF values and any tuning conclusion in
   [`docs/phase6_report.md`](../docs/phase6_report.md).

If `V$DIAG_INFO` is not visible to the project schema, ask the PDB DBA to grant
the minimum required diagnostic-view access (for example, SELECT on
`SYS.V_$DIAG_INFO`) or retrieve the session's default trace-file path for you.
Do not copy fabricated TKPROF output into this folder.
