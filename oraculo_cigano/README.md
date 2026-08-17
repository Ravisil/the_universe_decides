# Oráculo Cigano 🔮

Leituras das **36 cartas do Baralho Cigano**, embaralhadas com entropia real do
[RANDOM.ORG](https://www.random.org/) e cortadas pela numerologia do consulente.

Construído sobre a mesma abordagem de *The Universe Decides*: o RANDOM.ORG é o
gerador central, o fallback local existe para nunca travar uma leitura, e a
origem dos números é sempre declarada ao usuário.

## O algoritmo

O app separa deliberadamente as duas coisas que decidem uma tiragem.

### 1. O embaralhamento — entropia verdadeira

Cada leitura começa com **uma** requisição ao endpoint `/sequences/` do
RANDOM.ORG, que devolve uma **permutação completa de 1 a 36**:

```
https://www.random.org/sequences/?min=1&max=36&col=1&format=plain&rnd=new
```

Uma permutação, e não N inteiros independentes, porque:

- inteiros independentes podem repetir a mesma carta, o que é impossível num
  baralho físico;
- uma permutação garante cartas distintas em qualquer tiragem, até na de 12
  cartas;
- é **uma** requisição por leitura em vez de N, o que importa porque o
  RANDOM.ORG limita cota por IP.

### 2. O corte — numerologia do consulente

O RANDOM.ORG embaralha; o consulente corta. O corte vem da numerologia
pitagórica (A–I = 1–9, J–R = 1–9, S–Z = 1–8, acentos reduzidos à letra base):

| Número | Origem |
| --- | --- |
| Expressão | todas as letras do nome de nascimento |
| Motivação | as vogais do nome de nascimento |
| Impressão | as consoantes do nome em uso |
| Caminho de Vida | os dígitos da data de nascimento |

```
corte = (Expressão + Motivação + Impressão + Caminho de Vida) mod 36
tiragem = permutação girada à esquerda pelo corte
```

Girar uma permutação aleatória por um deslocamento fixo continua dando uma
permutação aleatória, então **o corte não adiciona nem remove aleatoriedade** —
exatamente como cortar um baralho já embaralhado. O app diz isso na tela em vez
de insinuar o contrário. O que o corte garante é que duas pessoas diferentes
recebam cartas diferentes do mesmo embaralhamento.

### 3. As cartas calculadas

Duas cartas não são sorteadas. Elas seguem a regra de redução do próprio manual
do baralho — soma-se os valores e, se passar de 36, somam-se os algarismos:

- **Síntese** (Mandala Cigana): a soma das outras quatro cartas.
- **Carta de Nascimento**: `Expressão + Caminho de Vida`, reduzido. É fixa desde
  o nascimento, então pedir entropia para ela seria desonesto.

> **Erro no material de origem.** O manual traz o exemplo
> "17+20+15+24 = 66 → 6+6 = 12", mas essa soma é **76**, que reduz para
> **7+6 = 13**. O app implementa a regra descrita, não o total digitado errado.
> Coberto por `test/numerology_test.dart`.

## Honestidade sobre a origem dos números

Quando o RANDOM.ORG não responde — fora do ar, sem rede, tempo esgotado, cota de
IP atingida, ou resposta malformada — o app embaralha localmente com
Fisher-Yates sobre `Random.secure()` e **avisa em cima da tiragem**. Uma leitura
pseudoaleatória nunca é apresentada como se viesse de ruído atmosférico.

Toda tiragem mostra o embaralhamento completo das 36 cartas, a posição do corte
e a aritmética da Síntese, para que o resultado possa ser conferido à mão.

## Tiragens

Todas vêm do manual, com os significados de posição transcritos:

| Tiragem | Cartas |
| --- | --- |
| Jogada do Destino | 3 |
| Mandala Cigana | 4 sorteadas + 1 calculada |
| Jogada das Sete Cartas | 7 |
| Cruz Céltica | 10 |
| Mandala Astrológica | 13 |

## Estrutura

```
lib/
  services/random_org_service.dart   fetchIntegers + fetchSequence, com fallback
  numerology/numerology.dart         pitagórica + as duas regras de redução
  reading/reading_engine.dart        corte e montagem da tiragem (lógica pura)
  spreads/spread.dart               as 5 tiragens e o sentido de cada posição
  deck/cigano_card.dart             modelo e carregamento das 36 cartas
  controllers/                       Notifiers do consulente e da leitura
  screens/                           home, consulente, tiragem, carta, deck, sobre
assets/
  deck/cigano_deck.json             36 cartas × 13 campos
  cards/modern/01..36.jpg           arte ilustrada
  cards/classic/01..36.jpg          arte tradicional, com o inserto do baralho comum
```

O motor de leitura e a numerologia são funções puras, sem rede e sem relógio, o
que deixa a tiragem inteira reproduzível a partir de uma permutação fixa.

## Dados do usuário

Nome e data de nascimento ficam apenas no aparelho, em `SharedPreferences`. Não
há conta, servidor ou telemetria. O único pedido de rede é ao RANDOM.ORG, e ele
não carrega nenhum dado pessoal — só pergunta por números.

## Rodar e construir

```bash
flutter pub get
flutter test          # 85 testes
flutter analyze
flutter build apk --release --split-per-abi
```

`android/app/src/main/AndroidManifest.xml` declara `INTERNET` explicitamente: o
Flutter injeta essa permissão só em builds de debug, e sem ela todo release
cairia silenciosamente no fallback local.

## Procedência do conteúdo

Significados, correspondências com o baralho comum, associações de Orixás e
métodos de tiragem vêm do material de estudo *Tarô e Baralho Cigano*, compilado
por MHMS (2010).

**As imagens das cartas foram extraídas desse PDF e são arte de baralhos
publicados.** Antes de qualquer distribuição pública é preciso resolver a
licença: obter autorização, substituir por arte original, ou confirmar domínio
público. A arte tradicional (com o inserto do baralho comum) descende de
padrões do século XIX e tem chance real de estar em domínio público; a
ilustrada é moderna e presumivelmente protegida. O app está pronto para trocar
o conjunto de imagens sem tocar em nenhuma lógica — basta substituir
`assets/cards/`.

Este app é ferramenta de estudo e apoio à leitura. Não substitui a consulta com
um cartomante nem a orientação espiritual de um terreiro.
