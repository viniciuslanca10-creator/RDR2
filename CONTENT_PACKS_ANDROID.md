# Conteudo expansivel para Android

O projeto usa pacotes PCK opcionais para separar o jogo base de futuras regioes e recursos.

## Meta de armazenamento

- Meta de conteudo instalado: **ate 10 GB**, conforme os recursos reais forem produzidos.
- O APK base deve permanecer pequeno.
- Regioes, modelos, texturas e audio adicionais devem ser distribuidos em pacotes PCK separados.
- Nao sao usados arquivos vazios ou dados artificiais para aumentar o tamanho.

## Como os pacotes funcionam

O autoload `ContentPacks` procura arquivos `.pck` em:

`user://content_packs/`

Os pacotes encontrados sao carregados no inicio do jogo. Cada PCK precisa ser exportado com a mesma versao do Godot e com caminhos de recursos exclusivos, para nao substituir arquivos do jogo base.

A implementacao usa `ProjectSettings.load_resource_pack(path, false)` para evitar substituicao acidental de arquivos existentes.

## Estrutura planejada

| Pacote | Conteudo planejado |
| --- | --- |
| base | Menu, controles, personagem e primeira regiao |
| region_01 | Primeira expansao de mapa, cidades e missoes originais |
| region_02 | Nova regiao, fauna, atividades e interiores |
| audio_hd | Vozes, efeitos e trilha sonora originais |
| textures_hd | Texturas de alta qualidade para aparelhos compativeis |

Os pacotes acima sao uma estrutura planejada, nao downloads ja publicados. Os arquivos de conteudo precisam ser criados e hospedados antes de poderem ser baixados pelo jogador.

## Otimizacao Android

- Carregar apenas a regiao necessaria durante o jogo.
- Usar texturas comprimidas e resolucoes adequadas ao aparelho.
- Aplicar LOD e distancia de desenho por regiao.
- Evitar manter cenas e audio de regioes distantes na memoria.
- Oferecer configuracoes graficas para aparelhos de diferentes capacidades.

**Importante:** 10 GB de armazenamento nao significam 10 GB de RAM. O jogo deve manter apenas os recursos necessarios carregados.
