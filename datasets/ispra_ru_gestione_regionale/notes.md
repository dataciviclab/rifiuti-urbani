# ispra_ru_gestione_regionale — note

## Fonte

- Gestione rifiuti urbani per tipo impianto e area regionale, 2015-2024. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/ru_gestione_regionale/ispra_ru_gestione_regionale_{year}.csv`; fonte/raw: `ispra_ru_gestione_regionale_local` (local_file).

## Struttura

- Clean: 1055 righe su 10 partizioni annuali, 10 colonne (`anno`, `tipo_impianto`, `area_geografica`, `numero_impianti`, `frazione_umida_t`, `verde_t`, `tot_ru_t`, `fanghi_t`, `altro_t`, `totale_t`).
- Mart: `mart_gestione` (985 righe, 13 colonne).

## Grano e chiave

- Clean: chiave `[anno, tipo_impianto, area_geografica]` unica; `not_null`: `[anno, tipo_impianto, area_geografica, numero_impianti]`; `min_rows`: 60.
  - `mart_gestione`: chiave `[anno, tipo_impianto, area_geografica]`, `not_null`: `[anno, tipo_impianto, area_geografica]`, `min_rows`: 50.

## Qualità

- Null nel clean: `verde_t` 724, `tot_ru_t` 81, `fanghi_t` 643, `altro_t` 643, `frazione_umida_t` 643.
- Null in `mart_gestione`: `verde_t` 674, `tot_ru_t` 71, `altro_t` 603, `frazione_umida_t` 603, `fanghi_t` 603.

## Cautele

- `tipo_impianto` e frazioni trattate; `numero_impianti` e `totale_t` per anno × tipo × area; evitare di sommare tipologie diverse.
- Il mart `mart_gestione` calcola totale e quota Italia per tipo (`n_italia_tipo`, `totale_italia_tipo`, `pct_italia_tipo`).
