# ispra_rs_gestione_regionale — note

## Fonte

- Gestione dei rifiuti speciali per operazione e regione, 2014-2024. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/rs_gestione_regionale/ispra_rs_gestione_regionale_{year}.csv`; fonte/raw: `ispra_rs_gestione_regionale_local` (local_file).

## Struttura

- Clean: 15939 righe su 11 partizioni annuali, 7 colonne (`anno`, `area_geografica`, `ripartizione`, `tipo_operazione`, `codice`, `natura`, `quantita_t`).
- Mart: `mart_gestione` (1320 righe, 10 colonne).

## Grano e chiave

- Clean: chiave `[anno, area_geografica, ripartizione, codice]` unica; `not_null`: `[anno, area_geografica, ripartizione, codice]`; `min_rows`: 500.
  - `mart_gestione`: chiave `[anno, area_geografica, ripartizione, tipo_operazione]`, `not_null`: `[anno, area_geografica, ripartizione, tipo_operazione]`, `min_rows`: 100.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- Stesse dimensioni di `ispra_rs_gestione` più il dettaglio regionale (`area_geografica`, `ripartizione`); `natura` separa flussi e giacenze (R13/D15 non sono flussi).
- `mart_gestione` mantiene flussi e giacenza separati e usa Italia come colonne di confronto; non sommare ripartizioni (totale/Non pericolosi/Pericolosi).
