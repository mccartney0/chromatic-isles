# Chromatic Isles

Sandbox multiplayer de pintura e construção 3D no Roblox. Desenvolvido para a Kelory Games.

## Abrir e jogar

- Abra `Chromatic Isles.rbxl` no Roblox Studio para editar o mapa e testar o jogo completo.
- Use o modo **Play** para testar individualmente ou **Server and Clients** para multiplayer.
- Arraste no cenário para pintar ou criar objetos. Use as teclas 1 a 6, ou os botões da interface, para selecionar ferramentas. Z desfaz o último desenho e X alterna a borracha.
- A ferramenta Tinta acompanha o gesto no chão e no ar. Alterne `3D: Auto` e `3D: Livre` pelo botão da HUD ou pela tecla F. No modo livre, arraste para desenhar no plano da câmera, inclusive na vertical; gire a câmera entre traços para desenhar em outros ângulos do espaço.
- Pontes e rampas estão disponíveis desde o início. Comece em uma superfície firme, arraste sobre o vazio e continue a partir da extremidade da última construção. As estruturas são compartilhadas entre jogadores.
- A prévia mostra quanto pigmento o traço consome. Um traço maior que o saldo é interrompido no ponto alcançável, preservando a parte construída.
- Com Tinta, arrastar diretamente da borda até outra superfície cria uma ponte automática com inclinação suave. Traços livres no ar preservam suas curvas e alturas, formando sólidos 3D com pigmento limitado. Os desenhos espaciais também podem ser guardados e recriados pela galeria.
- O menu Guia explica as seis ferramentas e as corridas. Esculturas são pesos físicos para ativar placas e portões nas fases avançadas; cada circuito é uma corrida opcional com prêmio inicial e recorde pessoal.
- A experiência privada encontra-se em [Chromatic Isles](https://www.roblox.com/games/83164753714467/Chromatic-Isles).

## Sistemas

- Pintura, estruturas, rampas, pontes, esculturas físicas e trampolins.
- Revisão 39: desenho espacial por arraste, com modo automático e modo 3D Livre. Teste no Studio validou traços com curvas no chão, curvas e segmentos verticais suspensos, clique sem criação, ponte automática, limite de pigmento e recriação espacial na galeria.
- 24 fases progressivas cooperativas, 89 estrelas e 142 marcas, missões, XP, níveis, tintas, pincéis, moedas e galeria pessoal.
- Criações replicadas no servidor com controle de propriedade e limites de tamanho, distância e quantidade.
- Reciclagem de criações, salvamento de perfis e processamento de pagamentos com reconciliação de recibos.

## Campanha cooperativa

A campanha percorre oito regiões: Ateliê, Bosque Prisma, Costa Coral, Jardim Celeste, Observatório, Arquipélago Esmeralda, Montanhas Rubi e Cidadela Cromática. As três últimas ampliam a exploração com cadeias de ilhas, terraços e desafios que combinam ferramentas. As marcas concluídas são compartilhadas no servidor. Cada jogador contribui com pelo menos uma marca e recolhe suas próprias estrelas para receber a recompensa e desbloquear a próxima fase. Jogadores avançados podem retornar às fases anteriores para ajudar amigos.

O pigmento é consumido ao criar e se recupera gradualmente. A capacidade inicial é de 100 pigmentos e a regeneração base é de 8 pigmentos por segundo. As três melhorias são adquiridas com estrelas; o XP libera conteúdo e renascimentos. A duração inicial é de 55 segundos para estruturas e 24 segundos para tinta. As tintas equipadas e resinas adquiridas com estrelas aumentam a duração. O aviso visual aparece nos oito segundos finais. O menu Fases permite viajar aos checkpoints desbloqueados; a queda de uma ilha devolve o jogador ao checkpoint.

## Coleção de tintas

A revisão 41 acrescenta uma coleção de 25 tintas: quatro iniciais, 16 adquiridas com moedas e cinco premium. O menu Tintas oferece filtros por coleção, loja e premium, mostra raridade, requisitos, preço e bônus de duração. As tintas adquiridas com moedas podem ser revendidas à loja por 45% do preço original. A cor equipada é persistida, aparece na ponta do pincel e concede um bônus de 2 a 16 segundos conforme a tinta. O bônus se soma aos equipamentos e benefícios do renascimento.

Paleta Mineral (49 Robux) inclui Rubelita, Malaquita e Opala, com +4 segundos por tinta equipada. Pacote Aurora (199 Robux) inclui Aurora e Ouro, com +6 segundos por tinta equipada. Os passes existentes permanecem à venda com os preços anteriores.
## Renascimento e mundos

O Renascimento reinicia o XP e o nível e mantém moedas, estrelas, fases, galeria, pincéis e equipamentos adquiridos. Cada renascimento dá +10 de pigmento máximo, +0,25 de regeneração por segundo, +2 segundos de duração e +10% de ganho de XP, até dez renascimentos. Os cinco primeiros desbloqueiam respectivamente Mar de Vidro (fases 9 e 10), Forja de Âmbar (11 e 12), Nebulosa de Tinta (13 e 14), Cordilheira dos Ventos (15 e 16) e Coroa Celestial (17 e 18), após concluir as fases anteriores e alcançar o nível requerido.

## Viagens entre mundos e expansão

O jogador usa a opção Mundos no menu Fases ou interage com um dos nove portais físicos. A viagem ocorre no mesmo servidor, com pré-carregamento da região de destino, checkpoint e validação da fase e do renascimento exigidos. As três novas regiões incluem seis fases, 24 estrelas, 47 marcas, 21 obstáculos adicionais e seis circuitos. As ilhas têm geometria nativa leve, streaming atômico e iluminação regional.

| Mundo | Fases | Renascimento | Mecânicas |
|---|---|---:|---|
| Bosque Lumina | 19–20 | 6 | Selos por cor, pontes inclinadas e esporos que reduzem a regeneração por oito segundos. |
| Deserto dos Espelhos | 21–22 | 7 | Contrapesos físicos, raios giratórios e selos solares. |
| Relógio Astral | 23–24 | 8 | Circuito obrigatório para concluir a fase e anomalias que descontam oito segundos. |

O gerador `BuildExpansionWorlds.lua` monta as ilhas e portais. `BuildChallenges.lua` gera os circuitos, pickups e armadilhas. As receitas usam materiais e cores iniciais acessíveis ao jogador e os pontos de construção ficam sobre superfícies reais.

## Travessias com ferramentas combinadas

As fases 19–24 usam as seguintes combinações de ferramentas. Rampas têm marca B no terraço elevado, plataformas de impulso lançam o jogador a ilhas entre 10 e 11 studs acima, e uma estrutura média serve de degrau para saltar ao santuário elevado da fase 21. A estrela final e o núcleo das fases com patamares extras ficam na ilha elevada.

| Fase | Ferramentas exigidas |
|---|---|
| 19 | Tinta, ponte, impulso |
| 20 | Tinta, rampa, ponte, estrutura |
| 21 | Tinta, ponte, escultura, estrutura |
| 22 | Tinta, rampa, ponte, escultura, estrutura, impulso |
| 23 | Tinta, ponte, estrutura, impulso |
| 24 | Todas as seis ferramentas |

## Fases de altitude

As quatro fases finais apresentam abismos, terraços de altura crescente, uma muralha e portões de contrapeso. O jogador desenha entre as marcas A e B, respeitando ferramenta, comprimento e espessura exigidos. Rampas precisam acompanhar o eixo da subida, pontes alcançar a margem oposta, esculturas repousar nas placas de peso e plataformas de impulso lançar jogadores para terraços elevados. O servidor valida cada receita; o portão abre para o grupo. Checkpoints pessoais recuperam quedas durante a escalada. A última fase chega a 205m de altitude.

## Armadilhas e circuitos

Cada região utiliza tipos diferentes de obstáculos: barreiras móveis, lâminas giratórias, pulsos de pigmento, cristais em queda, prismas em órbita e rajadas de vento. Há 57 obstáculos animados no servidor. O início é seguro e a quantidade e velocidade aumentam nas regiões avançadas. Contato consome pigmento, causa empurrão ou devolve ao checkpoint. Durante circuitos, o contato também desconta três segundos.

O Mar de Vidro tem marés transversais com pausas visíveis, a Forja de Âmbar tem respiradouros que avisam antes de lançar uma coluna de magma e a Nebulosa de Tinta tem anomalias gravitacionais com trajetória em oito e períodos ativos na altura do jogador.

Todas as 24 fases possuem circuitos pessoais com tempo e recompensas de 3 a 42 estrelas em cada vitória. A primeira vitória também dá moedas e XP. A primeira conclusão de cada fase concede 7 a 53 estrelas adicionais. O jogador inicia junto ao monumento do circuito e passa pelos marcadores em ordem; o melhor tempo fica salvo. Há 96 pickups individuais: moedas, materiais e consumíveis, com recarga de 75 segundos por jogador.

## Direção de arte das ilhas

A revisão 35 redesenha 56 bases de ilhas com 13 paletas e silhuetas, 18 monumentos regionais, 46 bordas caminháveis de terreno e iluminação atmosférica local por região. `BuildIslandScenery.lua` aplica a decoração; `BuildIslandTerrainFallback.lua` constrói a versão nativa publicada. A iluminação acompanha a localização de cada jogador sem sincronizar o céu entre clientes.

O kit de terreno original foi criado pelo Blender MCP em `IslandTerrainKit.blend` e `IslandTerrainKit.glb`, com 26 meshes de 140 a 236 triângulos cada, 4.888 triângulos no total. `BuildIslandMeshes.py` gera a geometria e `IslandTerrainGeometry.json` registra dimensões e orçamento. A revisão 37 integra o kit importado pelo importador 3D oficial do Studio. Os IDs e a verificação dos meshes ficam em `IslandTerrainAssets.json`. `BuildIslandTerrain.lua` aplica os templates em `ServerStorage.ChromaticIslandTemplates`, mantendo os colisores de pintura originais e substituindo 157 blocos de cenário por 112 meshes em 56 ilhas.

Validação da revisão 35 no Studio: 138 amostras de raycast sobre as 46 novas bordas, todas válidas; três novas mecânicas observadas em seus ciclos ativos e de aviso; atmosfera regional confirmada no cliente; 65 estrelas e 95 marcas preservadas.

Revisão 37: os 26 assets carregaram com sucesso no cliente durante testes em diferentes mundos. As 504 amostras de raycast nas 56 ilhas foram aprovadas, além da pintura, criação automática de uma ponte e travessia física do jogador até o Bosque Prisma. Os teletransportes de teste para as fases 11, 15 e 17 carregaram os colisores de chegada. A renderização no Studio foi visualmente verificada; FPS medidos em sessão individual de desktop foram aproximadamente 60 no Ateliê, 60 na Forja, 59 nas Torres dos Ventos e 54 na Catedral. O mapa passou de 1.525 para 1.480 partes e de 143 para 31 partes projetando sombra. O raio de streaming alvo caiu de 1.024 para 512 studs, e as 56 ilhas usam streaming atômico para manter arte e colisão juntas. As atualizações repetidas da HUD e etiquetas foram reduzidas. A revisão 37 foi publicada privadamente e confirmada no Creator Hub.

## Consumíveis e mochila

- Fixador de Estruturas: +25 segundos na próxima criação.
- Recarga de Pigmento: recupera até 60 pigmentos.
- Diluente Econômico: reduz o custo em 25% nas próximas três criações.
- O menu Mochila permite comprar consumíveis com moedas, usar os encontrados e vender Pó Prisma, Fragmentos de Âmbar e Relíquias Celestes.
- Os kits de Robux têm conteúdo fixo e são armazenados no perfil; o servidor registra os recibos de forma idempotente junto às concessões.

## Acabamentos de pincel

O menu Ateliê e a Loja oferecem uma coleção de oito acabamentos, com prévia 3D e personalização do cabo, anéis e ferrule no avatar. O acabamento clássico é gratuito. Os sete adquiridos com moedas custam 750, 1.800, 4.200, 8.500, 15.000, 24.000 e 42.000 moedas, com desbloqueios por fase. A cor da tinta e as estatísticas do equipamento são independentes do acabamento. As compras ficam no perfil.

## Provas de poder dos mundos avançados

As fases 19 a 24 têm núcleos individuais na última ilha. O jogador pode explorar e repetir o circuito da fase desbloqueada para acumular estrelas. Para concluir a fase, precisa cumprir objetivos, estrelas, circuitos obrigatórios quando houver e estabilizar o núcleo. A interação valida a capacidade, regeneração base e duração de tinta fornecidas pelo equipamento e pelas tintas equipadas. O núcleo consome pigmento disponível e permanece estabilizado no perfil. Os amigos podem compartilhar construções, mas cada jogador deve estabilizar o próprio núcleo. As fases já concluídas antes da revisão permanecem concluídas.

| Fase | Capacidade mínima | Regeneração base/s | Duração da tinta | Carga do núcleo |
|---|---:|---:|---:|---:|
| 19 | 300 | 13,5 | 75s | 240 |
| 20 | 450 | 18 | 105s | 360 |
| 21 | 510 | 19,5 | 118s | 405 |
| 22 | 660 | 24 | 145s | 530 |
| 23 | 750 | 27 | 160s | 610 |
| 24 | 980 | 34 | 195s | 800 |

As pontes e rampas das fases 20–21 exigem pincel M/G e as fases 22–24 exigem G. Os novos degraus e trampolins exigem pincel M/G. As larguras dos tamanhos P/M/G são 3,5, 4,6 e 5,7 studs. O gerador `BuildPowerCores.lua` cria os seis núcleos. No Ateliê e em Melhorias, a interface mostra o poder atual e os requisitos da próxima prova.

As novas três famílias de equipamentos são desbloqueadas nos renascimentos 6–8. A tabela mostra o preço em estrelas e o atributo próprio de cada item.

| Categoria | Lumina (R6) | Miragem (R7) | Cronos (R8) |
|---|---|---|---|
| Pincel | 650 ★ · 310 pigmentos, 13,5/s, +20s | 1.500 ★ · 450, 17/s, +32s | 2.800 ★ · 650, 22/s, +48s |
| Reservatório | 750 ★ · +165 | 1.600 ★ · +280 | 3.000 ★ · +460 |
| Misturador | 500 ★ · +6,5/s | 1.100 ★ · +10/s | 1.900 ★ · +16/s |
| Resina | 650 ★ · +60s | 1.450 ★ · +90s | 2.600 ★ · +135s |

Três tintas avançadas complementam a progressão: Fulgor Lumina (22.000 moedas, +20s), Miragem Solar (39.000, +28s) e Cronocromo (65.000, +36s), com requisitos de nível e renascimento. Nenhum passe de Robux é necessário para atingir os seis requisitos.
## Equipamentos e exploração

- Reservatórios aumentam a capacidade e aparecem como um equipamento no avatar.
- Resinas aumentam a duração das formas e aparecem como cartuchos. Custam 10, 25, 60, 120, 240 ou 450 estrelas e concedem respectivamente +5, +10, +17, +25, +32 ou +40 segundos enquanto equipadas.
- Reservatórios custam 10, 25, 60, 120, 240 ou 450 estrelas. Misturadores custam 10, 25, 60, 120 ou 240 estrelas. Pincéis avançados custam 15, 75 e 200 estrelas.
- O saldo disponível inclui descobertas, vitórias dos circuitos, recompensas das fases e pacotes de Robux. Gastar estrelas preserva as descobertas e os desbloqueios. Os itens previamente adquiridos são mantidos, e as fases concluídas antes da atualização recebem seus bônus uma vez.
- Misturadores aumentam a regeneração e o rendimento da destilação.
- Cristais interativos espalhados pela campanha dão XP, moedas e pigmento. Cada cristal tem uma recarga individual de 45 segundos.
- Equipamentos avançados são desbloqueados por nível e renascimento; os itens adquiridos nas revisões anteriores são migrados para seus equivalentes.
- O servidor valida o saldo, propriedade, nível, renascimento e proximidade física.

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| `Chromatic Isles.rbxl` | Cópia completa exportada do Studio, incluindo modelos 3D. |
| `Server.lua` | Jogabilidade e economia autoritativas. |
| `Challenges.lua` | Armadilhas, pickups e circuitos cronometrados. |
| `Client.lua` | Interface, desenho e interações locais. |
| `Profiles.lua` | Persistência, bloqueio de sessão e recibos. |
| `Catalog.lua` | Ferramentas, preços e progressão. |
| `BuildWorld.lua`, `BuildUI.lua`, `BuildStages.lua`, `BuildRebirthWorlds.lua`, `BuildAltitudeCourses.lua`, `BuildExpansionWorlds.lua`, `BuildPowerCores.lua`, `BuildChallenges.lua` | Geradores usados na construção inicial. |
| `*.glb`, `BlenderAssets.json` | Modelos originais e referência dos meshes importados no Roblox. |

## Validação das revisões

- Revisão 50 publicada no Roblox e confirmada no Creator Hub. As 94 amostras de raycast dos pontos A/B nas fases avançadas e o piso dos seis núcleos foram aprovados. Testes individuais com entrada de teclado atravessaram uma rampa na fase 20 (chegada a Y 102), um trampolim na fase 19 (chegada a Y 90) e um degrau sólido com dois saltos na fase 21 (chegada a Y 110). A fase 24 exige os seis tipos de construção; o mapa tem 142 marcas, 89 estrelas e seis núcleos.

- Revisão 49 incorporada à revisão 50 publicada. Testes individuais confirmaram que uma combinação de itens adquiríveis com estrelas e moedas alcança cada um dos seis requisitos sem passes, bloqueio por poder insuficiente, compra repetida sem débito, bloqueio de pincel por renascimento, carga consumida pelo núcleo e progressão 19→20 e 24→25. A fase 24 rejeitou ponte média e aceitou ponte grande. O pincel Cronos equipado aumentou a dimensão física no avatar. O menu mostra os requisitos e os novos equipamentos.

- Revisão 47 publicada privadamente. Validação de seis destinos e de todos os pontos A/B e inclinações das novas pontes por raycast. Teste individual passou pelo portal, confirmou bloqueio por renascimento, selos com cor errada e correta, construiu e atravessou fisicamente uma ponte no Bosque Lumina, reduziu a regeneração de 7,8 para 3,9/s com esporos, abriu o portão do Deserto com uma escultura e confirmou que a fase 23 só avança após o circuito. O circuito da fase 23 concedeu 38 estrelas e a fase 51, totalizando 89. Foram preservadas as 18 fases originais.

- Revisão 45 salva e publicada privadamente. Os 12 itens de Robux foram verificados pelo MarketplaceService e Open Cloud com todos os preços aprovados. Teste individual validou compra e equipagem dos acabamentos Bambu e Cetro, saldo, bloqueios por fase e duplicação, oito prévias 3D e preservação dos atributos de pigmento. O circuito da fase 18 concedeu 26 estrelas além de três descobertas. A coleta de moedas foi validada com ocultação local e recarga de 75 segundos usando relógio sincronizado. Nenhuma compra real foi realizada.

- Revisão 43 salva e publicada pelo Studio. Testes individuais confirmaram compras das três categorias, saldo de 40 para 10, capacidade +12, regeneração +0,6/s, duração +5s, ausência de bônus automático por XP e recusa de compra insuficiente. Dois circuitos concluídos concederam +3 estrelas cada e a primeira fase concedeu +7. A reconciliação isolada de recibos confirmou 425 estrelas, sem duplicação, preservação de saldo gasto e migração de perfis. Três novos produtos confirmados à venda com os preços aprovados.

- Correção de duração publicada após a revisão 42 salva. Teste individual validou duração base de 24/55 segundos sem passes, ausência de bônus automático de XP, compra de resina com estrelas, recusa por saldo insuficiente e equipagem repetida sem cobrar novamente. Compra de tintas soma o bônus à resina equipada.

- Revisão 41 publicada privadamente e confirmada no Creator Hub. Testes individuais validaram compra, revenda, saldo, bloqueios por nível e renascimento, colorização do pincel, duração real da pintura e compras repetidas sem cobrança duplicada. No simulador iPhone 17 Pro em paisagem, os filtros e a compra por toque foram verificados. O catálogo ativo contém cinco passes e quatro produtos. Nenhuma compra real de Robux foi realizada.


- Revisão 32 publicada privadamente e confirmada no Creator Hub. Corrigida a projeção do cursor, pintura automática entre ilhas, encaixe de alturas e corte do desenho por pigmento. Teste real com mouse e caminhada atravessou consecutivamente Ateliê, Jardim Celeste e Observatório (17 studs de diferença na segunda travessia). Testes de 2 e 4 clientes validaram o saldo individual, ponte de uma peça e extensão sobre a construção de outro jogador. HUD/guia conferidos no iPhone 17 Pro em paisagem.
- Otimização: objetos do cenário com sombra passaram de 1.387 para 213; 15 sinalizadores 3D foram adicionados com colisão, consulta e sombra desativadas. Traços retos agora consolidam segmentos, prévias reutilizam peças, obstáculos distantes deixam de ser animados e a HUD atualiza pigmento independentemente do restante. A amostra de 120 quadros no Studio (1736×764) permaneceu em cerca de 16,66 ms por quadro, com p95 de 17,83 ms antes e 17,56 ms depois. O teste em hardware móvel físico continua pendente.

- Revisão 27 publicada privadamente e confirmada no Creator Hub. HUD redesenhada com ícones 3D originais, menu responsivo, guia, fase atual e cronômetro pessoal. Os 18 circuitos ganharam relógios 3D. Testes individuais validaram início, marcadores, premiação e fechamento do cronômetro. O iPhone 17 Pro em paisagem foi testado com o menu compacto e o guia. Testes de dois e quatro clientes confirmaram ícones com câmeras locais, texto de pigmento, fase e independência do painel do circuito.

- Revisão 23 publicada privadamente e confirmada no Creator Hub. Foram validados o arraste real do mouse sobre o vazio, a travessia física do Ateliê à Costa Coral por uma rampa, a continuação por outra ponte, o recorte pelo saldo de pigmento e a redução de textos flutuantes. Testes locais com 2 e 4 clientes confirmaram que as pontes são recortadas pelo saldo individual e possuem colisão compartilhada.

- Revisão 22 publicada privadamente e ambos os kits confirmados à venda. Teste com quatro clientes validou coleta independente do mesmo item, desaparecimento local e animação de obstáculos.
- Revisão 22: teste com dois clientes validou coleta individual, venda, compra com moedas, duração do fixador, desconto do diluente, recarga, circuito individual com conclusão e expiração de tempo, armadilha móvel e penalidade. Teste de recibos isolados verificou kits, duplicação, timeout após commit, consumo, salvamento e recarga do perfil.

- Revisão 20 publicada privadamente e confirmada no Creator Hub. Teste de dois clientes validou bloqueio das fases altas, rejeição de uma rampa curta, subida física pela rampa, travessia física de ponte, salto com plataforma de impulso, abertura de portões por peso, checkpoints e todas as 23 receitas das quatro novas fases.

- Revisão 18 privada publicada e os quatro novos passes confirmados à venda via Open Cloud. Teste simulado de dois clientes validou isolamento de benefícios, tintas, mochila, capacidade, duração, galeria e prevenção de desbloqueio por moedas.

- Revisão 16 publicada privadamente e confirmada no histórico do Creator Hub.
- Revisão 16: dois clientes validaram renascimento, bônus, bloqueio de mundos, preservação de moeda e equipamentos, coleta de cristais com recarga e as seis novas fases. Migração de perfil antigo validada com dados simulados.
- Revisão 14: dois clientes testaram compra e propriedade, saldo insuficiente, efeitos replicados, treino independente, redução de bônus de nível, saída da esteira e compra idempotente.
- Revisão 12: quatro clientes simultâneos, 33 marcas, oito fases, bônus de XP e pincel, cooperação, recompensas, replicação e expiração com limpeza validados.
- Testes anteriores: 2 e 4 clientes, permissões de remoção, estrelas independentes, ponte atravessável, galeria, reciclagem e recibos simulados.
- Compras reais e reconexão de perfil no servidor publicado não foram executadas nesta revisão.

## Monetização

| Produto | ID Roblox | Robux |
|---|---:|---:|
| 25 estrelas | 3750191124 | 29 |
| 100 estrelas | 3750191117 | 99 |
| 300 estrelas | 3750191121 | 249 |
| 1.500 moedas | 3750067311 | 49 |
| 5.000 moedas | 3750067316 | 149 |
| Pacote Aurora permanente | 2130823175 | 199 |
| Paleta Mineral | 2129699207 | 49 |
| Mochila Artista | 2132232996 | 79 |
| Galeria Expandida (36 projetos) | 2132371002 | 99 |
| Cartucho Duplo (+20 pigmentos e +8s) | 2130643276 | 129 |
| Kit Criativo (3 de cada consumível) | 3750107791 | 29 |
| Kit Mestre (10 de cada consumível) | 3750107793 | 79 |

### Auditoria da economia

As recompensas únicas das 18 fases somam 84.900 moedas, enquanto as 16 tintas não premium custam juntas 50.500 moedas e os sete acabamentos custam 96.250 moedas. Consumíveis são despesas repetíveis. O novo total teórico de estrelas ao concluir a campanha, descobrir todas as 65 estrelas e vencer cada circuito uma vez é 741 (432 + 65 + 244). Os melhores equipamentos equipáveis custam 1.340 estrelas e a coleção de equipamentos inteira 2.555. Os circuitos avançados foram rebalanceados de acordo com o percurso para incentivar a visita aos mundos seguintes. O Creator Dashboard registrava experiência privada, zero visitas e ausência de dados de monetização na auditoria; não é possível medir conversão ou receita real ainda.

Universe ID: `10792822679`. Place ID: `83164753714467`.

Os pacotes de moedas e estrelas são processados no servidor pela experiência publicada, com persistência via `UpdateAsync`. Os Game Passes são verificados no servidor pelo MarketplaceService. Os benefícios permanentes permanecem associados à conta Roblox, inclusive após renascimento. Os testes no Studio usam dados isolados. A classificação da experiência é Moderada devido à criação livre visível entre jogadores; a publicação continua privada.
