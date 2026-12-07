-- clean.sql — Compose RU: unifica ispra-ru-base + costi su comune
--
-- Legge il mart comunale di `ispra_ru_base` (support dataset, anno del run)
-- e JOIN con i costi. Output: 1 riga per comune × anno con RD% + costi.
-- Il raw locale non serve più: `{support.X.mart.TABLE}` è il file dell'anno
-- del run (toolkit#594), quindi il compose non ha un raw proprio.

WITH base AS (
    SELECT
        anno,
        codice_comune_istat,
        regione,
        provincia,
        comune,
        popolazione,
        totale_ru_tonnellate,
        totale_rd_tonnellate,
        percentuale_rd,
        kg_ru_per_abitante,
        kg_rd_per_abitante,
        classe_demografica,
        media_nazionale_rd,
        media_regionale_rd,
        percentile_nazionale,
        fascia_rd,
        -- Attributi che distinguono le unità: senza `tipo_dato` un comune che
        -- dichiara e un'aggregazione ISPRA sono indistinguibili (in Valle
        -- d'Aosta 2024 sono 1 comune + 4 aggregazioni).
        tipo_dato,
        unita,
        -- Frazioni: sono 1:1 con la riga del base. Portarle non moltiplica
        -- nulla e rende il compose utilizzabile per la composizione della RD,
        -- che altrimenti obbliga a tornare su ispra_ru_base e ri-joinare i costi.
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
        indifferenziato_t
    FROM read_parquet('{support.ispra_ru_base.mart.mart_comuni}')
),

costi_pc AS (
    SELECT
        anno,
        codice_comune_istat,
        crt_euro_ab,
        cts_euro_ab,
        crd_euro_ab,
        ctr_euro_ab,
        csl_euro_ab,
        cc_euro_ab,
        ck_euro_ab,
        ctot_euro_ab
    FROM read_parquet('{support.costi_procapite.clean}')
),

costi_kg AS (
    SELECT
        anno,
        codice_comune_istat,
        crt_cent_kg,
        crd_cent_kg,
        csl_cent_kg,
        cc_cent_kg,
        ck_cent_kg,
        ctot_cent_kg
    FROM read_parquet('{support.costi_kg.clean}')
)

SELECT
    -- Base: si porta l'intera riga comunale (1:1), non solo una proiezione.
    -- Il compose aggiunge i costi; non deve togliere attributi che la fonte
    -- espone già sulla stessa riga.
    b.*,
    -- Costi pro capite
    -- CTS (trattamento e smaltimento) e CTR (trattamento e recupero) sono
    -- l'unica coppia che separa il costo dello smaltimento da quello del
    -- recupero: senza, il compose non può rispondere a "costi o benefici?".
    c.ctot_euro_ab,
    c.crt_euro_ab,
    c.cts_euro_ab,
    c.crd_euro_ab,
    c.ctr_euro_ab,
    c.csl_euro_ab,
    c.cc_euro_ab,
    c.ck_euro_ab,
    -- Costi per kg
    k.ctot_cent_kg,
    k.crt_cent_kg,
    k.crd_cent_kg,
    k.csl_cent_kg,
    k.cc_cent_kg,
    k.ck_cent_kg,
    -- Misura additiva del costo. `ctot_euro_ab` è un rapporto: sommarlo, o
    -- moltiplicarlo per la popolazione intera, dà un numero che non esiste
    -- (2024: 195,73 €/ab invece di 214,94). Qui il numeratore e il suo
    -- denominatore viaggiano insieme alla riga, così l'aggregazione corretta
    -- è `sum(costo_totale_eur) / sum(pop_costi)`.
    ROUND(b.popolazione * c.ctot_euro_ab, 2) AS costo_totale_eur,
    CASE
        WHEN c.ctot_euro_ab IS NOT NULL THEN b.popolazione
    END AS pop_costi,
    CASE
        WHEN c.ctot_euro_ab IS NOT NULL THEN b.totale_ru_tonnellate
    END AS ru_t_costi
FROM base b
LEFT JOIN costi_pc c ON b.anno = c.anno AND b.codice_comune_istat = c.codice_comune_istat
LEFT JOIN costi_kg k ON b.anno = k.anno AND b.codice_comune_istat = k.codice_comune_istat
