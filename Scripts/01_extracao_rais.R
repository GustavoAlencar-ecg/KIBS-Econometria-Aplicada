# ============================================================
# 01. IMPORTACAO E AUDITORIA DA RAIS | ALAGOAS, 2012 A 2021
# Entrada: Dados/Rais/base_2012_2021.csv (extraido do BigQuery)
# Saida: Dados/Rais/base_alagoas_2012_2021_original.rds
# ============================================================
library(dplyr)

arquivo <- 'Dados/Rais/base_2012_2021.csv'
if (!file.exists(arquivo)) {
  stop('Arquivo nao encontrado: ', arquivo, '\nDiretorio atual: ', getwd(),
       '\nConfira se o projeto .Rproj esta aberto e o CSV esta em Dados/Rais.')
}
base_alagoas <- read.csv(
  arquivo,
  colClasses = c(id_municipio = 'character', cnae_2_subclasse = 'character'),
  stringsAsFactors = FALSE
)

# Verificar unidade de observacao e informacoes basicas.
stopifnot(
  identical(names(base_alagoas), c('ano', 'id_municipio',
                                   'cnae_2_subclasse', 'empregos_formais')),
  identical(sort(unique(base_alagoas$ano)), 2012:2021),
  n_distinct(base_alagoas$id_municipio) == 102,
  !anyNA(base_alagoas),
  all(grepl('^27[0-9]{5}$', base_alagoas$id_municipio)),
  all(grepl('^[0-9]{7}$', base_alagoas$cnae_2_subclasse)),
  all(base_alagoas$empregos_formais >= 0),
  all(base_alagoas$empregos_formais %% 1 == 0),
  !anyDuplicated(base_alagoas[c('ano', 'id_municipio', 'cnae_2_subclasse')])
)

# Auditoria por ano, com verificacao de todos os 102 municipios.
auditoria <- base_alagoas %>%
  group_by(ano) %>%
  summarise(registros = n(), municipios = n_distinct(id_municipio),
            vinculos_formais = sum(empregos_formais), .groups = 'drop')
stopifnot(all(auditoria$municipios == 102), nrow(base_alagoas) == 97641)

saveRDS(base_alagoas, 'Dados/Rais/base_alagoas_2012_2021_original.rds')
write.csv(auditoria, 'Dados/Rais/auditoria_rais_2012_2021.csv', row.names = FALSE)
print(auditoria)
cat('Script 01 concluido. Registros:', nrow(base_alagoas), '\n')
