-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 04_archive_log.sql
-- =====================================================

-- Archive logging is a CDB-level setting, not a PDB-level one.
-- All PDBs share one set of redo logs, and redo is generated and
-- archived by the single CDB instance, so ARCHIVELOG mode is
-- a property of the whole CDB. Changing it needs SYSDBA access
-- and a restart (mount state) of the entire CDB, not one PDB.

-- Check the current archive log mode
ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT name, log_mode FROM v$database;

-- LOCAL INSTALLATION ONLY: do not run on the shared lab server.
-- Run the following in SQL*Plus (Administrator Command Prompt):
--   set ORACLE_SID=FREE
--   sqlplus / as sysdba
--
--   SHUTDOWN IMMEDIATE;
--   STARTUP MOUNT;
--   ALTER DATABASE ARCHIVELOG;
--   ALTER DATABASE OPEN;
--   SELECT name, log_mode FROM v$database;
--   SELECT name, open_mode FROM v$pdbs;
