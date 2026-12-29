"""Tests for apksigner certificate-output parsing."""

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "scripts"))

import verify_apk_signature
from verify_apk_signature import parse_signer_fingerprint


PRODUCTION_FINGERPRINT = (
    "6C826AB9DFC3D4A99F0F7E55B003A71F"
    "90B54C0B6491E3F21C511ABC8B3595C2"
)
RUN_33_OUTPUT = (
    "Verified using v2 scheme (APK Signature Scheme v2): true\n"
    "Number of signers: 1\n"
    "V2 Signer: certificate SHA-256 digest: "
    f"{PRODUCTION_FINGERPRINT.lower()}\n"
)


@pytest.mark.parametrize(
    "signer_line",
    [
        f"Signer #1 certificate SHA-256 digest: {PRODUCTION_FINGERPRINT}",
        f"V3 Signer: certificate SHA-256 digest: {PRODUCTION_FINGERPRINT}",
    ],
)
def test_parses_supported_apksigner_signer_formats(signer_line):
    output = f"Number of signers: 1\n{signer_line}\n"

    assert parse_signer_fingerprint(output) == PRODUCTION_FINGERPRINT


def test_parses_exact_run_33_output_format():
    assert parse_signer_fingerprint(RUN_33_OUTPUT) == PRODUCTION_FINGERPRINT


def test_normalizes_colon_separated_fingerprint():
    colon_separated = ":".join(
        PRODUCTION_FINGERPRINT[index : index + 2]
        for index in range(0, len(PRODUCTION_FINGERPRINT), 2)
    )
    output = (
        "Number of signers: 1\n"
        f"Signer #1 certificate SHA-256 digest: {colon_separated}\n"
    )

    assert parse_signer_fingerprint(output) == PRODUCTION_FINGERPRINT


def test_deduplicates_same_certificate_reported_for_multiple_schemes():
    output = (
        "Number of signers: 1\n"
        f"Signer #1 certificate SHA-256 digest: {PRODUCTION_FINGERPRINT}\n"
        f"V2 Signer: certificate SHA-256 digest: {PRODUCTION_FINGERPRINT}\n"
    )

    assert parse_signer_fingerprint(output) == PRODUCTION_FINGERPRINT


def test_source_stamp_is_not_treated_as_apk_signer():
    output = (
        "Number of signers: 1\n"
        "Source Stamp Signer certificate SHA-256 digest: "
        f"{PRODUCTION_FINGERPRINT}\n"
    )

    with pytest.raises(ValueError, match="No signer certificate"):
        parse_signer_fingerprint(output)


@pytest.mark.parametrize(
    "output",
    [
        "Number of signers: 1\n",
        "Number of signers: 1\nSigner #1 certificate SHA-256 digest:\n",
    ],
)
def test_rejects_missing_signer_digest(output):
    with pytest.raises(ValueError, match="No signer certificate"):
        parse_signer_fingerprint(output)


def test_rejects_malformed_signer_digest():
    output = "Number of signers: 1\nV2 Signer: certificate SHA-256 digest: 1234\n"

    with pytest.raises(ValueError, match="malformed"):
        parse_signer_fingerprint(output)


def test_rejects_multiple_signers():
    output = (
        "Number of signers: 2\n"
        f"Signer #1 certificate SHA-256 digest: {PRODUCTION_FINGERPRINT}\n"
        "Signer #2 certificate SHA-256 digest: "
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA\n"
    )

    with pytest.raises(ValueError, match="exactly one APK signer"):
        parse_signer_fingerprint(output)


def test_rejects_multiple_distinct_signer_certificates():
    output = (
        "Number of signers: 1\n"
        f"Signer #1 certificate SHA-256 digest: {PRODUCTION_FINGERPRINT}\n"
        "V2 Signer: certificate SHA-256 digest: "
        "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA\n"
    )

    with pytest.raises(ValueError, match="multiple distinct"):
        parse_signer_fingerprint(output)


def test_verify_apk_requires_successful_apksigner_verification(monkeypatch):
    calls = []

    def fake_run(arguments, **kwargs):
        calls.append((arguments, kwargs))
        return verify_apk_signature.subprocess.CompletedProcess(
            arguments, 1, stdout="ERROR: APK signature verification failed"
        )

    monkeypatch.setattr(verify_apk_signature.subprocess, "run", fake_run)

    with pytest.raises(ValueError, match="cryptographic"):
        verify_apk_signature.verify_apk(
            "/sdk/build-tools/apksigner",
            "app-release.apk",
            PRODUCTION_FINGERPRINT,
        )

    assert calls[0][0] == [
        "/sdk/build-tools/apksigner",
        "verify",
        "--verbose",
        "--print-certs",
        "app-release.apk",
    ]


def test_verify_apk_rejects_fingerprint_mismatch(monkeypatch):
    verified_output = (
        "Number of signers: 1\n"
        f"V2 Signer: certificate SHA-256 digest: {PRODUCTION_FINGERPRINT}\n"
    )
    monkeypatch.setattr(
        verify_apk_signature.subprocess,
        "run",
        lambda arguments, **kwargs: verify_apk_signature.subprocess.CompletedProcess(
            arguments, 0, stdout=verified_output
        ),
    )

    with pytest.raises(ValueError, match="does not match"):
        verify_apk_signature.verify_apk(
            "/sdk/build-tools/apksigner",
            "app-release.apk",
            "A" * 64,
        )


def test_verify_apk_accepts_pinned_fingerprint_after_apksigner_success(monkeypatch):
    monkeypatch.setattr(
        verify_apk_signature.subprocess,
        "run",
        lambda arguments, **kwargs: verify_apk_signature.subprocess.CompletedProcess(
            arguments, 0, stdout=RUN_33_OUTPUT
        ),
    )

    verify_apk_signature.verify_apk(
        "/sdk/build-tools/apksigner",
        "app-release.apk",
        PRODUCTION_FINGERPRINT,
    )
