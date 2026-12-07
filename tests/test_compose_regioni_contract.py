"""Contract test per il compose regionale `rifiuti_regioni`.

Due regressioni reali viste costruendolo:

1. Il base comunale va letto dal file dell'**anno del run**, non sempre dal
   primo anno del support. `{support.X.mart.TABLE}` risolveva al primo anno
   (il compose mostrava i dati 2018 anche nel 2024); toolkit#594 lo rende
   per-anno, e il compose non ha più un raw locale da orchestrare.
   Gli altri support restano letti dal clean multi-anno e joinati su `anno`.
2. Le fonti regionali alternano "PIEMONTE", "Piemonte" e
   "Friuli-Venezia Giulia": il join deve usare una chiave regione
   normalizzata, altrimenti import/export restano NULL.
"""

from __future__ import annotations

import pathlib

import pytest
import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
COMPOSE = ROOT / "compose" / "rifiuti-regioni"
DATASET_YML = COMPOSE / "dataset.yml"
CLEAN_SQL = COMPOSE / "sql" / "clean.sql"


@pytest.mark.contract
class TestComposeRegioniContract:
    def test_clean_reads_unified_mart_per_year(self):
        """Il base è il mart comunale dell'anno del run, non un raw locale."""
        sql = CLEAN_SQL.read_text()
        assert "raw_input" not in sql, (
            "il compose non ha raw: il base va letto dal support per-anno"
        )
        assert "{support.urbani_unified.mart.mart_comuni}" in sql, (
            "il compose deve leggere il mart comunale del support "
            "`urbani_unified` con il placeholder per-anno"
        )

    def test_clean_reads_other_supports_from_clean(self):
        sql = CLEAN_SQL.read_text()
        assert ".clean}'" in sql, (
            "i support regionali vanno letti dal clean multi-anno: un mart "
            "per-anno sarebbe un file solo e perderebbe gli altri anni"
        )

    def test_clean_joins_every_support_on_anno(self):
        sql = CLEAN_SQL.read_text()
        # Una condizione b.anno = <alias>.anno per ogni support joinato.
        assert sql.count("b.anno = ") >= 6, (
            "ogni support deve essere joinato su anno, altrimenti si sommano "
            "anni diversi"
        )
        for alias in ("g", "i", "e", "f", "p", "r"):
            assert f"b.anno = {alias}.anno" in sql, (
                f"join del support '{alias}' senza condizione sull'anno"
            )

    def test_clean_normalizes_region_key(self):
        sql = CLEAN_SQL.read_text()
        assert "lower(replace(" in sql, (
            "il join regione deve normalizzare maiuscole e trattini: "
            "'PIEMONTE' e 'Piemonte' sono la stessa regione"
        )

    def test_cost_average_uses_reporting_population(self):
        sql = CLEAN_SQL.read_text()
        assert "ctot_euro_ab IS NOT NULL" in sql, (
            "la media dei costi deve escludere i comuni che non dichiarano il "
            "costo: altrimenti la popolazione senza dato diluisce la media"
        )
        assert "pop_costi" in sql

    def test_costo_totale_non_deriva_dalla_media(self):
        """`ctot_euro_ab * popolazione` non è il totale di regione.

        La media è calcolata sui soli comuni che dichiarano il costo: applicarla
        alla popolazione intera gonfia il totale (2024: +9,9% nazionale).
        """
        sql = CLEAN_SQL.read_text()
        assert "ctot_totale_eur" in sql, "manca il totale calcolato sui comuni dichiaranti"
        assert "costo_totale_mln" in sql, "il mart deve esporre il totale di regione"
        assert "ru_t_costi" in sql, "il costo per tonnellata va rapportato alle tonnellate dichiaranti"
        assert "ctot_euro_ab * popolazione / NULLIF(totale_ru_tonnellate" not in sql

    def test_flussi_scomposti_per_tipo(self):
        """Sommare organico + incenerimento + discarica dà una grandezza che
        la fonte non pubblica: i tre flussi restano colonne distinte."""
        sql = CLEAN_SQL.read_text()
        for tipo in ("organico", "incenerimento", "discarica"):
            assert f"tipo_flusso = '{tipo}'" in sql, (
                f"il compose non distingue il flusso '{tipo}'"
            )
        assert "somma_flussi_fuori_regione_su_prodotto_pct" in sql

    def test_dataset_declares_regional_mart(self):
        cfg = yaml.safe_load(DATASET_YML.read_text())
        assert cfg["dataset"]["name"] == "rifiuti_regioni"
        mart = cfg["mart"]
        table_names = {t["name"] for t in mart["tables"]}
        assert "mart_regioni" in table_names
        assert "mart_regioni" in mart["required_tables"]
        rule = mart["validate"]["table_rules"]["mart_regioni"]
        assert rule["primary_key"] == ["anno", "regione"]
