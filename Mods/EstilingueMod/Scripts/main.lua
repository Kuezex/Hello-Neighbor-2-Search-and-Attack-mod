--[[
    EstilingueMod - Hello Neighbor 2 (UE4SS)

    ESTILINGUE (modelo "Free Stylized Slingshot", convertido para dentro do jogo pelo próprio mod)
    - É um item de verdade do jogo: pega com E, vai para a bolsa (Tab) e para a mão como qualquer item.
      (Por baixo ele usa o item "lanterna" do jogo, que não aparece em nenhum mapa: toda lanterna vira
      estilingue, menos as que estão na mão das IAs.)
    - Segure o BOTÃO ESQUERDO para puxar o elástico (quanto mais tempo, mais forte) e SOLTE para atirar.
    - O personagem levanta o braço e mira (pose de mira do próprio jogo), a câmera dá zoom, aparece a
      mira e a barra de força, o elástico estica de verdade e volta com tudo quando você solta.
    - Na tela só fica o HUD (em inglês): munição, mira e barra de força. Nenhum aviso em texto.
    - Munição: pedrinhas (contador no canto da tela). As pedrinhas atiradas ficam no chão: passe perto
      para pegar de volta. Mais pedrinhas: na loja do Ivan.
    - Efeitos do próprio jogo: poeira, estilhaços de pedra no impacto, sons de arremesso, de impacto e
      de pegar pedra. O barulho do impacto chama a atenção das IAs e acertar uma IA faz ela reagir.
    - F4: traz o seu estilingue para perto de você (se você já comprou e ele sumiu, cria outro).
    - Ctrl+F4: +10 pedrinhas. Shift+F4: +10 moedas (para testar a loja).

    ECONOMIA
    - 20 moedas douradas (a moeda do próprio jogo) flutuam girando pelo mapa, até em cima dos telhados.
      Encostou, pegou. Cada moeda pega faz outra aparecer em outro lugar. Contador no HUD.
    - Loja do Ivan Torre na casa da árvore (onde ficam o trenzinho e a tesoura), aberta das 8h às 18h.
      Olhe para o Ivan e aperte E: menu de compras (clique com o mouse ou aperte 1 a 5; E fecha).
      Estilingue: 10 moedas. Pacote com 10 pedrinhas: 5 moedas. Martelo (o da floresta): 20.
      Tábua: 5. Teletransportador: 50.
    - TELETRANSPORTADOR: item de verdade do jogo (pega, bolsa, mão). Na mão, BOTÃO ESQUERDO abre a
      lista de casas (vizinho, Baker, prefeito, taxidermista, casa da árvore, celeiro): escolha e você
      aparece do lado de fora, perto da porta. Depois de cada uso ele recarrega por 1 minuto: fica
      vermelho e não abre a lista; volta a ficar azul quando dá para usar. Som: audio\teleporter.mp3
      (tocado dentro do jogo). Por baixo ele usa o binóculo do jogo (o binóculo que já existe no mapa
      continua binóculo).
    - Jogo novo (New Game no menu do jogo): moedas, pedrinhas, compras e o teletransportador zeram.
    - Pedrada no Guest: ele some numa fumaça (o GuestHunterMod tira ele por 1 minuto).
    - Pedrada num drone da polícia (PoliciaMod): o drone cai.

    BUEIROS (TÚNEIS DEBAIXO DO MAPA)
    - As tampas de bueiro das ruas (26, as que existem nos mapas do jogo) levam a túneis de tijolo bem
      abaixo do mapa. Perto de uma tampa aparece "[E] ENTER THE SEWER": E desce para a sala dela.
    - Lá embaixo: uma sala com escada debaixo de cada tampa, corredores com calçada dos lados e um canal
      de água no meio, lâmpadas. Andando pelos túneis você chega às salas dos outros bueiros; na escada,
      E sobe na rua daquele bueiro (a placa em cima da escada e o aviso dizem onde você vai sair).
    - Nos túneis a polícia e o Guest não pegam você (o PoliciaMod e o GuestHunterMod sabem: HN2_InSewer).
    - Texturas do próprio jogo (tijolo, concreto, a água do jogo). Som dos túneis: audio\boeiro_ambiente.mp3
      (tocado dentro do jogo). Os túneis vêm do arquivo boeiros.lua.

    LISTA DE ATALHOS
    - M mostra todos os atalhos dos mods, explicados em inglês. M de novo fecha (dá para andar com ela).
--]]

-- ===================== CONFIGURAÇÃO =====================
-- Coletor de lixo do Lua em modo "geracional": sem pausas grandes com muitos objetos temporários
pcall(collectgarbage, "generational")

local Config = {
    MaxAmmo       = 99,
    PullTime      = 0.9,     -- s para puxar o elástico até o fim
    MinSpeed      = 900.0,   -- velocidade da pedrinha soltando logo (cm/s)
    MaxSpeed      = 2800.0,  -- velocidade com o elástico puxado até o fim (cm/s)
    Cooldown      = 0.35,    -- s entre um tiro e outro
    AimZoom       = 12.0,    -- graus de zoom ao mirar
    PebbleSize    = 3.0,     -- tamanho da pedrinha no elástico (cm)
    ShotSize      = 6.0,     -- tamanho da pedrinha atirada e das que ficam no chão (cm)
    PebbleBright  = 1.6,     -- quanto a pedrinha é mais clara que a pedra do jogo (para ver no ar)
    Trail         = true,    -- rastro atrás da pedrinha em voo (efeito do próprio jogo)
    PebbleLife    = 240,     -- s até a pedrinha atirada sumir do chão
    CollectRadius = 160.0,   -- passando a menos disso (cm), você pega a pedrinha
    PileEvery     = 0,       -- s entre montinhos de pedrinhas de graça (0 = desligado: compre na loja do Ivan)
    PileMax       = 3,       -- montinhos ao mesmo tempo
    PilePieces    = 3,       -- pedrinhas em cada montinho
    PilePerPiece  = 2,       -- munição que cada uma dá
    NoiseRange    = 3000.0,  -- até onde as IAs ouvem o impacto (cm)
    PullBack      = 30.0,    -- quanto o assento vai para trás ao puxar (cm)
    HitReaction   = true,    -- IA atingida reage como quando você joga um item nela (false se o jogo fechar)
    ModelScale    = 1.0,     -- tamanho do estilingue
    ModelOffset   = { X = 0.0, Y = 0.0, Z = 0.0 },          -- ajuste da posição na mão (cm)
    ModelRotation = { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 },  -- ajuste do giro na mão (graus)
    -- ===== ECONOMIA: MOEDAS =====
    CoinCount      = 20,      -- moedas espalhadas pelo mapa (pegou uma, aparece outra em outro lugar)
    CoinSize       = 40.0,    -- tamanho da moeda (cm)
    CoinHover      = 75.0,    -- altura da moeda acima do chão / telhado (cm)
    CoinSpin       = 160.0,   -- giro da moeda (graus por segundo)
    CoinRadius     = 130.0,   -- encostou a menos disso (cm): pega a moeda
    CoinSpread     = 3500.0,  -- até quanto longe das casas (cm) as moedas podem aparecer
    -- ===== LOJA DO IVAN (CASA DA ÁRVORE) =====
    ShopOpenHour   = 8,       -- abre às 8h
    ShopCloseHour  = 18,      -- fecha às 18h
    PriceSlingshot = 10,      -- moedas
    PricePebbles   = 5,       -- moedas
    PackPebbles    = 10,      -- pedrinhas no pacote
    ShopSpot       = { X = 300.0, Y = -4490.0, Z = 1100.0 },  -- casa da árvore (perto do trenzinho e da tesoura)
    ShopReach      = 260.0,   -- distância para falar com o Ivan (cm)
    PriceHammer    = 20,      -- martelo (o da floresta)
    PricePlank     = 5,       -- tábua
    PriceTeleporter = 50,     -- teletransportador
    TeleRecharge   = 60,      -- s de recarga depois de cada teletransporte (fica vermelho enquanto isso)
    TeleVolume     = 1.0,     -- volume do som do teletransporte (audio\teleporter.mp3)
    TeleScale      = 1.0,     -- tamanho do teletransportador
    TeleYaw        = -20.0,   -- giro dele na mão (graus; 0 = botão virado bem para você)
    TeleOffset     = { X = 0.0, Y = 0.0, Z = 0.0 },  -- ajuste da posição na mão (cm)
    -- ===== BUEIROS (TÚNEIS DEBAIXO DO MAPA) =====
    Sewers          = true,    -- false = sem bueiros
    SewerReach      = 140.0,   -- perto assim (cm) de uma tampa aparece o [E] para descer
    SewerLight      = 8000.0,  -- força das lâmpadas dos túneis
    SewerLightRange = 1100.0,  -- alcance de cada lâmpada (cm)
    SewerVolume     = 0.7,     -- volume do som dos túneis (audio\boeiro_ambiente.mp3), 0 = mudo
    -- Casas do teletransportador: você aparece do lado de fora, perto da primeira porta que tiver chão
    -- livre em volta (as portas e o meio de cada casa vêm dos mapas do jogo)
    Houses = {
        { name = "NEIGHBOR'S HOUSE", center = { X = 1473.0, Y = -9442.0 },
          doors = { { X = 957.0, Y = -8239.0, Z = 164.0 }, { X = 2680.0, Y = -9609.0, Z = 167.0 },
                    { X = 500.0, Y = -9500.0, Z = 169.0 } } },
        { name = "BAKER'S HOUSE", center = { X = 3495.0, Y = 4981.0 },
          doors = { { X = 2984.0, Y = 4309.0, Z = 213.0 }, { X = 2737.0, Y = 6273.0, Z = 210.0 } } },
        { name = "MAYOR'S HOUSE", center = { X = -6650.0, Y = 8500.0 },
          doors = { { X = -5911.0, Y = 7412.0, Z = 538.0 }, { X = -7838.0, Y = 9181.0, Z = 562.0 } } },
        { name = "TAXIDERMIST'S HOUSE", center = { X = 3751.0, Y = -17514.0 },
          doors = { { X = 2652.0, Y = -17804.0, Z = -238.0 }, { X = 3154.0, Y = -18190.0, Z = -242.0 } } },
        { name = "TREEHOUSE", inside = true, center = { X = 393.0, Y = -4536.0 },
          doors = { { X = 505.0, Y = -4427.0, Z = 1083.0 } } },
        { name = "BARN", center = { X = 7150.0, Y = -8950.0 },
          doors = { { X = 6871.0, Y = -9304.0, Z = -299.0 }, { X = 7272.0, Y = -8747.0, Z = -291.0 } } },
    },
}
-- ========================================================

local TAG = "[EstilingueMod] "
local function Log(msg) print(TAG .. msg .. "\n") end
local said = {}
local function LogOnce(k, msg) if not said[k] then said[k] = true Log(msg) end end
local function V(x, y, z) return { X = x, Y = y, Z = z } end

local function ModDir()
    local src = debug.getinfo(1, "S").source or ""
    src = src:gsub("^@", "")
    return src:match("^(.*[/\\])Scripts[/\\][^/\\]*$") or "ue4ss/Mods/EstilingueMod/"
end
local DIR = ModDir()

-- Caminhos de coisas do próprio jogo
local P = {
    Flash      = "/Game/HNMain/Blueprints/World/BP_Flashlight.BP_Flashlight_C",
    Stone      = "/Game/HNMain/Blueprints/World/SimpleItems/BP_Stone.BP_Stone_C",
    RockMesh   = "/Game/HNMain/Geometry/GenericProps/Environment/Nature/Meshes/SM_RocksAndBoulders_3.SM_RocksAndBoulders_3",
    RockMat    = "/Game/HNMain/Geometry/Items/Materials/MI_RocksAndBoulders_Items.MI_RocksAndBoulders_Items",
    ItemMaster = "/Game/HNMain/Materials/Masters/Base/M_Base_Item_Master.M_Base_Item_Master",
    ClearN     = "/Game/HNMain/Textures/Default/T_ClearMap_N.T_ClearMap_N",
    ClearMRS   = "/Game/HNMain/Textures/Default/T_ClearMap_MRS.T_ClearMap_MRS",
    -- Ivan: material de personagem do jogo (dos dois lados) e mapa fosco, sem brilho próprio
    IvanMat    = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Leslie/Materials/MI_Policeman_Leslie_Hair.MI_Policeman_Leslie_Hair",
    MatteMRS   = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Leslie/Textures/T_Policeman_Leslie_Clothes_MRS.T_Policeman_Leslie_Clothes_MRS",
    AimHands   = "/Game/HNMain/Characters/Player/Quentin/Animations/HandsWithItems/HookPistol/BS_Quentin_Holding_1H_HookPistol.BS_Quentin_Holding_1H_HookPistol",
    FlashHands = "/Game/HNMain/Characters/Player/Quentin/Animations/HandsWithItems/Flashlight/BS_Quentin_Holding_1H_Flashlight.BS_Quentin_Holding_1H_Flashlight",
    FxHit      = "/Game/HNMain/Effects/Particles/Niagara/GunShotHit/NS_Gun_Shot_Hit.NS_Gun_Shot_Hit",
    FxDust     = "/Game/HNMain/Effects/Particles/Niagara/Dust_Impact/NS_Dust_Impact.NS_Dust_Impact",
    FxTrail    = "/Game/HNMain/Effects/Particles/Niagara/FallingObjectDust/NS_FallingObjectTrails.NS_FallingObjectTrails",
    SndPull    = "/Game/Marketplace/Wwise/Event/InteractiveObjects/Trap_bear/Play_trap_bear_creak_short.Play_trap_bear_creak_short",
    SndShot    = "/Game/Marketplace/Wwise/Event/Player/Play_Player_throw.Play_Player_throw",
    SndWhoosh  = "/Game/Marketplace/Wwise/Event/Act2/Interactive/Hammer/Play_hammer_whoosh.Play_hammer_whoosh",
    SndHit     = "/Game/Marketplace/Wwise/Event/Impacts/Items/Play_stone_impact.Play_stone_impact",
    SndPick    = "/Game/Marketplace/Wwise/Event/Pickup/Items/Play_stone_pick_up.Play_stone_pick_up",
    BasicMat   = "/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial",
    Cube       = "/Engine/BasicShapes/Cube.Cube",
    Cylinder   = "/Engine/BasicShapes/Cylinder.Cylinder",
    CoinMesh   = "/Game/HNMain/Geometry/GenericProps/Decor/Meshes/SM_GoldenCoin.SM_GoldenCoin",
    CoinMat    = "/Game/HNMain/Geometry/GenericProps/Decor/Materials/MI_GoldenCoin_01.MI_GoldenCoin_01",
    SndCoin    = "/Game/Marketplace/Wwise/Event/Pickup/Items/Play_key_pick_up_1.Play_key_pick_up_1",
    SndCash    = "/Game/Marketplace/Wwise/Event/InteractiveObjects/Cash_register/Play_cash_register_open.Play_cash_register_open",
    SndPoof    = "/Game/Marketplace/Wwise/Event/InteractiveObjects/Disco_Ball/Play_discoBall_disappear.Play_discoBall_disappear",
    SndCrows   = "/Game/Marketplace/Wwise/Event/Characters/Animations/Crow/Play_crow_start_fly.Play_crow_start_fly",
    FxSmoke    = "/Game/HNMain/Effects/Particles/Niagara/DoorDestruction/NS_SmokeDoor.NS_SmokeDoor",
    FxFeathers = "/Game/HNMain/Effects/Particles/Niagara/Feathers/NS_Feathers.NS_Feathers",
    FxCrows    = "/Game/HNMain/Effects/Particles/Niagara/CrowFlyAboveObject/NS_FlyingCrows.NS_FlyingCrows",
    FxSpark    = "/Game/HNMain/Effects/Particles/Niagara/ElectricSpark/NS_ElectricSpark.NS_ElectricSpark",
    FxBoom     = "/Game/HNMain/Effects/Particles/Niagara/GarbageExplosion/NS_GarbageExplosion.NS_GarbageExplosion",
    Hammer     = "/Game/HNMain/Blueprints/World/Hammer/BP_Hammer.BP_Hammer_C",
    Board      = "/Game/HNMain/Blueprints/World/Hammer/BP_Board.BP_Board_C",
    Bino       = "/Game/HNMain/Blueprints/World/BP_Binoculars.BP_Binoculars_C",
    SndPress   = "/Game/Marketplace/Wwise/Event/InteractiveObjects/CodeLock/Play_code_lock_button_1.Play_code_lock_button_1",
    SndAppear  = "/Game/Marketplace/Wwise/Event/InteractiveObjects/Disco_Ball/Play_discoBall_appear.Play_discoBall_appear",
    SndPower   = "/Game/Marketplace/Wwise/Event/InteractiveObjects/Static/Play_power_turn_on.Play_power_turn_on",
    SndLid     = "/Game/Marketplace/Wwise/Event/InteractiveObjects/Doors/Play_door_metal_hit.Play_door_metal_hit",
    SndLadder  = "/Game/Marketplace/Wwise/Event/Player/Movement/Play_Ladder_move.Play_Ladder_move",
}

-- ===================== ESTADO SALVO =====================
local STATE_FILE = DIR .. "estado.txt"
local Save = { ammo = 0, given = false, coins = 0, boards = 0, teleOwned = false, teleWait = 0, played = nil }
do
    local f = io.open(STATE_FILE, "r")
    if f then
        for line in f:lines() do
            local k, v = line:match("^([%w_]+)=(.*)$")
            if k == "municao" then Save.ammo = tonumber(v) or Save.ammo
            elseif k == "dado" then Save.given = v == "1"
            elseif k == "moedas" then Save.coins = tonumber(v) or 0
            elseif k == "tabuas" then Save.boards = tonumber(v) or 0
            elseif k == "tele_dono" then Save.teleOwned = v == "1"
            elseif k == "tele_recarga" then Save.teleWait = math.max(0, math.min(Config.TeleRecharge, tonumber(v) or 0))
            elseif k == "jogo" then Save.played = tonumber(v) end
        end
        f:close()
    end
end
local function WriteSave()
    local f = io.open(STATE_FILE, "w")
    if not f then return end
    f:write("# EstilingueMod: pedrinhas, moedas, compras e o teletransportador (apague para recomecar)\n")
    f:write("municao=" .. math.floor(Save.ammo) .. "\n")
    f:write("dado=" .. (Save.given and "1" or "0") .. "\n")
    f:write("moedas=" .. math.floor(Save.coins) .. "\n")
    f:write("tabuas=" .. math.floor(Save.boards) .. "\n")
    f:write("tele_dono=" .. (Save.teleOwned and "1" or "0") .. "\n")
    f:write("tele_recarga=" .. math.ceil(Save.teleWait) .. "\n")
    if Save.played then f:write("jogo=" .. math.floor(Save.played) .. "\n") end
    f:close()
end
local function AddAmmo(n)
    Save.ammo = math.max(0, math.min(Config.MaxAmmo, Save.ammo + n))
    WriteSave()
end
local function AddCoins(n)
    Save.coins = math.max(0, math.floor(Save.coins + n))
    WriteSave()
end

-- ===================== JOGO NOVO =====================
-- "New Game" no menu do jogo: moedas, pedrinhas, compras e o teletransportador voltam a zero.
-- Reserva (se o botão não puder ser vigiado): o tempo de jogo gravado no save do jogo voltou para perto
-- de zero (o jogo começou um save novo).
local NewGame = { at = -100, checkAt = -100, hooked = false, tries = 0,
                  file = (os.getenv("LOCALAPPDATA") or "") .. "\\HelloNeighbor2\\Saved\\SaveGames\\0.sav" }
function NewGame.Reset(why)
    Save.ammo, Save.given, Save.coins, Save.boards = 0, false, 0, 0
    Save.teleOwned, Save.teleWait = false, 0
    WriteSave()
    Log("Jogo novo (" .. why .. "): moedas, pedrinhas, compras e teletransportador zerados")
end
function NewGame.Hook()
    if NewGame.hooked or NewGame.tries >= 20 then return end
    NewGame.tries = NewGame.tries + 1
    local ok, err = pcall(function()
        RegisterHook("/Script/HelloNeighbor2.MainMenuWidget:StartNewGame", function()
            Save.played = 0
            NewGame.Reset("New Game no menu")
        end)
    end)
    if ok then
        NewGame.hooked = true
        Log("Vigiando o New Game do menu do jogo (moedas e pedrinhas zeram num jogo novo)")
    elseif NewGame.tries == 1 or NewGame.tries == 20 then
        Log("Ainda nao deu para vigiar o New Game do menu: " .. tostring(err))
    end
end
-- Tempo de jogo (s) gravado no save do jogo; nil se não deu para ler
function NewGame.SavedTime()
    local f = io.open(NewGame.file, "rb")
    if not f then return nil end
    local head = f:read(8192)
    f:close()
    if not head then return nil end
    local i = head:find("PlayedTime\0", 1, true)
    local j = i and head:find("Timespan\0", i, true)
    if not j or #head < j + 34 then return nil end
    local ok, ticks = pcall(string.unpack, "<i8", head, j + 26)
    if not ok or type(ticks) ~= "number" or ticks < 0 then return nil end
    return ticks / 1e7
end
function NewGame.Check()
    local t = NewGame.SavedTime()
    if not t then return end
    if Save.played and t + 60 < Save.played and t < 1800 then NewGame.Reset("o save do jogo recomecou") end
    if Save.played == nil or math.abs(t - Save.played) >= 1 then
        Save.played = t
        WriteSave()
    end
end
NewGame.Hook()

-- ===================== UTILIDADES =====================
local function Addr(o)
    local ok, a = pcall(function() return o:GetAddress() end)
    return ok and a or nil
end

local function Valid(o)
    local ok, v = pcall(function() return o ~= nil and o:IsValid() end)
    return ok and v == true
end

-- Variáveis que os mods trocam entre si (GuestHunterMod, PoliciaMod)
local function Shared(name)
    local ok, v = pcall(function() return ModRef:GetSharedVariable(name) end)
    if ok then return v end
    return nil
end
local function SetShared(name, v) pcall(function() ModRef:SetSharedVariable(name, v) end) end

local findMiss = {}
local function Find(path)
    local o = StaticFindObject(path)
    if Valid(o) then return o end
    if findMiss[path] and os.clock() - findMiss[path] < 30 then return nil end
    findMiss[path] = os.clock()
    pcall(function() LoadAsset(path) end)
    o = StaticFindObject(path)
    if Valid(o) then return o end
    local pkg = path:gsub("%.[^%.]+$", "")
    pcall(function() LoadAsset(pkg) end)
    o = StaticFindObject(path)
    if Valid(o) then return o end
    return nil
end

local libs = {}
local function Lib(path)
    local o = libs[path]
    if Valid(o) then return o end
    o = StaticFindObject(path)
    libs[path] = o
    return o
end
local function KSL() return Lib("/Script/Engine.Default__KismetSystemLibrary") end
local function KML() return Lib("/Script/Engine.Default__KismetMaterialLibrary") end
local function KRL() return Lib("/Script/Engine.Default__KismetRenderingLibrary") end
local function NFL() return Lib("/Script/Niagara.Default__NiagaraFunctionLibrary") end
local function AKS() return Lib("/Script/AkAudio.Default__AkGameplayStatics") end
local function HEAR() return Lib("/Script/AIModule.Default__AISense_Hearing") end
local function GSL() return Lib("/Script/Engine.Default__GameplayStatics") end

local cachedPC = nil
local function GetPawn()
    if not Valid(cachedPC) then
        cachedPC = nil
        for _, pc in ipairs(FindAllOf("PlayerController") or {}) do
            if pc:IsValid() and pc:IsLocalPlayerController() then cachedPC = pc break end
        end
        if not cachedPC then return nil end
    end
    local pawn = cachedPC.Pawn
    if Valid(pawn) then return pawn end
    return nil
end

local function Len(v) return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end
local function Sub(a, b) return V(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
local function Add(a, b) return V(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
local function Mul(a, s) return V(a.X * s, a.Y * s, a.Z * s) end
local function Copy(v) return V(v.X, v.Y, v.Z) end
local function DirRot(d)
    local h = math.sqrt(d.X * d.X + d.Y * d.Y)
    return { Pitch = math.deg(math.atan(d.Z, h)), Yaw = math.deg(math.atan(d.Y, d.X)), Roll = 0.0 }
end
local function Forward(r)
    local p, y = math.rad(r.Pitch), math.rad(r.Yaw)
    return V(math.cos(p) * math.cos(y), math.cos(p) * math.sin(y), math.sin(p))
end

local function ClassName(a)
    local n = ""
    pcall(function()
        if a ~= nil and a:IsValid() then n = a:GetClass():GetFName():ToString() end
    end)
    return n
end

local function IsA(a, path)
    local c = Lib(path)
    if not c then return false end
    local yes = false
    pcall(function() yes = a ~= nil and a:IsValid() and a:IsA(c) == true end)
    return yes
end

-- Raio (linha) do jogo; devolve ponto, normal e ator atingido
local traceMode = nil
local function Trace(pawn, from, to)
    if traceMode == false or not KSL() then return nil end
    local clr = { R = 0.0, G = 0.0, B = 0.0, A = 0.0 }
    local function run(mode)
        local hit = {}
        local ignore = {}
        if mode == 2 then ignore = pawn.Children end
        local res = KSL():LineTraceSingle(pawn, from, to, 0, false, ignore, 0, hit, true, clr, clr, 0.0)
        return res, hit
    end
    local ok, res, hit
    if traceMode then
        ok, res, hit = pcall(run, traceMode)
    else
        ok, res, hit = pcall(run, 1)
        if ok then traceMode = 1 else
            ok, res, hit = pcall(run, 2)
            if ok then traceMode = 2 else traceMode = false Log("Os raios do jogo nao funcionam: " .. tostring(res)) return nil end
        end
    end
    if not ok or not res then return nil end
    local out = {}
    pcall(function() local q = hit.ImpactPoint out.loc = V(q.X, q.Y, q.Z) end)
    if not out.loc then pcall(function() local q = hit.Location out.loc = V(q.X, q.Y, q.Z) end) end
    pcall(function() local q = hit.ImpactNormal out.normal = V(q.X, q.Y, q.Z) end)
    pcall(function() local a = hit.Actor:Get() if a and a:IsValid() then out.actor = a end end)
    pcall(function() local c = hit.Component:Get() if c and c:IsValid() then out.comp = c end end)
    out.raw = hit
    return out.loc and out or nil
end

-- ===================== SOM E EFEITOS DO JOGO =====================
local Fx = { cache = {}, live = {} }
function Fx.Get(path)
    local o = Fx.cache[path]
    if Valid(o) then return o end
    o = Find(path)
    Fx.cache[path] = o
    if not o then LogOnce("faltou" .. path, "Nao achei no jogo: " .. path) end
    return o
end
function Fx.Sound(path, loc, world)
    local ev = Fx.Get(path)
    if not (ev and AKS()) then return end
    local ok, err = pcall(function() AKS():PostEventAtLocation(ev, loc, { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }, "", world) end)
    if not ok then LogOnce("somerro", "Som do jogo nao tocou: " .. tostring(err)) end
end
-- Efeito do jogo. Some sozinho depois de "life" segundos: efeitos em loop (corvos, fumaça) não
-- acabam nunca se ninguém desligar.
function Fx.Effect(path, loc, rot, scale, world, life)
    local sys = Fx.Get(path)
    if not (sys and NFL()) then return nil end
    local comp
    local ok, err = pcall(function()
        comp = NFL():SpawnSystemAtLocation(world, sys, loc, rot or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }, V(scale, scale, scale), true, true, 0, true)
    end)
    if not ok then LogOnce("fxerro", "Efeito do jogo nao apareceu: " .. tostring(err)) return nil end
    if Valid(comp) then
        local now = os.clock()
        life = life or 6.0
        table.insert(Fx.live, { comp = comp, off = now + life, kill = now + life + 2.5 })
    end
    return comp
end
function Fx.Update()
    if #Fx.live == 0 then return end
    local now = os.clock()
    local keep = {}
    for _, e in ipairs(Fx.live) do
        if Valid(e.comp) then
            if now >= e.kill then
                pcall(function() e.comp:DeactivateImmediate() end)
                pcall(function() e.comp:SetVisibility(false, true) end)
                pcall(function() e.comp:K2_DestroyComponent(e.comp) end)
            else
                if now >= e.off and not e.stopped then
                    e.stopped = true
                    pcall(function() e.comp:Deactivate() end)
                end
                table.insert(keep, e)
            end
        end
    end
    Fx.live = keep
end
function Fx.Noise(world, loc, pawn)
    if not HEAR() then return end
    pcall(function() HEAR():ReportNoiseEvent(world, loc, 1.0, pawn, Config.NoiseRange, FName("Estilingue")) end)
end

-- ===================== MODELO E MATERIAIS =====================
local Model = nil
do
    local ok, m = pcall(function()
        local f = assert(io.open(DIR .. "modelo.lua", "r"))
        local src = f:read("a")
        f:close()
        return assert(load(src, "modelo.lua"))()
    end)
    if ok and type(m) == "table" then Model = m else Log("Nao consegui ler modelo.lua: " .. tostring(m)) end
end

-- Listas no formato que o jogo aceita (vetores, UVs), feitas uma vez só
local Mesh = {}
local function BuildPart(p)
    local out = { pos = {}, nor = {}, uv = {}, tri = {} }
    for i = 1, #p.pos, 3 do table.insert(out.pos, V(p.pos[i], p.pos[i + 1], p.pos[i + 2])) end
    for i = 1, #p.nor, 3 do table.insert(out.nor, V(p.nor[i], p.nor[i + 1], p.nor[i + 2])) end
    for i = 1, #p.uv, 2 do table.insert(out.uv, { X = p.uv[i], Y = p.uv[i + 1] }) end
    for i = 1, #p.tri do out.tri[i] = p.tri[i] end
    return out
end

-- Elástico: caixa fina de 1 cm de comprimento ao longo de X (o mod estica com a escala)
local function BandMesh(uvp)
    local h = 0.22
    local faces = {
        { V(0, 0, 1), { V(0, -h, h), V(1, -h, h), V(1, h, h), V(0, h, h) } },
        { V(0, 0, -1), { V(0, -h, -h), V(0, h, -h), V(1, h, -h), V(1, -h, -h) } },
        { V(0, 1, 0), { V(0, h, -h), V(0, h, h), V(1, h, h), V(1, h, -h) } },
        { V(0, -1, 0), { V(0, -h, -h), V(1, -h, -h), V(1, -h, h), V(0, -h, h) } },
        { V(1, 0, 0), { V(1, -h, -h), V(1, h, -h), V(1, h, h), V(1, -h, h) } },
        { V(-1, 0, 0), { V(0, -h, -h), V(0, -h, h), V(0, h, h), V(0, h, -h) } },
    }
    local out = { pos = {}, nor = {}, uv = {}, tri = {} }
    for _, f in ipairs(faces) do
        local n, q = f[1], f[2]
        local base = #out.pos
        for _, p in ipairs(q) do
            table.insert(out.pos, p)
            table.insert(out.nor, n)
            table.insert(out.uv, { X = uvp[1], Y = uvp[2] })
        end
        -- de frente no Unreal: (B-A)x(C-A) aponta para fora
        local function tri(a, b, c)
            local A, B, C = q[a + 1], q[b + 1], q[c + 1]
            local u, w = Sub(B, A), Sub(C, A)
            local cx = V(u.Y * w.Z - u.Z * w.Y, u.Z * w.X - u.X * w.Z, u.X * w.Y - u.Y * w.X)
            if cx.X * n.X + cx.Y * n.Y + cx.Z * n.Z >= 0 then
                table.insert(out.tri, base + a); table.insert(out.tri, base + b); table.insert(out.tri, base + c)
            else
                table.insert(out.tri, base + a); table.insert(out.tri, base + c); table.insert(out.tri, base + b)
            end
        end
        tri(0, 1, 2); tri(0, 2, 3)
    end
    return out
end

if Model then
    local ok, err = pcall(function()
        Mesh.frame = BuildPart(Model.forquilha)
        Mesh.rings = BuildPart(Model.aneis)
        Mesh.seat = BuildPart(Model.assento)
        Mesh.band = BandMesh(Model.elastico_uv)
        Mesh.ancL = V(Model.ancora_esq[1], Model.ancora_esq[2], Model.ancora_esq[3])
        Mesh.ancR = V(Model.ancora_dir[1], Model.ancora_dir[2], Model.ancora_dir[3])
        Mesh.seatHalf = V(Model.assento_meio[1], Model.assento_meio[2], Model.assento_meio[3])
    end)
    if not ok then Log("Erro preparando o modelo: " .. tostring(err)) Model = nil end
end

-- Teletransportador (modelo feito para o mod: caixa azul de metal, botão vermelho, antena torta)
do
    local ok, m = pcall(function()
        local f = assert(io.open(DIR .. "teleporte.lua", "r"))
        local src = f:read("a")
        f:close()
        return assert(load(src, "teleporte.lua"))()
    end)
    if ok and type(m) == "table" and m.corpo and m.botao and m.antena then
        local ok2, err = pcall(function()
            Mesh.tele = { corpo = BuildPart(m.corpo), botao = BuildPart(m.botao), antena = BuildPart(m.antena) }
        end)
        if not ok2 then Log("Erro preparando o teletransportador: " .. tostring(err)) Mesh.tele = nil end
    else
        Log("Nao consegui ler teleporte.lua: " .. tostring(m))
    end
end

-- Ivan Torre (vendedor da loja): arquivo grande, lido uma vez só, quando o jogo abre
local IvanModel = nil
do
    local t0 = os.clock()
    local ok, m = pcall(function()
        local f = assert(io.open(DIR .. "ivan.lua", "r"))
        local src = f:read("a")
        f:close()
        return assert(load(src, "ivan.lua"))()
    end)
    if ok and type(m) == "table" and #m > 0 then
        IvanModel = m
        Log(string.format("Modelo do Ivan lido (%d partes, %.2f s)", #m, os.clock() - t0))
    else
        Log("Nao consegui ler ivan.lua: " .. tostring(m))
    end
end

local Res = { at = -100, ok = false, pmcBroken = false, extra = {} }
function Res.Valid()
    return Res.ok and Valid(Res.matWood) and Valid(Res.matAtlas)
end

-- A limpeza de memória da Unreal apaga o que nada mais usa (materiais, poses, pedras...). Usar uma
-- coisa já apagada fecha o jogo na hora, então tudo é conferido (e carregado de novo) antes de usar.
function Res.Asset(key, path)
    -- sempre pergunta ao jogo (rápido): um asset sem uso pode ser apagado da memória pelo jogo
    local o = StaticFindObject(path)
    if Valid(o) then Res[key] = o return o end
    o = Find(path)
    Res[key] = o
    return o
end

function Res.Tex(world, key, file)
    local t = Res[key]
    if Valid(t) then return t end
    t = nil
    pcall(function() t = KRL():ImportFileAsTexture2D(world, DIR .. "texturas\\" .. file) end)
    if not Valid(t) then t = nil end
    Res[key] = t
    return t
end

-- Segura numa peça escondida (no controle do jogador) o que o mod criou, para não ser apagado
function Res.Hold()
    if not (Valid(cachedPC) and Res.smc) then return end
    if not Valid(Res.holder) then
        Res.holder = nil
        local c
        pcall(function()
            c = cachedPC:AddComponentByClass(Res.smc, false, {
                Rotation = { X = 0.0, Y = 0.0, Z = 0.0, W = 1.0 }, Translation = V(0, 0, 0), Scale3D = V(1, 1, 1) }, false)
        end)
        if not Valid(c) then return end
        pcall(function() c:SetCollisionEnabled(0) end)
        pcall(function() c:SetVisibility(false, false) end)
        pcall(function() c:SetHiddenInGame(true, false) end)
        Res.holder = c
    end
    local h = Res.holder
    if Valid(Res.rockMesh) then
        local mesh = Res.rockMesh
        pcall(function() h:SetStaticMesh(mesh) end)
    end
    local mats = {}
    for _, key in ipairs({ "rockBright", "matWood", "matAtlas", "matTele", "matTeleRed" }) do table.insert(mats, Res[key] or false) end
    local extra = {}
    for _, m in ipairs(Res.extra) do
        if Valid(m) then table.insert(extra, m) table.insert(mats, m) end
    end
    Res.extra = extra
    for i, m in ipairs(mats) do
        if m and Valid(m) then pcall(function() h:SetMaterial(i - 1, m) end) end
    end
end

-- Material da pedrinha (mais claro que a pedra do jogo)
function Res.Bright(world)
    if Valid(Res.rockBright) then return Res.rockBright end
    Res.rockBright = nil
    local mat = Res.Asset("rockMat", P.RockMat)
    if not (mat and KML()) then return nil end
    local m
    pcall(function() m = KML():CreateDynamicMaterialInstance(world, mat, FName("EstilinguePedra"), 0) end)
    if not Valid(m) then return nil end
    pcall(function() m:SetScalarParameterValue(FName("Brightness"), 0.9 * Config.PebbleBright) end)
    Res.rockBright = m
    Res.Hold()
    return m
end

-- Material do jogo (mestre de itens) com uma textura nossa
function Res.Mat(world, tex, name)
    local master = Res.Asset("itemMaster", P.ItemMaster)
    if not (master and tex and KML()) then return nil end
    local m
    pcall(function() m = KML():CreateDynamicMaterialInstance(world, master, FName(name), 0) end)
    if not Valid(m) then return nil end
    pcall(function() m:SetTextureParameterValue(FName("Diffuse"), tex) end)
    local n, mrs = Res.Asset("clearN", P.ClearN), Res.Asset("clearMRS", P.ClearMRS)
    if n then pcall(function() m:SetTextureParameterValue(FName("Normal"), n) end) end
    if mrs then pcall(function() m:SetTextureParameterValue(FName("MR(n/E/S)"), mrs) end) end
    pcall(function() m:SetScalarParameterValue(FName("Brightness"), 1.0) end)
    pcall(function() m:SetScalarParameterValue(FName("Hue Shift"), 0.0) end)
    return m
end
-- Material de personagem do jogo (o do cabelo da Leslie: dos dois lados) com a textura do Ivan. O mapa
-- "MR(n/E/S)" é o das roupas da Leslie (sem metal, fosco e sem brilho próprio: o mapa "limpo" dos itens
-- deixava o Ivan brilhando e lustroso) e a normal é lisa.
function Res.CharMat(world, tex, name)
    local parent = Res.Asset("ivanMat", P.IvanMat)
    if not (parent and tex and KML()) then return Res.Mat(world, tex, name) end
    local m
    pcall(function() m = KML():CreateDynamicMaterialInstance(world, parent, FName(name), 0) end)
    if not Valid(m) then return Res.Mat(world, tex, name) end
    pcall(function() m:SetTextureParameterValue(FName("Diffuse"), tex) end)
    local n, mrs = Res.Asset("clearN", P.ClearN), Res.Asset("matteMRS", P.MatteMRS)
    if n then pcall(function() m:SetTextureParameterValue(FName("Normal"), n) end) end
    if mrs then pcall(function() m:SetTextureParameterValue(FName("MR(n/E/S)"), mrs) end) end
    pcall(function() m:SetScalarParameterValue(FName("Specular Strenght"), 0.25) end)
    return m
end

function Res.Get(world)
    if Res.Valid() then return true end
    if os.clock() - Res.at < 5 then return false end
    Res.at = os.clock()
    Res.ok = false
    local steps = {}
    for _, t in ipairs({ { "texWood", "madeira.png" }, { "texAtlas", "detalhes.png" },
                         { "texPebble", "pedrinha.png" }, { "texAim", "mira.png" } }) do
        if not Res.Tex(world, t[1], t[2]) then table.insert(steps, t[2]) end
    end
    local master = Find(P.ItemMaster)
    local clearN, clearMRS = Find(P.ClearN), Find(P.ClearMRS)
    local function material(tex, name)
        if not (master and tex) then return nil end
        local m
        local ok, err = pcall(function() m = KML():CreateDynamicMaterialInstance(world, master, FName(name), 0) end)
        if not (ok and Valid(m)) then table.insert(steps, "material " .. name .. ": " .. tostring(err)) return nil end
        pcall(function() m:SetTextureParameterValue(FName("Diffuse"), tex) end)
        if clearN then pcall(function() m:SetTextureParameterValue(FName("Normal"), clearN) end) end
        if clearMRS then pcall(function() m:SetTextureParameterValue(FName("MR(n/E/S)"), clearMRS) end) end
        pcall(function() m:SetScalarParameterValue(FName("Brightness"), 1.0) end)
        pcall(function() m:SetScalarParameterValue(FName("Hue Shift"), 0.0) end)
        return m
    end
    Res.matWood = material(Res.texWood, "EstilingueMadeira")
    Res.matAtlas = material(Res.texAtlas, "EstilingueDetalhes")
    -- reserva: cor lisa (forma básica da engine)
    if not (Res.matWood and Res.matAtlas) then
        local basic = Find(P.BasicMat)
        local function color(r, g, b, name)
            local m
            pcall(function() m = KML():CreateDynamicMaterialInstance(world, basic, FName(name), 0) end)
            if Valid(m) then pcall(function() m:SetVectorParameterValue(FName("Color"), { R = r, G = g, B = b, A = 1.0 }) end) end
            return m
        end
        Res.matWood = Res.matWood or color(0.45, 0.25, 0.1, "EstilingueMadeiraLisa")
        Res.matAtlas = Res.matAtlas or color(0.55, 0.08, 0.06, "EstilingueDetalhesLisa")
    end
    local rockMesh = Res.Asset("rockMesh", P.RockMesh)
    Res.Asset("rockMat", P.RockMat)
    Res.rockExtent = nil
    pcall(function()
        local b = rockMesh:GetBounds()
        local e = math.max(b.BoxExtent.X, b.BoxExtent.Y, b.BoxExtent.Z)
        if e > 0.01 then Res.rockExtent = e end
    end)
    Res.Asset("aimHands", P.AimHands)
    Res.Asset("flashHands", P.FlashHands)
    Res.pmc = Find("/Script/ProceduralMeshComponent.ProceduralMeshComponent")
    Res.smc = Find("/Script/Engine.StaticMeshComponent")
    Res.scene = Find("/Script/Engine.SceneComponent")
    Res.ok = Valid(Res.matWood) and Valid(Res.matAtlas) and Res.smc ~= nil and Res.scene ~= nil
    Res.Bright(world)
    Res.Hold()
    if #steps > 0 then Log("Recursos com problema: " .. table.concat(steps, " | ")) end
    LogOnce("recursos", string.format("Recursos: texturas %s, materiais %s, malha procedural %s, pose de mira %s",
        (Res.texWood and Res.texAtlas) and "ok" or "FALHOU", Res.ok and "ok" or "FALHOU",
        Res.pmc and "ok" or "FALHOU", Res.aimHands and "ok" or "FALHOU"))
    return Res.ok
end

-- ===================== ESTILINGUE (A LANTERNA DO JOGO VESTIDA DE ESTILINGUE) =====================
local Sling = { styled = {}, heldAddr = nil, center = nil }

local function AddComp(actor, class, parent)
    local c
    local ok, err = pcall(function()
        c = actor:AddComponentByClass(class, parent ~= nil, {
            Rotation = { X = 0.0, Y = 0.0, Z = 0.0, W = 1.0 },
            Translation = V(0, 0, 0), Scale3D = V(1, 1, 1) }, false)
    end)
    if not (ok and Valid(c)) then return nil, err end
    if parent then pcall(function() c:K2_AttachToComponent(parent, FName("None"), 0, 0, 0, false) end) end
    pcall(function() c:SetCollisionEnabled(0) end)
    return c
end

local function SetRel(c, loc, rot, scale)
    if not Valid(c) then return end
    pcall(function() c:K2_SetRelativeLocationAndRotation(loc, rot or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }, false, {}, true) end)
    if scale then pcall(function() c:SetRelativeScale3D(scale) end) end
end

local function MeshSection(pmc, index, part)
    local ok, err = pcall(function()
        pmc:CreateMeshSection(index, part.pos, part.tri, part.nor, part.uv, {}, {}, false)
    end)
    return ok, err
end

-- Peças feitas com as formas básicas da engine (se a malha procedural não funcionar)
local function BasicPiece(actor, parent, mesh, mat, loc, rot, scale)
    local c = AddComp(actor, Res.smc, parent)
    if not c then return nil end
    pcall(function() c:SetStaticMesh(mesh) end)
    pcall(function() c:SetMaterial(0, mat) end)
    SetRel(c, loc, rot, scale)
    return c
end

function Sling.Restyle(a, world)
    local addr = Addr(a)
    local rec = Sling.styled[addr]
    if rec and Valid(rec.root) then
        if Valid(rec.base) then pcall(function() if rec.base:IsVisible() then rec.base:SetVisibility(false, false) end end) end
        pcall(function() if a.SpotComponent:IsVisible() then a.SpotComponent:SetVisibility(false, false) end end)
        return rec
    end
    if not (Model and Res.Get(world)) then return nil end
    rec = { actor = a }
    -- a lanterna some (a colisão dela continua: é por ela que você pega o item)
    local base
    pcall(function() base = a.StaticMeshComponent end)
    if not Valid(base) then pcall(function() base = a.RootComponent end) end
    rec.base = base
    pcall(function() base:SetVisibility(false, false) end)
    pcall(function() a.SpotComponent:SetVisibility(false, false) end)
    pcall(function() a.SpotComponent:SetIntensity(0.0) end)
    pcall(function() a:SetLightVisible(false) end)
    pcall(function() a.InteractiveComponent.bUseApply = false end)
    -- onde a mão segura a lanterna: meio do corpo dela
    if not Sling.center then
        local c = V(8.0, 0.0, 0.0)
        pcall(function()
            local m = base.StaticMesh
            if m and m:IsValid() then
                local b = m:GetBounds()
                c = V(b.Origin.X, b.Origin.Y, b.Origin.Z)
            end
        end)
        Sling.center = c
    end
    local root, err = AddComp(a, Res.scene, nil)
    if not root then LogOnce("raizerro", "Nao consegui montar o estilingue no item: " .. tostring(err)) return nil end
    rec.root = root
    local s = Config.ModelScale
    SetRel(root, Add(Sling.center, V(Config.ModelOffset.X, Config.ModelOffset.Y, Config.ModelOffset.Z)),
        { Pitch = Config.ModelRotation.Pitch, Yaw = Config.ModelRotation.Yaw, Roll = Config.ModelRotation.Roll }, V(s, s, s))

    local pmcOk = Res.pmc ~= nil and not Res.pmcBroken
    if pmcOk then
        rec.frame = AddComp(a, Res.pmc, root)
        local ok1, e1 = MeshSection(rec.frame, 0, Mesh.frame)
        local ok2 = MeshSection(rec.frame, 1, Mesh.rings)
        rec.seat = AddComp(a, Res.pmc, root)
        local ok3 = MeshSection(rec.seat, 0, Mesh.seat)
        rec.bandL = AddComp(a, Res.pmc, root)
        rec.bandR = AddComp(a, Res.pmc, root)
        local ok4 = MeshSection(rec.bandL, 0, Mesh.band)
        MeshSection(rec.bandR, 0, Mesh.band)
        if ok1 and ok2 and ok3 and ok4 then
            pcall(function() rec.frame:SetMaterial(0, Res.matWood) end)
            pcall(function() rec.frame:SetMaterial(1, Res.matAtlas) end)
            for _, c in ipairs({ rec.seat, rec.bandL, rec.bandR }) do pcall(function() c:SetMaterial(0, Res.matAtlas) end) end
            LogOnce("pmcok", "Estilingue montado com o modelo (malha procedural do jogo)")
        else
            Res.pmcBroken = true
            Log("A malha procedural nao funcionou (" .. tostring(e1) .. "): usando formas basicas")
            for _, c in ipairs({ rec.frame, rec.seat, rec.bandL, rec.bandR }) do
                if Valid(c) then pcall(function() c:K2_DestroyComponent(c) end) end
            end
            rec.frame, rec.seat, rec.bandL, rec.bandR = nil, nil, nil, nil
            pmcOk = false
        end
    end
    if not pmcOk then
        -- reserva: Y de cilindros, assento e elásticos de cubo
        local cyl, cube = Find(P.Cylinder), Find(P.Cube)
        local w, at = Res.matWood, Res.matAtlas
        rec.frame = BasicPiece(a, root, cyl, w, V(0, 0, 1.5), nil, V(0.026, 0.026, 0.13))
        rec.armL = BasicPiece(a, root, cyl, w, V(0, -2.2, 10.0), { Pitch = 0.0, Yaw = 0.0, Roll = -30.0 }, V(0.022, 0.022, 0.1))
        rec.armR = BasicPiece(a, root, cyl, w, V(0, 2.2, 10.0), { Pitch = 0.0, Yaw = 0.0, Roll = 30.0 }, V(0.022, 0.022, 0.1))
        rec.seat = BasicPiece(a, root, cube, at, V(0, 0, 0), nil, V(0.012, 0.035, 0.045))
        rec.bandL = BasicPiece(a, root, cube, at, V(0, 0, 0), nil, V(0.01, 0.0045, 0.0045))
        rec.bandR = BasicPiece(a, root, cube, at, V(0, 0, 0), nil, V(0.01, 0.0045, 0.0045))
        rec.basic = true
    end
    -- pedrinha no assento
    local rockMesh, rockMat = Res.Asset("rockMesh", P.RockMesh), Res.Asset("rockMat", P.RockMat)
    if rockMesh then
        rec.pebble = AddComp(a, Res.smc, root)
        if rec.pebble then
            pcall(function() rec.pebble:SetStaticMesh(rockMesh) end)
            if rockMat then pcall(function() rec.pebble:SetMaterial(0, rockMat) end) end
            local k = 0.03
            pcall(function()
                local b = rockMesh:GetBounds()
                local e = math.max(b.BoxExtent.X, b.BoxExtent.Y, b.BoxExtent.Z)
                if e > 0.01 then k = (Config.PebbleSize * 0.5) / e end
            end)
            rec.pebbleScale = k
        end
    end
    for _, c in ipairs({ rec.frame, rec.armL, rec.armR, rec.seat, rec.bandL, rec.bandR, rec.pebble }) do
        if Valid(c) then pcall(function() c:SetCastShadow(false) end) end
    end
    Sling.styled[addr] = rec
    Sling.Pose(rec, 0.0, false)
    return rec
end

-- Posição do assento e dos elásticos: pull = 0 (solto) a 1 (puxado até o fim)
function Sling.Pose(rec, pull, loaded)
    if not (rec and Valid(rec.root)) then return end
    local ancL, ancR = Mesh.ancL, Mesh.ancR
    local mid = V((ancL.X + ancR.X) / 2, 0, (ancL.Z + ancR.Z) / 2)
    local seatScale = 0.7
    local rest = V(mid.X - 4.5, 0, mid.Z - 1.0)
    local seat = Add(rest, V(-Config.PullBack * pull, 0, -2.5 * pull))
    if rec.basic then
        SetRel(rec.seat, seat, nil, V(0.012, 0.035, 0.045))
    else
        SetRel(rec.seat, seat, nil, V(seatScale, seatScale, seatScale))
    end
    local half = (Mesh.seatHalf.Y or 2.4) * seatScale
    local function band(c, from, to)
        if not Valid(c) then return end
        local d = Sub(to, from)
        local l = Len(d)
        if l < 0.01 then return end
        if rec.basic then
            SetRel(c, Add(from, Mul(d, 0.5)), DirRot(d), V(l / 100.0, 0.0045, 0.0045))
        else
            SetRel(c, from, DirRot(d), V(l, 1.0, 1.0))
        end
    end
    band(rec.bandL, ancL, Add(seat, V(0, -half, 0)))
    band(rec.bandR, ancR, Add(seat, V(0, half, 0)))
    if Valid(rec.pebble) then
        pcall(function() rec.pebble:SetVisibility(loaded == true, false) end)
        local k = rec.pebbleScale or 0.03
        SetRel(rec.pebble, Add(seat, V(1.2, 0, 0)), nil, V(k, k, k))
    end
end

-- Estilingues no mapa (no chão, na mão, na bolsa). Lanterna na mão de IA continua lanterna.
function Sling.All()
    local list = {}
    for _, a in ipairs(FindAllOf("BP_Flashlight_C") or {}) do
        if a:IsValid() then
            local name = ""
            pcall(function() name = a:GetFName():ToString() end)
            if not name:find("^Default__") then
                local bot = false
                pcall(function()
                    local p = a:GetAttachParentActor()
                    for _ = 1, 3 do
                        if not Valid(p) then break end
                        if IsA(p, "/Script/HelloNeighbor2.Bot") then bot = true break end
                        p = p:GetAttachParentActor()
                    end
                end)
                if not bot then table.insert(list, a) end
            end
        end
    end
    return list
end

function Sling.Inventory(pawn)
    local inv
    pcall(function() inv = pawn.InventoryComponent end)
    return inv
end

-- O estilingue na sua mão (ator) ou nil
function Sling.Held(pawn)
    local h
    pcall(function()
        local a = pawn.InventoryComponent.HoldingActor.Actor
        if Valid(a) and ClassName(a) == "BP_Flashlight_C" then h = a end
    end)
    return h
end

-- Você tem o estilingue (na mão ou na bolsa)?
function Sling.Owned(pawn)
    if Sling.Held(pawn) then return true end
    local yes = false
    pcall(function()
        local items = pawn.InventoryComponent.m_Items
        for i = 1, items:GetArrayNum() do
            local it = items[i]
            local a
            pcall(function() a = it.Actor end)
            if Valid(a) and ClassName(a) == "BP_Flashlight_C" then yes = true break end
            local nm = ""
            pcall(function() nm = it.Name:ToString() end)
            if nm:find("Flashlight", 1, true) then yes = true break end
            pcall(function() nm = it.Class:ToString() end)
            if nm:find("BP_Flashlight", 1, true) then yes = true break end
        end
    end)
    return yes
end

-- ===================== HUD (MUNIÇÃO, MIRA, FORÇA, AVISOS) =====================
local Hud = { widget = nil, canvas = nil, lastAmmo = -1, lastCoins = -1, promptText = nil, failed = false }

local function Slot(w, ax, ay, alx, aly, x, y, sx, sy)
    local slot = Hud.canvas:AddChildToCanvas(w)
    pcall(function() slot:SetAnchors({ Minimum = { X = ax, Y = ay }, Maximum = { X = ax, Y = ay } }) end)
    pcall(function() slot:SetAlignment({ X = alx, Y = aly }) end)
    pcall(function() slot:SetPosition({ X = x, Y = y }) end)
    if sx then
        pcall(function() slot:SetAutoSize(false) end)
        pcall(function() slot:SetSize({ X = sx, Y = sy }) end)
    else
        pcall(function() slot:SetAutoSize(true) end)
    end
    return slot
end

local function Text(size)
    local tb = StaticConstructObject(StaticFindObject("/Script/UMG.TextBlock"), Hud.widget.WidgetTree)
    pcall(function() tb.Font.Size = size end)
    pcall(function() tb:SetShadowOffset({ X = 2.0, Y = 2.0 }) end)
    pcall(function() tb:SetShadowColorAndOpacity({ R = 0, G = 0, B = 0, A = 0.9 }) end)
    return tb
end

local function Show(w, on)
    if Valid(w) then pcall(function() w:SetVisibility(on and 4 or 1) end) end
end

function Hud.Create(pc, world)
    if Hud.failed then return false end
    local wbl = StaticFindObject("/Script/UMG.Default__WidgetBlueprintLibrary")
    if not Valid(wbl) then return false end
    local widget
    for _, path in ipairs({ "/Script/LevelSequence.LevelSequenceBurnIn", "/Script/HelloNeighbor2.BaseUserWidget" }) do
        local cls = StaticFindObject(path)
        if Valid(cls) then
            local ok, w = pcall(function() return wbl:Create(pc, cls, pc) end)
            if ok and Valid(w) then widget = w break end
        end
    end
    if not widget then Hud.failed = true Log("HUD: nao consegui criar a tela") return false end
    local tree = widget.WidgetTree
    if not Valid(tree) then
        tree = StaticConstructObject(StaticFindObject("/Script/UMG.WidgetTree"), widget)
        widget.WidgetTree = tree
    end
    local canvas = StaticConstructObject(StaticFindObject("/Script/UMG.CanvasPanel"), tree)
    tree.RootWidget = canvas
    widget:AddToViewport(45)
    widget:SetVisibility(3)
    Hud.widget, Hud.canvas = widget, canvas
    Res.Get(world)
    -- munição (canto de baixo, à direita)
    local img = StaticConstructObject(StaticFindObject("/Script/UMG.Image"), tree)
    local texPebble = Res.Tex(world, "texPebble", "pedrinha.png")
    if texPebble then pcall(function() img:SetBrushFromTexture(texPebble, false) end) end
    Slot(img, 1.0, 1.0, 1.0, 1.0, -36.0, -34.0, 56.0, 56.0)
    local ammo = Text(26)
    Slot(ammo, 1.0, 1.0, 1.0, 1.0, -98.0, -42.0)
    local label = Text(12)
    pcall(function() label:SetText(FText("PEBBLES")) end)
    Slot(label, 1.0, 1.0, 1.0, 1.0, -98.0, -24.0)
    -- mira
    local aim = StaticConstructObject(StaticFindObject("/Script/UMG.Image"), tree)
    local texAim = Res.Tex(world, "texAim", "mira.png")
    if texAim then pcall(function() aim:SetBrushFromTexture(texAim, false) end) end
    Slot(aim, 0.5, 0.5, 0.5, 0.5, 0.0, 0.0, 34.0, 34.0)
    -- força
    local bar = StaticConstructObject(StaticFindObject("/Script/UMG.ProgressBar"), tree)
    pcall(function() bar:SetFillColorAndOpacity({ R = 1.0, G = 0.62, B = 0.15, A = 1.0 }) end)
    Slot(bar, 0.5, 0.5, 0.5, 0.5, 0.0, 64.0, 220.0, 12.0)
    -- moedas (ao lado das pedrinhas)
    local cimg = StaticConstructObject(StaticFindObject("/Script/UMG.Image"), tree)
    local texCoin = Res.Tex(world, "texCoin", "moeda.png")
    if texCoin then pcall(function() cimg:SetBrushFromTexture(texCoin, false) end) end
    local s1 = Slot(cimg, 1.0, 1.0, 1.0, 1.0, -188.0, -36.0, 52.0, 52.0)
    local coins = Text(26)
    local s2 = Slot(coins, 1.0, 1.0, 1.0, 1.0, -248.0, -42.0)
    local clabel = Text(12)
    pcall(function() clabel:SetText(FText("COINS")) end)
    local s3 = Slot(clabel, 1.0, 1.0, 1.0, 1.0, -248.0, -24.0)
    Hud.cslots, Hud.coinsRight = { s1, s2, s3 }, nil
    -- aviso da loja (só perto do Ivan)
    local prompt = Text(20)
    Slot(prompt, 0.5, 0.72, 0.5, 0.5, 0.0, 0.0)
    Hud.img, Hud.ammo, Hud.label, Hud.aim, Hud.bar = img, ammo, label, aim, bar
    Hud.cimg, Hud.coins, Hud.clabel, Hud.prompt = cimg, coins, clabel, prompt
    Hud.lastAmmo, Hud.lastCoins, Hud.promptText = -1, -1, nil
    -- teletransportador na mão: tempo que falta e o botão
    local tele = Text(18)
    Slot(tele, 0.5, 0.80, 0.5, 0.5, 0.0, 0.0)
    Hud.teleText, Hud.teleShown = tele, nil
    -- bueiros: [E] perto de uma tampa (descer) ou de uma escada (subir)
    local sewer = Text(20)
    Slot(sewer, 0.5, 0.72, 0.5, 0.5, 0.0, 0.0)
    Hud.sewerText, Hud.sewerShown = sewer, nil
    Show(aim, false) Show(bar, false) Show(prompt, false) Show(tele, false) Show(sewer, false)
    LogOnce("hud", "HUD do estilingue pronto")
    return true
end

function Hud.Update(pc, world, owned, held, power, onMap)
    if not (Valid(Hud.widget) and Valid(Hud.canvas)) then
        Hud.widget = nil
        if not (owned or onMap) or not Hud.Create(pc, world) then return end
    end
    Show(Hud.img, owned) Show(Hud.ammo, owned) Show(Hud.label, owned)
    Show(Hud.cimg, onMap) Show(Hud.coins, onMap) Show(Hud.clabel, onMap)
    local right = not owned
    if onMap and Hud.cslots and Hud.coinsRight ~= right then
        Hud.coinsRight = right
        local dx = right and 152.0 or 0.0
        pcall(function() Hud.cslots[1]:SetPosition({ X = -188.0 + dx, Y = -36.0 }) end)
        pcall(function() Hud.cslots[2]:SetPosition({ X = -248.0 + dx, Y = -42.0 }) end)
        pcall(function() Hud.cslots[3]:SetPosition({ X = -248.0 + dx, Y = -24.0 }) end)
    end
    if onMap and Save.coins ~= Hud.lastCoins and Valid(Hud.coins) then
        Hud.lastCoins = Save.coins
        pcall(function() Hud.coins:SetText(FText(tostring(math.floor(Save.coins)))) end)
    end
    Show(Hud.aim, held)
    Show(Hud.bar, power ~= nil)
    if power ~= nil and Valid(Hud.bar) then pcall(function() Hud.bar:SetPercent(power) end) end
    if owned and Save.ammo ~= Hud.lastAmmo and Valid(Hud.ammo) then
        Hud.lastAmmo = Save.ammo
        pcall(function() Hud.ammo:SetText(FText(tostring(math.floor(Save.ammo)))) end)
        pcall(function()
            local c = Save.ammo > 0 and { R = 1, G = 1, B = 1, A = 1 } or { R = 1, G = 0.35, B = 0.3, A = 1 }
            Hud.ammo:SetColorAndOpacity({ SpecifiedColor = c, ColorUseRule = 0 })
        end)
    end
end

function Hud.Hide()
    if Valid(Hud.widget) then
        for _, w in ipairs({ Hud.img, Hud.ammo, Hud.label, Hud.aim, Hud.bar, Hud.cimg, Hud.coins, Hud.clabel, Hud.prompt,
                             Hud.teleText, Hud.sewerText }) do
            Show(w, false)
        end
    end
    Hud.promptText, Hud.teleShown, Hud.sewerShown = nil, nil, nil
end

-- Aviso do teletransportador (nil = some)
function Hud.Tele(text)
    if text == Hud.teleShown then return end
    Hud.teleShown = text
    if not Valid(Hud.teleText) then return end
    if text then
        pcall(function() Hud.teleText:SetText(FText(text)) end)
        Show(Hud.teleText, true)
    else
        Show(Hud.teleText, false)
    end
end

-- Aviso dos bueiros: [E] para descer / subir (nil = some)
function Hud.Sewer(text)
    if text == Hud.sewerShown then return end
    Hud.sewerShown = text
    if not Valid(Hud.sewerText) then return end
    if text then
        pcall(function() Hud.sewerText:SetText(FText(text)) end)
        Show(Hud.sewerText, true)
    else
        Show(Hud.sewerText, false)
    end
end

-- Aviso da loja no meio de baixo da tela (nil = some)
function Hud.Prompt(text)
    if text == Hud.promptText then return end
    Hud.promptText = text
    if not Valid(Hud.prompt) then return end
    if text then
        pcall(function() Hud.prompt:SetText(FText(text)) end)
        Show(Hud.prompt, true)
    else
        Show(Hud.prompt, false)
    end
end

-- Partes de baixo (as funções vêm mais para frente)
local Coin = { list = {}, anchors = {}, anchorsAt = -100, scale = nil, roll = 0.0, lastSpawn = 0, filled = false }
local Shop = { ivan = nil, pmc = nil, cyl = nil, spot = nil, spotAt = -100, sec = nil, yaw = nil, eDown = false, shown = nil }
local Menu = { open = false, built = false, rows = {}, lmb = false, flash = {}, colors = {}, widgets = {}, keys = {}, pawn = nil, fixAfterPause = false }
local GuestAway = { count = 0, hitAt = {}, cache = {}, cacheAt = -100 }
local Drones = { count = 0 }
local Boards = { list = {}, at = 0, scanAt = -100 }
local Tele = { styled = {}, known = {}, heldRec = nil, go = nil, lmb = false, savedAt = 0, center = nil, sndPlayed = false,
               snd = { owner = nil, comp = nil, mp = nil, failed = false },
               color = { R = 0.55, G = 0.85, B = 1.0, A = 1.0 } }
local TeleMenu = { open = false, built = false, rows = {}, widgets = {}, keys = {}, lmb = false, skip = false,
                   pawn = nil, W = 520, ROW = 58 }
local Bag = { open = false }

-- ===================== PEDRINHAS (TIRO, CHÃO, MONTINHOS) =====================
local Peb = { list = {}, piles = {}, pileAt = 0, stoneScale = nil }

-- Cria uma pedrinha (a pedra do próprio jogo, pequena)
function Peb.Spawn(world, loc, physics)
    local cls = Find(P.Stone)
    local a
    if cls then
        pcall(function() a = world:SpawnActor(cls, loc, { Pitch = 0.0, Yaw = math.random(0, 359) + 0.0, Roll = 0.0 }) end)
    end
    if not Valid(a) then
        -- reserva: pedra solta (só a malha)
        local smaCls = Find("/Script/Engine.StaticMeshActor")
        pcall(function() a = world:SpawnActor(smaCls, loc, { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }) end)
        if not Valid(a) then return nil end
        local rockMesh, rockMat = Res.Asset("rockMesh", P.RockMesh), Res.Asset("rockMat", P.RockMat)
        pcall(function()
            local c = a.StaticMeshComponent
            c:SetMobility(2)
            if rockMesh then c:SetStaticMesh(rockMesh) end
            if rockMat then c:SetMaterial(0, rockMat) end
            c:SetCollisionProfileName(FName("PhysicsActor"), true)
        end)
        LogOnce("pedrareserva", "A pedra do jogo nao apareceu: usando uma pedra simples")
    end
    -- tamanho pela malha da pedra (a mesma do item do jogo): a medida do ator inteiro podia dar errado
    local k = 0.35
    if Res.rockExtent then k = (Config.ShotSize * 0.5) / Res.rockExtent end
    pcall(function() a:SetActorScale3D(V(k, k, k)) end)
    local prim
    pcall(function() prim = a.RootPrimitiveComponent end)
    if not Valid(prim) then pcall(function() prim = a.RootComponent end) end
    -- à mostra, mais clara e sem sumir de longe (objeto pequeno some cedo no jogo)
    pcall(function() a:SetActorHiddenInGame(false) end)
    local bright = Res.Bright(world)
    pcall(function()
        local cls = StaticFindObject("/Script/Engine.StaticMeshComponent")
        local comps = a:K2_GetComponentsByClass(cls)
        for i = 1, comps:GetArrayNum() do
            local c = comps[i]
            if c and c:IsValid() then
                pcall(function() c:SetVisibility(true, false) end)
                pcall(function() c:SetHiddenInGame(false, false) end)
                pcall(function() c:SetCullDistance(0.0) end)
                if bright then pcall(function() c:SetMaterial(0, bright) end) end
            end
        end
    end)
    if physics then
        pcall(function() a.bUseDynamicCCD = true end)
        pcall(function() a:SetSimulatePhysics(true) end)
        pcall(function() prim:SetSimulatePhysics(true) end)
        pcall(function() prim:SetUseCCD(true, FName("None")) end)
    else
        pcall(function() a:SetSimulatePhysics(false) end)
        pcall(function() prim:SetSimulatePhysics(false) end)
    end
    return a, prim
end

function Peb.Loc(p)
    local l
    if Valid(p.prim) then pcall(function() local q = p.prim:K2_GetComponentLocation() l = V(q.X, q.Y, q.Z) end) end
    if not l then pcall(function() local q = p.actor:K2_GetActorLocation() l = V(q.X, q.Y, q.Z) end) end
    return l
end

function Peb.Destroy(p)
    pcall(function() p.actor:K2_DestroyActor() end)
end

-- Atira: a pedrinha sai do centro da tela para onde você mira
function Peb.Shoot(pawn, world, power)
    local cm = cachedPC.PlayerCameraManager
    local cl, cr
    pcall(function() local q = cm:GetCameraLocation() cl = V(q.X, q.Y, q.Z) end)
    pcall(function() local q = cm:GetCameraRotation() cr = { Pitch = q.Pitch, Yaw = q.Yaw, Roll = 0.0 } end)
    if not (cl and cr) then return false end
    local fwd = Forward(cr)
    local start = Add(cl, Mul(fwd, 55.0))
    -- não nasce dentro da parede
    local block = Trace(pawn, cl, start)
    if block and block.actor then
        local ba = Addr(block.actor)
        if ba == Addr(pawn) or ClassName(block.actor) == "BP_Flashlight_C" then block = nil end
    end
    if block then start = Add(cl, Mul(fwd, math.max(25.0, Len(Sub(block.loc, cl)) - 8.0))) end
    local a, prim = Peb.Spawn(world, start, true)
    if not a then Log("Nao consegui criar a pedrinha do tiro") return false end
    local speed = Config.MinSpeed + (Config.MaxSpeed - Config.MinSpeed) * power
    local vel = Mul(fwd, speed)
    local ok = pcall(function() a:SetLinearVelocity(vel) end)
    if not ok then pcall(function() prim:SetPhysicsLinearVelocity(vel, false, FName("None")) end) end
    pcall(function() prim:SetPhysicsAngularVelocityInDegrees(V(math.random(-400, 400), math.random(-400, 400), 0), false, FName("None")) end)
    -- o jogo trata como coisa que você jogou (as IAs reagem)
    pcall(function() a.InteractiveComponent.CharacterWhoThrew = pawn end)
    local trail
    if Config.Trail and NFL() then
        local fx = Fx.Get(P.FxTrail)
        if fx then
            local ok2, err2 = pcall(function()
                trail = NFL():SpawnSystemAttached(fx, prim, FName("None"), V(0, 0, 0), { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }, 0, true, true, 0, true)
            end)
            if ok2 and Valid(trail) then
                pcall(function() trail:SetWorldScale3D(V(0.25, 0.25, 0.25)) end)
            else
                trail = nil
                if not ok2 then LogOnce("rastro", "Rastro da pedrinha nao funcionou: " .. tostring(err2)) end
            end
        end
    end
    table.insert(Peb.list, { actor = a, prim = prim, born = os.clock(), last = start, flying = true, still = nil, shot = true, trail = trail })
    Fx.Sound(P.SndShot, start, world)
    Fx.Sound(P.SndWhoosh, start, world)
    Fx.Effect(P.FxDust, Add(cl, Mul(fwd, 45.0)), cr, 0.12, world)
    LogOnce("tiro", string.format("Primeiro tiro: forca %.0f%%, %.0f m/s", power * 100, speed / 100))
    return true
end

-- Pedrinhas em voo e no chão: impacto, IA atingida, pegar de volta, sumir
function Peb.Update(pawn, world)
    local now = os.clock()
    local pl
    pcall(function() local q = pawn:K2_GetActorLocation() pl = V(q.X, q.Y, q.Z) end)
    local keep = {}
    for _, p in ipairs(Peb.list) do
        local alive = Valid(p.actor)
        local loc = alive and Peb.Loc(p) or nil
        if alive and loc then
            if p.flying then
                local hit = Trace(pawn, p.last, loc)
                if hit and hit.actor and Addr(hit.actor) == Addr(p.actor) then hit = nil end
                local guest = GuestAway.Near(loc, p.last)
                if not guest and hit and hit.actor and GuestAway.Is(hit.actor) then guest = hit.actor end
                if guest then
                    p.flying = false
                    if Valid(p.trail) then pcall(function() p.trail:Deactivate() end) end
                    GuestAway.Hit(guest, world, pawn)
                    hit = nil
                end
                local drone = (not guest) and Drones.Near(loc, p.last, hit and hit.actor) or nil
                if drone then
                    p.flying = false
                    if Valid(p.trail) then pcall(function() p.trail:Deactivate() end) end
                    Drones.Hit(drone, world)
                    hit = nil
                end
                if hit then
                    p.flying = false
                    if Valid(p.trail) then pcall(function() p.trail:Deactivate() end) end
                    local rot = hit.normal and DirRot(hit.normal) or nil
                    Fx.Effect(P.FxHit, hit.loc, rot, 0.6, world)
                    Fx.Sound(P.SndHit, hit.loc, world)
                    Fx.Noise(world, hit.loc, pawn)
                    local who = hit.actor
                    if Valid(who) and (IsA(who, "/Script/HelloNeighbor2.Bot") or IsA(who, "/Script/HelloNeighbor2.BaseCharacter")) and Addr(who) ~= Addr(pawn) then
                        local vel = V(0, 0, 0)
                        if Valid(p.prim) then pcall(function() local q = p.prim:GetPhysicsLinearVelocity(FName("None")) vel = V(q.X, q.Y, q.Z) end) end
                        local ok = true
                        if Config.HitReaction then
                            ok = pcall(function() who:OnCharacterThrowToCharacter(pawn, who, Mul(vel, 0.1), hit.raw, p.actor) end)
                        end
                        local nm = ClassName(who):gsub("^CH_", ""):gsub("_C$", "")
                        Log("Pedrinha acertou " .. nm .. (ok and "" or " (o jogo nao reagiu)"))
                    end
                elseif now - p.born > 6 then
                    p.flying = false
                    if Valid(p.trail) then pcall(function() p.trail:Deactivate() end) end
                end
                p.last = loc
            end
            -- parada no chão?
            local speed = 0
            if Valid(p.prim) then pcall(function() speed = Len(p.prim:GetPhysicsLinearVelocity(FName("None"))) end) end
            if speed < 20 then p.still = p.still or now else p.still = nil end
            local d = pl and Len(Sub(loc, pl)) or 1e9
            local canPick = (not p.flying) and ((p.still and now - p.still > 0.4) or not p.shot)
            if canPick and d < Config.CollectRadius and Save.ammo < Config.MaxAmmo then
                local gain = p.gain or 1
                Peb.Destroy(p)
                AddAmmo(gain)
                Fx.Sound(P.SndPick, loc, world)
            elseif p.shot and now - p.born > Config.PebbleLife then
                Peb.Destroy(p)
            else
                table.insert(keep, p)
            end
        end
    end
    Peb.list = keep
end

-- Pedrinha nossa que você pegou com E (foi para a bolsa) vira munição
function Peb.FromInventory(pawn)
    if #Peb.list == 0 then return end
    local mine = {}
    for _, p in ipairs(Peb.list) do mine[Addr(p.actor) or 0] = p end
    pcall(function()
        local inv = pawn.InventoryComponent
        local items = inv.m_Items
        for i = 1, items:GetArrayNum() do
            local a
            pcall(function() a = items[i].Actor end)
            local p = Valid(a) and mine[Addr(a)] or nil
            if p then
                pcall(function() inv:RemoveItemByPtr(a) end)
                Peb.Destroy(p)
                p.actor = nil
                AddAmmo(p.gain or 1)
            end
        end
    end)
end

-- Montinho de pedrinhas num lugar aberto perto de você (de vez em quando)
function Peb.MakePile(pawn, world, near)
    local pl
    pcall(function() local q = pawn:K2_GetActorLocation() pl = V(q.X, q.Y, q.Z) end)
    if not pl then return false end
    for _ = 1, 8 do
        local ang = math.random() * math.pi * 2
        local dist = near and math.random(120, 220) or math.random(900, 2000)
        local x, y = pl.X + math.cos(ang) * dist, pl.Y + math.sin(ang) * dist
        local ground = Trace(pawn, V(x, y, pl.Z + 500.0), V(x, y, pl.Z - 1500.0))
        if ground and (not ground.normal or ground.normal.Z > 0.7) then
            local g = ground.loc
            local roof = Trace(pawn, V(g.X, g.Y, g.Z + 30.0), V(g.X, g.Y, g.Z + 1200.0))
            if not roof or near then
                local pile = { pieces = {} }
                for k = 1, Config.PilePieces do
                    local off = V(math.random(-12, 12), math.random(-12, 12), 2.0)
                    local a, prim = Peb.Spawn(world, Add(g, off), false)
                    if a then
                        table.insert(Peb.list, { actor = a, prim = prim, born = os.clock(), last = g, flying = false,
                            still = os.clock(), shot = false, gain = Config.PilePerPiece })
                    end
                end
                return true
            end
        end
    end
    return false
end

-- ===================== ESTILINGUE NO MUNDO =====================
-- Põe o estilingue no chão na sua frente (cria um, se não existir)
local function PlaceNear(pawn, world, a)
    local cm = cachedPC.PlayerCameraManager
    local cl, fwd
    pcall(function() local q = cm:GetCameraLocation() cl = V(q.X, q.Y, q.Z) end)
    pcall(function() local q = cm:GetCameraRotation() fwd = Forward({ Pitch = 0.0, Yaw = q.Yaw, Roll = 0.0 }) end)
    if not (cl and fwd) then Log("Nao consegui ver a camera para colocar o estilingue") return nil end
    local target = Add(cl, Mul(fwd, 140.0))
    local wall = Trace(pawn, cl, target)
    if wall then target = Add(cl, Mul(fwd, math.max(40.0, Len(Sub(wall.loc, cl)) - 35.0))) end
    local ground = Trace(pawn, target, V(target.X, target.Y, target.Z - 400.0))
    local spot = ground and V(ground.loc.X, ground.loc.Y, ground.loc.Z + 12.0) or target
    if not Valid(a) then
        local cls = Find(P.Flash)
        if not cls then Log("Nao achei o item base (lanterna) no jogo") return nil end
        pcall(function() a = world:SpawnActor(cls, spot, { Pitch = 0.0, Yaw = math.random(0, 359) + 0.0, Roll = 0.0 }) end)
        if not Valid(a) then Log("Nao consegui criar o estilingue") return nil end
    else
        pcall(function() a:K2_SetActorLocation(spot, false, {}, true) end)
    end
    return a
end

-- ===================== MIRA E TIRO =====================
local Aim = { state = "idle", t0 = 0, lastShot = -100, power = 0, snapAt = nil, snapFrom = 0, fov = nil, pose = false, empty = false }

local function LMB()
    local down = false
    local ok = pcall(function() down = cachedPC:IsInputKeyDown({ KeyName = FName("LeftMouseButton") }) == true end)
    if not ok then LogOnce("lmb", "Nao consegui ler o botao esquerdo do mouse") end
    return down
end

local function SetAimPose(pawn, on)
    if on == Aim.pose then return end
    Aim.pose = on
    if on then
        local bs = Res.Asset("aimHands", P.AimHands)
        if bs then
            local ok, err = pcall(function() pawn:SetCustomAnimHands(bs) end)
            if not ok then LogOnce("poseerro", "Pose de mira nao funcionou: " .. tostring(err)) end
        end
        local base
        pcall(function() base = pawn.Camera.FieldOfView end)
        if type(base) == "number" and base > 30 then
            Aim.fov = base
            pcall(function() pawn:SetFOV(base - Config.AimZoom, 8.0) end)
        end
    else
        local ok = pcall(function() pawn:SetCustomAnimHands(nil) end)
        if not ok then
            local fb = Res.Asset("flashHands", P.FlashHands)
            if fb then pcall(function() pawn:SetCustomAnimHands(fb) end) end
        end
        if Aim.fov then pcall(function() pawn:ResetFOV(8.0) end) end
        Aim.fov = nil
    end
end

local function Busy(pawn)
    if Menu.open or TeleMenu.open then return true end
    local busy = false
    pcall(function() busy = pawn:IsInventoryOpened() == true end)
    if busy then return true end
    pcall(function()
        local st = pawn:GetState()
        if type(st) == "number" and st ~= 0 then busy = true end
    end)
    pcall(function() if GSL():IsGamePaused(pawn) then busy = true end end)
    return busy
end

function Aim.Update(pawn, world, heldRec, dt)
    local now = os.clock()
    local busy = heldRec ~= nil and Busy(pawn)
    if busy and Aim.state == "pull" then
        Aim.state = "idle"
        SetAimPose(pawn, false)
    end
    local down = heldRec and not busy and LMB()
    local loaded = Save.ammo > 0
    if Aim.state == "idle" then
        if down and now - Aim.lastShot > Config.Cooldown then
            if loaded then
                Aim.state, Aim.t0 = "pull", now
                SetAimPose(pawn, true)
                Fx.Sound(P.SndPull, Peb.HandLoc(pawn) or V(0, 0, 0), world)
            end
        end
    elseif Aim.state == "pull" then
        Aim.power = math.min(1.0, (now - Aim.t0) / Config.PullTime)
        if not heldRec then
            Aim.state = "idle"
            SetAimPose(pawn, false)
        elseif not down then
            local p = math.max(0.15, Aim.power)
            if Peb.Shoot(pawn, world, p) then
                AddAmmo(-1)
                pcall(function() cachedPC:AddPitchInput(-0.35) end)
            end
            Aim.lastShot = now
            Aim.state, Aim.snapAt, Aim.snapFrom = "snap", now, Aim.power
        end
    elseif Aim.state == "snap" then
        if now - Aim.snapAt > 0.3 then
            Aim.state = "idle"
            SetAimPose(pawn, false)
        end
    end
    -- elástico
    if heldRec then
        local pull = 0.0
        if Aim.state == "pull" then
            pull = Aim.power
        elseif Aim.state == "snap" then
            local t = now - Aim.snapAt
            if t < 0.06 then pull = Aim.snapFrom * (1 - t / 0.06)
            else pull = -0.12 * math.exp(-(t - 0.06) * 14) * math.cos((t - 0.06) * 40) end
        end
        Sling.Pose(heldRec, pull, Save.ammo > 0 and Aim.state ~= "snap")
    end
    return Aim.state == "pull" and Aim.power or nil
end

function Peb.HandLoc(pawn)
    local l
    pcall(function() local q = pawn:K2_GetActorLocation() l = V(q.X, q.Y, q.Z + 40.0) end)
    return l
end

-- ===================== RELÓGIO, TECLAS, MAPA =====================
-- Hora do jogo (o DayNightMod avisa a hora; sem ele, lê o relógio do jogo)
local function GameHour()
    local h
    pcall(function()
        local txt = ModRef:GetSharedVariable("HN2_Clock")
        if type(txt) == "string" then
            local hh, mm = txt:match("(%d+):(%d+)")
            if hh then h = tonumber(hh) + tonumber(mm) / 60 end
        end
    end)
    if h then return h end
    pcall(function()
        for _, sky in ipairs(FindAllOf("UltraDynamicSky") or {}) do
            if sky:IsValid() then
                local out = {}
                local ts = sky.m_pGameTimeSubsystem
                if ts and ts:IsValid() then
                    ts:GetCurrentTime(out)
                    if out.Hours then h = out.Hours + (out.Minutes or 0) / 60 break end
                end
            end
        end
    end)
    return h
end

local keyCache = {}
local function KeyDown(name)
    if not Valid(cachedPC) then return false end
    local k = keyCache[name]
    if not k then k = { KeyName = FName(name) } keyCache[name] = k end
    local down = false
    pcall(function() down = cachedPC:IsInputKeyDown(k) == true end)
    return down
end

local function PawnLoc(pawn)
    local l
    pcall(function() local q = pawn:K2_GetActorLocation() l = V(q.X, q.Y, q.Z) end)
    return l
end

local function OnMainMap(world, pawn)
    for _, o in ipairs({ world, pawn }) do
        local n = ""
        pcall(function() n = o:GetFullName() end)
        if n:find("RavenBrooks", 1, true) then return true end
    end
    return false
end

-- ===================== MOEDAS =====================
function Coin.Setup()
    if Coin.scale then return true end
    local mesh = Res.Asset("coinMesh", P.CoinMesh)
    if not mesh then LogOnce("semmoeda", "Nao achei a moeda do jogo (SM_GoldenCoin)") return false end
    pcall(function()
        local b = mesh:GetBounds()
        local e = b.BoxExtent
        local big = math.max(e.X, e.Y, e.Z)
        if big > 0.01 then Coin.scale = (Config.CoinSize * 0.5) / big end
        -- o lado mais fino é a "cara" da moeda: ela fica em pé, girando
        if e.Z <= e.X and e.Z <= e.Y then Coin.roll = 90.0 else Coin.roll = 0.0 end
    end)
    if Coin.scale then LogOnce("moedaok", string.format("Moedas prontas (tamanho %.0f cm)", Config.CoinSize)) end
    return Coin.scale ~= nil
end

-- As moedas aparecem perto das casas (portas): no chão, nos quintais ou em cima dos telhados
function Coin.Anchors()
    if #Coin.anchors > 0 and os.clock() - Coin.anchorsAt < 90 then return Coin.anchors end
    Coin.anchorsAt = os.clock()
    local list = {}
    for _, d in ipairs(FindAllOf("BaseDoor") or {}) do
        if d:IsValid() then
            pcall(function() local q = d:K2_GetActorLocation() table.insert(list, V(q.X, q.Y, q.Z)) end)
        end
    end
    Coin.anchors = list
    return list
end

function Coin.FarFromOthers(pt, dist)
    for _, c in ipairs(Coin.list) do
        local dx, dy = c.base.X - pt.X, c.base.Y - pt.Y
        if dx * dx + dy * dy < dist * dist then return false end
    end
    return true
end

function Coin.FindSpot(pawn, pl)
    local anchors = Coin.Anchors()
    if #anchors == 0 then return nil end
    for _ = 1, 8 do
        local a = anchors[math.random(#anchors)]
        local ang, dist = math.random() * math.pi * 2, math.random() * Config.CoinSpread
        local x, y = a.X + math.cos(ang) * dist, a.Y + math.sin(ang) * dist
        local hit = Trace(pawn, V(x, y, a.Z + 3000.0), V(x, y, a.Z - 3000.0))
        if hit and (not hit.normal or hit.normal.Z > 0.55) then
            local bad = false
            if hit.comp and ClassName(hit.comp):find("Foliage", 1, true) then bad = true end
            if hit.actor and (IsA(hit.actor, "/Script/Engine.Pawn") or ClassName(hit.actor):find("Water", 1, true)) then bad = true end
            local pt = V(hit.loc.X, hit.loc.Y, hit.loc.Z + Config.CoinHover)
            local px, py = pt.X - pl.X, pt.Y - pl.Y
            if px * px + py * py < 1500.0 * 1500.0 then bad = true end
            if not bad and Coin.FarFromOthers(pt, 800.0) then return pt end
        end
    end
    return nil
end

function Coin.Spawn(world, loc)
    local cls = Lib("/Script/Engine.StaticMeshActor")
    local mesh, mat = Res.Asset("coinMesh", P.CoinMesh), Res.Asset("coinMat", P.CoinMat)
    if not (cls and mesh) then return nil end
    local yaw = math.random(0, 359) + 0.0
    local a
    pcall(function() a = world:SpawnActor(cls, loc, { Pitch = 0.0, Yaw = yaw, Roll = Coin.roll }) end)
    if not Valid(a) then return nil end
    pcall(function()
        local c = a.StaticMeshComponent
        c:SetMobility(2)
        c:SetStaticMesh(mesh)
        if mat then c:SetMaterial(0, mat) end
        c:SetCollisionEnabled(0)
        c:SetCullDistance(0.0)
    end)
    pcall(function() a:SetActorEnableCollision(false) end)
    local k = Coin.scale or 1.0
    pcall(function() a:SetActorScale3D(V(k, k, k)) end)
    local c = { actor = a, base = loc, yaw = yaw, phase = math.random() * 6.28 }
    table.insert(Coin.list, c)
    return c
end

function Coin.Update(pawn, world, dt)
    if not Coin.Setup() then return end
    local now = os.clock()
    local pl = PawnLoc(pawn)
    if not pl then return end
    local keep = {}
    local r2 = Config.CoinRadius * Config.CoinRadius
    for _, c in ipairs(Coin.list) do
        if Valid(c.actor) then
            c.yaw = (c.yaw + Config.CoinSpin * dt) % 360
            local z = c.base.Z + math.sin(now * 2.2 + c.phase) * 8.0
            pcall(function()
                c.actor:K2_SetActorLocationAndRotation(V(c.base.X, c.base.Y, z), { Pitch = 0.0, Yaw = c.yaw, Roll = Coin.roll }, false, {}, true)
            end)
            local dx, dy, dz = c.base.X - pl.X, c.base.Y - pl.Y, z - pl.Z
            if dx * dx + dy * dy < r2 and math.abs(dz) < 150 then
                pcall(function() c.actor:K2_DestroyActor() end)
                AddCoins(1)
                Fx.Sound(P.SndCoin, V(c.base.X, c.base.Y, z), world)
            else
                table.insert(keep, c)
            end
        end
    end
    Coin.list = keep
    -- repõe: sempre CoinCount moedas no mapa (uma por quadro)
    if #Coin.list < Config.CoinCount and now - Coin.lastSpawn > 0.05 then
        Coin.lastSpawn = now
        local pt = Coin.FindSpot(pawn, pl)
        if pt and Coin.Spawn(world, pt) and not Coin.filled and #Coin.list >= Config.CoinCount then
            Coin.filled = true
            Log(string.format("%d moedas espalhadas pelo mapa", #Coin.list))
        end
    end
end

-- ===================== LOJA DO IVAN (CASA DA ÁRVORE) =====================
local ITEMS = {
    { key = "sling", name = "[1]  SLINGSHOT", desc = "Hold and release LMB to shoot", icon = "estilingue_icone.png" },
    { key = "pebbles", name = "[2]  PEBBLES x" .. Config.PackPebbles, desc = "Ammo for the slingshot", icon = "pedrinhas_icone.png" },
    { key = "hammer", name = "[3]  HAMMER", desc = "The hammer from the forest", icon = "martelo_icone.png" },
    { key = "plank", name = "[4]  WOODEN PLANK", desc = "A plank for the hammer", icon = "tabua_icone.png" },
    { key = "tele", name = "[5]  TELEPORTER", desc = "Go to any house - recharges in " .. math.floor(Config.TeleRecharge) .. " s", icon = "teleporte_icone.png" },
}
local PRICES = { sling = Config.PriceSlingshot, pebbles = Config.PricePebbles,
                 hammer = Config.PriceHammer, plank = Config.PricePlank, tele = Config.PriceTeleporter }
local function Price(key) return PRICES[key] or 0 end
local NUMKEYS = { { "One", "NumPadOne" }, { "Two", "NumPadTwo" }, { "Three", "NumPadThree" },
                  { "Four", "NumPadFour" }, { "Five", "NumPadFive" }, { "Six", "NumPadSix" },
                  { "Seven", "NumPadSeven" }, { "Eight", "NumPadEight" }, { "Nine", "NumPadNine" } }

-- Você tem um item desse tipo (na mão ou na bolsa)?
local function HasItem(pawn, word)
    local yes = false
    pcall(function()
        local items = pawn.InventoryComponent.m_Items
        for i = 1, items:GetArrayNum() do
            local a
            pcall(function() a = items[i].Actor end)
            if Valid(a) and ClassName(a):find(word, 1, true) then yes = true break end
        end
    end)
    if not yes then
        pcall(function()
            local h = pawn.InventoryComponent.HoldingActor.Actor
            if Valid(h) and ClassName(h):find(word, 1, true) then yes = true end
        end)
    end
    return yes
end

function Shop.IsOpen()
    local h = GameHour()
    if not h then return true end
    return h >= Config.ShopOpenHour and h < Config.ShopCloseHour
end

-- Lugar do Ivan: chão livre perto do ponto da casa da árvore
function Shop.FindSpot(pawn)
    local c = Config.ShopSpot
    local best, bestScore
    for ring = 0, 3 do
        local r = ring * 45.0
        local steps = ring == 0 and 1 or 8
        for k = 0, steps - 1 do
            local ang = k / steps * math.pi * 2
            local x, y = c.X + math.cos(ang) * r, c.Y + math.sin(ang) * r
            local floor = Trace(pawn, V(x, y, c.Z + 40.0), V(x, y, c.Z - 260.0))
            if floor and (not floor.normal or floor.normal.Z > 0.8) then
                local free = 0
                for j = 0, 7 do
                    local a2 = j / 8 * math.pi * 2
                    local from = V(x, y, floor.loc.Z + 100.0)
                    local to = V(x + math.cos(a2) * 45.0, y + math.sin(a2) * 45.0, floor.loc.Z + 100.0)
                    if not Trace(pawn, from, to) then free = free + 1 end
                end
                local score = free * 10 - r * 0.05
                if free >= 6 and (not bestScore or score > bestScore) then
                    best, bestScore = V(x, y, floor.loc.Z), score
                end
            end
        end
    end
    return best
end

function Shop.MakeIvan(world)
    local cls = Lib("/Script/Engine.StaticMeshActor")
    if not (cls and Res.pmc) then return false end
    local a
    pcall(function() a = world:SpawnActor(cls, Shop.spot, { Pitch = 0.0, Yaw = Shop.yaw or 0.0, Roll = 0.0 }) end)
    if not Valid(a) then LogOnce("ivanspawn", "Nao consegui criar o Ivan") return false end
    pcall(function() a.StaticMeshComponent:SetMobility(2) end)
    pcall(function() a:SetActorHiddenInGame(true) end)  -- aparece quando estiver pronto
    local pmc = AddComp(a, Res.pmc, nil)
    if not pmc then pcall(function() a:K2_DestroyActor() end) return false end
    -- corpo sólido e invisível: você não atravessa o Ivan e o E não pega coisas atrás dele
    local cyl = AddComp(a, Res.smc, nil)
    local mesh = Res.Asset("cylinder", P.Cylinder)
    if cyl and mesh then
        pcall(function() cyl:SetStaticMesh(mesh) end)
        SetRel(cyl, V(0, 0, 66.0), nil, V(0.5, 0.5, 1.32))
        pcall(function() cyl:SetHiddenInGame(true, false) end)
        pcall(function() cyl:SetCollisionProfileName(FName("BlockAll"), true) end)
        pcall(function() cyl:SetCollisionEnabled(3) end)
    end
    Shop.ivan, Shop.pmc, Shop.cyl, Shop.sec, Shop.shown = a, pmc, cyl, 1, nil
    return true
end

-- Monta uma parte do Ivan (cabeça, tronco, pernas, acessórios) por quadro
function Shop.NextSection(world)
    local i = Shop.sec
    local r = IvanModel[i]
    if r then
        local nm = tostring(r.nome)
        local ok, err = pcall(function()
            local mesh = BuildPart(r)
            Shop.pmc:CreateMeshSection(i - 1, mesh.pos, mesh.tri, mesh.nor, mesh.uv, {}, {}, false)
        end)
        if not ok then LogOnce("ivansec" .. nm, "Ivan: a parte " .. nm .. " nao montou: " .. tostring(err)) end
        local tex = Res.Tex(world, "ivan_" .. nm, r.textura)
        local mat = tex and Res.CharMat(world, tex, "Ivan_" .. nm)
        if mat then
            pcall(function() Shop.pmc:SetMaterial(i - 1, mat) end)
            table.insert(Res.extra, mat)
        else
            LogOnce("ivantex" .. nm, "Ivan: sem textura/material para " .. nm)
        end
    end
    Shop.sec = i + 1
    if Shop.sec > #IvanModel then
        Shop.sec = nil
        Res.Hold()
        Log(string.format("Ivan pronto na casa da arvore (%.0f, %.0f, %.0f)", Shop.spot.X, Shop.spot.Y, Shop.spot.Z))
    end
end

function Shop.CanBuy(key, pawn)
    if key == "sling" then
        if Sling.Owned(pawn) or next(Sling.styled) ~= nil then return false, "OWNED" end
    elseif key == "pebbles" then
        if Save.ammo >= Config.MaxAmmo then return false, "FULL" end
    elseif key == "hammer" then
        if HasItem(pawn, "BP_Hammer") then return false, "OWNED" end
    elseif key == "tele" then
        if Save.teleOwned and (HasItem(pawn, "BP_Binoculars") or Tele.Count() > 0) then return false, "OWNED" end
    end
    if Save.coins < Price(key) then return false, "NOT ENOUGH COINS" end
    return true, nil
end

-- A tábua do jogo foi feita para ficar pregada: solta, ela some sozinha em 0,5 s
-- (LifespanWhenUnnailed). Sumindo na sua mão, o jogo fecha. As tábuas ficam para sempre.
local function KeepBoard(a)
    pcall(function() a.LifespanWhenUnnailed = 0.0 end)
    pcall(function() a:SetLifeSpan(0.0) end)
end

function Boards.Add(a)
    KeepBoard(a)
    for _, b in ipairs(Boards.list) do if Addr(b) == Addr(a) then return end end
    table.insert(Boards.list, a)
end

-- Logo depois de carregar o mapa principal: as tábuas que voltaram do jogo salvo também ficam
-- (só se você já comprou alguma tábua; as da floresta não são tocadas)
function Boards.Guard(age, onMap)
    if not (onMap and Save.boards > 0 and age < 12) then return end
    local now = os.clock()
    if now - Boards.scanAt < 1.0 then return end
    Boards.scanAt = now
    for _, a in ipairs(FindAllOf("BP_Board_C") or {}) do
        if a and a:IsValid() then
            local nm = ""
            pcall(function() nm = a:GetFName():ToString() end)
            if not nm:find("^Default__") then Boards.Add(a) end
        end
    end
end

function Boards.Update()
    if #Boards.list == 0 then return end
    local now = os.clock()
    if now - Boards.at < 0.2 then return end
    Boards.at = now
    local keep = {}
    for _, a in ipairs(Boards.list) do
        if Valid(a) then
            pcall(function() a:SetLifeSpan(0.0) end)
            table.insert(keep, a)
        end
    end
    Boards.list = keep
end

-- Item do jogo direto para a bolsa (e para a mão); se o jogo não deixar, ele fica na sua frente
function Shop.GiveItem(path, pawn, world)
    local cls = Find(path)
    if not cls then LogOnce("semitem" .. path, "Nao achei no jogo: " .. path) return nil end
    local pl = PawnLoc(pawn)
    if not pl then return nil end
    local a
    pcall(function() a = world:SpawnActor(cls, V(pl.X, pl.Y, pl.Z + 30.0), { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }) end)
    if not Valid(a) then LogOnce("naocriou" .. path, "Nao consegui criar " .. path) return nil end
    if path == P.Board then Boards.Add(a) end
    local ok = pcall(function() pawn:ForceAddToInventory(a, true) end)
    if not ok then
        LogOnce("forceadd" .. path, "O jogo nao deixou por o item direto na bolsa: ele ficou na sua frente (E para pegar)")
        PlaceNear(pawn, world, a)
    end
    return a
end

function Shop.Buy(key, pawn, world)
    if not Shop.CanBuy(key, pawn) then Menu.Flash(key, false) return end
    if key == "sling" then
        if not Shop.GiveItem(P.Flash, pawn, world) then Menu.Flash(key, false) return end
        Save.given = true
    elseif key == "pebbles" then
        AddAmmo(Config.PackPebbles)
    elseif key == "hammer" then
        if not Shop.GiveItem(P.Hammer, pawn, world) then Menu.Flash(key, false) return end
    elseif key == "plank" then
        if not Shop.GiveItem(P.Board, pawn, world) then Menu.Flash(key, false) return end
        Save.boards = Save.boards + 1
    elseif key == "tele" then
        local a = Shop.GiveItem(P.Bino, pawn, world)
        if not a then Menu.Flash(key, false) return end
        -- novinho: pronto para usar
        Save.teleOwned, Save.teleWait = true, 0
        Tele.known[Addr(a) or 0] = true
        Tele.Restyle(a, world)
    end
    AddCoins(-Price(key))
    Log(string.format("Loja: comprou %s (moedas: %d, pedrinhas: %d)", key, math.floor(Save.coins), math.floor(Save.ammo)))
    Menu.Flash(key, true)
    Fx.Sound(P.SndCash, Shop.spot or PawnLoc(pawn) or V(0, 0, 0), world)
end

-- ===================== MENU DE COMPRAS =====================
local MW, MH = 600, 548

local function Box(r, g, b, a)
    local img = StaticConstructObject(StaticFindObject("/Script/UMG.Image"), Hud.widget.WidgetTree)
    pcall(function() img:SetColorAndOpacity({ R = r, G = g, B = b, A = a }) end)
    return img
end

local function Icon(world, key, file)
    local img = StaticConstructObject(StaticFindObject("/Script/UMG.Image"), Hud.widget.WidgetTree)
    local t = Res.Tex(world, key, file)
    if t then pcall(function() img:SetBrushFromTexture(t, false) end) end
    return img
end

-- posição a partir do meio da tela (canto de cima, à esquerda)
local function Place(w, x, y, sx, sy) return Slot(w, 0.5, 0.5, 0.0, 0.0, x, y, sx, sy) end

local function SetTxt(tb, txt)
    if Valid(tb) then pcall(function() tb:SetText(FText(txt)) end) end
end

local function Tint(img, r, g, b, a, key)
    local k = string.format("%.2f %.2f %.2f %.2f", r, g, b, a)
    if Menu.colors[key] == k then return end
    Menu.colors[key] = k
    pcall(function() img:SetColorAndOpacity({ R = r, G = g, B = b, A = a }) end)
end

-- Mouse em relação ao meio da tela (mesma medida do HUD)
local function MouseRel(world)
    local wll = Lib("/Script/UMG.Default__WidgetLayoutLibrary")
    if not wll then return nil end
    local m, size, scale
    pcall(function() local q = wll:GetMousePositionOnViewport(world) m = { X = q.X, Y = q.Y } end)
    pcall(function() local q = wll:GetViewportSize(world) size = { X = q.X, Y = q.Y } end)
    pcall(function() scale = wll:GetViewportScale(world) end)
    if not (m and size and type(scale) == "number" and scale > 0) then return nil end
    return m.X - size.X / scale / 2, m.Y - size.Y / scale / 2
end

local function Inside(r, x, y)
    return x ~= nil and x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h
end

-- Menu aberto: aparece o mouse; você e a câmera param (o boneco não recebe os comandos do jogo)
-- keepMode = o jogo pausou: o menu de pausa do jogo cuida do mouse
local function UiMode(on, pawn, keepMode)
    local pc = cachedPC
    if Valid(pawn) then
        if on then pcall(function() pawn:DisableInput(pc) end) else pcall(function() pawn:EnableInput(pc) end) end
    end
    if not Valid(pc) then return end
    if on then
        pcall(function() pc:SetIgnoreLookInput(true) end)
        pcall(function() pc:SetIgnoreMoveInput(true) end)
    else
        pcall(function() pc:ResetIgnoreLookInput() end)
        pcall(function() pc:ResetIgnoreMoveInput() end)
    end
    if keepMode then return end
    pcall(function() pc.bShowMouseCursor = on end)
    local wbl = Lib("/Script/UMG.Default__WidgetBlueprintLibrary")
    if not wbl then return end
    if on then
        local ok = pcall(function() wbl:SetInputMode_GameAndUIEx(pc, Hud.widget, 0, false) end)
        if not ok then pcall(function() wbl:SetInputMode_GameAndUIEx(pc, nil, 0, false) end) end
    else
        pcall(function() wbl:SetInputMode_GameOnly(pc) end)
    end
end

local function TextColor(tb, r, g, b)
    if Valid(tb) then
        pcall(function() tb:SetColorAndOpacity({ SpecifiedColor = { R = r, G = g, B = b, A = 1.0 }, ColorUseRule = 0 }) end)
    end
end

-- Tecla que acabou de ser apertada (a que já estava apertada quando o menu abriu não conta)
local function Pressed(name)
    local d = KeyDown(name)
    local was = Menu.keys[name]
    Menu.keys[name] = d
    return d and was == false
end

function Menu.Show(on)
    for _, w in ipairs(Menu.widgets) do Show(w, on) end
end

function Menu.Build(world)
    if Menu.built and Valid(Menu.bg) then return true end
    if not (Valid(Hud.widget) and Valid(Hud.canvas)) then return false end
    Menu.widgets, Menu.rows, Menu.colors = {}, {}, {}
    local function add(w) table.insert(Menu.widgets, w) return w end
    local L, T = -MW / 2, -MH / 2
    Menu.bg = add(Box(0.03, 0.035, 0.05, 0.93)) Place(Menu.bg, L, T, MW, MH)
    Menu.band = add(Box(1.0, 0.62, 0.15, 1.0)) Place(Menu.band, L, T, MW, 6)
    Menu.title = add(Text(26)) SetTxt(Menu.title, "IVAN'S SHOP") Place(Menu.title, L + 24, T + 18)
    Menu.hours = add(Text(12)) Place(Menu.hours, L + 26, T + 54)
    SetTxt(Menu.hours, string.format("OPEN %d:00 - %d:00     CLICK OR PRESS 1-%d TO BUY", Config.ShopOpenHour, Config.ShopCloseHour, #ITEMS))
    TextColor(Menu.hours, 0.75, 0.75, 0.78)
    Menu.wicon = add(Icon(world, "texCoin", "moeda.png")) Place(Menu.wicon, L + MW - 150, T + 20, 34, 34)
    Menu.wallet = add(Text(24)) Place(Menu.wallet, L + MW - 108, T + 22)
    Menu.lastCoins = nil
    for i, it in ipairs(ITEMS) do
        local y = T + 86 + (i - 1) * 76
        local row = { key = it.key, rect = { x = L + 20, y = y, w = MW - 40, h = 70 } }
        row.bg = add(Box(1, 1, 1, 0.07)) Place(row.bg, L + 20, y, MW - 40, 70)
        row.icon = add(Icon(world, "icon_" .. it.key, it.icon)) Place(row.icon, L + 30, y + 8, 54, 54)
        row.name = add(Text(19)) SetTxt(row.name, it.name) Place(row.name, L + 100, y + 10)
        row.desc = add(Text(11)) SetTxt(row.desc, it.desc) Place(row.desc, L + 100, y + 42)
        TextColor(row.desc, 0.75, 0.75, 0.78)
        row.picon = add(Icon(world, "texCoin", "moeda.png")) Place(row.picon, L + MW - 150, y + 12, 28, 28)
        row.price = add(Text(20)) SetTxt(row.price, tostring(Price(it.key))) Place(row.price, L + MW - 114, y + 12)
        row.state = add(Text(11)) Place(row.state, L + MW - 152, y + 46)
        Menu.rows[i] = row
    end
    local by = T + MH - 54
    Menu.closeBg = add(Box(1, 1, 1, 0.07)) Place(Menu.closeBg, -90, by, 180, 38)
    Menu.closeTxt = add(Text(15)) SetTxt(Menu.closeTxt, "CLOSE   [E]") Place(Menu.closeTxt, -54, by + 9)
    Menu.closeRect = { x = -90, y = by, w = 180, h = 38 }
    Menu.built = true
    Menu.Show(false)
    return true
end

function Menu.Open(pawn, world)
    if not Menu.Build(world) then LogOnce("menufalhou", "O menu da loja nao abriu (HUD indisponivel)") return end
    Menu.open, Menu.flash, Menu.keys, Menu.pawn, Menu.colors = true, {}, {}, pawn, {}
    Menu.lmb = KeyDown("LeftMouseButton")
    Menu.lastCoins = nil
    for _, row in ipairs(Menu.rows) do row.lastState = nil end
    Menu.Show(true)
    UiMode(true, pawn, false)
    Hud.Prompt(nil)
end

function Menu.Close(keepMode)
    if not Menu.open then return end
    Menu.open = false
    Menu.Show(false)
    UiMode(false, Menu.pawn, keepMode)
    Menu.pawn = nil
end

function Menu.Flash(key, good) Menu.flash[key] = { t = os.clock(), good = good } end

function Menu.Update(pawn, world)
    if not Menu.open then return end
    if not (Menu.built and Valid(Menu.bg)) or not Valid(Shop.ivan) or Shop.shown == false then Menu.Close(false) return end
    if Pressed("E") then Menu.Close(false) return end
    local mx, my = MouseRel(world)
    local down = KeyDown("LeftMouseButton")
    local clicked = Menu.lmb and not down
    Menu.lmb = down
    local key
    for i, ks in ipairs(NUMKEYS) do
        if (Pressed(ks[1]) or Pressed(ks[2])) and ITEMS[i] then key = ITEMS[i].key end
    end
    if Menu.lastCoins ~= Save.coins then
        Menu.lastCoins = Save.coins
        SetTxt(Menu.wallet, tostring(math.floor(Save.coins)))
    end
    local now = os.clock()
    for _, row in ipairs(Menu.rows) do
        local hover = Inside(row.rect, mx, my)
        if (hover and clicked) or key == row.key then Shop.Buy(row.key, pawn, world) end
        local can, why = Shop.CanBuy(row.key, pawn)
        local f = Menu.flash[row.key]
        if f and now - f.t < 0.35 then
            if f.good then Tint(row.bg, 0.2, 0.8, 0.3, 0.55, row.key) else Tint(row.bg, 0.9, 0.2, 0.15, 0.55, row.key) end
        elseif hover and can then Tint(row.bg, 1.0, 0.62, 0.15, 0.40, row.key)
        elseif hover then Tint(row.bg, 1.0, 1.0, 1.0, 0.12, row.key)
        else Tint(row.bg, 1.0, 1.0, 1.0, 0.07, row.key) end
        local st = why or ""
        if row.lastState ~= st then
            row.lastState = st
            SetTxt(row.state, st)
            if st == "OWNED" then TextColor(row.state, 0.45, 1.0, 0.5)
            elseif st == "FULL" then TextColor(row.state, 1.0, 0.8, 0.3)
            else TextColor(row.state, 1.0, 0.42, 0.35) end
        end
    end
    local ch = Inside(Menu.closeRect, mx, my)
    Tint(Menu.closeBg, 1.0, 1.0, 1.0, ch and 0.2 or 0.07, "close")
    if ch and clicked then Menu.Close(false) end
end

-- Você está olhando para o Ivan (a mira da câmera passa pelo corpo dele, sem parede no meio)?
function Shop.Looking(pawn)
    local cm = cachedPC and cachedPC.PlayerCameraManager
    if not (Valid(cm) and Shop.spot) then return false end
    local cl, f
    pcall(function() local q = cm:GetCameraLocation() cl = V(q.X, q.Y, q.Z) end)
    pcall(function() local q = cm:GetCameraRotation() f = Forward({ Pitch = q.Pitch, Yaw = q.Yaw, Roll = 0.0 }) end)
    if not (cl and f) then return false end
    local il = Shop.spot
    -- ponto do raio da câmera mais perto do eixo do corpo do Ivan
    local h2 = f.X * f.X + f.Y * f.Y
    if h2 < 0.0001 then return false end
    local t = ((il.X - cl.X) * f.X + (il.Y - cl.Y) * f.Y) / h2
    if t < 0 or t > Config.ShopReach + 60.0 then return false end
    local px, py, pz = cl.X + f.X * t, cl.Y + f.Y * t, cl.Z + f.Z * t
    local dx, dy, h = px - il.X, py - il.Y, pz - il.Z
    if dx * dx + dy * dy > 45.0 * 45.0 or h < -10.0 or h > 165.0 then return false end
    -- parede (ou outra coisa) entre você e ele
    local hit = Trace(pawn, cl, V(px, py, pz))
    if hit and hit.actor and Addr(hit.actor) ~= Addr(Shop.ivan) and Len(Sub(hit.loc, cl)) < t - 45.0 then return false end
    return true
end

-- Ivan: aparece das 8h às 18h, olha para você; olhando para ele, E abre a loja
function Shop.Update(pawn, world, dt)
    if not IvanModel then return end
    local pl = PawnLoc(pawn)
    if not pl then return end
    local c = Config.ShopSpot
    local fx, fy = pl.X - c.X, pl.Y - c.Y
    if fx * fx + fy * fy < 15000.0 * 15000.0 then
        if not Shop.spot then
            if os.clock() - Shop.spotAt > 5 then
                Shop.spotAt = os.clock()
                Shop.spot = Shop.FindSpot(pawn)
                if not Shop.spot then LogOnce("ivanspot", "Ainda nao achei o chao da casa da arvore (tento de novo)") end
            end
            return
        end
        if not Valid(Shop.ivan) then
            Shop.ivan = nil
            if Res.Get(world) then Shop.MakeIvan(world) end
            return
        end
    end
    if not Valid(Shop.ivan) then Hud.Prompt(nil) return end
    if Shop.sec then Shop.NextSection(world) return end
    -- aberto / fechado (fechado: o Ivan não está lá)
    local open = Shop.IsOpen()
    if open ~= Shop.shown then
        Shop.shown = open
        pcall(function() Shop.ivan:SetActorHiddenInGame(not open) end)
        pcall(function() Shop.ivan:SetActorEnableCollision(open) end)
        if not open and Menu.open then Menu.Close(false) end
    end
    -- olha para você e respira
    local now = os.clock()
    local il = Shop.spot
    local tx, ty = pl.X - il.X, pl.Y - il.Y
    local d2 = tx * tx + ty * ty
    if open and d2 < 1500.0 * 1500.0 and d2 > 1.0 then
        local want = math.deg(math.atan(ty, tx))
        local cur = Shop.yaw or want
        local diff = (want - cur + 540) % 360 - 180
        local step = 200.0 * dt
        if math.abs(diff) <= step then cur = want else cur = cur + (diff > 0 and step or -step) end
        Shop.yaw = cur
        pcall(function() Shop.ivan:K2_SetActorRotation({ Pitch = 0.0, Yaw = cur, Roll = 0.0 }, false) end)
        if Valid(Shop.pmc) then
            pcall(function() Shop.pmc:SetRelativeScale3D(V(1.0, 1.0, 1.0 + 0.008 * math.sin(now * 2.1))) end)
        end
    end
    -- falar com o Ivan (fechar o menu é com o próprio menu)
    local dz = pl.Z - (il.Z + 90.0)
    local near = d2 < Config.ShopReach * Config.ShopReach and math.abs(dz) < 200
    local e = KeyDown("E")
    local pressed = e and not Shop.eDown
    Shop.eDown = e
    if Menu.open then
        Hud.Prompt(nil)
        if d2 > (Config.ShopReach * 1.8) ^ 2 or math.abs(dz) > 300 then Menu.Close(false) end
        return
    end
    if TeleMenu.open then Hud.Prompt(nil) return end
    if near then
        if open then
            -- só abre olhando para o Ivan (E em outra coisa perto dele não abre a loja)
            if Shop.Looking(pawn) then
                Hud.Prompt("[E]   IVAN'S SHOP")
                if pressed then Menu.Open(pawn, world) end
            else
                Hud.Prompt(nil)
            end
        else
            Hud.Prompt(string.format("SHOP CLOSED  -  OPEN %d:00 - %d:00", Config.ShopOpenHour, Config.ShopCloseHour))
        end
    else
        Hud.Prompt(nil)
    end
end

-- ===================== TELETRANSPORTADOR (O BINÓCULO DO JOGO VESTIDO DE TELETRANSPORTADOR) =====================
-- É teletransportador: o binóculo que a loja deu e os binóculos que estão com você (mão e bolsa) depois de
-- comprar um. O binóculo que já existe no mapa continua binóculo.

-- Material com a textura do teletransportador (mestre de itens do jogo)
function Tele.Mat(world)
    if Valid(Res.matTele) then return Res.matTele end
    Res.matTele = nil
    local tex = Res.Tex(world, "texTele", "teleporte.png")
    local m = tex and Res.Mat(world, tex, "Teletransportador")
    if m then
        Res.matTele = m
        Res.Hold()
    end
    return m
end

-- Material vermelho (recarregando): o mesmo atlas com a tinta vermelha e o botão apagado
function Tele.MatRed(world)
    if Valid(Res.matTeleRed) then return Res.matTeleRed end
    Res.matTeleRed = nil
    local tex = Res.Tex(world, "texTeleRed", "teleporte_recarga.png")
    local m = tex and Res.Mat(world, tex, "TeletransportadorRecarga")
    if m then
        Res.matTeleRed = m
        Res.Hold()
    else
        LogOnce("televermelho", "Nao consegui o material vermelho do teletransportador (texturas\\teleporte_recarga.png)")
    end
    return m
end

-- Cores lisas (só se a malha procedural não funcionar)
function Tele.Plain(world)
    if not (Valid(Res.teleBlue) and Valid(Res.teleRed)) then
        local basic = Find(P.BasicMat)
        local function color(r, g, b, name)
            local m
            pcall(function() m = KML():CreateDynamicMaterialInstance(world, basic, FName(name), 0) end)
            if not Valid(m) then return nil end
            pcall(function() m:SetVectorParameterValue(FName("Color"), { R = r, G = g, B = b, A = 1.0 }) end)
            table.insert(Res.extra, m)
            return m
        end
        Res.teleBlue = color(0.03, 0.06, 0.16, "TeleAzul")
        Res.teleRed = color(0.75, 0.02, 0.02, "TeleVermelho")
        Res.Hold()
    end
    return Res.teleBlue, Res.teleRed
end

-- Vermelho enquanto recarrega, azul quando dá para usar
function Tele.Paint(rec, world, red)
    rec.red = red
    if rec.basic then
        local blue, redMat = Tele.Plain(world)
        local m = red and redMat or blue
        if not m then return end
        for _, c in ipairs({ rec.body, rec.antenna }) do
            if Valid(c) then pcall(function() c:SetMaterial(0, m) end) end
        end
        return
    end
    local m = red and Tele.MatRed(world) or Tele.Mat(world)
    if not m then return end
    if Valid(rec.body) then
        pcall(function() rec.body:SetMaterial(0, m) end)
        pcall(function() rec.body:SetMaterial(1, m) end)
    end
    if Valid(rec.button) then pcall(function() rec.button:SetMaterial(0, m) end) end
end

function Tele.Restyle(a, world)
    local addr = Addr(a)
    if not addr then return nil end
    local rec = Tele.styled[addr]
    if rec and Valid(rec.root) then
        -- o jogo às vezes mostra o binóculo de novo: some na hora
        if Valid(rec.base) then pcall(function() if rec.base:IsVisible() then rec.base:SetVisibility(false, false) end end) end
        return rec
    end
    if not (Mesh.tele and Res.Get(world)) then return nil end
    local mat = Tele.Mat(world)
    rec = { actor = a }
    -- o binóculo some (a colisão dele continua: é por ela que você pega o item)
    local base
    pcall(function() base = a.StaticMeshComponent end)
    if not Valid(base) then pcall(function() base = a.RootComponent end) end
    if not Valid(base) then return nil end
    rec.base = base
    pcall(function() base:SetVisibility(false, false) end)
    -- sem o zoom do binóculo: o botão esquerdo é do teletransportador
    pcall(function()
        local ic = a.InteractiveComponent
        if ic and ic:IsValid() then
            ic.bUsable = false
            ic.bUseAction = false
            ic.bUseApply = false
        end
    end)
    pcall(function() a.ZoomFOV = 90.0 end)
    -- a base do teletransportador fica embaixo do binóculo
    if not Tele.center then
        local c = V(0.0, 0.0, 0.0)
        pcall(function()
            local m = base.StaticMesh
            if m and m:IsValid() then
                local b = m:GetBounds()
                c = V(b.Origin.X, b.Origin.Y, b.Origin.Z - b.BoxExtent.Z + 3.5)
            end
        end)
        Tele.center = Add(c, V(Config.TeleOffset.X, Config.TeleOffset.Y, Config.TeleOffset.Z))
    end
    local root, err = AddComp(a, Res.scene, nil)
    if not root then LogOnce("teleraiz", "Nao consegui montar o teletransportador no item: " .. tostring(err)) return nil end
    rec.root = root
    local k = Config.TeleScale
    SetRel(root, Tele.center, nil, V(k, k, k))
    local pmcOk = Res.pmc ~= nil and not Res.pmcBroken and mat ~= nil
    if pmcOk then
        rec.body = AddComp(a, Res.pmc, root)
        rec.button = AddComp(a, Res.pmc, root)
        local ok1, e1 = MeshSection(rec.body, 0, Mesh.tele.corpo)
        local ok2 = MeshSection(rec.body, 1, Mesh.tele.antena)
        local ok3 = MeshSection(rec.button, 0, Mesh.tele.botao)
        if ok1 and ok2 and ok3 then
            pcall(function() rec.body:SetMaterial(0, mat) end)
            pcall(function() rec.body:SetMaterial(1, mat) end)
            pcall(function() rec.button:SetMaterial(0, mat) end)
            LogOnce("telepmc", "Teletransportador montado com o modelo")
        else
            LogOnce("telepmcerro", "A malha do teletransportador falhou (" .. tostring(e1) .. "): usando formas basicas")
            for _, c in ipairs({ rec.body, rec.button }) do
                if Valid(c) then pcall(function() c:K2_DestroyComponent(c) end) end
            end
            rec.body, rec.button = nil, nil
            pmcOk = false
        end
    end
    if not pmcOk then
        local blue, red = Tele.Plain(world)
        local cube, cyl = Find(P.Cube), Find(P.Cylinder)
        rec.body = BasicPiece(a, root, cube, blue, V(0, 0, 2.0), nil, V(0.052, 0.098, 0.11))
        rec.button = BasicPiece(a, root, cyl, red, V(3.2, 0, 2.4), { Pitch = 90.0, Yaw = 0.0, Roll = 0.0 }, V(0.045, 0.045, 0.015))
        rec.antenna = BasicPiece(a, root, cyl, blue, V(-0.5, 2.5, 12.5), nil, V(0.005, 0.005, 0.1))
        rec.basic = true
    end
    for _, c in ipairs({ rec.body, rec.button, rec.antenna }) do
        if Valid(c) then pcall(function() c:SetCastShadow(false) end) end
    end
    Tele.styled[addr] = rec
    return rec
end

-- Teletransportadores no mapa (sem as cópias que o jogo cria só para mostrar dentro da bolsa)
function Tele.Count()
    local n = 0
    for _, rec in pairs(Tele.styled) do
        if not rec.bag and Valid(rec.actor) then n = n + 1 end
    end
    return n
end

-- O item está com você? (com você, na mão)
function Tele.InInventory(pawn, a)
    local ad = Addr(a)
    if not ad then return false, false end
    local hand, bag = false, false
    pcall(function()
        local h = pawn.InventoryComponent.HoldingActor.Actor
        if Valid(h) and Addr(h) == ad then hand = true end
    end)
    pcall(function()
        local items = pawn.InventoryComponent.m_Items
        for i = 1, items:GetArrayNum() do
            local x
            pcall(function() x = items[i].Actor end)
            if Valid(x) and Addr(x) == ad then bag = true break end
        end
    end)
    return bag or hand, hand
end

-- O teletransportador na sua mão (ator) ou nil
function Tele.Held(pawn)
    if not Save.teleOwned then return nil end
    local h
    pcall(function()
        local a = pawn.InventoryComponent.HoldingActor.Actor
        if Valid(a) and ClassName(a) == "BP_Binoculars_C" then h = a end
    end)
    if h then Tele.known[Addr(h) or 0] = true end
    return h
end

-- Na mão e dentro da bolsa: o botão vermelho fica virado para você
function Tele.Face(rec, cam)
    if not (rec and cam and Valid(rec.root)) then return end
    local l
    pcall(function() local q = rec.root:K2_GetComponentLocation() l = V(q.X, q.Y, q.Z) end)
    if not l then return end
    local d = Sub(cam, l)
    local h = math.sqrt(d.X * d.X + d.Y * d.Y)
    if h < 0.1 then return end
    local rot = { Pitch = math.deg(math.atan(d.Z, h)) * 0.85, Yaw = math.deg(math.atan(d.Y, d.X)) + Config.TeleYaw, Roll = 0.0 }
    pcall(function() rec.root:K2_SetWorldRotation(rot, false, {}, true) end)
    rec.faced = true
end
function Tele.Unface(rec)
    if rec and rec.faced and Valid(rec.root) then
        rec.faced = false
        SetRel(rec.root, Tele.center or V(0, 0, 0), { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }, nil)
    end
end

-- Som do teletransporte: audio\teleporter.mp3 (o som que o usuário mandou) tocando DENTRO do jogo, pelo
-- sistema de mídia da Unreal (MediaPlayer + MediaSoundComponent no jogador, o mesmo jeito do DayNightMod)
function Tele.SoundReady(pawn)
    local S = Tele.snd
    if S.failed then return false end
    local pa = Addr(pawn)
    if pa and S.owner == pa and Valid(S.comp) and Valid(S.mp) then return true end
    S.owner, S.comp, S.mp = pa, nil, nil
    local compCls = StaticFindObject("/Script/MediaAssets.MediaSoundComponent")
    local mpCls = StaticFindObject("/Script/MediaAssets.MediaPlayer")
    if not (Valid(compCls) and Valid(mpCls)) then
        S.failed = true
        Log("Nao achei o sistema de midia do jogo: o som do teletransporte vai ser o do jogo")
        return false
    end
    local comp, mp
    pcall(function()
        comp = pawn:AddComponentByClass(compCls, false, {
            Rotation = { X = 0.0, Y = 0.0, Z = 0.0, W = 1.0 }, Translation = V(0, 0, 0), Scale3D = V(1, 1, 1) }, false)
    end)
    if Valid(comp) then pcall(function() mp = StaticConstructObject(mpCls, pawn) end) end
    if not (Valid(comp) and Valid(mp)) then
        S.failed = true
        Log("Nao consegui criar o som do teletransporte dentro do jogo: o som vai ser o do jogo")
        return false
    end
    pcall(function() comp.bAllowSpatialization = false end)
    pcall(function() mp.PlayOnOpen = true end)
    pcall(function() mp:SetLooping(false) end)
    pcall(function() comp:SetMediaPlayer(mp) end)
    pcall(function() comp:SetVolumeMultiplier(Config.TeleVolume) end)
    pcall(function() comp:Activate(true) end)
    pcall(function() comp:Start() end)
    S.comp, S.mp = comp, mp
    return true
end

-- Toca o som do teletransporte (true se deu certo)
function Tele.PlaySound(pawn)
    if not Tele.SoundReady(pawn) then return false end
    local S = Tele.snd
    pcall(function() S.comp:SetVolumeMultiplier(Config.TeleVolume) end)
    local ok, res = pcall(function() return S.mp:OpenFile(DIR .. "audio\\teleporter.mp3") end)
    if not ok or res == false then
        LogOnce("telesom", "Nao consegui tocar audio\\teleporter.mp3 (" .. tostring(res) .. "): usando os sons do jogo")
        return false
    end
    return true
end

-- Chão bom para pisar (nada de gente, de arbusto ou de parede inclinada)
local function TeleGround(pawn, from, to)
    local g = Trace(pawn, from, to)
    if not (g and g.normal and g.normal.Z > 0.75) then return nil end
    if g.comp and ClassName(g.comp):find("Foliage", 1, true) then return nil end
    if g.actor and IsA(g.actor, "/Script/Engine.Pawn") then return nil end
    return g.loc
end

-- Lugar para aparecer na casa: chão livre, ao ar livre, perto de uma porta e do lado de fora
function Tele.Spot(pawn, h)
    if h.inside then
        -- casa da árvore: lá dentro, entre a porta e o Ivan
        local d = h.doors[1]
        local c = V(d.X, d.Y, d.Z)
        if Shop.spot then
            local dx, dy = d.X - Shop.spot.X, d.Y - Shop.spot.Y
            local L = math.sqrt(dx * dx + dy * dy)
            if L > 1 then c = V(Shop.spot.X + dx / L * 130.0, Shop.spot.Y + dy / L * 130.0, Shop.spot.Z) end
        end
        for _, r in ipairs({ 0, 45, 90 }) do
            for k = 0, (r == 0 and 0 or 7) do
                local a = k / 8 * math.pi * 2
                local x, y = c.X + math.cos(a) * r, c.Y + math.sin(a) * r
                local f = TeleGround(pawn, V(x, y, c.Z + 120.0), V(x, y, c.Z - 300.0))
                if f and not Trace(pawn, V(x, y, f.Z + 25.0), V(x, y, f.Z + 185.0)) then return f, d end
            end
        end
        return nil, d
    end
    local best, bestScore, bestDoor
    for _, d in ipairs(h.doors) do
        local dv = V(d.X, d.Y, d.Z + 90.0)
        for _, r in ipairs({ 240, 330, 430, 560 }) do
            for k = 0, 15 do
                local a = (k + (r == 330 and 0.5 or 0.0)) / 16 * math.pi * 2
                local x, y = d.X + math.cos(a) * r, d.Y + math.sin(a) * r
                local f = TeleGround(pawn, V(x, y, d.Z + 300.0), V(x, y, d.Z - 900.0))
                -- espaço para ficar de pé
                if f and not Trace(pawn, V(f.X, f.Y, f.Z + 25.0), V(f.X, f.Y, f.Z + 200.0)) then
                    local cx, cy = f.X - h.center.X, f.Y - h.center.Y
                    local score = math.sqrt(cx * cx + cy * cy) * 0.006 - r * 0.004 - math.abs(f.Z - (d.Z - 40.0)) * 0.01
                    -- ao ar livre (sem teto em cima)
                    if not Trace(pawn, V(f.X, f.Y, f.Z + 200.0), V(f.X, f.Y, f.Z + 3000.0)) then score = score + 10.0 end
                    -- dá para ir até a porta (nada no meio, só a própria porta)
                    local w = Trace(pawn, V(f.X, f.Y, f.Z + 90.0), dv)
                    if not w or Len(Sub(w.loc, dv)) < 160.0 then score = score + 6.0 end
                    if not bestScore or score > bestScore then best, bestScore, bestDoor = f, score, d end
                end
            end
        end
        if bestScore and bestScore >= 14.0 then break end
    end
    return best, bestDoor
end

-- Aperta o botão: tela clareia, e logo depois você aparece na casa
function Tele.Start(pawn, world, h)
    local rec = Tele.heldRec
    if rec then rec.pressAt = os.clock() end
    -- recarga: por Config.TeleRecharge segundos ele não funciona (fica vermelho)
    Save.teleWait = Config.TeleRecharge
    Tele.savedAt = os.clock()
    WriteSave()
    local pl = PawnLoc(pawn) or V(0, 0, 0)
    -- o som do teletransporte (audio\teleporter.mp3, dentro do jogo); se não der, os sons do jogo
    Tele.sndPlayed = Tele.PlaySound(pawn)
    if not Tele.sndPlayed then
        Fx.Sound(P.SndPress, pl, world)
        Fx.Sound(P.SndPower, pl, world)
    end
    Fx.Effect(P.FxSpark, pl, nil, 1.0, world, 1.5)
    pcall(function() cachedPC.PlayerCameraManager:StartCameraFade(0.0, 1.0, 0.25, Tele.color, false, true) end)
    Tele.go = { house = h, at = os.clock() + 0.3 }
end

function Tele.Jump(pawn, world, h)
    local spot, door = Tele.Spot(pawn, h)
    local d0 = h.doors[1]
    if not spot then
        -- reserva: um pouco para fora da porta principal
        local dx, dy = d0.X - h.center.X, d0.Y - h.center.Y
        local L = math.max(1.0, math.sqrt(dx * dx + dy * dy))
        local out = h.inside and 0.0 or 180.0
        spot, door = V(d0.X + dx / L * out, d0.Y + dy / L * out, d0.Z), d0
        Log("Teletransportador: sem chao livre perto de " .. h.name .. ", indo para a porta")
    end
    local look = (h.inside and Shop.spot) or door
    local yaw = math.deg(math.atan(look.Y - spot.Y, look.X - spot.X))
    local to = V(spot.X, spot.Y, spot.Z + 100.0)
    pcall(function() pawn.CharacterMovement:StopMovementImmediately() end)
    pcall(function() pawn:K2_TeleportTo(to, { Pitch = 0.0, Yaw = yaw, Roll = 0.0 }) end)
    local at = PawnLoc(pawn)
    if not (at and Len(Sub(at, to)) < 250.0) then
        local q = math.rad(yaw) / 2
        pcall(function()
            pawn:SafeTeleportTo({ Rotation = { X = 0.0, Y = 0.0, Z = math.sin(q), W = math.cos(q) }, Translation = to, Scale3D = V(1, 1, 1) })
        end)
        at = PawnLoc(pawn)
        if not (at and Len(Sub(at, to)) < 250.0) then
            pcall(function() pawn:K2_SetActorLocation(to, false, {}, true) end)
        end
    end
    pcall(function() cachedPC:SetControlRotation({ Pitch = -8.0, Yaw = yaw, Roll = 0.0 }) end)
    local fx = PawnLoc(pawn) or to
    Fx.Effect(P.FxSpark, fx, nil, 1.0, world, 1.5)
    if not Tele.sndPlayed then Fx.Sound(P.SndAppear, fx, world) end
    Log(string.format("Teletransportado: %s (%.0f, %.0f, %.0f)", h.name, to.X, to.Y, to.Z))
end

function Tele.Update(pawn, world, dt, onMap)
    local now = os.clock()
    -- recarga depois de cada teletransporte (grava de 5 em 5 s e quando acaba)
    if Save.teleWait > 0 then
        Save.teleWait = math.max(0, Save.teleWait - math.min(dt, 1.0))
        if Save.teleWait == 0 or now - Tele.savedAt > 5.0 then
            Tele.savedAt = now
            WriteSave()
            if Save.teleWait == 0 then Log("Teletransportador recarregado") end
        end
    end
    local held = Tele.Held(pawn)
    local rec = held and Tele.Restyle(held, world) or nil
    Tele.heldRec = rec
    -- o som fica pronto antes do primeiro uso
    if rec then Tele.SoundReady(pawn) end
    -- vermelho enquanto recarrega (na mão, na bolsa e no chão), azul quando dá para usar
    local red = Save.teleWait > 0
    for _, r in pairs(Tele.styled) do
        if r.red ~= red and Valid(r.root) then Tele.Paint(r, world, red) end
    end
    -- se o zoom do binóculo ligar mesmo assim, desliga
    if held then
        pcall(function()
            local z = held.m_eZoomState
            if type(z) == "number" and z ~= 0 then held:ManualZoomOut(true) end
        end)
    end
    if rec and not Bag.open then
        local cam
        pcall(function() local q = cachedPC.PlayerCameraManager:GetCameraLocation() cam = V(q.X, q.Y, q.Z) end)
        Tele.Face(rec, cam)
    end
    -- botão afundando
    if rec and rec.pressAt and not rec.basic and Valid(rec.button) then
        local t = now - rec.pressAt
        SetRel(rec.button, V(t < 0.25 and -0.55 or 0.0, 0, 0), nil, nil)
        if t >= 0.25 then rec.pressAt = nil end
    end
    -- teletransporte em andamento
    if Tele.go and now >= Tele.go.at then
        local h = Tele.go.house
        Tele.go = nil
        local ok, err = pcall(Tele.Jump, pawn, world, h)
        if not ok then Log("Erro no teletransporte: " .. tostring(err)) end
        pcall(function() cachedPC.PlayerCameraManager:StartCameraFade(1.0, 0.0, 0.7, Tele.color, false, false) end)
    end
    -- BOTÃO ESQUERDO com ele na mão: lista de casas. Recarregando (vermelho): o botão só afunda e faz clique.
    local lmb = KeyDown("LeftMouseButton")
    if rec and lmb and not Tele.lmb and not Tele.go and onMap and not Busy(pawn) then
        if red then
            rec.pressAt = now
            Fx.Sound(P.SndPress, PawnLoc(pawn) or V(0, 0, 0), world)
        else
            TeleMenu.Open(pawn, world)
        end
    end
    Tele.lmb = lmb
    -- sem texto na tela: a cor diz se dá para usar
    Hud.Tele(nil)
end

-- ===================== BOLSA ABERTA =====================
-- O jogo cria cópias dos itens para mostrar dentro da bolsa: as do estilingue e do teletransportador
-- ganham o modelo na hora (senão aparecia a lanterna / o binóculo)
function Bag.Update(pawn, world)
    local open = false
    pcall(function() open = pawn:IsInventoryOpened() == true end)
    Bag.open = open
    if not open then return end
    local vic
    pcall(function() vic = pawn.VisualInventoryComponent end)
    if not Valid(vic) then return end
    local cam
    pcall(function() local q = cachedPC.PlayerCameraManager:GetCameraLocation() cam = V(q.X, q.Y, q.Z) end)
    pcall(function()
        local arr = vic.m_Items
        for i = 1, arr:GetArrayNum() do
            local copy, real
            pcall(function() local a = arr[i].SpawnActor if Valid(a) then copy = a end end)
            pcall(function() local a = arr[i].Actor.Actor if Valid(a) then real = a end end)
            local cn = ClassName(copy or real)
            if cn == "BP_Flashlight_C" then
                if copy then Sling.Restyle(copy, world) end
                if real then Sling.Restyle(real, world) end
            elseif cn == "BP_Binoculars_C" and Save.teleOwned then
                if real then
                    Tele.known[Addr(real) or 0] = true
                    Tele.Restyle(real, world)
                end
                if copy and Addr(copy) ~= Addr(real) then
                    local rec = Tele.Restyle(copy, world)
                    if rec then
                        rec.bag = true
                        Tele.Face(rec, cam)
                    end
                end
            end
        end
    end)
end

-- ===================== LISTA DE CASAS DO TELETRANSPORTADOR =====================
function TeleMenu.Show(on)
    for _, w in ipairs(TeleMenu.widgets) do Show(w, on) end
end

function TeleMenu.Pressed(name)
    local d = KeyDown(name)
    local was = TeleMenu.keys[name]
    TeleMenu.keys[name] = d
    return d and was == false
end

function TeleMenu.Build(world)
    if TeleMenu.built and Valid(TeleMenu.bg) then return true end
    if not (Valid(Hud.widget) and Valid(Hud.canvas)) then return false end
    TeleMenu.widgets, TeleMenu.rows = {}, {}
    local function add(w) table.insert(TeleMenu.widgets, w) return w end
    local W, R, n = TeleMenu.W, TeleMenu.ROW, #Config.Houses
    local H = 92 + n * (R + 6) + 58
    local L, T = -W / 2, -H / 2
    TeleMenu.bg = add(Box(0.03, 0.035, 0.05, 0.93)) Place(TeleMenu.bg, L, T, W, H)
    TeleMenu.band = add(Box(0.3, 0.62, 1.0, 1.0)) Place(TeleMenu.band, L, T, W, 6)
    TeleMenu.title = add(Text(26)) SetTxt(TeleMenu.title, "TELEPORTER") Place(TeleMenu.title, L + 24, T + 18)
    TeleMenu.info = add(Text(12)) Place(TeleMenu.info, L + 26, T + 56)
    TextColor(TeleMenu.info, 0.75, 0.75, 0.78)
    TeleMenu.icon = add(Icon(world, "icon_tele", "teleporte_icone.png")) Place(TeleMenu.icon, L + W - 76, T + 12, 56, 56)
    for i, h in ipairs(Config.Houses) do
        local y = T + 92 + (i - 1) * (R + 6)
        local row = { house = h, key = "tele" .. i, rect = { x = L + 20, y = y, w = W - 40, h = R } }
        row.bg = add(Box(1, 1, 1, 0.07)) Place(row.bg, L + 20, y, W - 40, R)
        row.name = add(Text(19)) SetTxt(row.name, string.format("[%d]   %s", i, h.name)) Place(row.name, L + 38, y + 16)
        TeleMenu.rows[i] = row
    end
    local by = T + H - 50
    TeleMenu.closeBg = add(Box(1, 1, 1, 0.07)) Place(TeleMenu.closeBg, -90, by, 180, 36)
    TeleMenu.closeTxt = add(Text(15)) SetTxt(TeleMenu.closeTxt, "CLOSE   [E]") Place(TeleMenu.closeTxt, -54, by + 8)
    TeleMenu.closeRect = { x = -90, y = by, w = 180, h = 36 }
    TeleMenu.built = true
    TeleMenu.Show(false)
    return true
end

function TeleMenu.Open(pawn, world)
    if Menu.open or TeleMenu.open or Save.teleWait > 0 then return end
    if not TeleMenu.Build(world) then LogOnce("telemenufalhou", "A lista de casas nao abriu (HUD indisponivel)") return end
    TeleMenu.open, TeleMenu.keys, TeleMenu.pawn, TeleMenu.infoText = true, {}, pawn, nil
    TeleMenu.lmb = KeyDown("LeftMouseButton")
    TeleMenu.skip = TeleMenu.lmb   -- soltar o clique que abriu a lista não escolhe nada
    for k in pairs(Menu.colors) do
        if tostring(k):sub(1, 4) == "tele" then Menu.colors[k] = nil end
    end
    TeleMenu.Show(true)
    UiMode(true, pawn, false)
    Hud.Prompt(nil)
    Hud.Tele(nil)
end

function TeleMenu.Close(keepMode)
    if not TeleMenu.open then return end
    TeleMenu.open = false
    TeleMenu.Show(false)
    UiMode(false, TeleMenu.pawn, keepMode)
    TeleMenu.pawn = nil
end

function TeleMenu.Update(pawn, world)
    if not TeleMenu.open then return end
    if not (TeleMenu.built and Valid(TeleMenu.bg)) or not Tele.heldRec then TeleMenu.Close(false) return end
    if TeleMenu.Pressed("E") then TeleMenu.Close(false) return end
    local mx, my = MouseRel(world)
    local down = KeyDown("LeftMouseButton")
    local clicked = TeleMenu.lmb and not down
    TeleMenu.lmb = down
    if TeleMenu.skip then
        if not down then TeleMenu.skip = false end
        clicked = false
    end
    local pick
    for i, ks in ipairs(NUMKEYS) do
        if (TeleMenu.Pressed(ks[1]) or TeleMenu.Pressed(ks[2])) and Config.Houses[i] then pick = Config.Houses[i] end
    end
    local info = string.format("CLICK A HOUSE OR PRESS 1-%d", #Config.Houses)
    if info ~= TeleMenu.infoText then
        TeleMenu.infoText = info
        SetTxt(TeleMenu.info, info)
    end
    for _, row in ipairs(TeleMenu.rows) do
        local hover = Inside(row.rect, mx, my)
        if hover and clicked then pick = row.house end
        if hover then Tint(row.bg, 0.3, 0.62, 1.0, 0.40, row.key) else Tint(row.bg, 1.0, 1.0, 1.0, 0.07, row.key) end
    end
    local ch = Inside(TeleMenu.closeRect, mx, my)
    Tint(TeleMenu.closeBg, 1.0, 1.0, 1.0, ch and 0.2 or 0.07, "teleclose")
    if ch and clicked then TeleMenu.Close(false) return end
    if pick then
        TeleMenu.Close(false)
        if Save.teleWait <= 0 and not Tele.go then Tele.Start(pawn, world, pick) end
    end
end

-- ===================== LISTA DE ATALHOS (TECLA M) =====================
-- M mostra (e esconde) todos os atalhos dos mods, explicados em inglês. Não trava o jogo: dá para
-- continuar andando com a lista aberta. Fecha sozinha quando a loja ou a lista de casas abre.
local Help = { open = false, built = false, widgets = {}, mDown = false, W = 1240 }
-- coluna, "h" = título / "k" = tecla, texto da tecla, o que ela faz
Help.ROWS = {
    { 1, "h", "GENERAL" },
    { 1, "k", "M", "Open / close this list" },
    { 1, "k", "~  OR  F10", "Game console" },
    { 1, "h", "ITEM FINDER" },
    { 1, "k", "F1", "Show the items through walls" },
    { 1, "k", "CTRL + F2", "Put every item back and shuffle again" },
    { 1, "k", "SHIFT + F2", "Items you didn't pick go back home" },
    { 1, "k", "F8", "Remove the invisible wall in front of you" },
    { 1, "h", "TIME & WEATHER" },
    { 1, "k", "F5", "Skip 3 hours" },
    { 1, "k", "F6", "Rain on / off" },
    { 1, "k", "F7", "Write the time and weather in the log" },
    { 1, "h", "GUEST" },
    { 1, "k", "F3", "Guest on / off" },
    { 1, "h", "FIRE EXTINGUISHER" },
    { 1, "k", "LEFT MOUSE", "Spray (like the normal game)" },
    { 1, "k", "LEFT MOUSE + SPACE", "Fly (aim down to go up faster)" },
    { 1, "k", "W A S D", "Steer while flying" },
    { 1, "k", "F9", "Flying on / off" },
    { 2, "h", "SLINGSHOT & COINS" },
    { 2, "k", "HOLD LEFT MOUSE", "Pull the band (longer = stronger)" },
    { 2, "k", "RELEASE", "Shoot" },
    { 2, "k", "F4", "Bring your slingshot to you" },
    { 2, "k", "CTRL + F4", "+10 pebbles" },
    { 2, "k", "SHIFT + F4", "+10 coins" },
    { 2, "h", string.format("IVAN'S SHOP  (TREEHOUSE, %d:00 - %d:00)", Config.ShopOpenHour, Config.ShopCloseHour) },
    { 2, "k", "E", "Look at Ivan and press E to open the shop" },
    { 2, "k", "1 - 5  OR  CLICK", "Buy an item  (E closes the shop)" },
    { 2, "h", "TELEPORTER" },
    { 2, "k", "LEFT MOUSE", "Open the house list  (click or 1 - 6)" },
    { 2, "k", "RED", "Recharging: wait " .. (Config.TeleRecharge % 60 == 0 and
        (math.floor(Config.TeleRecharge / 60) .. (Config.TeleRecharge == 60 and " minute" or " minutes")) or
        (math.floor(Config.TeleRecharge) .. " seconds")) },
    { 2, "h", "SEWERS" },
    { 2, "k", "E  ON A MANHOLE", "Go down (no police, no Guest)" },
    { 2, "k", "E  AT A LADDER", "Climb up (the sign says where)" },
    { 2, "h", "POLICE" },
    { 2, "k", "BUSH", "Walk into a bush to hide" },
    { 2, "k", "CTRL + F11", "+1 police star (test)" },
    { 2, "k", "SHIFT + F11", "Clear the police (test)" },
    { 2, "k", "HOME  /  DELETE", "Record / delete the police car route" },
}

function Help.Show(on)
    for _, w in ipairs(Help.widgets) do Show(w, on) end
end

function Help.Build(world)
    if Help.built and Valid(Help.bg) then return true end
    if not (Valid(Hud.widget) and Valid(Hud.canvas)) then return false end
    Help.widgets = {}
    local function add(w) table.insert(Help.widgets, w) return w end
    local W = Help.W
    local colH = { 0, 0 }
    for _, r in ipairs(Help.ROWS) do colH[r[1]] = colH[r[1]] + (r[2] == "h" and 34 or 24) end
    local H = 92 + math.max(colH[1], colH[2]) + 26
    local L, T = -W / 2, -H / 2
    Help.bg = add(Box(0.03, 0.035, 0.05, 0.94)) Place(Help.bg, L, T, W, H)
    local band = add(Box(1.0, 0.62, 0.15, 1.0)) Place(band, L, T, W, 6)
    local div = add(Box(1.0, 1.0, 1.0, 0.08)) Place(div, -1, T + 84, 2, H - 104)
    local title = add(Text(26)) SetTxt(title, "SHORTCUTS") Place(title, L + 30, T + 20)
    local sub = add(Text(13)) SetTxt(sub, "PRESS  M  TO CLOSE") Place(sub, L + W - 200, T + 30)
    TextColor(sub, 0.75, 0.75, 0.78)
    local x = { L + 30, 24 }
    local y = { T + 80, T + 80 }
    for _, r in ipairs(Help.ROWS) do
        local c = r[1]
        if r[2] == "h" then
            y[c] = y[c] + 8
            local h = add(Text(16)) SetTxt(h, r[3]) Place(h, x[c], y[c])
            TextColor(h, 1.0, 0.62, 0.15)
            y[c] = y[c] + 26
        else
            local k = add(Text(14)) SetTxt(k, r[3]) Place(k, x[c] + 8, y[c])
            TextColor(k, 1.0, 0.86, 0.5)
            local d = add(Text(14)) SetTxt(d, r[4]) Place(d, x[c] + 220, y[c])
            y[c] = y[c] + 24
        end
    end
    Help.built = true
    Help.Show(false)
    return true
end

function Help.Open(world)
    if not Help.Build(world) then LogOnce("ajudafalhou", "A lista de atalhos nao abriu (HUD indisponivel)") return end
    Help.open = true
    Help.Show(true)
end

function Help.Close()
    if not Help.open then return end
    Help.open = false
    Help.Show(false)
end

function Help.Update(world)
    local m = KeyDown("M")
    local pressed = m and not Help.mDown
    Help.mDown = m
    if Menu.open or TeleMenu.open then
        if Help.open then Help.Close() end
        return
    end
    if pressed then
        if Help.open then Help.Close() else Help.Open(world) end
    end
end

-- ===================== BUEIROS (TÚNEIS DEBAIXO DO MAPA) =====================
-- As tampas de bueiro das ruas levam a túneis de tijolo bem abaixo do mapa (boeiros.lua, feito pelo
-- gerador do mod a partir das tampas que existem nos mapas do jogo). E perto de uma tampa: desce para a
-- sala dela (com escada). Pelos túneis (calçadas dos lados, canal de água no meio, lâmpadas) você chega
-- às salas dos outros bueiros; E na escada: sobe na rua daquele bueiro. Lá embaixo a polícia e o Guest não
-- pegam você: os outros mods leem HN2_InSewer.
local Sewer = { data = nil, actor = nil, pmc = nil, built = false, failed = false, sec = 1, box = 1, light = 1,
                sign = 1, lights = {}, signs = {}, mats = {}, shown = nil, inside = false, eDown = false,
                go = nil, rescueAt = -100, sharedAt = -100, signAt = -100, vol = 0.0, t0 = 0,
                BLACK = { R = 0.0, G = 0.0, B = 0.0, A = 1.0 },
                snd = { owner = nil, comp = nil, mp = nil, failed = false, opened = false, playing = false } }
-- Materiais: texturas do próprio jogo (tijolo, concreto, a água do jogo); as nossas só se faltar alguma
Sewer.MATS = {
    wall  = { base = "/Game/HNMain/Textures/Brick/T_Brick_02", size = 180.0, png = "boeiro_tijolo.png" },
    floor = { base = "/Game/HNMain/Textures/Surface/Concrete/T_Concrete_01", size = 300.0, png = "boeiro_concreto.png" },
    chan  = { base = "/Game/HNMain/Textures/Surface/Concrete/T_Concrete_03", size = 250.0, png = "boeiro_concreto.png" },
    water = { mi = "/Game/HNMain/Materials/Instances/Misc/MI_Water.MI_Water", size = 2000.0, png = "boeiro_agua.png" },
    ceil  = { base = "/Game/HNMain/Geometry/GenericProps/Environment/Industrial/Textures/T_ConcreteWall", size = 400.0,
              png = "boeiro_concreto.png" },
    metal = { png = "boeiro_metal.png", size = 40.0 },
    lamp  = { png = "boeiro_lampada.png", fit = true },
    cover = { png = "boeiro_tampa.png", fit = true },
}
do
    local t0 = os.clock()
    local ok, m = pcall(function()
        local f = assert(io.open(DIR .. "boeiros.lua", "r"))
        local src = f:read("a")
        f:close()
        return assert(load(src, "boeiros.lua"))()
    end)
    if ok and type(m) == "table" and type(m.manholes) == "table" and type(m.sections) == "table" then
        Sewer.data = m
        Log(string.format("Bueiros lidos: %d tampas, %d partes de tunel (%.2f s)", #m.manholes, #m.sections, os.clock() - t0))
    else
        Log("Nao consegui ler boeiros.lua (sem bueiros): " .. tostring(m))
    end
end

-- Textura do jogo: base .. "_D" / "_N" / "_MRS"
function Sewer.Tex(base, suf)
    local name = base:match("([^/]+)$")
    return Res.Asset("sw_" .. name .. suf, base .. suf .. "." .. name .. suf)
end

function Sewer.Mat(world, key)
    local m = Sewer.mats[key]
    if Valid(m) then return m end
    m = nil
    local spec = Sewer.MATS[key]
    if not spec then return nil end
    if spec.mi then m = Res.Asset("sw_" .. key, spec.mi) end
    if not m and spec.base then
        local d = Sewer.Tex(spec.base, "_D")
        local master = Res.Asset("itemMaster", P.ItemMaster)
        if d and master and KML() then
            pcall(function() m = KML():CreateDynamicMaterialInstance(world, master, FName("Boeiro_" .. key), 0) end)
            if Valid(m) then
                pcall(function() m:SetTextureParameterValue(FName("Diffuse"), d) end)
                local n, mrs = Sewer.Tex(spec.base, "_N"), Sewer.Tex(spec.base, "_MRS")
                if n then pcall(function() m:SetTextureParameterValue(FName("Normal"), n) end) end
                if mrs then pcall(function() m:SetTextureParameterValue(FName("MR(n/E/S)"), mrs) end) end
                pcall(function() m:SetScalarParameterValue(FName("Brightness"), 1.0) end)
                pcall(function() m:SetScalarParameterValue(FName("Hue Shift"), 0.0) end)
            else
                m = nil
            end
        end
    end
    if not m and spec.png then
        local t = Res.Tex(world, "sw_tex_" .. key, spec.png)
        m = t and Res.Mat(world, t, "Boeiro_" .. key) or nil
        if m and spec.base then LogOnce("bueirores" .. key, "Bueiros: textura do jogo faltou para " .. key .. ", usando a do mod") end
    end
    if not m then LogOnce("bueiromat" .. key, "Bueiros: sem material para " .. key) end
    Sewer.mats[key] = m
    return m
end

-- Uma parte dos túneis: quadrados alinhados aos eixos (boeiros.lua) viram triângulos, com a textura
-- presa ao mundo (os tijolos continuam de um pedaço para o outro)
function Sewer.BuildSection(world, idx)
    local s = Sewer.data.sections[idx]
    local key = Sewer.data.mats[s.m] or "wall"
    local spec = Sewer.MATS[key] or {}
    local S = spec.size or 200.0
    local fit = spec.fit
    local q = s.q
    local pos, nor, uv, tan, tri = {}, {}, {}, {}, {}
    local nv, nt = 0, 0
    for k = 1, #q - 6, 7 do
        local ax, sg, c, a0, a1, b0, b1 = q[k], q[k + 1], q[k + 2], q[k + 3], q[k + 4], q[k + 5], q[k + 6]
        local n
        if ax == 1 then n = V(sg, 0, 0) elseif ax == 2 then n = V(0, sg, 0) else n = V(0, 0, sg) end
        -- tangente: para onde a textura anda (u); o "Y" dela tem que ir para onde o v cresce
        local tx = ax == 1 and V(0, 1, 0) or V(1, 0, 0)
        local by = V(n.Y * tx.Z - n.Z * tx.Y, n.Z * tx.X - n.X * tx.Z, n.X * tx.Y - n.Y * tx.X)
        local flip
        if ax == 3 then flip = by.Y < 0 else flip = by.Z > 0 end
        local tg = { TangentX = tx, bFlipTangentY = flip }
        local base = nv
        for corner = 1, 4 do
            local a = (corner == 2 or corner == 3) and a1 or a0
            local b = corner >= 3 and b1 or b0
            local x, y, z
            if ax == 3 then x, y, z = a, b, c elseif ax == 1 then x, y, z = c, a, b else x, y, z = a, c, b end
            nv = nv + 1
            pos[nv] = V(x, y, z)
            nor[nv] = n
            tan[nv] = tg
            if fit then
                uv[nv] = { X = (a - a0) / (a1 - a0), Y = (b1 - b) / (b1 - b0) }
            elseif ax == 3 then
                uv[nv] = { X = x / S, Y = y / S }
            elseif ax == 1 then
                uv[nv] = { X = y / S, Y = -z / S }
            else
                uv[nv] = { X = x / S, Y = -z / S }
            end
        end
        -- o lado visível é o contrário de (B-A)x(C-A) (regra do Unreal; o gerador confere a mesma conta)
        local rev = (ax ~= 2 and sg > 0) or (ax == 2 and sg < 0)
        if rev then
            tri[nt + 1], tri[nt + 2], tri[nt + 3] = base, base + 2, base + 1
            tri[nt + 4], tri[nt + 5], tri[nt + 6] = base, base + 3, base + 2
        else
            tri[nt + 1], tri[nt + 2], tri[nt + 3] = base, base + 1, base + 2
            tri[nt + 4], tri[nt + 5], tri[nt + 6] = base, base + 2, base + 3
        end
        nt = nt + 6
    end
    local pmc = Sewer.pmc
    local ok, err = pcall(function() pmc:CreateMeshSection(idx - 1, pos, tri, nor, uv, {}, tan, false) end)
    if not ok then
        LogOnce("bueirotan", "Bueiros: as tangentes nao passaram (" .. tostring(err) .. "), montando sem elas")
        ok, err = pcall(function() pmc:CreateMeshSection(idx - 1, pos, tri, nor, uv, {}, {}, false) end)
    end
    if not ok then LogOnce("bueirosec" .. idx, "Bueiros: a parte " .. idx .. " nao montou: " .. tostring(err)) return end
    local mat = Sewer.Mat(world, key)
    if mat then pcall(function() pmc:SetMaterial(idx - 1, mat) end) end
end

-- Parede / chão / teto sólido (caixa invisível): ninguém atravessa nem cai
function Sewer.AddBox(k)
    local b = Sewer.data.boxes
    local c = AddComp(Sewer.actor, Sewer.boxCls, nil)
    if not c then return false end
    pcall(function() c:SetCanEverAffectNavigation(false) end)
    pcall(function() c:SetBoxExtent(V(b[k + 3], b[k + 4], b[k + 5]), false) end)
    SetRel(c, V(b[k], b[k + 1], b[k + 2]), nil, nil)
    pcall(function() c:SetHiddenInGame(true, false) end)
    pcall(function() c:SetCollisionProfileName(FName("BlockAll"), true) end)
    pcall(function() c:SetCollisionEnabled(3) end)
    return true
end

-- Lâmpada (luz amarelada, sem sombra; só acesa com você lá embaixo)
function Sewer.AddLight(k)
    local L = Sewer.data.lights
    local c = AddComp(Sewer.actor, Sewer.lightCls, nil)
    if not c then return false end
    pcall(function() c:SetMobility(2) end)
    SetRel(c, V(L[k], L[k + 1], L[k + 2]), nil, nil)
    pcall(function() c.IntensityUnits = 0 end)
    pcall(function() c:SetIntensity(Config.SewerLight) end)
    pcall(function() c:SetAttenuationRadius(Config.SewerLightRange) end)
    pcall(function() c:SetSourceRadius(8.0) end)
    pcall(function() c:SetLightColor({ R = 1.0, G = 0.78, B = 0.52, A = 1.0 }, true) end)
    pcall(function() c:SetCastShadows(false) end)
    pcall(function() c:SetVisibility(Sewer.shown == true, false) end)
    table.insert(Sewer.lights, c)
    return true
end

-- Placa em cima da escada: onde você sai se subir por ela
function Sewer.AddSign(i)
    local D = Sewer.data
    local mh = D.manholes[i]
    local c = AddComp(Sewer.actor, Sewer.textCls, nil)
    if not c then return false end
    SetRel(c, V(mh.sx + 20.0, mh.sy, D.floorZ + 245.0), nil, nil)
    pcall(function() c:K2_SetText(FText("EXIT  -  " .. mh.label)) end)
    pcall(function() c:SetWorldSize(20.0) end)
    pcall(function() c:SetHorizontalAlignment(1) end)
    pcall(function() c:SetVerticalAlignment(1) end)
    pcall(function() c:SetTextRenderColor({ R = 255, G = 214, B = 90, A = 255 }) end)
    pcall(function() c:SetCastShadow(false) end)
    pcall(function() c:SetVisibility(Sewer.shown == true, false) end)
    Sewer.signs[i] = c
    return true
end

-- Monta os túneis aos poucos depois que o mapa carrega (um pedaço por quadro): primeiro o que é
-- sólido, depois a malha, as lâmpadas e as placas
function Sewer.BuildStep(world)
    local D = Sewer.data
    if not Valid(Sewer.actor) then
        if Sewer.actor ~= nil then Sewer.Reset() end
        if not Res.Get(world) then return end
        local cls = Lib("/Script/Engine.StaticMeshActor")
        if not (cls and Res.pmc) then Sewer.failed = true Log("Bueiros: sem malha procedural, sem tuneis") return end
        Sewer.boxCls = Find("/Script/Engine.BoxComponent")
        Sewer.lightCls = Find("/Script/Engine.PointLightComponent")
        Sewer.textCls = Find("/Script/Engine.TextRenderComponent")
        if not Sewer.boxCls then Sewer.failed = true Log("Bueiros: sem caixa de colisao, sem tuneis") return end
        local a
        pcall(function() a = world:SpawnActor(cls, V(0, 0, 0), { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }) end)
        if not Valid(a) then Sewer.failed = true Log("Bueiros: nao consegui criar os tuneis") return end
        pcall(function() a.StaticMeshComponent:SetMobility(2) end)
        local pmc = AddComp(a, Res.pmc, nil)
        if not pmc then pcall(function() a:K2_DestroyActor() end) Sewer.failed = true Log("Bueiros: malha dos tuneis falhou") return end
        pcall(function() pmc:SetVisibility(false, false) end)
        pcall(function() pmc:SetCanEverAffectNavigation(false) end)
        Sewer.actor, Sewer.pmc, Sewer.shown = a, pmc, false
        Sewer.sec, Sewer.box, Sewer.light, Sewer.sign = 1, 1, 1, 1
        Sewer.t0 = os.clock()
        return
    end
    if Sewer.box <= #D.boxes then
        for _ = 1, 20 do
            if Sewer.box > #D.boxes then break end
            Sewer.AddBox(Sewer.box)
            Sewer.box = Sewer.box + 6
        end
        return
    end
    if Sewer.sec <= #D.sections then
        Sewer.BuildSection(world, Sewer.sec)
        Sewer.sec = Sewer.sec + 1
        return
    end
    if Sewer.light <= #D.lights then
        if not Sewer.lightCls then Sewer.light = #D.lights + 1 return end
        for _ = 1, 10 do
            if Sewer.light > #D.lights then break end
            Sewer.AddLight(Sewer.light)
            Sewer.light = Sewer.light + 3
        end
        return
    end
    if Sewer.sign <= #D.manholes then
        if not Sewer.textCls then Sewer.sign = #D.manholes + 1 return end
        for _ = 1, 6 do
            if Sewer.sign > #D.manholes then break end
            Sewer.AddSign(Sewer.sign)
            Sewer.sign = Sewer.sign + 1
        end
        return
    end
    Sewer.built = true
    Log(string.format("Bueiros prontos: %d tampas, %d partes, %d caixas solidas, %d lampadas (%.1f s)",
        #D.manholes, #D.sections, math.floor(#D.boxes / 6), #Sewer.lights, os.clock() - Sewer.t0))
end

-- Túneis, lâmpadas e placas só aparecem com você lá embaixo
function Sewer.SetShown(on)
    if Sewer.shown == on then return end
    Sewer.shown = on
    if Valid(Sewer.pmc) then pcall(function() Sewer.pmc:SetVisibility(on, false) end) end
    for _, l in ipairs(Sewer.lights) do
        if Valid(l) then pcall(function() l:SetVisibility(on, false) end) end
    end
    for _, s in pairs(Sewer.signs) do
        if Valid(s) then pcall(function() s:SetVisibility(on, false) end) end
    end
end

-- Bueiro mais perto (na rua: a tampa; lá embaixo: a escada)
function Sewer.Nearest(pl, below)
    local best, bd
    for _, mh in ipairs(Sewer.data.manholes) do
        local x, y = mh.x, mh.y
        if below then x, y = mh.sx, mh.sy end
        local d = math.sqrt((pl.X - x) ^ 2 + (pl.Y - y) ^ 2)
        if not bd or d < bd then best, bd = mh, d end
    end
    return best, bd
end

function Sewer.Fade(from, to, time, hold)
    local cm
    pcall(function() cm = cachedPC.PlayerCameraManager end)
    if Valid(cm) then pcall(function() cm:StartCameraFade(from, to, time, Sewer.BLACK, false, hold) end) end
end

-- Chão livre perto da tampa (na rua)
function Sewer.SurfaceSpot(pawn, mh)
    for _, r in ipairs({ 0, 80, 150, 230 }) do
        for k = 0, (r == 0 and 0 or 7) do
            local a = k / 8 * math.pi * 2
            local x, y = mh.x + math.cos(a) * r, mh.y + math.sin(a) * r
            local f = TeleGround(pawn, V(x, y, mh.z + 250.0), V(x, y, mh.z - 300.0))
            if f and not Trace(pawn, V(x, y, f.Z + 25.0), V(x, y, f.Z + 190.0)) then return f end
        end
    end
    return nil
end

function Sewer.Move(pawn, to, yaw)
    yaw = yaw or 0.0
    pcall(function() pawn.CharacterMovement:StopMovementImmediately() end)
    pcall(function() pawn:K2_TeleportTo(to, { Pitch = 0.0, Yaw = yaw, Roll = 0.0 }) end)
    local at = PawnLoc(pawn)
    if not (at and Len(Sub(at, to)) < 250.0) then
        local q = math.rad(yaw) / 2
        pcall(function()
            pawn:SafeTeleportTo({ Rotation = { X = 0.0, Y = 0.0, Z = math.sin(q), W = math.cos(q) }, Translation = to, Scale3D = V(1, 1, 1) })
        end)
        at = PawnLoc(pawn)
        if not (at and Len(Sub(at, to)) < 250.0) then
            pcall(function() pawn:K2_SetActorLocation(to, false, {}, true) end)
        end
    end
end

-- Desce (down = true) ou sobe por um bueiro: a tela escurece, você muda de lugar e a tela volta
function Sewer.Go(pawn, world, mh, down, rescue)
    if Sewer.go or not mh then return end
    Sewer.go = { mh = mh, down = down, at = os.clock() + (rescue and 0.05 or 0.4), tries = 0, rescue = rescue }
    if not rescue then Fx.Sound(down and P.SndLid or P.SndLadder, PawnLoc(pawn) or V(0, 0, 0), world) end
    Hud.Sewer(nil)
    Sewer.Fade(0.0, 1.0, rescue and 0.05 or 0.35, true)
end

-- Faz a troca de lugar (false = o chão da rua ainda não carregou: tenta de novo daqui a pouco)
function Sewer.Jump(pawn, world, g)
    local D, mh = Sewer.data, g.mh
    local to, yaw
    if g.down then
        to = V(mh.sx + 130.0, mh.sy, D.floorZ + 100.0)
        yaw = 180.0
    else
        g.tries = g.tries + 1
        local spot = Sewer.SurfaceSpot(pawn, mh)
        if not spot and g.tries < 15 then return false end
        if not spot then Log("Bueiros: sem chao livre perto da tampa; saindo em cima dela") end
        spot = spot or V(mh.x, mh.y, mh.z + 10.0)
        to = V(spot.X, spot.Y, spot.Z + 100.0)
        pcall(function() yaw = cachedPC:GetControlRotation().Yaw end)
    end
    Sewer.Move(pawn, to, yaw)
    if g.down then pcall(function() cachedPC:SetControlRotation({ Pitch = 6.0, Yaw = yaw, Roll = 0.0 }) end) end
    if not g.rescue then Fx.Sound(g.down and P.SndLadder or P.SndLid, PawnLoc(pawn) or to, world) end
    Log(string.format("Bueiros: %s (%.0f, %.0f, %.0f)", g.down and "desceu" or ("subiu - " .. mh.label), to.X, to.Y, to.Z))
    return true
end

-- Som dos túneis (audio\boeiro_ambiente.mp3, em loop, dentro do jogo: mesmo jeito da chuva do DayNightMod)
function Sewer.SoundReady(pawn)
    local S = Sewer.snd
    if S.failed then return false end
    local pa = Addr(pawn)
    if pa and S.owner == pa and Valid(S.comp) and Valid(S.mp) then return true end
    S.owner, S.comp, S.mp, S.opened, S.playing = pa, nil, nil, false, false
    local compCls = StaticFindObject("/Script/MediaAssets.MediaSoundComponent")
    local mpCls = StaticFindObject("/Script/MediaAssets.MediaPlayer")
    if not (Valid(compCls) and Valid(mpCls)) then
        S.failed = true
        Log("Bueiros: sem o sistema de midia do jogo (sem som nos tuneis)")
        return false
    end
    local comp, mp
    pcall(function()
        comp = pawn:AddComponentByClass(compCls, false, {
            Rotation = { X = 0.0, Y = 0.0, Z = 0.0, W = 1.0 }, Translation = V(0, 0, 0), Scale3D = V(1, 1, 1) }, false)
    end)
    if Valid(comp) then pcall(function() mp = StaticConstructObject(mpCls, pawn) end) end
    if not (Valid(comp) and Valid(mp)) then
        S.failed = true
        Log("Bueiros: nao consegui criar o som dos tuneis")
        return false
    end
    pcall(function() comp.bAllowSpatialization = false end)
    pcall(function() mp.PlayOnOpen = true end)
    pcall(function() mp:SetLooping(true) end)
    pcall(function() comp:SetMediaPlayer(mp) end)
    pcall(function() comp:SetVolumeMultiplier(0.0) end)
    pcall(function() comp:Activate(true) end)
    pcall(function() comp:Start() end)
    S.comp, S.mp = comp, mp
    return true
end

function Sewer.Ambience(pawn, dt, on)
    local S = Sewer.snd
    if not on and not S.playing then return end
    if not Sewer.SoundReady(pawn) then return end
    local target = on and Config.SewerVolume or 0.0
    Sewer.vol = Sewer.vol + (target - Sewer.vol) * math.min(1.0, dt * 2.0)
    if math.abs(Sewer.vol - target) < 0.005 then Sewer.vol = target end
    if Sewer.vol > 0.005 then
        if not S.opened then
            S.opened = true
            local ok, res = pcall(function() return S.mp:OpenFile(DIR .. "audio\\boeiro_ambiente.mp3") end)
            if not ok or res == false then
                LogOnce("bueirosom", "Bueiros: nao consegui tocar audio\\boeiro_ambiente.mp3 (" .. tostring(res) .. ")")
            end
        elseif not S.playing then
            pcall(function() S.mp:Play() end)
        end
        S.playing = true
    elseif S.playing then
        pcall(function() S.mp:Pause() end)
        S.playing = false
    end
    pcall(function() S.comp:SetVolumeMultiplier(Sewer.vol) end)
end

function Sewer.Reset()
    if Sewer.go then Sewer.Fade(1.0, 0.0, 0.2, false) end
    if Valid(Sewer.actor) then pcall(function() Sewer.actor:K2_DestroyActor() end) end
    Sewer.actor, Sewer.pmc, Sewer.built, Sewer.failed = nil, nil, false, false
    Sewer.sec, Sewer.box, Sewer.light, Sewer.sign = 1, 1, 1, 1
    Sewer.lights, Sewer.signs, Sewer.mats, Sewer.shown, Sewer.inside = {}, {}, {}, nil, false
    Sewer.go, Sewer.eDown, Sewer.vol, Sewer.rescueAt = nil, false, 0.0, -100
    Sewer.snd = { owner = nil, comp = nil, mp = nil, failed = false, opened = false, playing = false }
    SetShared("HN2_InSewer", false)
end

function Sewer.Update(pawn, world, dt, onMap)
    local D = Sewer.data
    if not (Config.Sewers and D and onMap) then
        if Sewer.inside then Sewer.inside = false SetShared("HN2_InSewer", false) end
        Hud.Sewer(nil)
        return
    end
    local now = os.clock()
    local pl = PawnLoc(pawn)
    if not pl then return end
    if not Sewer.built and not Sewer.failed then
        local ok, err = pcall(Sewer.BuildStep, world)
        if not ok then Sewer.failed = true Log("Bueiros: erro montando os tuneis: " .. tostring(err)) end
    end
    -- descendo / subindo (tela preta)
    if Sewer.go then
        Hud.Sewer(nil)
        if now >= Sewer.go.at then
            local g = Sewer.go
            local ok, done = pcall(Sewer.Jump, pawn, world, g)
            if not ok then Log("Bueiros: erro ao descer/subir: " .. tostring(done)) done = true end
            if done then
                Sewer.go = nil
                Sewer.Fade(1.0, 0.0, 0.7, false)
            else
                g.at = now + 0.2
            end
        end
        return
    end
    -- lá embaixo? (nada mais do mapa fica nessa altura)
    local inside = Sewer.built and pl.Z < D.shaftTop + 300.0 and pl.Z > D.chanZ - 500.0
    if inside ~= Sewer.inside then
        Sewer.inside = inside
        Sewer.SetShown(inside)
        SetShared("HN2_InSewer", inside)
        Sewer.sharedAt = now
        Log(inside and "Nos bueiros: a policia e o Guest nao pegam voce aqui" or "Saiu dos bueiros")
    elseif now - Sewer.sharedAt > 2.0 then
        Sewer.sharedAt = now
        SetShared("HN2_InSewer", inside)
    end
    Sewer.Ambience(pawn, dt, inside)
    -- caiu para baixo dos túneis (ou o jogo carregou você aqui antes dos túneis ficarem prontos)
    if pl.Z < D.chanZ - 500.0 then
        Hud.Sewer(nil)
        if now - Sewer.rescueAt > 3.0 then
            Sewer.rescueAt = now
            local mh = Sewer.Nearest(pl, false)
            if mh then
                Log("Bueiros: voce caiu para baixo dos tuneis; voltando " .. (Sewer.built and "para uma sala" or "para a rua"))
                Sewer.Go(pawn, world, mh, Sewer.built, true)
            end
        end
        return
    end
    if not Sewer.built then Hud.Sewer(nil) return end
    -- placas viradas para você
    if inside and now - Sewer.signAt > 0.1 then
        Sewer.signAt = now
        local cam
        pcall(function() local q = cachedPC.PlayerCameraManager:GetCameraLocation() cam = V(q.X, q.Y, q.Z) end)
        if cam then
            for i, s in pairs(Sewer.signs) do
                local mh = D.manholes[i]
                local sx, sy = mh.sx + 20.0, mh.sy
                local dx, dy = cam.X - sx, cam.Y - sy
                if dx * dx + dy * dy < 2500.0 * 2500.0 and Valid(s) then
                    SetRel(s, V(sx, sy, D.floorZ + 245.0), { Pitch = 0.0, Yaw = math.deg(math.atan(dy, dx)), Roll = 0.0 }, nil)
                end
            end
        end
    end
    -- [E] perto de uma tampa (rua) ou de uma escada (lá embaixo)
    local e = KeyDown("E")
    local pressed = e and not Sewer.eDown
    Sewer.eDown = e
    if Bag.open or Busy(pawn) then Hud.Sewer(nil) return end
    local mh, d = Sewer.Nearest(pl, inside)
    local text
    if inside then
        if mh and d < 170.0 and pl.Z < D.floorZ + 260.0 then text = "[E]   CLIMB UP   -   " .. mh.label end
    elseif mh and d < Config.SewerReach and math.abs(pl.Z - (mh.z + 90.0)) < 170.0 then
        text = "[E]   ENTER THE SEWER"
    end
    Hud.Sewer(text)
    if text and pressed then Sewer.Go(pawn, world, mh, not inside, false) end
end

-- ===================== PEDRADA NO GUEST =====================
-- Ele some numa fumaça; quem tira ele do mapa por 1 minuto é o GuestHunterMod (que também para a
-- música e o batimento). Aqui só os efeitos e o aviso.
local GUEST_CLASSES = { "CH_GuestNew_Forest_C", "CH_Guest_C" }

function GuestAway.Is(a)
    local n = ClassName(a)
    for _, cn in ipairs(GUEST_CLASSES) do if n == cn then return true end end
    return false
end

-- Guests no mapa (procurar no jogo todo custa caro: no máximo a cada maxAge segundos)
function GuestAway.List(maxAge)
    local shared = Shared("HN2_GuestBot")
    if shared ~= nil and Valid(shared) then return { shared } end
    maxAge = math.max(maxAge or 5, 5)
    local now = os.clock()
    if now - GuestAway.cacheAt >= maxAge then
        GuestAway.cacheAt = now
        local out = {}
        for _, cn in ipairs(GUEST_CLASSES) do
            for _, g in ipairs(FindAllOf(cn) or {}) do
                if g:IsValid() then
                    local nm = ""
                    pcall(function() nm = g:GetFName():ToString() end)
                    if not nm:find("^Default__") then table.insert(out, g) end
                end
            end
        end
        GuestAway.cache = out
        return out
    end
    local keep = {}
    for _, g in ipairs(GuestAway.cache) do if Valid(g) then table.insert(keep, g) end end
    GuestAway.cache = keep
    return keep
end

-- A pedrinha passou perto do corpo do Guest? (o raio do jogo às vezes atravessa ele)
function GuestAway.Near(loc, last)
    local now = os.clock()
    for _, g in ipairs(GuestAway.List(0.5)) do
        if now - (GuestAway.hitAt[Addr(g) or 0] or -100) > 3 then
            local gl = PawnLoc(g)
            if gl then
                for _, pt in ipairs({ loc, last, Mul(Add(loc, last), 0.5) }) do
                    local dx, dy, dz = pt.X - gl.X, pt.Y - gl.Y, pt.Z - gl.Z
                    if dx * dx + dy * dy < 75.0 * 75.0 and math.abs(dz) < 120.0 then return g end
                end
            end
        end
    end
    return nil
end

function GuestAway.Hit(g, world, pawn)
    local loc = PawnLoc(g)
    if loc then
        Fx.Effect(P.FxSmoke, loc, nil, 1.0, world, 3.5)
        Fx.Effect(P.FxFeathers, V(loc.X, loc.Y, loc.Z + 40.0), nil, 1.0, world, 3.5)
        Fx.Effect(P.FxCrows, V(loc.X, loc.Y, loc.Z + 80.0), nil, 1.0, world, 4.0)
        Fx.Sound(P.SndPoof, loc, world)
        Fx.Sound(P.SndCrows, loc, world)
    end
    GuestAway.hitAt[Addr(g) or 0] = os.clock()
    GuestAway.count = GuestAway.count + 1
    SetShared("HN2_GuestHit", GuestAway.count)
    Log("Pedrada no Guest: ele sumiu na fumaca (volta em 1 minuto)")
end

-- ===================== DRONES DA POLÍCIA (PoliciaMod) =====================
-- O PoliciaMod avisa quais são os drones (HN2_Drone1..6); pedrada derruba.
function Drones.List()
    local out = {}
    for i = 1, 6 do
        local d = Shared("HN2_Drone" .. i)
        if d ~= nil and Valid(d) then table.insert(out, d) end
    end
    return out
end

function Drones.Near(loc, last, hitActor)
    local list = Drones.List()
    if #list == 0 then return nil end
    for _, d in ipairs(list) do
        if hitActor and Addr(hitActor) == Addr(d) then return d end
        local dl = PawnLoc(d)
        if dl then
            for _, pt in ipairs({ loc, last, Mul(Add(loc, last), 0.5) }) do
                if Len(Sub(pt, dl)) < 120.0 then return d end
            end
        end
    end
    return nil
end

function Drones.Hit(d, world)
    local l = PawnLoc(d)
    if l then
        Fx.Effect(P.FxBoom, l, nil, 0.6, world, 3.0)
        Fx.Effect(P.FxSpark, l, nil, 0.8, world, 1.0)
        Fx.Sound(P.SndHit, l, world)
        Fx.Sound(P.SndPoof, l, world)
    end
    -- avisa o PoliciaMod QUAL drone caiu (o jogo demora para apagar o ator da memória) e para o motor
    SetShared("HN2_DroneDownAddr", Addr(d))
    if AKS() then pcall(function() AKS():StopActor(d) end) end
    pcall(function() d:K2_DestroyActor() end)
    Drones.count = Drones.count + 1
    SetShared("HN2_DroneDown", Drones.count)
    Log("Pedrada derrubou um drone da policia")
end

-- ===================== LOOP =====================
local Loop = { pawnAddr = nil, since = 0, worldAddr = nil, scanAt = 0, frameAt = os.clock(), giveTried = 0 }

local function ResetWorld()
    Sling.styled, Sling.heldAddr = {}, nil
    Tele.styled, Tele.known, Tele.heldRec, Tele.go = {}, {}, nil, nil
    Tele.snd = { owner = nil, comp = nil, mp = nil, failed = false }
    if TeleMenu.open then TeleMenu.Close(false) end
    TeleMenu.built, TeleMenu.rows, TeleMenu.widgets = false, {}, {}
    Bag.open = false
    Peb.list, Peb.pileAt = {}, os.clock()
    if Menu.open then Menu.Close(false) end
    Menu.built, Menu.rows, Menu.widgets = false, {}, {}
    if Valid(Hud.widget) then pcall(function() Hud.widget:RemoveFromParent() end) end
    Hud.widget, Hud.promptText, Hud.sewerShown = nil, nil, nil
    Aim.state, Aim.pose, Aim.fov = "idle", false, nil
    for _, c in ipairs(Coin.list) do
        if Valid(c.actor) then pcall(function() c.actor:K2_DestroyActor() end) end
    end
    Coin.list, Coin.anchors, Coin.filled = {}, {}, false
    if Valid(Shop.ivan) then pcall(function() Shop.ivan:K2_DestroyActor() end) end
    Shop.ivan, Shop.pmc, Shop.cyl, Shop.spot, Shop.sec, Shop.shown, Shop.spotAt = nil, nil, nil, nil, nil, nil, -100
    Sewer.Reset()
    Help.open, Help.built, Help.widgets = false, false, {}
end

local function Frame()
    local now = os.clock()
    -- vigia o New Game do menu (tenta de novo se não deu quando o mod carregou)
    if not NewGame.hooked and now - NewGame.at > 3.0 then
        NewGame.at = now
        NewGame.Hook()
    end
    local pawn = GetPawn()
    if not pawn then return end
    local dt = now - Loop.frameAt
    Loop.frameAt = now
    local world
    pcall(function() world = pawn:GetWorld() end)
    if not Valid(world) then return end
    local wa, pa = Addr(world), Addr(pawn)
    if wa ~= Loop.worldAddr or pa ~= Loop.pawnAddr then
        Loop.worldAddr, Loop.pawnAddr, Loop.since = wa, pa, now
        Loop.onMap = OnMainMap(world, pawn)
        ResetWorld()
        return
    end
    Boards.Guard(now - Loop.since, Loop.onMap)
    if now - Loop.since < 4.0 then return end
    local paused = false
    pcall(function() paused = GSL():IsGamePaused(pawn) == true end)
    if paused then
        -- menu de pausa do jogo por cima: fecha a loja sem mexer no mouse (o jogo cuida dele)
        if Menu.open then Menu.Close(true) Menu.fixAfterPause = true end
        if TeleMenu.open then TeleMenu.Close(true) Menu.fixAfterPause = true end
        if Help.open then Help.Close() end
        Hud.Hide()
        return
    end
    if Menu.fixAfterPause then
        Menu.fixAfterPause = false
        UiMode(false, nil, false)
    end

    -- de tempos em tempos: estilingues novos (chão, mão, bolsa), pedrinhas que foram para a bolsa
    if now - Loop.scanAt > 0.25 then
        Loop.scanAt = now
        if now - (Loop.slingAt or -100) > 3.0 then
            Loop.slingAt = now
            local live = {}
            for _, a in ipairs(Sling.All()) do
                local rec = Sling.Restyle(a, world)
                if rec then live[Addr(a) or 0] = rec end
            end
            for addr, rec in pairs(Sling.styled) do
                if not live[addr] then Sling.styled[addr] = nil end
            end
        end
        -- teletransportadores que sumiram saem da lista (de 6 em 6 s, sem procurar no jogo todo)
        if now - (Loop.teleAt or -100) > 6.0 then
            Loop.teleAt = now
            for addr, rec in pairs(Tele.styled) do
                if not (Valid(rec.actor) and Valid(rec.root)) then
                    Tele.styled[addr] = nil
                    Tele.known[addr] = nil
                end
            end
        end
        -- fora da mão e da bolsa, o teletransportador volta a ficar reto no item
        for _, rec in pairs(Tele.styled) do
            if rec ~= Tele.heldRec and not rec.bag then Tele.Unface(rec) end
        end
        -- jogo novo (reserva): o tempo de jogo do save do jogo voltou para o começo?
        if Loop.onMap and now - NewGame.checkAt > 20.0 then
            NewGame.checkAt = now
            NewGame.Check()
        end
        Peb.FromInventory(pawn)
        if Res.ok and not Valid(Res.holder) then Res.Hold() end
    end

    local owned = Sling.Owned(pawn)
    local held = Sling.Held(pawn)
    -- todo quadro: se o jogo mostrar a lanterna de novo (ao trocar de item), ela some na hora
    local heldRec = held and Sling.Restyle(held, world) or nil
    -- bolsa aberta: as cópias que o jogo mostra dentro dela ganham o modelo na hora
    local okb, eb = pcall(Bag.Update, pawn, world)
    if not okb then LogOnce("bolsaerro" .. tostring(eb), "Erro na bolsa: " .. tostring(eb)) end
    local power = Aim.Update(pawn, world, heldRec, dt)
    Peb.Update(pawn, world)
    -- moedas, loja do Ivan e menu (um erro num não para os outros)
    if Loop.onMap then
        local ok1, e1 = pcall(Coin.Update, pawn, world, dt)
        if not ok1 then LogOnce("moedaerro" .. tostring(e1), "Erro nas moedas: " .. tostring(e1)) end
        local ok2, e2 = pcall(Shop.Update, pawn, world, dt)
        if not ok2 then LogOnce("lojaerro" .. tostring(e2), "Erro na loja: " .. tostring(e2)) end
        local ok3, e3 = pcall(Menu.Update, pawn, world)
        if not ok3 then LogOnce("menuerro" .. tostring(e3), "Erro no menu: " .. tostring(e3)) end
    end
    Fx.Update()
    Boards.Update()
    -- montinhos de pedrinhas de graça (desligados por padrão)
    if Config.PileEvery > 0 and owned and now - Peb.pileAt > Config.PileEvery then
        Peb.pileAt = now
        local piles = 0
        for _, p in ipairs(Peb.list) do if not p.shot then piles = piles + 1 end end
        if piles < Config.PileMax * Config.PilePieces then Peb.MakePile(pawn, world, false) end
    end
    Hud.Update(cachedPC, world, owned, heldRec ~= nil, power, Loop.onMap)
    -- teletransportador e a lista de casas (um erro num não para o resto)
    local ok4, e4 = pcall(Tele.Update, pawn, world, dt, Loop.onMap)
    if not ok4 then LogOnce("teleerro" .. tostring(e4), "Erro no teletransportador: " .. tostring(e4)) end
    local ok5, e5 = pcall(TeleMenu.Update, pawn, world)
    if not ok5 then LogOnce("telemenuerro" .. tostring(e5), "Erro na lista de casas: " .. tostring(e5)) end
    -- bueiros (túneis debaixo do mapa) e a lista de atalhos (tecla M)
    local ok6, e6 = pcall(Sewer.Update, pawn, world, dt, Loop.onMap)
    if not ok6 then LogOnce("bueiroerro" .. tostring(e6), "Erro nos bueiros: " .. tostring(e6)) end
    local ok7, e7 = pcall(Help.Update, world)
    if not ok7 then LogOnce("ajudaerro" .. tostring(e7), "Erro na lista de atalhos: " .. tostring(e7)) end
end

local function FrameSafe()
    local ok, err = pcall(Frame)
    if not ok then
        LogOnce("erro" .. tostring(err), "Erro: " .. tostring(err))
        -- nunca deixa você preso com a loja ou a lista de casas aberta (sem andar e sem olhar)
        if Menu.open then pcall(Menu.Close, false) end
        if TeleMenu.open then pcall(TeleMenu.Close, false) end
        if Sewer.go then Sewer.go = nil pcall(Sewer.Fade, 1.0, 0.0, 0.5, false) end
    end
    return false
end

if type(LoopInGameThreadAfterFrames) == "function" then
    LoopInGameThreadAfterFrames(1, FrameSafe)
elseif type(LoopInGameThreadWithDelay) == "function" then
    LoopInGameThreadWithDelay(16, FrameSafe)
else
    LoopAsync(16, function() ExecuteInGameThread(FrameSafe) return false end)
end

-- ===================== TECLAS =====================
local function BringSafe()
    local ok, err = pcall(function()
        local pawn = GetPawn()
        if not pawn then return end
        local world = pawn:GetWorld()
        if Sling.Owned(pawn) then Log("F4: o estilingue ja esta com voce") return end
        local found
        for _, a in ipairs(Sling.All()) do found = a break end
        if not found and not Save.given then
            Log("F4: voce ainda nao comprou o estilingue (loja do Ivan, na casa da arvore)")
            return
        end
        local a = PlaceNear(pawn, world, found)
        if a then Log(found and "Estilingue trazido para perto de voce" or "Estilingue novo criado perto de voce (voce ja tinha comprado)") end
    end)
    if not ok then Log("Erro (F4): " .. tostring(err)) end
end
local function AmmoSafe()
    AddAmmo(10)
    Log("+10 pedrinhas (total " .. math.floor(Save.ammo) .. ")")
end
RegisterKeyBind(Key.F4, function() ExecuteInGameThread(BringSafe) end)
RegisterKeyBind(Key.F4, { ModifierKey.CONTROL }, function() ExecuteInGameThread(AmmoSafe) end)
local function CoinsSafe()
    AddCoins(10)
    Log("+10 moedas (total " .. math.floor(Save.coins) .. ")")
end
RegisterKeyBind(Key.F4, { ModifierKey.SHIFT }, function() ExecuteInGameThread(CoinsSafe) end)

math.randomseed(os.time())
Log(string.format("Carregado. Moedas: %d | pedrinhas: %d | loja do Ivan na casa da arvore (%d:00-%d:00). Estilingue: segure e solte o botao esquerdo. F4 traz o estilingue, Ctrl+F4 +10 pedrinhas, Shift+F4 +10 moedas. M: lista de atalhos. Bueiros: E perto de uma tampa.",
    math.floor(Save.coins), math.floor(Save.ammo), Config.ShopOpenHour, Config.ShopCloseHour))
