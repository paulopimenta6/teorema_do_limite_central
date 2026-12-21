# Teorema do Limite Central no R
Paulo Pimenta

- [Das fichas às médias](#das-fichas-às-médias)
- [O que diz o teorema?](#o-que-diz-o-teorema)
- [A primeira simulação](#a-primeira-simulação)
- [De 3 a 100 sorteios](#de-3-a-100-sorteios)
- [Uma aplicação da aproximação](#uma-aplicação-da-aproximação)
- [O que levar do experimento](#o-que-levar-do-experimento)

Imagine uma urna com três fichas numeradas **1**, **2** e **3**. Sorteie uma ficha, anote o número e devolva a ficha à urna. Repita até ter três números e calcule a média.

**Por que a média 2 é sete vezes mais provável que a média 1, se todas as fichas têm a mesma chance de sair?**

Vamos resolver essa pergunta por contagem, reproduzir o experimento no R e descobrir o que muda quando passamos de 3 para 100 sorteios por amostra.

## Das fichas às médias

Com reposição e sorteios independentes, cada observação $X$ segue a mesma distribuição uniforme discreta.

$$
P(X=1)=P(X=2)=P(X=3)=\frac{1}{3}.
$$

Uma amostra de tamanho $n=3$ pode produzir os seguintes resultados.

| Sorteios | Soma |       Média amostral |
|:---------|-----:|---------------------:|
| 1, 1, 1  |    3 |                  $1$ |
| 1, 1, 2  |    4 | $4/3 \approx 1{,}33$ |
| 1, 2, 3  |    6 |                  $2$ |
| 2, 2, 2  |    6 |                  $2$ |
| 3, 3, 2  |    8 | $8/3 \approx 2{,}67$ |

Há $3^3=27$ sequências igualmente prováveis. Só a sequência $(1,1,1)$ produz média 1. Para obter média 2, precisamos que a soma seja 6. Isso ocorre com $(2,2,2)$ e com as seis permutações de $(1,2,3)$. Portanto,

$$
P(\bar X=1)=\frac{1}{27}
\qquad\text{e}\qquad
P(\bar X=2)=\frac{7}{27}.
$$

A **distribuição da população** descreve o valor de uma ficha. A **distribuição amostral da média** descreve os valores possíveis de $\bar X$ e suas probabilidades quando repetimos o experimento com o mesmo $n$. Aqui temos três valores individuais e sete médias possíveis, de 1 a 3 em passos de $1/3$.

## O que diz o teorema?

Considere observações $X_1,\ldots,X_n$ independentes e identicamente distribuídas, com média $\mu$ e variância finita e positiva $\sigma^2$. A média amostral é

$$
\bar X_n=\frac{1}{n}\sum_{i=1}^n X_i.
$$

### Centro e dispersão

Pela linearidade da esperança e pela independência dos sorteios, as seguintes igualdades valem para **qualquer** $n$.

$$
E(\bar X_n)=\mu,
\qquad
\operatorname{Var}(\bar X_n)=\frac{\sigma^2}{n}.
$$

O desvio-padrão de $\bar X_n$ é o **erro-padrão da média**. Ele é a raiz quadrada da variância acima.

$$
\operatorname{EP}(\bar X_n)=\frac{\sigma}{\sqrt n}.
$$

Na urna, $\mu=(1+2+3)/3=2$. Para calcular a variância populacional, ponderamos cada desvio quadrático pela probabilidade da ficha correspondente.

$$
\sigma^2=\frac{(1-2)^2+(2-2)^2+(3-2)^2}{3}=\frac{2}{3}.
$$

Logo, o erro-padrão vale $\sqrt{2/(3n)}$. Quadruplicar o tamanho da amostra, por exemplo de 4 para 16, reduz o erro-padrão pela metade. Essa concentração decorre da fórmula da variância. Ainda falta entender a **forma** da distribuição.

### Forma da distribuição

O **Teorema do Limite Central (TLC)**, na versão clássica apresentada aqui, diz que a média padronizada converge em distribuição para a normal padrão quando $n$ cresce.

$$
Z_n = \frac{\bar X_n-\mu}{\sigma/\sqrt n}
\xrightarrow{d} \mathcal{N}(0,1).
$$

Padronizar significa medir a distância da média amostral até $\mu$ em unidades de erro-padrão. Assim, $Z_n=1$ indica uma média um erro-padrão acima de $\mu$.

A seta indica que, para cada limite fixo $z$, a probabilidade $P(Z_n\leq z)$ tende à probabilidade correspondente na normal padrão. Na escala original, para $n$ suficientemente grande, usamos a aproximação

$$
\bar X_n \;\overset{\text{aprox.}}{\sim}\;
\mathcal{N}\left(\mu,\frac{\sigma^2}{n}\right),
$$

em que o segundo parâmetro é a variância. As fichas continuam tendo apenas três valores possíveis. Mesmo a média ainda é discreta para cada $n$ finito neste exemplo.

## A primeira simulação

Vamos usar o R para repetir o experimento da urna. Para executar os blocos, instale os pacotes uma vez com `install.packages(c("ggplot2", "knitr"))`. As instruções para gerar o documento completo estão no README do projeto.

### População e amostragem

``` r
library(ggplot2)

valores <- 1:3
probabilidades <- c(1/3, 1/3, 1/3)
mu <- sum(valores * probabilidades)
sigma <- sqrt(sum((valores - mu)^2 * probabilidades))
```

Aqui conhecemos toda a população. A função `sd(valores)` usaria o divisor amostral $3-1$ e daria 1. Para esta urna, o desvio-padrão populacional é $\sqrt{2/3}$.

Há duas quantidades que podemos variar.

- **$n$** é o número de sorteios em cada amostra. Ele determina quantos valores entram em cada média.
- **$B$** é o número de amostras simuladas. Ele determina quantas médias vamos observar.

A função abaixo faz os $n \times B$ sorteios de uma só vez. O R preenche a matriz por colunas, de modo que cada coluna contém uma amostra. A função `colMeans()` devolve as $B$ médias.

``` r
simular_medias <- function(n, B) {
  sorteios <- sample(valores, size = n * B, replace = TRUE,
                     prob = probabilidades)
  amostras <- matrix(sorteios, nrow = n, ncol = B)
  colMeans(amostras)
}

set.seed(123)
medias_3 <- simular_medias(n = 3, B = 600)
head(medias_3)
```

    [1] 2.000000 1.333333 2.333333 2.333333 2.000000 1.666667

A semente permite reproduzir a sequência de sorteios. O argumento `replace = TRUE` devolve a ficha à urna. Sem reposição, três sorteios esgotariam a urna e a média seria sempre 2.

### Simulação e contagem exata

Com três sorteios ainda podemos listar todas as sequências. Usamos `rowMeans()` porque cada **linha** de `expand.grid()` representa uma sequência. Para cada média possível, calculamos a proporção de ocorrências nas duas listas.

``` r
sequencias <- expand.grid(x1 = valores, x2 = valores, x3 = valores)
medias_exatas <- rowMeans(sequencias)
suporte <- sort(unique(medias_exatas))

comparacao <- data.frame(
  media = suporte,
  simulada = sapply(suporte, function(m) mean(medias_3 == m)),
  exata = sapply(suporte, function(m) mean(medias_exatas == m))
)
```

<details class="code-fold">
<summary>Ver a formatação dos gráficos</summary>

``` r
tema <- theme_minimal(base_size = 14) +
  theme(
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    strip.text = element_text(face = "bold", colour = "#16334B"),
    axis.title = element_text(colour = "#16334B"),
    panel.spacing = grid::unit(1.3, "lines"),
    plot.background = element_rect(fill = "white", colour = NA)
  )
azul <- "#087B80"
laranja <- "#C34C16"
porcentagem <- function(x) paste0(round(100 * x), "%")
decimal <- function(x) format(x, decimal.mark = ",", trim = TRUE)
```

</details>

``` r
ggplot(comparacao, aes(x = media)) +
  geom_col(aes(y = simulada), width = 0.23, fill = azul) +
  geom_point(aes(y = exata), size = 4, shape = 21,
             fill = laranja, colour = "white", stroke = 1) +
  scale_x_continuous(breaks = suporte, labels = decimal(round(suporte, 2))) +
  scale_y_continuous(labels = porcentagem) +
  labs(x = "Média de três sorteios", y = "Proporção") +
  tema
```

<div id="fig-contagem">

<img src="figures/fig-contagem-1.png" data-fig-alt="Sete barras com pontos. A média 2 é a mais frequente e as médias 1 e 3 são as mais raras." alt="Sete barras com pontos. A média 2 é a mais frequente e as médias 1 e 3 são as mais raras." />

Figura 1: As barras mostram as frequências relativas em 600 amostras. Os pontos mostram as probabilidades exatas.

</div>

A média 2 ocorreu **165 vezes** em 600 amostras. Isso corresponde a 27,5%, perto dos 25,9% previstos pela contagem. No gráfico, arredondamos as médias apenas ao escrever os rótulos do eixo horizontal.

Se aumentarmos $B$ mantendo $n=3$, as proporções tendem às probabilidades exatas. Continuaremos vendo os mesmos sete valores possíveis. Para estudar o TLC, precisamos variar $n$.

## De 3 a 100 sorteios

Agora vamos simular **10.000 amostras para cada tamanho**. Em cada linha guardamos o tamanho da amostra, a média obtida, o erro-padrão teórico e a média padronizada.

``` r
tamanhos <- c(3, 10, 30, 100)
B <- 10000

simular_grupo <- function(n) {
  medias <- simular_medias(n, B)
  ep <- sigma / sqrt(n)
  data.frame(n = n, media = medias, ep = ep, z = (medias - mu) / ep)
}

resultados <- do.call(rbind, lapply(tamanhos, simular_grupo))
```

### Quanto as médias variam?

O desvio-padrão das 10.000 médias de cada grupo estima o erro-padrão. Vamos compará-lo com o valor calculado a partir da população.

``` r
grupos <- split(resultados$media, factor(resultados$n, levels = tamanhos))
resumo <- data.frame(
  n = tamanhos,
  media = sapply(grupos, mean),
  ep_simulado = sapply(grupos, sd),
  ep_teorico = sigma / sqrt(tamanhos)
)

knitr::kable(
  resumo, digits = 4, row.names = FALSE,
  col.names = c("n", "Média das médias", "EP simulado", "EP teórico"),
  format.args = list(decimal.mark = ",")
)
```

|   n | Média das médias | EP simulado | EP teórico |
|----:|-----------------:|------------:|-----------:|
|   3 |           2,0037 |      0,4717 |     0,4714 |
|  10 |           1,9995 |      0,2568 |     0,2582 |
|  30 |           1,9992 |      0,1486 |     0,1491 |
| 100 |           2,0011 |      0,0811 |     0,0816 |

O centro permanece perto de 2. Ao passar de 3 para 100 sorteios, o erro-padrão teórico cai de 0,471 para 0,082. Uma média calculada com 100 fichas sorteadas com reposição varia bem menos entre repetições.

### Duas maneiras de ler o experimento

Compare os mesmos sorteios na escala original e na escala padronizada.

#### Médias

Cada histograma tem uma classe por média possível, de largura $1/n$. A área de cada barra representa a proporção de amostras naquela classe. A curva laranja é a densidade normal com média $\mu$ e desvio-padrão $\sigma/\sqrt n$.

<details class="code-fold">
<summary>Ver o código dos histogramas</summary>

``` r
curvas <- expand.grid(x = seq(0.8, 3.2, length.out = 501), n = tamanhos)
curvas$densidade <- dnorm(curvas$x, mean = mu, sd = sigma / sqrt(curvas$n))

histogramas <- lapply(tamanhos, function(k) {
  geom_histogram(
    data = subset(resultados, n == k),
    aes(x = media, y = after_stat(density)),
    binwidth = 1/k, center = mu, fill = azul, colour = "white", linewidth = 0.1
  )
})

grafico_medias <- ggplot() +
  histogramas +
  geom_line(data = curvas, aes(x = x, y = densidade),
            colour = laranja, linewidth = 1) +
  facet_wrap(~ n, ncol = 2, labeller = label_both) +
  scale_x_continuous(breaks = seq(1, 3, 0.5), labels = decimal) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.08))) +
  labs(x = "Média amostral", y = "Densidade") +
  tema

grafico_medias
```

</details>

<div id="fig-medias">

<img src="figures/fig-medias-1.png" data-fig-alt="Quatro histogramas para n igual a 3, 10, 30 e 100. A dispersão diminui com o tamanho da amostra e as barras acompanham cada vez melhor a curva normal." alt="Quatro histogramas para n igual a 3, 10, 30 e 100. A dispersão diminui com o tamanho da amostra e as barras acompanham cada vez melhor a curva normal." />

Figura 2: A escala horizontal é a mesma nos quatro painéis. Observe como a faixa ocupada pelas médias se estreita em torno de 2.

</div>

Para $n=3$, os intervalos são largos e há apenas sete barras possíveis. Para $n=100$, as médias possíveis estão separadas por centésimos. A altura da curva aumenta porque a área total continua igual a 1.

#### Médias padronizadas

Agora todas as médias estão em unidades de erro-padrão. Para comparar formas sem escolher intervalos de histograma, usamos a **distribuição acumulada**. Em cada ponto $z$, a altura do degrau mostra a fração de amostras com $Z_n\leq z$. A curva laranja mostra a probabilidade correspondente na normal padrão.

<details class="code-fold">
<summary>Ver o código das distribuições acumuladas</summary>

``` r
ggplot(resultados, aes(x = z)) +
  stat_ecdf(colour = azul, linewidth = 0.9) +
  stat_function(fun = pnorm, colour = laranja, linewidth = 0.9,
                linetype = "dashed") +
  facet_wrap(~ n, ncol = 2, labeller = label_both) +
  scale_y_continuous(labels = porcentagem) +
  coord_cartesian(xlim = c(-3, 3)) +
  labs(x = "Média padronizada (z)", y = "Proporção acumulada") +
  tema
```

</details>

<div id="fig-acumulada">

<img src="figures/fig-acumulada-1.png" data-fig-alt="Funções acumuladas em degraus para os quatro tamanhos de amostra. Os degraus se tornam menores e acompanham a curva suave da normal padrão." alt="Funções acumuladas em degraus para os quatro tamanhos de amostra. Os degraus se tornam menores e acompanham a curva suave da normal padrão." />

Figura 3: Os saltos da distribuição acumulada ficam menores à medida que n cresce. A curva normal de referência é idêntica nos quatro painéis.

</div>

Leia os gráficos em $z=0$. A normal padrão acumula exatamente 50% até esse ponto. Com três sorteios, a probabilidade exata de obter média menor ou igual a 2 é $17/27$, pois há dez sequências com soma inferior a 6 e sete com soma igual a 6. A massa concentrada em 2 explica o salto no centro.

## Uma aplicação da aproximação

Qual é a probabilidade de a média de 100 sorteios ficar entre 1,9 e 2,1? Na escala original o erro-padrão é $\sqrt{2/300}$. A função `pnorm()` calcula a probabilidade acumulada até cada extremo sob a aproximação normal. Subtraindo as duas probabilidades, obtemos a área entre os extremos.

``` r
medias_100 <- subset(resultados, n == 100)$media
ep_100 <- sigma / sqrt(100)

p_simulada <- mean(medias_100 >= 1.9 & medias_100 <= 2.1)
p_normal <- pnorm(2.1, mu, ep_100) - pnorm(1.9, mu, ep_100)
```

A simulação deu **80,6%** e a aproximação normal deu **77,9%**. Parte da diferença vem da simulação e parte da aproximação de uma variável discreta por uma contínua. Em particular, as médias 1,90 e 2,10 têm probabilidade positiva no experimento.

### Efeito dos extremos

Cada média possível está a 0,01 da próxima. Para incluir as duas barras dos extremos por inteiro, podemos deslocar os limites em meio passo para fora. Esse ajuste é chamado de **correção de continuidade**.

``` r
meio_passo <- 0.01 / 2
p_corrigida <- pnorm(2.1 + meio_passo, mu, ep_100) -
  pnorm(1.9 - meio_passo, mu, ep_100)
```

Com o ajuste, obtemos **80,2%**. Para saber quanto a correção ajudou, podemos calcular a probabilidade exata a partir das somas possíveis.

### Conferência pelo cálculo exato

Antes do primeiro sorteio, a soma é zero com probabilidade 1. A cada sorteio, a soma aumenta em 1, 2 ou 3, com chances iguais. Para atualizar as probabilidades, deslocamos a lista anterior para cada um desses três resultados e tiramos a média das listas. Assim, evitamos enumerar $3^{100}$ sequências.

<details class="code-fold">
<summary>Ver como calcular as probabilidades das somas</summary>

``` r
prob_soma <- 1
for (i in seq_len(100)) {
  prob_soma <- (c(prob_soma, 0, 0) +
                c(0, prob_soma, 0) +
                c(0, 0, prob_soma)) / 3
}

somas <- 100:300
p_exata <- sum(prob_soma[somas >= 190 & somas <= 210])
```

</details>

A média fica entre 1,9 e 2,1, incluindo os extremos, quando a soma das 100 fichas está entre 190 e 210. A probabilidade exata, arredondada, é **80,15%**. Neste exemplo, a correção de continuidade reduz o erro da aproximação de 2,21 para 0,01 ponto percentual.

## O que levar do experimento

O sorteio de uma ficha continua uniforme. A média de muitas fichas, por sua vez, se concentra perto de 2, com erro-padrão proporcional a $1/\sqrt n$. Depois de padronizar, conseguimos comparar as formas na mesma escala e observar a aproximação à normal padrão.

Não há um tamanho de amostra universal que garanta uma boa aproximação. A assimetria da população, a frequência de valores extremos e a região da distribuição que queremos estimar influenciam a precisão. Se a variância populacional for infinita, a versão do TLC apresentada aqui deixa de se aplicar.

> [!TIP]
>
> #### Experimente no R
>
> 1.  Mantenha $n=3$ e troque as 600 repetições por 60.000. Compare as barras com os pontos da contagem exata. Quantas médias distintas podem aparecer?
> 2.  Compare `sd(simular_medias(100, B))` com `sd(simular_medias(400, B))`. Antes de rodar, faça uma previsão com a fórmula do erro-padrão.
