# ispra_rs_produzione_regionale — note

## Fonte

- Produzione di rifiuti speciali per attività economica/capitolo EER e regione, 2014-2024. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/rs_produzione_regionale/ispra_rs_produzione_regionale_{year}.csv`; fonte/raw: `ispra_rs_produzione_regionale_local` (local_file).

## Struttura

- Clean: 231 righe su 11 partizioni annuali, 9 colonne (`anno`, `dimensione`, `etichetta`, `area_geografica`, `ripartizione`, `np_t`, `p_t`, `cer_nd_t`, `totale_t`).
- Mart: `mart_produzione` (220 righe, 13 colonne).

## Grano e chiave

- Clean: chiave `[anno, dimensione, etichetta, area_geografica, ripartizione]` unica; `not_null`: `[anno, dimensione, etichetta, area_geografica, ripartizione]`; `min_rows`: 15.
  - `mart_produzione`: chiave `[anno, dimensione, etichetta, area_geografica, ripartizione]`, `not_null`: `[anno, dimensione, etichetta, area_geografica, ripartizione]`, `min_rows`: 15.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- Una riga per anno × dimensione × etichetta × area_geografica × ripartizione; `np_t`, `p_t`, `cer_nd_t`, `totale_t` in tonnellate.
- Non sommare aree/ripartizioni sovrapposte; il mart calcola i totali Italia per tipo (`*_italia_t`, `pct_italia`). Evitare di sommare `dimensione` diverse.
