# rifiuti_regioni — note

## Fonte

- Compose regionale: unisce RU (compose urbani_unified), gestione regionale RU, import/export, flussi fuori regione, produzione e gestione RS regionali; una riga per regione × anno, 2018-2024 (20 regioni × 7 anni). ISPRA — Catasto Nazionale Rifiuti (`https://www.catasto-rifiuti.isprambiente.it/`), raw normalizzato da `scripts/normalize_ispra_all.py` in `normalized/` (CSV delimitati da `;`); file di fonte `{year}` da `rifiuti-ispra-raw/`. Fonte/raw: support dataset.

## Struttura

- Clean: 140 righe su 7 partizioni annuali, 51 colonne (`anno`, `regione`, `n_comuni`, `popolazione`, `totale_ru_tonnellate`, `totale_rd_tonnellate`, `percentuale_rd`, `kg_ru_per_abitante`, `kg_rd_per_abitante`, `ctot_euro_ab`, `costo_totale_mln`, `pop_costi`, `crt_euro_ab`, `cts_euro_ab`, `crd_euro_ab`, `ctr_euro_ab`, `csl_euro_ab`, `cc_euro_ab`, `ck_euro_ab`, `quota_cts_pct`, `quota_ctr_pct`, `quota_costo_fisso_pct`, `rapporto_recupero_smaltimento`, `costo_per_punto_rd_euro`, `costo_per_tonnellata_euro`, `n_impianti`, `discarica_t`, `incenerimento_t`, `coincenerimento_t`, `tmb_t`, `compostaggio_t`, `trattamento_integrato_t`, `digestione_t`, `trattamenti_finali_t`, `pct_discarica_su_trattamenti_finali`, `pct_riciclo_organico_su_trattamenti_finali`, `import_estero_t`, `export_estero_t`, `saldo_estero_t`, `export_estero_su_prodotto_pct`, `flussi_organico_t`, `flussi_incenerimento_t`, `flussi_discarica_t`, `somma_flussi_fuori_regione_su_prodotto_pct`, `rs_np_t`, `rs_p_t`, `rs_totale_t`, `rs_recupero_t`, `rs_smaltimento_t`, `rs_giacenza_t`, `rs_recupero_su_gestito_pct`).
- Mart: `mart_regioni` (140 righe, 59 colonne).

## Grano e chiave

- Clean: chiave `[anno, regione]` unica; `not_null`: `[anno, regione]`; `min_rows`: 15.
  - `mart_regioni`: chiave `[anno, regione]`, `not_null`: `[anno, regione]`, `min_rows`: 15.

## Qualità

- Null nel clean: `ctr_euro_ab` 1, `quota_ctr_pct` 1, `costo_per_punto_rd_euro` 1, `cc_euro_ab` 1, `crt_euro_ab` 1, `costo_per_tonnellata_euro` 1, `rs_smaltimento_t` 1, `csl_euro_ab` 1, `quota_costo_fisso_pct` 1, `rs_recupero_su_gestito_pct` 1, `crd_euro_ab` 1, `rs_recupero_t` 1, `rapporto_recupero_smaltimento` 2, `ctot_euro_ab` 1, `cts_euro_ab` 1, `ck_euro_ab` 1, `quota_cts_pct` 1, `rs_giacenza_t` 1.
- Null in `mart_regioni`: `cc_euro_ab` 1, `crt_euro_ab` 1, `costo_per_tonnellata_euro` 1, `rs_smaltimento_t` 1, `csl_euro_ab` 1, `quota_costo_fisso_pct` 1, `rs_recupero_su_gestito_pct` 1, `rapporto_recupero_smaltimento` 2, `ctr_euro_ab` 1, `quota_ctr_pct` 1, `costo_per_punto_rd_euro` 1, `distanza_media_costo_euro` 1, `ctot_euro_ab` 1, `cts_euro_ab` 1, `ck_euro_ab` 1, `quota_cts_pct` 1, `rs_giacenza_t` 1, `crd_euro_ab` 1, `rs_recupero_t` 1.

## Cautele

- Compose mart-only: dipende dai mart dei dataset fratelli (support type dataset); esegue dopo `make run-all` e `make run-compose` (o `make compose`).
- Le colonne di import/export sono scambi con l'estero (`import_estero_t`, `export_estero_t`, `saldo_estero_t`), non movimenti tra regioni; i flussi fuori regione sono separati (`flussi_organico_t`, `flussi_incenerimento_t`, `flussi_discarica_t`) e non vanno sommati come bilancio di massa.
- I costi sono sui dichiaranti (`pop_costi`, `costo_totale_mln`): non moltiplicare le medie €/ab per la popolazione totale; i flussi a incenerimento partono dal 2020.
- Le serie RS non vanno sommate tra aree geografiche (Italia vs Nord/Centro/Sud) né tra categorie impiantistiche; usare `rs_np_t`/`rs_p_t`/`rs_totale_t` con le colonne regionali del compose.
