"""Contract test: `mart_sintesi` pesa i costi sulla popolazione dichiarante.

Regressione reale: `costo_medio_euro_ab` era `avg(ctot_euro_ab)`, cioè una
media semplice tra comuni. In una provincia il numero cambia del 30% (2024:
La Spezia 393,72 contro 294,29) e il risultato non è il costo per abitante.
Il test fissa la differenza tra media pesata e media semplice e verifica che
un comune non dichiarante non entri nel denominatore.
"""

from __future__ import annotations

import pathlib

import duckdb
import pytest

ROOT = pathlib.Path(__file__).resolve().parent.parent
MART_SINTESI_SQL = ROOT / "compose" / "rifiuti-urbani-unified" / "sql" / "mart_sintesi.sql"


@pytest.mark.pure_unit
class TestSintesiWeights:
    @pytest.fixture
    def result(self):
        con = duckdb.connect()
        con.execute(
            """
            CREATE TABLE clean_input (
                anno INTEGER,
                regione VARCHAR,
                provincia VARCHAR,
                popolazione BIGINT,
                kg_ru_per_abitante DOUBLE,
                percentuale_rd DOUBLE,
                totale_ru_tonnellate DOUBLE,
                totale_rd_tonnellate DOUBLE,
                ctot_euro_ab DOUBLE,
                costo_totale_eur DOUBLE,
                pop_costi BIGINT,
                ru_t_costi DOUBLE
            )
            """
        )
        con.execute(
            """
            INSERT INTO clean_input VALUES
              (2024, 'R', 'P', 1000, 500.0, 55.0, 500.0, 250.0, 300.0, 300000.0, 1000, 500.0),
              (2024, 'R', 'P',  100, 500.0, 15.0,  50.0,  10.0, 100.0,  10000.0,  100,  50.0),
              (2024, 'R', 'P', 2000, 400.0, NULL, 1000.0,   0.0, NULL,     NULL, NULL, NULL)
            """
        )
        df = con.execute(MART_SINTESI_SQL.read_text()).fetchdf().iloc[0]
        con.close()
        return df

    def test_cost_is_weighted_on_declaring_population(self, result):
        assert result["n_dichiaranti_costi"] == 2
        assert result["pop_costi"] == 1100
        assert result["costo_medio_euro_ab"] == pytest.approx(310000 / 1100, abs=0.01)

    def test_simple_average_stays_separate(self, result):
        assert result["costo_medio_comune_euro_ab"] == pytest.approx(200.0, abs=0.01)
        assert result["costo_medio_euro_ab"] != pytest.approx(200.0, abs=1.0)

    def test_additive_and_ratio(self, result):
        assert result["ru_t"] == pytest.approx(1550.0)
        assert result["kg_ru_procapite"] == pytest.approx(500.0, abs=0.1)
        assert result["costo_medio_cent_kg"] == pytest.approx(56.36, abs=0.01)

    def test_rd_has_two_explicit_definitions(self, result):
        # rapporto degli aggregati, confrontabile con ISPRA
        assert result["rd_pct"] == pytest.approx(100 * 260 / 1550, abs=0.01)
        # media storica pesata sui rapporti comunali (denominatore: tutta la
        # popolazione, inclusi i comuni senza dato)
        assert result["rd_media_ponderata"] == pytest.approx((55 * 1000 + 15 * 100) / 3100, abs=0.01)
