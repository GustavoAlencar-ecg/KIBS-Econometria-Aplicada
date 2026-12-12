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
