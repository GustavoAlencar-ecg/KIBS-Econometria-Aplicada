-- PASSO 4 (OPCIONAL): proporcao de trabalhadores com superior
-- completo/mestrado/doutorado FORA dos KIBS, entre escolaridade valida.
-- Antes de executar, verifique custo e codigos do grau de instrucao.
-- grau_instrucao_apos_2005: 9=superior completo, 10=mestrado, 11=doutorado.
-- Consulte a distribuicao de codigos em amostra de 2021 antes de usar.
WITH vinculos AS (
  SELECT ano, id_municipio,
    SAFE_CAST(grau_instrucao_apos_2005 AS INT64) AS escolaridade
  FROM `basedosdados.br_me_rais.microdados_vinculos`
  WHERE ano BETWEEN 2012 AND 2021
    AND sigla_uf = 'AL'
    AND SAFE_CAST(vinculo_ativo_3112 AS INT64) = 1
    AND cnae_2_subclasse IS NOT NULL
    AND SUBSTR(cnae_2_subclasse,1,2) NOT IN
      ('61','62','63','69','70','71','72','73','74')
)
SELECT ano, id_municipio,
  COUNTIF(escolaridade BETWEEN 1 AND 11)
    AS vinculos_fora_kibs_com_escolaridade,
  COUNTIF(escolaridade IN (9,10,11))
    AS superior_fora_kibs,
  SAFE_DIVIDE(
    COUNTIF(escolaridade IN (9,10,11)),
    COUNTIF(escolaridade BETWEEN 1 AND 11)
  ) AS proporcao_superior_fora_kibs
FROM vinculos
GROUP BY ano, id_municipio
ORDER BY ano, id_municipio;
