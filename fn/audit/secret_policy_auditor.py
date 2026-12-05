"""Vault secret policy auditor (dependency-free).

Checks a secret policy document (JSON) against rotation guardrails: scheduled
rotation enabled with a 7-90 day interval, an expiry rule present, retrieval
blocked on expiry, base64 content, no plaintext markers. Runs offline; input
shape:

  {"rotation": {"enabled": true, "interval_days": 30,
                "target_system_type": "FUNCTION_ID"},
   "expiry": {"version_expiry_days": 90, "retrieval_blocked": true},
   "content": {"content_type": "BASE64", "content": "..."}}

NOTE: this tool does not call OCI. The bundled sample is simulated,
hand-written data, clearly labeled.
"""

import base64
import binascii
import json
import sys

MIN_INTERVAL_DAYS = 7
MAX_INTERVAL_DAYS = 90
PLAINTEXT_MARKERS = ("BEGIN PRIVATE KEY", "BEGIN RSA", "password=")


def validate_rotation(rot):
    """Return problems with the rotation block."""
    if not isinstance(rot, dict):
        return ["rotation must be a JSON object"]
    problems = []
    if rot.get("enabled") is not True:
        problems.append("scheduled rotation must be enabled")
    days = rot.get("interval_days")
    if isinstance(days, bool) or not isinstance(days, int):
        problems.append("interval_days must be an integer")
    elif days < MIN_INTERVAL_DAYS or days > MAX_INTERVAL_DAYS:
        problems.append(
            "interval_days must be %d-%d" % (MIN_INTERVAL_DAYS, MAX_INTERVAL_DAYS)
        )
    if rot.get("target_system_type") not in ("FUNCTION_ID", "ADB"):
        problems.append("rotation target must be FUNCTION_ID or ADB")
    return problems


def validate_expiry(exp):
    """Return problems with the expiry block."""
    if not isinstance(exp, dict):
        return ["expiry must be a JSON object"]
    problems = []
    days = exp.get("version_expiry_days")
    if isinstance(days, bool) or not isinstance(days, int) or days < 1 or days > 365:
        problems.append("version_expiry_days must be 1-365")
    if exp.get("retrieval_blocked") is not True:
        problems.append("retrieval must be blocked on expiry")
    return problems


def validate_content(content):
    """Return problems with the content block."""
    if not isinstance(content, dict):
        return ["content must be a JSON object"]
    problems = []
    if content.get("content_type") != "BASE64":
        problems.append("content_type must be BASE64")
        return problems
    raw = content.get("content")
    if not isinstance(raw, str) or not raw:
        problems.append("content must be a non-empty base64 string")
        return problems
    try:
        base64.b64decode(raw, validate=True)
    except (binascii.Error, ValueError):
        problems.append("content is not valid base64")
    for marker in PLAINTEXT_MARKERS:
        if marker in raw:
            problems.append("content contains a plaintext marker %r" % marker)
    return problems


def audit_policy(policy):
    """Audit a parsed policy and return a list of findings."""
    findings = []
    findings.extend(validate_rotation(policy.get("rotation", {})))
    findings.extend(validate_expiry(policy.get("expiry", {})))
    findings.extend(validate_content(policy.get("content", {})))
    return findings


def handle(raw):
    """Entry point: raw JSON policy -> result dict."""
    try:
        policy = json.loads(raw)
    except (TypeError, ValueError):
        return {"ok": False, "error": "invalid JSON"}
    if not isinstance(policy, dict):
        return {"ok": False, "error": "policy must be a JSON object"}
    findings = audit_policy(policy)
    return {
        "ok": True,
        "verdict": "pass" if not findings else "fail",
        "findings": findings,
    }


if __name__ == "__main__":
    data = sys.stdin.read()
    print(json.dumps(handle(data), indent=2, sort_keys=True))
