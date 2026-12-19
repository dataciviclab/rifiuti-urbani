# ispra_rs_impianti_regionali — note

## Fonte

- Impianti di gestione rifiuti speciali per tipo impianto e regione, 2018-2024. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/rs_impianti_regionali/ispra_rs_impianti_regionali_{year}.csv`; fonte/raw: `ispra_rs_impianti_regionali_local` (local_file).

## Struttura

- Clean: 1246 righe su 7 partizioni annuali, 8 colonne (`anno`, `tipo_impianto`, `categoria`, `area_geografica`, `numero_impianti`, `rs_non_pericolosi_t`, `rs_pericolosi_t`, `totale_t`).
- Mart: `mart_impianti` (1168 righe, 11 colonne).

## Grano e chiave

- Clean: chiave `[anno, tipo_impianto, area_geografica]` unica; `not_null`: `[anno, tipo_impianto, area_geografica, numero_impianti]`; `min_rows`: 80.
  - `mart_impianti`: chiave `[anno, tipo_impianto, area_geografica]`, `not_null`: `[anno, tipo_impianto, area_geografica]`, `min_rows`: 60.

## Qualità

- Null nel clean: `rs_non_pericolosi_t` 851, `rs_pericolosi_t` 991.
- Null in `mart_impianti`: `rs_non_pericolosi_t` 794, `rs_pericolosi_t` 927.

## Cautele

- `categoria` distingue trattamento/smaltimento dalle altre tipologie (throughput non sommabile); dal 2023 più tipologie nella fonte, serie confrontabile su `trattamento_smaltimento`.
- `mart_impianti` aggiunge totale e quota Italia per tipo; non sommare categorie diverse come se fossero lo stesso trattamento.
