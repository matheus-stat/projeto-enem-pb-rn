
library(dplyr)

# Carregamento da base de nome "RESULTADOS_PB_RN_2025" extraída pelo Duckdb
if (!exists("RESULTADOS_PB_RN_2025")) {
  RESULTADOS_PB_RN_2025 <- read.csv(
    file.choose(),
    sep = ";",
    stringsAsFactors = FALSE
  )
}

# Checagem inicial

# Conferindo dimensões
dim(RESULTADOS_PB_RN_2025)

# Conferindo nomes das variáveis
names(RESULTADOS_PB_RN_2025)

# Conferindo quantidade por estado
table(RESULTADOS_PB_RN_2025$SG_UF_PROVA)


# Participantes elegíveis
dados_limpos <- RESULTADOS_PB_RN_2025 %>%
  filter(
    TP_PRESENCA_CH == 1,
    TP_PRESENCA_CN == 1,
    TP_PRESENCA_LC == 1,
    TP_PRESENCA_MT == 1,
    !is.na(NU_NOTA_CN),
    !is.na(NU_NOTA_CH),
    !is.na(NU_NOTA_LC),
    !is.na(NU_NOTA_MT),
    !is.na(NU_NOTA_REDACAO)
  )


# Cálculo da nota geral
dados_limpos <- dados_limpos %>%
  mutate(
    NOTA_GERAL = (
      NU_NOTA_CN +
        NU_NOTA_CH +
        NU_NOTA_LC +
        NU_NOTA_MT +
        NU_NOTA_REDACAO
    ) / 5
  )


# Conferindo quantidade de participantes
nrow(dados_limpos)

# Quantidade por estado
table(dados_limpos$SG_UF_PROVA)

# Salvando a base limpa em um novo arquivo
write.csv(
  dados_limpos,
  "RESULTADOS_PB_RN_2025_LIMPO.csv",
  row.names = FALSE
)
