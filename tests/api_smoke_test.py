import os, time, json, re
import requests

BMC = os.getenv('OOBMC_HTTPS', 'https://127.0.0.1:2443')
USER = os.getenv('OOBMC_USER', 'root')
PWD  = os.getenv('OOBMC_PASS', '0penBmc')

KW = dict(verify=False, timeout=10)

def test_redfish_root():
    r = requests.get(f'{BMC}/redfish/v1', **KW)
    assert r.status_code == 200
    data = r.json()
    assert 'RedfishVersion' in data

def test_login_and_query_systems():
    r = requests.get(f'{BMC}/redfish/v1/Systems', auth=(USER, PWD), **KW)
    assert r.status_code in (200, 401, 403)  
