# ENTREGA: ANALISE ECONOMETRICA DOS KIBS NOS MUNICIPIOS DE ALAGOAS
# Periodo: 2012-2021 | Fonte RAIS/MTE / Base dos Dados
# Este arquivo reune as etapas 01 a 10 do projeto, em ordem.
# A extracao original esta documentada no SQL entregue separadamente.
# Executar a partir da RAIZ do projeto Econometria-kibs-alagoas.
# Entradas: Dados/Rais/base_2012_2021.csv
#           Dados/Rais/estabelecimentos_2012_2021.csv
#           Dados/Rais/escolaridade_2012_2021.csv
# Os dados adicionais sao necessarios para as etapas 07 a 10.
# Pacotes: dplyr, tidyr, ggplot2, plm, lmtest, sandwich.
# IMPORTANTE: executar este arquivo substitui rodar individualmente 01-10.
# ====================================================================

# ============================================================
# ANALISE COMPLETA: KIBS NOS MUNICIPIOS DE ALAGOAS, 2012-2021
# Etapas 01 a 06 e extensoes 07 a 10, em um unico arquivo R.
# Fonte: RAIS/MTE via Base dos Dados, consulta SQL 00.
# Entrada: Dados/Rais/base_2012_2021.csv
# As extensoes 07 a 09 sao executadas apenas se ambos os CSVs adicionais existirem.
# Requer: dplyr, tidyr, ggplot2, plm, lmtest, sandwich
# Execute no DIRETORIO RAIZ do projeto RStudio.
# ============================================================



# ==============================================================
# ETAPA 01: 01_extracao_rais.R
# ==============================================================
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



# ==============================================================
# ETAPA 02: 02_tratamento_dados.R
# ==============================================================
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



# ==============================================================
# ETAPA 03: 03_construcao_painel.R
# ==============================================================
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



# ==============================================================
# ETAPA 04: 04_analise_descritiva.R
# ==============================================================
# ============================================================
# 04. ANALISE DESCRITIVA E FIGURAS PARA O ARTIGO
# Graficos SEM titulo/subtitulo/fonte internos: aparecem no DOCX.
# Identidade visual: azul da Revista de Economia Contemporanea.
# ============================================================
library(dplyr)
library(ggplot2)
dir.create('Resultados/Tabelas', recursive=TRUE, showWarnings=FALSE)
dir.create('Resultados/Gráficos', recursive=TRUE, showWarnings=FALSE)

painel <- readRDS('Dados/Painel/painel_alagoas_2012_2021.rds')
base <- readRDS('Dados/Tratados/base_kibsalagoas_2012_2021.rds')
stopifnot(nrow(painel)==1020, n_distinct(painel$id_municipio)==102)

estatisticas_gerais <- painel %>% summarise(
  observacoes=n(), media_kibs=mean(empregos_kibs),
  mediana_kibs=median(empregos_kibs), desvio_padrao_kibs=sd(empregos_kibs),
  minimo_kibs=min(empregos_kibs), maximo_kibs=max(empregos_kibs),
  media_emprego_total=mean(empregos_formais_total),
  mediana_emprego_total=median(empregos_formais_total),
  desvio_padrao_emprego_total=sd(empregos_formais_total),
  media_participacao_kibs=mean(participacao_kibs_pct),
  municipios_ano_com_kibs=sum(presenca_kibs))

evolucao_anual <- painel %>% group_by(ano) %>% summarise(
  empregos_kibs=sum(empregos_kibs), empregos_formais=sum(empregos_formais_total),
  empregos_industria=sum(empregos_industria),
  municipios_com_kibs=sum(presenca_kibs),
  participacao_kibs_pct=100*empregos_kibs/empregos_formais,
  .groups='drop')

crescimento_anual <- evolucao_anual %>% mutate(
  crescimento_kibs_pct=100*(empregos_kibs/dplyr::lag(empregos_kibs)-1))
distribuicao_anual <- painel %>% group_by(ano) %>% summarise(
  media_kibs=mean(empregos_kibs), mediana_kibs=median(empregos_kibs),
  desvio_padrao_kibs=sd(empregos_kibs), minimo_kibs=min(empregos_kibs),
  maximo_kibs=max(empregos_kibs), municipios_sem_kibs=sum(empregos_kibs==0),
  municipios_com_kibs=sum(empregos_kibs>0), .groups='drop')
ranking_2021 <- painel %>% filter(ano==2021) %>%
  arrange(desc(empregos_kibs), id_municipio) %>%
  mutate(posicao=row_number()) %>%
  select(posicao,id_municipio,empregos_kibs,empregos_formais_total,participacao_kibs_pct)
persistencia_kibs <- painel %>% group_by(id_municipio) %>% summarise(
  anos_com_kibs=sum(presenca_kibs),
  empregos_kibs_2012=empregos_kibs[ano==2012],
  empregos_kibs_2021=empregos_kibs[ano==2021],
  media_anual_kibs=mean(empregos_kibs),
  total_estoques_anuais=sum(empregos_kibs), .groups='drop') %>%
  arrange(desc(anos_com_kibs), desc(media_anual_kibs))
hhi_anual <- painel %>% group_by(ano) %>% summarise(
  media_hhi=mean(hhi_setorial),mediana_hhi=median(hhi_setorial),
  desvio_padrao_hhi=sd(hhi_setorial), menor_hhi=min(hhi_setorial),
  maior_hhi=max(hhi_setorial), .groups='drop')

# Participacao por atividade CNAE nos anos selecionados.
setores_anos <- base %>% filter(ano %in% c(2012,2016,2021)) %>%
  group_by(ano,divisao_cnae) %>%
  summarise(vinculos=sum(empregos_formais), .groups='drop') %>%
  group_by(ano) %>% mutate(participacao_pct=100*vinculos/sum(vinculos)) %>%
  ungroup()
setores_anos$divisao_cnae <- factor(setores_anos$divisao_cnae,
   levels=c('61','62','63','69','70','71','72','73','74'),
   labels=c('Tel.','TI','Inform.','Jurídica','Gestão','Arquit.','P&D','Public.','Outras'))

# Salvar tabelas; manter nomes usados nos scripts e no artigo.
tabelas <- list(
 '01_estatisticas_gerais.csv'=estatisticas_gerais,
 '02_evolucao_anual_kibs.csv'=evolucao_anual,
 '03_crescimento_anual_kibs.csv'=crescimento_anual,
 '04_distribuicao_municipal_kibs.csv'=distribuicao_anual,
 '05_ranking_municipal_2021.csv'=ranking_2021,
 '06_persistencia_kibs.csv'=persistencia_kibs,
 '11_hhi_setorial_anual.csv'=hhi_anual,
 '12_kibs_divisoes_anos_selecionados.csv'=setores_anos)
for(nome in names(tabelas))
  write.csv(tabelas[[nome]],file.path('Resultados/Tabelas',nome),row.names=FALSE)

azul <- '#00588B'
# Nenhum titulo, subtitulo ou fonte nas imagens. Estes ficam no artigo.
visual <- theme_classic(base_size=11,base_family='serif') + theme(
  axis.title=element_text(size=10), axis.text=element_text(size=9),
  axis.line=element_line(colour='#9AA5AE',linewidth=.3),
  panel.grid.major.y=element_line(colour='#E6E8EA',linewidth=.3),
  panel.grid.minor=element_blank(),
  legend.position='bottom', legend.title=element_blank(),
  plot.margin=margin(9,9,5,7))

lina <- function(tab, var, rotulo) {
  ggplot(tab,aes(x=ano,y={{var}})) +
    geom_line(linewidth=.85,color=azul)+geom_point(size=2,color=azul)+
    scale_x_continuous(breaks=2012:2021)+
    labs(x='Ano',y=rotulo)+visual
}
g1 <- lina(evolucao_anual, empregos_kibs, 'Vínculos formais KIBS')
g2 <- lina(evolucao_anual, participacao_kibs_pct, 'Participação (%)')
g3 <- lina(evolucao_anual, municipios_com_kibs, 'Municípios com KIBS') +
  coord_cartesian(ylim=c(0,102))
g4 <- ggplot(head(ranking_2021,20),
  aes(x=reorder(id_municipio,empregos_kibs),y=empregos_kibs)) +
  geom_col(fill=azul,width=.75)+coord_flip()+
  labs(x='Código IBGE do município',y='Vínculos formais KIBS')+visual
g5 <- lina(hhi_anual,media_hhi,'HHI médio municipal')
g6 <- ggplot(setores_anos,
  aes(x=divisao_cnae,y=participacao_pct,fill=factor(ano)))+
  geom_col(position=position_dodge(width=.78),width=.7) +
  scale_fill_manual(values=c('2012'='#2C77AA','2016'='#6D9B72',
                              '2021'='#77639A'))+
  labs(x='Atividades KIBS',y='Participação nos vínculos KIBS (%)') + visual

figuras <- list(
 '01_evolucao_empregos_kibs.png'=g1,
 '02_participacao_kibs.png'=g2,
 '03_municipios_com_kibs.png'=g3,
 '04_top20_empregos_kibs_2021.png'=g4,
 '05_hhi_setorial_medio.png'=g5,
 '06_composicao_atividades_kibs.png'=g6)
for(nome in names(figuras)) ggsave(file.path('Resultados/Gráficos',nome),
  plot=figuras[[nome]], width=9.2,
  height=ifelse(nome=='04_top20_empregos_kibs_2021.png',5.5,4.0),
  dpi=300,bg='white')
# Mostrar as seis figuras no painel Plots do RStudio.
# Os arquivos PNG continuam salvos em Resultados/Gráficos.
for (nome in names(figuras)) {
  print(figuras[[nome]])
}
cat('Seis graficos exibidos no Plots do RStudio.\n')

print(evolucao_anual)
cat('Script 04 concluido:',length(tabelas),'tabelas e',
    length(figuras),'figuras.
')



# ==============================================================
# ETAPA 05: 05_modelos_painel.R
# ==============================================================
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



# ==============================================================
# ETAPA 06: 06_testes_diagnosticos.R
# ==============================================================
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



# ============================================================
# EXTENSOES 07 a 10: DADOS ADICIONAIS
# Dependem dos CSVs de estabelecimentos e escolaridade.
# Se nao estiverem presentes, a analise principal 01-06 continua valida.
# ============================================================
arquivos_adicionais <- c(
  'Dados/Rais/estabelecimentos_2012_2021.csv',
  'Dados/Rais/escolaridade_2012_2021.csv')
if (all(file.exists(arquivos_adicionais))) {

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


# ============================================================
# ETAPA 09. MODELO EXPLORATORIO DE ESTABELECIMENTOS KIBS
# ============================================================
library(dplyr)
library(plm)
library(lmtest)

painel_fkibs <- readRDS('Dados/Painel/painel_ampliado_2012_2021.rds') %>%
  mutate(ln_fkibs = log1p(estabelecimentos_kibs),
         ln_find = log1p(estabelecimentos_industria),
         ln_tam = log1p(tam_industrial),
         ln_primario = log1p(empregos_primario))
vars_fkibs <- c('ln_fkibs', 'ln_find', 'ln_tam', 'ln_primario',
                'hhi_setorial', 'proporcao_superior_fora_kibs')
amostra_fkibs <- painel_fkibs[complete.cases(painel_fkibs[vars_fkibs]), ]
stopifnot(nrow(amostra_fkibs) == 920,
          dplyr::n_distinct(amostra_fkibs$id_municipio) == 100)

modelo_fkibs <- plm(
  ln_fkibs ~ ln_find + ln_tam + ln_primario + hhi_setorial +
    proporcao_superior_fora_kibs + factor(ano),
  data = pdata.frame(amostra_fkibs, index = c('id_municipio', 'ano')),
  model = 'within', effect = 'individual')
resultado_robusto_fkibs <- coeftest(
  modelo_fkibs,
  vcov. = vcovHC(modelo_fkibs, method = 'arellano',
                 type = 'HC1', cluster = 'group'))

coef_fkibs <- data.frame(
  variavel = rownames(resultado_robusto_fkibs),
  coeficiente = as.numeric(resultado_robusto_fkibs[,1]),
  erro_padrao = as.numeric(resultado_robusto_fkibs[,2]),
  estatistica = as.numeric(resultado_robusto_fkibs[,3]),
  valor_p = as.numeric(resultado_robusto_fkibs[,4]),
  row.names = NULL)
write.csv(coef_fkibs, 'Resultados/Tabelas/10_modelo_estabelecimentos_kibs.csv',
          row.names = FALSE)
saveRDS(modelo_fkibs, 'Resultados/Modelos/modelo_estabelecimentos_kibs.rds')
cat('Script 09 concluido: modelo de estabelecimentos com 920 observacoes.\n')
print(coef_fkibs[coef_fkibs$variavel %in%
      c('ln_find', 'ln_tam', 'ln_primario', 'hhi_setorial',
        'proporcao_superior_fora_kibs'), ])



# ============================================================
# ETAPA 10. DIAGNOSTICOS DOS MODELOS AMPLIADOS
# ============================================================
# ============================================================
# 10 - DIAGNOSTICOS DOS DOIS MODELOS AMPLIADOS
# KIBS - ALAGOAS | 2012-2021
# Executar DEPOIS dos scripts 07, 08 e 09.
# Nao requer novos downloads, nem altera as estimativas 08/09.
# ============================================================

library(dplyr)
library(plm)
library(lmtest)

# 1. Importar o painel ja integrado
arquivo <- "Dados/Painel/painel_ampliado_2012_2021.rds"
stopifnot(file.exists(arquivo))
dir.create("Resultados/Tabelas", recursive = TRUE, showWarnings = FALSE)
dir.create("Resultados/Modelos", recursive = TRUE, showWarnings = FALSE)

base <- readRDS(arquivo) %>%
  mutate(
    empregos_outros = empregos_formais_total - empregos_kibs - empregos_industria,
    ln_kibs = log1p(empregos_kibs),
    ln_fkibs = log1p(estabelecimentos_kibs),
    ln_industria = log1p(empregos_industria),
    ln_find = log1p(estabelecimentos_industria),
    ln_outros = log1p(empregos_outros),
    ln_tam = log1p(tam_industrial),
    ln_primario = log1p(empregos_primario)
  )

# 2. Utilizar exatamente as variaveis dos scripts 08 e 09
formula_emp <- ln_kibs ~ ln_industria + ln_outros + ln_tam +
  ln_primario + hhi_setorial + proporcao_superior_fora_kibs + factor(ano)

formula_est <- ln_fkibs ~ ln_find + ln_tam + ln_primario +
  hhi_setorial + proporcao_superior_fora_kibs + factor(ano)

# 3. Executar testes e registrar eventuais falhas sem interromper tudo
# F: pooled versus efeitos fixos
# LM: pooled versus efeitos aleatorios
# Hausman: efeitos aleatorios versus efeitos fixos
# Breusch-Pagan: heterocedasticidade na regressao POOLED equivalente
# BG: autocorrelacao serial no modelo de efeitos fixos
# Pesaran CD: dependencia transversal nos residuos dos efeitos fixos

diagnosticar <- function(dados, formula, identificador) {
  var_modelo <- all.vars(formula)
  amostra <- dados[complete.cases(dados[, var_modelo, drop = FALSE]), ]
  amostra <- amostra[apply(amostra[, var_modelo, drop = FALSE], 1, function(linha) {
    all(is.finite(as.numeric(linha)))
  }), ]
  amostra <- arrange(amostra, id_municipio, ano)

  stopifnot(!anyDuplicated(amostra[c("id_municipio", "ano")]))
  cat("\nModelo:", identificador, "| Observacoes:", nrow(amostra),
      "| Municipios:", n_distinct(amostra$id_municipio), "\n")

  painel <- pdata.frame(amostra, index = c("id_municipio", "ano"))
  pooled <- plm(formula, data = painel, model = "pooling")
  fixos <- plm(formula, data = painel, model = "within", effect = "individual")

  # Efeitos aleatorios podem apresentar singularidade. A falha fica documentada.
  aleatorios <- tryCatch(
    plm(formula, data = painel, model = "random", effect = "individual"),
    error = function(e) {
      message("Efeitos aleatorios nao estimados: ", conditionMessage(e))
      NULL
    }
  )

  funcoes <- list(
    "F: efeitos municipais" = function() pFtest(fixos, pooled),
    "LM: efeitos aleatorios" = function() plmtest(pooled, effect = "individual", type = "bp"),
    "Hausman" = function() {
      if (is.null(aleatorios)) stop("Modelo de efeitos aleatorios indisponivel")
      phtest(fixos, aleatorios)
    },
    "Heterocedasticidade no pooled" = function() bptest(lm(formula, data = amostra)),
    "Autocorrelacao serial (BG)" = function() pbgtest(fixos),
    "Dependencia transversal (CD)" = function() pcdtest(fixos, test = "cd")
  )

  saidas <- lapply(names(funcoes), function(nome) {
    tryCatch({
      t <- funcoes[[nome]]()
      data.frame(
        modelo = identificador, teste = nome,
        estatistica = unname(as.numeric(t$statistic)[1]),
        valor_p = as.numeric(t$p.value),
        situacao = "Executado", observacao = "",
        stringsAsFactors = FALSE
      )
    }, error = function(e) {
      data.frame(
        modelo = identificador, teste = nome,
        estatistica = NA_real_, valor_p = NA_real_,
        situacao = "Nao executado", observacao = conditionMessage(e),
        stringsAsFactors = FALSE
      )
    })
  })

  resultado <- bind_rows(saidas) %>%
    mutate(decisao_5pct = case_when(
      is.na(valor_p) ~ "Nao avaliado",
      valor_p < 0.05 ~ "Rejeita H0",
      TRUE ~ "Nao rejeita H0"
    ))

  # Conferencia dos coeficientes com erros-padrao agrupados por municipio.
  # Essa correcao e apropriada para correlacao intramunicipal,
  # mas nao resolve endogeneidade ou dependencia transversal por si so.
  robustos <- coeftest(
    fixos,
    vcov. = vcovHC(fixos, method = "arellano", type = "HC1", cluster = "group")
  )

  list(tabela = resultado, fixos = fixos, pooled = pooled,
       aleatorios = aleatorios, robustos = robustos,
       n = nrow(amostra), municipios = n_distinct(amostra$id_municipio))
}

# 4. Modelos dos scripts 08 e 09
empregos <- diagnosticar(base, formula_emp, "Empregos KIBS")
estabelecimentos <- diagnosticar(base, formula_est, "Estabelecimentos KIBS")

# 5. Salvar os resultados dos 12 testes (6 por modelo)
tabela_testes <- bind_rows(empregos$tabela, estabelecimentos$tabela)
print(tabela_testes, row.names = FALSE)

write.csv(
  tabela_testes,
  "Resultados/Tabelas/11_diagnosticos_modelos_ampliados.csv",
  row.names = FALSE, fileEncoding = "UTF-8"
)

saveRDS(
  list(empregos = empregos, estabelecimentos = estabelecimentos),
  "Resultados/Modelos/diagnosticos_modelos_ampliados.rds"
)

capture.output({
  cat("TESTES DOS MODELOS AMPLIADOS\n\n")
  print(tabela_testes, row.names = FALSE)
  cat("\nEMPREGOS KIBS: COEFICIENTES COM ERROS ROBUSTOS\n")
  print(empregos$robustos)
  cat("\nESTABELECIMENTOS KIBS: COEFICIENTES COM ERROS ROBUSTOS\n")
  print(estabelecimentos$robustos)
}, file = "Resultados/Modelos/relatorio_diagnosticos_ampliados.txt")

cat("\nSCRIPT 10 CONCLUIDO. Testes executados:",
    sum(tabela_testes$situacao == "Executado"), "de", nrow(tabela_testes), "\n")
cat("Resultados: Resultados/Tabelas/11_diagnosticos_modelos_ampliados.csv\n")


} else {
  cat('Etapas 07 a 10 nao executadas: faltam os CSVs adicionais.\n')
  print(arquivos_adicionais[!file.exists(arquivos_adicionais)])
}
cat('Analise KIBS concluida. Verifique Resultados/Tabelas e Resultados/Modelos.\n')
