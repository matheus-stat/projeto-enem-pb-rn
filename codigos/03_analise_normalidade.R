library(dplyr)

# Projeto: Comparação do desempenho no ENEM 2025
# Estados: Paraíba e Rio Grande do Norte
# Etapa: Avaliação das suposições

# ------------------------------------------------
# 1. CARREGAMENTO DOS DADOS
# ------------------------------------------------

if (!exists("dados_limpos")) {
  dados_limpos <- read.csv(
    file.choose(),
    stringsAsFactors = FALSE
  )
}

# ------------------------------------------------
# 2. SEPARAÇÃO DOS GRUPOS
# ------------------------------------------------

dados_pb <- dados_limpos %>%
  filter(SG_UF_PROVA == "PB")

dados_rn <- dados_limpos %>%
  filter(SG_UF_PROVA == "RN")

# Notas de todos os participantes elegíveis
notas_pb <- dados_pb$NOTA_GERAL
notas_rn <- dados_rn$NOTA_GERAL

# ------------------------------------------------
# 3. SELEÇÃO DAS AMOSTRAS
# ------------------------------------------------

# Tamanho amostral adotado: 1400 participantes
n_amostra <- 1400

# Fixação da semente para reprodutibilidade
set.seed(2026)

# Sorteio aleatório sem reposição
amostra_pb <- sample(
  notas_pb,
  n_amostra,
  replace = FALSE
)

amostra_rn <- sample(
  notas_rn,
  n_amostra,
  replace = FALSE
)

# Conferência dos tamanhos
cat("Tamanho da amostra PB:", length(amostra_pb), "\n")
cat("Tamanho da amostra RN:", length(amostra_rn), "\n")

# ------------------------------------------------
# 4. TESTES DE NORMALIDADE
# Utilizando as amostras de 1400 participantes
# ------------------------------------------------

shapiro_pb <- shapiro.test(amostra_pb)
shapiro_rn <- shapiro.test(amostra_rn)

cat("\nTeste de Shapiro-Wilk - Paraíba:\n")
print(shapiro_pb)

cat("\nTeste de Shapiro-Wilk - Rio Grande do Norte:\n")
print(shapiro_rn)

# ------------------------------------------------
# 5. HISTOGRAMAS COM CURVAS NORMAIS
# Utilizando todos os participantes elegíveis
# ------------------------------------------------

par(mfrow = c(1, 2))

# Paraíba
hist(
  notas_pb,
  probability = TRUE,
  breaks = 20,
  main = "Paraíba",
  xlab = "Nota geral",
  ylab = "Densidade",
  col = "lightblue",
  border = "white"
)

curve(
  dnorm(
    x,
    mean = mean(notas_pb),
    sd = sd(notas_pb)
  ),
  add = TRUE,
  col = "red",
  lwd = 2
)

# Rio Grande do Norte
hist(
  notas_rn,
  probability = TRUE,
  breaks = 20,
  main = "Rio Grande do Norte",
  xlab = "Nota geral",
  ylab = "Densidade",
  col = "lightgreen",
  border = "white"
)

curve(
  dnorm(
    x,
    mean = mean(notas_rn),
    sd = sd(notas_rn)
  ),
  add = TRUE,
  col = "red",
  lwd = 2
)

par(mfrow = c(1, 1))

# ------------------------------------------------
# 6. GRÁFICOS Q-Q
# Utilizando todos os participantes elegíveis
# ------------------------------------------------

par(mfrow = c(1, 2))

# Paraíba
qqnorm(
  notas_pb,
  main = "Q-Q Plot - Paraíba",
  xlab = "Quantis teóricos",
  ylab = "Quantis observados",
  col = "lightblue",
  pch = 19,
  cex = 0.2
)

qqline(notas_pb, col = "red", lwd = 2)

# Rio Grande do Norte
qqnorm(
  notas_rn,
  main = "Q-Q Plot - Rio Grande do Norte",
  xlab = "Quantis teóricos",
  ylab = "Quantis observados",
  col = "lightgreen",
  pch = 19,
  cex = 0.2
)

qqline(notas_rn, col = "red", lwd = 2)

par(mfrow = c(1, 1))

# ------------------------------------------------
# 7. HOMOGENEIDADE DAS VARIÂNCIAS
# Utilizando as amostras de 1400 participantes
# ------------------------------------------------

# Organização das amostras em um data frame
dados_amostra <- data.frame(
  NOTA_GERAL = c(amostra_pb, amostra_rn),
  SG_UF_PROVA = factor(c(
    rep("PB", length(amostra_pb)),
    rep("RN", length(amostra_rn))
  ), levels = c("PB", "RN"))
)

# Teste F clássico
teste_f <- var.test(amostra_pb, amostra_rn)

cat("\nTeste F de comparação das variâncias:\n")
print(teste_f)

# Teste de Levene
# Instalar car caso ainda não esteja instalado:
# install.packages("car")

library(car)

teste_levene <- leveneTest(
  NOTA_GERAL ~ SG_UF_PROVA,
  data = dados_amostra,
  center = mean
)

cat("\nTeste de Levene:\n")
print(teste_levene)

# Teste de Brown-Forsythe
teste_brown_forsythe <- leveneTest(
  NOTA_GERAL ~ SG_UF_PROVA,
  data = dados_amostra,
  center = median
)

cat("\nTeste de Brown-Forsythe:\n")
print(teste_brown_forsythe)
