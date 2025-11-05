"""
Utility functions for the Crime Management System.
This module provides database operations, user management, and transaction handling.

This module implements various database operations with proper error handling
and transaction management. It includes functions for:
- Basic SQL operations (read_sql, execute)
- Record management (CRUD operations)
- User management (create, grant/revoke permissions)
- Transaction management
- Audit logging
"""

import pandas as pd
import logging
from typing import Optional, Dict, Any, List, Union, Tuple
from db import get_connection
from exceptions import (
    DatabaseError, ConnectionError, QueryError,
    ValidationError, UserManagementError, TransactionError
)

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Input validation functions
def validate_query(query: str) -> None:
    """
    Validate SQL query string.
    
    Args:
        query: SQL query string to validate
        
    Raises:
        ValidationError: If query is empty or not a string
    """
    if not isinstance(query, str):
        raise ValidationError("Query must be a string")
    if not query.strip():
        raise ValidationError("Query cannot be empty")

def validate_table_name(table_name: str) -> None:
    """
    Validate table name to prevent SQL injection.
    
    Args:
        table_name: Name of the table to validate
        
    Raises:
        ValidationError: If table name contains invalid characters
    """
    if not table_name.isidentifier():
        raise ValidationError(f"Invalid table name: {table_name}")

# Core Database Functions
def read_sql(query: str, params: Optional[Union[List, Dict]] = None) -> pd.DataFrame:
    """
    Execute a SELECT query and return results as a DataFrame.
    
    Args:
        query: SQL query to execute
        params: Query parameters for parameterized queries
        
    Returns:
        DataFrame containing query results
        
    Raises:
        QueryError: If query execution fails
        ValidationError: If query is invalid
    """
    validate_query(query)
    logger.debug(f"Executing query: {query} with params: {params}")
    
    conn = get_connection()
    try:
        df = pd.read_sql(query, conn, params=params)
        logger.debug(f"Query returned {len(df)} rows")
        return df
    except Exception as e:
        raise QueryError(f"Failed to execute query: {str(e)}")
    finally:
        conn.close()

def execute(query: str, params: Optional[Union[List, Dict]] = None) -> int:
    """
    Execute an INSERT, UPDATE, or DELETE query.
    
    Args:
        query: SQL query to execute
        params: Query parameters for parameterized queries
        
    Returns:
        Number of affected rows
        
    Raises:
        QueryError: If query execution fails
        ValidationError: If query is invalid
    """
    validate_query(query)
    logger.debug(f"Executing query: {query} with params: {params}")
    
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute(query, params or [])
        conn.commit()
        affected_rows = cur.rowcount
        logger.debug(f"Query affected {affected_rows} rows")
        return affected_rows
    except Exception as e:
        conn.rollback()
        raise QueryError(f"Failed to execute query: {str(e)}")
    finally:
        cur.close()
        conn.close()

def get_last_insert_id() -> int:
    """
    Get the ID of the last inserted record.
    
    Returns:
        ID of the last inserted record
        
    Raises:
        QueryError: If query execution fails
    """
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute("SELECT LAST_INSERT_ID()")
        result = cur.fetchone()
        if result is None:
            raise QueryError("No last insert ID available")
        return result[0]
    except Exception as e:
        raise QueryError(f"Failed to get last insert ID: {str(e)}")
    finally:
        cur.close()
        conn.close()


# Database Schema Functions
def get_table_columns(table_name: str) -> List[str]:
    """
    Get the list of columns for a given table.
    
    Args:
        table_name: Name of the table
        
    Returns:
        List of column names
        
    Raises:
        ValidationError: If table name is invalid
        QueryError: If query execution fails
    """
    validate_table_name(table_name)
    
    query = """
        SELECT COLUMN_NAME 
        FROM INFORMATION_SCHEMA.COLUMNS 
        WHERE TABLE_SCHEMA = 'crimepattern' 
        AND TABLE_NAME = %s 
        ORDER BY ORDINAL_POSITION
    """
    try:
        df = read_sql(query, [table_name])
        return df['COLUMN_NAME'].tolist()
    except Exception as e:
        raise QueryError(f"Failed to get table columns: {str(e)}")

def insert_record(table_name: str, data: Dict[str, Any]) -> int:
    """
    Insert a new record into a table.
    
    Args:
        table_name: Name of the table
        data: Dictionary of column-value pairs
        
    Returns:
        ID of the inserted record
        
    Raises:
        ValidationError: If table name or data is invalid
        QueryError: If query execution fails
    """
    validate_table_name(table_name)
    if not data:
        raise ValidationError("No data provided for insertion")
    
    columns = ', '.join(data.keys())
    placeholders = ', '.join(['%s'] * len(data))
    query = f"INSERT INTO {table_name} ({columns}) VALUES ({placeholders})"
    
    try:
        execute(query, list(data.values()))
        return get_last_insert_id()
    except Exception as e:
        raise QueryError(f"Failed to insert record: {str(e)}")

def update_record(table_name: str, record_id: int, data: Dict[str, Any]) -> None:
    """
    Update an existing record in a table.
    
    Args:
        table_name: Name of the table
        record_id: ID of the record to update
        data: Dictionary of column-value pairs to update
        
    Raises:
        ValidationError: If table name, record_id or data is invalid
        QueryError: If query execution fails
    """
    validate_table_name(table_name)
    if not data:
        raise ValidationError("No data provided for update")
    if not isinstance(record_id, int) or record_id <= 0:
        raise ValidationError(f"Invalid record ID: {record_id}")
    
    set_clause = ', '.join([f"{k} = %s" for k in data.keys()])
    query = f"UPDATE {table_name} SET {set_clause} WHERE {table_name}_id = %s"
    params = list(data.values()) + [record_id]
    
    try:
        execute(query, params)
    except Exception as e:
        raise QueryError(f"Failed to update record: {str(e)}")

def delete_record(table_name: str, record_id: int) -> None:
    """
    Delete a record from a table.
    
    Args:
        table_name: Name of the table
        record_id: ID of the record to delete
        
    Raises:
        ValidationError: If table name or record_id is invalid
        QueryError: If query execution fails
    """
    validate_table_name(table_name)
    if not isinstance(record_id, int) or record_id <= 0:
        raise ValidationError(f"Invalid record ID: {record_id}")
    
    query = f"DELETE FROM {table_name} WHERE {table_name}_id = %s"
    
    try:
        execute(query, [record_id])
    except Exception as e:
        raise QueryError(f"Failed to delete record: {str(e)}")

# Record Management Functions
def get_next_id(table_name: str) -> int:
    """
    Get the next available ID for a table.
    
    Args:
        table_name: Name of the table
        
    Returns:
        Next available ID for the table
        
    Raises:
        ValidationError: If table name is invalid
        QueryError: If query execution fails
    """
    validate_table_name(table_name)
    id_column = f"{table_name}_id"
    
    query = f"SELECT COALESCE(MAX({id_column}), 0) + 1 FROM {table_name}"
    try:
        result = read_sql(query)
        return result.iloc[0, 0]
    except Exception as e:
        raise QueryError(f"Failed to get next ID: {str(e)}")

def get_record(table_name: str, record_id: int) -> pd.DataFrame:
    """
    Get a single record from the specified table.
    
    Args:
        table_name: Name of the table to query
        record_id: ID of the record to retrieve
        
    Returns:
        DataFrame containing the record
        
    Raises:
        ValidationError: If table name is invalid
        QueryError: If query execution fails
    """
    validate_table_name(table_name)
    if not isinstance(record_id, int) or record_id <= 0:
        raise ValidationError(f"Invalid record ID: {record_id}")
        
    id_column = f"{table_name}_id"
    query = f"SELECT * FROM {table_name} WHERE {id_column} = %s"
    
    try:
        result = read_sql(query, [record_id])
        if len(result) == 0:
            logger.warning(f"No record found in {table_name} with ID {record_id}")
        return result
    except Exception as e:
        raise QueryError(f"Failed to get record: {str(e)}")

def get_all_records(
    table_name: str,
    filters: Optional[Dict[str, Any]] = None,
    order_by: Optional[str] = None,
    limit: Optional[int] = None
) -> pd.DataFrame:
    """
    Get all records from the specified table with optional filtering.
    
    Args:
        table_name: Name of the table to query
        filters: Dictionary of column-value pairs for filtering
        order_by: Column name to sort by (with optional DESC)
        limit: Maximum number of records to return
        
    Returns:
        DataFrame containing the matching records
        
    Raises:
        ValidationError: If table name or filters are invalid
        QueryError: If query execution fails
    """
    validate_table_name(table_name)
    
    # Build the query
    query = f"SELECT * FROM {table_name}"
    params = []
    
    # Add WHERE clause if filters are provided
    if filters:
        if not isinstance(filters, dict):
            raise ValidationError("Filters must be a dictionary")
            
        conditions = []
        for key, value in filters.items():
            if not key.isidentifier():
                raise ValidationError(f"Invalid column name in filters: {key}")
            conditions.append(f"{key} = %s")
            params.append(value)
        if conditions:
            query += " WHERE " + " AND ".join(conditions)
    
    # Add ORDER BY clause if specified
    if order_by:
        if not isinstance(order_by, str):
            raise ValidationError("order_by must be a string")
        query += f" ORDER BY {order_by}"
    
    # Add LIMIT clause if specified
    if limit:
        if not isinstance(limit, int) or limit <= 0:
            raise ValidationError(f"Invalid limit value: {limit}")
        query += f" LIMIT {limit}"
    
    try:
        return read_sql(query, params)
    except Exception as e:
        raise QueryError(f"Failed to get records: {str(e)}")

def log_audit(
    user: str,
    action: str,
    table_name: str,
    record_id: Optional[int] = None,
    details: Optional[str] = None
) -> None:
    """
    Log an audit entry for database operations.
    
    Args:
        user: Username performing the action
        action: Type of action performed
        table_name: Name of the affected table
        record_id: ID of the affected record (optional)
        details: Additional details about the action (optional)
        
    Raises:
        ValidationError: If required parameters are invalid
        QueryError: If logging fails
    """
    if not user or not isinstance(user, str):
        raise ValidationError("Valid username is required")
    if not action or not isinstance(action, str):
        raise ValidationError("Valid action type is required")
    validate_table_name(table_name)
    
    # Include the user in the details field since there's no user column
    audit_details = f"By user: {user}" if details is None else f"By user: {user} - {details}"
    logger.info(f"Audit: User {user} performed {action} on {table_name}")
    
    query = (
        "INSERT INTO audit_log (action_type, table_name, record_id, details) "
        "VALUES (%s, %s, %s, %s)"
    )
    params = (action, table_name, record_id, audit_details)
    
    try:
        execute(query, params)
    except Exception as e:
        logger.error(f"Failed to log audit entry: {str(e)}")
        raise QueryError(f"Failed to log audit entry: {str(e)}")


# User Management Functions
def create_user(username: str, password: str) -> None:
    """Create a new MySQL user"""
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute(f"CREATE USER '{username}'@'localhost' IDENTIFIED BY '{password}'")
        conn.commit()
    finally:
        cur.close()
        conn.close()


def grant_permissions(username: str, permissions: List[str], table_name: str) -> None:
    """Grant specific permissions to a user on a table"""
    conn = get_connection()
    cur = conn.cursor()
    try:
        perms = ', '.join(permissions)
        cur.execute(f"GRANT {perms} ON crimepattern.{table_name} TO '{username}'@'localhost'")
        conn.commit()
    finally:
        cur.close()
        conn.close()


def revoke_permissions(username: str, permissions: List[str], table_name: str) -> None:
    """Revoke specific permissions from a user on a table"""
    conn = get_connection()
    cur = conn.cursor()
    try:
        perms = ', '.join(permissions)
        cur.execute(f"REVOKE {perms} ON crimepattern.{table_name} FROM '{username}'@'localhost'")
        conn.commit()
    finally:
        cur.close()
        conn.close()


# Transaction Management
class Transaction:
    """Context manager for handling database transactions"""
    def __init__(self):
        self.conn = get_connection()
        self.cur = self.conn.cursor()
        
    def __enter__(self):
        return self
        
    def __exit__(self, exc_type, exc_val, exc_tb):
        if exc_type is None:
            self.conn.commit()
        else:
            self.conn.rollback()
        self.cur.close()
        self.conn.close()
        
    def execute(self, query: str, params=None) -> int:
        """Execute a query within the transaction"""
        self.cur.execute(query, params or [])
        return self.cur.rowcount
        
    def create_savepoint(self, name: str) -> None:
        """Create a savepoint in the transaction"""
        self.cur.execute(f"SAVEPOINT {name}")
        
    def rollback_to_savepoint(self, name: str) -> None:
        """Rollback to a specific savepoint"""
        self.cur.execute(f"ROLLBACK TO SAVEPOINT {name}")


def batch_multi_table_insert(records_map: Dict[str, List[Dict[str, Any]]]) -> None:
    """Insert multiple records into multiple tables in a single transaction
    
    Args:
        records_map: A dictionary mapping table names to lists of record dictionaries
        Example: {
            'crime': [{'crime_type': 'theft', ...}],
            'victim': [{'name': 'John Doe', ...}]
        }
    """
    if not records_map:
        raise ValueError("No records provided for insertion")

    # Log the records being inserted
    print(f"Attempting to insert records: {records_map}")
    
    with Transaction() as transaction:
        # First insert all crime records and store their IDs
        crime_records = records_map.get('crime', [])
        victim_records = records_map.get('victim', [])
        inserted_crime_ids = []
        
        # Insert crime records first
        if crime_records:
            print(f"Processing crime records: {len(crime_records)} records")
            for i, record in enumerate(crime_records):
                try:
                    savepoint_name = f"crime_insert_{i}"
                    transaction.create_savepoint(savepoint_name)
                    
                    columns = ', '.join(record.keys())
                    placeholders = ', '.join(['%s'] * len(record))
                    query = f"INSERT INTO crime ({columns}) VALUES ({placeholders})"
                    print(f"Executing crime query: {query}")
                    print(f"With values: {list(record.values())}")
                    
                    transaction.execute(query, list(record.values()))
                    # Get the ID of the inserted crime record
                    transaction.execute("SELECT LAST_INSERT_ID()")
                    crime_id = transaction.cur.fetchone()[0]
                    inserted_crime_ids.append(crime_id)
                    print(f"Successfully inserted crime record {i} with ID {crime_id}")
                    
                except Exception as e:
                    print(f"Error while inserting crime: {str(e)}")
                    transaction.rollback_to_savepoint(savepoint_name)
                    raise Exception(f"Error inserting crime record {i}: {str(e)}")
        
        # Now insert victim records with the corresponding crime_ids
        if victim_records:
            print(f"Processing victim records: {len(victim_records)} records")
            for i, record in enumerate(victim_records):
                try:
                    savepoint_name = f"victim_insert_{i}"
                    transaction.create_savepoint(savepoint_name)
                    
                    # Add the corresponding crime_id to the victim record
                    if i < len(inserted_crime_ids):
                        record['crime_id'] = inserted_crime_ids[i]
                    
                    columns = ', '.join(record.keys())
                    placeholders = ', '.join(['%s'] * len(record))
                    query = f"INSERT INTO victim ({columns}) VALUES ({placeholders})"
                    print(f"Executing victim query: {query}")
                    print(f"With values: {list(record.values())}")
                    
                    transaction.execute(query, list(record.values()))
                    print(f"Successfully inserted victim record {i}")
                    
                except Exception as e:
                    print(f"Error while inserting victim: {str(e)}")
                    transaction.rollback_to_savepoint(savepoint_name)
                    raise Exception(f"Error inserting victim record {i}: {str(e)}")