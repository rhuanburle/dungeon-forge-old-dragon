#!/usr/bin/env bash
# Reduz as fontes Alegreya ao alfabeto latino (português e vizinhos), sem
# hinting, com kerning e ligaduras. As originais, completas, estão no
# histórico do git antes do commit que trouxe este script, e no projeto
# https://github.com/huertatipografica/Alegreya (licença OFL, sem nome
# reservado).
#
# Uso: tool/reduzir_fontes.sh <pasta com as originais>
# Precisa do fontTools: pip install fonttools
#
# U+0300-036F são os acentos que vêm separados da letra (o macOS às vezes
# digita assim). Grego e cirílico ficam de fora: custariam ~540 KB a mais em
# toda visita. Na tela, o navegador os busca em outra fonte quando há rede;
# no PDF, não saem.
#
# Se o app passar a usar um caractere fora desta lista, ele sai em outra
# fonte (ou em branco, sem rede): inclua o código em UNICODES e rode de novo.
set -euo pipefail

ORIGEM="${1:?pasta com as fontes originais}"
DESTINO="$(dirname "$0")/../assets/fonts"
UNICODES="U+0020-007E,U+00A0-017F,U+0192,U+02C6-02DD,U+0300-036F,\
U+2000-206F,U+20AC,U+2122,U+2190-2199,U+2212,U+2215,U+2260,U+2264,U+2265,\
U+FFFD"

for f in "$ORIGEM"/Alegreya*.ttf; do
  pyftsubset "$f" --unicodes="$UNICODES" --no-hinting --desubroutinize \
    --output-file="$DESTINO/$(basename "$f")"
done
