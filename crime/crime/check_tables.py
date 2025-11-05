import mysql.connector

DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': '6m7xckmd20',
    'database': 'crimepattern'
}

def show_table_info():
    conn = mysql.connector.connect(**DB_CONFIG)
    cursor = conn.cursor()
    
    try:
        # Get location table structure
        cursor.execute("DESCRIBE location")
        print("\nLocation table structure:")
        for row in cursor.fetchall():
            print(row)
            
        # Get crime table structure
        cursor.execute("DESCRIBE crime")
        print("\nCrime table structure:")
        for row in cursor.fetchall():
            print(row)
            
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    show_table_info()