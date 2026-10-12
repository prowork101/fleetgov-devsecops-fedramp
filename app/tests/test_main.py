import pytest
from fastapi.testclient import TestClient

from app.main import ORDERS, app

client = TestClient(app)

@pytest.fixture(autouse=True)
def clean(monkeypatch):
    monkeypatch.setenv('FLEETGOV_API_KEY', 'demo-secret')
    ORDERS.clear()
    yield
    ORDERS.clear()

def test_dashboard():
    response = client.get('/')
    assert response.status_code == 200
    assert 'FleetGov' in response.text

def test_health_and_ready():
    assert client.get('/health').json()['status'] == 'healthy'
    assert client.get('/ready').status_code == 200

def test_fleet_summary():
    aircraft = client.get('/api/aircraft').json()
    assert len(aircraft) == 8
    summary = client.get('/api/summary').json()
    assert summary['mission_ready'] == 5
    assert summary['readiness_percent'] == 62
    assert summary['synthetic_data'] is True

def test_authentication():
    assert client.get('/api/work-orders').status_code == 401

def test_order_lifecycle():
    headers = {'X-API-Key': 'demo-secret'}
    result = client.post('/api/work-orders', headers=headers, json={'aircraft_id':'AC-102','title':'Inspect landing gear','priority':'High','category':'Airframe'})
    assert result.status_code == 201
    oid = result.json()['id']
    assert client.get('/api/summary').json()['active_work_orders'] == 1
    assert len(client.get('/api/work-orders', headers=headers).json()) == 1
    updated = client.patch('/api/work-orders/'+oid, headers=headers, json={'status':'Resolved'})
    assert updated.json()['status'] == 'Resolved'
    assert client.get('/api/summary').json()['active_work_orders'] == 0
    assert client.delete('/api/work-orders/'+oid, headers=headers).status_code == 204

def test_invalid_aircraft_and_title():
    headers={'X-API-Key':'demo-secret'}
    assert client.post('/api/work-orders',headers=headers,json={'aircraft_id':'INVALID','title':'Inspect'}).status_code == 404
    assert client.post('/api/work-orders',headers=headers,json={'aircraft_id':'AC-101','title':'x'}).status_code == 422

def test_security_headers():
    response=client.get('/')
    assert response.headers['x-frame-options']=='DENY'
    assert 'content-security-policy' in response.headers
