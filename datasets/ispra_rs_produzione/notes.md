# ispra_rs_produzione — note

## Fonte

- Produzione di rifiuti speciali per attività economica e capitolo EER, 2014-2024. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/rs_produzione/ispra_rs_produzione_{year}.csv`; fonte/raw: `ispra_rs_produzione_local` (local_file).

## Struttura

- Clean: 13776 righe su 11 partizioni annuali, 9 colonne (`anno`, `dimensione`, `etichetta`, `area_geografica`, `ripartizione`, `np_t`, `p_t`, `cer_nd_t`, `totale_t`).
- Mart: `mart_produzione` (10332 righe, 13 colonne).

## Grano e chiave

- Clean: chiave `[anno, dimensione, etichetta, area_geografica, ripartizione]` unica; `not_null`: `[anno, dimensione, etichetta, area_geografica, ripartizione]`; `min_rows`: 300.
  - `mart_produzione`: chiave `[anno, dimensione, etichetta, area_geografica, ripartizione]`, `not_null`: `[anno, dimensione, etichetta, area_geografica, ripartizione]`, `min_rows`: 200.

## Qualità

- Null nel clean: `cer_nd_t` 13732, `np_t` 9299, `p_t` 9247, `totale_t` 9174.
- Null in `mart_produzione`: `cer_nd_t` 10299, `p_italia_t` 6849, `p_t` 6964, `totale_t` 6898, `pct_italia` 259, `totale_italia_t` 6828, `np_t` 6992, `np_italia_t` 6921.

## Cautele

- Una riga per anno × dimensione × etichetta × area_geografica × ripartizione; `np_t`, `p_t`, `cer_nd_t`, `totale_t` in tonnellate.
- Attenzione alle aree geografiche: le righe `Italia` e `Nord`/`Centro`/`Sud` sono viste sovrapposte, non partizioni da sommare (sommare le 4 aree dà 344 Mt invece di ~172 Mt nel 2024). Il mart `mart_produzione` calcola colonne Italia (`np_italia_t`, `p_italia_t`, `totale_italia_t`, `pct_italia`) e va letto per dimensione/etichetta.
- `dimensione` distingue attività economica e capitolo EER: non sommare dimensioni diverse; 2014-2024.
