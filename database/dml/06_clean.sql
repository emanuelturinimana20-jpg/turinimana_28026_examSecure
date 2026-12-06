-- =====================================================
-- Name: Turinimana Emanuel          Student ID: 28026
-- Group: monday                 Project: ExamSecure
-- Script: 06_clean.sql
-- =====================================================
-- Run after importing the headered semicolon-delimited CSV into STG_EXAM_DATA.
-- Every stage column remains VARCHAR2 so import itself cannot reject bad types.

SET SERVEROUTPUT ON

SHOW CON_NAME
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

DECLARE
  v_rows PLS_INTEGER;
  v_invalid PLS_INTEGER;
BEGIN
  UPDATE stg_exam_data
  SET school = TRIM(school), sex = TRIM(sex), age = TRIM(age),
      address = TRIM(address), famsize = TRIM(famsize), pstatus = TRIM(pstatus),
      medu = TRIM(medu), fedu = TRIM(fedu), mjob = TRIM(mjob), fjob = TRIM(fjob),
      reason = TRIM(reason), guardian = TRIM(guardian),
      traveltime = TRIM(traveltime), studytime = TRIM(studytime),
      failures = TRIM(failures), schoolsup = TRIM(schoolsup),
      famsup = TRIM(famsup), paid = TRIM(paid), activities = TRIM(activities),
      nursery = TRIM(nursery), higher = TRIM(higher), internet = TRIM(internet),
      romantic = TRIM(romantic), famrel = TRIM(famrel), freetime = TRIM(freetime),
      goout = TRIM(goout), dalc = TRIM(dalc), walc = TRIM(walc),
      health = TRIM(health), absences = TRIM(absences),
      g1 = TRIM(g1), g2 = TRIM(g2), g3 = TRIM(g3)
  WHERE NVL(school, CHR(1)) <> NVL(TRIM(school), CHR(1))
     OR NVL(sex, CHR(1)) <> NVL(TRIM(sex), CHR(1))
     OR NVL(age, CHR(1)) <> NVL(TRIM(age), CHR(1))
     OR NVL(address, CHR(1)) <> NVL(TRIM(address), CHR(1))
     OR NVL(famsize, CHR(1)) <> NVL(TRIM(famsize), CHR(1))
     OR NVL(pstatus, CHR(1)) <> NVL(TRIM(pstatus), CHR(1))
     OR NVL(medu, CHR(1)) <> NVL(TRIM(medu), CHR(1))
     OR NVL(fedu, CHR(1)) <> NVL(TRIM(fedu), CHR(1))
     OR NVL(mjob, CHR(1)) <> NVL(TRIM(mjob), CHR(1))
     OR NVL(fjob, CHR(1)) <> NVL(TRIM(fjob), CHR(1))
     OR NVL(reason, CHR(1)) <> NVL(TRIM(reason), CHR(1))
     OR NVL(guardian, CHR(1)) <> NVL(TRIM(guardian), CHR(1))
     OR NVL(traveltime, CHR(1)) <> NVL(TRIM(traveltime), CHR(1))
     OR NVL(studytime, CHR(1)) <> NVL(TRIM(studytime), CHR(1))
     OR NVL(failures, CHR(1)) <> NVL(TRIM(failures), CHR(1))
     OR NVL(schoolsup, CHR(1)) <> NVL(TRIM(schoolsup), CHR(1))
     OR NVL(famsup, CHR(1)) <> NVL(TRIM(famsup), CHR(1))
     OR NVL(paid, CHR(1)) <> NVL(TRIM(paid), CHR(1))
     OR NVL(activities, CHR(1)) <> NVL(TRIM(activities), CHR(1))
     OR NVL(nursery, CHR(1)) <> NVL(TRIM(nursery), CHR(1))
     OR NVL(higher, CHR(1)) <> NVL(TRIM(higher), CHR(1))
     OR NVL(internet, CHR(1)) <> NVL(TRIM(internet), CHR(1))
     OR NVL(romantic, CHR(1)) <> NVL(TRIM(romantic), CHR(1))
     OR NVL(famrel, CHR(1)) <> NVL(TRIM(famrel), CHR(1))
     OR NVL(freetime, CHR(1)) <> NVL(TRIM(freetime), CHR(1))
     OR NVL(goout, CHR(1)) <> NVL(TRIM(goout), CHR(1))
     OR NVL(dalc, CHR(1)) <> NVL(TRIM(dalc), CHR(1))
     OR NVL(walc, CHR(1)) <> NVL(TRIM(walc), CHR(1))
     OR NVL(health, CHR(1)) <> NVL(TRIM(health), CHR(1))
     OR NVL(absences, CHR(1)) <> NVL(TRIM(absences), CHR(1))
     OR NVL(g1, CHR(1)) <> NVL(TRIM(g1), CHR(1))
     OR NVL(g2, CHR(1)) <> NVL(TRIM(g2), CHR(1))
     OR NVL(g3, CHR(1)) <> NVL(TRIM(g3), CHR(1));
  v_rows := SQL%ROWCOUNT;
  INSERT INTO load_audit (step_name, rows_affected)
  VALUES ('Trimmed staging text values', v_rows);
  DBMS_OUTPUT.PUT_LINE('Rows changed by trimming: ' || v_rows);

  UPDATE stg_exam_data
  SET school = UPPER(school), sex = UPPER(sex), address = UPPER(address),
      famsize = UPPER(famsize), pstatus = UPPER(pstatus),
      mjob = LOWER(mjob), fjob = LOWER(fjob), reason = LOWER(reason),
      guardian = LOWER(guardian), schoolsup = LOWER(schoolsup),
      famsup = LOWER(famsup), paid = LOWER(paid), activities = LOWER(activities),
      nursery = LOWER(nursery), higher = LOWER(higher), internet = LOWER(internet),
      romantic = LOWER(romantic)
  WHERE school <> UPPER(school) OR sex <> UPPER(sex)
     OR address <> UPPER(address) OR famsize <> UPPER(famsize)
     OR pstatus <> UPPER(pstatus) OR mjob <> LOWER(mjob)
     OR fjob <> LOWER(fjob) OR reason <> LOWER(reason)
     OR guardian <> LOWER(guardian) OR schoolsup <> LOWER(schoolsup)
     OR famsup <> LOWER(famsup) OR paid <> LOWER(paid)
     OR activities <> LOWER(activities) OR nursery <> LOWER(nursery)
     OR higher <> LOWER(higher) OR internet <> LOWER(internet)
     OR romantic <> LOWER(romantic);
  v_rows := SQL%ROWCOUNT;
  INSERT INTO load_audit (step_name, rows_affected)
  VALUES ('Normalized code and category casing', v_rows);
  DBMS_OUTPUT.PUT_LINE('Rows changed by case normalization: ' || v_rows);

  UPDATE stg_exam_data
  SET school = CASE LOWER(school)
                 WHEN 'gabriel pereira' THEN 'GP'
                 WHEN 'mousinho da silveira' THEN 'MS'
                 ELSE school
               END,
      sex = CASE LOWER(sex) WHEN 'female' THEN 'F' WHEN 'male' THEN 'M' ELSE sex END,
      address = CASE LOWER(address) WHEN 'urban' THEN 'U' WHEN 'rural' THEN 'R' ELSE address END,
      famsize = CASE LOWER(famsize)
                  WHEN 'less or equal to 3' THEN 'LE3'
                  WHEN '<=3' THEN 'LE3'
                  WHEN 'greater than 3' THEN 'GT3'
                  WHEN '>3' THEN 'GT3'
                  ELSE famsize
                END,
      pstatus = CASE LOWER(pstatus)
                  WHEN 'together' THEN 'T'
                  WHEN 'apart' THEN 'A'
                  ELSE pstatus
                END,
      mjob = CASE LOWER(mjob)
               WHEN 'health care' THEN 'health'
               WHEN 'healthcare' THEN 'health'
               WHEN 'service' THEN 'services'
               WHEN 'civil services' THEN 'services'
               WHEN 'at home' THEN 'at_home'
               WHEN 'at-home' THEN 'at_home'
               ELSE mjob
             END,
      fjob = CASE LOWER(fjob)
               WHEN 'health care' THEN 'health'
               WHEN 'healthcare' THEN 'health'
               WHEN 'service' THEN 'services'
               WHEN 'civil services' THEN 'services'
               WHEN 'at home' THEN 'at_home'
               WHEN 'at-home' THEN 'at_home'
               ELSE fjob
             END
  WHERE LOWER(school) IN ('gabriel pereira', 'mousinho da silveira')
     OR LOWER(sex) IN ('female', 'male')
     OR LOWER(address) IN ('urban', 'rural')
     OR LOWER(famsize) IN ('less or equal to 3', '<=3', 'greater than 3', '>3')
     OR LOWER(pstatus) IN ('together', 'apart')
     OR LOWER(mjob) IN ('health care', 'healthcare', 'service', 'civil services', 'at home', 'at-home')
     OR LOWER(fjob) IN ('health care', 'healthcare', 'service', 'civil services', 'at home', 'at-home');
  v_rows := SQL%ROWCOUNT;
  INSERT INTO load_audit (step_name, rows_affected)
  VALUES ('Normalized known spelling variants', v_rows);
  DBMS_OUTPUT.PUT_LINE('Rows changed by spelling normalization: ' || v_rows);

  DELETE FROM stg_exam_data s
  WHERE s.stage_id IN (
    SELECT stage_id
    FROM (
      SELECT stage_id,
             ROW_NUMBER() OVER (
               PARTITION BY school, sex, age, address, famsize, pstatus,
                 medu, fedu, mjob, fjob, reason, guardian, traveltime,
                 studytime, failures, schoolsup, famsup, paid, activities,
                 nursery, higher, internet, romantic, famrel, freetime,
                 goout, dalc, walc, health, absences, g1, g2, g3
               ORDER BY stage_id
             ) AS duplicate_number
      FROM stg_exam_data
    )
    WHERE duplicate_number > 1
  );
  v_rows := SQL%ROWCOUNT;
  INSERT INTO load_audit (step_name, rows_affected)
  VALUES ('Removed exact duplicate source rows', v_rows);
  DBMS_OUTPUT.PUT_LINE('Exact duplicate rows removed: ' || v_rows);

  SELECT COUNT(*) INTO v_invalid
  FROM stg_exam_data
  WHERE school IS NULL OR sex IS NULL OR age IS NULL OR address IS NULL
     OR famsize IS NULL OR pstatus IS NULL OR medu IS NULL OR fedu IS NULL
     OR mjob IS NULL OR fjob IS NULL OR traveltime IS NULL OR studytime IS NULL
     OR failures IS NULL OR absences IS NULL OR g1 IS NULL OR g2 IS NULL OR g3 IS NULL
     OR school NOT IN ('GP', 'MS')
     OR sex NOT IN ('F', 'M')
     OR address NOT IN ('U', 'R')
     OR famsize NOT IN ('LE3', 'GT3')
     OR pstatus NOT IN ('A', 'T')
     OR mjob NOT IN ('teacher', 'health', 'services', 'at_home', 'other')
     OR fjob NOT IN ('teacher', 'health', 'services', 'at_home', 'other')
     OR schoolsup NOT IN ('yes', 'no') OR famsup NOT IN ('yes', 'no')
     OR paid NOT IN ('yes', 'no') OR activities NOT IN ('yes', 'no')
     OR nursery NOT IN ('yes', 'no') OR higher NOT IN ('yes', 'no')
     OR internet NOT IN ('yes', 'no') OR romantic NOT IN ('yes', 'no')
     OR NOT REGEXP_LIKE(age, '^[0-9]+$')
     OR NOT REGEXP_LIKE(medu, '^[0-9]+$')
     OR NOT REGEXP_LIKE(fedu, '^[0-9]+$')
     OR NOT REGEXP_LIKE(traveltime, '^[0-9]+$')
     OR NOT REGEXP_LIKE(studytime, '^[0-9]+$')
     OR NOT REGEXP_LIKE(failures, '^[0-9]+$')
     OR NOT REGEXP_LIKE(absences, '^[0-9]+$')
     OR NOT REGEXP_LIKE(g1, '^[0-9]+$')
     OR NOT REGEXP_LIKE(g2, '^[0-9]+$')
     OR NOT REGEXP_LIKE(g3, '^[0-9]+$');
  DBMS_OUTPUT.PUT_LINE('Rows with invalid required source values: ' || v_invalid);
  IF v_invalid > 0 THEN
    RAISE_APPLICATION_ERROR(-20041,
      'Invalid source rows remain in STG_EXAM_DATA; inspect and correct them before loading.');
  END IF;

  SELECT COUNT(*) INTO v_invalid
  FROM stg_exam_data
  WHERE TO_NUMBER(age) NOT BETWEEN 15 AND 22
     OR TO_NUMBER(medu) NOT BETWEEN 0 AND 4
     OR TO_NUMBER(fedu) NOT BETWEEN 0 AND 4
     OR TO_NUMBER(traveltime) NOT BETWEEN 1 AND 4
     OR TO_NUMBER(studytime) NOT BETWEEN 1 AND 4
     OR TO_NUMBER(failures) NOT BETWEEN 0 AND 3
     OR TO_NUMBER(absences) NOT BETWEEN 0 AND 93
     OR TO_NUMBER(g1) NOT BETWEEN 0 AND 20
     OR TO_NUMBER(g2) NOT BETWEEN 0 AND 20
     OR TO_NUMBER(g3) NOT BETWEEN 0 AND 20;
  DBMS_OUTPUT.PUT_LINE('Rows outside target numeric ranges: ' || v_invalid);
  IF v_invalid > 0 THEN
    RAISE_APPLICATION_ERROR(-20042,
      'Numeric values are outside target constraints; correct STG_EXAM_DATA before loading.');
  END IF;

  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END;
/

SELECT step_name, rows_affected, recorded_at
FROM load_audit
ORDER BY audit_id;
