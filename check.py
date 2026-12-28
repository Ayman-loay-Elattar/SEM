from app import *
from fastapi.testclient import TestClient

client = TestClient(app)


def login(email="shems_app", pw="Manager-Local-26!"):
    r = client.post("/api/auth/login", json=dict(email=email, password=pw))
    assert r.is_success, r.text
    client.headers["Authorization"] = "Bearer " + r.json()["token"]


def data():
    r = client.get("/api/workspace")
    assert r.is_success, r.text
    return r.json()


def act(op, **kw):
    r = client.post("/api/action/" + op, json=kw)
    assert r.is_success, (op, r.text)
    return r.json()["result"]


if __name__ == "__main__":
    login()
    v = data()
    print(v["account"], len(v["devices"]), len(v["bills"]))
    for (
        n
    ) in "grid daily monthly payments assignments panels groups scenes policies channels ranking devices loads solar sensors goals billing lines taxes access alerts frequency dr assets sessions inbox dashboards spaces meters charging tickets repairs warranty calibration commands firmware".split():
        r = client.get("/api/report/" + n)
        assert r.is_success, (n, r.text)
        print(n, len(r.json()))
