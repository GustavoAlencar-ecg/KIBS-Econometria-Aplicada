-- Opcional: conferir quais codigos de escolaridade aparecem em AL/2021.
-- Antes de executar, confira a estimativa de processamento no BigQuery.
SELECT
  grau_instrucao_apos_2005,
  COUNT(*) AS registros_ativos
FROM `basedosdados.br_me_rais.microdados_vinculos`
WHERE ano = 2021 AND sigla_uf = 'AL'
  AND SAFE_CAST(vinculo_ativo_3112 AS INT64) = 1
GROUP BY grau_instrucao_apos_2005
ORDER BY grau_instrucao_apos_2005;
