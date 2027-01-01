# Estrada Life

Beta jogável em Godot 4.7.2, feita em GDScript e configurada para o renderizador Compatibility. Abra `project.godot` no Godot e pressione **F6** na cena `estrada/rodovia.tscn` ou **F5** para iniciar.

## Dirigir

- **W** acelera; **S** freia e, mantendo pressionado depois de parar, engata a ré; **A/D** viram.
- **C** alterna entre câmera externa e cabine. Arraste o mouse para olhar ao redor.
- **L** liga os faróis; **P** ou **Esc** pausa; **R** reinicia a entrega.
- **T** ou **SOCORRO** recupera o caminhão no último checkpoint seguro, sem reiniciar a entrega; **R** ou **REINICIAR** começa a viagem novamente.
- **PISCA** alterna as setas. No Android, use os botões na tela; aceleração, direção e freio aceitam toque simultâneo. Arraste uma área livre para girar a câmera.
- Leve o café até a área verde do armazém e pare o caminhão nela. A sinalização de freio mostra quando começar a reduzir.
- Cada entrega concluída paga R$ 500 e salva o saldo e a quantidade de entregas em `user://save.json`. Use Reiniciar para começar outra viagem com o saldo preservado.
- A entrega fica a 540 m da partida, dentro dos trechos novos da rodovia.

## O que esta beta já tem

- Caminhão low-poly de seis rodas com cabine, motorista simplificado, painel de velocidade/RPM/marcha, câmera de cabine e terceira pessoa.
- Aceleração, frenagem, direção, inclinação do chassi, balanço de suspensão visual, rotação das rodas, freio, faróis e setas.
- Ciclo de luz diurna, neblina leve, nuvens low-poly, vegetação, morros, estrada prolongada e um viaduto visual.
- Casas coloridas, postes e um ponto de apoio foram adicionados como cenas fixas editáveis no mapa 3D.
- Interface adaptada à janela, controles de toque ocultos no PC, mapa simples e entrega com reinício.
- `SaveManager` e `GameManager` já estão registrados como autoloads. A cena `pecas/entrega.tscn` inclui `ZonaEntrega` (Area3D) e seu `CollisionShape3D`; para alterar recompensa ou volume, edite essa cena. O caminhão é Node3D e a zona verifica sua posição usando o volume da caixa, sem depender de sinais de colisão.
- O minimapa é desenhado em 2D, sem câmera extra. Em `Rodovia > MapaHUD > Minimapa`, ajuste no Inspector os limites X/Z do mundo e a escala dos ícones; posições fora dos limites ficam na borda. A faixa representa a estrada reta atual e não gera o traçado automaticamente. O mapa é ocultado durante a pausa.
- A HUD e seus botões são criados ao iniciar a cena; `scripts/hud_controller.gd` recebe sinais do `GameManager` e apresenta um resumo de viagem. A carga começa com integridade de 100%; ainda não há danos ou falha automática. Uma HUD personalizada pode usar o script em um Control e definir no Inspector os caminhos opcionais de Labels, botões e `jogo_path` (o nó `Rodovia`). Os botões da HUD original já são conectados automaticamente.
- As rotas e marcadores estão em `Rodovia/Rotas`. Em cada rota, aponte `coleta`, `entrega` e a lista ordenada `checkpoints` para seus Marker3D; configure também `nome_rota` e `recompensa_base`. No nó `Rotas`, configure a lista `rotas` e `rota_inicial` (índice começa em zero). A Rota 2 é um percurso experimental na mesma pista; serra e lama ainda não foram construídas. A recuperação verifica o asfalto e colisores físicos; objetos somente visuais não bloqueiam a posição.
- O caminhão já contém `AudioCaminhao` com os quatro reprodutores opcionais. Consulte `assets/audio/README.md` para atribuir seus próprios sons. O pitch e volume do motor seguem a velocidade e o acelerador; a pausa interrompe a reprodução. O modelo atual não possui colisões físicas, portanto impactos reais dependem de integrar uma futura física ao controlador.
- Renderizador Compatibility para manter a beta leve e facilitar testes Web.

## Como testar

O teste automatizado cobre partida, alinhamento das ruas, conclusão de entrega e reinício em orientações diferentes:

```sh
godot --headless --fixed-fps 60 --script tests/mapa.gd
```

Para exportar Web, instale primeiro os modelos de exportação da mesma versão do Godot. Depois:

```sh
mkdir -p dist/web
godot --headless --export-release Web dist/web/index.html
python3 -m http.server 8080 --directory dist/web
```

Abra `http://localhost:8080`. Android ainda não tem preset APK nesta beta; para preparar depois, instale os templates Android e configure SDK/JDK em **Editor > Editor Settings > Export > Android**, então adicione um preset Android no painel **Projeto > Exportar**.

## Editar o mapa no Godot mobile

Abra `estrada/rodovia.tscn` na vista 3D. As cenas reutilizáveis ficam em `pecas/`: estradas (`reta.tscn`), árvores, terreno, morros, galpão, área de entrega e viaduto. Cada reta tem 40 m; duplique um nó de estrada e altere sua posição Z para estender o caminho. O caminhão aponta para −Z quando sua rotação Y é zero. Guarde uma cópia antes de sincronizar atualizações.

## Limitações atuais

Esta é uma beta visual e de condução simplificada: movimento, suspensão e inclinação são controlados por GDScript, sem corpos rígidos, suspensão por rodas ou colisões físicas com o cenário. O motorista é uma representação geométrica sem esqueleto ou animações; não há caminhada, tráfego, rampas dirigíveis, economia de combustível persistente nem áudio. O viaduto e as nuvens são elementos visuais. A pista e o destino podem ser editados no Godot para orientar a próxima etapa de física e mapa.
