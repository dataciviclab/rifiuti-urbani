# ispra_ru_flussi — note

## Fonte

- Flussi di rifiuti urbani movimentati fuori regione, 2018-2024: una riga per anno × tipo_flusso × regione (frazione organica, incenerimento, discarica). ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/flussi/ispra_ru_flussi_{year}.csv`; fonte/raw: `ispra_ru_flussi_local` (local_file).

## Struttura

- Clean: 399 righe su 7 partizioni annuali, 5 colonne (`anno`, `regione`, `tipo_flusso`, `is_aggregato`, `quantita_t`).
- Mart: `mart_flussi` (328 righe, 6 colonne).

## Grano e chiave

- Clean: chiave `[anno, tipo_flusso, regione]` unica; `not_null`: `[anno, regione, tipo_flusso]`; `min_rows`: 40.
  - `mart_flussi`: chiave `[anno, tipo_flusso, regione]`, `not_null`: `[anno, tipo_flusso, regione]`, `min_rows`: 30.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- Il blocco `incenerimento` esiste solo dal 2020; il numero di blocchi/righe cambia tra 2018-2019 (2 flussi) e 2020-2024 (3 flussi): confrontare solo anni omogenei.
- I tre flussi sono grandezze distinte e non si sommano a un totale ufficiale (un rifiuto può uscire più volte: organico → scarti → discarica): il compose espone `somma_flussi_fuori_regione_su_prodotto_pct` come indicatore di pressione, non come bilancio di massa.
- È movimento tra regioni italiane, non estero; non è accertato che escluda l'export estero. La riga Italia/aggregato è esclusa dai mart.
