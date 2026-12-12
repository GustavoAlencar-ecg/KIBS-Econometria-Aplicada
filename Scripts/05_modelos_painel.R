# ============================================================
# 05. MODELOS DE PAINEL ESTATICOS | ESPECIFICACAO PRELIMINAR
# Dependente: log(1+empregos KIBS); controles anuais.
# ============================================================
library(dplyr)
library(plm)
dir.create('Resultados/Modelos', recursive = TRUE, showWarnings = FALSE)
dir.create('Resultados/Tabelas', recursive = TRUE, showWarnings = FALSE)

painel <- readRDS('Dados/Painel/painel_alagoas_2012_2021.rds')
dados_modelos <- painel %>% mutate(
  empregos_outros = empregos_formais_total - empregos_kibs - empregos_industria,
  ln_kibs = log1p(empregos_kibs),
  ln_industria = log1p(empregos_industria),
  ln_outros = log1p(empregos_outros))
stopifnot(
  nrow(dados_modelos) == 1020,
  all(dados_modelos$empregos_outros >= 0),
  all(is.finite(as.matrix(dados_modelos[c('ln_kibs', 'ln_industria', 'ln_outros')]))))

painel_modelos <- pdata.frame(dados_modelos, index = c('id_municipio', 'ano'))
stopifnot(is.pbalanced(painel_modelos))
formula_modelo <- ln_kibs ~ ln_industria + ln_outros + factor(ano)
modelo_pooled <- plm(formula_modelo, data = painel_modelos, model = 'pooling')
modelo_ef <- plm(formula_modelo, data = painel_modelos, model = 'within', effect = 'individual')
modelo_ea <- plm(formula_modelo, data = painel_modelos, model = 'random', effect = 'individual')
stopifnot(nobs(modelo_pooled) == 1020, nobs(modelo_ef) == 1020,
          nobs(modelo_ea) == 1020)

modelos <- list(pooled = modelo_pooled, efeitos_fixos = modelo_ef,
               efeitos_aleatorios = modelo_ea)
extrair <- function(objeto, nome) {
  coefs <- as.matrix(summary(objeto)$coefficients)
  data.frame(modelo = nome, variavel = rownames(coefs),
             estimativa = coefs[, 1], erro_padrao = coefs[, 2],
             estatistica = coefs[, 3], valor_p = coefs[, 4], row.names = NULL)
}
tabela <- bind_rows(extrair(modelo_pooled, 'Pooled OLS'),
                    extrair(modelo_ef, 'Efeitos fixos'),
                    extrair(modelo_ea, 'Efeitos aleatorios'))

saveRDS(dados_modelos, 'Resultados/Modelos/dados_modelos_2012_2021.rds')
saveRDS(modelos, 'Resultados/Modelos/modelos_preliminares_2012_2021.rds')
write.csv(tabela, 'Resultados/Tabelas/07_coeficientes_modelos_preliminares.csv', row.names = FALSE)
capture.output({
  cat('POOLED OLS\n'); print(summary(modelo_pooled))
  cat('\nEFEITOS FIXOS\n'); print(summary(modelo_ef))
  cat('\nEFEITOS ALEATORIOS\n'); print(summary(modelo_ea))
}, file = 'Resultados/Modelos/resumos_modelos_preliminares.txt')
print(tabela %>% filter(variavel %in% c('ln_industria', 'ln_outros')))
cat('Script 05 concluido. Modelos estaticos preliminares.\n')
