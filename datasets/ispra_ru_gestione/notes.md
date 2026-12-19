# ispra_ru_gestione — note

## Fonte

- Gestione rifiuti urbani per tipo impianto e area geografica nazionale, 2015-2024. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/ru_gestione/ispra_ru_gestione_{year}.csv`; fonte/raw: `ispra_ru_gestione_local` (local_file).

## Struttura

- Clean: 273 righe su 10 partizioni annuali, 10 colonne (`anno`, `tipo_impianto`, `area_geografica`, `numero_impianti`, `frazione_umida_t`, `verde_t`, `tot_ru_t`, `fanghi_t`, `altro_t`, `totale_t`).
- Mart: `mart_gestione` (203 righe, 13 colonne).

## Grano e chiave

- Clean: chiave `[anno, tipo_impianto, area_geografica]` unica; `not_null`: `[anno, tipo_impianto, area_geografica, numero_impianti]`; `min_rows`: 20.
  - `mart_gestione`: chiave `[anno, tipo_impianto, area_geografica]`, `not_null`: `[anno, tipo_impianto, area_geografica]`, `min_rows`: 15.

## Qualità

- Null nel clean: `verde_t` 193, `tot_ru_t` 33, `altro_t` 160, `frazione_umida_t` 160, `fanghi_t` 160.
- Null in `mart_gestione`: `verde_t` 143, `tot_ru_t` 23, `frazione_umida_t` 120, `fanghi_t` 120, `altro_t` 120.

## Cautele

- `tipo_impianto` distingue TMB, incenerimento, discarica, compostaggio, trattamento integrato, digestione; `numero_impianti` e i tonnellaggi per frazione (`frazione_umida_t`, `verde_t`, `tot_ru_t`, `fanghi_t`, `altro_t`, `totale_t`) sono per anno × tipo × area.
- Il throughput delle "altre tipologie" e le diverse tipologie di impianto non sono sommabili come un unico trattamento; il mart aggiunge confronto Italia per tipo (`n_italia_tipo`, `totale_italia_tipo`, `pct_italia_tipo`).
