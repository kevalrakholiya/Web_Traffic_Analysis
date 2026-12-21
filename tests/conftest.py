import pytest

from webtraffic import build_warehouse


@pytest.fixture(scope="session")
def con():
    connection = build_warehouse()
    yield connection
    connection.close()
