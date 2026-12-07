# Projeto: Comparação do desempenho no ENEM 2025
# Estados: Paraíba e Rio Grande do Norte
# Etapa: Comparação de médias

library(dplyr)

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

# Tamanhos das populações de referência
N_pb <- nrow(dados_pb)
N_rn <- nrow(dados_rn)

cat("População PB:", N_pb, "\n")
cat("População RN:", N_rn, "\n")

# ------------------------------------------------
# 3. SELEÇÃO DAS AMOSTRAS
# ------------------------------------------------

n_amostra <- 1400

set.seed(2026)

amostra_pb <- sample(
  dados_pb$NOTA_GERAL,
  n_amostra,
  replace = FALSE
)

amostra_rn <- sample(
  dados_rn$NOTA_GERAL,
  n_amostra,
  replace = FALSE
)

# Tamanhos amostrais
n_pb <- length(amostra_pb)
n_rn <- length(amostra_rn)

# Frações amostrais
cat("Fração amostral PB:", n_pb/N_pb, "\n")
cat("Fração amostral RN:", n_rn/N_rn, "\n")

# ------------------------------------------------
# 4. ESTATÍSTICAS AMOSTRAIS
# ------------------------------------------------

media_pb <- mean(amostra_pb)
media_rn <- mean(amostra_rn)

var_pb <- var(amostra_pb)
var_rn <- var(amostra_rn)

# Diferença entre as médias
diferenca <- media_pb - media_rn

# ------------------------------------------------
# 5. TESTE T DE WELCH
# ------------------------------------------------

# Erro padrão estimado
erro_padrao <- sqrt(
  var_pb/n_pb + var_rn/n_rn
)

# Estatística observada
t_observado <- diferenca/erro_padrao

# Graus de liberdade aproximados
gl <- (var_pb/n_pb + var_rn/n_rn)^2 /
  (
    (var_pb/n_pb)^2/(n_pb - 1) +
      (var_rn/n_rn)^2/(n_rn - 1)
  )

# Valor crítico bilateral
valor_critico <- qt(0.975, df = gl)

# P-valor bilateral
p_valor_welch <- 2 * pt(
  -abs(t_observado),
  df = gl
)

# Intervalo de confiança de 95%
limite_inferior <- diferenca -
  valor_critico * erro_padrao

limite_superior <- diferenca +
  valor_critico * erro_padrao

# ------------------------------------------------
# 6. RESULTADOS
# ------------------------------------------------

cat("\nTamanho da amostra PB:", n_pb, "\n")
cat("Tamanho da amostra RN:", n_rn, "\n")

cat("\nMédia amostral PB:", media_pb, "\n")
cat("Média amostral RN:", media_rn, "\n")
cat("Diferença entre as médias:", diferenca, "\n")

cat("\nErro padrão:", erro_padrao, "\n")
cat("Estatística t:", t_observado, "\n")
cat("Graus de liberdade:", gl, "\n")
cat("Valor crítico:", valor_critico, "\n")
cat("P-valor:", p_valor_welch, "\n")

cat(
  "IC de 95%:",
  limite_inferior, "a", limite_superior, "\n"
)

# ------------------------------------------------
# 7. CONFERÊNCIA COM t.test()
# ------------------------------------------------

teste_welch <- t.test(
  amostra_pb,
  amostra_rn,
  alternative = "two.sided",
  var.equal = FALSE,
  conf.level = 0.95
)

cat("\nConferência pela função t.test():\n")
print(teste_welch)
