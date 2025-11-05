import streamlit as st
import pandas as pd
from utils import (
    get_all_records,
    get_table_columns,
    insert_record,
    update_record,
    delete_record,
    log_audit
)

def app():
    st.title("📊 Database Management")

    # List of all tables in the database
    tables = [
        'arrest', 'audit_log', 'crime', 'crime_database_unnormalized',
        'crime_report', 'criminal', 'location', 'officer', 'officer_station',
        'station', 'v_crime_hotspots', 'v_crime_statistics',
        'v_officer_performance', 'v_serial_criminals', 'v_unresolved_cases',
        'victim'
    ]

    # Table selection
    selected_table = st.sidebar.selectbox("Select Table", tables)
    st.header(f"Managing {selected_table}")

    # Get table columns
    columns = get_table_columns(selected_table)
    
    # Initialize session state for editing
    if 'editing' not in st.session_state:
        st.session_state.editing = False
        st.session_state.edit_id = None

    # CRUD Operations
    operation = st.sidebar.radio("Operation", ["View", "Add", "Edit", "Delete"])

    if operation == "View":
        # Add filters
        with st.expander("Filters"):
            filters = {}
            for col in columns:
                if st.checkbox(f"Filter by {col}"):
                    filters[col] = st.text_input(f"Value for {col}")
        
        # Show data
        df = get_all_records(selected_table, {k: v for k, v in filters.items() if v})
        st.dataframe(df)
        
        # Export option
        if not df.empty and st.button("Export to CSV"):
            csv = df.to_csv(index=False)
            st.download_button(
                "Download CSV",
                csv,
                f"{selected_table}.csv",
                "text/csv"
            )

    elif operation == "Add":
        with st.form("add_record"):
            st.subheader("Add New Record")
            data = {}
            for col in columns:
                if col != 'id':  # Skip ID for auto-increment
                    data[col] = st.text_input(f"Enter {col}")
            
            if st.form_submit_button("Add Record"):
                try:
                    insert_record(selected_table, {k: v for k, v in data.items() if v})
                    log_audit("user", "INSERT", selected_table, None, str(data))
                    st.success("Record added successfully!")
                except Exception as e:
                    st.error(f"Error adding record: {str(e)}")

    elif operation == "Edit":
        # First, show all records
        df = get_all_records(selected_table)
        st.dataframe(df)
        
        # Then provide edit form
        with st.form("edit_record"):
            st.subheader("Edit Record")
            record_id = st.number_input("Enter Record ID to edit", min_value=1, step=1)
            data = {}
            for col in columns:
                if col != 'id':
                    data[col] = st.text_input(f"New value for {col}")
            
            if st.form_submit_button("Update Record"):
                try:
                    update_record(selected_table, record_id, {k: v for k, v in data.items() if v})
                    log_audit("user", "UPDATE", selected_table, record_id, str(data))
                    st.success("Record updated successfully!")
                except Exception as e:
                    st.error(f"Error updating record: {str(e)}")

    elif operation == "Delete":
        # Show current records
        df = get_all_records(selected_table)
        st.dataframe(df)
        
        # Delete form
        with st.form("delete_record"):
            st.subheader("Delete Record")
            record_id = st.number_input("Enter Record ID to delete", min_value=1, step=1)
            
            if st.form_submit_button("Delete Record"):
                if st.checkbox("I confirm I want to delete this record"):
                    try:
                        delete_record(selected_table, record_id)
                        log_audit("user", "DELETE", selected_table, record_id)
                        st.success("Record deleted successfully!")
                    except Exception as e:
                        st.error(f"Error deleting record: {str(e)}")
                else:
                    st.warning("Please confirm deletion")