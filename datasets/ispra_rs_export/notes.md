# ispra_rs_export — note

## Fonte

- Rifiuti speciali esportati dall'Italia verso l'estero, 2018-2024: una riga per anno × dimensione (regione/paese) × territorio, con `is_aggregato`. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/rs_export/ispra_rs_export_{year}.csv`; fonte/raw: `ispra_rs_export_normalized` (local_file).

## Struttura

- Clean: 608 righe su 7 partizioni annuali, 7 colonne (`anno`, `dimensione`, `territorio`, `is_aggregato`, `rifiuti_non_pericolosi_t`, `rifiuti_pericolosi_t`, `totale_t`).
- Mart: `mart_import` (594 righe, 8 colonne).

## Grano e chiave

- Clean: chiave `[anno, dimensione, territorio]` unica; `not_null`: `[anno, dimensione, territorio]`; `min_rows`: 60.
  - `mart_import`: chiave `[anno, dimensione, territorio]`, `not_null`: `[anno, dimensione, territorio]`, `min_rows`: 60.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- `dimensione = regione` e `dimensione = paese` sono due viste dello stesso totale: non sommarle.
- La riga Italia è esclusa dai mart; totale e quota nazionali sono colonne del mart.
- Commercio estero (non movimenti tra regioni), disponibile dal 2018.
