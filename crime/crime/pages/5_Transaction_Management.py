import streamlit as st
import utils
import pandas as pd
from typing import List, Dict, Any

def app():
    st.title("🔄 Transaction Management")
    st.write("Manage and monitor database transactions")

    # Create tabs for different TCL operations
    tab1, tab2, tab3 = st.tabs(["Active Transactions", "Transaction History", "Manual Transaction"])

    with tab1:
        st.subheader("Active Transactions")
        # Get current active transactions
        try:
            active_transactions = utils.read_sql("""
                SELECT * FROM information_schema.innodb_trx
                WHERE trx_mysql_thread_id != CONNECTION_ID()
            """)
            if not active_transactions.empty:
                st.dataframe(active_transactions, width='stretch')
            else:
                st.info("No active transactions found.")
        except Exception as e:
            st.error(f"Error fetching active transactions: {str(e)}")

    with tab2:
        st.subheader("Transaction History")
        try:
            # Get transaction history from audit_log
            history = utils.read_sql("""
                SELECT * FROM audit_log 
                WHERE action_type IN ('BEGIN', 'COMMIT', 'ROLLBACK')
                ORDER BY timestamp DESC
                LIMIT 100
            """)
            if not history.empty:
                st.dataframe(history, width='stretch')
            else:
                st.info("No transaction history found.")
        except Exception as e:
            st.error(f"Error fetching transaction history: {str(e)}")

    with tab3:
        st.subheader("Manual Transaction")
        st.write("Execute a series of SQL statements in a single transaction")

        # Create a multi-line text area for SQL statements
        sql_statements = st.text_area(
            "Enter SQL statements (one per line):",
            height=200,
            help="Enter one SQL statement per line. They will be executed in order within a single transaction."
        )

        if st.button("Execute Transaction"):
            if sql_statements.strip():
                try:
                    # Split statements and remove empty lines
                    statements = [stmt.strip() for stmt in sql_statements.split('\n') if stmt.strip()]
                    
                    with utils.Transaction() as transaction:
                        results = []
                        for i, stmt in enumerate(statements):
                            try:
                                # Create savepoint before each statement
                                savepoint_name = f"statement_{i}"
                                transaction.create_savepoint(savepoint_name)
                                
                                # Execute the statement
                                affected_rows = transaction.execute(stmt)
                                results.append({
                                    'Statement': stmt,
                                    'Status': 'Success',
                                    'Affected Rows': affected_rows
                                })
                                
                            except Exception as e:
                                # If statement fails, rollback to savepoint
                                transaction.rollback_to_savepoint(savepoint_name)
                                results.append({
                                    'Statement': stmt,
                                    'Status': 'Failed',
                                    'Error': str(e)
                                })
                                raise Exception(f"Error executing statement {i+1}: {str(e)}")
                    
                    # Show results
                    st.success("Transaction completed successfully!")
                    st.write("Results:")
                    st.table(pd.DataFrame(results))
                    
                except Exception as e:
                    st.error("Transaction rolled back due to error!")
                    st.error(str(e))
                    if results:
                        st.write("Execution results before error:")
                        st.table(pd.DataFrame(results))
            else:
                st.warning("Please enter SQL statements to execute.")