-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 05_verify.sql
-- =====================================================
SET LINESIZE 200
SET PAGESIZE 100
COLUMN name                 FORMAT A34
COLUMN username             FORMAT A20
COLUMN default_tablespace   FORMAT A20
COLUMN temporary_tablespace FORMAT A20
COLUMN tablespace_name      FORMAT A18
SPOOL verify_output.txt

ALTER SESSION SET CONTAINER = monday_28026_turinimana_exa_db;
SHOW CON_NAME;
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

-- 1. The PDB exists and is open
SELECT name, open_mode FROM v$pdbs;

-- 2. Admin user's default and temporary tablespaces
SELECT username, default_tablespace, temporary_tablespace
FROM   dba_users WHERE username = 'TURINIMANA_ADMIN';

-- 3. Each tablespace: size, autoextend, maximum size
SELECT tablespace_name, bytes/1024/1024 AS size_mb,
       autoextensible AS autoextend, maxbytes/1024/1024 AS max_mb
FROM   dba_data_files WHERE tablespace_name LIKE 'EXAMSECURE%'
UNION ALL
SELECT tablespace_name, bytes/1024/1024, autoextensible, maxbytes/1024/1024
FROM   dba_temp_files WHERE tablespace_name LIKE 'EXAMSECURE%'
ORDER  BY 1;

-- 4. Archive log mode (a CDB-level setting)
SELECT name, log_mode FROM v$database;

SPOOL OFF
