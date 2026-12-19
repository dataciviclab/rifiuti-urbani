# ispra_rs_impianti — note

## Fonte

- Impianti di gestione rifiuti speciali per tipo impianto e area geografica, 2018-2024. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/rs_impianti/ispra_rs_impianti_{year}.csv`; fonte/raw: `ispra_rs_impianti_local` (local_file).

## Struttura

- Clean: 304 righe su 7 partizioni annuali, 8 colonne (`anno`, `tipo_impianto`, `categoria`, `area_geografica`, `numero_impianti`, `rs_non_pericolosi_t`, `rs_pericolosi_t`, `totale_t`).
- Mart: `mart_impianti` (226 righe, 11 colonne).

## Grano e chiave

- Clean: chiave `[anno, tipo_impianto, area_geografica]` unica; `not_null`: `[anno, tipo_impianto, area_geografica, numero_impianti]`; `min_rows`: 30.
  - `mart_impianti`: chiave `[anno, tipo_impianto, area_geografica]`, `not_null`: `[anno, tipo_impianto, area_geografica]`, `min_rows`: 25.

## Qualità

- Null nel clean: `rs_non_pericolosi_t` 220, `rs_pericolosi_t` 248.
- Null in `mart_impianti`: `rs_pericolosi_t` 184, `rs_non_pericolosi_t` 163.

## Cautele

- `categoria` distingue `trattamento_smaltimento` dalle "altre tipologie" (recupero/stoccaggio): il tonnellaggio delle altre tipologie è throughput e non va sommato a quello degli impianti di trattamento; dal 2023 ISPRA pubblica più tipologie (il conteggio totale passa da ~2.400 a ~10.500 unità) e la serie confrontabile è `categoria = trattamento_smaltimento`.
- `numero_impianti` e i tonnellaggi (`rs_non_pericolosi_t`, `rs_pericolosi_t`, `totale_t`) sono per anno × tipo × area; il mart aggiunge confronto/quote sull'Italia per tipo (`n_italia_tipo`, `totale_italia_tipo`, `pct_italia_tipo`).
