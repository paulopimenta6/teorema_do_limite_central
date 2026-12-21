# Execute na raiz do projeto com Rscript --vanilla tests/verificar.R
options(warn = 2)

# No GitHub, \operatorname impede a renderização e \; vira pontuação visível.
for (arquivo in c("teorema_do_limite_central.qmd", "teorema_do_limite_central.md")) {
  linhas <- readLines(arquivo, encoding = "UTF-8")
  for (comando in c("\\operatorname", "\\;")) {
    if (any(grepl(comando, linhas, fixed = TRUE))) {
      stop(arquivo, " contém um comando incompatível com a exibição no GitHub: ", comando)
    }
  }
}

codigo <- tempfile(fileext = ".R")
invisible(knitr::purl(
  "teorema_do_limite_central.qmd", output = codigo,
  documentation = 0, quiet = TRUE
))
source(codigo, encoding = "UTF-8")
unlink(codigo)

# Todas as sequências têm a mesma probabilidade na urna do tutorial.
stopifnot(
  isTRUE(all.equal(mu, 2)),
  isTRUE(all.equal(sigma^2, 2/3)),
  length(medias_3) == 600,
  nrow(sequencias) == 27,
  isTRUE(all.equal(suporte, (3:9)/3)),
  isTRUE(all.equal(comparacao$exata, c(1, 3, 6, 7, 6, 3, 1)/27)),
  isTRUE(all.equal(sum(comparacao$simulada), 1))
)

# A semente reproduz as mesmas amostras. O EP mede a variação entre médias.
set.seed(123)
stopifnot(
  identical(simular_medias(3, 600), medias_3),
  identical(tamanhos, c(3, 10, 30, 100)),
  B == 10000, nrow(resultados) == length(tamanhos) * B,
  all(table(resultados$n) == B),
  all(resultados$media >= 1 & resultados$media <= 3),
  isTRUE(all.equal(resumo$ep_teorico, sqrt(2 / (3 * tamanhos)))),
  all(abs(resumo$media - 2) < 5 * resumo$ep_teorico / sqrt(B)),
  all(abs(resumo$ep_simulado / resumo$ep_teorico - 1) < 0.05),
  isTRUE(all.equal(resultados$z, (resultados$media - 2) * sqrt(1.5 * resultados$n)))
)

# Confira as áreas dos histogramas, inclusive quando a largura da classe muda.
camadas <- ggplot_build(grafico_medias)$data
for (i in seq_along(tamanhos)) {
  barras <- camadas[[i]]
  stopifnot(
    sum(barras$count) == B,
    all(abs((barras$xmax - barras$xmin) - 1 / tamanhos[i]) < 1e-10),
    abs(sum(barras$y * (barras$xmax - barras$xmin)) - 1) < 1e-10
  )
}

# Verificação independente. Dados k sorteios da ficha 3, as demais fichas
# são 1 ou 2 com chances iguais. A soma é 100 + 2*k + número de fichas 2.
k <- 0:100
p_intervalo <- pbinom(110 - 2*k, 100 - k, 1/2) -
  pbinom(89 - 2*k, 100 - k, 1/2)
referencia <- sum(dbinom(k, 100, 1/3) * p_intervalo)
stopifnot(
  abs(sum(prob_soma) - 1) < 1e-12,
  abs(p_exata - referencia) < 1e-12,
  abs(p_simulada - p_exata) < 5 * sqrt(p_exata * (1 - p_exata) / B),
  abs(p_corrigida - p_exata) < 0.001,
  abs(p_corrigida - p_exata) < abs(p_normal - p_exata)
)
cat("Verificações concluídas. Probabilidade exata para o intervalo com n = 100 =", p_exata, "\n")
