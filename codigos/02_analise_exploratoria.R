
library(dplyr)

# Antes de executar, selecione o arquivo "RESULTADOS_PB_RN_2025_LIMPO.csv"
# caso a base limpa ainda não esteja carregada no ambiente.
if (!exists("dados_limpos")) {
  dados_limpos <- read.csv(
    file.choose(),
    stringsAsFactors = FALSE
  )
}

# Garantindo a ordem dos estados: PB e RN
dados_limpos$SG_UF_PROVA <- factor(
  dados_limpos$SG_UF_PROVA,
  levels = c("PB", "RN")
)

# Estatísticas por estado
resumo <- dados_limpos %>%
  group_by(SG_UF_PROVA) %>%
  summarise(
    n = n(),
    media = mean(NOTA_GERAL),
    variancia = var(NOTA_GERAL),
    desvio_padrao = sd(NOTA_GERAL),
    minimo = min(NOTA_GERAL),
    primeiro_quartil = quantile(NOTA_GERAL, 0.25),
    mediana = median(NOTA_GERAL),
    terceiro_quartil = quantile(NOTA_GERAL, 0.75),
    maximo = max(NOTA_GERAL),
    .groups = "drop"
  )

# Boxplot comparativo das notas gerais
boxplot(
  NOTA_GERAL ~ SG_UF_PROVA,
  data = dados_limpos,
  names = c("Paraíba", "Rio Grande do Norte"),
  main = "Comparação das notas gerais",
  xlab = "Estado de aplicação",
  ylab = "Nota geral",
  col = c("lightblue", "lightgreen")
)

# Quantidade de notas gerais iguais a zero por estado
zeros_por_estado <- dados_limpos %>%
  group_by(SG_UF_PROVA) %>%
  summarise(
    notas_gerais_zero = sum(NOTA_GERAL == 0),
    total = n(),
    .groups = "drop"
  )

# Exibindo os resultados
print(resumo, width=Inf)
print(zeros_por_estado)

