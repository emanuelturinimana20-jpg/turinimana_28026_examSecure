-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 03_tablespaces.sql
-- =====================================================

-- Work inside the PDB
ALTER SESSION SET CONTAINER = monday_28026_turinimana_exa_db;
SHOW CON_NAME;

-- Data tablespace: 100M, autoextend 10M, max 1G
CREATE TABLESPACE examsecure_data
  DATAFILE 'C:\APP\HP\PRODUCT\26AI\ORADATA\FREE\MONDAY_28026_TURINIMANA_EXA_DB\examsecure_data01.dbf'
  SIZE 100M AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

-- Index tablespace: 50M, autoextend 10M, max 500M
CREATE TABLESPACE examsecure_idx
  DATAFILE 'C:\APP\HP\PRODUCT\26AI\ORADATA\FREE\MONDAY_28026_TURINIMANA_EXA_DB\examsecure_idx01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Temporary tablespace: 50M, autoextend 10M, max 500M
CREATE TEMPORARY TABLESPACE examsecure_temp
  TEMPFILE 'C:\APP\HP\PRODUCT\26AI\ORADATA\FREE\MONDAY_28026_TURINIMANA_EXA_DB\examsecure_temp01.dbf'
  SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Defaults and unlimited quotas for the admin user
ALTER USER turinimana_admin
  DEFAULT TABLESPACE examsecure_data
  TEMPORARY TABLESPACE examsecure_temp
  QUOTA UNLIMITED ON examsecure_data
  QUOTA UNLIMITED ON examsecure_idx;

-- Verify
SELECT username, default_tablespace, temporary_tablespace
FROM   dba_users WHERE username = 'TURINIMANA_ADMIN';

SELECT tablespace_name, max_bytes
FROM   dba_ts_quotas WHERE username = 'TURINIMANA_ADMIN';
