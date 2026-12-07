# ==================================================
# PROJETO: COMPARAÇÃO DO DESEMPENHO NO ENEM 2025
# Estados: Paraíba e Rio Grande do Norte
# Etapa: Análise completa
# ==================================================

library(dplyr)
library(car)

# --------------------------------------------------
# 1. CARREGAMENTO DOS DADOS
# --------------------------------------------------

# A base limpa deve ser selecionada quando solicitada,
# caso ainda não esteja carregada como dados_limpos.

if (!exists("dados_limpos")) {
  dados_limpos <- read.csv(
    file.choose(),
    stringsAsFactors = FALSE
  )
}

# Conferência da base
cat("Dimensões da base:", dim(dados_limpos), "\n")

cat("\nQuantidade de participantes por estado:\n")
print(table(dados_limpos$SG_UF_PROVA))


# --------------------------------------------------
# 2. ANÁLISE EXPLORATÓRIA
# Utilizando a base completa
# --------------------------------------------------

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
    maximo = max(NOTA_GERAL)
  )

cat("\nEstatísticas descritivas:\n")
print(resumo)

# Boxplot comparativo
boxplot(
  NOTA_GERAL ~ SG_UF_PROVA,
  data = dados_limpos,
  names = c("Paraíba", "Rio Grande do Norte"),
  main = "Comparação das notas gerais",
  xlab = "Estado de aplicação",
  ylab = "Nota geral",
  col = c("lightblue", "lightgreen")
)

# Quantidade de notas gerais iguais a zero
zeros_por_estado <- dados_limpos %>%
  group_by(SG_UF_PROVA) %>%
  summarise(
    notas_gerais_zero = sum(NOTA_GERAL == 0),
    total = n()
  )

cat("\nQuantidade de notas gerais iguais a zero:\n")
print(zeros_por_estado)


# --------------------------------------------------
# 3. SEPARAÇÃO DOS GRUPOS E AMOSTRAGEM
# --------------------------------------------------

dados_pb <- dados_limpos %>%
  filter(SG_UF_PROVA == "PB")

dados_rn <- dados_limpos %>%
  filter(SG_UF_PROVA == "RN")

# Notas de todos os participantes elegíveis
notas_pb <- dados_pb$NOTA_GERAL
notas_rn <- dados_rn$NOTA_GERAL

# Tamanhos das populações de referência
N_pb <- length(notas_pb)
N_rn <- length(notas_rn)

cat("\nPopulação PB:", N_pb, "\n")
cat("População RN:", N_rn, "\n")

# Tamanho amostral definido no planejamento
n_amostra <- 1400

# Fixação da semente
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

# Tamanhos amostrais
n_pb <- length(amostra_pb)
n_rn <- length(amostra_rn)

cat("\nTamanho da amostra PB:", n_pb, "\n")
cat("Tamanho da amostra RN:", n_rn, "\n")

cat("Fração amostral PB:", n_pb/N_pb, "\n")
cat("Fração amostral RN:", n_rn/N_rn, "\n")


# --------------------------------------------------
# 4. AVALIAÇÃO DA NORMALIDADE
# Shapiro-Wilk com amostras de 1400
# --------------------------------------------------

shapiro_pb <- shapiro.test(amostra_pb)
shapiro_rn <- shapiro.test(amostra_rn)

cat("\nTeste de Shapiro-Wilk - Paraíba:\n")
print(shapiro_pb)

cat("\nTeste de Shapiro-Wilk - Rio Grande do Norte:\n")
print(shapiro_rn)


# --------------------------------------------------
# 5. HISTOGRAMAS COM CURVAS NORMAIS
# Utilizando a base completa
# --------------------------------------------------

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


# --------------------------------------------------
# 6. GRÁFICOS Q-Q
# Utilizando a base completa
# --------------------------------------------------

par(mfrow = c(1, 2))

# Paraíba
qqnorm(
  notas_pb,
  main = "Q-Q Plot - Paraíba",
  xlab = "Quantis teóricos",
  ylab = "Quantis amostrais",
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
  ylab = "Quantis amostrais",
  col = "lightgreen",
  pch = 19,
  cex = 0.2
)

qqline(notas_rn, col = "red", lwd = 2)

par(mfrow = c(1, 1))


# --------------------------------------------------
# 7. HOMOGENEIDADE DAS VARIÂNCIAS
# Utilizando as amostras de 1400
# --------------------------------------------------

dados_amostra <- data.frame(
  NOTA_GERAL = c(amostra_pb, amostra_rn),
  SG_UF_PROVA = factor(c(
    rep("PB", n_pb),
    rep("RN", n_rn)
  ), levels = c("PB", "RN"))
)

# Teste F clássico
teste_f <- var.test(
  amostra_pb,
  amostra_rn
)

cat("\nTeste F de comparação das variâncias:\n")
print(teste_f)

# Teste de Levene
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


# --------------------------------------------------
# 8. ESTATÍSTICAS AMOSTRAIS
# --------------------------------------------------

media_pb <- mean(amostra_pb)
media_rn <- mean(amostra_rn)

var_pb <- var(amostra_pb)
var_rn <- var(amostra_rn)

# Diferença entre as médias
diferenca <- media_pb - media_rn

# Erro padrão estimado
erro_padrao <- sqrt(
  var_pb/n_pb + var_rn/n_rn
)

cat("\nMédia amostral PB:", media_pb, "\n")
cat("Média amostral RN:", media_rn, "\n")
cat("Diferença entre as médias:", diferenca, "\n")
cat("Erro padrão:", erro_padrao, "\n")


# --------------------------------------------------
# 9. PROCEDIMENTO PRINCIPAL: TCL
# --------------------------------------------------

# Estatística Z
z_observado <- diferenca/erro_padrao

# Valor crítico bilateral
z_critico <- qnorm(0.975)

# P-valor bilateral
p_valor_z <- 2 * pnorm(
  -abs(z_observado)
)

# Intervalo de confiança de 95%
ic_inferior_z <- diferenca -
  z_critico * erro_padrao

ic_superior_z <- diferenca +
  z_critico * erro_padrao

# Decisão
alpha <- 0.05

decisao_z <- ifelse(
  p_valor_z < alpha,
  "Rejeitar H0",
  "Nao rejeitar H0"
)

cat("\nRESULTADOS DA APROXIMACAO PELO TCL:\n")
cat("Estatística Z:", z_observado, "\n")
cat("Valor crítico:", z_critico, "\n")
cat("P-valor:", p_valor_z, "\n")

cat(
  "IC de 95%:",
  ic_inferior_z, "a", ic_superior_z, "\n"
)

cat("Decisão:", decisao_z, "\n")


# --------------------------------------------------
# 10. PROCEDIMENTO ADICIONAL: WELCH
# --------------------------------------------------

# Estatística t
t_observado <- diferenca/erro_padrao

# Graus de liberdade aproximados
gl <- (var_pb/n_pb + var_rn/n_rn)^2 /
  (
    (var_pb/n_pb)^2/(n_pb - 1) +
      (var_rn/n_rn)^2/(n_rn - 1)
  )

# Valor crítico
t_critico <- qt(0.975, df = gl)

# P-valor
p_valor_welch <- 2 * pt(
  -abs(t_observado),
  df = gl
)

# Intervalo de confiança
ic_inferior_welch <- diferenca -
  t_critico * erro_padrao

ic_superior_welch <- diferenca +
  t_critico * erro_padrao

# Decisão
decisao_welch <- ifelse(
  p_valor_welch < alpha,
  "Rejeitar H0",
  "Nao rejeitar H0"
)

cat("\nRESULTADOS DO TESTE DE WELCH:\n")
cat("Estatística t:", t_observado, "\n")
cat("Graus de liberdade:", gl, "\n")
cat("Valor crítico:", t_critico, "\n")
cat("P-valor:", p_valor_welch, "\n")

cat(
  "IC de 95%:",
  ic_inferior_welch, "a", ic_superior_welch, "\n"
)

cat("Decisão:", decisao_welch, "\n")


# --------------------------------------------------
# 11. CONFERÊNCIA COM t.test()
# --------------------------------------------------

teste_welch <- t.test(
  amostra_pb,
  amostra_rn,
  alternative = "two.sided",
  var.equal = FALSE,
  conf.level = 0.95
)

cat("\nCONFERÊNCIA PELA FUNÇÃO t.test():\n")
print(teste_welch)


# --------------------------------------------------
# 12. TABELA COMPARATIVA DOS PROCEDIMENTOS
# --------------------------------------------------

comparacao <- data.frame(
  Procedimento = c(
    "Aproximacao pelo TCL",
    "t de Welch"
  ),
  Estatistica = c(
    z_observado,
    t_observado
  ),
  Valor_critico = c(
    z_critico,
    t_critico
  ),
  P_valor = c(
    p_valor_z,
    p_valor_welch
  ),
  Decisao = c(
    decisao_z,
    decisao_welch
  ),
  IC_inferior = c(
    ic_inferior_z,
    ic_inferior_welch
  ),
  IC_superior = c(
    ic_superior_z,
    ic_superior_welch
  )
)

cat("\nCOMPARAÇÃO ENTRE OS PROCEDIMENTOS:\n")
print(comparacao)
