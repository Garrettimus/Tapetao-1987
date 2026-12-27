# Tapetão 1987

Simulador de caminhão para **MSX2**, visto de dentro da cabine. O ano é 1987: frete em cruzados, rádio PX no teto e um bicudo vermelho na estrada.

![Abertura](imagens/abertura.png)

| Imigrantes | Transamazônica |
| --- | --- |
| ![Pedágio na Imigrantes](imagens/pedagio.png) | ![Caminhão de tora na mata](imagens/transamazonica.png) |
| ![Chegada na balsa](imagens/balsa.png) | ![Contramão à noite](imagens/noite.png) |

| Rio–Santos: queda de barreira | Rio–Santos: posto |
| --- | --- |
| ![Barreira caída no costão](imagens/rio-santos.png) | ![Posto à beira-mar](imagens/posto.png) |

**Versão atual: 1.2** · [o que mudou](NOVIDADES.md)

## Como jogar

📖 **[Leia o manual completo](MANUAL.md)**: fretes, dicas das três estradas, gírias do PX e o cabo do volante do ColecoVision.

Você precisa de um MSX2, um drive de 720 KB e uma **MegaRAM de 256 KB** ou mais. No [WebMSX](https://webmsx.org), ligue a extensão MegaRAM.

1. Ligue o micro com `discos/TAPETAO_DISCO1_JOGO.dsk`.
2. Escolha a estrada no menu e vá em "Pegar a estrada".
3. Quando o jogo pedir, ponha o disco 2 (Imigrantes), o 3 (Transamazônica) ou o 4 (Rio–Santos) e aperte Espaço.

| Tecla | Ação | Joystick |
| --- | --- | --- |
| Setas para os lados | Volante | Lados |
| Cima / Baixo | Acelera / freia | Cima / Baixo |
| X / Z | Sobe / reduz a marcha | A / B |
| C | Freio motor | |
| L | Farol | |
| V | Limpador | |
| Espaço | Buzina, paga a parada | |
| P | Pausa | |
| M | Centra o volante | |
| ESC | Volta ao menu | |

O jogo também lê o volante do ColecoVision (Expansion Module 2, com cabo adaptador) e o Driving Controller do Atari 2600. Os dois só foram testados em simulação.

## Como funciona

- A estrada é desenhada em 3D no PC (`tools/world.c`, `world2.c` e `world3.c`) e comprimida em tiles da SCREEN 4 (`tools/enc.cpp`).
- Cada estrada tem duas vistas: a da faixa da direita e a da faixa da esquerda.
- No MSX, a posição do caminhão escolhe o quadro. O programa, em Z80, está em `src/`.
- Os quadros ficam na MegaRAM e em parte da memória de vídeo.

## Como compilar

Precisa de Linux, `gcc`, `g++`, Python 3 com `numpy` e `Pillow`, e do [sjasmplus](https://github.com/z00m128/sjasmplus).

```sh
SJASM=/caminho/do/sjasmplus ./gerar.sh
```

Os quatro disquetes saem em `out/`.

## Situação

Protótipo jogável, testado no emulador WebMSX. Ainda falta o teste em um MSX2 real com MegaRAM.

## Créditos

Criação: **Garrettimus**. Programação e gráficos feitos com o Claude.

As estradas são inspiradas na Rodovia dos Imigrantes, na Transamazônica e na Rio–Santos, com distâncias comprimidas. O Expresso Meteoro é uma empresa inventada.

## Licença

Você pode jogar, ver o código e repassar o jogo como ele é, com crédito e sem fins comerciais. Não pode distribuir versões modificadas. Veja [LICENSE.md](LICENSE.md) (CC BY-NC-ND 4.0).
