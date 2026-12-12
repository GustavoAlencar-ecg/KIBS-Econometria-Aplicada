-- PASSO 3 (OPCIONAL): verificar schema dos microdados de vinculos.
-- Pode processar mais dados do que a consulta de estabelecimentos.
SELECT column_name, data_type
FROM `basedosdados.br_me_rais.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'microdados_vinculos'
  AND column_name IN ('ano', 'sigla_uf', 'id_municipio',
   'cnae_2_subclasse','vinculo_ativo_3112','grau_instrucao_apos_2005')
ORDER BY column_name;
