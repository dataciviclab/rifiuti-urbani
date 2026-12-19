# ispra_ru_costi_kg — note

## Fonte

- Costi del servizio RU in centesimi di euro per kg, 2018-2024 (ISPRA/ARERA): una riga per comune/aggregazione × anno con le voci CRT/CRD/CSL/CC/CK e costo totale. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Raw locale da `../../normalized/costi_kg/ispra_costi_kg_{year}.csv`; fonte/raw: `ispra_ru_costi_kg_normalized` (local_file).

## Struttura

- Clean: 36781 righe su 7 partizioni annuali, 12 colonne (`anno`, `codice_comune_istat`, `comune_o_aggregazione`, `provincia`, `numero_comuni`, `popolazione`, `crt_cent_kg`, `crd_cent_kg`, `csl_cent_kg`, `cc_cent_kg`, `ck_cent_kg`, `ctot_cent_kg`).
- Mart: `mart_comuni` (36781 righe, 18 colonne).

## Grano e chiave

- Clean: chiave `[anno, codice_comune_istat]` unica; `not_null`: `[anno, codice_comune_istat]`; `min_rows`: 4000.
  - `mart_comuni`: chiave `[anno, codice_comune_istat]`, `not_null`: `[anno, codice_comune_istat]`, `min_rows`: 4000.

## Qualità

- Null nel clean: `ck_cent_kg` 8615, `csl_cent_kg` 5950, `crt_cent_kg` 680, `crd_cent_kg` 1108, `cc_cent_kg` 1562.
- Null in `mart_comuni`: `ck_cent_kg` 8615, `crt_cent_kg` 680, `csl_cent_kg` 5950, `crd_cent_kg` 1108, `cc_cent_kg` 1562.

## Cautele

- Unità: centesimi di euro per kg (`*_cent_kg`); `comune_o_aggregazione` distingue il tipo di unità come nella fonte; il totale è `ctot_cent_kg`.
- Solo 6.562 unità su 7.782 dichiarano i costi nel 2024: non moltiplicare la media €/ab o €/kg per la popolazione intera (errore +9,9% a livello nazionale e +25,6% in Sicilia). Usare `pop_costi`/`ru_t_costi` quando si aggrega.
- Voci: CRT = raccolta indifferenziato, CRD = raccolta differenziata, CSL = spazzamento/lavaggio, CC = costi comuni, CK = costo del capitale; 85 codici costo non si agganciano a ru_base (sono aderenti a aggregazioni, esclusi correttamente).
- ARERA non è acquisita: i dati misurano il costo del servizio, non la tariffa pagata dal cittadino.
