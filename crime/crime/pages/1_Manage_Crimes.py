import streamlit as st
import pandas as pd
import utils
from mysql.connector import Error


def app():
    st.title("🚨 Manage Crimes")
    st.write("Use this page to view, add, update, or delete crime records.")
    
    action = st.radio("Select Operation", ["View", "Add", "Update", "Delete", "Search"])


    if action == 'View':
        try:
            df = utils.read_sql("""
                SELECT * FROM crime 
                ORDER BY crime_id DESC
            """)
            if df.empty:
                st.info("No crimes recorded in the database.")
            else:
                st.write("### Crime Records")
                st.dataframe(df, width='stretch')
        except Exception as e:
            st.error(f"Error loading crime records: {str(e)}")


    elif action == 'Add':
        st.subheader('Add new crime')
        
        # Get next available crime ID
        next_crime_id = utils.get_next_id('crime')
        st.info(f"New Crime ID will be: {next_crime_id}")
        
        crime_type = st.text_input('Crime Type')
        description = st.text_area('Description')
        date_of_crime = st.date_input('Date of Crime')
        location = st.text_input('Location')
        
        if st.button('Add'):
            try:
                q = """
                    INSERT INTO crime (crime_id, crime_type, descript, D_O_C, location) 
                    VALUES (%s, %s, %s, %s, %s)
                """
                # Convert next_crime_id to int and date_of_crime to string in YYYY-MM-DD format
                params = (
                    int(next_crime_id),
                    str(crime_type),
                    str(description),
                    date_of_crime.strftime('%Y-%m-%d'),
                    str(location)
                )
                utils.execute(q, params)
                utils.log_audit(st.session_state.user, 'INSERT', 'crime', int(next_crime_id), f"type={crime_type}")
                st.success(f'Crime record added successfully with ID: {next_crime_id}!')
            except Exception as e:
                st.error(f"Error adding record: {str(e)}")


    elif action == 'Update':
        st.subheader('Update crime')
        
        # Initialize session state for update form
        if 'update_loaded' not in st.session_state:
            st.session_state.update_loaded = False
            st.session_state.crime_data = None
        
        col1, col2 = st.columns([2, 1])
        with col1:
            crime_id = st.number_input('Crime ID', min_value=1)
        with col2:
            if st.button('Load Record'):
                try:
                    df = utils.read_sql('SELECT * FROM crime WHERE crime_id=%s', params=(crime_id,))
                    if df.empty:
                        st.warning('Record not found')
                        st.session_state.update_loaded = False
                    else:
                        st.session_state.crime_data = df.iloc[0]
                        st.session_state.update_loaded = True
                except Exception as e:
                    st.error(f"Error loading record: {str(e)}")
                    st.session_state.update_loaded = False
        
        # Show update form if record is loaded
        if st.session_state.update_loaded and st.session_state.crime_data is not None:
            with st.form("update_crime_form"):
                st.write("Update Crime Details")
                rec = st.session_state.crime_data
                
                type_in = st.text_input('Crime Type', value=rec.get('crime_type',''))
                desc_in = st.text_area('Description', value=rec.get('descript',''))
                date_in = st.date_input('Date of Crime', value=pd.to_datetime(rec.get('D_O_C')).date())
                loc_in = st.text_input('Location', value=rec.get('location',''))
                
                if st.form_submit_button('Save Changes'):
                    try:
                        utils.execute('''
                            UPDATE crime 
                            SET crime_type=%s, descript=%s, D_O_C=%s, location=%s 
                            WHERE crime_id=%s
                        ''', (type_in, desc_in, date_in.strftime('%Y-%m-%d'), loc_in, crime_id))
                        utils.log_audit(st.session_state.user, 'UPDATE', 'crime', crime_id, None)
                        st.success('Record updated successfully!')
                        
                        # Show updated record
                        updated_df = utils.read_sql('SELECT * FROM crime WHERE crime_id=%s', params=(crime_id,))
                        st.write("Updated Record:")
                        st.dataframe(updated_df, width='stretch')
                        
                        # Reset the form state
                        st.session_state.update_loaded = False
                        st.session_state.crime_data = None
                    except Exception as e:
                        st.error(f"Error updating record: {str(e)}")


    elif action == 'Delete':
        crime_id = st.number_input('Crime ID to delete', min_value=1)
        if st.button('Delete'):
            utils.execute('DELETE FROM crime WHERE crime_id=%s', (crime_id,))
            utils.log_audit(st.session_state.user, 'DELETE', 'crime', crime_id, None)
            st.warning('Deleted!')


    elif action == 'Search':
        q = st.text_input('Search by crime type or description')
        if st.button('Search'):
            try:
                df = utils.read_sql("""
                    SELECT * FROM crime 
                    WHERE crime_type LIKE %s OR descript LIKE %s
                """, params=(f"%{q}%", f"%{q}%"))
                if df.empty:
                    st.info("No matching records found.")
                else:
                    st.dataframe(df, width='stretch')
            except Exception as e:
                st.error(f"Error during search: {str(e)}")