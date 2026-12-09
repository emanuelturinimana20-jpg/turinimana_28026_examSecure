# =====================================================
# Name: Turinimana Emanuel          Student ID: 28026
# Group: monday                 Project: ExamSecure
# Script: test_innovation_dashboard.py
# =====================================================
import os
import sys
import types
import unittest
from pathlib import Path
from unittest.mock import patch


INNOVATION_DIR = Path(__file__).resolve().parents[1] / "innovation"
sys.path.insert(0, str(INNOVATION_DIR))

from oracle_dashboard import (  # noqa: E402
    EXPECTED_PDB,
    DashboardError,
    _connection_settings,
    load_dashboard,
    _read_frame,
)


class DashboardConfigurationTests(unittest.TestCase):
    def test_requires_local_credentials(self):
        with patch.dict(os.environ, {}, clear=True):
            with self.assertRaisesRegex(DashboardError, "DB_USER, DB_PASSWORD"):
                _connection_settings()

    def test_rejects_another_service_name(self):
        with patch.dict(
            os.environ,
            {
                "DB_USER": "EXAMSECURE_RO",
                "DB_PASSWORD": "not-a-real-password",
                "DB_SERVICE_NAME": "FREEPDB1",
            },
            clear=True,
        ):
            with self.assertRaisesRegex(DashboardError, "project PDB"):
                _connection_settings()

    def test_uses_project_pdb_and_local_host_defaults(self):
        with patch.dict(
            os.environ,
            {
                "DB_USER": "EXAMSECURE_RO",
                "DB_PASSWORD": "not-a-real-password",
            },
            clear=True,
        ):
            settings = _connection_settings()

        self.assertEqual(settings["service_name"].upper(), EXPECTED_PDB)
        self.assertEqual(settings["host"], "127.0.0.1")
        self.assertEqual(settings["port"], 1521)


class DashboardQueryTests(unittest.TestCase):
    def test_frame_uses_cursor_columns_and_bound_parameters(self):
        class FakeCursor:
            description = (("SCHOOL_NAME",), ("RECORD_COUNT",))

            def __init__(self):
                self.executed = None

            def execute(self, sql, parameters):
                self.executed = (sql, parameters)

            def fetchall(self):
                return [("GP", 423)]

            def close(self):
                pass

        class FakeConnection:
            def __init__(self):
                self.fake_cursor = FakeCursor()

            def cursor(self):
                return self.fake_cursor

        connection = FakeConnection()
        frame = _read_frame(
            connection,
            "SELECT school_name, record_count FROM schools WHERE school_name = :name",
            {"name": "GP"},
        )

        self.assertEqual(list(frame.columns), ["school_name", "record_count"])
        self.assertEqual(
            frame.iloc[0].to_dict(),
            {"school_name": "GP", "record_count": 423},
        )
        self.assertEqual(
            connection.fake_cursor.executed[1],
            {"name": "GP"},
        )

    def test_dashboard_queries_are_read_only_selects(self):
        from oracle_dashboard import (
            AUDIT_SQL,
            RECENT_AUDIT_SQL,
            RESULTS_SQL,
            SCHOOL_SQL,
            SUMMARY_SQL,
        )

        for query in (
            SUMMARY_SQL,
            SCHOOL_SQL,
            RESULTS_SQL,
            AUDIT_SQL,
            RECENT_AUDIT_SQL,
        ):
            with self.subTest(query=query):
                self.assertTrue(query.lstrip().upper().startswith("SELECT"))
                self.assertNotIn(";", query)

    def test_refuses_to_show_data_from_another_container(self):
        class FakeCursor:
            description = (("CON_NAME",),)

            def execute(self, sql):
                self.sql = sql

            def fetchone(self):
                return ("FREEPDB1",)

            def close(self):
                pass

        class FakeConnection:
            def cursor(self):
                return FakeCursor()

            def close(self):
                pass

        fake_driver = types.SimpleNamespace(
            Error=Exception,
            makedsn=lambda host, port, service_name: "test-dsn",
            connect=lambda **kwargs: FakeConnection(),
        )
        with (
            patch.dict(
                os.environ,
                {
                    "DB_USER": "EXAMSECURE_RO",
                    "DB_PASSWORD": "not-a-real-password",
                    "DB_SERVICE_NAME": EXPECTED_PDB,
                },
                clear=True,
            ),
            patch.dict(sys.modules, {"oracledb": fake_driver}),
        ):
            with self.assertRaisesRegex(DashboardError, "not the required project PDB"):
                load_dashboard()


if __name__ == "__main__":
    unittest.main()
