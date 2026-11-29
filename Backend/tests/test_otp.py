import os
import socket
import sys

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

import pytest
from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.api.routes.auth import router as auth_router
from app.core import rate_limit as rate_limit_module
from app.core.config import settings
from app.services import otp_service


class _FakeSMTP:
    sent = []
    instances = []

    def __init__(self, *args, **kwargs):
        self.host_arg = args[0] if args else None
        _FakeSMTP.instances.append(self)

    def __enter__(self):
        return self

    def __exit__(self, *args):
        return False

    def starttls(self):
        pass

    def login(self, user, password):
        self.user = user
        self.password = password

    def send_message(self, message):
        _FakeSMTP.sent.append(message)


@pytest.fixture
def client(monkeypatch):
    monkeypatch.setattr(settings, "SMTP_USER", "tomatodoc@example.com")
    monkeypatch.setattr(settings, "SMTP_APP_PASSWORD", "app-password")
    monkeypatch.setattr(otp_service.smtplib, "SMTP", _FakeSMTP)
    monkeypatch.setattr(
        otp_service.socket,
        "getaddrinfo",
        lambda *args, **kwargs: [
            (socket.AF_INET, socket.SOCK_STREAM, 6, "", ("142.250.153.108", 587))
        ],
    )
    _FakeSMTP.sent.clear()
    _FakeSMTP.instances.clear()
    otp_service.reset_store()
    rate_limit_module._hits.clear()
    app = FastAPI()
    app.include_router(auth_router)
    with TestClient(app) as test_client:
        yield test_client
    otp_service.reset_store()


def _code_for(email):
    return otp_service._store[otp_service.normalize_email(email)].code


def test_send_code_success_sends_email(client):
    response = client.post("/auth/send-code", json={"email": "User@Example.com"})
    assert response.status_code == 200
    body = response.json()
    assert body["success"] is True
    assert body["resend_after_seconds"] == 60
    assert len(_FakeSMTP.sent) == 1
    message = _FakeSMTP.sent[0]
    assert "TOMATODOC" in message["From"]
    assert message["To"] == "user@example.com"
    plain = message.get_body(preferencelist=("plain",)).get_content()
    code = _code_for("user@example.com")
    assert len(code) == 6 and code.isdigit()
    assert code in plain
    assert "10 minutes" in plain


def test_send_code_invalid_email(client):
    response = client.post("/auth/send-code", json={"email": "not-an-email"})
    assert response.status_code == 400
    assert response.json()["error"] == "invalid_email"


def test_send_code_without_smtp_configured(client, monkeypatch):
    monkeypatch.setattr(settings, "SMTP_USER", "")
    monkeypatch.setattr(settings, "SMTP_APP_PASSWORD", "")
    response = client.post("/auth/send-code", json={"email": "a@b.com"})
    assert response.status_code == 503
    assert response.json()["error"] == "email_not_configured"


def test_send_code_resend_cooldown(client):
    assert client.post("/auth/send-code", json={"email": "a@b.com"}).status_code == 200
    response = client.post("/auth/send-code", json={"email": "a@b.com"})
    assert response.status_code == 429
    body = response.json()
    assert body["error"] == "rate_limited"
    assert body["resend_after_seconds"] is not None
    assert body["resend_after_seconds"] <= 60


def test_send_code_hourly_limit(client):
    email = "a@b.com"
    for _ in range(5):
        assert (
            client.post("/auth/send-code", json={"email": email}).status_code == 200
        )
        otp_service._store[email].sends[-1] -= 61
    response = client.post("/auth/send-code", json={"email": email})
    assert response.status_code == 429
    assert response.json()["error"] == "rate_limited"


def test_verify_code_success_single_use(client):
    email = "a@b.com"
    client.post("/auth/send-code", json={"email": email})
    code = _code_for(email)
    response = client.post(
        "/auth/verify-code", json={"email": email, "code": code}
    )
    assert response.status_code == 200
    body = response.json()
    assert body["success"] is True
    assert body["verified"] is True
    again = client.post("/auth/verify-code", json={"email": email, "code": code})
    assert again.status_code == 400
    assert again.json()["error"] == "invalid_code"


def test_verify_code_wrong_code_attempts(client):
    email = "a@b.com"
    client.post("/auth/send-code", json={"email": email})
    for remaining in (4, 3, 2, 1):
        response = client.post(
            "/auth/verify-code", json={"email": email, "code": "000000"}
        )
        assert response.status_code == 400
        body = response.json()
        assert body["error"] == "invalid_code"
        assert body["attempts_remaining"] == remaining
    response = client.post(
        "/auth/verify-code", json={"email": email, "code": "000000"}
    )
    assert response.status_code == 429
    assert response.json()["error"] == "too_many_attempts"


def test_verify_code_expired(client):
    email = "a@b.com"
    client.post("/auth/send-code", json={"email": email})
    entry = otp_service._store[email]
    entry.expires_at = 0
    response = client.post(
        "/auth/verify-code", json={"email": email, "code": entry.code}
    )
    assert response.status_code == 400
    assert response.json()["error"] == "code_expired"


def test_verify_code_unknown_email(client):
    response = client.post(
        "/auth/verify-code", json={"email": "nobody@b.com", "code": "123456"}
    )
    assert response.status_code == 400
    assert response.json()["error"] == "invalid_code"


def test_verify_code_rejects_bad_format(client):
    response = client.post(
        "/auth/verify-code", json={"email": "a@b.com", "code": "12"}
    )
    assert response.status_code == 422


def test_generate_code_is_six_digits():
    for _ in range(20):
        code = otp_service.generate_code()
        assert len(code) == 6
        assert code.isdigit()
        assert code != "000000"


def test_is_valid_email():
    assert otp_service.is_valid_email("user@example.com") is True
    assert otp_service.is_valid_email("  USER@Example.COM ") is True
    assert otp_service.is_valid_email("plainaddress") is False
    assert otp_service.is_valid_email("user@") is False
    assert otp_service.is_valid_email("@example.com") is False
    assert otp_service.is_valid_email("") is False


def test_send_code_connects_ipv4_and_keeps_domain_host(client):
    response = client.post("/auth/send-code", json={"email": "a@b.com"})
    assert response.status_code == 200
    assert len(_FakeSMTP.instances) == 1
    server = _FakeSMTP.instances[0]
    assert server.host_arg == "142.250.153.108"
    assert server.host == settings.SMTP_HOST
