# Import the parent class used to create SQLAlchemy database models.
from sqlalchemy.orm import DeclarativeBase


# This is the parent blueprint for all our future database tables.
# Every database model will inherit from this class.
class Base(DeclarativeBase):
    pass
