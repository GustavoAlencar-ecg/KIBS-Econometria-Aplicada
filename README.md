# KIBS em Alagoas | Econometria aplicada

**Determinantes do emprego formal nos serviços intensivos em conhecimento: uma análise dos municípios de Alagoas**

Gustavo Galindo Alencar e José Bernardo Neto | Trabalho acadêmico de Econometria, 2026.

## Objetivo

Analisar a evolução do emprego e dos estabelecimentos KIBS nos municípios de Alagoas entre 2012 e 2021, examinando associações com a estrutura produtiva por modelos estáticos de dados em painel. Adaptação regional de Giovanini, Araujo e Almeida (2026), não reprodução integral.

## Resultados

- 102 municípios, 1.020 observações no painel principal; 920 observações de 100 municípios nas extensões.
- Vínculos KIBS: 7.638 (2012) e 11.902 (2021). Estabelecimentos: 2.114 e 4.332.
- Maceió e Arapiraca concentram 76,13% dos vínculos em 2021.
- O modelo within robusto inicial indica associação positiva do emprego nos demais setores; o emprego industrial não é significativo a 5%.
- O HHI apresenta associação negativa no modelo ampliado de emprego, com cautela pela dependência transversal e possível componente mecânico. Não há inferência causal.

## Visualizações e tabelas

### Gráficos originais

![01 evolucao empregos kibs](Resultados/Gr%C3%A1ficos/01_evolucao_empregos_kibs.png)

![02 participacao kibs](Resultados/Gr%C3%A1ficos/02_participacao_kibs.png)

![03 municipios com kibs](Resultados/Gr%C3%A1ficos/03_municipios_com_kibs.png)

![04 top20 empregos kibs 2021](Resultados/Gr%C3%A1ficos/04_top20_empregos_kibs_2021.png)

![05 hhi setorial medio](Resultados/Gr%C3%A1ficos/05_hhi_setorial_medio.png)

![06 composicao atividades kibs](Resultados/Gr%C3%A1ficos/06_composicao_atividades_kibs.png)

### Tabelas de resultados

Imagens de resultados selecionados, com valores formatados para leitura. Os controles anuais foram omitidos das imagens de coeficientes; os CSVs completos preservam os resultados originais.

**Evolução anual do emprego KIBS**

![Evolução anual do emprego KIBS](Resultados/Imagens_Tabelas/02_evolucao_anual_kibs.png)

[CSV completo](Resultados/Tabelas/02_evolucao_anual_kibs.csv)

**Diagnósticos do modelo inicial**

![Diagnósticos do modelo inicial](Resultados/Imagens_Tabelas/08_testes_diagnosticos.png)

[CSV completo](Resultados/Tabelas/08_testes_diagnosticos.csv)

**Efeitos fixos: coeficientes robustos**

![Efeitos fixos: coeficientes robustos](Resultados/Imagens_Tabelas/09_coeficientes_robustos_ef.png)

[CSV completo](Resultados/Tabelas/09_coeficientes_robustos_ef.csv)

**Modelo ampliado: empregos KIBS**

![Modelo ampliado de emprego](Resultados/Imagens_Tabelas/emprego_ampliado_tabela8.png)

Valores transcritos da Tabela 8 do artigo adaptado, com arredondamento original.

**Modelo ampliado: estabelecimentos KIBS**

![Modelo ampliado: estabelecimentos KIBS](Resultados/Imagens_Tabelas/10_modelo_estabelecimentos_kibs.png)

[CSV completo](Resultados/Tabelas/10_modelo_estabelecimentos_kibs.csv)

**Diagnósticos dos modelos ampliados**

![Diagnósticos dos modelos ampliados](Resultados/Imagens_Tabelas/11_diagnosticos_modelos_ampliados.png)

[CSV completo](Resultados/Tabelas/11_diagnosticos_modelos_ampliados.csv)

[Consultar todas as tabelas originais](Resultados/Tabelas/)

## Estrutura

- `Scripts/`: código R original completo e consultas SQL BigQuery.
- `Resultados/Tabelas/`: CSVs exportados fornecidos pelos autores.
- `Resultados/Gráficos/`: gráficos originais.
- `docs/`: site estático, com indicadores agregados e resultados do artigo.
- `Dados/Rais/`: diretório local para entradas; não versionado.

## Reprodução

Abra o arquivo `.Rproj` na raiz. Instale os pacotes `dplyr`, `tidyr`, `ggplot2`, `plm`, `lmtest` e `sandwich`. No BigQuery, consulte separadamente os blocos 01, 03 e 06 do SQL e salve respectivamente `base_2012_2021.csv`, `estabelecimentos_2012_2021.csv` e `escolaridade_2012_2021.csv` em `Dados/Rais/`. Revise os custos estimados antes de executar. Rode `source("Scripts/CODIGO_R_COMPLETO_KIBS.R")` na raiz. Os três CSVs de entrada foram recebidos e conferidos, mas não acompanham o pacote público. Copie-os do seu Dados.zip para Dados/Rais/. A execução integral em R não foi validada neste ambiente.

## Verificação técnica

O CSV do painel ampliado recebido contém 999 registros, em contraste com os 1.020 esperados antes do filtro de casos completos. A junção das três entradas e do painel principal recompõe 1.020 registros; a exclusão de TAM indefinido reproduz a dimensão amostral de 920 registros em 100 municípios. O arquivo CSV de 999 linhas não foi utilizado para substituir as estimativas do artigo. Recomenda-se regenerar o painel ampliado e comparar os resultados no RStudio. A execução integral em R permanece pendente.

Os indicadores descritivos do site foram conferidos com o painel principal e a base de estabelecimentos, e os filtros, seletores e exportação CSV foram testados em Chromium.

## Site

[Acessar dashboard (após publicação)](https://gustavoalencar-ecg.github.io/KIBS-Econometria-Aplicada/)

Abra `docs/index.html` diretamente no navegador. Para publicar: GitHub Settings > Pages > Deploy from a branch > main > /docs.

## Referência

Giovanini, A.; Araujo, N. S.; Almeida, H. J. F. (2026). Determinantes dos empregos e estabelecimentos no setor de serviços de negócios intensivos em conhecimento para os municípios brasileiros. Revista de Economia Contemporânea, 30, e263006. https://doi.org/10.1590/19805527263006

Fonte: RAIS/MTE via [Base dos Dados](https://basedosdados.org/dataset/3e7c4d58-96ba-448e-b053-d385a829ef00).

Antes da publicação, confirmar autorização dos coautores e condições de divulgação dos dados e resultados. O artigo integral e os arquivos de sessão do R não foram incluídos.

Nomes municipais: códigos IBGE consultados em https://www.data-br.com/codigo-ibge/al/ e conferidos com os 102 identificadores do painel.
