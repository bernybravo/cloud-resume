import boto3
import pytest
from moto import mock_aws

@pytest.fixture
def table(monkeypatch):
    monkeypatch.setenv("AWS_DEFAULT_REGION", "us-east-2")
    monkeypatch.setenv("AWS_ACCESS_KEY_ID", "testing")
    monkeypatch.setenv("AWS_SECRET_ACCESS_KEY", "testing")
    monkeypatch.setenv("TABLE_NAME", "test-visits")

    with mock_aws():
        dynamodb = boto3.resource("dynamodb")
        table = dynamodb.create_table(
                TableName = "test-visits",
                KeySchema=[{"AttributeName": "id", "KeyType": "HASH"}],
                AttributeDefinitions=[{"AttributeName":"id","AttributeType":"S"}],
                BillingMode="PAY_PER_REQUEST",
                )
        yield table


def test_increment_visits_counts_up(table):
    import counter
    
    assert counter.increment_visits(table) == 1

    assert counter.increment_visits(table) == 2

    assert counter.increment_visits(table) == 5
