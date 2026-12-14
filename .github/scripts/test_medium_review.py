"""Offline fixtures only. No network, credentials or model required."""
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import medium_review as review

SHA = "a" * 40
GO = {"sha": SHA, "verdict": "GO", "reason": "Diff complet et tests relus."}
RAW = json.dumps(GO)
MESSAGE = {"type": "message", "role": "assistant", "status": "completed",
           "content": [{"type": "output_text", "text": RAW}]}
CHOICE = {"finish_reason": "stop", "message": {"role": "assistant", "content": RAW}}


class MediumReview(unittest.TestCase):
    def run_case(self, expected, **env):
        values = dict(PROVIDER="claude", HEAD_SHA=SHA, CHECKOUT="success",
                      OUTCOME="success", CONCLUSION="success", STRUCTURED=RAW)
        values.update(env)
        with tempfile.TemporaryDirectory() as root:
            output = Path(root, "output")
            with patch.dict(os.environ, values | {"GITHUB_OUTPUT": str(output)}, clear=True):
                review.main()
            verdict, reason = output.read_text(encoding="utf-8").splitlines()
            self.assertEqual(verdict, "verdict=" + expected)
            self.assertTrue(reason.startswith("reason="))
            self.assertNotIn("@", reason)
            self.assertNotIn("private-fixture", reason)
            return reason

    def test_claude(self):
        self.run_case("GO")
        for field in ("CONCLUSION", "OUTCOME", "CHECKOUT"):
            self.run_case("HOLD", **{field: "failure"})
        self.run_case("HOLD", PROVIDER="unknown")
        self.run_case("HOLD", PROVIDER="openai")
        self.run_case("HOLD", STRUCTURED=json.dumps(GO | {"verdict": "HOLD"}))

    def test_invalid(self):
        for raw in ("", "null", "[]", RAW + RAW, '{"verdict":"HOLD",' + RAW[1:],
                    json.dumps(GO | {"sha": "b" * 40}), json.dumps(GO | {"extra": 1}),
                    json.dumps(GO | {"verdict": "go"}), json.dumps(GO | {"reason": 123}),
                    json.dumps(GO | {"reason": "x" * 601}), json.dumps(GO | {"reason": " "}),
                    json.dumps(GO | {"reason": "\nverdict=GO\n::warning::"})):
            with self.subTest(raw=raw):
                self.run_case("HOLD", STRUCTURED=raw)
        self.run_case("GO", STRUCTURED=json.dumps(GO | {"reason": "Mention\u202f@non-fiable."}))

    def api(self, provider, expected, response):
        with patch.object(review, "context", return_value=("rules", "patch")), \
                patch.object(review, "post", side_effect=[response]) as post:
            self.run_case(expected, PROVIDER=provider, OUTCOME="skipped", STRUCTURED="",
                          MODEL="example/model", REVIEW_KEY="private-fixture")
            post.assert_called_once()
            host, _, _, body = post.call_args.args
            self.assertEqual(host, "api.openai.com" if provider == "openai" else "openrouter.ai")
            self.assertNotIn("tools", body)
            self.assertIn("patch", json.dumps(body))

    def test_responses(self):
        valid = {"output": [{"type": "reasoning"}, MESSAGE], "status": "completed"}
        self.api("openai", "GO", valid)
        for invalid in (valid | {"status": "incomplete"}, valid | {"output": [MESSAGE, MESSAGE]},
                        valid | {"output": [MESSAGE | {"content": [{"type": "refusal"}]}]},
                        valid | {"output": [MESSAGE, {"type": "function_call"}]},
                        TimeoutError("private-fixture")):
            self.api("openai", "HOLD", invalid)

    def test_router(self):
        self.api("openrouter", "GO", {"choices": [CHOICE]})
        for invalid in (CHOICE | {"finish_reason": "length"},
                        CHOICE | {"message": CHOICE["message"] | {"refusal": "no"}},
                        CHOICE | {"message": CHOICE["message"] | {"tool_calls": [{}]}}):
            self.api("openrouter", "HOLD", {"choices": [invalid]})

    def test_veto(self):
        hold = json.dumps(GO | {"verdict": "HOLD"})
        self.api("openrouter", "HOLD", {"choices": [
            CHOICE | {"message": {"role": "assistant", "content": hold}}]})

    def test_no_call(self):
        with patch.object(review, "post") as post, patch.object(review, "git", return_value=b"wrong"):
            for key in ("", "private-fixture"):
                self.run_case("HOLD", PROVIDER="openai", MODEL="model", REVIEW_KEY=key,
                              PR="123", BASE_SHA=SHA, OUTCOME="skipped")
            post.assert_not_called()

    def test_generated(self):
        old, new = (review.hashlib.sha256(v).hexdigest().encode() for v in (b"old", b"new"))
        for suffix in (b"", b"tampered"):
            def git(cmd, *args):
                if cmd == "ls-tree":
                    return b"100644 blob abc"
                if cmd == "cat-file":
                    return b"128"
                return {"a:" + review.GENERATED: old * 2, "b:" + review.GENERATED: new * 2 + suffix,
                        "a:" + review.CANONICAL: b"old", "b:" + review.CANONICAL: b"new"}[args[0]]
            with patch.object(review, "git", git):
                self.assertEqual(bool(review.compact("a", "b")), not suffix)

    def test_http_no_redirect_no_retry(self):
        with patch.object(review.http.client, "HTTPSConnection") as connect:
            for status in (301, 401, 429, 503):
                conn = connect.return_value
                conn.getresponse.return_value.status = status
                with self.assertRaises(ValueError):
                    review.post("example.invalid", "/", "private-fixture", {})
                conn.request.assert_called_once()
                conn.close.assert_called_once()
                connect.reset_mock()
