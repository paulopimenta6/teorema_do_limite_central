# Teorema do Limite Central no R

Por que a média de três sorteios pode ser 2 com probabilidade de 7/27, se cada ficha da urna tem probabilidade de 1/3? Este tutorial de **Paulo Pimenta** começa com uma contagem de 27 sequências e chega à aproximação normal por meio de simulações em R.

**[Ler o tutorial em Markdown](teorema_do_limite_central.md)** · [Baixar o HTML](https://github.com/paulopimenta6/teorema_do_limite_central/raw/refs/heads/main/teorema_do_limite_central.html) · [Ler o código Quarto](teorema_do_limite_central.qmd)

Leia a versão em Markdown diretamente no GitHub. Para usá-la no computador, mantenha a pasta `figures/` ao lado do arquivo `.md`. Para ler offline em um único arquivo, salve o HTML e abra-o em um navegador atualizado. Nenhuma das versões exige a instalação do R para leitura.

## O experimento

Sorteamos fichas de valores 1, 2 e 3 com reposição e probabilidades iguais. Primeiro, comparamos 600 médias de três sorteios com as probabilidades exatas. Depois, simulamos 10.000 amostras para cada tamanho **n = 3, 10, 30 e 100**.

![Quatro histogramas das médias simuladas com curvas normais sobrepostas. As médias se concentram em torno de 2 à medida que n aumenta.](figures/medias.png)

As barras representam a simulação. A curva laranja usa a média populacional 2 e o erro-padrão $\sqrt{2/(3n)}$. No HTML, alterne entre **Médias** e **Médias padronizadas** para comparar a concentração das médias com a convergência em distribuição descrita pelo teorema.

O exemplo final estima a probabilidade de a média de 100 sorteios ficar entre 1,9 e 2,1. Ele compara a simulação com a aproximação normal, a correção de continuidade e o cálculo exato.

## Reproduzir no computador

Instale o [R](https://cran.r-project.org/) e o [Quarto](https://quarto.org/docs/get-started/). No console do R, instale as dependências uma vez.

```r
install.packages(c("ggplot2", "knitr", "rmarkdown"), repos = "https://cloud.r-project.org")
```

No terminal, clone o repositório e execute os comandos na raiz do projeto.

```bash
git clone https://github.com/paulopimenta6/teorema_do_limite_central.git
cd teorema_do_limite_central
Rscript --vanilla tests/verificar.R
quarto render teorema_do_limite_central.qmd --to all
```

O comando `--to all` gera o HTML, o Markdown e as figuras. Para atualizar só o Markdown, use `quarto render teorema_do_limite_central.qmd --to gfm`. Também é possível abrir o arquivo `.qmd` no RStudio ou no Positron e usar **Render**.

Edite o [documento Quarto](teorema_do_limite_central.qmd) para mudar o texto ou os cálculos das duas versões. O [arquivo CSS](estilo.css) controla a apresentação do HTML.

## Verificações

O [teste em R](tests/verificar.R) executa o código extraído do tutorial, confere as 27 sequências, a reprodutibilidade com `set.seed(123)`, os erros-padrão e as áreas dos histogramas. Para o exemplo de 100 sorteios, ele verifica a probabilidade exata por um segundo cálculo, usando distribuições binomiais.

Ferramenta | Versão testada
--- | ---
R | 4.6.2
Quarto | 1.11.9
ggplot2 | 4.0.3
knitr | 1.51
rmarkdown | 2.31
