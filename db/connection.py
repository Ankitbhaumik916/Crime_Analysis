"""Database connection management module for the Crime Management System."""

import mysql.connector
from mysql.connector import Error

__all__ = ['get_connection']

DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': '6m7xckmd20',
    'database': 'crimepattern'
}

def get_connection():
    """
    Creates and returns a connection to the MySQL database using the configured settings.
    
    Returns:
        mysql.connector.connection.MySQLConnection: A connection to the database
        
    Raises:
        RuntimeError: If the connection cannot be established
    """
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        return conn
    except Error as e:
        raise RuntimeError(f"DB connection error: {e}")