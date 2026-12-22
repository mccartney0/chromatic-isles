# Chromatic Isles

Sandbox multiplayer de pintura e construção 3D no Roblox. Desenvolvido para a Kelory Games.

## Abrir e jogar

- Abra `Chromatic Isles.rbxl` no Roblox Studio para editar o mapa e testar o jogo completo.
- Use o modo **Play** para testar individualmente ou **Server and Clients** para multiplayer.
- Arraste no cenário para pintar ou criar objetos. Use as teclas 1 a 6, ou os botões da interface, para selecionar ferramentas. Z desfaz o último desenho e X alterna a borracha.
- A experiência privada encontra-se em [Chromatic Isles](https://www.roblox.com/games/83164753714467/Chromatic-Isles).

## Sistemas

- Pintura, estruturas, rampas, pontes, esculturas físicas e trampolins.
- Oito fases progressivas cooperativas, 32 estrelas e 33 marcas, missões, XP, níveis, tintas, pincéis, moedas e galeria pessoal.
- Criações replicadas no servidor com controle de propriedade e limites de tamanho, distância e quantidade.
- Reciclagem de criações, salvamento de perfis e processamento de pagamentos com reconciliação de recibos.

## Campanha cooperativa

A campanha percorre oito regiões: Ateliê, Bosque Prisma, Costa Coral, Jardim Celeste, Observatório, Arquipélago Esmeralda, Montanhas Rubi e Cidadela Cromática. As três últimas ampliam a exploração com cadeias de ilhas, terraços e desafios que combinam ferramentas. As marcas concluídas são compartilhadas no servidor. Cada jogador contribui com pelo menos uma marca e recolhe suas próprias estrelas para receber a recompensa e desbloquear a próxima fase. Jogadores avançados podem retornar às fases anteriores para ajudar amigos.

O pigmento é consumido ao criar e se recupera gradualmente. Cada nível concede automaticamente +3 de capacidade, +0,15 de regeneração por segundo e +1 segundo de duração (até o nível 25). Os ganhos maiores vêm dos equipamentos permanentes comprados com moedas. As estruturas começam em 55 segundos e tornam-se mais duráveis; tinta começa em 24 segundos. O aviso visual aparece nos oito segundos finais. O menu Fases permite viajar aos checkpoints desbloqueados; a queda de uma ilha devolve o jogador ao checkpoint.

## Equipamentos e treinamento

- Rastros equipáveis aumentam a capacidade de pigmento de +12 a +60 e deixam um efeito visual.
- Auras equipáveis aumentam a duração das formas de +5 a +25 segundos e aparecem para os demais jogadores.
- As quatro esteiras no Ateliê dão XP e recarga adicional enquanto o jogador permanece sobre a plataforma. Há quatro níveis de treino, de 2 a 9 XP a cada cinco segundos.
- O jogador compra e equipa itens no menu Melhorias; os equipamentos são salvos no perfil. É possível combinar uma aura, um rastro, um pincel e uma esteira.
- O servidor valida nível, preço, saldo, propriedade e presença física no equipamento de treino.

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| `Chromatic Isles.rbxl` | Cópia completa exportada do Studio, incluindo modelos 3D. |
| `Server.lua` | Jogabilidade e economia autoritativas. |
| `Client.lua` | Interface, desenho e interações locais. |
| `Profiles.lua` | Persistência, bloqueio de sessão e recibos. |
| `Catalog.lua` | Ferramentas, preços e progressão. |
| `BuildWorld.lua`, `BuildUI.lua`, `BuildStages.lua`, `BuildTraining.lua` | Geradores usados na construção inicial. |
| `*.glb`, `BlenderAssets.json` | Modelos originais e referência dos meshes importados no Roblox. |

## Validação da revisão 14

- Publicação privada confirmada no histórico do Creator Hub.
- Revisão 14: dois clientes testaram compra e propriedade, saldo insuficiente, efeitos replicados, treino independente, redução de bônus de nível, saída da esteira e compra idempotente.
- Revisão 12: quatro clientes simultâneos, 33 marcas, oito fases, bônus de XP e pincel, cooperação, recompensas, replicação e expiração com limpeza validados.
- Testes anteriores: 2 e 4 clientes, permissões de remoção, estrelas independentes, ponte atravessável, galeria, reciclagem e recibos simulados.
- Compras reais e reconexão de perfil no servidor publicado não foram executadas nesta revisão.

## Monetização

| Produto | ID Roblox | Robux |
|---|---:|---:|
| 1.500 moedas | 3750067311 | 49 |
| 5.000 moedas | 3750067316 | 149 |
| Pacote Aurora permanente | 2130823175 | 199 |

Universe ID: `10792822679`. Place ID: `83164753714467`.

As compras são processadas no servidor pela experiência publicada, com persistência via `UpdateAsync`. Os testes no Studio usam dados isolados. A classificação da experiência é Moderada devido à criação livre visível entre jogadores; a publicação continua privada.






