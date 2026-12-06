-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 02_create_user.sql
-- Purpose: PDB admin user turinimana_admin with the DBA role
-- =====================================================

-- The user turinimana_admin is created by the ADMIN USER clause
-- of CREATE PLUGGABLE DATABASE in 01_create_pdb.sql. Replace the
-- password placeholder there with a private strong password.
-- For reference, the equivalent statement inside the PDB would be:
--   CREATE USER turinimana_admin IDENTIFIED BY "REPLACE_WITH_STRONG_PASSWORD";

-- Work inside the PDB, not the CDB root
ALTER SESSION SET CONTAINER = monday_28026_turinimana_exa_db;
SHOW CON_NAME;

-- Grant the DBA role inside the PDB
GRANT DBA TO turinimana_admin;

-- Confirm the user exists and holds the DBA role
SELECT username, account_status
FROM   dba_users
WHERE  username = 'TURINIMANA_ADMIN';

SELECT grantee, granted_role
FROM   dba_role_privs
WHERE  grantee = 'TURINIMANA_ADMIN';

-- Connection check (run after reconnecting as turinimana_admin
-- with service name monday_28026_turinimana_exa_db):
--   SHOW USER;
--   SHOW CON_NAME;
--   SELECT * FROM session_roles WHERE role = 'DBA';
