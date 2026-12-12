# ============================================================
# 03. PAINEL BALANCEADO: 102 MUNICIPIOS X 10 ANOS = 1.020
# Complementos calculaveis na RAIS: PRI e HHI (exploratorios)
# ============================================================
library(dplyr)
library(tidyr)
dir.create('Dados/Painel', recursive = TRUE, showWarnings = FALSE)

base <- readRDS('Dados/Tratados/base_alagoas_tratada_2012_2021.rds')
kibs <- read.csv('Dados/Tratados/emprego_kibs_municipio_2012_2021.csv',
                 colClasses = c(id_municipio = 'character'))
chave <- c('ano', 'id_municipio')
estrutura <- expand_grid(id_municipio = sort(unique(base$id_municipio)), ano = 2012:2021)

# Emprego formal total, manufatura (10-33) e setor primario (01-09).
agregar <- function(dados, nome) {
  dados %>% group_by(ano, id_municipio) %>%
    summarise(valor = sum(empregos_formais), .groups = 'drop') %>%
    rename(!!nome := valor)
}
total <- agregar(base, 'empregos_formais_total')
industria <- agregar(filter(base, divisao_cnae %in% sprintf('%02d', 10:33)), 'empregos_industria')
primario <- agregar(filter(base, divisao_cnae %in% sprintf('%02d', 1:9)), 'empregos_primario')

# HHI setorial do emprego, calculado sobre divisoes CNAE (0 a 1).
hhi <- base %>%
  group_by(ano, id_municipio, divisao_cnae) %>%
  summarise(vinculos = sum(empregos_formais), .groups = 'drop') %>%
  group_by(ano, id_municipio) %>%
  mutate(participacao = vinculos / sum(vinculos)) %>%
  summarise(hhi_setorial = sum(participacao^2), .groups = 'drop')

painel_alagoas <- estrutura %>%
  left_join(total, by = chave) %>%
  left_join(kibs, by = chave) %>%
  left_join(industria, by = chave) %>%
  left_join(primario, by = chave) %>%
  left_join(hhi, by = chave)
stopifnot(!anyNA(painel_alagoas$empregos_formais_total))

# A ausencia de registros setoriais e convertida em zero somente
# se o municipio-ano tem emprego formal registrado na base total.
painel_alagoas <- painel_alagoas %>%
  mutate(
    empregos_kibs = replace_na(empregos_kibs, 0),
    empregos_industria = replace_na(empregos_industria, 0),
    empregos_primario = replace_na(empregos_primario, 0),
    participacao_kibs_pct = 100 * empregos_kibs / empregos_formais_total,
    presenca_kibs = as.integer(empregos_kibs > 0)
  ) %>% arrange(id_municipio, ano)

stopifnot(
  nrow(painel_alagoas) == 1020,
  !anyDuplicated(painel_alagoas[chave]),
  !anyNA(painel_alagoas),
  all(painel_alagoas$empregos_kibs + painel_alagoas$empregos_industria <=
        painel_alagoas$empregos_formais_total),
  all(between(painel_alagoas$hhi_setorial, 0, 1)),
  sum(painel_alagoas$empregos_kibs) == sum(kibs$empregos_kibs),
  sum(painel_alagoas$empregos_formais_total) == sum(base$empregos_formais)
)
saveRDS(painel_alagoas, 'Dados/Painel/painel_alagoas_2012_2021.rds')
write.csv(painel_alagoas, 'Dados/Painel/painel_alagoas_2012_2021.csv', row.names = FALSE)
cat('Script 03 concluido. Observacoes:', nrow(painel_alagoas), '\n')
