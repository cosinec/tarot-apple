#!/usr/bin/env python3
"""Turn `xcrun xcresulttool get test-results summary --compact` JSON into GitHub annotations.

    report_test_failures.py < summary.json
    report_test_failures.py --self-test
"""
import json
import re
import subprocess
import sys

MAX_TEXT = 600


def escape_data(text):
    return text.replace("%", "%25").replace("\r", "%0D").replace("\n", "%0A")


def escape_property(text):
    return escape_data(text).replace(":", "%3A").replace(",", "%2C")


def repo_files():
    try:
        out = subprocess.run(["git", "ls-files"], capture_output=True, text=True, timeout=20).stdout
    except (OSError, subprocess.SubprocessError):
        return []
    return out.splitlines()


def resolve_path(name, files):
    if "/" in name and name in files:
        return name
    matches = [f for f in files if f == name or f.endswith("/" + name)]
    return matches[0] if len(matches) == 1 else name


def annotations(summary, files=None):
    files = repo_files() if files is None else files
    out = []
    for failure in summary.get("testFailures", []) or []:
        text = " ".join(str(failure.get("failureText", "")).split())
        where = ""
        match = re.search(r"([\w./+-]+\.swift):(\d+)", text)
        if match:
            path = resolve_path(match.group(1), files)
            where = " file=%s,line=%s" % (escape_property(path), match.group(2))
        name = failure.get("testName") or "?"
        target = failure.get("targetName")
        if target:
            name = "%s/%s" % (target, name)
        out.append("::error%s::%s" % (where, escape_data("%s: %s" % (name, text[:MAX_TEXT]))))
    return out


def self_test():
    fixture = {
        "title": "Test - TarotApple",
        "result": "Failed",
        "testFailures": [
            {
                "testName": "testLaunchSwitchTabsAndVerifyDormantAIIsInvisible()",
                "targetName": "TarotAppleUITests",
                "failureText": "TarotAppleSmokeUITests.swift:18: XCTAssertFalse failed -\n Dormant AI entry must never be visible when disabled",
                "testIdentifier": 1,
            },
            {"testName": "testNoLocation()", "failureText": "Crash: TarotApple (1234) signal 11"},
            {"testName": "testPercent()", "failureText": "Expected 100% but got %0A"},
        ],
    }
    files = ["Apps/iOS/UITests/TarotAppleSmokeUITests.swift", "README.md"]
    got = annotations(fixture, files)
    want = [
        "::error file=Apps/iOS/UITests/TarotAppleSmokeUITests.swift,line=18::TarotAppleUITests/"
        "testLaunchSwitchTabsAndVerifyDormantAIIsInvisible(): TarotAppleSmokeUITests.swift:18: "
        "XCTAssertFalse failed - Dormant AI entry must never be visible when disabled",
        "::error::testNoLocation(): Crash: TarotApple (1234) signal 11",
        "::error::testPercent(): Expected 100%25 but got %250A",
    ]
    assert got == want, "\n".join(got)
    assert annotations({}, files) == []
    assert annotations({"testFailures": None}, files) == []
    assert resolve_path("A.swift", ["x/A.swift", "y/A.swift"]) == "A.swift"
    assert resolve_path("Missing.swift", files) == "Missing.swift"
    print("report_test_failures.py self-test passed")


def main():
    if sys.argv[1:] == ["--self-test"]:
        self_test()
        return
    try:
        summary = json.load(sys.stdin)
    except ValueError:
        print("::warning::Could not read the test result summary (xcresulttool needs Xcode 16 or later)")
        return
    for line in annotations(summary):
        print(line)


if __name__ == "__main__":
    main()
