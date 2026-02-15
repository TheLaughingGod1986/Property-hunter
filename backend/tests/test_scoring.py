"""Unit tests for the scoring engine."""

from decimal import Decimal

import pytest

from app.analysis.scoring import (
    AnalysisInput,
    analyse,
    compute_confidence,
    score_discount,
    score_growth,
    score_yield,
)


class TestScoreYield:
    def test_high_yield(self):
        result = score_yield(10.0)
        assert result.score == 100.0
        assert result.weight == 0.30

    def test_mid_yield(self):
        result = score_yield(5.0)
        assert 40 <= result.score <= 70

    def test_low_yield(self):
        result = score_yield(1.0)
        assert result.score < 10

    def test_zero_yield(self):
        result = score_yield(0.0)
        assert result.score == 0.0


class TestScoreDiscount:
    def test_strong_discount(self):
        result = score_discount(-20.0)  # 20% below estimate
        assert result.score == 100.0

    def test_at_estimate(self):
        result = score_discount(0.0)
        assert 40 <= result.score <= 60

    def test_above_estimate(self):
        result = score_discount(20.0)  # 20% above
        assert result.score < 10


class TestScoreGrowth:
    def test_strong_growth(self):
        result = score_growth(6.0)
        assert result.score == 100.0

    def test_moderate_growth(self):
        result = score_growth(2.0)
        assert 30 <= result.score <= 60

    def test_negative_growth(self):
        result = score_growth(-2.0)
        assert result.score < 10


class TestConfidence:
    def test_full_data(self):
        inp = AnalysisInput(
            asking_price=Decimal("250000"),
            monthly_rent=Decimal("1200"),
            estimated_market_value=Decimal("260000"),
            past_growth_5yr_pct=Decimal("3.5"),
            postcode_validated=True,
            bedrooms=2,
        )
        assert compute_confidence(inp) == 1.0

    def test_minimal_data(self):
        inp = AnalysisInput(asking_price=Decimal("250000"))
        assert compute_confidence(inp) == 0.0

    def test_partial_data(self):
        inp = AnalysisInput(
            asking_price=Decimal("250000"),
            monthly_rent=Decimal("1200"),
            postcode_validated=True,
        )
        assert compute_confidence(inp) == 0.40


class TestAnalyse:
    def test_full_analysis(self):
        inp = AnalysisInput(
            asking_price=Decimal("250000"),
            monthly_rent=Decimal("1200"),
            estimated_market_value=Decimal("270000"),
            past_growth_5yr_pct=Decimal("3.5"),
            postcode_validated=True,
            bedrooms=2,
        )
        result = analyse(inp)
        assert 0 <= float(result.investment_score) <= 100
        assert float(result.data_confidence) == 1.0
        assert result.gross_yield is not None
        assert result.price_vs_estimate_pct is not None
        assert "yield" in result.explanation_breakdown
        assert "discount" in result.explanation_breakdown
        assert "growth" in result.explanation_breakdown
        assert "confidence" in result.explanation_breakdown

    def test_minimal_analysis(self):
        inp = AnalysisInput(asking_price=Decimal("250000"))
        result = analyse(inp)
        assert float(result.investment_score) >= 0
        assert float(result.data_confidence) == 0.0

    def test_yield_calculation(self):
        inp = AnalysisInput(
            asking_price=Decimal("200000"),
            monthly_rent=Decimal("1000"),
        )
        result = analyse(inp)
        # (1000 * 12) / 200000 * 100 = 6.0%
        assert float(result.gross_yield) == 6.0

    def test_future_cagr_capped(self):
        inp = AnalysisInput(
            asking_price=Decimal("250000"),
            past_growth_5yr_pct=Decimal("10.0"),
        )
        result = analyse(inp)
        assert float(result.future_projection_cagr) <= 0.05

    def test_negative_growth_defaults_zero_cagr(self):
        inp = AnalysisInput(
            asking_price=Decimal("250000"),
            past_growth_5yr_pct=Decimal("-3.0"),
        )
        result = analyse(inp)
        assert float(result.future_projection_cagr) == 0.0

    def test_score_breakdown_structure(self):
        inp = AnalysisInput(
            asking_price=Decimal("250000"),
            monthly_rent=Decimal("1200"),
        )
        result = analyse(inp)
        for key in ("yield", "discount", "growth", "confidence"):
            assert key in result.explanation_breakdown
            component = result.explanation_breakdown[key]
            assert "score" in component
            assert "weight" in component
            assert "detail" in component
