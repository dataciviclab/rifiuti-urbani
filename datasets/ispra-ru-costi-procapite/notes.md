# ispra_ru_costi_procapite — note

## Fonte

- Costi del servizio RU in euro per abitante, 2018-2024 (ISPRA/ARERA): una riga per comune/aggregazione × anno con le voci CRT, CTS, CRD, CTR, CSL, CC, CK e costo totale. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/costi_procapite/ispra_costi_pc_{year}.csv`; fonte/raw: `ispra_ru_costi_procapite_normalized` (local_file).

## Struttura

- Clean: 36781 righe su 7 partizioni annuali, 14 colonne (`anno`, `codice_comune_istat`, `comune_o_aggregazione`, `provincia`, `numero_comuni`, `popolazione`, `crt_euro_ab`, `cts_euro_ab`, `crd_euro_ab`, `ctr_euro_ab`, `csl_euro_ab`, `cc_euro_ab`, `ck_euro_ab`, `ctot_euro_ab`).
- Mart: `mart_comuni` (36781 righe, 20 colonne).

## Grano e chiave

- Clean: chiave `[anno, codice_comune_istat]` unica; `not_null`: `[anno, codice_comune_istat]`; `min_rows`: 4000.
  - `mart_comuni`: chiave `[anno, codice_comune_istat]`, `not_null`: `[anno, codice_comune_istat]`, `min_rows`: 4000.

## Qualità

- Null nel clean: `cc_euro_ab` 1055, `csl_euro_ab` 4669, `cts_euro_ab` 4024, `ck_euro_ab` 7085, `crd_euro_ab` 1006, `ctr_euro_ab` 3876, `crt_euro_ab` 676.
- Null in `mart_comuni`: `cts_euro_ab` 4024, `ck_euro_ab` 7085, `crt_euro_ab` 676, `crd_euro_ab` 1006, `csl_euro_ab` 4669, `ctr_euro_ab` 3876, `cc_euro_ab` 1055.

## Cautele

- Unità: euro per abitante (`*_euro_ab`); `ctot_euro_ab` è il costo totale pro capite. Sono presenti anche CTS (trattamento e smaltimento) e CTR (trattamento e recupero).
- Solo 6.562 unità su 7.782 dichiarano i costi nel 2024: non moltiplicare la media pro capite per la popolazione intera; usare `pop_costi` del compose.
- Le voci di costo sono aggregate per fase (non per frazione): non è ricostruibile "quanto costa raccogliere il vetro". 85 codici costo non si agganciano a ru_base (aderenti alle aggregazioni).
- ARERA non è acquisita: costo del servizio, non tariffa pagata dal cittadino.
