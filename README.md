# Comparação do desempenho no ENEM 2025

**Um estudo com participantes da Paraíba e do Rio Grande do Norte**

Projeto desenvolvido para a disciplina de Inferência Estatística II, do curso de Estatística da UFPB.

Este é um guia pra reprodução total, mas pode iniciar na etapa 3 usando o arquivo de resultados limpo

## 1. Objetivo

O objetivo deste trabalho é comparar o desempenho dos participantes que realizaram o ENEM 2025 nos estados da Paraíba e do Rio Grande do Norte, utilizando como variável de interesse a média das notas das cinco áreas:

- Ciências da Natureza;
- Ciências Humanas;
- Linguagens e Códigos;
- Matemática;
- Redação.

O estudo envolve análise exploratória, avaliação de suposições estatísticas e comparação de médias por meio do teste t de Welch e de uma aproximação baseada no  TCL.

## 2. Fonte dos dados

Foram utilizados os microdados do ENEM 2025, disponibilizados pelo INEP.

Os microdados originais podem ser obtidos no portal:

[Microdados do ENEM — INEP](https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/enem)

Devido ao grande volume da base original, foi utilizado Python com DuckDB para realizar a filtragem inicial dos participantes que realizaram a prova na Paraíba e no Rio Grande do Norte.

Depois, os dados foram preparados e analisados no R.

## 3. Critérios de seleção

Foram considerados participantes que:

- Realizaram a prova na Paraíba ou no Rio Grande do Norte;
- Estiveram presentes nas quatro provas objetivas;
- Possuíam as cinco notas disponíveis, incluindo a redação.

A variável `NOTA_GERAL` foi construída pela média das cinco notas.

Após a aplicação dos critérios de seleção, a base ficou com:

| Estado | Participantes elegíveis |
|---|---:|
| Paraíba (PB) | 100.883 |
| Rio Grande do Norte (RN) | 81.832 |
| **Total** | **182.715** |

## 4. Tecnologias utilizadas

**Python**
- DuckDB

**R**
- dplyr;
- car (testes de Levene e Brown-Forsythe).

**Outras ferramentas**
- Git e GitHub;
- LaTeX (Overleaf).

## 5. Como reproduzir a análise

### Etapa 1 — Preparação e extração dos dados

Baixe os microdados do ENEM 2025 diretamente no portal do INEP.

Coloque o arquivo original `RESULTADOS_2025.csv` na pasta de trabalho utilizada para a extração.

Instale o DuckDB no ambiente Python e extraia desse csv os arquivos referentes às notas da Paraíba e do Rio Grande do Norte. 

Aqui esse arquivo já se encontra pronto na pasta dados com nome:

`RESULTADOS_PB_RN_2025.csv`

### Etapa 2 — Limpeza dos dados

No RStudio, abra o projeto e execute:

```r
source("codigos/01_limpeza.R")
```
Precisa estar carregado o arquivo de RESULTADOS citado anteriormente

Essa etapa realiza a seleção dos participantes elegíveis, aplica os critérios de presença e disponibilidade das cinco notas e calcula a variável `NOTA_GERAL`.

Ao final, será gerado o arquivo:

`RESULTADOS_PB_RN_2025_LIMPO.csv`

Esse arquivo deve ser mantido na pasta `dados` do projeto para utilização nas próximas etapas.

### Etapa 3 — Análises estatísticas

Com a base limpa disponível, os demais scripts podem ser executados na seguinte ordem:

```r
source("codigos/02_analise_exploratoria.R")
source("codigos/03_normalidade.R")
source("codigos/04_comparacao_medias.R")
source("codigos/05_comparar_metodos.R")
```

Esses scripts realizam, respectivamente:

- **02 — Análise exploratória:** estatísticas descritivas e boxplot comparativo;
- **03 — Normalidade:** teste de Shapiro-Wilk, histogramas, gráficos Q-Q e testes de homogeneidade das variâncias;
- **04 — Comparação de médias:** aplicação do teste t de Welch;
- **05 — Comparação dos métodos:** comparação entre a aproximação pelo TCL e o teste t de Welch.

Os procedimentos inferenciais utilizam amostras de 1.400 participantes por estado, com sorteio aleatório sem reposição  e semente 2026.

### Etapa 4 — Análise completa

O script 06_analise_completa.R reúne as etapas de análise exploratória, avaliação das suposições e comparação das médias em uma única execução.

Para executá-lo:

source("codigos/06_analise_completa.R")

Quando solicitado, selecione o arquivo RESULTADOS_PB_RN_2025_LIMPO.csv.

### Observações

Os microdados originais do ENEM não estão incluídos no repositório devido ao tamanho.

As bases intermediárias e processadas devem ser geradas seguindo as etapas descritas neste README.

Os scripts utilizam seleção interativa de arquivos (file.choose()) quando a base limpa ainda não está carregada no ambiente do R.
