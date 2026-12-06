-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 01_create_pdb.sql
-- =====================================================

-- Confirm you are in the root container (should show CDB$ROOT)
SHOW CON_NAME;

-- Find the seed PDB's file folder (used in FILE_NAME_CONVERT)
SELECT name FROM v$datafile WHERE con_id = 2;

-- PDB name: group_studentid_firstname_project_db (30 characters;
-- the project name is shortened to "exa" to fit the limit)
CREATE PLUGGABLE DATABASE monday_28026_turinimana_exa_db
  ADMIN USER turinimana_admin IDENTIFIED BY "REPLACE_WITH_STRONG_PASSWORD"
  FILE_NAME_CONVERT = ('C:\APP\HP\PRODUCT\26AI\ORADATA\FREE\PDBSEED\',
                       'C:\APP\HP\PRODUCT\26AI\ORADATA\FREE\MONDAY_28026_TURINIMANA_EXA_DB\');

-- Open the PDB and save its state so it opens after a restart
ALTER PLUGGABLE DATABASE monday_28026_turinimana_exa_db OPEN;
ALTER PLUGGABLE DATABASE monday_28026_turinimana_exa_db SAVE STATE;

-- Verify: the PDB exists and is open, and its state is saved
SELECT name, open_mode FROM v$pdbs;
SELECT con_name, state FROM dba_pdb_saved_states;
