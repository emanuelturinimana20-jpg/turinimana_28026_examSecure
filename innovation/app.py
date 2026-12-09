# =====================================================
# Name: Turinimana Emanuel          Student ID: 28026
# Group: monday                 Project: ExamSecure
# Script: app.py
# =====================================================
import streamlit as st

from oracle_dashboard import DashboardError, load_dashboard


st.set_page_config(
    page_title="ExamSecure | Live Database Dashboard",
    page_icon="🔐",
    layout="wide",
)

st.title("ExamSecure")
st.subheader("Live student performance and security monitoring")
st.caption(
    "Live, read-only view of the ExamSecure Oracle PDB. "
    "Record IDs identify imported source rows, not real student identities."
)

if st.button("Refresh live data", type="primary"):
    st.rerun()

try:
    dashboard = load_dashboard()
except DashboardError as exc:
    st.error(f"Could not load live data: {exc}")
    st.info(
        "Check the local connection variables and verify that this account "
        "has EXAMSECURE_READONLY_ROLE in the project PDB."
    )
    st.stop()

st.success(f"Connected to Oracle PDB: {dashboard['pdb_name']}")

summary = dashboard["summary"]
metric_columns = st.columns(4)
metric_columns[0].metric("Student records", f"{summary['record_count']:,}")
metric_columns[1].metric(
    "Average G3",
    f"{summary['average_final_grade']:.2f}"
    if summary["average_final_grade"] is not None
    else "No results",
)
metric_columns[2].metric("Pass rate (G3 >= 10)", f"{summary['pass_rate']:.1f}%")
metric_columns[3].metric("Schools", f"{len(dashboard['schools']):,}")

st.caption(
    "The pass rate is the share of loaded final grades at or above 10/20. "
    "These are historical source records, not live exam or attendance events."
)

st.header("Results by school")
schools = dashboard["schools"]
st.dataframe(schools, use_container_width=True, hide_index=True)
if not schools.empty:
    st.bar_chart(
        schools.set_index("school_name")[["average_final_grade", "result_count"]]
    )

with st.expander("Browse source performance records", expanded=False):
    results = dashboard["results"]
    if results.empty:
        st.info("No source records are available.")
    else:
        school_options = ["All schools"] + sorted(
            results["school_name"].dropna().unique().tolist()
        )
        school = st.selectbox("School", school_options)
        ages = results["age"].dropna().astype(int)
        if ages.empty:
            min_age, max_age = 0, 100
        else:
            min_age, max_age = st.slider(
                "Age range",
                min_value=int(ages.min()),
                max_value=int(ages.max()),
                value=(int(ages.min()), int(ages.max())),
            )
        filtered = results[results["age"].between(min_age, max_age)]
        if school != "All schools":
            filtered = filtered[filtered["school_name"] == school]
        st.dataframe(
            filtered,
            use_container_width=True,
            hide_index=True,
            height=380,
        )

st.header("Phase VI audit monitoring")
audit_summary = dashboard["audit_summary"]
if audit_summary.empty:
    st.info("The audit log currently contains no records.")
else:
    denied = audit_summary.loc[audit_summary["result"] == "DENIED", "attempts"]
    denied_count = int(denied.sum()) if not denied.empty else 0
    allowed = audit_summary.loc[audit_summary["result"] == "ALLOWED", "attempts"]
    audit_columns = st.columns(3)
    audit_columns[0].metric("Denied actions", f"{denied_count:,}")
    audit_columns[1].metric(
        "Allowed actions", f"{int(allowed.sum()) if not allowed.empty else 0:,}"
    )
    audit_columns[2].metric(
        "Recorded policy attempts", f"{int(audit_summary['attempts'].sum()):,}"
    )
    st.dataframe(audit_summary, use_container_width=True, hide_index=True)

st.subheader("Most recent audit events")
st.caption(
    "Policy-trigger attempts only. Oracle privilege errors raised before a "
    "trigger starts are not included in this trigger audit table."
)
st.dataframe(
    dashboard["recent_audit"],
    use_container_width=True,
    hide_index=True,
)
