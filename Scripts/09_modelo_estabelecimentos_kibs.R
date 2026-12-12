

# ============================================================
# 09 - MODELO DE ESTABELECIMENTOS KIBS
# Alagoas, 2012 a 2021
# Analise complementar ao modelo de empregos
# ============================================================

library(dplyr)
library(plm)
library(lmtest)

# 1. Importar o painel ampliado

dados <- readRDS(
  "Dados/Painel/painel_ampliado_2012_2021.rds"
)

# 2. Construir as variaveis

dados <- dados %>%
  mutate(
    ln_fkibs = log1p(estabelecimentos_kibs),
    ln_find = log1p(estabelecimentos_industria),
    ln_tam = log1p(tam_industrial),
    ln_primario = log1p(empregos_primario)
  )

# 3. Selecionar observacoes completas

variaveis <- c(
  "ln_fkibs",
  "ln_find",
  "ln_tam",
  "ln_primario",
  "hhi_setorial",
  "proporcao_superior_fora_kibs"
)

dados_est <- dados[
  complete.cases(dados[variaveis]),
]

cat("Observacoes:", nrow(dados_est), "\n")
cat("Municipios:", n_distinct(dados_est$id_municipio), "\n")

# 4. Organizar o painel

painel <- pdata.frame(
  dados_est,
  index = c("id_municipio", "ano")
)

# 5. Estimar o modelo de efeitos fixos

modelo_fkibs <- plm(
  ln_fkibs ~
    ln_find +
    ln_tam +
    ln_primario +
    hhi_setorial +
    proporcao_superior_fora_kibs +
    factor(ano),
  data = painel,
  model = "within",
  effect = "individual"
)

# 6. Calcular erros-padrao robustos

resultado_robusto <- coeftest(
  modelo_fkibs,
  vcov. = vcovHC(
    modelo_fkibs,
    method = "arellano",
    type = "HC1",
    cluster = "group"
  )
)

print(summary(modelo_fkibs))
print(resultado_robusto)

# 7. Organizar os coeficientes robustos

tabela_fkibs <- data.frame(
  variavel = rownames(resultado_robusto),
  coeficiente = as.numeric(resultado_robusto[, 1]),
  erro_padrao = as.numeric(resultado_robusto[, 2]),
  estatistica = as.numeric(resultado_robusto[, 3]),
  valor_p = as.numeric(resultado_robusto[, 4])
)

# 8. Salvar os resultados

write.csv(
  tabela_fkibs,
  "Resultados/Tabelas/10_modelo_estabelecimentos_kibs.csv",
  row.names = FALSE
)

saveRDS(
  modelo_fkibs,
  "Resultados/Modelos/modelo_estabelecimentos_kibs.rds"
)

cat("Modelo de estabelecimentos KIBS concluido.\n")
