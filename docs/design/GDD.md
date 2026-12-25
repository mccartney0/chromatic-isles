# Chromatic Isles — Game Design Document

**Estúdio:** Kelory Games <br>
**Referência do inventário:** 24/12/2026 · design vivo, não homologação <br>
**Gênero:** Sandbox cooperativo de pintura e construção 3D <br>
**Tecnologia/edição:** Roblox / Luau <br>
**Resumo:** [abrir resumo](RESUMO.md)

## 1. Visão de produto

Pinte no ar, construa pontes e rampas com amigos e use suas criações para atravessar ilhas.

**Pilar de experiência:** O gesto deve virar geometria compreensível; progressão amplia ferramentas sem tirar o prazer de desenhar livremente.

## 2. Fluxo do jogador

1. Escolher ferramenta.
2. desenhar ou construir.
3. atravessar ou cooperar.
4. completar prova.
5. abrir novas tintas, equipamentos ou mundos.

A sequência descreve a experiência-alvo. A base observada está na seção seguinte.

## 3. Sistemas, conteúdo e estado atual

Pintura 3D Auto/Livre, borracha e desfazer, pontes e rampas compartilhadas, campanha cooperativa, circuitos, provas de poder e renascimento.

## 4. Regras de resultado, progresso e feedback

Objetivos de prova não devem bloquear o sandbox; erros de desenho precisam poder ser corrigidos, especialmente em multiplayer.

Na primeira sessão, sinalizar o próximo objetivo antes de cobrar domínio; no resultado, distinguir o efeito da tentativa atual do que fica no perfil. Quando a edição não tiver perfil ou save demonstrado, não prometer continuidade.

## 5. Produção, UX e plataformas

Testar em Roblox Studio e variante controlada. Quando existir economia compartilhada, cliente apresenta estado e servidor confirma a transação; revisar reentrada e persistência sem tocar nos dados da experiência publicada.

O aceite de interface exige conferir texto e legibilidade, ícones com indicação além da cor, entrada suportada e retorno claro ao menu. Recursos de acessibilidade que não constam da base são propostas de QA, não recursos confirmados.

## 6. Roadmap inicial e critérios de aceite

1. **P0 — Fluxo principal:** executar a sequência da seção 2 a partir da entrada real; registrar build, plataforma, passos e ponto de falha. Usar resultado observável da seção 4 como aceite.
2. **P1 — Teste específico do projeto:** Testar dois clientes na mesma ponte, desfazer no escopo esperado e concluir uma prova com ferramentas combinadas; testar falha de salvamento em ambiente isolado.
3. **P2 — Preparar expansão ou distribuição:** só ampliar catálogo ou alvos após o P0/P1; manter parâmetros de balanceamento, dependências de rede e maturidade de plataforma separados da promessa pública.

## 7. Evidência e limites

- `chromatic-isles`: fora do catálogo DevHub consultado.

Capturas são evidência de telas, não de uma partida completa nem de homologação. Este documento não executa os testes listados. Código, catálogos e arquivos na revisão avaliada prevalecem sobre este levantamento.

## 8. Referências locais

- [chromatic-isles/README.md](../../README.md)
- [chromatic-isles/Catalog.lua](../../Catalog.lua)
- [chromatic-isles/Challenges.lua](../../Challenges.lua)
- [chromatic-isles/Profiles.lua](../../Profiles.lua)
- [chromatic-isles/Client.lua](../../Client.lua)
