# comum/

O que as quatro versões compartilham. Mudou um desenho aqui, recompile as quatro.

| Arquivo | O que faz | Quem usa |
|---|---|---|
| gera_desenhos_v1.50.py | componentes, integrados, chefões, letras e ferro | Apple II, TK2000, MSX e Spectrum (lido por gera_dados, em msx/ferramentas e spectrum/ferramentas) |
| capa_v1.35.py | desenha a capa | Apple II e TK2000 (colorida, o mesmo arquivo) e MSX (opção `branca`); a do Spectrum sai da capa do MSX |

A capa pronta fica em `dados/` de cada versão. Para refazer é preciso Pillow e a fonte Poppins Bold (caminho em `FT`):

    python3 capa_v1.35.py ../apple2/dados/TITULO_v1.34.bin previa.png

Ainda separados em cada versão: chefões, textos e música do MSX, e todas as regras do jogo.
