# Crime Pattern Database Management System

A comprehensive web-based system for managing and analyzing crime-related data using Python, Streamlit, and MySQL.

## Project Overview

The Crime Pattern Database Management System is designed to help law enforcement agencies manage and analyze crime-related data efficiently. It provides a user-friendly interface for:

- Managing crime records
- Tracking criminals and arrests
- Managing police officers and stations
- Analyzing crime patterns and statistics
- Maintaining audit logs for all operations
- Generating insights through analytics views

## Features

- **Crime Management**
  - Add, update, and delete crime records
  - Search and filter crimes by various parameters
  - Track crime locations and patterns

- **Database Management**
  - Manage all database tables through a unified interface
  - Data validation and error handling
  - Audit logging for all operations
  - Export data to CSV format

- **Analytics Views**
  - Crime hotspots analysis
  - Officer performance metrics
  - Crime statistics and trends
  - Serial criminal identification

- **User Management**
  - Role-based access control
  - Permission management for database operations

## Technical Stack

- **Frontend**: Streamlit (Python web framework)
- **Backend**: Python 3.10+
- **Database**: MySQL 8.0+
- **Key Libraries**:
  - `streamlit`: Web interface
  - `mysql-connector-python`: Database connectivity
  - `pandas`: Data manipulation and analysis
  - `logging`: Application logging

## Prerequisites

1. Python 3.10 or higher
2. MySQL 8.0 or higher
3. Git (optional, for version control)

## Installation

1. Clone or download the repository:
   ```bash
   git clone <repository-url>
   cd crime
   ```

2. Install required Python packages:
   ```bash
   pip install -r requirements.txt
   ```

3. Set up the MySQL database:
   - Create a new MySQL database named 'crimepattern'
   - Import the database schema from `crimepattern.sql`:
     ```bash
     mysql -u root -p crimepattern < crimepattern.sql
     ```

4. Configure database connection:
   - Update the database configuration in `db/connection.py` if needed:
     ```python
     DB_CONFIG = {
         'host': 'localhost',
         'user': 'root',
         'password': 'your_password',
         'database': 'crimepattern'
     }
     ```

## Running the Application

1. Navigate to the project directory:
   ```bash
   cd crime
   ```

2. Start the Streamlit application:
   ```bash
   streamlit run app.py
   ```

3. Access the application in your web browser at `http://localhost:8501`

## Project Structure

```
crime/
├── app.py                 # Main application entry point
├── utils.py              # Utility functions
├── exceptions.py         # Custom exceptions
├── crimepattern.sql     # Database schema
├── README.md            # Project documentation
├── db/
│   ├── __init__.py      # Database package initialization
│   └── connection.py    # Database connection management
└── pages/
    ├── 1_Manage_Crimes.py          # Crime management interface
    ├── 2_Manage_Database.py        # Database management interface
    ├── 3_Analytics_Views.py        # Analytics dashboard
    ├── 4_User_Management.py        # User management interface
    └── 5_Transaction_Management.py  # Transaction monitoring
```

## Database Schema

Key tables in the database:

- `crime`: Records of crimes
- `criminal`: Information about criminals
- `victim`: Victim details
- `officer`: Police officer information
- `station`: Police station details
- `arrest`: Arrest records
- `audit_log`: System operation logs
- Various analytical views for insights

## Security Features

- SQL injection prevention through parameterized queries
- Input validation for all database operations
- Comprehensive audit logging
- Error handling and logging
- Connection pooling for database efficiency

## Contributing

1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Create a new Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support, please create an issue in the project repository or contact the maintainers.

## Acknowledgments

- Python and Streamlit communities
- MySQL development team
- Contributors and testers