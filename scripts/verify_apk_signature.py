#!/usr/bin/env python3
"""Verify an APK and require its signer to match the pinned certificate."""

import os
import re
import subprocess
import sys
from pathlib import Path

CERTIFICATE_MARKER = "certificate sha-256 digest:"
SIGNER_PATTERN = re.compile(r"(?:\bv\d+\s+)?\bsigner\b", re.IGNORECASE)
SIGNER_COUNT_PATTERN = re.compile(
    r"^\s*number of signers\s*:\s*(\d+)\s*$", re.IGNORECASE
)


def normalize_fingerprint(value: str) -> str:
    normalized = re.sub(r"[:\s]", "", value)
    if not re.fullmatch(r"[0-9a-fA-F]{64}", normalized):
        raise ValueError("SHA-256 fingerprint is malformed; expected 64 hex digits.")
    return normalized.upper()


def parse_signer_fingerprint(output: str) -> str:
    signer_counts = [
        int(match.group(1))
        for line in output.splitlines()
        if (match := SIGNER_COUNT_PATTERN.fullmatch(line))
    ]
    if len(signer_counts) != 1 or signer_counts[0] != 1:
        raise ValueError(
            "apksigner output must report exactly one APK signer."
        )

    fingerprints = set()
    for line in output.splitlines():
        marker_position = line.lower().find(CERTIFICATE_MARKER)
        if marker_position < 0:
            continue

        label = line[:marker_position]
        normalized_label = re.sub(r"[^a-z0-9]", "", label.lower())
        if "sourcestamp" in normalized_label or not SIGNER_PATTERN.search(label):
            continue

        digest_text = line[marker_position + len(CERTIFICATE_MARKER) :].strip()
        if not digest_text:
            continue
        try:
            fingerprints.add(normalize_fingerprint(digest_text))
        except ValueError as error:
            raise ValueError(
                "Signer certificate SHA-256 digest is malformed."
            ) from error

    if not fingerprints:
        raise ValueError("No signer certificate SHA-256 digest was found.")
    if len(fingerprints) != 1:
        raise ValueError(
            "apksigner output contains multiple distinct signer certificates."
        )
    return fingerprints.pop()


def verify_apk(apksigner: str, apk_path: str, expected_fingerprint: str) -> None:
    expected = normalize_fingerprint(expected_fingerprint)
    result = subprocess.run(
        [apksigner, "verify", "--verbose", "--print-certs", apk_path],
        check=False,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    if result.returncode != 0:
        print(
            f"::error::Android APK signature verification failed "
            f"(apksigner exit code {result.returncode}).",
            file=sys.stderr,
        )
        for line in result.stdout.splitlines():
            lowered = line.lower()
            if (
                lowered.lstrip().startswith(("error:", "does not verify"))
                or lowered.lstrip().startswith(
                    ("verified using ", "number of signers:")
                )
                or CERTIFICATE_MARKER in lowered
            ):
                print(line, file=sys.stderr)
        raise ValueError("APK cryptographic signature verification failed.")

    actual = parse_signer_fingerprint(result.stdout)
    if actual != expected:
        raise ValueError(
            "APK signer certificate does not match the pinned production certificate."
        )
    print("APK signature and production signer certificate verified.")


def main() -> int:
    if len(sys.argv) != 3:
        print(
            f"Usage: {Path(sys.argv[0]).name} <apksigner> <apk>",
            file=sys.stderr,
        )
        return 2

    expected = os.environ.get("EXPECTED_CERT_SHA256", "")
    if not expected:
        print("::error::EXPECTED_CERT_SHA256 is missing.", file=sys.stderr)
        return 1

    try:
        verify_apk(sys.argv[1], sys.argv[2], expected)
    except (OSError, ValueError) as error:
        print(f"::error::{error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
