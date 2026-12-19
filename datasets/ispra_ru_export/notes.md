# ispra_ru_export — note

## Fonte

- Rifiuti urbani esportati dall'Italia verso l'estero, 2018-2024: una riga per anno × dimensione (regione/paese) × territorio, con `is_aggregato` per la riga Italia. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/ru_export/ispra_ru_export_{year}.csv`; fonte/raw: `ispra_ru_export_local` (local_file).

## Struttura

- Clean: 394 righe su 7 partizioni annuali, 7 colonne (`anno`, `dimensione`, `territorio`, `is_aggregato`, `rifiuti_non_pericolosi_t`, `rifiuti_pericolosi_t`, `totale_t`).
- Mart: `mart_import` (379 righe, 8 colonne).

## Grano e chiave

- Clean: chiave `[anno, dimensione, territorio]` unica; `not_null`: `[anno, dimensione, territorio]`; `min_rows`: 40.
  - `mart_import`: chiave `[anno, dimensione, territorio]`, `not_null`: `[anno, dimensione, territorio]`, `min_rows`: 40.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- `dimensione = regione` e `dimensione = paese` sono due viste dello stesso totale (origine italiana / paese di destinazione): non sommarle tra loro.
- La riga `Italia` (is_aggregato) è esclusa dai mart; `totale_nazionale` e `pct_nazionale` sono ricalcolati come colonne nel mart_import.
- Non sono movimenti tra regioni italiane (quelli sono in `ispra_ru_flussi`), ma commercio con l'estero; la fonte è disponibile dal 2018.
