import streamlit as st
import utils
import pandas as pd
from typing import List

def app():
    st.title("👥 User Management")
    st.write("Manage database users and their permissions")

    # Available permissions
    AVAILABLE_PERMISSIONS = ['SELECT', 'INSERT', 'UPDATE', 'DELETE']
    AVAILABLE_TABLES = ['crime', 'criminal', 'victim', 'location', 'officer']

    action = st.radio("Select Operation", ["Create User", "Manage Permissions"])

    if action == "Create User":
        st.subheader("Create New Database User")
        
        with st.form("create_user_form"):
            username = st.text_input("Username")
            password = st.text_input("Password", type="password")
            
            # Select initial permissions
            st.write("Initial Permissions")
            selected_tables = st.multiselect("Select Tables", AVAILABLE_TABLES)
            selected_permissions = st.multiselect("Select Permissions", AVAILABLE_PERMISSIONS)
            
            if st.form_submit_button("Create User"):
                try:
                    # Create user
                    utils.create_user(username, password)
                    st.success(f"User '{username}' created successfully!")
                    
                    # Grant initial permissions if selected
                    if selected_tables and selected_permissions:
                        for table in selected_tables:
                            utils.grant_permissions(username, selected_permissions, table)
                        st.success("Initial permissions granted successfully!")
                        
                except Exception as e:
                    st.error(f"Error creating user: {str(e)}")

    elif action == "Manage Permissions":
        st.subheader("Manage User Permissions")
        
        # Get list of users from MySQL
        try:
            users_df = utils.read_sql("SELECT User FROM mysql.user WHERE Host = 'localhost'")
            users = users_df['User'].tolist()
            
            username = st.selectbox("Select User", users)
            operation = st.radio("Operation", ["Grant Permissions", "Revoke Permissions"])
            
            with st.form("manage_permissions_form"):
                selected_tables = st.multiselect("Select Tables", AVAILABLE_TABLES)
                selected_permissions = st.multiselect("Select Permissions", AVAILABLE_PERMISSIONS)
                
                if st.form_submit_button("Apply Changes"):
                    try:
                        for table in selected_tables:
                            if operation == "Grant Permissions":
                                utils.grant_permissions(username, selected_permissions, table)
                                st.success(f"Permissions granted to {username} for table {table}")
                            else:
                                utils.revoke_permissions(username, selected_permissions, table)
                                st.success(f"Permissions revoked from {username} for table {table}")
                    except Exception as e:
                        st.error(f"Error managing permissions: {str(e)}")
                        
        except Exception as e:
            st.error(f"Error loading users: {str(e)}")

    # Show batch operations interface
    st.subheader("Multi-Table Batch Records Management")
    
    tab1, tab2 = st.tabs(["Batch Insert", "Batch Update"])
    
    with tab1:
        st.write("Insert multiple crime and victim records simultaneously in a single transaction.")
        num_records = st.number_input("Number of record sets to create", min_value=1, max_value=5, value=2)
        
        # Initialize storage for records
        crime_records = []
        victim_records = []
        last_crime_id = None
        
        for i in range(num_records):
            st.write(f"### Record Set {i+1}")
            
            # Crime Record Form
            st.write("📋 Crime Details")
            with st.form(f"crime_record_{i}"):
                col1, col2 = st.columns(2)
                with col1:
                    crime_type = st.text_input(f"Crime Type", key=f"crime_type_{i}")
                    location = st.text_input(f"Location", key=f"crime_loc_{i}")
                with col2:
                    date = st.date_input(f"Date of Crime", key=f"crime_date_{i}")
                    description = st.text_area(f"Description", key=f"crime_desc_{i}")
                
                if st.form_submit_button(f"Add Crime Record {i+1}"):
                    crime_record = {
                        "crime_type": crime_type,
                        "descript": description,
                        "D_O_C": date.strftime('%Y-%m-%d'),
                        "location": location
                    }
                    crime_records.append(crime_record)
                    st.success(f"Crime record {i+1} captured!")
            
            # Victim Record Form
            st.write("👤 Victim Details")
            with st.form(f"victim_record_{i}"):
                col1, col2 = st.columns(2)
                with col1:
                    victim_name = st.text_input(f"Name", key=f"victim_name_{i}")
                    victim_age = st.number_input(f"Age", min_value=0, max_value=120, key=f"victim_age_{i}")
                with col2:
                    victim_gender = st.selectbox(f"Gender", ["Male", "Female", "Other"], key=f"victim_gender_{i}")
                    victim_phone = st.text_input(f"Phone", key=f"victim_phone_{i}")
                    victim_address = st.text_area(f"Address", key=f"victim_addr_{i}")
                
                if st.form_submit_button(f"Add Victim Record {i+1}"):
                    victim_record = {
                        "name": victim_name,
                        "age": victim_age,
                        "gender": victim_gender,
                        "phone": victim_phone,
                        "address": victim_address
                    }
                    victim_records.append(victim_record)
                    st.success(f"Victim record {i+1} captured!")
        
        # Button to execute batch insert for both tables
        if len(crime_records) > 0 and len(victim_records) > 0:
            st.write("### Review and Execute")
            
            st.write("Crime Records to be inserted:")
            st.json(crime_records)
            
            st.write("Victim Records to be inserted:")
            st.json(victim_records)
            
            if st.button("Execute Multi-Table Batch Insert"):
                if not crime_records or not victim_records:
                    st.warning("Please add both crime and victim records before submitting.")
                    return
                    
                try:
                    # Log the records we're about to insert
                    st.write("Debug: Records to be inserted:")
                    st.json({
                        'crime_records': crime_records,
                        'victim_records': victim_records
                    })
                    
                    # Prepare records map for multi-table insert
                    records_map = {
                        'crime': crime_records,
                        'victim': victim_records
                    }
                    
                    utils.batch_multi_table_insert(records_map)
                    st.success(f"Successfully inserted {len(crime_records)} crime records and {len(victim_records)} victim records!")
                    
                    # Show the newly inserted records
                    st.write("Newly inserted Crime records:")
                    new_crime_records = utils.read_sql("""
                        SELECT * FROM crime 
                        ORDER BY crime_id DESC 
                        LIMIT %s
                    """, [len(crime_records)])
                    st.dataframe(new_crime_records, width='stretch')
                    
                    st.write("Newly inserted Victim records:")
                    new_victim_records = utils.read_sql("""
                        SELECT * FROM victim 
                        ORDER BY victim_id DESC 
                        LIMIT %s
                    """, [len(victim_records)])
                    st.dataframe(new_victim_records, width='stretch')
                    
                    # Clear the form data
                    st.experimental_rerun()
                    
                except Exception as e:
                    st.error(f"Error in batch operation: {str(e)}")
                    st.error("Transaction was rolled back - no records were inserted.")
    
    with tab2:
        st.write("Batch Update functionality - coming soon!")