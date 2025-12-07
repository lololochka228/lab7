from locust import HttpUser, task, between
import os

USER = os.getenv('OOBMC_USER', 'root')
PASS = os.getenv('OOBMC_PASS', '0penBmc')

class BmcUser(HttpUser):
    wait_time = between(0.1, 0.5)

    def on_start(self):
        # HTTPS self-signed: отключаем верификацию
        self.client.verify = False
        self.client.auth = (USER, PASS)

    @task(3)
    def redfish_root(self):
        self.client.get("/redfish/v1", name="GET /redfish/v1")

    @task(1)
    def redfish_systems(self):
        self.client.get("/redfish/v1/Systems", name="GET /redfish/v1/Systems")
