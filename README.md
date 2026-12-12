# KIBS em Alagoas | Econometria Aplicada

**Determinantes do emprego formal nos serviços intensivos em conhecimento: uma análise dos municípios de Alagoas**

Gustavo Galindo Alencar e José Bernardo Neto | Trabalho acadêmico de Econometria, 2026.

[**Acessar site**](https://gustavoalencar-ecg.github.io/KIBS-Econometria-Aplicada/)

## Objetivo

Analisar a evolução do emprego e dos estabelecimentos nos serviços empresariais intensivos em conhecimento (*Knowledge-Intensive Business Services*, KIBS) nos municípios de Alagoas entre 2012 e 2021. O estudo investiga associações com a estrutura produtiva local por meio de modelos de dados em painel, em uma adaptação regional de Giovanini, Araujo e Almeida (2026).

## Dados e metodologia

- **Fonte:** RAIS/MTE, via Base dos Dados, com extração em SQL no Google BigQuery.
- **Recorte:** 102 municípios de Alagoas, de 2012 a 2021.
- **Delimitação setorial:** CNAE 2.0, divisões 61, 62, 63, 69, 70, 71, 72, 73 e 74.
- **Métodos:** pooled OLS, efeitos fixos e aleatórios, testes de especificação e diagnóstico, erros-padrão robustos agrupados por município.
- **Ferramentas:** R, SQL, Google BigQuery e HTML.

## Análise descritiva

1. Evolução do emprego formal KIBS.
2. Participação dos KIBS no emprego formal.
3. Municípios com emprego formal KIBS.
4. Municípios com maior estoque de vínculos KIBS em 2021.
5. Concentração setorial média do emprego formal (HHI).
6. Composição dos vínculos KIBS por atividade econômica.

**Figura 1**

![Figura 1](Resultados/Figuras_README/figura_01.png)

**Figura 2**

![Figura 2](Resultados/Figuras_README/figura_02.png)

**Figura 3**

![Figura 3](Resultados/Figuras_README/figura_03.png)

**Figura 4**

![Figura 4](Resultados/Figuras_README/figura_04.png)

**Figura 5**

![Figura 5](Resultados/Figuras_README/figura_05.png)

**Figura 6**

![Figura 6](Resultados/Figuras_README/figura_06.png)

## Resultados econométricos

As tabelas abaixo reproduzem os resultados reportados no artigo adaptado, com o arredondamento original.

### Tabela 5. Modelos estáticos preliminares para os empregos KIBS

| Regressor | Pooled OLS | Efeitos fixos | Efeitos aleatórios |
| --- | --- | --- | --- |
| ln_industria | 0,0748*** | 0,0243 | 0,1279*** |
| ln_outros | 1,2141*** | 0,2519*** | 0,7224*** |
| R² reportado | 0,7305 | 0,2725 | 0,3872 |
| Observações | 1.020 | 1.020 | 1.020 |
| Controles anuais | Sim | Sim | Sim |

`***` indica significância a 1%.

### Tabela 6. Testes de especificação e diagnósticos

| Teste | Estatística | Valor-p |
| --- | --- | --- |
| F para efeitos fixos | 15,572 | &lt; 0,001 |
| LM de Breusch-Pagan | 1.143,821 | &lt; 0,001 |
| Hausman | 148,347 | &lt; 0,001 |
| Heterocedasticidade, pooled | 16,728 | 0,1162 |
| Autocorrelação serial | 203,703 | &lt; 0,001 |
| Dependência transversal, CD | 0,966 | 0,3338 |

### Tabela 7. Efeitos fixos com erros-padrão robustos por município

| Regressor | Coeficiente | Erro-padrão robusto | Valor-p |
| --- | --- | --- | --- |
| ln_industria | 0,0243 | 0,0414 | 0,5583 |
| ln_outros | 0,2519 | 0,0747 | 0,0011 |

### Tabela 8. Efeitos fixos ampliados para empregos e estabelecimentos KIBS

| Variável | Empregos: coef. (EP) | Empregos: p | Estabelecimentos: coef. (EP) | Estabelecimentos: p |
| --- | --- | --- | --- | --- |
| Emprego industrial (log1p) | 0,0460 (0,0978) | 0,6378 | n.a. | n.a. |
| Estab. industriais (log1p) | n.a. | n.a. | 0,1303 (0,0670) | 0,0521 |
| Emprego em outros setores (log1p) | 0,5512 (0,1191) | &lt; 0,001 | n.a. | n.a. |
| Tamanho médio industrial (log1p) | -0,0837 (0,1239) | 0,4998 | -0,0114 (0,0235) | 0,6277 |
| Emprego primário (log1p) | -0,0064 (0,0628) | 0,9190 | -0,0025 (0,0275) | 0,9285 |
| HHI setorial | -1,6634 (0,5323) | 0,0018 | -0,2347 (0,1800) | 0,1925 |
| Proporção com superior fora KIBS | -0,0781 (0,2352) | 0,7398 | -0,1092 (0,2046) | 0,5936 |
| Observações / municípios | 920 / 100 | 920 / 100 | 920 / 100 | 920 / 100 |
| R² within | 0,3290 | 0,3290 | 0,2816 | 0,2816 |
| Controles anuais / efeitos municipais | Sim / Sim | Sim / Sim | Sim / Sim | Sim / Sim |

### Tabela 9. Diagnósticos dos modelos ampliados

| Teste | Empregos KIBS: estat. (valor-p) | Estabelecimentos KIBS: estat. (valor-p) |
| --- | --- | --- |
| F para efeitos fixos | 10,435 (p &lt; 0,001) | 20,654 (p &lt; 0,001) |
| LM de Breusch-Pagan | 1.013,488 (p &lt; 0,001) | 1.294,365 (p &lt; 0,001) |
| Hausman | 8,505 (p = 0,9019) | 173,287 (p &lt; 0,001) |
| Heterocedasticidade no pooled | 60,319 (p &lt; 0,001) | 17,733 (p = 0,2192) |
| Autocorrelação serial (BG) | 100,700 (p &lt; 0,001) | 70,141 (p &lt; 0,001) |
| Dependência transversal (CD) | 2,321 (p = 0,0203) | -1,084 (p = 0,2784) |

## Principais resultados

- Os vínculos formais KIBS passaram de 7.638 em 2012 para 11.902 em 2021; os estabelecimentos passaram de 2.114 para 4.332.
- Maceió e Arapiraca concentraram 76,13% dos vínculos KIBS em 2021.
- No modelo inicial de efeitos fixos com erros-padrão robustos, o emprego nos demais setores apresentou associação positiva e significativa; o emprego industrial não foi significativo a 5%.
- No modelo ampliado de empregos, o HHI apresentou associação negativa e significativa. A dependência transversal e a possível relação mecânica com a variável dependente exigem cautela na interpretação.
- Os resultados representam associações estatísticas, não efeitos causais.

## Estrutura do repositório

- `Scripts/`: extração SQL, tratamento de dados, estimação e diagnósticos em R.
- `Resultados/`: gráficos e tabelas exportadas.
- `docs/`: site interativo com resultados agregados.
- `Dados/`: diretório local de dados, não versionado.

## Reprodução da análise

Abra o projeto `.Rproj` no RStudio. Os scripts utilizam os pacotes `dplyr`, `tidyr`, `ggplot2`, `plm`, `lmtest` e `sandwich`. As consultas SQL disponíveis em `Scripts/` permitem obter as entradas da RAIS via BigQuery. Salve `base_2012_2021.csv`, `estabelecimentos_2012_2021.csv` e `escolaridade_2012_2021.csv` em `Dados/Rais/` e execute o script de análise completa na raiz do projeto. Consulte os custos estimados das consultas antes da execução.

## Verificação e limitações

O painel principal abrange 1.020 observações município-ano. A conferência do painel ampliado no RStudio confirmou 1.020 registros, 102 municípios e 100 observações com tamanho industrial indefinido. Após a exclusão dessas observações, a amostra dos modelos ampliados corresponde a 920 registros de 100 municípios, conforme o artigo. A conferência da dimensão amostral não equivale à reprodução independente de todos os coeficientes.

## Referência

Giovanini, A.; Araujo, N. S.; Almeida, H. J. F. (2026). Determinantes dos empregos e estabelecimentos no setor de serviços de negócios intensivos em conhecimento para os municípios brasileiros. *Revista de Economia Contemporânea*, 30, e263006. [DOI: 10.1590/19805527263006](https://doi.org/10.1590/19805527263006).

Fonte dos dados: RAIS/MTE via [Base dos Dados](https://basedosdados.org/dataset/3e7c4d58-96ba-448e-b053-d385a829ef00).
