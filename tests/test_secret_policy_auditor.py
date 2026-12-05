import base64
import json
import unittest

from fn.audit.secret_policy_auditor import (
    audit_policy,
    handle,
    validate_content,
    validate_expiry,
    validate_rotation,
)

GOOD = {
    "rotation": {"enabled": True, "interval_days": 30, "target_system_type": "FUNCTION_ID"},
    "expiry": {"version_expiry_days": 90, "retrieval_blocked": True},
    "content": {"content_type": "BASE64", "content": base64.b64encode(b"x").decode()},
}


class TestRotation(unittest.TestCase):
    def test_good(self):
        self.assertEqual(validate_rotation(dict(GOOD["rotation"])), [])

    def test_disabled(self):
        self.assertTrue(validate_rotation({**GOOD["rotation"], "enabled": False}))

    def test_interval_bounds(self):
        self.assertTrue(validate_rotation({**GOOD["rotation"], "interval_days": 6}))
        self.assertTrue(validate_rotation({**GOOD["rotation"], "interval_days": 91}))
        self.assertTrue(validate_rotation({**GOOD["rotation"], "interval_days": True}))

    def test_bad_target(self):
        self.assertTrue(validate_rotation({**GOOD["rotation"], "target_system_type": "STREAM"}))

    def test_non_dict(self):
        self.assertTrue(validate_rotation(["x"]))


class TestExpiry(unittest.TestCase):
    def test_good(self):
        self.assertEqual(validate_expiry(dict(GOOD["expiry"])), [])

    def test_days_bounds(self):
        self.assertTrue(validate_expiry({**GOOD["expiry"], "version_expiry_days": 0}))
        self.assertTrue(validate_expiry({**GOOD["expiry"], "version_expiry_days": 366}))

    def test_retrieval_not_blocked(self):
        self.assertTrue(validate_expiry({**GOOD["expiry"], "retrieval_blocked": False}))


class TestContent(unittest.TestCase):
    def test_good(self):
        self.assertEqual(validate_content(dict(GOOD["content"])), [])

    def test_not_base64_type(self):
        self.assertTrue(validate_content({**GOOD["content"], "content_type": "PLAIN"}))

    def test_invalid_base64(self):
        self.assertTrue(validate_content({"content_type": "BASE64", "content": "!!!not-b64!!!"}))

    def test_empty(self):
        self.assertTrue(validate_content({"content_type": "BASE64", "content": ""}))

    def test_plaintext_marker(self):
        self.assertTrue(validate_content({"content_type": "BASE64", "content": "BEGIN PRIVATE KEY"}))


class TestAuditAndHandle(unittest.TestCase):
    def test_good_policy_passes(self):
        self.assertEqual(audit_policy(dict(GOOD)), [])

    def test_missing_sections(self):
        self.assertTrue(audit_policy({}))

    def test_handle_good(self):
        out = handle(json.dumps(GOOD))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "pass")

    def test_handle_bad(self):
        c = json.loads(json.dumps(GOOD))
        c["rotation"]["enabled"] = False
        out = handle(json.dumps(c))
        self.assertTrue(out["ok"])
        self.assertEqual(out["verdict"], "fail")

    def test_handle_invalid_json(self):
        self.assertFalse(handle("{oops")["ok"])

    def test_handle_non_object(self):
        self.assertFalse(handle(json.dumps([1]))["ok"])


if __name__ == "__main__":
    unittest.main()
