-- mart_comuni — Compose RU: vista unificata comuni
--
-- 1 riga per comune × anno con tutti gli attributi.
-- Uso: dashboard, analisi territoriali, ranking civico.
--
-- Contratto: il mart porta la riga del clean senza ricalcolare nulla. Le
-- colonne sono elencate per intero (non `SELECT *`) perché questo è il
-- contratto pubblico: una colonna assente qui è una scelta dichiarata.

SELECT
    -- Chiave e dimensioni
    anno,
    codice_comune_istat,
    regione,
    provincia,
    comune,
    tipo_dato,
    unita,
    popolazione,
    classe_demografica,
    fascia_rd,
    -- Base: raccolta
    totale_ru_tonnellate,
    totale_rd_tonnellate,
    percentuale_rd,
    kg_ru_per_abitante,
    kg_rd_per_abitante,
    -- Frazioni (1:1 con il base)
    frazione_umida_t,
    verde_t,
    carta_t,
    vetro_t,
    legno_t,
    metallo_t,
    plastica_t,
    raee_t,
    tessili_t,
    selettiva_t,
    cd_t,
    pulizia_stradale_t,
    ingombranti_t,
    altro_t,
    ingombranti_smalt_t,
    indifferenziato_t,
    -- Benchmark
    media_nazionale_rd,
    media_regionale_rd,
    percentile_nazionale,
    -- Costi pro capite (rapporti: non si sommano)
    ctot_euro_ab,
    crt_euro_ab,
    cts_euro_ab,
    crd_euro_ab,
    ctr_euro_ab,
    csl_euro_ab,
    cc_euro_ab,
    ck_euro_ab,
    ctot_cent_kg,
    crt_cent_kg,
    crd_cent_kg,
    csl_cent_kg,
    cc_cent_kg,
    ck_cent_kg,
    -- Misure additive del costo: numeratore + denominatore + peso insieme.
    -- Aggregazione corretta: sum(costo_totale_eur) / sum(pop_costi).
    costo_totale_eur,
    pop_costi,
    ru_t_costi
FROM clean_input
ORDER BY anno, regione, provincia, comune
