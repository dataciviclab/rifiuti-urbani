# ispra_ru_gestione_impianti — note

## Fonte

- Gestione rifiuti urbani per tipo impianto e comune, 2015-2024. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/ru_gestione_impianti/ispra_ru_gestione_impianti_{year}.csv`; fonte/raw: `ispra_ru_gestione_impianti_local` (local_file).

## Struttura

- Clean: 6010 righe su 10 partizioni annuali, 12 colonne (`anno`, `tipo_impianto`, `regione`, `provincia`, `comune`, `n_impianti`, `frazione_umida_t`, `verde_t`, `tot_ru_t`, `fanghi_t`, `altro_t`, `totale_t`).
- Mart: `mart_impianti` (6010 righe, 16 colonne).

## Grano e chiave

- Clean: chiave `[anno, tipo_impianto, regione, provincia, comune]` unica; `not_null`: `[anno, tipo_impianto, regione, comune]`; `min_rows`: 400.
  - `mart_impianti`: chiave `[anno, tipo_impianto, regione, provincia, comune]`, `not_null`: `[anno, tipo_impianto, regione, provincia, comune]`, `min_rows`: 400.

## Qualità

- Null nel clean: `altro_t` 2931, `verde_t` 3148, `tot_ru_t` 217, `fanghi_t` 2931, `frazione_umida_t` 2931.
- Null in `mart_impianti`: `verde_t` 3148, `tot_ru_t` 217, `altro_t` 2931, `fanghi_t` 2931, `frazione_umida_t` 2931.

## Cautele

- Una riga per anno × tipo_impianto × regione × provincia × comune; `n_impianti` e i tonnellaggi per frazione (`frazione_umida_t`, `verde_t`, `tot_ru_t`, `fanghi_t`, `altro_t`, `totale_t`).
- Il mart `mart_impianti` aggiunge totali e quote Italia/regione per tipo; non sommare tipologie impiantistiche diverse né usare i totali come serie confrontabile tra anni (dal 2023 cambiano le categorie di impianti).
