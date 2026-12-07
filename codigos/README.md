# Scripts em R

Esta pasta contém os códigos desenvolvidos para a análise estatística do projeto. Por didática dividi em 5 etapas, mas o 6 já cobre toda a análise

## Organização dos scripts

- **01_limpeza.R:** seleção das variáveis, aplicação dos critérios de elegibilidade e cálculo da nota geral.
- **02_analise_exploratoria.R:** estatísticas descritivas e boxplot comparativo.
- **03_normalidade.R:** testes de Shapiro-Wilk, histogramas e gráficos Q-Q.
- **04_comparacao_medias.R:** comparação das variâncias e teste t de Welch.
- **05_comparar_metodos.R:** comparação entre o teste t de Welch e a aproximação baseada no Tcl.
- **06_analise_completa.R:** etapas de análise dos scripts 02 a 05 em um único arquivo, permitindo executar a análise completa em sequência.

## Reprodução

Os scripts utilizam a base `RESULTADOS_PB_RN_2025_LIMPO.csv`, que está na pasta `dados` do repositório e devem ser importados quando o código pedir

Os scripts podem ser executados individualmente ou por meio do script 06, que tem todas as etapas da análise.
