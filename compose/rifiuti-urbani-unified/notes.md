# rifiuti_urbani_unified — note

## Fonte

- Compose mart-only che unisce `ispra_ru_base` + `ispra_ru_costi_procapite` + `ispra_ru_costi_kg` (2018-2024) a livello di comune/aggregazione. ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Fonte/raw: support dataset.

## Struttura

- Clean: 54362 righe su 7 partizioni annuali, 51 colonne (`anno`, `codice_comune_istat`, `regione`, `provincia`, `comune`, `popolazione`, `totale_ru_tonnellate`, `totale_rd_tonnellate`, `percentuale_rd`, `kg_ru_per_abitante`, `kg_rd_per_abitante`, `classe_demografica`, `media_nazionale_rd`, `media_regionale_rd`, `percentile_nazionale`, `fascia_rd`, `tipo_dato`, `unita`, `frazione_umida_t`, `verde_t`, `carta_t`, `vetro_t`, `legno_t`, `metallo_t`, `plastica_t`, `raee_t`, `tessili_t`, `selettiva_t`, `cd_t`, `pulizia_stradale_t`, `ingombranti_t`, `altro_t`, `ingombranti_smalt_t`, `indifferenziato_t`, `ctot_euro_ab`, `crt_euro_ab`, `cts_euro_ab`, `crd_euro_ab`, `ctr_euro_ab`, `csl_euro_ab`, `cc_euro_ab`, `ck_euro_ab`, `ctot_cent_kg`, `crt_cent_kg`, `crd_cent_kg`, `csl_cent_kg`, `cc_cent_kg`, `ck_cent_kg`, `costo_totale_eur`, `pop_costi`, `ru_t_costi`).
- Mart: `mart_comuni` (54362 righe, 51 colonne), `mart_sintesi` (749 righe, 19 colonne), `mart_costi_fase` (36509 righe, 34 colonne).

## Grano e chiave

- Clean: chiave `[anno, codice_comune_istat]` unica; `not_null`: `[anno, codice_comune_istat]`; `min_rows`: 5000.
  - `mart_comuni`: chiave `[anno, codice_comune_istat]`, `not_null`: `[tipo_dato, popolazione, anno, codice_comune_istat]`, `min_rows`: 5000.
  - `mart_sintesi`: chiave `[anno, regione, provincia]`, `not_null`: `[anno, regione, provincia]`, `min_rows`: 50.
  - `mart_costi_fase`: chiave `[anno, codice_comune_istat]`, `not_null`: `[anno, codice_comune_istat]`, `min_rows`: 4000.

## Qualità

- Null nel clean: `percentile_nazionale` 147, `cc_euro_ab` 18901, `ck_cent_kg` 26442, `ru_t_costi` 17853, `kg_rd_per_abitante` 147, `fascia_rd` 147, `crt_euro_ab` 18526, `costo_totale_eur` 17853, `totale_rd_tonnellate` 147, `vetro_t` 1328, `cd_t` 21707, `indifferenziato_t` 2, `cts_euro_ab` 21872, `ck_euro_ab` 24914, `percentuale_rd` 147, `verde_t` 13477, `pulizia_stradale_t` 30166, `crd_euro_ab` 18858, `crt_cent_kg` 18530, `plastica_t` 980, `altro_t` 10346, `ctr_euro_ab` 21707, `ctot_cent_kg` 17853, `legno_t` 14547, `metallo_t` 3493, `raee_t` 4877, `tessili_t` 13026, `ingombranti_smalt_t` 42273, `ctot_euro_ab` 17853, `frazione_umida_t` 5304, `ingombranti_t` 7353, `csl_euro_ab` 22489, `crd_cent_kg` 18960, `cc_cent_kg` 19406, `carta_t` 635, `selettiva_t` 5744, `csl_cent_kg` 23768, `pop_costi` 17853.
- Null in `mart_comuni`: `fascia_rd` 147, `kg_rd_per_abitante` 147, `crt_euro_ab` 18526, `costo_totale_eur` 17853, `totale_rd_tonnellate` 147, `vetro_t` 1328, `cd_t` 21707, `indifferenziato_t` 2, `cts_euro_ab` 21872, `ck_euro_ab` 24914, `percentile_nazionale` 147, `cc_euro_ab` 18901, `ck_cent_kg` 26442, `ru_t_costi` 17853, `carta_t` 635, `selettiva_t` 5744, `csl_cent_kg` 23768, `pop_costi` 17853, `legno_t` 14547, `metallo_t` 3493, `raee_t` 4877, `tessili_t` 13026, `ingombranti_smalt_t` 42273, `ctot_euro_ab` 17853, `frazione_umida_t` 5304, `ingombranti_t` 7353, `csl_euro_ab` 22489, `crd_cent_kg` 18960, `cc_cent_kg` 19406, `percentuale_rd` 147, `verde_t` 13477, `pulizia_stradale_t` 30166, `crd_euro_ab` 18858, `crt_cent_kg` 18530, `plastica_t` 980, `altro_t` 10346, `ctr_euro_ab` 21707, `ctot_cent_kg` 17853.
- Null in `mart_sintesi`: `costo_medio_cent_kg` 4, `pop_costi` 4, `costo_totale_mln` 4, `costo_totale_eur` 4, `costo_medio_euro_ab` 4, `costo_medio_comune_euro_ab` 4.
- Null in `mart_costi_fase`: `cc_euro_ab` 1048, `crt_euro_ab` 673, `cts_cent_kg` 4019, `ctr_euro_ab` 3854, `quota_crd_pct` 1005, `quota_ctr_pct` 3854, `costo_per_punto_rd_euro` 28, `csl_euro_ab` 4636, `quota_cc_pct` 1048, `totale_rd_tonnellate` 28, `cts_euro_ab` 4019, `ck_euro_ab` 7061, `quota_crt_pct` 673, `quota_cts_pct` 4019, `ctr_cent_kg` 3854, `percentuale_rd` 28, `crd_euro_ab` 1005, `quota_csl_pct` 4636, `quota_ck_pct` 7061, `rapporto_recupero_smaltimento` 7335.

## Cautele

- La chiave è `[anno, codice_comune_istat]`; `tipo_dato` distingue Comune e Aggregazione e `popolazione` include gli aderenti all'aggregazione.
- I costi coprono 6.562 unità su 7.782 (2024): `pop_costi`, `ru_t_costi` e `costo_totale_eur` si riferiscono ai dichiaranti; non moltiplicare la media €/ab per la popolazione totale (errore +9,9% nazionale).
- 85 codici costo non si agganciano a `ru_base` (aderenti ad aggregazioni): restano fuori dal compose.
- `mart_comuni` (con benchmark e classe demografica), `mart_sintesi` (per provincia/regione) e `mart_costi_fase` (quote CRT/CTS/CTR e indicatori di costo) derivano tutti dallo stesso clean; `mart_sintesi` espone `rd_pct` (rapporto degli aggregati, confrontabile con ISPRA) e `rd_media_ponderata` (media pesata per popolazione).
