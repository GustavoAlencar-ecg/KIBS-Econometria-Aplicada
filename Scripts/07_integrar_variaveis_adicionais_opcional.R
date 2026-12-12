# ============================================================
# 07. EXTENSAO OPCIONAL - INTEGRAR ESTABELECIMENTOS E ESCOLARIDADE
# Executar somente APOS baixar e verificar os CSVs do BigQuery.
# Nao altera o painel principal nem o modelo 05.
# ============================================================
library(dplyr)
entrada <- 'Dados/Rais/estabelecimentos_2012_2021.csv'
if (!file.exists(entrada)) stop('Baixe o CSV de estabelecimentos: ', entrada)

painel <- readRDS('Dados/Painel/painel_alagoas_2012_2021.rds')
est <- read.csv(entrada, colClasses=c(id_municipio='character'))
campos <- c('ano','id_municipio','estabelecimentos_industria',
            'estabelecimentos_kibs','estabelecimentos_total')
stopifnot(all(campos %in% names(est)), !anyNA(est[campos]),
          !anyDuplicated(est[c('ano','id_municipio')]),
          all(est$estabelecimentos_industria >= 0),
          all(est$estabelecimentos_kibs >= 0),
          all(est$estabelecimentos_industria <= est$estabelecimentos_total),
          all(est$estabelecimentos_kibs <= est$estabelecimentos_total))

novo <- left_join(painel, est, by=c('ano','id_municipio'))
stopifnot(nrow(novo)==1020,
          !anyNA(novo$estabelecimentos_industria),
          !anyNA(novo$estabelecimentos_kibs))

# TAM nao e zero quando inexiste industria; e indefinido (NA).
novo <- novo %>% mutate(
  tam_industrial = if_else(estabelecimentos_industria > 0,
     empregos_industria / estabelecimentos_industria, NA_real_))

# Escolaridade adicional, caso a extracao tenha sido validada.
arq_sup <- 'Dados/Rais/escolaridade_2012_2021.csv'
if (file.exists(arq_sup)) {
  sup <- read.csv(arq_sup, colClasses=c(id_municipio='character'))
  campos_sup <- c('ano','id_municipio','superior_fora_kibs',
                  'vinculos_fora_kibs_com_escolaridade',
                  'proporcao_superior_fora_kibs')
  stopifnot(all(campos_sup %in% names(sup)),
            !anyDuplicated(sup[c('ano','id_municipio')]),
            all(sup$superior_fora_kibs <=
                  sup$vinculos_fora_kibs_com_escolaridade, na.rm=TRUE))
  novo <- left_join(novo, sup, by=c('ano','id_municipio'))
  stopifnot(nrow(novo)==1020)
}

saveRDS(novo,'Dados/Painel/painel_ampliado_2012_2021.rds')
write.csv(novo,'Dados/Painel/painel_ampliado_2012_2021.csv',row.names=FALSE)
cat('07 concluido: painel ampliado salvo, original preservado.\n')


# 1. Conferir se os dois arquivos estao na pasta

file.exists(
  "Dados/Rais/estabelecimentos_2012_2021.csv"
)

file.exists(
  "Dados/Rais/escolaridade_2012_2021.csv"
)

# 2. Integrar estabelecimentos e escolaridade

source(
  "Scripts/07_integrar_variaveis_adicionais_opcional.R"
)

# 3. Carregar o painel ampliado

painel_ampliado <- readRDS(
  "Dados/Painel/painel_ampliado_2012_2021.rds"
)

# 4. Verificar se tudo foi incorporado

dim(painel_ampliado)

names(painel_ampliado)

summary(
  painel_ampliado$proporcao_superior_fora_kibs
)

sum(
  is.na(painel_ampliado$proporcao_superior_fora_kibs)
)

View(painel_ampliado)
