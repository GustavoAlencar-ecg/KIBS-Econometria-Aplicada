-- Fonte: RAIS/MTE via Base dos Dados, BigQuery.
-- Extracao: estoque de vinculos ativos por ano, municipio e subclasse CNAE.
-- Periodo: 2012 a 2021. Abrangencia: Alagoas (AL).
SELECT
  ano,
  id_municipio,
  cnae_2_subclasse,
  SUM(quantidade_vinculos_ativos) AS empregos_formais
FROM `basedosdados.br_me_rais.microdados_estabelecimentos`
WHERE ano BETWEEN 2012 AND 2021
  AND sigla_uf = 'AL'
  AND cnae_2_subclasse IS NOT NULL
GROUP BY ano, id_municipio, cnae_2_subclasse
ORDER BY ano, id_municipio, cnae_2_subclasse;
