-- mart_sintesi — Compose RU: statistiche provinciali unificate
--
-- 1 riga per (anno, regione, provincia) con RD% + costi.
--
-- Regola del denominatore: ogni media dichiara il proprio peso e la propria
-- copertura. I costi si mediano sui soli comuni che li dichiarano
-- (`pop_costi`, `n_dichiaranti_costi`), non sulla popolazione totale:
-- applicare la media a chi non dichiara gonfia il totale (2024: +9,9%
-- nazionale, +25,6% in Sicilia).
--
-- Le due medie NON sono la stessa cosa e ora sono entrambe esplicite:
--   costo_medio_euro_ab        = totale / popolazione dichiarante (pesata)
--   costo_medio_comune_euro_ab = media semplice tra comuni (non pesata)
-- La prima risponde "quanto costa a un abitante", la seconda "quanto costa
-- il comune tipo". Usare la seconda al posto della prima cambia il numero
-- anche del 30% in una provincia (2024: La Spezia 393,72 vs 294,29).

SELECT
    anno,
    regione,
    provincia,
    count(*) AS n_comuni,
    count(ctot_euro_ab) AS n_dichiaranti_costi,
    round(sum(popolazione), 0) AS popolazione_totale,
    round(sum(pop_costi), 0) AS pop_costi,

    -- Misure additive: si possono sommare dentro il gruppo e tra gruppi.
    round(sum(totale_ru_tonnellate), 3) AS ru_t,
    round(sum(totale_rd_tonnellate), 3) AS rd_t,
    round(sum(costo_totale_eur), 2) AS costo_totale_eur,
    round(sum(costo_totale_eur) / 1e6, 3) AS costo_totale_mln,

    -- Rapporti ricalcolati dai totali, mai media di medie.
    round(
        100.0 * sum(totale_rd_tonnellate) / nullif(sum(totale_ru_tonnellate), 0), 2
    ) AS rd_media_ponderata,
    round(
        sum(totale_ru_tonnellate) * 1000.0 / nullif(sum(popolazione), 0), 1
    ) AS kg_ru_procapite,
    round(
        sum(totale_rd_tonnellate) * 1000.0 / nullif(sum(popolazione), 0), 1
    ) AS kg_rd_procapite,

    -- Costi: numeratore / denominatore dichiarante.
    round(
        sum(costo_totale_eur) / nullif(sum(pop_costi), 0), 2
    ) AS costo_medio_euro_ab,
    round(
        sum(costo_totale_eur) / nullif(sum(ru_t_costi) * 1000.0, 0) * 100, 2
    ) AS costo_medio_cent_kg,

    -- Media semplice tra comuni, esplicita: descrive il comune tipo, non
    -- l'abitante tipo. Non usarla per un totale o un confronto con ISPRA.
    round(avg(ctot_euro_ab), 2) AS costo_medio_comune_euro_ab,
    round(avg(kg_ru_per_abitante), 1) AS kg_ru_medio
FROM clean_input
WHERE popolazione > 0
  AND provincia IS NOT NULL
GROUP BY anno, regione, provincia
ORDER BY anno DESC, rd_media_ponderata DESC
