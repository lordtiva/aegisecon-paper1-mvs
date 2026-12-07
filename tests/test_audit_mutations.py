"""Adversarial mutation tests for Paper 1 (MVS Bellman Barriers) standalone auditor."""

import copy
import json
import lzma
from pathlib import Path
import sys

import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from auditor import audit_standalone as aud  # noqa: E402

ARCHIVE_PATH = ROOT / "certificates" / "cegis_certificates.json.xz"


def _load_archive() -> dict:
    with lzma.open(ARCHIVE_PATH, "rt", encoding="utf-8") as fh:
        return json.load(fh)


def test_clean_control_case1_and_pure_python():
    ok_rust, msgs_rust = aud.audit_archive(str(ARCHIVE_PATH), pure_python=False, serial=False, quick=True, case_id=1, verbose=False)
    assert ok_rust and "Case 1 OK" in msgs_rust[0]
    ok_py, msgs_py = aud.audit_archive(str(ARCHIVE_PATH), pure_python=True, serial=True, quick=True, case_id=4, verbose=False)
    assert ok_py and "Case 4 AK OK" in msgs_py[0]


def test_m1_case1_witness_w_shift_fails():
    data = _load_archive()
    mut = copy.deepcopy(data)
    mut["case1_affine_gap"]["W_net"]["vals"] = [v + 0.5 for v in mut["case1_affine_gap"]["W_net"]["vals"]]
    with pytest.raises(AssertionError):
        aud.audit_case(1, mut, pure=False, serial=True, quick=True, pool=None)


def test_m2_case1_superbarrier_psi_shift_fails():
    data = _load_archive()
    mut = copy.deepcopy(data)
    mut["case1_affine_gap"]["Psi_net"]["vals"] = [v - 0.5 for v in mut["case1_affine_gap"]["Psi_net"]["vals"]]
    with pytest.raises(AssertionError):
        aud.audit_case(1, mut, pure=False, serial=True, quick=True, pool=None)


def test_m3_case1_barrier_b_shift_fails():
    data = _load_archive()
    mut = copy.deepcopy(data)
    mut["case1_affine_gap"]["B_pwl"]["vals"] = [v + 25.0 for v in mut["case1_affine_gap"]["B_pwl"]["vals"]]
    with pytest.raises(AssertionError):
        aud.audit_case(1, mut, pure=False, serial=True, quick=True, pool=None)


def test_m4_case4_ak_regime_tampering_fails():
    data = _load_archive()
    mut = copy.deepcopy(data)
    mut["case4_ak_regime"]["W_net"]["vals"] = [v + 0.5 for v in mut["case4_ak_regime"]["W_net"]["vals"]]
    with pytest.raises(AssertionError):
        aud.audit_case(4, mut, pure=True, serial=True, quick=True, pool=None)


def test_m5_case5_endo_ruin_tampering_fails():
    data = _load_archive()
    mut = copy.deepcopy(data)
    first_key = sorted(mut["case5_endogenous_ruin"].keys())[0]
    mut["case5_endogenous_ruin"][first_key]["B_net"]["vals"] = [
        v + 25.0 for v in mut["case5_endogenous_ruin"][first_key]["B_net"]["vals"]
    ]
    with pytest.raises(AssertionError):
        aud.audit_case(5, mut, pure=False, serial=True, quick=True, pool=None)
