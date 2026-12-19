# ispra_ru_import — note

## Fonte

- Rifiuti urbani importati dall'estero verso l'Italia, 2018-2024: una riga per anno × dimensione (regione/paese) × territorio, con `is_aggregato` per la riga Italia. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/ru_import/ispra_ru_import_{year}.csv`; fonte/raw: `ispra_ru_import_local` (local_file).

## Struttura

- Clean: 518 righe su 7 partizioni annuali, 7 colonne (`anno`, `dimensione`, `territorio`, `is_aggregato`, `rifiuti_non_pericolosi_t`, `rifiuti_pericolosi_t`, `totale_t`).
- Mart: `mart_import` (498 righe, 8 colonne).

## Grano e chiave

- Clean: chiave `[anno, dimensione, territorio]` unica; `not_null`: `[anno, dimensione, territorio]`; `min_rows`: 40.
  - `mart_import`: chiave `[anno, dimensione, territorio]`, `not_null`: `[anno, dimensione, territorio]`, `min_rows`: 40.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- `dimensione = regione` e `dimensione = paese` sono due viste dello stesso totale (destinazione italiana / paese di origine): non sommarle.
- La riga `Italia` è esclusa dai mart; `totale_nazionale` e `pct_nazionale` sono colonne del mart.
- Commercio estero, non traffico tra regioni; disponibile dal 2018.
