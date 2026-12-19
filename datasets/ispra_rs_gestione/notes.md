# ispra_rs_gestione — note

## Fonte

- Gestione dei rifiuti speciali per operazione (recupero R1-R13, smaltimento D1-D15) e area geografica, 2018-2024. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/rs_gestione/ispra_rs_gestione_{year}.csv`; fonte/raw: `ispra_rs_gestione_local` (local_file).

## Struttura

- Clean: 1932 righe su 7 partizioni annuali, 7 colonne (`anno`, `area_geografica`, `ripartizione`, `tipo_operazione`, `codice`, `natura`, `quantita_t`).
- Mart: `mart_gestione` (126 righe, 10 colonne).

## Grano e chiave

- Clean: chiave `[anno, area_geografica, ripartizione, codice]` unica; `not_null`: `[anno, area_geografica, ripartizione, codice]`; `min_rows`: 100.
  - `mart_gestione`: chiave `[anno, area_geografica, ripartizione, tipo_operazione]`, `not_null`: `[anno, area_geografica, ripartizione, tipo_operazione]`, `min_rows`: 12.

## Qualità

- Null nel clean: nessuno.
- Nessun NULL in clean e mart nello snapshot.

## Cautele

- Una riga per anno × area_geografica × ripartizione × tipo_operazione × codice × natura; `natura` distingue flussi (R1-R12, D1-D14) da giacenze a fine anno (R13, D15): sommarle insieme gonfia i totali di ~18 Mt.
- `mart_gestione` aggrega per anno × area × ripartizione × tipo_operazione mantenendo `flussi_t` e `giacenza_t` separati e usa le righeItalia come colonne (`flussi_italia_t`, `giacenza_italia_t`, `pct_flussi_italia`), escludendo Italia dal grano.
- Le ripartizioni distinguono totale, non pericolosi e pericolosi; non sommare ripartizioni diverse come se fossero partizioni dello stesso totale.
