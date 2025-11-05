import mysql.connector

def check_table():
    conn = mysql.connector.connect(
        host='localhost',
        user='root',
        password='6m7xckmd20',
        database='crimepattern'
    )
    cursor = conn.cursor()
    
    try:
        cursor.execute('DESCRIBE audit_log')
        print('\nAudit Log Table Structure:')
        for row in cursor.fetchall():
            print(row)
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    check_table()