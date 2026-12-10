#!/usr/bin/env python3
# Copyright © 2026 Liju James, to the extent applicable. All rights reserved.
"""Reproduce the numerical comparisons in the modulo-47 data audit."""

import json
import re
from decimal import Decimal
from fractions import Fraction
from math import isqrt
from pathlib import Path

import mpmath as mp
from flint import acb, arb, ctx, dirichlet_char

Q = 47
LOGS = {pow(5, exponent, Q): exponent for exponent in range(Q - 1)}
HALF = "1/2"
ONE = "1"
PAIRS = {2: 24, 24: 2, 42: 28, 28: 42}
WRONG = {(2, HALF), (2, ONE), (42, ONE)}
ENCLOSURES = {
    (2, HALF): ("-0.030045880990935", "-0.030045880990934"),
    (2, ONE): ("-0.0165173932479530", "-0.0165173932479529"),
    (42, ONE): ("-0.004963282090939", "-0.004963282090938"),
}
NEIGHBOURS = {
    43: (2, 20, 25, 28, 42),
    45: (2, 4, 19, 22, 38, 41, 44),
    48: (5, 7, 13, 17, 37, 43, 47),
    49: (2, 3, 8, 16, 19, 48),
    53: (2, 19, 36, 49, 52),
}
API_FLOOR = Decimal("2e-30")


def phase(label, n):
    log = LOGS.get(n % Q)
    return None if log is None else Fraction(LOGS[label] * log, Q - 1) % 1


def exponent_of_coefficient(encoded, order):
    encoded = str(encoded)
    if encoded.startswith("a^"):
        return Fraction(int(encoded[2:]), order) % 1
    return {"0": None, "1": Fraction(0), "-1": Fraction(1, 2)}[encoded]


def components(value):
    numeric = value.replace(" ", "").replace("−", "-").replace("*I", "i")
    real, imaginary = re.fullmatch(r"([+-]?[0-9.]+)([+-][0-9.]+)i", numeric).groups()
    return real, imaginary


def within_decimal_units(observed, expected, units, floor=Decimal(0)):
    for component, ball in zip(components(observed), (expected.real, expected.imag), strict=True):
        last_place = Decimal(10) ** Decimal(component).as_tuple().exponent
        tolerance = max(units * last_place, floor)
        if not abs(arb(component) - ball) < arb(str(tolerance)):
            return False
    return True


def check_api_value(observed, expected):
    assert within_decimal_units(observed, expected, 2, API_FLOOR), observed


def numerical_value(label, point):
    values = [
        mp.expjpi(mp.mpf(2 * argument.numerator) / argument.denominator)
        for n in range(1, Q) for argument in (phase(label, n),)
    ]
    if point == ONE:
        return -mp.fsum(value * mp.digamma(mp.mpf(n) / Q)
                        for n, value in enumerate(values, 1)) / Q
    return mp.fsum(value * mp.zeta(mp.mpf("0.5"), mp.mpf(n) / Q)
                   for n, value in enumerate(values, 1)) / mp.sqrt(Q)


def flint_value(label, point):
    return dirichlet_char(Q, label).l_function(arb(1) if point == ONE else arb(1) / 2)


def verify_character(record, label):
    assert record["label"] == f"1-47-47.{label}-r0-0-0"
    assert record["origin"] == f"Character/Dirichlet/47/{label}"
    assert record["central_character"] == f"47.{label}"
    assert record["conjugate"] == f"dirichlet_L_47.{PAIRS[label]}"
    assert record["degree"] == 1 and record["conductor"] == Q and record["primitive"]
    assert record["motivic_weight"] == record["analytic_normalization"] == 0
    assert record["gamma_factors"] == [[0], []]
    assert record["order_of_vanishing"] == 0
    order = int(re.fullmatch(r"x\^(\d+) - 1", record["coeff_info"][0])[1])
    assert order == 23
    gen_real, gen_imag = components(record["coeff_info"][1])
    assert abs(acb(gen_real, gen_imag) - acb(arb(2) / order).exp_pi_i()) < arb("1e-15")
    for n in range(2, 11):
        real, imaginary = record[f"a{n}"]
        argument = phase(label, n)
        coefficient = acb(arb(2 * argument.numerator) / argument.denominator).exp_pi_i()
        assert abs(acb(str(real), str(imaginary)) - coefficient) < arb("4e-15")
    coefficients = record["dirichlet_coefficients"]
    assert len(coefficients) == 100
    assert all(exponent_of_coefficient(encoded, order) == phase(label, n)
               for n, encoded in enumerate(coefficients, 1))
    assert any(phase(label, n) != phase(PAIRS[label], n) for n in range(1, 101))
    tau = acb(0)
    for n in range(1, Q):
        argument = phase(label, n) + Fraction(n, Q)
        tau += acb(arb(2 * argument.numerator) / argument.denominator).exp_pi_i()
    check_api_value(record["root_number"], tau / arb(Q).sqrt())


def verify():
    assert set(LOGS) == set(range(1, Q))
    snap = json.loads(Path(__file__).with_name("evidence.json").read_text(encoding="utf-8"))
    api = {int(label): capture["fields"] for label, capture in snap["api"].items()}
    assert set(api) == set(PAIRS)
    assert set(snap["pages"]) == {"2", "28", "42"}
    calculated = {}
    for label, row in sorted(api.items()):
        verify_character(row, label)
        for point, captured in ((ONE, dict(row["values"])[1]), (HALF, row["leading_term"])):
            value = flint_value(label, point)
            calculated[label, point] = value
            check = numerical_value(label, point)
            point_value = acb(mp.nstr(check.real, 75), mp.nstr(check.imag, 75))
            assert abs(value - point_value) < arb(2) ** -235
            expected = value.conjugate() if (label, point) in WRONG else value
            check_api_value(captured, expected)
            _, observed_imag = components(captured)
            assert (arb(observed_imag) * value.imag < 0) == ((label, point) in WRONG)
            if str(label) in snap["pages"]:
                display = snap["pages"][str(label)]["values"][point]
                assert within_decimal_units(display, expected, 1), (label, point, display)
                display_imag = components(display)[1]
                assert (arb(display_imag) * value.imag < 0) == ((label, point) in WRONG)
            if (label, point) in WRONG:
                lower, upper = ENCLOSURES[label, point]
                assert arb(lower) < value.imag < arb(upper)
                print(f"47.{label} at s={point} | {captured} | Im L in ({lower}, {upper})")

    for a, b in ((2, 24), (42, 28)):
        assert api[a]["values"] == api[b]["values"]
        for point in (HALF, ONE):
            assert abs(calculated[a, point].conjugate() - calculated[b, point]) < arb(2) ** -235
    assert api[2]["leading_term"] == api[24]["leading_term"]
    assert api[42]["leading_term"] != api[28]["leading_term"]
    stored_imag = arb(components(dict(api[28]["values"])[1])[1])
    magnitude_error = abs(stored_imag - calculated[28, ONE].imag)
    assert arb("1.92e-31") < magnitude_error < arb("1.93e-31")
    print(f"47.28 and 47.42 endpoint imaginary magnitude residual: {magnitude_error.str(8)}")

    signs = [flint_value(label, ONE).imag for label in range(2, Q)]
    assert sum(x > 0 for x in signs) == sum(x < 0 for x in signs) == 22
    assert signs[-1].is_zero()
    assert sum(n * (-1) ** LOGS[n] for n in range(1, Q)) == -235
    reduced_forms = set()
    for a in range(1, isqrt(Q // 3) + 1):
        for b in range(-a, a + 1):
            c, remainder = divmod(b * b + Q, 4 * a)
            on_boundary = abs(b) == a or a == c
            if remainder == 0 and a <= c and (not on_boundary or b >= 0):
                reduced_forms.add((a, b, c))
    assert reduced_forms == {(1, 1, 12), (2, -1, 6), (2, 1, 6), (3, -1, 4), (3, 1, 4)}
    assert abs(flint_value(46, ONE) - len(reduced_forms) * arb.pi() / arb(Q).sqrt()) < arb(2) ** -235
    assert sum(len(labels) for labels in NEIGHBOURS.values()) == 30
    for modulus, labels in NEIGHBOURS.items():
        for label in labels:
            assert dirichlet_char(modulus, label).l_function(arb(1)).is_finite()
    print("Verified four API records, 400 exact coefficients, seven capture excerpts, and three sign errors.")
    print("Computed 45 nonprincipal modulo-47 endpoint values and 30 neighbouring endpoint values.")


if __name__ == "__main__":
    ctx.prec = 256
    mp.mp.prec = 280
    verify()
