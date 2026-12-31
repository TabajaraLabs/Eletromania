# comum/

O que as três versões compartilham. Mudou um desenho aqui, recompile as três.

| Arquivo | O que faz | Quem usa |
|---|---|---|
| gera_desenhos_v1.48.py | componentes, integrados, chefões, letras e ferro | Apple II, TK2000 (opção `tk`) e MSX (lido por msx/ferramentas/gera_dados) |
| capa_v1.35.py | desenha a capa | Apple II (colorida), TK2000 e MSX (opção `branca`) |

A opção `tk` existe porque o TK2000 ainda segue o Apple 1.41; deve sair quando ele for atualizado.

A capa pronta fica em `dados/` de cada versão. Para refazer é preciso Pillow e a fonte Poppins Bold (caminho em `FT`):

    python3 capa_v1.35.py ../apple2/dados/TITULO_v1.34.bin previa.png
    python3 capa_v1.35.py ../tk2000/dados/TITULO_v1.33.bin previa.png branca

Ainda separados em cada versão: chefões, textos e música do MSX, e todas as regras do jogo.
