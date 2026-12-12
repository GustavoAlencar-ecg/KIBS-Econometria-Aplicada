# ============================================================
# 06. TESTES DE ESPECIFICACAO E INFERENCIA ROBUSTA
# Heterocedasticidade BP examinada no pooled, nao no within.
# Erros-padrao Arellano HC1 agrupados por municipio para EF.
# ============================================================
library(plm)
library(lmtest)
library(sandwich)
library(dplyr)

modelos <- readRDS('Resultados/Modelos/modelos_preliminares_2012_2021.rds')
dados <- readRDS('Resultados/Modelos/dados_modelos_2012_2021.rds')
pooled <- modelos$pooled
ef <- modelos$efeitos_fixos
ea <- modelos$efeitos_aleatorios

# H0: pooled suficiente (F/LM), RE consistente (Hausman),
# ausencia das violacoes diagnosticadas (ultimos tres testes).
testes <- list(
  'F: efeitos fixos' = pFtest(ef, pooled),
  'LM: efeitos aleatorios' = plmtest(pooled, effect = 'individual', type = 'bp'),
  'Hausman' = phtest(ef, ea),
  'Heterocedasticidade pooled' = bptest(
    lm(ln_kibs ~ ln_industria + ln_outros + factor(ano), data = dados)),
  'Autocorrelacao serial' = pbgtest(ef),
  'Dependencia transversal (CD)' = pcdtest(ef, test = 'cd'))
tabela_diagnosticos <- data.frame(
  teste = names(testes),
  estatistica = vapply(testes, function(z) unname(as.numeric(z$statistic)[1]), numeric(1)),
  valor_p = vapply(testes, function(z) as.numeric(z$p.value), numeric(1)),
  situacao = 'Executado', row.names = NULL)
tabela_diagnosticos$decisao_5pct <- ifelse(
  tabela_diagnosticos$valor_p < 0.05, 'Rejeita H0', 'Nao rejeita H0')

# Matrizes de covariancia robustas e inferencia com G-1 graus de liberdade.
matriz_robusta <- vcovHC(ef, method = 'arellano', type = 'HC1', cluster = 'group')
b <- coef(ef)
se <- sqrt(diag(matriz_robusta))[names(b)]
stopifnot(length(se) == length(b), !anyNA(se), all(se > 0))
t_est <- b / se
G <- n_distinct(dados$id_municipio)
tabela_robusta <- data.frame(
  variavel = names(b), estimativa = as.numeric(b),
  erro_padrao_robusto = as.numeric(se),
  estatistica = as.numeric(t_est),
  valor_p = 2 * pt(-abs(as.numeric(t_est)), df = G - 1),
  row.names = NULL)

# Verificacao adicional opcional: Driscoll-Kraay (T=10: interpretar com cautela).
# A matriz pode ser consultada apos a execucao, sem alterar os resultados principais.
matriz_scc <- tryCatch(vcovSCC(ef, type = 'HC1', maxlag = 2),
                       error = function(e) NULL)

write.csv(tabela_diagnosticos, 'Resultados/Tabelas/08_testes_diagnosticos.csv', row.names = FALSE)
write.csv(tabela_robusta, 'Resultados/Tabelas/09_coeficientes_robustos_ef.csv', row.names = FALSE)
saveRDS(list(testes = testes, tabela_robusta = tabela_robusta,
             matriz_robusta = matriz_robusta, matriz_scc = matriz_scc),
        'Resultados/Modelos/diagnosticos_preliminares_2012_2021.rds')
capture.output({
  print(tabela_diagnosticos)
  cat('\nCOEFICIENTES EF COM ERROS ROBUSTOS (G-1)\n')
  print(tabela_robusta)
}, file = 'Resultados/Modelos/relatorio_diagnosticos_preliminares.txt')
print(tabela_diagnosticos)
print(tabela_robusta[tabela_robusta$variavel %in% c('ln_industria', 'ln_outros'), ])
cat('Script 06 concluido. Seis testes e correcao por municipio.\n')
