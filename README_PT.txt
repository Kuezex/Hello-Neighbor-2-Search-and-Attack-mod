HELLO NEIGHBOR 2 (BETA) - MODS
LEIA-ME: instalação e todos os comandos
======================================================================

Este instalador coloca no jogo o UE4SS v4.0.0 (o carregador de mods) e
exatamente os mesmos mods do jogo de onde ele foi gerado, com as mesmas
configurações.

Mods ligados:
  HiddenItemsMod ............ randomizer de itens, todas as casas abertas
                              e as IAs das casas te caçando
  DayNightMod ............... dia e noite (1 dia = 24 minutos), chuva e
                              tempestade com som
  GuestHunterMod ............ o Guest te caça de noite e na chuva
  ExtintorVoadorMod ......... o extintor normal; com ESPAÇO, voa como no
                              Alpha 1
  EstilingueMod ............. estilingue de verdade, moedas pelo mapa,
                              a loja do Ivan na casa da árvore, o
                              teletransportador, os bueiros (túneis
                              debaixo do mapa) e a lista de atalhos (M)
  PoliciaMod ................ nível de polícia com estrelas: Keith, a
                              Leslie na viatura e drones; arbustos para
                              se esconder
  ConsoleEnablerMod ......... libera o console do jogo
  CheatManagerEnablerMod .... libera as trapaças do console
  ConsoleCommandsMod ........ comandos extras no console
  BPModLoaderMod e
  BPML_GenericFunctions ..... carregam mods de Blueprint (não vem nenhum)
  Keybinds .................. atalhos das ferramentas do UE4SS

Vêm desligados (como no jogo original): SplitScreenMod e LineTraceMod.

Feito para o Hello Neighbor 2 Beta da Steam. Em outra versão do jogo
pode não funcionar.


1. INSTALAR
----------------------------------------------------------------------
 1) Feche o jogo.
 2) Abra "Instalador Mods HN2.exe".
    Se aparecer "O Windows protegeu o computador", clique em
    "Mais informações" e depois em "Executar assim mesmo" (o instalador
    não tem assinatura digital).
 3) O instalador procura o jogo sozinho na Steam. Confira a pasta, ex.:
      C:\Program Files (x86)\Steam\steamapps\common\Hello Neighbor 2 Beta
    Se ele não achar, clique em "Procurar..." e escolha essa pasta.
 4) Clique em "Instalar". Depois é só abrir o jogo pela Steam.

 Opções do instalador:
  - "Guardar uma cópia dos arquivos que forem substituídos" (vem ligada):
    o que for trocado vai para
    HelloNeighbor2\Binaries\Win64\HN2Mods_backup_<data>.
  - "Instalação limpa": tira o UE4SS e os mods que já estavam (vão para a
    pasta de backup) e instala do zero. O embaralhamento salvo do
    HiddenItemsMod recomeça.
  - Sem a "Instalação limpa" nada que já existe é apagado: o embaralhamento
    salvo e as barreiras que você tirou continuam.

 Instalação manual (sem o instalador): os arquivos ficam em
   ...\Hello Neighbor 2 Beta\HelloNeighbor2\Binaries\Win64\
      dwmapi.dll    (é ele que carrega o UE4SS)
      ue4ss\        (UE4SS, configurações e a pasta Mods)


2. DESINSTALAR
----------------------------------------------------------------------
 Abra o instalador e clique em "Desinstalar". O dwmapi.dll e a pasta
 ue4ss vão para Win64\HN2Mods_desinstalado_<data> (nada é apagado) e o
 jogo volta ao normal. Para pôr os mods de novo, clique em "Instalar".


3. TECLAS (DENTRO DO JOGO)
----------------------------------------------------------------------
 M (EstilingueMod) ... mostra na tela a lista de todos os atalhos abaixo,
                 explicados em inglês. M de novo fecha (dá para continuar
                 andando com a lista aberta).

 HiddenItemsMod
   F1 .......... liga/desliga a visão de itens: nome e distância de cada
                 item na tela, através das paredes
   Ctrl+F2 ..... devolve tudo ao lugar original e embaralha de novo.
                 Num jogo novo: comece, espere uns 10 segundos e aperte.
   Shift+F2 .... SOCORRO: tudo que você ainda não pegou volta para o
                 lugar original do jogo (use se um item ficar num lugar
                 impossível de alcançar)
   F8 .......... encostado numa barreira invisível: tira a barreira (fica
                 salva em barreiras.txt). Perto de uma porta: escreve no
                 log se ela está trancada, o que prende ela e quais
                 chaves você tem.
   (F1 e F8 funcionam também com Shift, Ctrl ou Alt)

 DayNightMod
   F5 .......... adianta 3 horas
   F6 .......... liga/desliga a chuva
   F7 .......... escreve no log a hora e o tempo (diagnóstico)
   (funcionam também com Shift ou Ctrl)

 GuestHunterMod
   F3 .......... liga/desliga o Guest (também com Shift, Ctrl ou Alt)

 ExtintorVoadorMod
   Extintor na mão + BOTÃO ESQUERDO do mouse
                 ... o extintor normal do jogo (espuma e som, sem voar)
   BOTÃO ESQUERDO + ESPAÇO (os dois segurados)
                 ... voa: o jato te lança para cima, para onde você olhar
                 (mirando para baixo sobe mais rápido)
   WASD no ar .. controla o voo
   Soltar o ESPAÇO ou o botão ... você cai devagar e sem se machucar
                 (por uns 12 s)
   F9 .......... liga/desliga o extintor voador
   (Só funciona com o extintor NA MÃO: guardado na bolsa, o botão
   esquerdo e o ESPAÇO não fazem nada.)

 EstilingueMod
   Encostar numa moeda ... pega a moeda (contador COINS no canto)
   E olhando para o Ivan (casa da árvore, das 8h às 18h)
                 ... abre a loja. No menu: clique no item ou aperte
                 1 = estilingue (10 moedas), 2 = 10 pedrinhas (5),
                 3 = martelo (20), 4 = tábua (5),
                 5 = teletransportador (50).
                 E (ou o botão CLOSE) fecha a loja.
   E ........... pega o estilingue do chão (é um item como qualquer outro:
                 vai para a bolsa com Tab e para a mão com 1-6 / rodinha)
   Segurar o BOTÃO ESQUERDO (com o estilingue na mão)
                 ... o personagem mira, a câmera dá zoom e o elástico
                 estica (quanto mais tempo, mais forte)
   Soltar o BOTÃO ESQUERDO ... atira a pedrinha
   Passar perto de uma pedrinha no chão ... pega de volta (+1)
   F4 .......... traz o seu estilingue para perto de você (se você já
                 comprou e ele sumiu, cria outro)
   Ctrl+F4 ..... +10 pedrinhas (trapaça)
   Shift+F4 .... +10 moedas (trapaça, para testar a loja)
   Botão direito: joga o estilingue longe, como qualquer item do jogo.
   BOTÃO ESQUERDO com o teletransportador na mão
                 ... abre a lista de casas: clique na casa ou aperte
                 1 = vizinho, 2 = Baker, 3 = prefeito,
                 4 = taxidermista, 5 = casa da árvore, 6 = celeiro.
                 E (ou o botão CLOSE) fecha a lista.
                 Teletransportador vermelho = recarregando (1 minuto
                 depois de cada uso): aí o botão esquerdo não abre a
                 lista, o botão só faz clique.
   E perto de uma tampa de bueiro na rua (aparece "[E] ENTER THE SEWER")
                 ... desce para os túneis debaixo do mapa
   E na escada, lá embaixo (aparece "[E] CLIMB UP - ..." com o lugar)
                 ... sobe na rua daquele bueiro
   M ........... mostra/esconde a lista de atalhos (em inglês)

 PoliciaMod
   Entrar num arbusto ... se esconde (aparece o olho verde no canto)
   Ctrl+F11 .... +1 estrela de polícia (teste)
   Shift+F11 ... zera a polícia (teste)
   Home ........ começa/termina a gravação de um trecho da rota da
                 viatura (aparece "REC" no alto da tela)
   Delete ...... apaga o último trecho gravado da rota

 Console (ConsoleEnablerMod)
   Tecla abaixo do Esc (~ ou ') ou F10 ... abre/fecha o console

 BPModLoaderMod
   Insert ...... recarrega os mods de Blueprint (pasta
                 HelloNeighbor2\Content\Paks\LogicMods, que vem vazia)

 Keybinds (ferramentas do UE4SS, para quem faz mods). Cuidado: travam o
 jogo por um tempo e criam arquivos grandes na pasta ue4ss.
   Ctrl+J ...... lista todos os objetos do jogo (UE4SS_ObjectDump.txt)
   Ctrl+H ...... gera os cabeçalhos C++ (pasta CXXHeaderDump)
   Ctrl+Num 9 .. gera cabeçalhos compatíveis com UHT
   Ctrl+Num 8 .. lista as malhas estáticas
   Ctrl+Num 7 .. lista todos os atores
   Ctrl+Num 6 .. gera o arquivo USMAP
   Ctrl+Num 5 .. gera o arquivo JMAP

 Mods desligados (para ligar: em ue4ss\Mods\mods.txt troque o 0 por 1)
   SplitScreenMod .. Ctrl+Y cria o jogador 2, Ctrl+U tira, Ctrl+I junta
                     os jogadores
   LineTraceMod .... F3 escreve no log o nome do que está na sua frente
                     (usa a mesma tecla do Guest)


4. COMANDOS DO CONSOLE
----------------------------------------------------------------------
 Abra o console, digite o comando e aperte Enter.

 Trapaças (liberadas pelo CheatManagerEnablerMod)
   ghost ............... voa e atravessa paredes
   fly ................. voa (sem atravessar paredes)
   walk ................ volta ao normal depois de ghost ou fly
   god ................. modo deus (sem dano)
   teleport ............ vai para o ponto onde você está mirando
   slomo 0.5 ........... câmera lenta (slomo 1 volta ao normal)
   playersonly ......... congela tudo menos você (de novo para voltar)
   changesize 2 ........ muda o seu tamanho (changesize 1 volta)
   destroytarget ....... apaga o que está na sua mira
   summon <classe> ..... cria um objeto na sua frente, ex.:
     summon /Game/HNMain/Blueprints/World/Mix/BP_Crowbar.BP_Crowbar_C
     summon /Game/HNMain/Blueprints/World/BP_Extinguisher.BP_Extingusher_C
     (se esse objeto já existe no mapa, basta o nome: summon BP_Crowbar_C)

 Comandos do UE4SS (ConsoleCommandsMod)
   summon <caminho completo> ............ carrega o objeto antes de criar
                                          (por isso o caminho completo
                                          funciona)
   set <objeto ou classe> <propriedade> <valor> ... muda um valor
   dump_object <objeto> ................. mostra as propriedades de um
                                          objeto (dump_object arquivo.txt
                                          <objeto> salva num arquivo)

 Comandos da Unreal que também funcionam, ex.:
   stat fps ............ mostra o FPS
   t.MaxFPS 144 ........ limita o FPS
 Alguns comandos da Unreal não funcionam na versão final do jogo.


5. O QUE CADA MOD FAZ
----------------------------------------------------------------------
 HiddenItemsMod (randomizer)
  - Todas as casas abertas desde o começo, com os puzzles: Bakery, Mayor,
    Mayor's Park, casa do Neighbor, Taxidermist e o museu (Hideout).
  - Os itens principais trocam de lugar entre si: chaves, alavancas,
    pé de cabra, tesouras, câmeras, troféus, extintores, bonecos e
    pedaços de foto. Cada item vai para o lugar original de outro.
  - Chave nunca vai para a casa do próprio cadeado nem para dentro de
    móvel trancado. Os itens do museu ficam no lugar (a parte final dele
    só abre no fim da história).
  - O embaralhamento fica salvo: começar um jogo novo NÃO embaralha de
    novo. Use Ctrl+F2 (ou apague ue4ss\Mods\HiddenItemsMod\randomizer2.txt
    com o jogo fechado).
  - As IAs das casas (Baker, Taxidermist, Skipper, Mayor, Neighbor...)
    aparecem e te perseguem.
  - Se o jogo devolver um item ao lugar original, o mod manda ele de
    volta para o lugar sorteado.
  - Se o seu boneco travar por mais de 8 segundos, o mod destrava.

 DayNightMod
  - Ciclo de 24 horas: 1 dia do jogo = 24 minutos de verdade (madrugada,
    manhã, tarde, entardecer e noite). A hora fica salva.
  - Chuva de vez em quando (às vezes tempestade com raios e trovões),
    com o som tocando dentro do jogo e mais baixo debaixo de telhado.

 GuestHunterMod
  - Traz o Guest (o da floresta) para o mapa principal. Ele sempre sabe
    onde você está e vem atrás de você (a IA do mod; a IA da floresta
    dele não funciona no mapa principal e fica desligada).
  - Corre com a corrida do próprio jogo, virado para onde anda.
  - Se ficar preso ou muito longe, reaparece atrás de você, só quando
    você não está olhando.
  - Se ele te pegar: animação de captura dele, tela escura e você volta
    para onde entrou no mapa.
  - A música de perigo e o batimento do coração tocam quando ele chega
    perto e param quando ele se afasta ou vai embora.
  - Escondido num arbusto (PoliciaMod), ele perde você de vista.
  - Com o DayNightMod, ele só aparece de noite ou na chuva e vai embora
    quando amanhece ou para de chover.
  - Uma pedrada de estilingue faz ele sumir na fumaça por 1 minuto.
  - Nos bueiros (EstilingueMod) ele não pega você: some e só volta um
    tempo depois que você sair.

 ExtintorVoadorMod
  - Só o botão esquerdo: o extintor normal do jogo (espuma e som), sem
    voar.
  - Botão esquerdo + ESPAÇO segurados: voa como no Hello Neighbor 2
    Alpha 1 (valores tirados do Alpha 1: força 500, controle extra no ar
    2, balanço instável para os lados). O jato do próprio jogo te lança
    para cima, para onde você estiver olhando (mirando para baixo sobe
    mais rápido; para cima, mais devagar), e te empurra um pouco para o
    lado contrário de onde você mira. No ar, WASD controla o voo.
    Soltou o ESPAÇO ou o botão: queda suave, sem dano.
  - Só funciona com o extintor na mão (guardado na bolsa, ou com a bolsa
    aberta, nada acontece).

 EstilingueMod
  - Economia: 20 moedas douradas (a moeda do próprio jogo) ficam
    flutuando e girando pelo mapa principal, em qualquer lugar: ruas,
    quintais e até em cima dos telhados. É só encostar para pegar. Cada
    moeda pega faz outra aparecer em outro lugar, longe de você. As suas
    moedas ficam salvas.
  - O HUD mostra as moedas (COINS) ao lado das pedrinhas (PEBBLES).
  - Loja do Ivan Torre: ele fica na casa da árvore em frente à casa
    principal (onde ficam o trenzinho e a tesoura) e olha para você.
    Aberta das 8h às 18h (hora do DayNightMod). Fora desse horário o Ivan
    não está lá e aparece "SHOP CLOSED". Olhe para o Ivan e aperte E (a
    loja só abre olhando para ele; aparece "[E] IVAN'S SHOP"):
      Estilingue ............... 10 moedas (vai direto para a sua mão)
      Pacote com 10 pedrinhas ... 5 moedas
      Martelo ................... 20 moedas (o da floresta)
      Tábua ..................... 5 moedas (a tábua do jogo; com o martelo
                                    dá para pregar)
      Teletransportador ......... 50 moedas (veja abaixo)
    Enquanto o menu está aberto você e a câmera ficam parados.
  - O estilingue é um item do jogo: pega com E, vai para a bolsa e para a
    mão como os outros. (Por baixo ele usa o item "lanterna", que não
    existe em nenhum mapa do jogo. Lanterna na mão de uma IA continua
    sendo lanterna.) Dentro da bolsa e ao trocar de item ele continua
    estilingue (não vira lanterna).
  - Teletransportador: caixa de metal azul com um botão vermelho e uma
    antena (modelo feito para o mod). É um item do jogo como o
    estilingue: pega com E, vai para a bolsa e para a mão. Com ele na
    mão, o botão esquerdo abre a lista de casas: do vizinho, do Baker,
    do prefeito, do taxidermista, a casa da árvore e o celeiro. A tela
    clareia e você aparece do lado de fora da casa escolhida, perto da
    porta (na casa da árvore, lá dentro, perto do Ivan).
    Depois de cada teletransporte ele precisa de 1 minuto para
    recarregar: enquanto isso ele fica vermelho (com o botão apagado) e
    não abre a lista. Quando volta a ficar azul, dá para usar de novo.
    Não aparece tempo na tela: a cor é o aviso. Ele não quebra e não
    some. O som do teletransporte é o audio\teleporter.mp3, tocado
    dentro do jogo. (Por baixo ele usa o binóculo do jogo; o binóculo
    que já existe no mapa continua binóculo.)
  - Jogo novo: começou um jogo novo pelo New Game do menu do jogo, as
    moedas, as pedrinhas, as compras e o teletransportador voltam a zero.
  - Munição: pedrinhas, compradas na loja. As pedrinhas atiradas ficam no
    chão até você passar perto e pegar de volta.
  - Pedrada no Guest: ele some numa nuvem de fumaça (com penas, corvos e
    som) e fica 1 minuto fora. Depois volta de onde sumiu.
  - Na tela fica só o HUD, em inglês: moedas e pedrinhas no canto, a mira
    e a barra de força quando você mira, o aviso da loja olhando para o
    Ivan, o menu da loja, a lista de casas do teletransportador, o [E]
    dos bueiros e a lista de atalhos (M). Nenhum aviso em texto.
  - A pedrinha atirada é maior e mais clara que a pedra do jogo e deixa um
    rastro, para dar para ver o tiro.
  - Usa coisas do próprio jogo: a pedra e a moeda do jogo, a pose de mira
    da pistola de gancho, sons (arremesso, impacto, pegar pedra, pegar
    moeda, caixa registradora, corvos) e efeitos (poeira, estilhaço de
    pedra, fumaça, penas, corvos).
  - O barulho do impacto chama a atenção das IAs, e acertar uma IA faz
    ela reagir como quando você joga um item nela.
  - Pedrada num drone da polícia (PoliciaMod) derruba o drone.
  - Bueiros: as 26 tampas de bueiro que existem nas ruas do mapa levam a
    túneis de tijolo bem abaixo do mapa (uns 690 m de túneis). Perto de
    uma tampa aparece "[E] ENTER THE SEWER": a tela escurece e você
    aparece na sala debaixo dela, olhando para a escada. Lá embaixo:
    corredores com calçada dos lados e um canal de água no meio,
    lâmpadas, uma sala com escada debaixo de cada tampa e, em cima de
    cada escada, uma placa dizendo onde ela sai (ex.: "NEAR THE BAKER'S
    HOUSE" ou "40 M FROM THE BARN"). Andando pelos túneis você chega aos
    outros bueiros; perto da escada, "[E] CLIMB UP" te leva para a rua
    daquele bueiro.
    Nos túneis a polícia e o Guest não pegam você (a polícia perde você
    de vista como no arbusto, o Guest some). Texturas do próprio jogo
    (tijolo, concreto e a água do jogo) e som de água e goteiras tocado
    dentro do jogo (audio\boeiro_ambiente.mp3). Os túneis ficam prontos
    alguns segundos depois que o mapa carrega. Se você cair para fora
    deles, o mod te põe de volta.
  - Lista de atalhos: a tecla M mostra todos os atalhos de todos os mods,
    explicados em inglês; M de novo fecha. Ela não trava o jogo.

 PoliciaMod
  - Ser pego por qualquer IA (Guest, IAs das casas, polícia) 3 vezes
    aumenta uma estrela de polícia (máximo 3). Só conta na sequência a
    captura que acontece até 5 minutos depois da anterior.
  - HUD em cima, à direita: as estrelas e, embaixo, as capturas da
    sequência (bolinhas vermelhas).
  - 1 estrela: o policial Keith Nielsen te persegue pelo mapa inteiro,
    dentro ou fora da área dele. Se ficar longe (e fora da sua visão),
    ele aparece atrás de você. Os policiais correm um pouco mais devagar
    que você (85% da sua corrida): correndo, você escapa.
  - 2 estrelas: a policial Leslie vem dirigindo a viatura só pelas ruas
    da rota gravada (veja abaixo): aparece num ponto da rota fora da sua
    visão e vai pelo caminho mais curto até o ponto da rota mais perto
    de você. A sirene de verdade da viatura toca só algumas vezes (quando
    ela aparece, quando chega perto e quando te vê). Quando te vê (ou
    chega perto), para, abre a porta, desce e corre atrás de você como o
    Keith: pelo chão, sem voar nem subir em telhado. Escondido num
    arbusto, ela faz a ronda pela rota.
    Se ela te pegar, os itens da sua bolsa são
    confiscados e vão para a casa do Keith (a casa em frente à casa da
    árvore).
  - 3 estrelas: 5 drones da polícia chegam de uma vez e voam atrás de
    você em qualquer altura, um pouco acima e espalhados em volta, com
    física de drone (aceleram, demoram para frear e virar) e um pouco
    mais lentos que você correndo: dá para fugir. Longe por 10 s, eles
    perdem você e vão embora (outros voltam depois). Atiram a cada 10 s
    cada um (faíscas avisam antes; som de shotgun) e o tiro te dá um
    empurrão. Só caem com pedrada de estilingue, e cada drone derrubado
    é substituído por outro em 3 s: eles nunca param de vir.
  - Para despistar: fique 6 minutos sem ser pego, ou entre num arbusto
    (agora dá para entrar em qualquer arbusto do mapa) e fique 10
    segundos lá. Escondido, as IAs perdem você de vista. Descer num
    bueiro (EstilingueMod) vale como arbusto: 10 s lá embaixo despista.
  - Rota da viatura: já vem uma rota gravada (uns 390 m de ruas). Para
    mudar ou aumentar: aperte Home, ande ou corra pelo meio da rua por
    onde a viatura deve passar e aperte Home de novo. Cada gravação é
    um trecho; onde dois trechos se cruzam vira cruzamento, e a ponta
    solta de um trecho é ligada em linha reta à rua da frente (até
    60 m, se não tiver nada no meio). Delete apaga o último trecho.
    Enquanto grava, a polícia fica parada. Sem rota (apague o arquivo
    rota_viatura.txt), ela vem pelo caminho do próprio jogo.


6. CONFIGURAR
----------------------------------------------------------------------
 Cada mod tem a parte "CONFIGURAÇÃO" no começo do arquivo
 ue4ss\Mods\<NomeDoMod>\Scripts\main.lua (abre no Bloco de Notas).
 Mude o valor, salve e abra o jogo de novo. Alguns exemplos:
   DayNightMod ......... DayMinutes = 24 (minutos de um dia),
                         RainChancePerHour, StormChance, RainVolume,
                         ThunderVolume
   GuestHunterMod ...... ChaseSpeed = 480 (velocidade), OnlyNightOrRain,
                         SpawnDelay, CatchCooldown, AwayAfterHit (s fora
                         depois da pedrada), TensionDist / MusicDist
                         (distância do batimento e da música)
   PoliciaMod .......... CatchesPerStar = 3, CatchWindow = 300 (s),
                         ClearAfter = 360 (s sem ser pego), HideToClear
                         = 10 (s no arbusto), Drones = 5, DronesMax = 5,
                         DroneFireEvery = 10, DronePush, DroneMaxSpeed,
                         DroneAccel, CarSpeed, ChaseSpeed, SirenTimes
                         = 3 e SirenSeconds = 5 (sirene), RouteGap
                         (ligação reta das pontas da rota), RouteGetOut
                         (distância em que ela desce da viatura)
   HiddenItemsMod ...... OpenAllHouses, SpawnHouseAIs, IncludeKeys,
                         SafeKeys, LateHouses
   ExtintorVoadorMod ... Power = 500 (força do jato, a do Alpha 1),
                         LiftUp (subida), Recoil (empurrão para trás),
                         FlyControl = 2 (controle no ar), SidePush
                         (balanço), JumpLaunch, MaxUpSpeed
   EstilingueMod ....... CoinCount = 20 (moedas no mapa), CoinSize
                         (tamanho), CoinSpin (giro), ShopOpenHour = 8,
                         ShopCloseHour = 18, PriceSlingshot = 10,
                         PricePebbles = 5, PackPebbles = 10, PriceHammer =
                         20, PricePlank = 5, ShopSpot (lugar
                         do Ivan), PullTime (tempo para puxar até o fim),
                         MinSpeed/MaxSpeed (força do tiro), ShotSize
                         (tamanho da pedrinha atirada), Trail (rastro),
                         ModelOffset/ModelRotation/ModelScale (se o
                         estilingue ficar torto na mão), HitReaction
                         (false se o jogo fechar ao acertar uma IA),
                         PriceTeleporter = 50, TeleRecharge = 60 (s de
                         recarga do teletransportador depois de cada
                         uso), TeleVolume = 1.0 (volume do som dele),
                         Houses (casas e portas da lista),
                         TeleScale/TeleYaw/TeleOffset (se o
                         teletransportador ficar torto na mão),
                         Sewers = true (false desliga os bueiros),
                         SewerReach = 140 (distância da tampa para o
                         [E]), SewerLight / SewerLightRange (força e
                         alcance das lâmpadas dos túneis), SewerVolume
                         = 0.7 (volume do som dos túneis)
 Para desligar um mod: em ue4ss\Mods\mods.txt troque o 1 por 0
 (ex.: GuestHunterMod : 0).


7. ARQUIVOS QUE OS MODS CRIAM ENQUANTO VOCÊ JOGA
----------------------------------------------------------------------
 (dentro de ...\HelloNeighbor2\Binaries\Win64\ue4ss)
   UE4SS.log .............................. tudo o que os mods fizeram
                                            e os erros
   Mods\HiddenItemsMod\randomizer2.txt .... o embaralhamento atual
   Mods\HiddenItemsMod\barreiras.txt ...... barreiras tiradas com F8
                                            (apague uma linha para a
                                            barreira voltar)
   Mods\HiddenItemsMod\door_report.txt e
   Mods\HiddenItemsMod\casas_report.txt ... relatórios para diagnóstico
   Mods\DayNightMod\daynight_state.txt .... hora e chuva salvas
   Mods\EstilingueMod\estado.txt ........... suas moedas, pedrinhas, o
                                            que você já comprou e a
                                            recarga do teletransportador
                                            (apague para recomeçar; num
                                            jogo novo zera sozinho)
   Mods\PoliciaMod\estado.txt .............. estrelas de polícia e
                                            capturas (apague para zerar)
   Mods\PoliciaMod\rota_viatura.txt ........ rota da viatura (Home
                                            grava; apague para gravar
                                            do zero)


8. PROBLEMAS
----------------------------------------------------------------------
 - O jogo não abre ou os mods não aparecem: veja o ue4ss\UE4SS.log.
   Teste desligando mods no mods.txt. Para voltar ao jogo normal, use
   "Desinstalar".
 - O antivírus apagou o dwmapi.dll: é o carregador do UE4SS e às vezes é
   confundido com vírus. Libere o arquivo no antivírus e instale de novo.
 - Um item ficou num lugar impossível e a história travou: Shift+F2.
 - Porta sem cadeado que não abre: chegue perto dela, aperte F8 e veja
   no UE4SS.log o que ainda prende a porta.
 - O Ivan não aparece na casa da árvore: confira se é entre 8h e 18h (F7
   do DayNightMod escreve a hora no log) e procure "Ivan" no UE4SS.log.
 - O teletransportador não abre a lista de casas ou não leva até a casa:
   procure "Teletransport" no UE4SS.log. Se ele estiver vermelho, está
   recarregando: espere 1 minuto.
 - Sem o som do teletransporte (tocam os sons do jogo no lugar): procure
   "som do teletransporte" e "teleporter.mp3" no UE4SS.log.
 - Bueiros: sem o [E] perto da tampa, túneis invisíveis ou escuros:
   procure "Bueiros" no UE4SS.log (os túneis ficam prontos alguns
   segundos depois que o mapa carrega). Para desligar só os bueiros:
   Sewers = false no main.lua do EstilingueMod.
 - A tecla M não mostra a lista de atalhos: procure "lista de atalhos"
   no UE4SS.log.
 - Polícia, viatura, drones ou arbustos estranhos: procure as linhas
   [PoliciaMod] no UE4SS.log. Para desligar só a polícia: PoliciaMod : 0
   no mods.txt.
 - Uma atualização do jogo pela Steam pode quebrar o UE4SS ou os mods.


9. CRÉDITOS
----------------------------------------------------------------------
 UE4SS v4.0.0 - https://github.com/UE4SS-RE/RE-UE4SS - licença MIT
   (arquivo ue4ss\LICENSE)
 Som do trovão: "Thunder 01.ogg", de Amuzujoe - licença CC BY-SA 4.0
   https://commons.wikimedia.org/wiki/File:Thunder_01.ogg
 Som da chuva: veja ue4ss\Mods\DayNightMod\audio\CREDITOS_SONS.txt
 Som do teletransporte: ue4ss\Mods\EstilingueMod\audio\teleporter.mp3
   (o som que você escolheu para o mod)
 Som dos bueiros: ue4ss\Mods\EstilingueMod\audio\boeiro_ambiente.mp3
   (feito para o mod: água correndo e goteiras com eco). Texturas dos
   túneis: as do próprio jogo (tijolo, concreto e água).
 Estilingue: modelo "Free Stylized Slingshot" (Sketchfab), convertido para
   o jogo pelo EstilingueMod (veja a licença e o autor na página do modelo)
 Ivan Torre: personagem de Hello Neighbor: Search and Rescue (modelo
   "ivan-torre-search-rescue"), convertido para o jogo pelo EstilingueMod
