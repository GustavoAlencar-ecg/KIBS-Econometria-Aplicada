# ============================================================
# 02. TRATAMENTO E IDENTIFICACAO DAS ATIVIDADES KIBS
# CNAE 2.0: 61, 62, 63, 69, 70, 71, 72, 73, 74
# ============================================================
library(dplyr)
dir.create('Dados/Tratados', recursive = TRUE, showWarnings = FALSE)

base <- readRDS('Dados/Rais/base_alagoas_2012_2021_original.rds')
base_tratada <- base %>% mutate(divisao_cnae = substr(cnae_2_subclasse, 1, 2))
cnaes_kibs <- c('61', '62', '63', '69', '70', '71', '72', '73', '74')
base_kibs <- base_tratada %>% filter(divisao_cnae %in% cnaes_kibs)

# Somar vinculos ativos. Nao contar linhas de estabelecimentos.
emprego_kibs_municipio <- base_kibs %>%
  group_by(ano, id_municipio) %>%
  summarise(empregos_kibs = sum(empregos_formais), .groups = 'drop')
emprego_kibs_anual <- emprego_kibs_municipio %>%
  group_by(ano) %>%
  summarise(empregos_kibs = sum(empregos_kibs), .groups = 'drop')
emprego_kibs_divisao <- base_kibs %>%
  group_by(ano, divisao_cnae) %>%
  summarise(empregos_kibs = sum(empregos_formais), .groups = 'drop')
municipios_kibs_ano <- emprego_kibs_municipio %>%
  filter(empregos_kibs > 0) %>%
  count(ano, name = 'municipios_com_kibs')

stopifnot(
  sum(base_kibs$empregos_formais) == sum(emprego_kibs_municipio$empregos_kibs),
  sum(base_kibs$empregos_formais) == sum(emprego_kibs_anual$empregos_kibs),
  sum(base_kibs$empregos_formais) == sum(emprego_kibs_divisao$empregos_kibs)
)

saveRDS(base_tratada, 'Dados/Tratados/base_alagoas_tratada_2012_2021.rds')
saveRDS(base_kibs, 'Dados/Tratados/base_kibsalagoas_2012_2021.rds')
write.csv(emprego_kibs_municipio, 'Dados/Tratados/emprego_kibs_municipio_2012_2021.csv', row.names = FALSE)
write.csv(emprego_kibs_anual, 'Dados/Tratados/emprego_kibs_anual_2012_2021.csv', row.names = FALSE)
write.csv(emprego_kibs_divisao, 'Dados/Tratados/emprego_kibs_divisao_2012_2021.csv', row.names = FALSE)
write.csv(municipios_kibs_ano, 'Dados/Tratados/municipios_com_kibs_2012_2021.csv', row.names = FALSE)
print(emprego_kibs_anual)
cat('Script 02 concluido. Empregos-ano KIBS:', sum(emprego_kibs_anual$empregos_kibs), '\n')
