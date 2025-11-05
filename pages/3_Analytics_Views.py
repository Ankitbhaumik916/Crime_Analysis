import streamlit as st
import plotly.express as px
from utils import get_all_records

def app():
    st.title("📈 Crime Analytics Dashboard")

    # Available analytics views
    views = {
        'Crime Hotspots': 'v_crime_hotspots',
        'Crime Statistics': 'v_crime_statistics',
        'Officer Performance': 'v_officer_performance',
        'Serial Criminals': 'v_serial_criminals',
        'Unresolved Cases': 'v_unresolved_cases'
    }

    # View selection
    selected_view = st.sidebar.selectbox("Select Analytics View", list(views.keys()))
    st.header(selected_view)

    # Get data from the selected view
    df = get_all_records(views[selected_view])

    # Display the data
    with st.expander("View Raw Data"):
        st.dataframe(df)

    # Create visualizations based on the view
    if selected_view == 'Crime Hotspots':
        if 'latitude' in df.columns and 'longitude' in df.columns:
            st.subheader("Crime Locations Map")
            st.map(df)

        if 'location' in df.columns and 'crime_count' in df.columns:
            fig = px.bar(df, x='location', y='crime_count', title='Crimes by Location')
            st.plotly_chart(fig)

    elif selected_view == 'Crime Statistics':
        if 'crime_type' in df.columns and 'count' in df.columns:
            fig = px.pie(df, names='crime_type', values='count', title='Crime Distribution')
            st.plotly_chart(fig)

    elif selected_view == 'Officer Performance':
        if 'officer_name' in df.columns and 'cases_solved' in df.columns:
            fig = px.bar(df, x='officer_name', y='cases_solved', 
                        title='Cases Solved by Officers')
            st.plotly_chart(fig)

    elif selected_view == 'Serial Criminals':
        if 'criminal_name' in df.columns and 'crime_count' in df.columns:
            fig = px.bar(df, x='criminal_name', y='crime_count',
                        title='Repeat Offenders')
            st.plotly_chart(fig)

    elif selected_view == 'Unresolved Cases':
        if 'date_reported' in df.columns and 'crime_type' in df.columns:
            st.subheader("Unresolved Cases Timeline")
            fig = px.timeline(df, x_start='date_reported', x_end='date_reported',
                            y='crime_type', title='Unresolved Cases by Type')
            st.plotly_chart(fig)

    # Export option
    if not df.empty:
        csv = df.to_csv(index=False)
        st.download_button(
            "Download Data as CSV",
            csv,
            f"{views[selected_view]}.csv",
            "text/csv"
        )