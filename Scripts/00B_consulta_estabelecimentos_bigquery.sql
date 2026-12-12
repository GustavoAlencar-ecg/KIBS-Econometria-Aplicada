-- RAIS - CONTAGEM DE ESTABELECIMENTOS EM ALAGOAS, 2012 A 2021
-- A tabela de estabelecimentos tem um registro por estabelecimento.
-- Contamos linhas com COUNTIF; nao existe quantidade_estabelecimentos
-- como campo de origem. Consulte o preview antes de salvar.
SELECT
  ano,
  id_municipio,
  COUNTIF(SAFE_CAST(SUBSTR(cnae_2_subclasse, 1, 2) AS INT64)
          BETWEEN 10 AND 33) AS estabelecimentos_industria,
  COUNTIF(SUBSTR(cnae_2_subclasse, 1, 2) IN
          ('61','62','63','69','70','71','72','73','74')) AS estabelecimentos_kibs,
  COUNT(*) AS estabelecimentos_total
FROM `basedosdados.br_me_rais.microdados_estabelecimentos`
WHERE ano BETWEEN 2012 AND 2021
  AND sigla_uf = 'AL'
  AND cnae_2_subclasse IS NOT NULL
GROUP BY ano, id_municipio
ORDER BY ano, id_municipio;
