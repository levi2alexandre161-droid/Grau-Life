# Estrada Life

Beta jogável em Godot 4.7.2, feita em GDScript e configurada para o renderizador Compatibility. Abra `project.godot` no Godot e pressione **F6** na cena `estrada/rodovia.tscn` ou **F5** para iniciar.

## Dirigir

- **W** acelera; **S** freia e, mantendo pressionado depois de parar, engata a ré; **A/D** viram.
- **C** alterna entre câmera externa e cabine. Arraste o mouse para olhar ao redor.
- **L** liga os faróis; **P** ou **Esc** pausa; **R** reinicia a entrega.
- **H** no PC ou o botão **CÉU** no celular alterna o ciclo automático e as condições fixas de dia, fim de tarde e noite. À noite os faróis também acendem automaticamente.
- **T** ou **SOCORRO** recupera o caminhão no último checkpoint seguro, sem reiniciar a entrega; **R** ou **REINICIAR** começa a viagem novamente.
- **PISCA** alterna as setas. No Android, use os botões na tela; aceleração, direção e freio aceitam toque simultâneo. Arraste uma área livre para girar a câmera.
- Leve o café até a área verde do armazém e pare o caminhão nela. A sinalização de freio mostra quando começar a reduzir.
- Cada entrega concluída paga R$ 500 e salva o saldo e a quantidade de entregas em `user://save.json`. Use Reiniciar para começar outra viagem com o saldo preservado.
- O posto fica à direita, perto do começo da rodovia. Pare ao lado da bomba: após uma breve espera o combustível sobe gradualmente até 100%, sem custo nesta versão. O aviso desaparece ao sair da área; o consumo atual é bem lento.
- A entrega fica a 540 m da partida, dentro dos trechos novos da rodovia.

## O que esta beta já tem

- Cavalo mecânico e carreta low-poly separados, com articulação calculada por script, cabine, motorista simplificado, painel de velocidade/RPM/marcha e câmeras de cabine e terceira pessoa.
- Aceleração, frenagem, direção, inclinação do chassi, balanço de suspensão visual, rotação das rodas, freio, faróis e setas.
- A cabine tem balanço, resposta visual à aceleração/frenagem e vibração leve em marcha lenta. Os pivôs dianteiros viram separadamente do giro das rodas; a animação congela durante a pausa.
- Na primeira pessoa, `CabinInterior` constrói painel, volante, colunas e bancos com formas simples; o volante acompanha a direção. Em terceira pessoa, o interior fica oculto.
- Ciclo de luz diurna, neblina leve, nuvens low-poly, vegetação, morros, estrada prolongada e um viaduto visual. O jogo inicia no fim de tarde e o botão CÉU continua alternando os modos.
- `Rodovia/CenarioEstrada` gera faixas, acostamentos, postes, árvores e arbustos em lotes MultiMesh por setor, com descarte por distância. As luzes dos postes são detalhes emissivos e não adicionam fontes de luz dinâmica. As peças decorativas não têm colisão.
- Em `Rodovia/Atmosfera`, ajuste no Inspector as cores dos três céus, densidade da névoa, intensidade da luz, distância das sombras e condição inicial. A névoa usa o recurso comum do WorldEnvironment e não usa volumetria.
- Casas coloridas, postes e um ponto de apoio foram adicionados como cenas fixas editáveis no mapa 3D.
- Interface adaptada à janela, controles de toque ocultos no PC, mapa simples e entrega com reinício.
- `SaveManager` e `GameManager` já estão registrados como autoloads. A cena `pecas/entrega.tscn` inclui `ZonaEntrega` (Area3D) e seu `CollisionShape3D`; para alterar recompensa ou volume, edite essa cena. O caminhão é Node3D e a zona verifica sua posição usando o volume da caixa, sem depender de sinais de colisão.
- O minimapa é desenhado em 2D, sem câmera extra. Em `Rodovia > MapaHUD > Minimapa`, ajuste no Inspector os limites X/Z do mundo e a escala dos ícones; posições fora dos limites ficam na borda. Ele desenha os centros das peças do grupo `asfalto` e é ocultado durante a pausa.
- A HUD e seus botões são criados ao iniciar a cena; `scripts/hud_controller.gd` recebe sinais do `GameManager` e apresenta um resumo de viagem. A carga começa com integridade de 100%; ainda não há danos ou falha automática. Uma HUD personalizada pode usar o script em um Control e definir no Inspector os caminhos opcionais de Labels, botões e `jogo_path` (o nó `Rodovia`). Os botões da HUD original já são conectados automaticamente.
- As rotas e marcadores estão em `Rodovia/Rotas`. Em cada rota, aponte `coleta`, `entrega` e a lista ordenada `checkpoints` para seus Marker3D; configure também `nome_rota` e `recompensa_base`. No nó `Rotas`, configure a lista `rotas` e `rota_inicial` (índice começa em zero). A Rota 2 é um percurso experimental na mesma pista; serra e lama ainda não foram construídas. A recuperação verifica o asfalto e colisores físicos; objetos somente visuais não bloqueiam a posição.
- O caminhão contém `AudioCaminhao` com quatro sons provisórios sintetizados e já conectados. Consulte `assets/audio/README.md` para substituí-los. O pitch e volume do motor seguem a velocidade e o acelerador; a pausa interrompe a reprodução. O modelo atual não possui colisões físicas, portanto impactos reais dependem de integrar uma futura física ao controlador.
- `PostoCombustivel/ZonaAbastecimento` usa um volume BoxShape3D para verificar a posição do caminhão, que ainda é Node3D. Na cena `pecas/posto_combustivel.tscn` é possível ajustar a caixa, o tempo de espera e a taxa. O sinal `reabastecimento_solicitado` oferece um gancho para outros sistemas de combustível.
- Renderizador Compatibility para manter a beta leve e facilitar testes Web.

## Como testar

O teste automatizado cobre partida, alinhamento das ruas, conclusão de entrega e reinício em orientações diferentes:

```sh
godot --headless --fixed-fps 60 --script tests/mapa.gd
godot --headless --script tests/estrada_modular.gd
godot --headless --script tests/atmosfera.gd
godot --headless --script tests/posto.gd
godot --headless --script tests/carreta.gd
godot --headless --script tests/visual_caminhao.gd
godot --headless --script tests/cabine.gd
godot --headless --script tests/cenario.gd
```

Para exportar Web, instale primeiro os modelos de exportação da mesma versão do Godot. Depois:

```sh
mkdir -p dist/web
godot --headless --export-release Web dist/web/index.html
python3 -m http.server 8080 --directory dist/web
```

Abra `http://localhost:8080`. Android ainda não tem preset APK nesta beta; para preparar depois, instale os templates Android e configure SDK/JDK em **Editor > Editor Settings > Export > Android**, então adicione um preset Android no painel **Projeto > Exportar**.

## Editar o mapa no Godot mobile

Abra `estrada/rodovia.tscn` na vista 3D. A extensão já está em `Rodovia/Estradas/Extensao`, depois de Trecho19. Duplique um `Segmento` ou instancie `pecas/trecho_modular.tscn` como filho de `Extensao`; rotacione em Y para curva ou em X para subida/descida. Os segmentos são organizados na ordem da árvore: selecione `Extensao` e pressione **Alinhar segmentos** no Inspector, depois salve a cena. O nó `Extensao` marca o ponto inicial do percurso; cada peça tem 40 m, acostamento, conectores e piso estático na camada 4. Adicione placas instanciando `pecas/placa.tscn`. Para outras extensões, crie um Node3D, anexe `scripts/road_layout_helper.gd` e coloque suas peças sob ele. Ajuste os limites do minimapa quando necessário. Guarde uma cópia antes de sincronizar atualizações.

O cavalo `Caminhao` e a instância `Carreta` são irmãos sob `Rodovia`, evitando que a carreta herde a rotação do cavalo. Na cena `pecas/carreta.tscn`, edite o baú e as rodas em relação à origem; no Inspector de `Carreta` ajuste `engate_pos` (local ao cavalo), `pino_rei_pos` (local à carreta), `distancia_engate`, `angulo_max_graus` e `suavizacao_articulacao`. O script de `Rodovia` liga ambos ao iniciar e realinha ao reiniciar ou usar SOCORRO. Se trocar o modelo, alinhe o pino na frente do baú e o engate atrás da cabine.

Em `pecas/caminhao.tscn`, o nó `AnimacaoVisual` usa `scripts/truck_visual_feel.gd` para ajustar os limites da inclinação, vibração e rodas no Inspector. `visual_cabine` aponta para `VisualCavalo`; `eixos_dianteiros` para `VisualCavalo/Eixo0` e `VisualCavalo/Eixo3`; `rodas_giro` para `Giro` em cada um dos quatro eixos e para `Rodovia/Carreta/Roda0` a `Roda3`. Os caminhos da carreta são resolvidos quando a cena principal está aberta; sem carreta, são ignorados. A câmera de cabine é vinculada ao mesmo visual.

O nó `VisualCavalo/CabinInterior` já existe em `pecas/caminhao.tscn`. Selecione-o para ajustar `offset_posicao`, `escala_interior`, o ângulo e a suavização do volante. As peças internas são criadas ao iniciar o jogo e aparecem apenas na visão de primeira pessoa; no editor, o nó e suas propriedades ficam disponíveis, mas as malhas não são criadas até executar.

`CenarioEstrada` já está na cena principal. Seu Inspector permite alterar espaçamentos, distância de visão, tamanho dos setores, cores, brilho dos postes e zonas de exclusão; as alterações de configuração são aplicadas na próxima execução ou chamando `reconstruir()`. O sistema usa os trechos visíveis no grupo `asfalto` e não altera o piso, a colisão ou os marcadores. Desmarque `ativo` ou esconda o nó para restaurar as faixas e acostamentos originais. Se mover ou acrescentar trechos durante o jogo, chame `reconstruir()` para reposicionar os lotes. Os elementos são gerados ao executar e não aparecem como nós editáveis no editor. `Atmosfera` continua responsável pelas cores do céu, névoa, sol e pelo botão CÉU; ele não é substituído pelo cenário.

## Limitações atuais

Esta é uma beta de condução simplificada: cavalo e carreta são Node3D, não corpos físicos; a articulação e o limite de ângulo não verificam colisões com obstáculos. O cavalo acompanha a altura da pista; a carreta segue a altura do engate sem suspensão ou contato independente das rodas, podendo haver interseções em rampas. Os pisos possuem StaticBody3D para futuros corpos físicos; as emendas precisam de teste com o veículo físico que vier a ser adotado. Objetos como o viaduto são visuais. O motorista é geométrico; não há caminhada, tráfego nem economia de combustível persistente.
