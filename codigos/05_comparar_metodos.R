# Projeto: Comparação do desempenho no ENEM 2025
# Estados: Paraíba e Rio Grande do Norte
# Etapa: Comparação dos procedimentos
# Procedimento principal: Aproximação pelo TCL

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

# ------------------------------------------------
# 4. ESTATÍSTICAS AMOSTRAIS
# ------------------------------------------------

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

# ------------------------------------------------
# 5. PROCEDIMENTO PRINCIPAL: TCL
# ------------------------------------------------

# Estatística Z observada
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

# Decisão do teste
alpha <- 0.05

decisao_z <- ifelse(
  p_valor_z < alpha,
  "Rejeitar H0",
  "Nao rejeitar H0"
)

# ------------------------------------------------
# 6. PROCEDIMENTO ADICIONAL: WELCH
# ------------------------------------------------

# Estatística t observada
t_observado <- diferenca/erro_padrao

# Graus de liberdade aproximados
gl <- (var_pb/n_pb + var_rn/n_rn)^2 /
  (
    (var_pb/n_pb)^2/(n_pb - 1) +
      (var_rn/n_rn)^2/(n_rn - 1)
  )

# Valor crítico bilateral
t_critico <- qt(0.975, df = gl)

# P-valor bilateral
p_valor_welch <- 2 * pt(
  -abs(t_observado),
  df = gl
)

# Intervalo de confiança de 95%
ic_inferior_welch <- diferenca -
  t_critico * erro_padrao

ic_superior_welch <- diferenca +
  t_critico * erro_padrao

# Decisão do teste
decisao_welch <- ifelse(
  p_valor_welch < alpha,
  "Rejeitar H0",
  "Nao rejeitar H0"
)

# ------------------------------------------------
# 7. TABELA COMPARATIVA
# ------------------------------------------------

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

# ------------------------------------------------
# 8. APRESENTAÇÃO DOS RESULTADOS
# ------------------------------------------------

cat("Tamanho da amostra PB:", n_pb, "\n")
cat("Tamanho da amostra RN:", n_rn, "\n\n")

cat("Média amostral PB:", media_pb, "\n")
cat("Média amostral RN:", media_rn, "\n")
cat("Diferença entre as médias:", diferenca, "\n")
cat("Erro padrão:", erro_padrao, "\n")

cat("\nComparação entre os procedimentos:\n")
print(comparacao)

# ------------------------------------------------
# FIM DA ANÁLISE
# ------------------------------------------------