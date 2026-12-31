# Grau Life • Beta 14

Simulador urbano em terceira e primeira pessoa, em GDScript para Godot **4.7.2 Standard**. A raiz do repositório já é a pasta do projeto. Importe `project.godot` no gerenciador, espere a importação e use F5. Escolha **Jogar** ou Enter. O modo individual dispensa plugins, login e serviços externos.

## Beta 14 • Equilíbrio

Em **Jogar → Pausa → Equilíbrio do grau**, escolha uma assistência para o passeio livre. O perfil fica gravado no dispositivo e só muda a física no próximo grau.

- **Escola** aproxima a moto de 54° e amortece a descida.
- **Rua** mantém o comportamento da Beta 13.1 e é o padrão.
- **Pro** reduz a correção a partir de 30°. Para baixar um pouco, arraste o dedo para baixo no botão Grau ou use E. Para puxar, arraste para cima ou use Q. Soltar Grau continua cortando a aceleração automática imediatamente.

O cronômetro de equilíbrio conta o tempo contínuo entre 49° e 59° com velocidade angular abaixo de 24°/s. Ao sair da faixa, a contagem recomeça. Depois do pouso, veja o maior intervalo, o pico de inclinação, a distância, os pontos e a classificação do impacto. A pausa exibe o último resultado da sessão. Uma estrela indica novo recorde local por perfil, a partir de meio segundo e somente com pouso. Escola de grau, Desafio da Avenida e salas utilizam Rua e não registram esses recordes.

Teste dos perfis com dados descartáveis em Linux via `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/balance.gd`.

## Beta 13 • Pátio Sul

**Começar a pé / Sul** abre a garagem em (−33, 0, 184), voltada para −Z. **Jogar** mantém a saída original de moto. A garagem nova faz parte do mundo aberto. As casas e a oficina de personalização continuam acessíveis pelos menus anteriores.

1. No pátio, pressione **G** ou toque em **Portão**. Saia em frente com W ou empurre o analógico para cima. A porta fecha após quatro segundos com a passagem livre. Para fechar antes, afaste-se um pouco da soleira e use G. Se houver alguém no vão, a porta volta a subir.
2. Pare e pressione **K** ou **Cap.** para tirar ou colocar o capacete. O perfil local guarda a escolha. Aproxime-se pela lateral da moto e use **F** ou **Moto**. Na volta, freie até parar antes de descer. **Shift** corre e **J** pula.
3. Use **C** ou o ícone da câmera. Arraste numa área vazia da tela para olhar em volta. Parado a pé, a câmera mantém o ângulo ao soltar e volta a acompanhar quando você anda. Também dá para girar durante a montagem. Em primeira pessoa sobre a moto, olhe para baixo para ver as pernas.
4. Segure **Espaço** ou **Grau**. O jogo acelera junto. Use **Q/E** ou arraste o botão de grau para transferir peso. **Z** ou **Trás** aciona o freio traseiro. Em curva com as duas rodas no chão, acima de 25,2 km/h, o freio traseiro aumenta o deslizamento. **M** comprime a suspensão.
5. Durante o grau, use **P** ou **Lista** e clique em uma das sete posturas. O jogo continua rodando. Para trocar, mantenha 32° a 70° e velocidade angular até 36°/s. O mínimo é 28,8 km/h, 32,4 km/h na cadeira e 36 km/h no surfe. Sentado pode ser selecionado para sair. **T** e **M + T** mantêm a troca rápida. Manobras fora da faixa são recusadas.
6. Após uma queda em passeio livre, espere a reação de dor. **F** ou **A pé** levanta o piloto. **R** recupera rapidamente na moto. Sem comando, o piloto começa a levantar após sete segundos de reação. No minimapa, a moto estacionada é rosa e a garagem do sul é amarela.

O jogo usa CharacterBody3D e integração de torque e suspensão no passo físico do Godot. Duas esferas acompanham os cubos das rodas. O chassi usa uma caixa aproximada que encurta ao empinar. Na queda, o piloto usa dez corpos rígidos ligados por juntas. A moto desliza separadamente com desaceleração e colisões, sem simulação livre de tombos em seis eixos. O portão é um AnimatableBody3D separado do GLB. As irregularidades da pista são amostradas nas lombadas conhecidas. O restante da malha não é uma superfície de suspensão arbitrária.

Para verificar o pátio no Linux, use `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/bairro.gd`. O teste usa toques simulados. Teste também em tela horizontal, com a opção Toque ativa e qualidade Equilibrada ou Leve. As provas e a escola conservam suas próprias regras de recuperação.

## Beta 12 • Piloto e primeira pessoa

- Em **Jogar**, pressione **C** ou toque na câmera. Arraste uma área livre da tela com o mouse ou outro dedo para olhar ao redor. Solte para centralizar. No surfe, as mãos soltam o guidão.
- Em **Pausa → Primeira pessoa**, escolha Rua, Esportiva ou Estável. Ajuste campo de visão, recuo, ângulo vertical, inclinação nas curvas e movimento do corpo. Para ver os ajustes na hora, pause já em primeira pessoa sobre a moto. A configuração fica no perfil local.
- Em **Garagem → Piloto**, escolha o tom de pele, abra ou feche a viseira e alterne entre rosto e corpo para combinar as cores das roupas.
- A postura usa uma mola amortecida com transferência de peso, resposta à suspensão e aos pousos. O esqueleto acompanha o guidão, o acelerador e os apoios. Nas quedas, corpos físicos ligados pelas articulações assumem o movimento. O painel da moto mostra velocidade, marcha e giro também no replay.
- Modelos originais construídos em GDScript. O detalhamento é local e os outros jogadores usam versões simplificadas. Os espelhos são decorativos.
- Teste específico em Linux com perfil temporário via `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/cockpit.gd`.

## Beta 11 • Escola de grau

Versão privada de testes. Abra **Escola de grau** no menu inicial. A pista de 200 m é separada da cidade e usa a moto e as peças da sua garagem. O limite de treino é 79,2 km/h. Não há trânsito nem consumo do aditivo. Os exercícios não pagam GL e não alteram os recordes da carreira ou das salas. O cronômetro da sala continua correndo se você estiver conectado.

| Aula | Objetivo | Como praticar |
|---|---|---|
| Primeiro grau | Levantar pelo menos 35° e pousar | Segure Grau ou Espaço até 35° e solte. |
| Equilíbrio | Manter 2 segundos contínuos de equilíbrio e pousar | Segure Grau. Mantenha a inclinação entre 49° e 59° com velocidade angular inferior a 24°/s. |
| Duas poses | Confirmar duas poses no mesmo grau e pousar | Estabilize sentado e depois toque em Pose ou aperte T. Cada pose precisa de 0,3 s entre 32° e 70°, a partir de 28,8 km/h. |
| Pouso de precisão | Tocar o chão entre as marcas de 60 e 90 m com impacto abaixo de 72% | Comece na largada e solte Grau na faixa laranja de 45 m. A zona verde marca o alvo. |

O boletim mostra a maior inclinação, o maior intervalo contínuo no ponto, poses, avanço longitudinal e intensidade do pouso. Use **R** para repetir, **Rever tentativa** para analisar um grau pousado com pelo menos 0,4 s ou **Todas as aulas** para escolher outro exercício. Cada objetivo concluído recebe uma marca no menu e fica salvo localmente junto do melhor tempo contínuo. Para sair, use **Pausa → Passeio livre** ou **Menu inicial**.

Em **Configurações → Diagnóstico**, ligue o painel para ver os FPS médios e o maior intervalo entre quadros na última janela de aproximadamente um segundo. Também aparecem os comandos de motor, freios e embreagem. O contador em Configurações acumula quadros acima de 50 ms durante a sessão enquanto o painel está ligado. Essas medidas ficam no dispositivo. O contador não inclui o tempo em menus. A preferência de exibição fica salva.

Para testar com perfil descartável, execute `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/school.gd`. A suíte cobre as quatro aulas com comandos simulados, boletim, replay, persistência, economia, queda, tentativa curta, limite lateral, retorno à cidade e diagnóstico. O desempenho em aparelho físico precisa ser medido separadamente.

## Beta 10 • Replay do grau

Faça um grau de pelo menos 0,4 segundo e pouse. Toque em **Rever** no aviso de pouso, pressione **V** enquanto pilota com as duas rodas no chão ou abra **Pausa → Rever último grau**. Também é possível abrir o replay pelo menu inicial na mesma sessão. Se cair na tentativa seguinte, o último pouso válido continua disponível.

- Arraste o dedo ou o mouse na linha do tempo para pausar e localizar um instante. Alterne entre câmera lateral, frontal e órbita. O botão de velocidade passa por 0,5×, 1× e 0,25×.
- A altura das barras indica o ângulo. Verde marca a faixa de 49° a 59° com variação abaixo de 24° por segundo. Laranja indica mais de 67°. O resumo informa duração, distância, pico e tempo equilibrado no grau completo.
- O replay guarda até 12 segundos de poses a 60 Hz, incluindo até 0,4 segundo após o pouso. Em manobras longas, apenas o trecho final aparece na linha do tempo. Fica em memória até fechar ou recarregar. A cena é uma reconstrução visual local sem áudio, tráfego ou oponentes. Não gera um arquivo de vídeo. A partida local pausa e os relógios do servidor seguem correndo.
- Em **Configurações → Imagem**, escolha Nítida (100%), Equilibrada (82%) ou Leve (66%, sem sombras e com menor distância de visão). A escala afeta a cena 3D e preserva a interface. O primeiro acesso em aparelhos detectados como táteis usa Equilibrada.
- A câmera suaviza as reações à suspensão e antecipa curvas. O piloto apoia o pé esquerdo ao parar e desloca o quadril ao levantar a roda traseira.

Para testar o replay com um perfil descartável, execute `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/replay.gd` na raiz do projeto. A suíte verifica a reprodução independente, busca, câmeras, retorno sem pagamento duplicado, recuperação do último pouso e níveis de qualidade.

## Nova Vista • Beta 09

No menu inicial, toque em **Missões → Nova Vista** para fazer uma entrega pelas vielas. O trajeto começa na Vila Sul, passa entre as casas e termina no encontro da quadra. Também dá para chegar pela rua que sai a leste do posto. A quadra é o círculo verde no minimapa.

- **Encontro** abre a prova em Missões ou ao parar de moto perto do centro da quadra. Em 16 segundos, passe por dois aros com a frente a pelo menos 32° e pare no terceiro com as duas rodas no chão. Na Vértice original, segure Grau até passar pelo segundo aro, solte e freie. A vitória paga 400 GL. O jogo salva o melhor tempo e o número de vitórias.
- Na **Garagem**, 950 GL compram a Brasa 900. A compra equipa a moto e libera a troca permanente. A pintura dos aros é independente. Em Piloto, personalize também calça e tênis.
- A massa combinada de piloto e moto afeta a resistência e o movimento das molas. Cada perfil tem curva de torque e amostra de escapamento sintetizada próprias. O som do veículo mais próximo varia com a distância e a aproximação.
- Os veículos respeitam os semáforos nos cruzamentos centrais dos circuitos. Eles estimam onde estarão em relação à moto nos próximos 1,6 segundos. Ainda podem ocorrer colisões. Pedestres são visuais e se afastam da rua quando o jogador se aproxima.
- No servidor incluído, entre em **Grupos**, selecione Vila, Centro ou Quadra, aguarde a identificação P1 a P6 e toque em Pilotar. Essas são salas independentes. Para ver o placar, volte ao menu inicial e abra Grupos. O servidor cronometra rodadas de 90 segundos e compara o maior tempo empinado com pouso de cada jogador. O resultado anterior aparece no início da rodada seguinte. Sair da sala remove seu tempo. Se a conexão cair, selecione a sala novamente. Hospedagem estática funciona somente para jogo individual.

### Verificação da Beta 09

Execute os scripts com perfis descartáveis. Em Linux use `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/vista.gd` para verificar compra, gravação, comandos da prova e decisões do trânsito. O teste de rotas inclui as quatro entregas. Com aiohttp instalado, rode `python3 -m unittest discover -s tests -p rounds.py` para checar o encerramento da rodada, quedas e a validação de dados. Para testar seis conexões, lotação, isolamento e pouso, rode `PYTHONPATH=. python3 tests/rooms.py`. O teste de dois clientes está descrito abaixo.

## Vila Sul

Em **Cidade → Partir • Vila Sul**, siga em frente entre as casas até a praça das motos. Também dá para chegar seguindo a avenida central para o sul. Estacione a menos de cinco metros das marcas laranja no minimapa e toque no nome do comércio ou aperte H. A oficina abre as peças, a concessionária abre o catálogo das três motos gratuitas e da Brasa 900 e Entregas abre os trabalhos. Essas opções retornam ao fluxo do menu. No posto, 10 GL compram 9% de força adicional por 90 segundos em movimento. O aditivo dura apenas na sessão e fica suspenso no Desafio da Avenida.

### Pilotagem avançada

- O câmbio automático tem seis marchas. As barras indicam a fração do limite de giro de cada modelo. A embreagem (X ou EMBR.) desacopla a aceleração. Segure antes de acelerar parado, solte em giro alto para sair mais forte. O corte reduz o giro e o volume do motor.
- Z ou TRÁS aciona só o freio traseiro. Dose por toques para corrigir o grau sem cancelar a aceleração automática.
- RL assistido. Acima de 33 km/h com as duas rodas no chão, segure freio e mola (S + M). Solte para baixar a traseira.
- Durante o grau estabilizado, segure Mola e toque Pose (M + T) para alternar Cadeira e Surfe. Toque Pose sem Mola para voltar ao ciclo básico.
- Raspão. Acima de 72° e 25,2 km/h aparecem faíscas e o bônus de 195 pontos por segundo. A queda ocorre a 79°, ou antes em uma curva rápida. O efeito usa o ângulo como aproximação de contato.

### Encontro por link • experimental

O modo individual funciona em hospedagem estática. Para salas, use o **projeto completo** e os arquivos Web extraídos em `exports/web/`. A partir da raiz do projeto, em Python 3.11 ou posterior, execute

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r server/requirements.txt
.venv/bin/python server/ride.py
```

Abra `http://127.0.0.1:8080/?sala=vila` em dois navegadores, toque Jogar e afaste uma moto da outra. Para uma rede local confiável, inicie com `HOST=0.0.0.0 PORT=8080 .venv/bin/python server/ride.py` e substitua 127.0.0.1 pelo IP local do servidor. Use o mesmo nome de sala, de 1 a 24 letras ASCII, números, hífen ou sublinhado. Sem parâmetro o jogo permanece individual. Em HTTPS o proxy precisa encaminhar WebSocket em /ride/.

Cada grupo aceita até seis conexões. O indicador mostra seu número, a ocupação e o melhor grau pousado entre os conectados. Posição, modelo, cor, roupa, pose, inclinação e recorde da sessão são enviados ao servidor. As motos remotas são visuais, sem colisão, ocultas quando coincidem no mesmo ponto, em pausa ou a pé. Trânsito, horário do dia e progresso continuam locais. O servidor mede o tempo da rodada com base na inclinação informada pelos clientes. O recorde da sessão é informado pelo cliente. Não há autenticação, proteção contra trapaça, servidor público ou classificação persistente. Use com pessoas de confiança.

Para testar a sala localmente use `PORT=8096 python3 server/ride.py` no ambiente com aiohttp e, em outro terminal, `godot --headless --script tests/group.gd`. Para testar pilotagem avançada, posto e acesso sul, use `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/stunts.gd`. Use perfis descartáveis para todos os testes.

## Pilotagem básica

Segure **Grau** para acelerar e empinar. Com o mesmo dedo, arraste para cima para puxar mais ou para baixo para baixar a frente. Volte ao centro para deixar a assistência equilibrar. Os comandos de pose e ajuste aparecem durante o grau. Para engatar a ré, pare, solte o freio e aperte novamente.

A resposta do motor e dos freios é gradual. Aderência lateral e inclinação limitam as curvas em velocidade. A roda dianteira gira livre no ar e o garfo comprime no pouso. O piloto acompanha o guidão, as curvas e a transferência de peso. A câmera antecipa a curva. A cidade original recebeu sinalização e prédios ao fundo.

## Carreira

O lobby é individual. Os créditos GL são virtuais e ficam no dispositivo com o progresso, os imóveis e as peças. Cada perfil recebe 250 GL iniciais. O painel de carreira abre Missões, Oficina e Casas.

- Pouse um grau de pelo menos cinco metros para ganhar entre 2 e 180 GL pela pontuação. Quedas e reinícios não pagam.
- Os bônus únicos são 150 GL por 30 m, 200 GL por três poses, 250 GL por 500 pontos e 150 GL pela primeira entrega. As três metas de manobras também exigem pouso e os cinco metros mínimos.
- Em Missões, escolha Reta (25 s, 140 GL), Bairro (42 s, 240 GL) ou Circuito (60 s, 360 GL). Todas começam na Vila Central. Siga os aros verdes na ordem e freie dentro do último com a frente no chão e velocidade abaixo de 3,6 km/h. O minimapa aponta o próximo aro. Queda, reinício, retorno ao menu ou tempo esgotado encerram a tentativa. É possível repetir as entregas.
- O saldo e os prêmios são gravados em user://life.cfg. O navegador pode limpar esse armazenamento. Não há sincronização entre aparelhos.

## Casas e oficina

A Vila Central é gratuita. A Casa Oeste custa 480 GL e o Loft Norte, 850 GL. Selecione o endereço ativo em Casas para mudar a saída de Jogar. Toque em Entrar em casa ou pare junto ao marcador na rua e use H. Caminhe pelo interior e use F ou Sair para partir de moto. H dentro da casa abre a garagem. Os três endereços usam a mesma planta mobiliada com cores e identificação próprias. A entrada é por transição.

As modificações são peças integradas ao jogo, compartilhadas pelas quatro motos. Na Oficina, tocar no preço compra e instala a peça. Depois é possível remover e reinstalar sem pagar novamente.

| Peça | GL | Efeito |
|---|---:|---|
| Injeção | 250 | +15% de força inicial |
| Freios | 180 | +22% de força de frenagem |
| Suspensão | 220 | +35% de amortecimento |
| Escape | 160 | Ponteira escura e motor mais grave |
| Neon | 120 | Iluminação turquesa sob o chassi |

A velocidade altera a resistência ao avanço. A aceleração longitudinal transfere a carga entre as molas dianteira e traseira. Esses efeitos complementam a física assistida do grau.

## Tela cheia e garagem

Na Web, toque em **Tela cheia** na borda direita para ampliar o jogo. Use o mesmo botão para sair. Se o navegador bloquear esse recurso em uma janela incorporada, abra a prévia diretamente em uma aba. A disponibilidade depende da API de tela cheia do navegador. No Godot para desktop o comando fica no menu inicial e na pausa.

Abra **Garagem** no menu inicial. A câmera gira ao redor da moto. Toque em Trocar moto para alternar entre Vértice 600 (velocidade final), Rua 250 (curvas mais ágeis) e Trilha 450 (aceleração mais forte). Toque em uma das amostras ou no botão Pintura para mudar carenagem e aros. A escolha é gravada imediatamente em user://life.cfg. Jogar inicia um passeio com a moto equipada. Para trocar durante uma sessão, use Pausa → Menu inicial → Garagem. Voltar ao menu encerra a tentativa atual.

As motos compartilham chassi, rodas, piloto e colisores. Os perfis são fictícios. As diferenças de direção e velocidade máxima se aplicam ao passeio livre, pois o desafio tem assistência de direção e velocidade limitada.

## Piloto e sequência de manobras

Em Garagem → Piloto, escolha uma das sete cores de capacete e uma das sete cores de jaqueta. A prévia gira com o piloto montado. As 49 combinações ficam disponíveis desde o início e o conjunto selecionado é salvo automaticamente.

Durante o grau, use **Pose** ou **T** para alternar entre Sentado, Em pé, Lateral, Uma mão e Asa (pernas abertas). Estabilize a frente entre 32° e 70° acima de 29 km/h. Mantenha cada pose por pelo menos 0,3 segundo nessa faixa. Os sete pontos sob o velocímetro acendem conforme você completa poses diferentes. Repetir uma pose mantém a sequência sem contar duas vezes. Pouse para receber o bônus de 100, 300, 600, 1.000, 1.500 ou 2.100 pontos por duas a sete poses. O recorde de poses com pouso aparece em Cidade.

## Trânsito

Dez carros e duas motos percorrem dois circuitos em sentidos opostos nas avenidas externas do passeio livre. O minimapa mostra os carros em laranja. Use Cidade → Trânsito para ligar ou desligar. O ajuste é salvo e o Desafio da Avenida sempre fica sem trânsito. Carros param quando encontram o jogador à frente. O impacto leva em conta a velocidade relativa e a direção do contato. Se um carro ocupar o último ponto de recuperação, o jogo volta à largada. A simulação usa uma rota fixa, sem ultrapassagens ou navegação por toda a cidade.

## Cidade e exploração

Durante o passeio livre procure as nove medalhas GL amarelas. Passe a até 2,6 m de cada uma com a roda dianteira levantada a 24° ou mais. Cada ponto conta uma vez e o progresso é salvo localmente. Encontre as nove para liberar a sétima pintura, Ouro, na garagem. O desafio da Avenida mantém a pontuação independente.

O menu **Cidade** mostra a posição do jogador, as medalhas pendentes e coletadas e a maior distância estimada em um grau concluído com pouso. Também permite escolher **Ciclo**, **Dia**, **Pôr do sol** ou **Noite**. O ciclo dura quatro minutos de jogo. Postes acendem e o farol ilumina a pista à noite. O horário selecionado fica salvo. A fase do ciclo reinicia ao recarregar o jogo.

## Desafio da Avenida

Escolha **Desafio da Avenida → Largar**. Acelere e levante a frente antes do primeiro arco. A velocidade tem limite de 68,4 km/h nesta prova. Use toques curtos na direção e solte para alinhar a moto. O ponto laranja no minimapa marca o próximo arco. R reinicia a tentativa. Para sair abra Pausa → Passeio livre.

Cada um dos cinco arcos vale até três estrelas. Passe entre os postes com a frente a pelo menos 24° para ganhar uma. Some outra se estiver entre 49° e 59° variando menos de 24° por segundo, e mais uma se usar qualquer pose diferente de Sentado. Depois do quinto arco solte Grau e freie para pousar antes do fim da pista. Uma queda ou ultrapassar a zona de pouso perde as estrelas da tentativa. O melhor resultado fica salvo no aparelho.

## Primeira volta

Use apenas **Grau** ou **Espaço**. Segure para acelerar e levantar a frente a partir de 10,8 km/h. Ao soltar, a aceleração automática termina imediatamente. O freio cancela o impulso e exige soltar Grau antes de tentar de novo. Gás ou W continuam disponíveis para acelerar normalmente. Alivie com E para mirar na marca de 54°. Q puxa mais e pode derrubar. A partir de 29 km/h, estabilize entre 32° e 70° e toque T para alternar entre as cinco poses. Evite curvas bruscas em ângulos altos. Soltar Grau baixa a frente. O multiplicador cresce com a estabilidade na faixa verde e com a dificuldade da pose. Pousar preserva todos os pontos. Uma queda ou interrupção corta pela metade o valor da sequência. A distância em metros é estimada pela velocidade. Após o impacto aguarde o piloto se encolher e pressione R quando indicado.

| PC | Ação |
|---|---|
| W / S | Acelerar e frear, recuar devagar parado, andar para frente e para trás a pé |
| A / D | Virar |
| Espaço, Q / E | Grau com aceleração automática, puxar / baixar |
| M / T | Comprimir suspensão / trocar manobra |
| F | Descer parado ou subir no chão a menos de 1,8 m da moto |
| Shift / J | Correr / pular a pé |
| R / C / Esc | Recuperar / câmera / pausa |

No celular use a tela horizontal. Em Configurações, habilite Toque se necessário. Escolha analógico ou setas, tamanho geral e **Posicionar botões**. Arraste e salve. Corre e Pulo reutilizam os lugares de Grau e Pose. Desative sombras em aparelhos lentos. A opção Motor liga e desliga o som sintetizado. O minimapa mantém o norte no topo. Os recordes e preferências usam `user://life.cfg`, sujeitos ao armazenamento do navegador. Não há ranking online.

## Web

Instale os templates oficiais da **mesma versão** no menu Editor. Use Projeto → Exportar → Web e gere `exports/web/index.html`. Pela linha de comando na raiz, com Godot no PATH:

```sh
godot --headless --editor --import
mkdir -p exports/web
godot --headless --export-release Web exports/web/index.html
cp CREDITS.md exports/web/
python3 -m http.server 8080 --directory exports/web
```

Abra http://localhost:8080 no navegador. Para o ZIP Web já gerado, extraia e execute o servidor dentro da pasta extraída sem o argumento --directory. Publique todos os arquivos juntos em hospedagem estática HTTPS com WebGL 2, WebAssembly e MIME application/wasm. Abrir pelo sistema de arquivos não funciona. O preset usa Compatibility sem threads, sem extensões nativas e sem exigência de isolamento de origem para threads. Mantenha CREDITS.md acessível. O Git ignora caches e builds. Para GitHub use o ZIP do projeto descompactado.

## Android futuro

Use os templates da mesma versão e siga a [documentação Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) para instalar o OpenJDK 17 e Android SDK com platform-tools, plataforma, build-tools, NDK e CMake nas versões indicadas pelo Godot. Aponte Java SDK Path e Android SDK Path nas configurações do editor. Adicione o preset Android, defina um identificador de pacote próprio, selecione arm64-v8a e APK de depuração. Preserve Compatibility e a orientação horizontal. Exporte para exports/ e instale com `adb install -r exports/GrauLife.apk`. Teste temperatura, FPS, multitoque, pausa e armazenamento em hardware. Para distribuição configure assinatura de release com chave privada fora do Git. Nenhum APK foi gerado nesta beta.

## Estrutura e ajustes

- `scenes/main.tscn` monta o jogo em tempo de execução. A cena vazia no editor é esperada. Use F5.
- `scripts/game.gd` coordena estados, câmera e física a 60 Hz. O inspetor do nó raiz expõe velocidade em m/s, queda em graus, impacto normal, amplitude do molejo, rigidez e amortecimento. Altere as teclas no Mapa de Entrada.
- `scripts/art.gd` constrói a moto original com rodas de raio 32 cm e distância entre eixos de 1,46 m. `rider.gd` usa dez ossos, poses procedurais e corpos rígidos unidos por juntas na queda.
- `scripts/city.gd` e `lots.gd` usam o GLB de Riyan com uma malha, 21.631 triângulos, material único e atlas 2048 × 1024. Y aponta para cima. Ruas em X/Z = −66, 0 e 66 m, pista de 13,2 m. Largada em (2,7 m, 0,015 m, 96 m), rumo a −Z. Lombadas em Z = ±33 m na via central. Caixas aproximadas por lote e calçada substituem colisão por triângulo. Faixas e lombadas usam MultiMesh.
- `scripts/avenue.gd` controla os arcos e placar. `scripts/motor.gd` gera pulsos de escape com rotação e trocas simuladas.
- `scripts/hud.gd` desenha menus, indicadores e minimapa sem segunda câmera. Consulte [créditos](CREDITS.md).

## Validação

Após importar, execute `godot --headless --fixed-fps 60 --script tests/smoke.gd` com perfil de teste, pois jogar a sequência grava recordes. Em Linux use um perfil temporário com `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/smoke.gd`. O teste também altera a carreira, os imóveis, as pinturas e medalhas. Use um perfil novo e descartável. Verifique o código de saída, as 96 linhas PASS e ausência de erros.

Para repetir os testes de dinâmica use `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/handling.gd`. São 15 verificações, incluindo os sentidos do trânsito, aceleração, curva, ajuste por toque, roda livre, pouso, suspensão e ré. A lógica de pilotagem está em `scripts/dynamics.gd`.

Executado no Godot 4.7.2 em Linux: importação, execução da cena, 96 verificações de spawn, câmeras, molejo, descer, deslocamento a pé, pulo, montar, dois toques simulados, deslocamento do minimapa, rodas, cinco poses, freio/pontos, curva, lombada, ragdoll, repouso, recuperação, travessia central e impacto, segunda recuperação e pausa. A Beta 06 inclui 21 verificações de pagamentos, peças, saldo, imóveis, interiores e entregas. Além das 96 verificações, o teste de direção percorre Reta, Bairro, Circuito e Nova Vista com aceleração, curvas e frenagem simuladas, com trânsito desativado. Para reproduzir em Linux use `XDG_DATA_HOME=$(mktemp -d) godot --headless --fixed-fps 60 --script tests/routes.gd`. A Beta 05 acrescenta 15 verificações da personalização, das novas poses, das sequências e do trânsito, incluindo colisão com carro e recuperação. A Beta 04 adiciona 22 verificações de comando único, soltura e frenagem, iluminação, posições das nove medalhas, progresso, recorde de distância e desbloqueio da pintura. Seis verificações cobrem a garagem, troca de modelos, cores, gravação e retorno ao jogo. Nove verificações cobrem a distância, os controles, a tela da prova, os arcos e dados da amostra de áudio, slalom e multiplicador, pouso e recorde, reinício, passagem sem grau, queda e volta ao passeio livre. Na Beta 07 houve exportação release e teste visual no Chromium com WebGL 2 por software, menu e controles por toque simulado. Não medimos desempenho real em celular, não testamos APK nem todas as esquinas, poses e combinações de tela.

Física assistida com corpo cinemático, suspensão visual de duas molas e altura analítica das lombadas. O colisor permanece estável durante o grau. O piloto é estilizado e as juntas simplificadas podem produzir interseções nas transições. O retorno após a reação reposiciona no último trecho seguro. Colisores conservadores podem bloquear partes livres dos lotes. O mapa é esquemático. A conversão do material pelo importador pode alterar o brilho original.
