# ispra_ru_base — note

## Fonte

- Rifiuti urbani comunali e raccolta differenziata, 2010-2024 (http_file ISPRA dettaglio comunale). ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Fonte/raw: `ispra_ru_base_http_csv` (http_file).

## Struttura

- Clean: 115275 righe su 15 partizioni annuali, 28 colonne (`anno`, `codice_comune_istat`, `regione`, `provincia`, `comune`, `popolazione`, `dato_riferito_a`, `tipo_dato`, `aggregazione`, `frazione_umida_t`, `verde_t`, `carta_t`, `vetro_t`, `legno_t`, `metallo_t`, `plastica_t`, `raee_t`, `tessili_t`, `selettiva_t`, `cd_t`, `pulizia_stradale_t`, `ingombranti_t`, `altro_t`, `ingombranti_smalt_t`, `indifferenziato_t`, `totale_rd_tonnellate`, `totale_ru_tonnellate`, `percentuale_rd`).
- Mart: `mart_comuni` (115275 righe, 42 colonne), `mart_sintesi` (1626 righe, 14 colonne), `mart_trend` (131 righe, 11 colonne).

## Grano e chiave

- Clean: chiave `[anno, codice_comune_istat]` unica; `not_null`: `[anno, codice_comune_istat]`; `min_rows`: 6500.
  - `mart_comuni`: chiave `[anno, codice_comune_istat]`, `not_null`: `[anno, codice_comune_istat]`, `min_rows`: 6500.
  - `mart_sintesi`: chiave `[anno, provincia]`, `not_null`: `[anno, provincia]`, `min_rows`: 10.
  - `mart_trend`: chiave `[livello, entita]`, `not_null`: `[livello, entita]`, `min_rows`: 5.

## Qualità

- Null nel clean: `carta_t` 2565, `selettiva_t` 22261, `plastica_t` 3931, `altro_t` 33540, `verde_t` 34434, `pulizia_stradale_t` 86739, `percentuale_rd` 404, `frazione_umida_t` 22749, `ingombranti_t` 26771, `aggregazione` 114761, `legno_t` 34075, `metallo_t` 11695, `raee_t` 13402, `tessili_t` 34751, `ingombranti_smalt_t` 75869, `vetro_t` 3821, `cd_t` 74441, `indifferenziato_t` 2, `totale_rd_tonnellate` 404.
- Null in `mart_comuni`: `totale_rd_tonnellate` 404, `vetro_t` 3821, `cd_t` 74441, `indifferenziato_t` 2, `kg_rd_per_abitante` 404, `fascia_rd` 404, `plastica_t` 3931, `altro_t` 33540, `distanza_media_nazionale_pct` 404, `percentile_nazionale` 404, `rank_classe_rd` 404, `frazione_umida_t` 22749, `ingombranti_t` 26771, `distanza_media_regionale_pct` 404, `carta_t` 2565, `selettiva_t` 22261, `legno_t` 34075, `metallo_t` 11695, `raee_t` 13402, `tessili_t` 34751, `ingombranti_smalt_t` 75869, `percentuale_rd` 404, `verde_t` 34434, `pulizia_stradale_t` 86739.
- Null in `mart_sintesi`: `rd_devstd` 1.

## Cautele

- Due tipi di unità in `tipo_dato`: `Comune` (dichiara il comune) e `Aggregazione` (ISPRA attribuisce i dati di più comuni a un'unione; gli aderenti non hanno dati propri e la popolazione dell'unità è capofila + aderenti). Non sommare Comuni e Aggregazioni come se fossero comuni distinti; nel 2024 7.782 unità per 58,9M abitanti.
- `percentuale_rd` è già calcolata da ISPRA (RD/RU*100); codici ISTAT ripuliti da caratteri di controllo; `popolazione` è quella ISPRA (può differire da anagrafiche ISTAT).
- `mart_comuni` aggiunge kg per abitante, benchmark nazionale/regionale/classe, percentile, fascia RD e rank; `mart_sintesi` aggrega per provincia; `mart_trend` è un mart multi-anno flat (legge tutti gli anni dal clean) con una riga per livello (provincia/regione) × entità: non esiste partizione per anno, 131 righe (111 province + 20 regioni).
- I valori null in popolazione, tonnellate o RD% sono esclusi dai calcoli dei mart; le righe con popolazione 0 nei trend vengono filtrate.
