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
