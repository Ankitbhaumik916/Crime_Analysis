import mysql.connector
from mysql.connector import Error

def test_mysql_connection():
    try:
        connection = mysql.connector.connect(
            host='localhost',
            user='root',
            password='6m7xckmd20'
        )
        if connection.is_connected():
            db_info = connection.get_server_info()
            print("Connected to MySQL Server version:", db_info)
            
            # Test if database exists
            cursor = connection.cursor()
            cursor.execute("SHOW DATABASES LIKE 'crimepattern'")
            result = cursor.fetchone()
            
            if result:
                print("Database 'crimepattern' exists")
                cursor.execute("USE crimepattern")
                cursor.execute("SHOW TABLES")
                tables = cursor.fetchall()
                print("\nAvailable tables:")
                for table in tables:
                    print(f"- {table[0]}")
            else:
                print("Database 'crimepattern' does not exist!")
                
    except Error as e:
        print("Error connecting to MySQL:", e)
    finally:
        if 'connection' in locals() and connection.is_connected():
            connection.close()
            print("\nMySQL connection closed.")

if __name__ == "__main__":
    print("Testing MySQL connection...")
    test_mysql_connection()