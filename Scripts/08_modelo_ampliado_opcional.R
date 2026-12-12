# ============================================================
# 08. OPCIONAL: MODELO AMPLIADO (NAO SUBSTITUI O MODELO PRINCIPAL)
# Estima somente apos executar o script 07 e validar o CSV novo.
# Possivel reducao da amostra nos locais sem industria (TAM = NA).
# ============================================================
library(dplyr)
library(plm)
library(lmtest)
arq <- 'Dados/Painel/painel_ampliado_2012_2021.rds'
if (!file.exists(arq)) stop('Execute 07 apos baixar os CSVs.')
dados <- readRDS(arq) %>% mutate(
  empregos_outros=empregos_formais_total-empregos_kibs-empregos_industria,
  ln_kibs=log1p(empregos_kibs),ln_industria=log1p(empregos_industria),
  ln_outros=log1p(empregos_outros),ln_tam=log1p(tam_industrial),
  ln_primario=log1p(empregos_primario))

variaveis <- c('ln_kibs','ln_industria','ln_outros','ln_tam',
               'ln_primario','hhi_setorial')
if ('proporcao_superior_fora_kibs' %in% names(dados)) {
  variaveis <- c(variaveis,'proporcao_superior_fora_kibs')
}
dados_est <- dados[complete.cases(dados[variaveis]),]
cat('Observacoes completas:',nrow(dados_est),'de',nrow(dados),'
')
if(nrow(dados_est)<200) stop('Poucas observacoes completas; revise a amostra e os NA.')
if (dplyr::n_distinct(dados_est$id_municipio)<20) stop('Menos de 20 municipios no modelo ampliado.')
formula_est <- as.formula(paste('ln_kibs ~',
  paste(setdiff(variaveis,'ln_kibs'),collapse=' + '),'+ factor(ano)'))
p <- pdata.frame(dados_est,index=c('id_municipio','ano'))
ef_ampliado <- plm(formula_est,data=p,model='within',effect='individual')
robusto <- coeftest(ef_ampliado,
  vcov.=vcovHC(ef_ampliado,method='arellano',type='HC1',cluster='group'))
print(summary(ef_ampliado));print(robusto)
saveRDS(list(modelo=ef_ampliado,robusto=robusto,formula=formula_est),
 'Resultados/Modelos/modelo_ampliado_opcional.rds')
cat('Modelo ampliado EXPLORATORIO. Nao substituir artigo sem revisao.
')
