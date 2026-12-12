-- PASSO 1: conferir se a tabela possui as colunas esperadas.
SELECT column_name, data_type
FROM `basedosdados.br_me_rais.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'microdados_estabelecimentos'
  AND column_name IN (
    'ano','sigla_uf','id_municipio','cnae_2_subclasse',
    'quantidade_estabelecimentos','quantidade_vinculos_ativos')
ORDER BY column_name;
