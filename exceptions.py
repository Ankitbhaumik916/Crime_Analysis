"""Custom exceptions for the Crime Management System."""

class DatabaseError(Exception):
    """Base exception for database-related errors."""
    pass

class ConnectionError(DatabaseError):
    """Raised when there's an error establishing database connection."""
    pass

class QueryError(DatabaseError):
    """Raised when there's an error executing a database query."""
    pass

class ValidationError(Exception):
    """Raised when input validation fails."""
    pass

class UserManagementError(Exception):
    """Raised when there's an error in user management operations."""
    pass

class TransactionError(DatabaseError):
    """Raised when there's an error in transaction management."""
    pass