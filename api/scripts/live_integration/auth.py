#!/usr/bin/env python3
"""
Live integration flow against deployed Store it API (e.g. Render).

Register and login hit real Supabase Auth. Each run uses a new email.

Required env:
  STORE_IT_API_BASE_URL
  STORE_IT_INTTEST_PASSWORD
"""

from __future__ import annotations

import os
import sys
import time
import uuid
from pathlib import Path

import httpx

import contract

ENV_API_BASE_URL = "STORE_IT_API_BASE_URL"
ENV_INTTEST_PASSWORD = "STORE_IT_INTTEST_PASSWORD"
MAX_ATTEMPTS = 4
RETRY_DELAY_SECONDS = 8


def load_api_env_file() -> None:
    """Load api/.env into os.environ when variables are not already set."""
    env_path = Path(__file__).resolve().parents[2] / ".env"
    if not env_path.is_file():
        return
    for line in env_path.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if not stripped or stripped.startswith("#") or "=" not in stripped:
            continue
        key, _, value = stripped.partition("=")
        key = key.strip()
        value = value.strip().strip('"').strip("'")
        os.environ.setdefault(key, value)


def require_env(name: str) -> str:
    value = os.environ.get(name, "").strip()
    if not value:
        print(f"Missing env var: {name}", file=sys.stderr)
        sys.exit(1)
    return value


def base_url() -> str:
    return require_env(ENV_API_BASE_URL).rstrip("/")


def new_test_login() -> str:
    return f"store-it-inttest-{uuid.uuid4()}@example.com"


def auth_body(login: str, password: str) -> dict[str, str]:
    return {contract.LOGIN: login, contract.PASSWORD: password}


def request(
    client: httpx.Client,
    method: str,
    path: str,
    *,
    json_body: dict | None = None,
    token: str | None = None,
) -> httpx.Response:
    headers = {}
    if json_body is not None:
        headers["Content-Type"] = "application/json"
    if token:
        headers["Authorization"] = f"Bearer {token}"

    url = f"{base_url()}{path}"
    last_error: Exception | None = None
    for attempt in range(1, MAX_ATTEMPTS + 1):
        try:
            return client.request(method, url, json=json_body, headers=headers, timeout=60.0)
        except (httpx.TimeoutException, httpx.ConnectError) as error:
            last_error = error
            if attempt < MAX_ATTEMPTS:
                print(f"  request failed ({error}); retry in {RETRY_DELAY_SECONDS}s …")
                time.sleep(RETRY_DELAY_SECONDS)
    assert last_error is not None
    raise last_error


def assert_status(response: httpx.Response, expected: int, step: str) -> None:
    if response.status_code == expected:
        return
    body = response.text
    print(f"FAIL {step}: expected HTTP {expected}, got {response.status_code}\n{body}", file=sys.stderr)
    sys.exit(1)


def parse_session(response: httpx.Response, step: str) -> dict:
    try:
        data = response.json()
    except ValueError:
        print(f"FAIL {step}: response is not JSON\n{response.text}", file=sys.stderr)
        sys.exit(1)
    token = data.get(contract.ACCESS_TOKEN)
    if not token:
        print(f"FAIL {step}: no {contract.ACCESS_TOKEN} in {data}", file=sys.stderr)
        sys.exit(1)
    return data


def step_health(client: httpx.Client) -> None:
    print("1. GET /health")
    response = request(client, "GET", contract.PATH_HEALTH)
    assert_status(response, 200, "health")
    data = response.json()
    if data.get("status") != "ok":
        print(f"FAIL health: unexpected body {data}", file=sys.stderr)
        sys.exit(1)
    print("   ok")


def step_register(client: httpx.Client, login: str, password: str) -> dict | None:
    print(f"2. POST /api/v1/auth/register ({login})")
    response = request(client, "POST", contract.PATH_AUTH_REGISTER, json_body=auth_body(login, password))
    if response.status_code == 200:
        session = parse_session(response, "register")
        print(f"   registered, userId={session.get(contract.USER_ID)}")
        return session
    if response.status_code in (401, 400):
        print(
            "   register returned no session (often email confirmation is enabled in Supabase).",
        )
        print(f"   HTTP {response.status_code}: {response.text}")
        return None
    assert_status(response, 200, "register")
    return None


def step_login(client: httpx.Client, login: str, password: str) -> dict:
    print(f"3. POST /api/v1/auth/login ({login})")
    response = request(client, "POST", contract.PATH_AUTH_LOGIN, json_body=auth_body(login, password))
    assert_status(response, 200, "login")
    session = parse_session(response, "login")
    print(f"   logged in, userId={session.get(contract.USER_ID)}")
    return session


def step_profile(client: httpx.Client, token: str, expected_user_id: str | None) -> None:
    print("4. GET /api/v1/profile")
    response = request(client, "GET", contract.PATH_PROFILE, token=token)
    assert_status(response, 200, "profile")
    data = response.json()
    profile_id = data.get("id")
    print(f"   profile id={profile_id}")
    if expected_user_id and profile_id != expected_user_id:
        print(f"FAIL profile: id {profile_id} != auth userId {expected_user_id}", file=sys.stderr)
        sys.exit(1)


def step_households(client: httpx.Client, token: str) -> None:
    print("5. GET /api/v1/households")
    response = request(client, "GET", contract.PATH_HOUSEHOLDS, token=token)
    assert_status(response, 200, "households")
    data = response.json()
    if not isinstance(data, list):
        print(f"FAIL households: expected JSON array, got {type(data)}", file=sys.stderr)
        sys.exit(1)
    print(f"   households count={len(data)}")


def main() -> None:
    load_api_env_file()
    password = require_env(ENV_INTTEST_PASSWORD)
    login = new_test_login()

    print(f"Target: {base_url()}")
    print("This run creates a real Supabase Auth user.\n")

    with httpx.Client() as client:
        step_health(client)
        register_session = step_register(client, login, password)
        login_session = step_login(client, login, password)

        user_id = login_session.get(contract.USER_ID) or (
            register_session.get(contract.USER_ID) if register_session else None
        )
        token = login_session[contract.ACCESS_TOKEN]
        step_profile(client, token, user_id)
        step_households(client, token)

    print("\nAll steps passed.")
    print(f"Test user email: {login}")


if __name__ == "__main__":
    main()