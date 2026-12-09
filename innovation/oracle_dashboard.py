# =====================================================
# Name: Turinimana Emanuel          Student ID: 28026
# Group: monday                 Project: ExamSecure
# Script: oracle_dashboard.py
# =====================================================
import os
from contextlib import closing

import pandas as pd


EXPECTED_PDB = "MONDAY_28026_TURINIMANA_EXA_DB"
OWNER = "TURINIMANA_ADMIN"

SUMMARY_SQL = f"""
    SELECT COUNT(*) AS record_count,
           ROUND(AVG(r.g3), 2) AS average_final_grade,
           ROUND(100 * AVG(CASE WHEN r.g3 >= 10 THEN 1 ELSE 0 END), 1)
               AS pass_rate
    FROM {OWNER}.student s
    JOIN {OWNER}.result r ON r.record_id = s.record_id
"""

SCHOOL_SQL = f"""
    SELECT sch.school_code,
           sch.school_name,
           COUNT(r.result_id) AS result_count,
           ROUND(AVG(r.g3), 2) AS average_final_grade,
           SUM(CASE WHEN r.g3 >= 10 THEN 1 ELSE 0 END) AS passing_count
    FROM {OWNER}.school sch
    JOIN {OWNER}.student s ON s.school_code = sch.school_code
    JOIN {OWNER}.result r ON r.record_id = s.record_id
    GROUP BY sch.school_code, sch.school_name
    ORDER BY sch.school_code
"""

RESULTS_SQL = f"""
    SELECT s.record_id,
           sch.school_name,
           s.sex,
           s.age,
           r.g1,
           r.g2,
           r.g3 AS final_grade
    FROM {OWNER}.student s
    JOIN {OWNER}.school sch ON sch.school_code = s.school_code
    JOIN {OWNER}.result r ON r.record_id = s.record_id
    WHERE (:school_name IS NULL OR sch.school_name = :school_name)
      AND s.age BETWEEN :min_age AND :max_age
    ORDER BY s.record_id
"""

AUDIT_SQL = f"""
    SELECT table_name,
           operation,
           result,
           COUNT(*) AS attempts
    FROM {OWNER}.examsecure_audit_log
    GROUP BY table_name, operation, result
    ORDER BY table_name, operation, result
"""

RECENT_AUDIT_SQL = f"""
    SELECT audit_id,
           database_user,
           TO_CHAR(event_time, 'YYYY-MM-DD HH24:MI:SS TZH:TZM') AS event_time,
           table_name,
           operation,
           result,
           rows_seen,
           details
    FROM {OWNER}.examsecure_audit_log
    ORDER BY audit_id DESC
    FETCH FIRST 25 ROWS ONLY
"""


class DashboardError(RuntimeError):
    """Raised when the Oracle connection or a dashboard query fails."""


def _connection_settings():
    required = ("DB_USER", "DB_PASSWORD")
    missing = [key for key in required if not os.environ.get(key)]
    if missing:
        raise DashboardError(
            "Set the local environment variables " + ", ".join(missing) + "."
        )

    host = os.environ.get("DB_HOST", "127.0.0.1").strip()
    service_name = os.environ.get(
        "DB_SERVICE_NAME", "monday_28026_turinimana_exa_db"
    ).strip()
    try:
        port = int(os.environ.get("DB_PORT", "1521"))
    except ValueError as exc:
        raise DashboardError("DB_PORT must be a number.") from exc

    if not host or not service_name or not 1 <= port <= 65535:
        raise DashboardError("Set a valid DB_HOST, DB_PORT, and DB_SERVICE_NAME.")
    if service_name.upper() != EXPECTED_PDB:
        raise DashboardError(
            "DB_SERVICE_NAME must identify the project PDB "
            f"{EXPECTED_PDB.lower()}."
        )

    return {
        "user": os.environ["DB_USER"],
        "password": os.environ["DB_PASSWORD"],
        "host": host,
        "port": port,
        "service_name": service_name,
    }


def _read_frame(connection, sql, parameters=None):
    with closing(connection.cursor()) as cursor:
        cursor.execute(sql, parameters or {})
        columns = [column[0].lower() for column in cursor.description]
        return pd.DataFrame(cursor.fetchall(), columns=columns)


def load_dashboard():
    try:
        import oracledb
    except ImportError as exc:
        raise DashboardError(
            "The Oracle driver is missing. Install innovation/requirements.txt."
        ) from exc

    settings = _connection_settings()
    dsn = oracledb.makedsn(
        settings["host"],
        settings["port"],
        service_name=settings["service_name"],
    )

    try:
        with closing(
            oracledb.connect(
                user=settings["user"],
                password=settings["password"],
                dsn=dsn,
            )
        ) as connection:
            with closing(connection.cursor()) as cursor:
                cursor.execute("SELECT SYS_CONTEXT('USERENV', 'CON_NAME') FROM dual")
                pdb_name = cursor.fetchone()[0]

            if pdb_name.upper() != EXPECTED_PDB:
                raise DashboardError(
                    f"Connected to {pdb_name}, not the required project PDB "
                    f"{EXPECTED_PDB.lower()}."
                )

            with closing(connection.cursor()) as cursor:
                cursor.execute(SUMMARY_SQL)
                columns = [column[0].lower() for column in cursor.description]
                summary = dict(zip(columns, cursor.fetchone()))

            schools = _read_frame(connection, SCHOOL_SQL)
            results = _read_frame(
                connection,
                RESULTS_SQL,
                {"school_name": None, "min_age": 0, "max_age": 100},
            )
            audit_summary = _read_frame(connection, AUDIT_SQL)
            recent_audit = _read_frame(connection, RECENT_AUDIT_SQL)

    except DashboardError:
        raise
    except oracledb.Error as exc:
        error = exc.args[0] if exc.args else exc
        message = getattr(error, "message", str(error)).strip()
        raise DashboardError(f"Oracle returned an error: {message}") from exc

    return {
        "pdb_name": pdb_name,
        "summary": summary,
        "schools": schools,
        "results": results,
        "audit_summary": audit_summary,
        "recent_audit": recent_audit,
    }
