--[[
    PoliciaMod - Hello Neighbor 2 (UE4SS)

    NÍVEL DE POLÍCIA (HUD de estrelas, em cima, à direita)
    - Ser pego por qualquer IA do jogo 3 vezes aumenta uma estrela (máximo 3). Só conta na sequência a
      captura que acontece até 5 minutos depois da anterior; depois disso a contagem recomeça.
    - 1 estrela: o policial Keith Nielsen te persegue pelo mapa inteiro, dentro ou fora da área dele.
    - 2 estrelas: a policial Leslie dirige a viatura pelas ruas gravadas com Home (sem rota gravada, ela
      vem pelo caminho do jogo). Se ela te ver (ou chegar perto), para
      o carro, desce e vai atrás de você. Se ela te pegar, os itens da sua bolsa são confiscados e
      levados para a casa do Keith (a casa em frente à casa da árvore).
    - 3 estrelas: 5 drones da polícia de uma vez te seguem em qualquer altura, um pouco acima de você,
      e atiram (o tiro te dá um empurrão). Só caem com pedrada de estilingue, e cada drone derrubado é
      substituído por outro em poucos segundos: eles nunca param de vir.
    PARA DESPISTAR
    - 6 minutos sem ser pego por nenhuma IA: a polícia desiste.
    - Arbustos: agora dá para entrar em qualquer arbusto do mapa. Escondido nele, as IAs perdem você de
      vista (o Guest também); 10 s escondido e a polícia perde você (zera as estrelas).
    ROTA DA VIATURA: Home começa/termina a gravação de um trecho (ande pelo meio da rua); Delete apaga
      o último trecho. A rota fica em rota_viatura.txt (pasta do mod). Enquanto grava, a polícia para.
    Teclas de teste: Ctrl+F11 = +1 estrela, Shift+F11 = zera a polícia.
--]]

-- ===================== CONFIGURAÇÃO =====================
-- Coletor de lixo do Lua em modo "geracional": sem pausas grandes com muitos objetos temporários
pcall(collectgarbage, "generational")

local Config = {
    CatchesPerStar = 3,       -- capturas para subir uma estrela
    CatchWindow    = 300,     -- s: a próxima captura precisa ser em até 5 minutos para contar na sequência
    ClearAfter     = 360,     -- s sem ser pego por nenhuma IA (6 minutos): a polícia desiste (zera as estrelas)
    HideToClear    = 10,      -- s escondido num arbusto: a polícia perde você
    BushWords      = { "bush", "shrub", "hedge" },  -- nomes de malha que contam como arbusto
    BushMinHalf    = 40.0,    -- só arbustos com mais de ~80 cm de altura escondem você
    -- 1 estrela: Keith Nielsen
    ChaseSpeed     = 470.0,   -- velocidade máxima dos policiais correndo atrás de você (cm/s)
    ChaseFactor    = 0.85,    -- policiais correm a 85% da sua corrida (correndo você escapa)
    NielsenNear    = 3500.0,  -- longe mais que isso (e fora da sua visão): o Keith aparece mais perto
    -- 2 estrelas: Leslie na viatura
    CarSpeed       = 750.0,   -- velocidade da viatura (cm/s)
    SeatLift       = 10.0,    -- a bacia da Leslie fica tantos cm acima do banco do motorista
    RunAnimSpeed   = 600.0,   -- velocidade (cm/s) da animação de correr dos policiais
    LeslieWalk     = 200.0,   -- velocidade da Leslie voltando para a viatura (cm/s)
    WalkAnimSpeed  = 170.0,   -- velocidade (cm/s) da animação de andar dos policiais
    SirenTimes     = 3,       -- quantas vezes a sirene toca por viatura (para não enjoar)
    SirenSeconds   = 5.0,     -- quanto tempo cada sirene toca (s)
    SirenGap       = 25.0,    -- s entre uma sirene e outra (quando ela chega perto)
    SpotDistance   = 2200.0,  -- da viatura, ela te vê a até 22 m (com visão livre)
    CarMin         = 2500.0,  -- a viatura aparece entre 25 e 50 m de você, fora da sua visão
    CarMax         = 5000.0,
    RouteStep      = 300.0,   -- gravação da rota (Home): um ponto a cada 3 m andados
    RouteJump      = 2000.0,  -- pulo de mais de 20 m entre pontos (teleporte): começa outro trecho
    RouteJoin      = 450.0,   -- pontos de trechos diferentes mais perto que isso viram cruzamento
    RouteGap       = 6000.0,  -- ponta solta de um trecho liga em linha reta à rua da frente (até 60 m, sem nada no meio)
    RouteTurnCost  = 2500.0,  -- dar meia-volta "custa" 25 m a mais (ela prefere seguir em frente)
    RouteGetOut    = 3000.0,  -- parada no ponto da rota mais perto de você: desce se você estiver a até 30 m
    -- 3 estrelas: drones
    Drones         = 5,       -- drones que chegam de uma vez nas 3 estrelas
    DronesMax      = 5,       -- drones no ar ao mesmo tempo (os derrubados sempre são substituídos)
    DroneSpawnGap  = 0.5,     -- s entre um drone e outro chegando (a onda de 5 chega em ~2 s)
    DroneHeight    = 450.0,   -- quanto acima de você eles voam (cm)
    DroneKeep      = 700.0,   -- distância que cada drone tenta manter de você (cm)
    DroneMaxSpeed  = 0.8,     -- velocidade máxima do drone (x a sua velocidade correndo: dá para fugir)
    DroneAccel     = 260.0,   -- aceleração do drone (cm/s²): ele demora para virar e frear
    DroneLoseAt    = 4500.0,  -- mais longe que isso por DroneLoseTime s: o drone perde você e vai embora
    DroneLoseTime  = 10.0,
    DroneRange     = 2500.0,  -- alcance do tiro (cm)
    DroneFireEvery = 10,      -- s entre um tiro e outro de cada drone
    DronePush      = 1100.0,  -- força do empurrão do tiro
    DroneRespawn   = 3,       -- s até chegar um drone novo no lugar de um derrubado
}

local P = {
    Nielsen     = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Nielsen/CH_Policeman_Nielsen_v2.CH_Policeman_Nielsen_v2_C",
    Leslie      = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Leslie/CH_Policeman_Leslie.CH_Policeman_Leslie_C",
    LeslieBody  = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Leslie/Mesh/SK_Policeman_Leslie_Body.SK_Policeman_Leslie_Body",
    LeslieHead  = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Leslie/Mesh/SK_Policeman_Leslie_Head.SK_Policeman_Leslie_Head",
    AnimRun     = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Nielsen/Animations/Movement/A_Policeman_Nielsen_Run.A_Policeman_Nielsen_Run",
    AnimWalk    = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Nielsen/Animations/Movement/A_Policeman_Nielsen_Walk.A_Policeman_Nielsen_Walk",
    AnimStand   = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Nielsen/Animations/Movement/A_Policeman_Nielsen_Idle.A_Policeman_Nielsen_Idle",
    Car         = "/Game/HNMain/Characters/Vehicle/PoliceCar/BP_PoliceCar.BP_PoliceCar_C",
    CarStatic   = "/Game/HNMain/Blueprints/World/BP_PoliceCar_Static.BP_PoliceCar_Static_C",
    AnimIn      = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Leslie/Animations/Car/A_Policeman_Leslie_Car_GetsInto.A_Policeman_Leslie_Car_GetsInto",
    AnimOut     = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Leslie/Animations/Car/A_Policeman_Leslie_Car_GetsOut.A_Policeman_Leslie_Car_GetsOut",
    AnimIdle    = "/Game/HNMain/Characters/NPC/Policemen/Policeman_Leslie/Animations/Car/A_Policeman_Leslie_Car_Idle.A_Policeman_Leslie_Car_Idle",
    AnimDoor    = "/Game/HNMain/Characters/Vehicle/PoliceCar/Animations/A_Car_Police_Door_Left_Opens.A_Car_Police_Door_Left_Opens",
    DroneMesh   = "/HN2DLC/Mesh/Drone/SM_FlyingDroneDLC.SM_FlyingDroneDLC",
    Sphere      = "/Engine/BasicShapes/Sphere.Sphere",
    BasicMat    = "/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial",
    FxTrail     = "/Game/HNMain/Effects/Particles/Niagara/FallingObjectDust/NS_FallingObjectTrails.NS_FallingObjectTrails",
    FxSpark     = "/Game/HNMain/Effects/Particles/Niagara/ElectricSpark/NS_ElectricSpark.NS_ElectricSpark",
    FxSmoke     = "/Game/HNMain/Effects/Particles/Niagara/DoorDestruction/NS_SmokeDoor.NS_SmokeDoor",
    SndDrone    = "/Game/Marketplace/Wwise/Event/DLC/SFX/Play_drone_flying.Play_drone_flying",
    SndDroneOff = "/Game/Marketplace/Wwise/Event/DLC/SFX/Stop_drone_flying.Stop_drone_flying",
    SndShot     = "/Game/Marketplace/Wwise/Event/InteractiveObjects/Shotgun/Play_shotgun_shot.Play_shotgun_shot",
    SndHit      = "/Game/Marketplace/Wwise/Event/Impacts/Items/Play_stone_impact.Play_stone_impact",
    SndDoorOpen = "/Game/Marketplace/Wwise/Event/InteractiveObjects/PoliceCar/Play_car_door_open.Play_car_door_open",
    SndDoorShut = "/Game/Marketplace/Wwise/Event/InteractiveObjects/PoliceCar/Play_car_door_close.Play_car_door_close",
    SndStar     = "/Game/Marketplace/Wwise/Event/InteractiveObjects/Cash_register/Play_cash_register_open.Play_cash_register_open",
}
-- ========================================================

local TAG = "[PoliciaMod] "
local function Log(msg) print(TAG .. msg .. "\n") end
local said = {}
local function LogOnce(k, msg) if not said[k] then said[k] = true Log(msg) end end
local function V(x, y, z) return { X = x, Y = y, Z = z } end
local function Len(v) return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z) end
local function Sub(a, b) return V(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
local function Add(a, b) return V(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
local function Mul(a, s) return V(a.X * s, a.Y * s, a.Z * s) end
local ROT0 = { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }
local REASON = "PoliciaMod"

local function ModDir()
    local src = debug.getinfo(1, "S").source or ""
    src = src:gsub("^@", "")
    return src:match("^(.*[/\\])Scripts[/\\][^/\\]*$") or "ue4ss/Mods/PoliciaMod/"
end
local DIR = ModDir()

local function Valid(o)
    local ok, v = pcall(function() return o ~= nil and o:IsValid() end)
    return ok and v == true
end
local function Addr(o)
    local ok, a = pcall(function() return o:GetAddress() end)
    return ok and a or nil
end
local function Find(path)
    local o = StaticFindObject(path)
    if Valid(o) then return o end
    pcall(function() LoadAsset(path) end)
    o = StaticFindObject(path)
    if Valid(o) then return o end
    pcall(function() LoadAsset((path:gsub("%.[^%.]+$", ""))) end)
    o = StaticFindObject(path)
    if Valid(o) then return o end
    return nil
end
local cache, assetMiss = {}, {}
local function Asset(path)
    -- sempre pergunta ao jogo (rápido): um asset sem uso pode ser apagado da memória pelo jogo
    local o = StaticFindObject(path)
    if Valid(o) then return o end
    if assetMiss[path] and os.clock() - assetMiss[path] < 30 then return nil end
    o = Find(path)
    if not o then assetMiss[path] = os.clock() end
    cache[path] = o
    if not o then LogOnce("faltou" .. path, "Nao achei no jogo: " .. path) end
    return o
end
local libCache = {}
local function Lib(path)
    local o = libCache[path]
    if o and Valid(o) then return o end
    o = StaticFindObject(path)
    if Valid(o) then libCache[path] = o return o end
    return nil
end
local function Shared(name)
    local ok, v = pcall(function() return ModRef:GetSharedVariable(name) end)
    if ok then return v end
    return nil
end
local function SetShared(name, v) pcall(function() ModRef:SetSharedVariable(name, v) end) end
local function ClassName(a)
    local n = ""
    pcall(function()
        if a ~= nil and a:IsValid() then n = a:GetClass():GetFName():ToString() end
    end)
    return n
end
local function Loc(a)
    local l
    pcall(function() local q = a:K2_GetActorLocation() l = V(q.X, q.Y, q.Z) end)
    return l
end
local function KSL() return Lib("/Script/Engine.Default__KismetSystemLibrary") end

-- Caixa do ator (centro e meia-medida), só com números de verdade
local function ActorBox(a)
    local o, e = {}, {}
    local ok = pcall(function() a:GetActorBounds(false, o, e, false) end)
    local ox, oy, oz = tonumber(o.X), tonumber(o.Y), tonumber(o.Z)
    local ex, ey, ez = tonumber(e.X), tonumber(e.Y), tonumber(e.Z)
    if not (ok and ox and oy and oz and ex and ey and ez) then return nil end
    return { X = ox, Y = oy, Z = oz }, { X = ex, Y = ey, Z = ez }
end
local function NFL() return Lib("/Script/Niagara.Default__NiagaraFunctionLibrary") end
local function AKS() return Lib("/Script/AkAudio.Default__AkGameplayStatics") end
local function GSL() return Lib("/Script/Engine.Default__GameplayStatics") end
local function BFL() return Lib("/Script/HelloNeighbor2.Default__BFLWwiseSound") end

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

-- Raio do jogo: ponto, ator e material atingidos
local traceMode = nil
local function Trace(pawn, from, to, extra)
    if traceMode == false or not KSL() then return nil end
    local clr = { R = 0.0, G = 0.0, B = 0.0, A = 0.0 }
    local function run(mode)
        local hit = {}
        local ignore = {}
        if extra then for _, a in ipairs(extra) do if Valid(a) then table.insert(ignore, a) end end end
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
            if ok then traceMode = 2 else traceMode = false return nil end
        end
    end
    if not ok or not res then return nil end
    local out = {}
    pcall(function() local q = hit.ImpactPoint out.loc = V(q.X, q.Y, q.Z) end)
    if not out.loc then pcall(function() local q = hit.Location out.loc = V(q.X, q.Y, q.Z) end) end
    pcall(function() local q = hit.ImpactNormal out.normal = V(q.X, q.Y, q.Z) end)
    pcall(function() local a = hit.Actor:Get() if a and a:IsValid() then out.actor = a end end)
    pcall(function()
        local m = hit.PhysMaterial:Get()
        if m and m:IsValid() then out.mat = m:GetFName():ToString() end
    end)
    return out.loc and out or nil
end

local navSys = nil
local function ProjectToNav(pawn, p, ext)
    if not Valid(navSys) then navSys = Lib("/Script/NavigationSystem.Default__NavigationSystemV1") end
    if not navSys then return nil end
    local out = {}
    local ok, res = pcall(function() return navSys:K2_ProjectPointToNavigation(pawn, p, out, nil, nil, ext or V(300, 300, 600)) end)
    if ok and res and out.X then return V(out.X, out.Y, out.Z) end
    return nil
end

-- Caminho pela navegação do jogo (lista de pontos)
local function NavPath(world, from, to)
    if not Valid(navSys) then navSys = Lib("/Script/NavigationSystem.Default__NavigationSystemV1") end
    if not navSys then return nil end
    local pts = {}
    pcall(function()
        local path = navSys:FindPathToLocationSynchronously(world, from, to, nil, nil)
        local arr = path.PathPoints
        for i = 1, arr:GetArrayNum() do
            local q = arr[i]
            table.insert(pts, V(q.X, q.Y, q.Z))
        end
    end)
    if #pts >= 2 then return pts end
    return nil
end

local function ControlYaw()
    local y = 0
    pcall(function() y = cachedPC:GetControlRotation().Yaw end)
    return y
end

-- Algo está na sua tela (na sua frente, sem parede no meio)?
local function OnScreen(pawn, gl, pl)
    local fwd
    pcall(function()
        local r = cachedPC:GetControlRotation()
        local yaw, pitch = math.rad(r.Yaw), math.rad(r.Pitch)
        fwd = V(math.cos(pitch) * math.cos(yaw), math.cos(pitch) * math.sin(yaw), math.sin(pitch))
    end)
    if not fwd then return false end
    local d = Sub(gl, V(pl.X, pl.Y, pl.Z + 60))
    local len = Len(d)
    if len < 1 then return true end
    if (d.X * fwd.X + d.Y * fwd.Y + d.Z * fwd.Z) / len < 0.45 then return false end
    local hit = Trace(pawn, V(pl.X, pl.Y, pl.Z + 60), gl)
    if hit and Len(Sub(hit.loc, gl)) > 200 then return false end
    return true
end

-- Visão livre entre dois pontos (sem parede no meio)?
local function CanSee(pawn, from, to)
    local hit = Trace(pawn, from, to)
    return not hit or Len(Sub(hit.loc, to)) < 150
end

-- Lugar no chão (navegação) entre minD e maxD de você, atrás de você
local function SpotBehind(pawn, minD, maxD)
    local pl = Loc(pawn)
    if not pl then return nil end
    local yaw = ControlYaw()
    for _ = 1, 20 do
        local a = math.rad(yaw + 180 + (math.random() * 2 - 1) * 80)
        local d = minD + math.random() * (maxD - minD)
        local p = ProjectToNav(pawn, V(pl.X + math.cos(a) * d, pl.Y + math.sin(a) * d, pl.Z), V(400, 400, 900))
        if p and math.abs(p.Z - pl.Z) < 600 then
            local g = Trace(pawn, V(p.X, p.Y, p.Z + 200), V(p.X, p.Y, p.Z - 400))
            if g then return g.loc end
        end
    end
    return nil
end

local function PlaySound(path, loc, world)
    local ev = Asset(path)
    if ev and AKS() and loc then
        pcall(function() AKS():PostEventAtLocation(ev, loc, ROT0, "", world) end)
    end
end
-- Som que acompanha o ator (motor do drone, sirene)
local function PlayOn(actor, path)
    local ev, bfl = Asset(path), BFL()
    if ev and bfl and Valid(actor) then pcall(function() bfl:PlayAkEvent(actor, ev, "", "") end) end
end
local function StopOn(actor, path)
    local ev = Asset(path)
    if ev and AKS() then pcall(function() AKS():ExecuteActionOnEvent(ev, 0, actor, 300, 4, 0) end) end
end

local fxLive = {}
local function Effect(path, loc, scale, world, life)
    local sys = Asset(path)
    if not (sys and NFL() and loc) then return nil end
    local comp
    pcall(function() comp = NFL():SpawnSystemAtLocation(world, sys, loc, ROT0, V(scale, scale, scale), true, true, 0, true) end)
    if Valid(comp) then table.insert(fxLive, { comp = comp, off = os.clock() + (life or 3), kill = os.clock() + (life or 3) + 2 }) end
    return comp
end
local function EffectsUpdate()
    if #fxLive == 0 then return end
    local now, keep = os.clock(), {}
    for _, e in ipairs(fxLive) do
        if Valid(e.comp) then
            if now >= e.kill then
                pcall(function() e.comp:DeactivateImmediate() end)
                pcall(function() e.comp:K2_DestroyComponent(e.comp) end)
            else
                if now >= e.off and not e.stopped then e.stopped = true pcall(function() e.comp:Deactivate() end) end
                table.insert(keep, e)
            end
        end
    end
    fxLive = keep
end

local function Fade(from, to, secs, hold)
    pcall(function()
        cachedPC.PlayerCameraManager:StartCameraFade(from, to, secs, { R = 0.0, G = 0.0, B = 0.0, A = 1.0 }, false, hold)
    end)
end

-- ===================== ESTADO (ESTRELAS) =====================
local STATE_FILE = DIR .. "estado.txt"
local St = { stars = 0, count = 0, last = 0 }
do
    local f = io.open(STATE_FILE, "r")
    if f then
        for line in f:lines() do
            local k, v = line:match("^(%w+)=(.*)$")
            if k == "estrelas" then St.stars = math.max(0, math.min(3, tonumber(v) or 0))
            elseif k == "capturas" then St.count = tonumber(v) or 0
            elseif k == "ultima" then St.last = tonumber(v) or 0 end
        end
        f:close()
    end
    if St.last > 0 and os.time() - St.last >= Config.ClearAfter then St.stars, St.count = 0, 0 end
end
local function WriteState()
    local f = io.open(STATE_FILE, "w")
    if not f then return end
    f:write("# PoliciaMod: estrelas, capturas na sequencia e a hora da ultima captura (apague para zerar)\n")
    f:write("estrelas=" .. St.stars .. "\n")
    f:write("capturas=" .. St.count .. "\n")
    f:write("ultima=" .. math.floor(St.last) .. "\n")
    f:close()
end

-- ===================== ROTA DA VIATURA (GRAVADA COM Home) =====================
local ROUTE_FILE = DIR .. "rota_viatura.txt"
local Route = { segs = {}, rec = nil, ver = 0 }

function Route.Load()
    Route.segs = {}
    local f = io.open(ROUTE_FILE, "r")
    if not f then return end
    local cur
    for line in f:lines() do
        if line:match("^%s*trecho") then
            cur = {}
            table.insert(Route.segs, cur)
        else
            local x, y, z = line:match("^%s*(%-?[%d%.]+)%s+(%-?[%d%.]+)%s+(%-?[%d%.]+)")
            if x and tonumber(x) and tonumber(y) and tonumber(z) then
                if not cur then cur = {} table.insert(Route.segs, cur) end
                table.insert(cur, V(tonumber(x), tonumber(y), tonumber(z)))
            end
        end
    end
    f:close()
    local keep = {}
    for _, sg in ipairs(Route.segs) do if #sg >= 2 then table.insert(keep, sg) end end
    Route.segs = keep
    Route.ver = Route.ver + 1
end

function Route.Save()
    local f = io.open(ROUTE_FILE, "w")
    if not f then Log("Rota: nao consegui salvar " .. ROUTE_FILE) return false end
    f:write("# PoliciaMod - rota da viatura da Leslie (gravada no jogo com Home; Delete apaga o ultimo trecho)\n")
    f:write("# Cada 'trecho' e uma gravacao; cada linha e um ponto do chao: X Y Z (cm)\n")
    for i, sg in ipairs(Route.segs) do
        f:write("trecho " .. i .. "\n")
        for _, q in ipairs(sg) do f:write(string.format("%.0f %.0f %.0f\n", q.X, q.Y, q.Z)) end
    end
    f:close()
    return true
end

local function SegLen(sg)
    local L = 0
    for i = 2, #sg do L = L + Len(Sub(sg[i], sg[i - 1])) end
    return L
end

function Route.Total()
    local n, L = 0, 0
    for _, sg in ipairs(Route.segs) do n, L = n + #sg, L + SegLen(sg) end
    return n, L
end

-- Ponto do chão embaixo de você (só com os pés no chão: pulo e queda não contam)
local function FootPoint(pawn)
    local mode
    pcall(function() mode = pawn.CharacterMovement.MovementMode end)
    if mode ~= 1 and mode ~= 2 then return nil end
    local pl = Loc(pawn)
    if not pl then return nil end
    local hh = 90.0
    pcall(function() hh = pawn.CapsuleComponent:GetScaledCapsuleHalfHeight() end)
    if type(hh) ~= "number" or hh < 10 then hh = 90.0 end
    return V(pl.X, pl.Y, pl.Z - hh)
end

-- Fecha o trecho que está sendo gravado (entra na rota se tiver pelo menos 2 pontos)
function Route.EndSeg()
    local r = Route.rec
    if not (r and r.seg) then return end
    local sg = r.seg
    r.seg = nil
    if #sg < 2 then return end
    table.insert(Route.segs, sg)
    Route.ver = Route.ver + 1
    r.saved = r.saved + 1
    local a, b = sg[1], sg[#sg]
    Log(string.format("Rota: trecho %d gravado (%d pontos, %.0f m), de (%.0f, %.0f, %.0f) ate (%.0f, %.0f, %.0f)",
        #Route.segs, #sg, SegLen(sg) / 100, a.X, a.Y, a.Z, b.X, b.Y, b.Z))
end

function Route.Tick(pawn, now)
    local r = Route.rec
    if not r or now - (r.checkAt or 0) < 0.1 then return end
    r.checkAt = now
    local q = FootPoint(pawn)
    if not q then return end
    if not r.seg then r.seg = { q } return end
    local last = r.seg[#r.seg]
    local dx, dy = q.X - last.X, q.Y - last.Y
    local dh = math.sqrt(dx * dx + dy * dy)
    if dh > Config.RouteJump then
        -- teleportou (captura, jogo carregado): o que veio antes vira um trecho e começa outro
        Route.EndSeg()
        r.seg = { q }
    elseif dh >= Config.RouteStep then
        table.insert(r.seg, q)
    end
end

-- Termina a gravação e salva
function Route.Stop()
    local r = Route.rec
    if not r then return end
    Route.EndSeg()
    Route.rec = nil
    -- o tempo gravando não conta para a polícia desistir
    if St.last > 0 then St.last = St.last + (os.time() - r.t0) WriteState() end
    if r.saved > 0 then Route.Save() end
    local n, L = Route.Total()
    Log(string.format("Rota: gravacao terminada (%d trecho(s) novo(s)). Rota da viatura: %d trecho(s), %d pontos, %.0f m (arquivo rota_viatura.txt)",
        r.saved, #Route.segs, n, L / 100))
end

-- ===================== HUD (ESTRELAS, CAPTURAS, ESCONDIDO) =====================
local Hud = { widget = nil, canvas = nil, failed = false, stars = {}, pips = {}, flashUntil = 0, tex = {} }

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
local function Show(w, on)
    if Valid(w) then pcall(function() w:SetVisibility(on and 4 or 1) end) end
end
local function Tex(world, file)
    local t = Hud.tex[file]
    if Valid(t) then return t end
    t = nil
    pcall(function()
        t = Lib("/Script/Engine.Default__KismetRenderingLibrary"):ImportFileAsTexture2D(world, DIR .. "texturas\\" .. file)
    end)
    if not Valid(t) then t = nil end
    Hud.tex[file] = t
    return t
end
local function Img(world, file)
    local img = StaticConstructObject(StaticFindObject("/Script/UMG.Image"), Hud.widget.WidgetTree)
    local t = file and Tex(world, file)
    if t then pcall(function() img:SetBrushFromTexture(t, false) end) end
    return img
end

function Hud.Create(pc, world)
    if Hud.failed then return false end
    local wbl = Lib("/Script/UMG.Default__WidgetBlueprintLibrary")
    if not wbl then return false end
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
    widget:AddToViewport(46)
    widget:SetVisibility(3)
    Hud.widget, Hud.canvas = widget, canvas
    Hud.stars, Hud.pips = {}, {}
    for i = 1, 3 do
        local x = -24.0 - (3 - i) * 46.0
        local off = Img(world, "estrela_vazia.png")
        Slot(off, 1.0, 0.0, 1.0, 0.0, x, 22.0, 42.0, 42.0)
        local on = Img(world, "estrela.png")
        Slot(on, 1.0, 0.0, 1.0, 0.0, x, 22.0, 42.0, 42.0)
        Hud.stars[i] = { off = off, on = on }
    end
    for i = 1, Config.CatchesPerStar do
        local pip = Img(world, "branco.png")
        Slot(pip, 1.0, 0.0, 1.0, 0.0, -38.0 - (Config.CatchesPerStar - i) * 16.0, 70.0, 10.0, 10.0)
        Hud.pips[i] = pip
    end
    Hud.eye = Img(world, "olho.png")
    Slot(Hud.eye, 1.0, 0.0, 1.0, 0.0, -170.0, 20.0, 46.0, 46.0)
    Hud.bar = StaticConstructObject(StaticFindObject("/Script/UMG.ProgressBar"), tree)
    pcall(function() Hud.bar:SetFillColorAndOpacity({ R = 0.35, G = 0.85, B = 0.4, A = 1.0 }) end)
    Slot(Hud.bar, 1.0, 0.0, 1.0, 0.0, -24.0, 90.0, 130.0, 8.0)
    -- gravando a rota da viatura: ponto vermelho piscando + "REC" (em cima, no meio)
    Hud.recDot = Img(world, "branco.png")
    pcall(function() Hud.recDot:SetColorAndOpacity({ R = 1.0, G = 0.1, B = 0.1, A = 1.0 }) end)
    Slot(Hud.recDot, 0.5, 0.0, 0.5, 0.0, -78.0, 30.0, 16.0, 16.0)
    Hud.recText = StaticConstructObject(StaticFindObject("/Script/UMG.TextBlock"), tree)
    pcall(function() Hud.recText.Font.Size = 22 end)
    pcall(function() Hud.recText:SetShadowOffset({ X = 2.0, Y = 2.0 }) end)
    pcall(function() Hud.recText:SetShadowColorAndOpacity({ R = 0, G = 0, B = 0, A = 0.9 }) end)
    Slot(Hud.recText, 0.5, 0.0, 0.0, 0.0, -60.0, 22.0)
    Hud.recLast = nil
    Hud.last = nil
    LogOnce("hud", "HUD da policia pronto")
    return true
end

function Hud.Hide()
    if not Valid(Hud.widget) then return end
    for _, s in ipairs(Hud.stars) do Show(s.on, false) Show(s.off, false) end
    for _, p in ipairs(Hud.pips) do Show(p, false) end
    Show(Hud.eye, false) Show(Hud.bar, false)
    Show(Hud.recDot, false) Show(Hud.recText, false)
    Hud.last = nil
end

function Hud.Rec(rec)
    Show(Hud.recDot, rec ~= nil and math.floor(os.clock() * 2) % 2 == 0)
    Show(Hud.recText, rec ~= nil)
    if rec and Valid(Hud.recText) then
        local n = Route.Total()
        n = n + (rec.seg and #rec.seg or 0)
        local txt = "REC  " .. n .. " pts"
        if txt ~= Hud.recLast then
            Hud.recLast = txt
            pcall(function() Hud.recText:SetText(FText(txt)) end)
        end
    end
end

function Hud.Update(pc, world, onMap, hidden, hideFrac)
    local rec = Route.rec
    -- sem polícia, sem estar escondido e sem gravar rota: nada na tela
    if not rec and (not onMap or (St.stars == 0 and St.count == 0 and not hidden)) then Hud.Hide() return end
    if not (Valid(Hud.widget) and Valid(Hud.canvas)) then
        Hud.widget = nil
        if not Hud.Create(pc, world) then return end
    end
    Hud.Rec(rec)
    if not (onMap and (St.stars > 0 or St.count > 0 or hidden)) then
        for _, st in ipairs(Hud.stars) do Show(st.on, false) Show(st.off, false) end
        for _, pp in ipairs(Hud.pips) do Show(pp, false) end
        Show(Hud.eye, false) Show(Hud.bar, false)
        return
    end
    local now = os.clock()
    local blink = now < Hud.flashUntil and math.floor(now * 6) % 2 == 0
    for i, s in ipairs(Hud.stars) do
        local lit = i <= St.stars
        if lit and i == St.stars and blink then lit = false end
        Show(s.on, lit)
        Show(s.off, not lit)
    end
    for i, p in ipairs(Hud.pips) do
        local on = i <= St.count
        Show(p, St.count > 0)
        local k = on and "r" or "g"
        Hud.pipColor = Hud.pipColor or {}
        if Hud.pipColor[i] ~= k then
            Hud.pipColor[i] = k
            pcall(function()
                if on then p:SetColorAndOpacity({ R = 1.0, G = 0.25, B = 0.2, A = 1.0 })
                else p:SetColorAndOpacity({ R = 1.0, G = 1.0, B = 1.0, A = 0.35 }) end
            end)
        end
    end
    Show(Hud.eye, hidden)
    Show(Hud.bar, hidden and St.stars > 0)
    if hidden and St.stars > 0 and Valid(Hud.bar) then pcall(function() Hud.bar:SetPercent(hideFrac) end) end
end

-- ===================== CAPTURAS E ESTRELAS =====================
local Police = { lastCaught = -100, queue = {}, lastCounter = nil, wasStars = St.stars }
local Units = {}   -- declarado aqui; preenchido mais para frente

local function CaughtEvent(bot)
    if not Valid(bot) then bot = nil end
    table.insert(Police.queue, { bot = bot, t = os.clock() })
end

-- (sem ganchos do UE4SS: a captura do jogo é vista pelo estado do jogador, no loop)

function Police.Caught(bot, who)
    local now = os.clock()
    if now - Police.lastCaught < 5 then return end   -- a mesma captura avisada duas vezes
    Police.lastCaught = now
    local t = os.time()
    if St.last > 0 and t - St.last <= Config.CatchWindow then St.count = St.count + 1 else St.count = 1 end
    St.last = t
    local name = who or (bot and ClassName(bot):gsub("^CH_", ""):gsub("_C$", "")) or "IA"
    if St.count >= Config.CatchesPerStar then
        St.count = 0
        if St.stars < 3 then
            St.stars = St.stars + 1
            Hud.flashUntil = os.clock() + 2.5
            Log(string.format("Pego por %s: NIVEL DE POLICIA %d", name, St.stars))
        else
            Log("Pego por " .. name .. " (policia ja no maximo)")
        end
    else
        Log(string.format("Pego por %s (%d/%d para a proxima estrela)", name, St.count, Config.CatchesPerStar))
    end
    WriteState()
    -- a Leslie te pegou: confisca a bolsa
    if bot and Units.Confiscate and Units.IsLeslie and Units.IsLeslie(bot) then Units.Confiscate() end
end

function Police.Clear(why)
    if St.stars == 0 and St.count == 0 then return end
    St.stars, St.count = 0, 0
    WriteState()
    Log("A policia perdeu voce (" .. why .. ")")
end

-- ===================== ARBUSTOS: ENTRAR E SE ESCONDER =====================
local Bush = { comps = {}, boxes = {}, scan = nil, scanAt = -100, done = false, hidden = false,
               since = nil, actor = nil, checkAt = 0, failed = false }

local function IsBushName(n)
    n = (n or ""):lower()
    for _, w in ipairs(Config.BushWords) do if n:find(w, 1, true) then return true end end
    return false
end

local function BushTall(mesh)
    if not Valid(mesh) then return false end
    local ok = true
    pcall(function() ok = mesh:GetBounds().BoxExtent.Z >= Config.BushMinHalf end)
    return ok
end

-- Deixa você atravessar o arbusto (o resto do jogo continua batendo nele)
local function LetPawnIn(comp)
    pcall(function() comp:SetCollisionResponseToChannel(2, 1) end)  -- Pawn: sobrepõe em vez de bater
end

function Bush.Scan()
    if Bush.done then return end
    local now = os.clock()
    if not Bush.scan then
        if now - Bush.scanAt < 30 then return end
        Bush.scanAt = now
        Bush.comps, Bush.boxes = {}, {}
        local seen = {}
        for _, cn in ipairs({ "FoliageInstancedStaticMeshComponent", "HierarchicalInstancedStaticMeshComponent", "InstancedStaticMeshComponent" }) do
            for _, c in ipairs(FindAllOf(cn) or {}) do
                local a = Addr(c)
                if a and not seen[a] and c:IsValid() then
                    seen[a] = true
                    local mesh, name
                    pcall(function()
                        local m = c.StaticMesh
                        if m and m:IsValid() then mesh, name = m, m:GetFName():ToString() end
                    end)
                    if name and IsBushName(name) and BushTall(mesh) then
                        LetPawnIn(c)
                        table.insert(Bush.comps, c)
                    end
                end
            end
        end
        Bush.scan = { list = FindAllOf("StaticMeshActor") or {}, i = 1 }
        return
    end
    local sc = Bush.scan
    local last = math.min(#sc.list, sc.i + 1500)
    for k = sc.i, last do
        local a = sc.list[k]
        local comp, mesh, name
        pcall(function()
            if a and a:IsValid() then
                local c = a.StaticMeshComponent
                if c and c:IsValid() then
                    local m = c.StaticMesh
                    -- ator sem malha (ex.: o Ivan e as peças dos mods): pula
                    if m and m:IsValid() then comp, mesh, name = c, m, m:GetFName():ToString() end
                end
            end
        end)
        if name and IsBushName(name) and BushTall(mesh) then
            local b
            local o, e = ActorBox(a)
            if o and e.X > 10 and e.Y > 10 then b = { o = o, e = e, actor = a } end
            if b then
                LetPawnIn(comp)
                table.insert(Bush.boxes, b)
            end
        end
    end
    sc.i = last + 1
    if sc.i > #sc.list then
        Bush.scan = nil
        Bush.done = (#Bush.comps + #Bush.boxes) > 0
        Log(string.format("Arbustos para se esconder: %d grupos de folhagem e %d arbustos soltos", #Bush.comps, #Bush.boxes))
    end
end

-- Você está dentro de um arbusto? (devolve o ator do arbusto)
function Bush.Inside(pl)
    local P = V(pl.X, pl.Y, pl.Z - 20.0)
    for _, b in ipairs(Bush.boxes) do
        local o, e = b.o, b.e
        if math.abs(P.X - o.X) < e.X * 0.85 and math.abs(P.Y - o.Y) < e.Y * 0.85 and P.Z > o.Z - e.Z - 60 and P.Z < o.Z + e.Z then
            return b.actor
        end
    end
    if Bush.failed then return nil end
    for _, c in ipairs(Bush.comps) do
        if Valid(c) then
            local n = 0
            local ok, err = pcall(function()
                local arr = c:GetInstancesOverlappingSphere(P, 25.0, true)
                if type(arr) == "table" then n = #arr else n = arr:GetArrayNum() end
            end)
            if not ok then
                Bush.failed = true
                Log("Arbustos da folhagem: o jogo nao respondeu (" .. tostring(err) .. ")")
                return nil
            end
            if n > 0 then
                local owner
                pcall(function() owner = c:GetOwner() end)
                if Valid(owner) then return owner end
                return true
            end
        end
    end
    return nil
end

function Bush.Update(pawn, now)
    Bush.Scan()
    if now - Bush.checkAt < 0.25 then return end
    Bush.checkAt = now
    local pl = Loc(pawn)
    if not pl then return end
    local actor = Bush.Inside(pl)
    -- nos bueiros do EstilingueMod a polícia também perde você (como no arbusto)
    local inside = actor ~= nil or Shared("HN2_InSewer") == true
    if inside ~= Bush.hidden then
        Bush.hidden = inside
        if inside then
            Bush.since, Bush.actor = now, (actor ~= true) and actor or nil
            -- o jogo marca você como escondido
            if Valid(Bush.actor) then pcall(function() pawn:SetHideIn(0, Bush.actor) end) end
            LogOnce("arbusto1", "Escondido no arbusto: as IAs perdem voce de vista")
        else
            if Valid(Bush.actor) then pcall(function() pawn:SetHideIn(1, Bush.actor) end) end
            Bush.since, Bush.actor = nil, nil
        end
        SetShared("HN2_PlayerHidden", inside)
    end
end

function Bush.Reset(pawn)
    if Bush.hidden and Valid(pawn) and Valid(Bush.actor) then pcall(function() pawn:SetHideIn(1, Bush.actor) end) end
    Bush.comps, Bush.boxes, Bush.scan, Bush.done, Bush.scanAt = {}, {}, nil, false, -100
    Bush.hidden, Bush.since, Bush.actor, Bush.failed = false, nil, nil, false
    SetShared("HN2_PlayerHidden", false)
end

-- ===================== POLICIAIS A PÉ (KEITH E LESLIE) =====================
local function PlayerClasses(pawn)
    local list = {}
    pcall(function()
        local c = pawn:GetClass()
        for i = 1, 6 do
            if not Valid(c) then break end
            local n = c:GetFName():ToString()
            if n == "BaseCharacter" or n == "Character" or n == "Pawn" or n == "Actor" then break end
            if i == 1 or n:lower():find("player", 1, true) then table.insert(list, c) end
            c = c:GetSuperStruct()
        end
    end)
    return list
end

local function SetAttack(u, pawn)
    if u.attackSet then return end
    local ctrl, bs
    pcall(function() ctrl = u.bot.Controller end)
    pcall(function() bs = ctrl.m_pBehaviorSettings end)
    if not Valid(bs) then pcall(function() bs = ctrl:GetBotBehaviorSettings() end) end
    if not Valid(bs) then return end
    u.attackSet = true
    for _, c in ipairs(PlayerClasses(pawn)) do pcall(function() bs:SetTargetAttackType(c, 1) end) end
end

local function KeepAwake(bot)
    pcall(function() bot.DeactivationDistance = 100000000.0 end)
    pcall(function() bot.CheckDistancePeriod = 100000.0 end)
    pcall(function() bot.bDeactivatedByChapter = false end)
    local off = false
    pcall(function() off = bot.bDeactivated == true end)
    if off then pcall(function() bot:ActivateBot() end) end
    pcall(function() if bot.bHidden then bot:SetActorHiddenInGame(false) end end)
end

local function Ctrl(bot)
    local c
    pcall(function() c = bot.Controller end)
    if Valid(c) then return c end
    pcall(function() bot:SpawnDefaultController() end)
    pcall(function() c = bot.Controller end)
    if Valid(c) then return c end
    return nil
end

local function Pause(u)
    if u.paused then return end
    u.paused = true
    pcall(function() u.bot:PauseLogic(REASON) end)
end
local function Resume(u)
    if not u.paused then return end
    u.paused = false
    pcall(function() u.bot:ResumeLogic(REASON) end)
end

-- Captura feita pelo mod (quando a IA do jogo não te pega sozinha): tela escura e você fica alguns
-- metros para trás, como nas casas
function Police.ModCatch(pawn, u, world)
    if Units.catching then return end
    local bl, pl = Loc(u.bot), Loc(pawn)
    if not (bl and pl) then return end
    if u.puppet then bl = V(bl.X, bl.Y, bl.Z + 90) end
    Units.catching = { t0 = os.clock(), u = u, bl = bl }
    local ctrl = u.runCtrl or Ctrl(u.bot)
    if ctrl then pcall(function() ctrl:StopMovement() end) end
    pcall(function() pawn.CharacterMovement:StopMovementImmediately() end)
    pcall(function() pawn:DisableInput(cachedPC) end)
    pcall(function() u.bot:K2_SetActorRotation({ Pitch = 0.0, Yaw = math.deg(math.atan(pl.Y - bl.Y, pl.X - bl.X)) + (u.yawOff or 0.0), Roll = 0.0 }, false) end)
    pcall(function()
        local d = Sub(V(bl.X, bl.Y, bl.Z + 60), V(pl.X, pl.Y, pl.Z + 60))
        cachedPC:SetControlRotation({ Pitch = math.deg(math.atan(d.Z, math.sqrt(d.X * d.X + d.Y * d.Y))), Yaw = math.deg(math.atan(d.Y, d.X)), Roll = 0.0 })
    end)
    Fade(0.0, 1.0, 0.7, true)
end

function Police.ModCatchUpdate(pawn, now)
    local c = Units.catching
    if not c then return false end
    if now - c.t0 < 1.2 then return true end
    Units.catching = nil
    -- você fica alguns metros longe dele
    local pl = Loc(pawn)
    if pl and c.bl then
        local away = Sub(pl, c.bl)
        away.Z = 0
        local l = Len(away)
        if l < 1 then away = V(1, 0, 0) l = 1 end
        local dest = ProjectToNav(pawn, Add(pl, Mul(away, 800 / l)), V(400, 400, 600))
        if dest then pcall(function() pawn:K2_TeleportTo(V(dest.X, dest.Y, dest.Z + 95), ROT0) end) end
    end
    pcall(function() pawn:EnableInput(cachedPC) end)
    Fade(1.0, 0.0, 1.0, false)
    c.u.cooldown = now + 12
    Police.Caught(c.u.bot, c.u.name)
    return true
end

-- Sua velocidade de corrida (do componente de velocidade do jogo)
local function PlayerRun(pawn)
    local run
    pcall(function() run = pawn.CharacterSpeedComponent.Run end)
    if type(run) ~= "number" or run < 100 then
        pcall(function() run = pawn.CharacterMovement.MaxWalkSpeed end)
    end
    if type(run) ~= "number" or run < 100 then run = 500.0 end
    return run
end

-- O jogo calcula a velocidade do personagem pelo componente de velocidade dele (corrida, caminhada,
-- fator). O mod muda a corrida do policial para um pouco menos que a sua.
local function CopSpeed(u, pawn)
    local want = math.min(Config.ChaseSpeed, PlayerRun(pawn) * Config.ChaseFactor)
    pcall(function()
        local sc = u.bot.CharacterSpeedComponent
        if sc and sc:IsValid() then
            if not u.orig then u.orig = { run = sc.Run, max = sc.MaxSpeed, factor = sc.Factor } end
            if math.abs((sc.Run or 0) - want) > 1 then sc.Run = want end
            if (sc.MaxSpeed or 0) > want + 1 then sc.MaxSpeed = want end
            if sc.Factor ~= 1.0 then sc.Factor = 1.0 end
        end
    end)
    pcall(function()
        local cm = u.bot.CharacterMovement
        if cm.MaxWalkSpeed > want + 5 then cm.MaxWalkSpeed = want end
    end)
    if not u.speedLogged then
        u.speedLogged = true
        Log(string.format("%s corre a %.0f cm/s (voce: %.0f)", u.name or "Policial", want, PlayerRun(pawn)))
    end
end

-- Persegue: de longe o mod guia (pelo caminho do jogo); perto e te vendo, a IA do jogo assume e te
-- pega do jeito dela. Se ela não pegar, o mod pega.
local function Chase(u, pawn, world, now)
    local bot = u.bot
    KeepAwake(bot)
    local ctrl = Ctrl(bot)
    local bl, pl = Loc(bot), Loc(pawn)
    if not (ctrl and bl and pl) then return nil end
    local d = Len(Sub(bl, pl))
    -- a IA do jogo fica pausada: a captura nativa de um policial criado pelo mod fecha o jogo
    Pause(u)
    pcall(function() bot.bUseControllerRotationYaw = false end)
    pcall(function() bot.CharacterMovement.bOrientRotationToMovement = true end)
    CopSpeed(u, pawn)
    if u.cooldown and now < u.cooldown then
        pcall(function() ctrl:StopMovement() end)
        return d
    end
    local target = pl
    if Bush.hidden then target = u.lastSeen or pl else u.lastSeen = pl end
    if d < (u.best or 1e9) - 50 then u.best, u.bestAt = d, now end
    if now - (u.repathAt or 0) > 0.7 then
        u.repathAt = now
        -- corrida do próprio jogo (animação certa), na velocidade do mod
        pcall(function() bot:SetCharacterSpeedType(2) end)
        local res, ok, r = 0, nil, nil
        if Bush.hidden then
            ok, r = pcall(function() return ctrl:MoveToLocation(target, 120.0, true, true, true, false, nil, true) end)
        else
            ok, r = pcall(function() return ctrl:MoveToActor(pawn, 60.0, true, true, false, nil, true) end)
        end
        if ok and type(r) == "number" then res = r end
        -- sem caminho, ou sem chegar mais perto: anda direto até você
        u.direct = (res == 0) or (now - (u.bestAt or now) > 2.5)
    end
    if u.direct and not Bush.hidden then
        local dx, dy = pl.X - bl.X, pl.Y - bl.Y
        local l = math.sqrt(dx * dx + dy * dy)
        if l > 1 then pcall(function() bot:AddMovementInput(V(dx / l, dy / l, 0.0), 1.0, true) end) end
    end
    -- colado em você: o mod pega
    if not Bush.hidden and d < 175 and math.abs(bl.Z - pl.Z) < 160 then Police.ModCatch(pawn, u, world) end
    return d
end

local function Release(u)
    if not (u and Valid(u.bot)) then return end
    local ctrl = Ctrl(u.bot)
    if ctrl then pcall(function() ctrl:StopMovement() end) end
    Resume(u)
    -- devolve a velocidade original dele
    if u.orig then
        pcall(function()
            local sc = u.bot.CharacterSpeedComponent
            sc.Run, sc.MaxSpeed, sc.Factor = u.orig.run, u.orig.max, u.orig.factor
        end)
    end
    if u.speed then pcall(function() u.bot.CharacterMovement.MaxWalkSpeed = u.speed end) end
end

-- ===================== 1 ESTRELA: KEITH NIELSEN =====================
Units.nielsen = nil   -- { bot, paused, name, ours }
Units.findAt = -100

local function FindNielsen()
    for _, cn in ipairs({ "CH_Policeman_Nielsen_v2_C", "CH_Policeman_Nielsen_C" }) do
        for _, b in ipairs(FindAllOf(cn) or {}) do
            if b and b:IsValid() then
                local nm = ""
                pcall(function() nm = b:GetFName():ToString() end)
                if not nm:find("^Default__") then return b end
            end
        end
    end
    return nil
end

-- Traz o policial para perto de você (atrás, fora da sua visão)
function Units.BringNear(u, pawn, a, b)
    local spot = SpotBehind(pawn, a, b)
    if not spot then return false end
    pcall(function() u.bot:K2_TeleportTo(V(spot.X, spot.Y, spot.Z + 100), ROT0) end)
    u.best, u.bestAt = nil, os.clock()
    return true
end

function Units.NielsenUpdate(pawn, world, now)
    local u = Units.nielsen
    if not (u and Valid(u.bot)) then
        if now - Units.findAt < 4 then return end
        Units.findAt = now
        local bot = FindNielsen()
        local ours = false
        if not bot then
            local cls = Find(P.Nielsen)
            local spot = SpotBehind(pawn, 2500, 4000)
            if cls and spot then
                pcall(function() bot = world:SpawnActor(cls, V(spot.X, spot.Y, spot.Z + 100), ROT0) end)
                ours = Valid(bot)
            end
        end
        if not Valid(bot) then LogOnce("semkeith", "Nao achei o policial Keith Nielsen (tento de novo)") return end
        u = { bot = bot, name = "Keith (policia)", ours = ours, paused = false }
        pcall(function() u.speed = bot.CharacterMovement.MaxWalkSpeed end)
        Units.nielsen = u
        SetShared("HN2_PoliceA", Addr(bot))
        -- ele sai da casa dele e começa perto de você
        local bl, pl = Loc(bot), Loc(pawn)
        if bl and pl and Len(Sub(bl, pl)) > 2500 then Units.BringNear(u, pawn, 2500, 3500) end
        Log("1 estrela: o policial Keith esta atras de voce")
    end
    local d = Chase(u, pawn, world, now)
    -- longe e fora da sua visão: aparece mais perto (atrás de você)
    if d and d > Config.NielsenNear and not Bush.hidden then
        u.farSince = u.farSince or now
        if now - u.farSince > 5 and not OnScreen(pawn, Loc(u.bot), Loc(pawn)) and Units.BringNear(u, pawn, 2500, 3500) then
            u.farSince = nil
            LogOnce("keithperto", "Keith estava longe: apareceu atras de voce")
        end
    else
        u.farSince = nil
    end
end

function Units.NielsenStop()
    local u = Units.nielsen
    if u then
        Release(u)
        if u.ours and Valid(u.bot) then pcall(function() u.bot:K2_DestroyActor() end) end
    end
    Units.nielsen = nil
    SetShared("HN2_PoliceA", 0)
end

-- ===================== 2 ESTRELAS: LESLIE NA VIATURA =====================
-- estados: dirigindo -> parando -> descendo -> a pé -> voltando -> subindo -> dirigindo
local Car = { actor = nil, leslie = nil, state = nil, t0 = 0, path = nil, pi = 1, yaw = 0, native = false,
              seat = nil, spawnAt = -100, kin = false, lastMove = 0, lastLoc = nil, half = 90.0, leaving = false }

function Units.IsLeslie(bot) return Car.leslie and Valid(Car.leslie.bot) and Addr(bot) == Addr(Car.leslie.bot) end

local function AnimLen(a, def)
    local l
    pcall(function() l = a:GetPlayLength() end)
    if type(l) ~= "number" or l <= 0 then pcall(function() l = a.SequenceLength end) end
    if type(l) ~= "number" or l <= 0 then l = def end
    return l
end

-- Posição e eixos do carro (frente, direita, cima; com a inclinação da rampa)
local function CarFrame()
    local cl = Loc(Car.actor)
    if not cl then return nil end
    local pitch, yaw = 0.0, Car.yaw or 0.0
    pcall(function() local q = Car.actor:K2_GetActorRotation() pitch, yaw = q.Pitch, q.Yaw end)
    local pr, yr = math.rad(pitch), math.rad(yaw)
    return {
        o = cl, pitch = pitch, yaw = yaw,
        f = V(math.cos(pr) * math.cos(yr), math.cos(pr) * math.sin(yr), math.sin(pr)),
        r = V(-math.sin(yr), math.cos(yr), 0.0),
        u = V(-math.sin(pr) * math.cos(yr), -math.sin(pr) * math.sin(yr), math.cos(pr)),
    }
end
-- ponto no espaço do carro (X frente, Y direita, Z cima) -> mundo, e o contrário
local function FromCar(fr, off) return Add(fr.o, Add(Mul(fr.f, off.X), Add(Mul(fr.r, off.Y), Mul(fr.u, off.Z)))) end
local function ToCar(fr, w)
    local d = Sub(w, fr.o)
    return V(d.X * fr.f.X + d.Y * fr.f.Y + d.Z * fr.f.Z, d.X * fr.r.X + d.Y * fr.r.Y + d.Z * fr.r.Z,
        d.X * fr.u.X + d.Y * fr.u.Y + d.Z * fr.u.Z)
end

-- Onde está um osso (ou soquete) de uma malha
local function BoneLoc(comp, bone)
    local l
    pcall(function()
        if comp and comp:IsValid() then
            local q = comp:GetSocketLocation(FName(bone))
            l = V(q.X, q.Y, q.Z)
        end
    end)
    return l
end

-- Banco do motorista: o osso "seat_pad" do carro do jogo
local function SeatPad(fr)
    local m
    pcall(function() m = Car.actor.Mesh end)
    local q = BoneLoc(m, "seat_pad")
    if not q then return nil end
    local d = Len(Sub(q, fr.o))
    if d < 20 or d > 400 then return nil end   -- sem o osso, o jogo devolve o próprio carro
    return q
end

-- Porta esquerda da viatura (animação do próprio carro): abre ou fecha
local function CarDoor(open)
    local anim = Asset(P.AnimDoor)
    if not (anim and Valid(Car.actor)) then return end
    pcall(function()
        local m = Car.actor.Mesh
        m:PlayAnimation(anim, false)
        if not open then
            m:SetPosition(AnimLen(anim, 1.0), false)
            m:SetPlayRate(-1.0)
            m:Play(false)
        end
    end)
end

-- ===== A LESLIE: BONECA ANIMADA =====
-- Os personagens de policial criados pelo mod ficam sob o controle do jogo no Beta (invisíveis e presos
-- na origem do mapa). A Leslie é uma "boneca" do Unreal (malha animada, sem a IA do jogo) com o corpo e a
-- cabeça dela (e as texturas dela), as animações dela no carro e as de andar/correr dos policiais.
local function Dist2(a, b)
    local dx, dy = a.X - b.X, a.Y - b.Y
    return math.sqrt(dx * dx + dy * dy)
end

local function MeshName(c)
    local n = "SEM MALHA"
    pcall(function()
        local m = c.SkeletalMesh
        if m and m:IsValid() then n = m:GetFName():ToString() end
    end)
    return n
end

-- Uma parte da boneca: ator de malha animada do Unreal, sem colisão
local function PuppetPart(world, mesh, loc)
    local cls = Lib("/Script/Engine.SkeletalMeshActor")
    if not (cls and mesh) then return nil end
    local a
    pcall(function() a = world:SpawnActor(cls, loc, ROT0) end)
    if not Valid(a) then return nil end
    local c
    pcall(function() c = a.SkeletalMeshComponent end)
    if not Valid(c) then
        pcall(function() a:K2_DestroyActor() end)
        return nil
    end
    pcall(function() c:SetMobility(2) end)
    pcall(function() c:SetSkeletalMesh(mesh, true) end)
    pcall(function() a:SetActorEnableCollision(false) end)
    pcall(function() c:SetCollisionEnabled(0) end)
    pcall(function() c.VisibilityBasedAnimTickOption = 0 end)   -- anima mesmo fora da tela
    pcall(function() a:SetActorHiddenInGame(false) end)
    pcall(function() c:SetVisibility(true, true) end)
    return a, c
end

function Units.LesliePuppet(world, loc)
    local body, head = Asset(P.LeslieBody), Asset(P.LeslieHead)
    local a, c = PuppetPart(world, body, loc)
    if not a then return nil end
    local u = { bot = a, mesh = c, name = "Leslie (policia)", puppet = true, yawOff = -90.0,
                pos = V(loc.X, loc.Y, loc.Z), yaw = 0.0 }
    local ha, hc = PuppetPart(world, head, loc)
    if ha then
        pcall(function() ha:K2_AttachToComponent(c, FName("None"), 2, 2, 2, false) end)
        pcall(function() hc:SetMasterPoseComponent(c, true) end)   -- a cabeça segue o corpo
        u.headActor, u.head = ha, hc
    end
    Log(string.format("Leslie: boneca com o corpo %s e a cabeca %s", MeshName(c), hc and MeshName(hc) or "SEM CABECA"))
    return u
end

-- Boneca sempre visível
local function PuppetShow(u)
    if not u then return end
    for _, c in ipairs({ u.mesh or false, u.head or false }) do
        if c and Valid(c) then
            pcall(function() if c.bHiddenInGame then c:SetHiddenInGame(false, false) end end)
            pcall(function() if not c:IsVisible() then c:SetVisibility(true, false) end end)
        end
    end
    for _, a in ipairs({ u.bot or false, u.headActor or false }) do
        if a and Valid(a) then pcall(function() if a.bHidden then a:SetActorHiddenInGame(false) end end) end
    end
end

-- Animação da boneca (só troca quando muda; "force" recomeça a mesma)
local function PuppetAnim(u, path, loop, rate, force)
    rate = rate or 1.0
    if u.animPath == path and not force then
        if math.abs((u.animRate or 1.0) - rate) > 0.05 then
            u.animRate = rate
            pcall(function() u.mesh:SetPlayRate(rate) end)
        end
        return
    end
    local a = Asset(path)
    if not a then return end
    u.animPath, u.animRate = path, rate
    pcall(function() u.mesh:PlayAnimation(a, loop) end)
    pcall(function() u.mesh:SetPlayRate(rate) end)
end

-- Boneca num lugar (pés no ponto), virada para "yaw" (a malha olha para +Y: o mod gira -90)
local function PuppetPlace(u, pos, yaw)
    u.pos, u.yaw = pos, yaw
    pcall(function()
        u.bot:K2_SetActorLocationAndRotation(pos, { Pitch = 0.0, Yaw = yaw + (u.yawOff or 0.0), Roll = 0.0 }, false, {}, true)
    end)
end

-- Diagnóstico da boneca no log
local function PuppetReport(u, pawn)
    if not u then return end
    local info = {}
    for _, part in ipairs({ { "corpo", u.mesh }, { "cabeca", u.head } }) do
        local c = part[2]
        if c and Valid(c) then
            local vis = "?"
            pcall(function() vis = tostring(c:IsVisible()) end)
            table.insert(info, string.format("%s=%s(vis=%s)", part[1], MeshName(c), vis))
        else
            table.insert(info, part[1] .. "=NENHUMA")
        end
    end
    local al, pl = Loc(u.bot), Loc(pawn)
    if al and pl then table.insert(info, string.format("altura %+.0f cm, a %.0f m de voce", al.Z - pl.Z, Len(Sub(al, pl)) / 100)) end
    local cl = Valid(Car.actor) and Loc(Car.actor) or nil
    if al and cl then table.insert(info, string.format("a %.0f cm do carro", Len(Sub(al, cl)))) end
    if u.animPath then table.insert(info, "animacao " .. (u.animPath:match("([^%.]+)$") or "?")) end
    Log("Leslie (" .. (Car.state or "?") .. "): " .. table.concat(info, " "))
end

-- Chão embaixo de um ponto (raio do jogo; sem achar, nada)
local function GroundUnder(pawn, q)
    local g = Trace(pawn, V(q.X, q.Y, q.Z + 120), V(q.X, q.Y, q.Z - 250), { Car.actor, pawn })
    if g and (not g.normal or g.normal.Z > 0.6) then return V(q.X, q.Y, g.loc.Z) end
    return nil
end

-- Anda a boneca até "goal" só pelo caminho do jogo, com os pés no chão (sem caminho: fica parada,
-- nunca voa); devolve quanto falta (cm). Só é usado se o corredor de IA não puder ser criado.
local function PuppetMove(u, pawn, world, goal, speed, dt, now)
    if not u.path or now - (u.pathAt or -100) > 0.6 or (u.pi or 1) > #u.path then
        u.pathAt = now
        local a = ProjectToNav(pawn, u.pos, V(150, 150, 300)) or u.pos
        local b = ProjectToNav(pawn, goal, V(300, 300, 300))
        u.path = b and NavPath(world, a, b) or { a }
        u.pi = 2
    end
    local pos = V(u.pos.X, u.pos.Y, u.pos.Z)
    local move = speed * dt
    local dirx, diry = 0.0, 0.0
    while move > 0 and u.pi <= #u.path do
        local t = u.path[u.pi]
        local dx, dy = t.X - pos.X, t.Y - pos.Y
        local d = math.sqrt(dx * dx + dy * dy)
        if d < 1 then
            u.pi = u.pi + 1
        else
            dirx, diry = dx / d, dy / d
            if d <= move then
                pos = V(t.X, t.Y, t.Z)
                move = move - d
                u.pi = u.pi + 1
            else
                pos = V(pos.X + dirx * move, pos.Y + diry * move, pos.Z + (t.Z - pos.Z) * move / d)
                move = 0
            end
        end
    end
    if now - (u.groundAt or 0) > 0.1 then
        u.groundAt = now
        local g = GroundUnder(pawn, pos)
        u.groundZ = g and g.Z or nil
    end
    if u.groundZ and math.abs(u.groundZ - pos.Z) < 150 then pos.Z = u.groundZ end
    local yaw = u.yaw or 0.0
    if dirx ~= 0 or diry ~= 0 then
        local want = math.deg(math.atan(diry, dirx))
        local diff = (want - yaw + 540) % 360 - 180
        local turn = 540.0 * dt
        if math.abs(diff) <= turn then yaw = want else yaw = yaw + (diff > 0 and turn or -turn) end
    end
    PuppetPlace(u, pos, yaw)
    return Dist2(goal, pos)
end

-- Corredor de IA: personagem do Unreal invisível (gravidade, colisão e o caminho do jogo, com o mesmo
-- comando de perseguir do Keith). A boneca da Leslie acompanha ele: ela não voa nem sobe em telhado.
local function RunnerSpawn(world, feet, yaw)
    local cls = Lib("/Script/Engine.Character")
    if not (cls and world and feet) then return nil end
    local r
    pcall(function() r = world:SpawnActor(cls, V(feet.X, feet.Y, feet.Z + 100), { Pitch = 0.0, Yaw = yaw or 0.0, Roll = 0.0 }) end)
    if not Valid(r) then return nil end
    pcall(function() r:SetActorHiddenInGame(true) end)
    pcall(function() r:SpawnDefaultController() end)
    pcall(function() r.bUseControllerRotationYaw = false end)
    pcall(function() r.CharacterMovement.bOrientRotationToMovement = true end)
    pcall(function() r.CharacterMovement.MaxWalkSpeed = Config.LeslieWalk end)
    return r
end

local function RunnerCtrl(u)
    local r = u.runner
    if not Valid(r) then return nil end
    if Valid(u.runCtrl) then return u.runCtrl end
    local c
    pcall(function() c = r.Controller end)
    if not Valid(c) then
        pcall(function() r:SpawnDefaultController() end)
        pcall(function() c = r.Controller end)
    end
    u.runCtrl = Valid(c) and c or nil
    return u.runCtrl
end

local function RunnerStop(u)
    if not u then return end
    if Valid(u.runCtrl) then pcall(function() u.runCtrl:K2_DestroyActor() end) end
    if Valid(u.runner) then pcall(function() u.runner:K2_DestroyActor() end) end
    u.runner, u.runCtrl = nil, nil
end

-- A boneca vai junto com o corredor (pés no chão, virada para onde ele anda) e anda/corre/para
local function RunnerFollow(u, walking)
    local r = u.runner
    local l = Loc(r)
    if not l then return 0 end
    local hh = 88.0
    pcall(function() hh = r.CapsuleComponent:GetScaledCapsuleHalfHeight() end)
    local yaw = u.yaw or 0.0
    pcall(function() yaw = r:K2_GetActorRotation().Yaw end)
    PuppetPlace(u, V(l.X, l.Y, l.Z - hh), yaw)
    local v = 0.0
    pcall(function() local q = r:GetVelocity() v = math.sqrt(q.X * q.X + q.Y * q.Y) end)
    if v > 40 then
        if walking then
            PuppetAnim(u, P.AnimWalk, true, math.max(0.6, math.min(1.5, v / Config.WalkAnimSpeed)))
        else
            PuppetAnim(u, P.AnimRun, true, math.max(0.7, math.min(1.3, v / Config.RunAnimSpeed)))
        end
    else
        PuppetAnim(u, P.AnimStand, true)
    end
    return v
end

-- A pé: persegue você como o Keith (85% da sua corrida, pelo caminho do jogo) e te pega quando encosta
local function PuppetChase(u, pawn, world, now, dt)
    local pl = Loc(pawn)
    if not pl then return nil end
    local target = pl
    if Bush.hidden then target = u.lastSeen or pl else u.lastSeen = pl end
    local speed = math.min(Config.ChaseSpeed, PlayerRun(pawn) * Config.ChaseFactor)
    if not u.speedLogged then
        u.speedLogged = true
        Log(string.format("Leslie corre a %.0f cm/s (voce: %.0f)", speed, PlayerRun(pawn)))
    end
    local resting = u.cooldown and now < u.cooldown
    local d3 = Len(Sub(V(u.pos.X, u.pos.Y, u.pos.Z + 90), pl))
    if Valid(u.runner) then
        local r, ctrl = u.runner, RunnerCtrl(u)
        pcall(function() r.CharacterMovement.MaxWalkSpeed = resting and 0.0 or speed end)
        if resting then
            if ctrl then pcall(function() ctrl:StopMovement() end) end
        else
            if d3 < (u.best or 1e9) - 50 then u.best, u.bestAt = d3, now end
            if ctrl and now - (u.repathAt or 0) > 0.6 then
                u.repathAt = now
                local res, ok, rr = 0, nil, nil
                if Bush.hidden then
                    ok, rr = pcall(function() return ctrl:MoveToLocation(target, 100.0, true, true, true, false, nil, true) end)
                else
                    ok, rr = pcall(function() return ctrl:MoveToActor(pawn, 50.0, true, true, false, nil, true) end)
                end
                if ok and type(rr) == "number" then res = rr end
                -- sem caminho, ou sem chegar mais perto: anda direto até você (no chão, como o Keith)
                u.direct = (res == 0) or (now - (u.bestAt or now) > 2.5)
            end
            if u.direct and not Bush.hidden then
                local rl = Loc(r)
                if rl then
                    local dx, dy = pl.X - rl.X, pl.Y - rl.Y
                    local l = math.sqrt(dx * dx + dy * dy)
                    if l > 1 then pcall(function() r:AddMovementInput(V(dx / l, dy / l, 0.0), 1.0, true) end) end
                end
            end
        end
        RunnerFollow(u, false)
    else
        if resting then
            PuppetAnim(u, P.AnimStand, true)
        else
            local left = PuppetMove(u, pawn, world, V(target.X, target.Y, target.Z - 90), speed, dt, now)
            if left > 60 then
                PuppetAnim(u, P.AnimRun, true, math.max(0.7, math.min(1.3, speed / Config.RunAnimSpeed)))
            else
                PuppetAnim(u, P.AnimStand, true)
            end
        end
    end
    if not resting and not Bush.hidden and Dist2(u.pos, pl) < 150 and math.abs(u.pos.Z + 90 - pl.Z) < 160 then
        Police.ModCatch(pawn, u, world)
    end
    return Len(Sub(V(u.pos.X, u.pos.Y, u.pos.Z + 90), pl))
end

-- A raiz da animação livre: as animações do carro levam o corpo de verdade (para fora / para dentro)
local function PuppetRootFree(u)
    pcall(function()
        local ai = u.mesh:GetAnimInstance()
        if ai and ai:IsValid() and ai.RootMotionMode ~= 0 then ai.RootMotionMode = 0 end
    end)
end

local function BoneYaw(comp, bone)
    local y
    pcall(function() if comp and comp:IsValid() then y = comp:GetSocketRotation(FName(bone)).Yaw end end)
    return y
end
local function Smooth(x)
    x = math.max(0.0, math.min(1.0, x))
    return x * x * (3 - 2 * x)
end
local function Lerp(a, b, k) return V(a.X + (b.X - a.X) * k, a.Y + (b.Y - a.Y) * k, a.Z + (b.Z - a.Z) * k) end

-- Sirene de verdade da viatura do jogo (car_cop_siren): toca poucas vezes, alguns segundos cada
local function SirenOn(now, gap)
    local car = Car.actor
    if not (Valid(car) and AKS()) or Car.sirenUntil then return end
    if (Car.sirenCount or 0) >= Config.SirenTimes or now - (Car.sirenLast or -1000) < (gap or 0) then return end
    local id
    pcall(function() id = AKS():PostEventByName("Play_car_cop_siren_loop", car, true) end)
    Car.sirenCount = (Car.sirenCount or 0) + 1
    Car.sirenLast, Car.sirenUntil, Car.sirenId = now, now + Config.SirenSeconds, id
    LogOnce("sirene", "Sirene da viatura tocando (id " .. tostring(id) .. ")")
end
local function SirenOff(quiet)
    if not Car.sirenUntil then return end
    Car.sirenUntil = nil
    local car = Car.actor
    if type(Car.sirenId) == "number" and Car.sirenId ~= 0 then
        pcall(function() AKS():ExecuteActionOnPlayingID(0, Car.sirenId, 400, 4) end)
    elseif Valid(car) then
        pcall(function() AKS():StopActor(car) end)
    end
    -- a sirene desligando
    if not quiet and Valid(car) then pcall(function() AKS():PostEventByName("Play_car_cop_siren_stop", car, true) end) end
end

-- Mantém a Leslie no banco do motorista, a cada quadro, junto com o carro. Na animação de dirigir, a
-- posição é acertada para a bacia dela ficar em cima do banco (osso seat_pad do carro).
local SEAT_GUESS = V(-49.0, -50.0, 0.0)
local function LeslieHold(now, calibrate)
    local u = Car.leslie
    if not (u and Valid(u.bot)) then return end
    local fr = CarFrame()
    if not fr then return end
    Car.seatOff = Car.seatOff or Car.seatGuess or SEAT_GUESS
    if calibrate and (Car.calN or 0) < 4 and now >= (Car.calAt or 0) then
        Car.calAt = now + 0.15
        local seat = SeatPad(fr)
        local pel = BoneLoc(u.mesh, "pelvis")
        local cur = Loc(u.bot)
        if seat and pel and cur and Len(Sub(pel, cur)) < 250 then
            local want = Add(cur, Sub(V(seat.X, seat.Y, seat.Z + Config.SeatLift), pel))
            Car.seatOff = ToCar(fr, want)
            Car.calN = (Car.calN or 0) + 1
            if Car.calN >= 4 then
                Car.seatGuess = Car.seatOff   -- a próxima viatura já começa certa
                local sl = ToCar(fr, seat)
                LogOnce("bancook", string.format("Leslie no banco: bacia em cima do banco (banco a %.0f, %.0f, %.0f cm do carro; pes dela a %.0f, %.0f, %.0f)",
                    sl.X, sl.Y, sl.Z, Car.seatOff.X, Car.seatOff.Y, Car.seatOff.Z))
            end
        else
            Car.calN = (Car.calN or 0) + 1
            if Car.calN >= 4 then
                LogOnce("bancoerro", string.format("Leslie no banco: nao achei o banco (%s) ou a bacia dela (%s); posicao aproximada",
                    tostring(seat ~= nil), tostring(pel ~= nil)))
            end
        end
    end
    PuppetPlace(u, FromCar(fr, Car.seatOff), fr.yaw)
end

-- Põe a Leslie sentada ao volante, com a animação dela de dirigir
local function SeatLeslie(now)
    local u = Car.leslie
    now = now or os.clock()
    PuppetAnim(u, P.AnimIdle, true, 1.0, true)
    PuppetRootFree(u)
    Car.calN, Car.calAt = 0, now + 0.3
    LeslieHold(now, false)
end

-- Lugar ao lado da porta do motorista (onde o banco do jogo põe o personagem para entrar)
local function DoorSpot(fr)
    local o = Car.seatOff or Car.seatGuess or SEAT_GUESS
    return FromCar(fr, V(o.X - 80.0, o.Y - 200.0, o.Z))
end

-- Tira a Leslie do carro: ela fica onde a animação de descer (ou o mod) a deixou, em pé, e o
-- corredor de IA aparece ali
local function UnseatLeslie(pawn, world)
    local u = Car.leslie
    local fr = CarFrame()
    local spot, face, how = u.pos, u.yaw or 0.0, "?"
    if Car.outManual then
        how = "o mod levou ate a porta"
        Car.rootVisible = false
    elseif fr then
        local rb = BoneLoc(u.mesh, "root")
        if rb and (Car.outMoved or 0) >= 30 then
            spot = rb
            local y1, y0 = BoneYaw(u.mesh, "root"), Car.outYaw0
            if y1 and y0 then face = (u.yaw or fr.yaw) + ((y1 - y0 + 540) % 360 - 180) end
            how = "a animacao levou para fora"
            Car.rootVisible = true
        else
            spot = DoorSpot(fr)
            face = fr.yaw - 90.0
            how = "porta"
        end
    end
    spot = ProjectToNav(pawn, spot, V(300, 300, 400)) or spot
    spot = GroundUnder(pawn, spot) or spot
    PuppetAnim(u, P.AnimStand, true)
    PuppetPlace(u, spot, face)
    u.path, u.lastSeen, u.best, u.bestAt, u.direct = nil, nil, nil, os.clock(), false
    RunnerStop(u)
    u.runner = RunnerSpawn(world, spot, face)
    Log(string.format("A Leslie desceu (%s, a raiz andou %.0f cm) e esta atras de voce a pe%s", how, Car.outMoved or 0,
        u.runner and "" or " (sem o corredor de IA: so pelo caminho do jogo)"))
    Car.outRoot0, Car.outYaw0, Car.outMoved, Car.outManual = nil, nil, nil, nil
end

-- Malha do corpo e da cabeça sempre visíveis (personagens do jogo)
local function ShowBody(a)
    for _, k in ipairs({ "Mesh", "HeadMesh" }) do
        pcall(function()
            local c = a[k]
            if c and c:IsValid() then
                pcall(function() if c.bHiddenInGame then c:SetHiddenInGame(false, true) end end)
                pcall(function() if not c:IsVisible() then c:SetVisibility(true, true) end end)
            end
        end)
    end
end

-- O jogo esconde a viatura e a Leslie (são da história, não do mapa livre): o mod mostra de novo
local function ForceVisible(a)
    if not Valid(a) then return end
    pcall(function() if a.bHidden then a:SetActorHiddenInGame(false) end end)
    ShowBody(a)
    pcall(function()
        local comps = a:K2_GetComponentsByClass(StaticFindObject("/Script/Engine.MeshComponent"))
        for i = 1, comps:GetArrayNum() do
            local c = comps[i]
            if c and c:IsValid() then
                pcall(function() if c.bHiddenInGame then c:SetHiddenInGame(false, false) end end)
                pcall(function() if not c:IsVisible() then c:SetVisibility(true, false) end end)
            end
        end
    end)
end

-- Diagnóstico: escondido? malha carregada e visível? onde está em relação a você e ao carro?
local function VisReport(a, name, pawn)
    if not Valid(a) then return end
    local info = {}
    pcall(function() table.insert(info, "escondido=" .. tostring(a.bHidden)) end)
    for _, k in ipairs({ "Mesh", "HeadMesh" }) do
        pcall(function()
            local c = a[k]
            if c and c:IsValid() then
                local vis, hig, msh = "?", "?", "?"
                pcall(function() vis = tostring(c:IsVisible()) end)
                pcall(function() hig = tostring(c.bHiddenInGame) end)
                pcall(function()
                    local m = c.SkeletalMesh
                    if m and m:IsValid() then msh = m:GetFName():ToString() else msh = "SEM MALHA" end
                end)
                table.insert(info, string.format("%s(%s vis=%s esc=%s)", k, msh, vis, hig))
            end
        end)
    end
    pcall(function() table.insert(info, "desativado=" .. tostring(a.bDeactivated)) end)
    local al, pl = Loc(a), Loc(pawn)
    if al and pl then table.insert(info, string.format("altura %+.0f cm, a %.0f m de voce", al.Z - pl.Z, Len(Sub(al, pl)) / 100)) end
    local cl = Valid(Car.actor) and Loc(Car.actor) or nil
    if al and cl and Len(Sub(al, cl)) > 1 then table.insert(info, string.format("a %.0f cm do carro", Len(Sub(al, cl)))) end
    Log(name .. ": " .. table.concat(info, " "))
end

-- Lugar no chão em volta de você (de preferência fora da sua visão)
local function SpotAround(pawn, minD, maxD)
    local spot = SpotBehind(pawn, minD, maxD)
    if spot then return spot end
    local pl = Loc(pawn)
    if not pl then return nil end
    for _ = 1, 16 do
        local a = math.random() * math.pi * 2
        local d = minD + math.random() * (maxD - minD)
        local p2 = ProjectToNav(pawn, V(pl.X + math.cos(a) * d, pl.Y + math.sin(a) * d, pl.Z), V(500, 500, 900))
        if p2 and math.abs(p2.Z - pl.Z) < 700 then
            local g = Trace(pawn, V(p2.X, p2.Y, p2.Z + 200), V(p2.X, p2.Y, p2.Z - 400))
            if g then return g.loc end
        end
    end
    return nil
end

-- ===================== VIATURA NA ROTA GRAVADA =====================
-- A rota vira uma rede de ruas: os pontos de cada trecho em sequência, cruzamentos onde trechos passam
-- perto um do outro e pontas soltas ligadas em linha reta à rua da frente (se não tiver nada no meio).
-- A viatura só anda por ela, na altura do chão gravado (nunca em fio, poste, telhado ou árvore).
local Net = { nodes = {}, adj = {}, comp = {}, ver = -1 }

local function D2(a, b)
    local dx, dy = a.X - b.X, a.Y - b.Y
    return math.sqrt(dx * dx + dy * dy)
end

local function NetAdd(q, seg, i)
    table.insert(Net.nodes, { X = q.X, Y = q.Y, Z = q.Z, seg = seg, i = i })
    Net.adj[#Net.nodes] = {}
    return #Net.nodes
end

local function NetLink(a, b)
    if a == b then return end
    local w = Len(Sub(Net.nodes[a], Net.nodes[b]))
    Net.adj[a][b] = w
    Net.adj[b][a] = w
end

-- Chão embaixo de um ponto de uma ligação em linha reta (sem chão confiável: a altura em linha reta)
local function GroundZ(pawn, x, y, zi)
    local g = Trace(pawn, V(x, y, zi + 150), V(x, y, zi - 300), { pawn })
    if g and (not g.normal or g.normal.Z > 0.7) and math.abs(g.loc.Z - zi) < 120 then return g.loc.Z end
    return zi
end

function Net.Build(pawn)
    Net.nodes, Net.adj, Net.comp = {}, {}, {}
    local ends = {}
    for si, sg in ipairs(Route.segs) do
        local first
        for i, q in ipairs(sg) do
            local id = NetAdd(q, si, i)
            if i == 1 then first = id else NetLink(id - 1, id) end
        end
        local last = #Net.nodes
        if first and last > first then
            table.insert(ends, { id = first, from = first + 1 })
            table.insert(ends, { id = last, from = last - 1 })
        end
    end
    local n = #Net.nodes
    if n < 2 then return false end
    -- cruzamentos (grade de 5 m para achar pontos perto)
    local CELL = 500
    local grid = {}
    for i, q in ipairs(Net.nodes) do
        local k = math.floor(q.X / CELL) .. ":" .. math.floor(q.Y / CELL)
        grid[k] = grid[k] or {}
        table.insert(grid[k], i)
    end
    local joins = 0
    for i, q in ipairs(Net.nodes) do
        local cx, cy = math.floor(q.X / CELL), math.floor(q.Y / CELL)
        for gx = cx - 1, cx + 1 do
            for gy = cy - 1, cy + 1 do
                for _, j in ipairs(grid[gx .. ":" .. gy] or {}) do
                    local m = Net.nodes[j]
                    if j > i and (m.seg ~= q.seg or math.abs(m.i - q.i) > 6) and not Net.adj[i][j]
                        and D2(q, m) < Config.RouteJoin and math.abs(m.Z - q.Z) < 150 then
                        NetLink(i, j)
                        joins = joins + 1
                    end
                end
            end
        end
    end
    -- pontas soltas: liga em linha reta à rua que fica na frente (até 60 m, sem nada no meio)
    local bridges = 0
    for _, e in ipairs(ends) do
        local q, f = Net.nodes[e.id], Net.nodes[e.from]
        local dx, dy = q.X - f.X, q.Y - f.Y
        local dl = math.sqrt(dx * dx + dy * dy)
        local loose = true
        for j in pairs(Net.adj[e.id]) do if j ~= e.from then loose = false break end end
        if dl > 1 and loose then
            dx, dy = dx / dl, dy / dl
            local cands = {}
            for j = 1, n do
                local m = Net.nodes[j]
                if not (m.seg == q.seg and math.abs(m.i - q.i) <= 10) then
                    local d = D2(q, m)
                    if d > 100 and d < Config.RouteGap then
                        local cos = ((m.X - q.X) * dx + (m.Y - q.Y) * dy) / d
                        if cos > 0.9 and math.abs(m.Z - q.Z) < 150 + d * 0.12 then
                            table.insert(cands, { j = j, d = d, score = d * (1 + 5 * (1 - cos)) })
                        end
                    end
                end
            end
            table.sort(cands, function(a, b) return a.score < b.score end)
            for c = 1, math.min(#cands, 4) do
                local m = Net.nodes[cands[c].j]
                local blocked = Trace(pawn, V(q.X, q.Y, q.Z + 120), V(m.X, m.Y, m.Z + 120), { pawn })
                if not blocked then
                    local steps = math.max(1, math.floor(cands[c].d / 350))
                    local prevId = e.id
                    for st = 1, steps - 1 do
                        local t = st / steps
                        local x, y = q.X + (m.X - q.X) * t, q.Y + (m.Y - q.Y) * t
                        local id = NetAdd(V(x, y, GroundZ(pawn, x, y, q.Z + (m.Z - q.Z) * t)), 0, 0)
                        NetLink(prevId, id)
                        prevId = id
                    end
                    NetLink(prevId, cands[c].j)
                    bridges = bridges + 1
                    Log(string.format("Rota: ponta do trecho %d ligada em linha reta a rua da frente (%.0f m)", q.seg, cands[c].d / 100))
                    break
                end
            end
        end
    end
    -- partes ligadas entre si
    local parts = 0
    for i = 1, #Net.nodes do
        if not Net.comp[i] then
            parts = parts + 1
            Net.comp[i] = parts
            local stack = { i }
            while #stack > 0 do
                local a = table.remove(stack)
                for b in pairs(Net.adj[a]) do
                    if not Net.comp[b] then Net.comp[b] = parts table.insert(stack, b) end
                end
            end
        end
    end
    Log(string.format("Rota da viatura pronta: %d pontos, %d cruzamento(s), %d ligacao(oes) em linha reta, %d parte(s) separada(s)",
        #Net.nodes, joins, bridges, parts))
    return true
end

-- Ponto da rota mais perto (de preferência no mesmo nível)
function Net.Nearest(q, comp)
    local best, bs
    for i, m in ipairs(Net.nodes) do
        if not comp or Net.comp[i] == comp then
            local sc = D2(q, m) + math.abs(m.Z - q.Z) * 2
            if not bs or sc < bs then best, bs = i, sc end
        end
    end
    return best
end

-- Fila de prioridade (menor primeiro)
local function HeapPush(h, item, pri)
    h.n = h.n + 1
    local i = h.n
    h.k[i], h.p[i] = item, pri
    while i > 1 do
        local pa = math.floor(i / 2)
        if h.p[pa] <= h.p[i] then break end
        h.k[i], h.k[pa] = h.k[pa], h.k[i]
        h.p[i], h.p[pa] = h.p[pa], h.p[i]
        i = pa
    end
end
local function HeapPop(h)
    if h.n == 0 then return nil end
    local top = h.k[1]
    h.k[1], h.p[1] = h.k[h.n], h.p[h.n]
    h.k[h.n], h.p[h.n] = nil, nil
    h.n = h.n - 1
    local i = 1
    while true do
        local l, r, m = i * 2, i * 2 + 1, i
        if l <= h.n and h.p[l] < h.p[m] then m = l end
        if r <= h.n and h.p[r] < h.p[m] then m = r end
        if m == i then break end
        h.k[i], h.k[m] = h.k[m], h.k[i]
        h.p[i], h.p[m] = h.p[m], h.p[i]
        i = m
    end
    return top
end

-- Caminho mais curto pelas ruas da rota (A*): lista de pontos e o comprimento
function Net.Path(a, g)
    local nodes, adj = Net.nodes, Net.adj
    local G = nodes[g]
    if not (nodes[a] and G) then return nil end
    local dist, prev, done = { [a] = 0 }, {}, {}
    local heap = { k = {}, p = {}, n = 0 }
    HeapPush(heap, a, D2(nodes[a], G))
    while heap.n > 0 do
        local i = HeapPop(heap)
        if i == g then break end
        if not done[i] then
            done[i] = true
            local di = dist[i]
            for j, w in pairs(adj[i]) do
                local nd = di + w
                if not dist[j] or nd < dist[j] then
                    dist[j], prev[j] = nd, i
                    HeapPush(heap, j, nd + D2(nodes[j], G))
                end
            end
        end
    end
    if not dist[g] then return nil end
    local path, i = {}, g
    while i do
        table.insert(path, 1, i)
        i = prev[i]
    end
    return path, dist[g]
end

-- Novo caminho até o ponto "goal": seguindo em frente ou dando meia-volta (o que for mais curto)
function Net.Plan(rt, goal)
    if not goal then return false end
    local ahead = rt.path[rt.k]
    local opts = {}
    if ahead then table.insert(opts, { id = ahead, extra = 0 }) end
    if rt.prev and rt.prev ~= ahead then table.insert(opts, { id = rt.prev, extra = ahead and Config.RouteTurnCost or 0 }) end
    local best, bestCost
    for _, o in ipairs(opts) do
        local path, len = Net.Path(o.id, goal)
        if path then
            local c = len + D2(rt.pos, Net.nodes[o.id]) + o.extra
            if not bestCost or c < bestCost then best, bestCost = path, c end
        end
    end
    if not best then return false end
    rt.path, rt.k, rt.goal = best, 1, goal
    return true
end

-- Ronda: um ponto da rota longe da viatura
function Net.Wander(comp, from)
    local list = {}
    for i in ipairs(Net.nodes) do if Net.comp[i] == comp then table.insert(list, i) end end
    if #list == 0 then return nil end
    for _ = 1, 20 do
        local i = list[math.random(#list)]
        if D2(Net.nodes[i], from) > 3000 then return i end
    end
    return list[math.random(#list)]
end

-- Onde a viatura aparece: um ponto da rota entre 25 e 50 m de você, fora da sua visão. Longe da rota: o
-- ponto dela mais perto de você (fora da sua visão).
function Net.SpawnNode(pawn, pl)
    local near = Net.Nearest(pl)
    if not near then return nil end
    local comp = Net.comp[near]
    local ring, rest, far, farD = {}, {}, nil, -1
    for i, q in ipairs(Net.nodes) do
        if Net.comp[i] == comp then
            local d = Len(Sub(q, pl))
            if d >= Config.CarMin and d <= Config.CarMax then table.insert(ring, i)
            elseif d > Config.CarMin then table.insert(rest, { i = i, d = d }) end
            if d > farD then far, farD = i, d end
        end
    end
    local function hidden(i)
        local q = Net.nodes[i]
        return not OnScreen(pawn, V(q.X, q.Y, q.Z + 120), pl)
    end
    for _ = 1, math.min(#ring, 20) do
        local i = ring[math.random(#ring)]
        if hidden(i) then return i end
    end
    table.sort(rest, function(a, b) return a.d < b.d end)
    for c = 1, math.min(#rest, 20) do
        if hidden(rest[c].i) then return rest[c].i end
    end
    if #ring > 0 then return ring[math.random(#ring)] end
    if #rest > 0 then return rest[1].i end
    return far
end

-- Ponto "dist" cm à frente da viatura no caminho (e quanto caminho tem até ele)
local function RouteLook(rt, dist)
    local q, left = rt.pos, dist
    for i = rt.k, #rt.path do
        local m = Net.nodes[rt.path[i]]
        local d = D2(q, m)
        if d >= left and d > 0 then
            local f = left / d
            return V(q.X + (m.X - q.X) * f, q.Y + (m.Y - q.Y) * f, q.Z + (m.Z - q.Z) * f), dist
        end
        left = left - d
        q = m
    end
    return q, dist - left
end

-- Dirige pela rota: o carro fica sempre em cima dela; vira olhando 4,5 m à frente, freia nas curvas,
-- na meia-volta e quando chega
local function RouteDrive(pawn, dt, now)
    local rt, car = Car.rt, Car.actor
    local pl = Loc(pawn)
    if not pl then return end
    if now - (rt.planAt or -100) > 1.5 then
        rt.planAt = now
        local goal
        if Bush.hidden then
            -- você sumiu num arbusto: ela faz a ronda pela rota
            if not rt.wander or (rt.goal == rt.wander and rt.k > #rt.path) then rt.wander = Net.Wander(rt.comp, rt.pos) end
            goal = rt.wander
        else
            rt.wander = nil
            goal = Net.Nearest(pl, rt.comp)
        end
        Net.Plan(rt, goal)
    end
    -- direção
    local look = RouteLook(rt, 450)
    local dx, dy = look.X - rt.pos.X, look.Y - rt.pos.Y
    local dh = math.sqrt(dx * dx + dy * dy)
    local diff = 0
    if dh > 30 then
        local want = math.deg(math.atan(dy, dx))
        diff = (want - rt.yaw + 540) % 360 - 180
        local turn = 75.0 * dt
        if math.abs(diff) <= turn then rt.yaw = want else rt.yaw = rt.yaw + (diff > 0 and turn or -turn) end
        local wp = math.max(-15, math.min(15, math.deg(math.atan(look.Z - rt.pos.Z, dh))))
        local pt = 30.0 * dt
        if math.abs(wp - rt.pitch) <= pt then rt.pitch = wp else rt.pitch = rt.pitch + (wp > rt.pitch and pt or -pt) end
    end
    rt.yaw = (rt.yaw + 540) % 360 - 180
    -- velocidade
    local _, rem = RouteLook(rt, 1200)
    -- chegou (menos de 25 cm): fica exatamente no ponto
    if rem < 25 and rt.k <= #rt.path then
        local id = rt.path[#rt.path]
        local m = Net.nodes[id]
        rt.pos, rt.prev, rt.k, rt.speed, rem = V(m.X, m.Y, m.Z), id, #rt.path + 1, 0.0, 0
    end
    local target = Config.CarSpeed
    local ad = math.abs(diff)
    if ad > 100 then target = target * 0.2 elseif ad > 45 then target = target * 0.4 elseif ad > 20 then target = target * 0.7 end
    if D2(rt.pos, pl) < 1500 then target = target * 0.6 end
    if rem < 1000 then target = math.min(target, math.max(80, Config.CarSpeed * rem / 1000)) end
    if rem < 25 then target = 0 end
    local acc = (target > rt.speed) and 350.0 or 900.0
    if math.abs(target - rt.speed) <= acc * dt then rt.speed = target
    else rt.speed = rt.speed + (target > rt.speed and acc or -acc) * dt end
    -- anda pelo caminho
    local move = rt.speed * dt
    while move > 0 and rt.k <= #rt.path do
        local id = rt.path[rt.k]
        local m = Net.nodes[id]
        local mx, my, mz = m.X - rt.pos.X, m.Y - rt.pos.Y, m.Z - rt.pos.Z
        local md = math.sqrt(mx * mx + my * my)
        if md <= move then
            rt.pos = V(m.X, m.Y, m.Z)
            move = move - md
            rt.prev, rt.k = id, rt.k + 1
        else
            local f = move / md
            rt.pos = V(rt.pos.X + mx * f, rt.pos.Y + my * f, rt.pos.Z + mz * f)
            move = 0
        end
    end
    Car.yaw = rt.yaw
    pcall(function()
        car:K2_SetActorLocationAndRotation(V(rt.pos.X, rt.pos.Y, rt.pos.Z + Car.half), { Pitch = rt.pitch, Yaw = rt.yaw, Roll = 0.0 }, false, {}, true)
    end)
end

function Units.CarSpawn(pawn, world, now)
    if now - Car.spawnAt < 6 then return end
    Car.spawnAt = now
    local pl = Loc(pawn)
    if not pl then return end
    -- rota gravada (Home): a rede de ruas é montada de novo quando a rota muda
    if Net.ver ~= Route.ver then
        Net.nodes, Net.adj, Net.comp = {}, {}, {}
        if #Route.segs > 0 then
            local okn, en = pcall(Net.Build, pawn)
            if not okn then
                Log("Rota: erro ao montar as ruas: " .. tostring(en))
                Net.nodes, Net.adj, Net.comp = {}, {}, {}
            end
        end
        Net.ver = Route.ver
    end
    local spot, yaw, rt
    local rnode = (#Net.nodes >= 2) and Net.SpawnNode(pawn, pl) or nil
    if rnode then
        local n0 = Net.nodes[rnode]
        spot = V(n0.X, n0.Y, n0.Z)
        rt = { pos = V(n0.X, n0.Y, n0.Z), path = { rnode }, k = 1, prev = rnode, speed = 0.0, pitch = 0.0,
               comp = Net.comp[rnode], planAt = now }
        Net.Plan(rt, Net.Nearest(pl, rt.comp))
        yaw = math.deg(math.atan(pl.Y - spot.Y, pl.X - spot.X))
        for i = rt.k, #rt.path do
            local q = Net.nodes[rt.path[i]]
            if D2(q, spot) > 100 then yaw = math.deg(math.atan(q.Y - spot.Y, q.X - spot.X)) break end
        end
        rt.yaw = yaw
    else
        spot = SpotAround(pawn, Config.CarMin, Config.CarMax)
        if not spot then LogOnce("semrua", "Sem lugar para a viatura aparecer agora (tento de novo)") return end
        yaw = math.deg(math.atan(pl.Y - spot.Y, pl.X - spot.X))
    end
    local car, used
    for _, path in ipairs({ P.Car, P.CarStatic }) do
        local cls = Find(path)
        if cls then
            pcall(function() car = world:SpawnActor(cls, V(spot.X, spot.Y, spot.Z + 120), { Pitch = 0.0, Yaw = yaw, Roll = 0.0 }) end)
            if Valid(car) then used = path:match("([^%.]+)$") break end
        end
    end
    if not Valid(car) then LogOnce("semcarro", "Nao consegui criar a viatura") return end
    -- o mod dirige: sem física de rodas (o carro do jogo precisa de ruas marcadas que o mapa não tem)
    pcall(function()
        local root = car.RootComponent
        root:SetSimulatePhysics(false)
        root:SetCollisionEnabled(1)
    end)
    pcall(function() local m = car.Mesh if m and m:IsValid() then m:SetSimulatePhysics(false) end end)
    pcall(function() car:SetActorHiddenInGame(false) end)
    -- altura do ponto do carro acima das rodas (o mod encosta as rodas no chão)
    Car.half = 0.0
    local bo, be = ActorBox(car)
    local cz = Loc(car)
    if bo and cz then
        local off = cz.Z - (bo.Z - be.Z)
        if off > 0 and off < 300 then Car.half = off end
        LogOnce("carhalf", string.format("Viatura: centro %.0f cm acima das rodas (medido %.0f)", Car.half, off))
    end
    -- na rota: rodas no chão gravado
    if rt then
        pcall(function() car:K2_SetActorLocationAndRotation(V(spot.X, spot.Y, spot.Z + Car.half), { Pitch = 0.0, Yaw = yaw, Roll = 0.0 }, false, {}, true) end)
    end
    -- a Leslie: boneca animada com o corpo e a cabeça dela (o personagem do jogo fica preso pelo jogo)
    local lu = Units.LesliePuppet(world, V(spot.X, spot.Y, spot.Z + 50))
    if not lu then
        pcall(function() car:K2_DestroyActor() end)
        LogOnce("semleslie", "Nao consegui criar a policial Leslie")
        return
    end
    local lb = lu.bot
    Car.actor, Car.yaw, Car.rt = car, yaw, rt
    Car.leslie = lu
    SeatLeslie(now)
    ForceVisible(car)
    PuppetShow(lu)
    Car.visAt, Car.reports = now, { now + 2, now + 8 }
    Car.state, Car.t0, Car.path, Car.leaving, Car.logAt = "drive", now, nil, false, now
    Car.sirenCount, Car.sirenLast, Car.sirenUntil, Car.sirenId = 0, -1000, nil, nil
    SirenOn(now, 0)
    SetShared("HN2_PoliceB", Addr(lb))
    Log(string.format("2 estrelas: a policial Leslie esta vindo na viatura (%s, a %.0f m de voce, %s)", used or "?",
        Len(Sub(spot, pl)) / 100, rt and "pela rota gravada" or "sem rota gravada"))
end

-- Dirige até perto de você: caminho do jogo quando tem; sem caminho, vai direto (acompanhando o chão)
local function DriveStep(pawn, world, dt, now)
    local car = Car.actor
    local cl, pl = Loc(car), Loc(pawn)
    if not (cl and pl) then return end
    if not Car.path or Car.pi > #Car.path or now - (Car.pathAt or -100) > 4.0 then
        Car.pathAt = now
        local goal = ProjectToNav(pawn, V(pl.X + math.random(-600, 600), pl.Y + math.random(-600, 600), pl.Z), V(500, 500, 600)) or pl
        local start = ProjectToNav(pawn, cl, V(400, 400, 600)) or cl
        Car.path = NavPath(world, start, goal)
        if not Car.path then
            Car.path = { start, goal }
            LogOnce("cardireto", "Viatura sem caminho pela rua: indo direto ate voce")
        end
        Car.pi = 2
    end
    local tgt = Car.path[Car.pi]
    local to = Sub(tgt, cl)
    to.Z = 0
    local dist = Len(to)
    if dist < 300 then Car.pi = Car.pi + 1 return end
    local want = math.deg(math.atan(to.Y, to.X))
    local diff = (want - Car.yaw + 540) % 360 - 180
    local turn = 80.0 * dt
    if math.abs(diff) <= turn then Car.yaw = want else Car.yaw = Car.yaw + (diff > 0 and turn or -turn) end
    local dpl = Len(Sub(V(pl.X, pl.Y, 0), V(cl.X, cl.Y, 0)))
    local speed = Config.CarSpeed * (math.abs(diff) > 45 and 0.45 or 1.0) * (dpl < 1500 and 0.6 or 1.0)
    local f = V(math.cos(math.rad(Car.yaw)), math.sin(math.rad(Car.yaw)), 0)
    local nx, ny = cl.X + f.X * speed * dt, cl.Y + f.Y * speed * dt
    -- altura do chão: pela navegação do jogo (só existe no chão; nunca em fio, poste, árvore ou telhado).
    -- Sem ela, um raio que começa logo acima das rodas.
    local base = cl.Z - Car.half
    local gz
    local nav = ProjectToNav(pawn, V(nx, ny, base), V(150, 150, 250))
    if nav and math.abs(nav.Z - base) < 250 then gz = nav.Z end
    if not gz then
        local g = Trace(pawn, V(nx, ny, base + 90), V(nx, ny, base - 400), { car, Car.leslie and Car.leslie.bot })
        if g and (not g.normal or g.normal.Z > 0.7) then gz = g.loc.Z end
    end
    gz = gz or base
    -- não sobe nem desce de repente (rampa, meio-fio)
    local step = 300.0 * dt
    if gz > base + step then gz = base + step elseif gz < base - 2 * step then gz = base - 2 * step end
    local nz = gz + Car.half
    pcall(function() car:K2_SetActorLocationAndRotation(V(nx, ny, nz), { Pitch = 0.0, Yaw = Car.yaw, Roll = 0.0 }, false, {}, true) end)
end

function Units.CarUpdate(pawn, world, now, dt)
    if not Valid(Car.actor) or not (Car.leslie and Valid(Car.leslie.bot)) then
        Units.CarStop()
        Units.CarSpawn(pawn, world, now)
        return
    end
    local u, car = Car.leslie, Car.actor
    local cl, pl = Loc(car), Loc(pawn)
    if not (cl and pl) then return end
    local d = Len(Sub(cl, pl))
    if now - (Car.visAt or 0) > 0.5 then
        Car.visAt = now
        ForceVisible(car)
        PuppetShow(u)
    end
    if Car.reports and Car.reports[1] and now > Car.reports[1] then
        table.remove(Car.reports, 1)
        VisReport(car, "Viatura", pawn)
        PuppetReport(u, pawn)
    end
    if Car.sirenUntil and now >= Car.sirenUntil then SirenOff(false) end
    if now - (Car.logAt or 0) > 20 then
        Car.logAt = now
        local info = ""
        if Car.rt then info = string.format(" (rota: %d pontos ate voce, %.0f cm/s)", math.max(0, #Car.rt.path - Car.rt.k + 1), Car.rt.speed) end
        Log(string.format("Viatura: %s, a %.0f m de voce%s", Car.state or "?", d / 100, info))
    end
    if Car.state == "drive" then
        if Car.rt then RouteDrive(pawn, math.min(dt, 0.05), now) else DriveStep(pawn, world, math.min(dt, 0.05), now) end
        LeslieHold(now, true)
        if d < 3500 then SirenOn(now, Config.SirenGap) end
        local sees = not Bush.hidden and d < Config.SpotDistance and CanSee(pawn, V(cl.X, cl.Y, cl.Z + 120), V(pl.X, pl.Y, pl.Z + 40))
        -- na rota: parou no ponto mais perto de você e você está a até 30 m: ela desce e vai a pé
        local parked = Car.rt and Car.rt.k > #Car.rt.path and Car.rt.speed < 60 and not Bush.hidden
            and d < Config.RouteGetOut and now - Car.t0 > 6
        if (sees or parked or (d < 800 and not Bush.hidden)) and now - Car.t0 > 2 then
            Car.state, Car.t0 = "out", now
            PlaySound(P.SndDoorOpen, cl, world)
            CarDoor(true)
            local anim = Asset(P.AnimOut)
            Car.outLen = anim and AnimLen(anim, 2.5) or 0.5
            PuppetAnim(u, P.AnimOut, false, 1.0, true)
            PuppetRootFree(u)
            Car.outRoot0, Car.outYaw0, Car.outMoved, Car.outManual = nil, nil, 0, nil
            SirenOn(now, 8)
            Log("A Leslie te viu: desceu da viatura")
        elseif d > 15000 and not OnScreen(pawn, cl, pl) then
            -- muito longe: some e volta perto de você
            Units.CarStop()
        end
    elseif Car.state == "out" then
        local t = (now - Car.t0) / math.max(0.1, Car.outLen or 2.5)
        if t >= 1.0 then
            UnseatLeslie(pawn, world)
            CarDoor(false)
            Car.state, Car.t0 = "foot", now
            PlaySound(P.SndDoorShut, cl, world)
        else
            -- a animação está levando o corpo para fora? (raiz andando)
            local rb = BoneLoc(u.mesh, "root")
            if rb and not Car.outRoot0 and t > 0.03 then Car.outRoot0, Car.outYaw0 = rb, BoneYaw(u.mesh, "root") end
            if rb and Car.outRoot0 then Car.outMoved = math.max(Car.outMoved or 0, Dist2(rb, Car.outRoot0)) end
            local fr = CarFrame()
            if not Car.outManual and fr and (Car.rootVisible == false or (t > 0.5 and (Car.outMoved or 0) < 30)) then
                -- não está: o mod leva ela do banco até o lado da porta durante o resto da animação
                local door = DoorSpot(fr)
                Car.outManual = { from = V(u.pos.X, u.pos.Y, u.pos.Z), to = GroundUnder(pawn, door) or door,
                                  t0 = (Car.rootVisible == false) and 0.3 or t }
            end
            if Car.outManual and fr and t >= Car.outManual.t0 then
                local m = Car.outManual
                local k = Smooth((t - m.t0) / math.max(0.05, 0.92 - m.t0))
                PuppetPlace(u, Lerp(m.from, m.to, k), fr.yaw)
            else
                LeslieHold(now, false)
            end
        end
    elseif Car.state == "foot" then
        local far = PuppetChase(u, pawn, world, now, math.min(dt, 0.05)) or 0
        -- perdeu você (escondido), ficou para trás ou acabou de te pegar: volta para a viatura
        if (Bush.hidden and now - Car.t0 > 20) or now - Car.t0 > 75 or far > 4500 or (u.cooldown and now < u.cooldown) then
            Car.state, Car.t0 = "back", now
            u.path, u.repathAt = nil, nil
        end
    elseif Car.state == "back" then
        -- anda até a porta do motorista (com a IA, como na perseguição) e entra
        local fr = CarFrame()
        local door = fr and DoorSpot(fr) or cl
        local left
        if Valid(u.runner) then
            local ctrl = RunnerCtrl(u)
            pcall(function() u.runner.CharacterMovement.MaxWalkSpeed = Config.LeslieWalk end)
            if now - (u.repathAt or 0) > 1.0 then
                u.repathAt = now
                u.doorNav = ProjectToNav(pawn, door, V(300, 300, 400)) or door
                if ctrl then pcall(function() ctrl:MoveToLocation(u.doorNav, 30.0, false, true, true, false, nil, true) end) end
            end
            RunnerFollow(u, true)
            left = Dist2(u.pos, u.doorNav or door)
        else
            left = PuppetMove(u, pawn, world, door, Config.LeslieWalk, math.min(dt, 0.05), now)
            PuppetAnim(u, P.AnimWalk, true, Config.LeslieWalk / Config.WalkAnimSpeed)
        end
        if left < 90 or now - Car.t0 > 30 then
            RunnerStop(u)
            Car.state, Car.t0 = "in", now
            Car.inFrom = V(u.pos.X, u.pos.Y, u.pos.Z)
            local anim = Asset(P.AnimIn)
            Car.inLen = anim and AnimLen(anim, 2.5) or 0.5
            PuppetAnim(u, P.AnimIn, false, 1.0, true)
            PuppetRootFree(u)
            CarDoor(true)
            if Car.rootVisible ~= false then LeslieHold(now, false) end
            PlaySound(P.SndDoorOpen, cl, world)
        end
    elseif Car.state == "in" then
        local t = (now - Car.t0) / math.max(0.1, Car.inLen or 2.5)
        if t < 1.0 then
            local fr = CarFrame()
            if Car.rootVisible == false and Car.inFrom and fr then
                -- a animação não leva o corpo: o mod leva ela da porta até o banco
                local seat = FromCar(fr, Car.seatOff or Car.seatGuess or SEAT_GUESS)
                PuppetPlace(u, Lerp(Car.inFrom, seat, Smooth((t - 0.08) / 0.6)), fr.yaw)
            else
                LeslieHold(now, false)
            end
        else
            SeatLeslie(now)
            CarDoor(false)
            PlaySound(P.SndDoorShut, cl, world)
            Car.state, Car.t0, Car.path = "drive", now, nil
            if Car.rt then Car.rt.planAt, Car.rt.speed = -100, 0.0 end
        end
    end
end

function Units.CarStop()
    local lu = Car.leslie
    SirenOff(true)
    if lu then
        RunnerStop(lu)
        for _, a in ipairs({ lu.headActor or false, lu.bot or false }) do
            if a and Valid(a) then pcall(function() a:K2_DestroyActor() end) end
        end
    end
    if Valid(Car.actor) then
        pcall(function() AKS():StopActor(Car.actor) end)
        pcall(function() Car.actor:K2_DestroyActor() end)
    end
    Car.actor, Car.leslie, Car.state, Car.path, Car.rt = nil, nil, nil, nil, nil
    SetShared("HN2_PoliceB", 0)
end

-- Itens da bolsa confiscados: vão para a casa do Keith (em frente à casa da árvore)
local function ConfiscateSpot(pawn)
    for _, bs in ipairs(FindAllOf("BotStart") or {}) do
        if bs and bs:IsValid() then
            local nm = ""
            pcall(function() nm = bs:GetFName():ToString() end)
            if nm:find("Nielsen", 1, true) then return Loc(bs) end
        end
    end
    local u = Units.nielsen
    if u and Valid(u.bot) then
        local r
        pcall(function() r = u.bot:GetOwnedResidence() end)
        if Valid(r) then return Loc(r) end
    end
    return nil
end

function Units.Confiscate()
    local pawn = GetPawn()
    if not pawn then return end
    local dest = ConfiscateSpot(pawn)
    if not dest then Log("Confisco: nao achei a casa do Keith; seus itens ficaram com voce") return end
    local items = {}
    pcall(function()
        local inv = pawn.InventoryComponent
        local arr = inv.m_Items
        for i = 1, arr:GetArrayNum() do
            local a
            pcall(function() a = arr[i].Actor end)
            if Valid(a) then table.insert(items, a) end
        end
        local h
        pcall(function() h = inv.HoldingActor.Actor end)
        if Valid(h) then
            local dup = false
            for _, a in ipairs(items) do if Addr(a) == Addr(h) then dup = true end end
            if not dup then table.insert(items, h) end
        end
    end)
    if #items == 0 then Log("Confisco: sua bolsa estava vazia") return end
    local n = 0
    for k, a in ipairs(items) do
        local ang = (k - 1) / #items * math.pi * 2
        local r = 60 + 25 * ((k - 1) % 3)
        local spot = V(dest.X + math.cos(ang) * r, dest.Y + math.sin(ang) * r, dest.Z + 60)
        local g = Trace(pawn, V(spot.X, spot.Y, dest.Z + 150), V(spot.X, spot.Y, dest.Z - 300))
        if g then spot = V(g.loc.X, g.loc.Y, g.loc.Z + 25) end
        local ok = pcall(function() a:ForceRemoveFromInventory() end)
        if not ok then pcall(function() pawn.InventoryComponent:RemoveItemByPtr(a) end) end
        pcall(function() a:K2_DetachFromActor(1, 1, 1) end)
        pcall(function() a:SetActorHiddenInGame(false) end)
        pcall(function() a:SetActorEnableCollision(true) end)
        pcall(function() a:K2_SetActorLocation(spot, false, {}, true) end)
        pcall(function() a:SetSimulatePhysics(true) end)
        pcall(function() a:SaveState(true) end)
        n = n + 1
    end
    Log(string.format("A Leslie confiscou %d item(ns) da sua bolsa: estao na casa do Keith", n))
end

-- ===================== 3 ESTRELAS: DRONES =====================
local Drone = { list = {}, shots = {}, nextSpawn = 0, want = nil, downSeen = nil, total = 0 }

local function DroneSpawn(pawn, world, i)
    local cls, mesh = Lib("/Script/Engine.StaticMeshActor"), Asset(P.DroneMesh)
    local pl = Loc(pawn)
    if not (cls and mesh and pl) then return nil end
    local a = math.random() * math.pi * 2
    local start = V(pl.X + math.cos(a) * 3000, pl.Y + math.sin(a) * 3000, pl.Z + 1500)
    local act
    pcall(function() act = world:SpawnActor(cls, start, ROT0) end)
    if not Valid(act) then return nil end
    pcall(function()
        local c = act.StaticMeshComponent
        c:SetMobility(2)
        c:SetStaticMesh(mesh)
        c:SetCollisionProfileName(FName("BlockAllDynamic"), true)
        c:SetCollisionEnabled(1)   -- só consulta: a pedrinha acerta, ninguém fica preso nele
        c:SetCullDistance(0.0)
    end)
    pcall(function() act:SetActorScale3D(V(1.6, 1.6, 1.6)) end)
    PlayOn(act, P.SndDrone)
    local n = math.max(1, Config.DronesMax)
    return { actor = act, phase = (i - 1) * (2 * math.pi / n) + math.random() * 0.4, vel = V(0, 0, 0),
             next = os.clock() + Config.DroneFireEvery * 0.6 + (i - 1) * (Config.DroneFireEvery / n), warned = false }
end

local function ShotSpawn(world, from, to)
    local cls, mesh = Lib("/Script/Engine.StaticMeshActor"), Asset(P.Sphere)
    if not (cls and mesh) then return end
    local a
    pcall(function() a = world:SpawnActor(cls, from, ROT0) end)
    if not Valid(a) then return end
    pcall(function()
        local c = a.StaticMeshComponent
        c:SetMobility(2)
        c:SetStaticMesh(mesh)
        c:SetCollisionEnabled(0)
        local basic = Asset(P.BasicMat)
        local kml = Lib("/Script/Engine.Default__KismetMaterialLibrary")
        if basic and kml then
            local m = kml:CreateDynamicMaterialInstance(world, basic, FName("PoliciaTiro"), 0)
            m:SetVectorParameterValue(FName("Color"), { R = 1.0, G = 0.1, B = 0.05, A = 1.0 })
            c:SetMaterial(0, m)
        end
    end)
    pcall(function() a:SetActorScale3D(V(0.14, 0.14, 0.14)) end)
    local trail
    pcall(function()
        local fx = Asset(P.FxTrail)
        trail = NFL():SpawnSystemAttached(fx, a.StaticMeshComponent, FName("None"), V(0, 0, 0), ROT0, 0, true, true, 0, true)
    end)
    local dir = Sub(to, from)
    local l = Len(dir)
    if l < 1 then l = 1 end
    table.insert(Drone.shots, { actor = a, pos = from, vel = Mul(dir, 2600 / l), born = os.clock(), trail = trail })
end

local function ShotsUpdate(pawn, world, dt, now)
    if #Drone.shots == 0 then return end
    local pl = Loc(pawn)
    local keep = {}
    for _, s in ipairs(Drone.shots) do
        local alive = Valid(s.actor)
        if alive then
            local np = Add(s.pos, Mul(s.vel, math.min(dt, 0.05)))
            local hitP = pl and Len(Sub(np, V(pl.X, pl.Y, pl.Z + 20))) < 95
            local wall = not hitP and Trace(pawn, s.pos, np)
            if wall and wall.actor then
                for _, d in ipairs(Drone.list) do
                    if Addr(d.actor) == Addr(wall.actor) then wall = nil break end
                end
            end
            if hitP then
                -- tiro acertou: empurrão
                local push = V(s.vel.X, s.vel.Y, 0)
                local pl2 = Len(push)
                if pl2 < 1 then push, pl2 = V(1, 0, 0), 1 end
                pcall(function() pawn:LaunchCharacter(V(push.X / pl2 * Config.DronePush, push.Y / pl2 * Config.DronePush, 380.0), true, true) end)
                Effect(P.FxSpark, np, 0.6, world, 0.8)
                PlaySound(P.SndHit, np, world)
                LogOnce("tiro1", "Tiro de drone: empurrao!")
                alive = false
            elseif wall or now - s.born > 4 then
                Effect(P.FxSpark, wall and wall.loc or np, 0.4, world, 0.6)
                alive = false
            else
                s.pos = np
                pcall(function() s.actor:K2_SetActorLocation(np, false, {}, true) end)
            end
            if not alive then
                if Valid(s.trail) then pcall(function() s.trail:Deactivate() end) end
                pcall(function() s.actor:K2_DestroyActor() end)
            end
        end
        if alive then table.insert(keep, s) end
    end
    Drone.shots = keep
end

function Units.DronesUpdate(pawn, world, now, dt)
    local pl = Loc(pawn)
    if not pl then return end
    dt = math.min(dt, 0.05)
    -- pedrada: o EstilingueMod avisa qual drone derrubou (o jogo demora para apagar o ator da memória)
    local down = tonumber(Shared("HN2_DroneDown") or 0) or 0
    if Drone.downSeen == nil then Drone.downSeen = down end
    if down > Drone.downSeen then
        Drone.downSeen = down
        local addr = Shared("HN2_DroneDownAddr")
        for _, d in ipairs(Drone.list) do
            if addr and Addr(d.actor) == addr then d.dead = true end
        end
    end
    -- derrubados saem da lista e sempre chega outro; os que desistiram de você também voltam
    local keep = {}
    for _, d in ipairs(Drone.list) do
        if Valid(d.actor) and not d.dead then
            table.insert(keep, d)
        elseif d.left then
            Drone.nextSpawn = math.max(Drone.nextSpawn, now + 20)   -- foi embora: outro vem daqui a pouco
        else
            Drone.nextSpawn = math.max(Drone.nextSpawn, now + Config.DroneRespawn)
            Log(string.format("Drone derrubado: outro chega em %d s (%d no ar)", Config.DroneRespawn, #Drone.list - 1))
        end
    end
    Drone.list = keep
    Drone.want = math.max(Config.Drones, Config.DronesMax)
    if #Drone.list < Drone.want and now >= Drone.nextSpawn then
        local d = DroneSpawn(pawn, world, #Drone.list + 1)
        if d then
            table.insert(Drone.list, d)
            Drone.total = Drone.total + 1
            Drone.nextSpawn = now + Config.DroneSpawnGap
            Log(string.format("3 estrelas: drone da policia a caminho (%d no ar, %d no total)", #Drone.list, Drone.total))
        else
            Drone.nextSpawn = now + 5
        end
    end
    for i = 1, 6 do SetShared("HN2_Drone" .. i, Drone.list[i] and Drone.list[i].actor or nil) end
    -- velocidade máxima: um pouco menor que a sua correndo (correndo você escapa)
    local runV = 600.0
    pcall(function() local v = pawn.CharacterMovement.MaxWalkSpeed if type(v) == "number" and v > 100 then runV = v end end)
    local vmax = math.max(250.0, runV * Config.DroneMaxSpeed)
    for _, d in ipairs(Drone.list) do
        local cur = Loc(d.actor)
        if cur then
            local dist = Len(Sub(cur, pl))
            if not Bush.hidden and dist < Config.DroneLoseAt then
                d.lastSeen, d.lostSince = pl, nil
            else
                d.lostSince = d.lostSince or now
            end
            -- perdeu você por tempo demais: sobe e vai embora (outro vem depois)
            if d.lostSince and now - d.lostSince > Config.DroneLoseTime and not d.leaving then
                d.leaving = true
                LogOnce("droneperdeu", "Um drone perdeu voce e foi embora")
            end
            local goal
            if d.leaving then
                goal = V(cur.X, cur.Y, cur.Z + 3000)
            else
                local base = d.lastSeen or pl
                d.phase = d.phase + dt * 0.35
                goal = V(base.X + math.cos(d.phase) * Config.DroneKeep, base.Y + math.sin(d.phase) * Config.DroneKeep,
                         base.Z + Config.DroneHeight + math.sin(now * 1.3 + d.phase) * 40)
            end
            -- física de drone: quer ir até o alvo, mas acelera aos poucos, tem inércia e chega freando
            local to = Sub(goal, cur)
            local tl = Len(to)
            local want = tl > 1 and Mul(to, math.min(vmax, tl * 1.1) / tl) or V(0, 0, 0)
            local dv = Sub(want, d.vel)
            local dvl = Len(dv)
            local maxDv = Config.DroneAccel * dt
            if dvl > maxDv then dv = Mul(dv, maxDv / dvl) end
            d.vel = Add(d.vel, dv)
            local np = Add(cur, Mul(d.vel, dt))
            -- inclina para a frente conforme a velocidade, sempre olhando para você
            local hv = math.sqrt(d.vel.X * d.vel.X + d.vel.Y * d.vel.Y)
            local look = Sub(pl, np)
            local yaw = math.deg(math.atan(look.Y, look.X))
            local tilt = math.min(20, hv / 25)
            pcall(function() d.actor:K2_SetActorLocationAndRotation(np, { Pitch = -tilt, Yaw = yaw, Roll = math.sin(now * 2 + d.phase) * 3 }, false, {}, true) end)
            if d.leaving and np.Z - pl.Z > 2500 then
                StopOn(d.actor, P.SndDrone)
                d.left = true
                pcall(function() d.actor:K2_DestroyActor() end)
            elseif not d.leaving and not Bush.hidden then
                -- atira a cada minuto (avisa antes com faíscas), só perto e vendo você
                if now >= d.next - 1.2 and not d.warned then
                    d.warned = true
                    Effect(P.FxSpark, np, 0.5, world, 0.8)
                end
                if now >= d.next then
                    d.next, d.warned = now + Config.DroneFireEvery, false
                    local muzzle = Add(np, V(0, 0, -95))   -- abaixo do drone (o raio não pode começar dentro dele)
                    if Len(Sub(np, pl)) < Config.DroneRange and CanSee(pawn, muzzle, V(pl.X, pl.Y, pl.Z + 30)) then
                        local vel = V(0, 0, 0)
                        pcall(function() local v = pawn:GetVelocity() vel = V(v.X, v.Y, 0) end)
                        ShotSpawn(world, muzzle, Add(V(pl.X, pl.Y, pl.Z + 20), Mul(vel, 0.25)))
                        PlaySound(P.SndShot, np, world)
                    else
                        d.next = now + 5   -- sem visão ou longe: tenta de novo em 5 s
                    end
                end
            end
        end
    end
    ShotsUpdate(pawn, world, dt, now)
end

function Units.DronesStop(world)
    for _, d in ipairs(Drone.list) do
        if Valid(d.actor) then
            StopOn(d.actor, P.SndDrone)
            if world then Effect(P.FxSmoke, Loc(d.actor), 0.5, world, 1.5) end
            pcall(function() d.actor:K2_DestroyActor() end)
        end
    end
    for _, s in ipairs(Drone.shots) do pcall(function() s.actor:K2_DestroyActor() end) end
    Drone.list, Drone.shots, Drone.nextSpawn, Drone.want, Drone.total = {}, {}, 0, nil, 0
    for i = 1, 6 do SetShared("HN2_Drone" .. i, nil) end
end

-- ===================== LOOP =====================
local Loop = { worldAddr = nil, pawnAddr = nil, since = 0, onMap = false, frameAt = os.clock(), counterSeen = nil }

local function OnMainMap(world, pawn)
    for _, o in ipairs({ world, pawn }) do
        local n = ""
        pcall(function() n = o:GetFullName() end)
        if n:find("RavenBrooks", 1, true) then return true end
    end
    return false
end

local function StopAll(world)
    Units.NielsenStop()
    Units.CarStop()
    Units.DronesStop(world)
end

local function Frame()
    local pawn = GetPawn()
    if not pawn then return end
    local now = os.clock()
    local dt = now - Loop.frameAt
    Loop.frameAt = now
    local world
    pcall(function() world = pawn:GetWorld() end)
    if not Valid(world) then return end
    local wa, pa = Addr(world), Addr(pawn)
    if wa ~= Loop.worldAddr or pa ~= Loop.pawnAddr then
        Loop.worldAddr, Loop.pawnAddr, Loop.since = wa, pa, now
        Loop.onMap = OnMainMap(world, pawn)
        StopAll(nil)
        Bush.Reset(nil)
        if Valid(Hud.widget) then pcall(function() Hud.widget:RemoveFromParent() end) end
        Hud.widget, Units.catching = nil, nil
        Route.Stop()
        return
    end
    if now - Loop.since < 5.0 then return end
    EffectsUpdate()
    local paused = false
    pcall(function() paused = GSL():IsGamePaused(pawn) == true end)
    if paused then Hud.Hide() return end

    -- capturas: pelo jogo (gancho) e pelos mods das casas (contador compartilhado)
    for _, c in ipairs(Police.queue) do Police.Caught(c.bot, nil) end
    Police.queue = {}
    local cc = tonumber(Shared("HN2_CaughtCount") or 0) or 0
    if Loop.counterSeen == nil then Loop.counterSeen = cc end
    if cc > Loop.counterSeen then Police.Caught(nil, "IA da casa") end
    Loop.counterSeen = cc

    -- captura do jogo (qualquer IA): o estado do jogador vira "Caught" (1) enquanto ela te pega
    local pst = 0
    pcall(function() pst = tonumber(pawn:GetState()) or 0 end)
    if pst == 1 and not Police.inCatch then
        Police.inCatch, Police.nativeCatchAt = true, now
        Police.catcher = nil
        local pl = Loc(pawn)
        for _, u in ipairs({ Car.leslie or false, Units.nielsen or false }) do
            if u and Valid(u.bot) and pl then
                local bl = Loc(u.bot)
                if bl and Len(Sub(bl, pl)) < 450 then Police.catcher = u.bot break end
            end
        end
    elseif pst ~= 1 and Police.inCatch then
        Police.inCatch = false
        CaughtEvent(Police.catcher)
    end

    if Police.ModCatchUpdate(pawn, now) then return end

    -- gravando a rota da viatura: a polícia fica parada
    if Route.rec then
        local okr, er = pcall(Route.Tick, pawn, now)
        if not okr then LogOnce("rotaerro" .. tostring(er), "Erro na gravacao da rota: " .. tostring(er)) end
    end
    if Loop.onMap and not Route.rec then
        local okb, eb = pcall(Bush.Update, pawn, now)
        if not okb then LogOnce("arbustoerro" .. tostring(eb), "Erro nos arbustos: " .. tostring(eb)) end
        -- despistar: 6 minutos sem ser pego, ou 10 s escondido no arbusto
        if (St.stars > 0 or St.count > 0) and St.last > 0 and os.time() - St.last >= Config.ClearAfter then
            Police.Clear("6 minutos sem ser pego")
        end
        if Bush.hidden and Bush.since and now - Bush.since >= Config.HideToClear and (St.stars > 0 or St.count > 0) then
            Police.Clear("10 s escondido no arbusto")
        end
        -- unidades de cada nível
        if St.stars >= 1 then
            local ok, err = pcall(Units.NielsenUpdate, pawn, world, now)
            if not ok then LogOnce("keitherro" .. tostring(err), "Erro no Keith: " .. tostring(err)) end
        elseif Units.nielsen then Units.NielsenStop() end
        if St.stars >= 2 then
            local ok, err = pcall(Units.CarUpdate, pawn, world, now, dt)
            if not ok then LogOnce("carroerro" .. tostring(err), "Erro na viatura: " .. tostring(err)) end
        elseif Car.actor or Car.leslie then Units.CarStop() end
        if St.stars >= 3 then
            local ok, err = pcall(Units.DronesUpdate, pawn, world, now, dt)
            if not ok then LogOnce("droneerro" .. tostring(err), "Erro nos drones: " .. tostring(err)) end
        elseif #Drone.list > 0 or #Drone.shots > 0 then Units.DronesStop(world) end
    end
    local frac = 0
    if Bush.since then frac = math.min(1.0, (now - Bush.since) / Config.HideToClear) end
    Hud.Update(cachedPC, world, Loop.onMap, Bush.hidden, frac)
end

local function FrameSafe()
    local ok, err = pcall(Frame)
    if not ok then
        LogOnce("erro" .. tostring(err), "Erro: " .. tostring(err))
        if Units.catching then
            Units.catching = nil
            pcall(function() local p = GetPawn() p:EnableInput(cachedPC) end)
            Fade(1.0, 0.0, 0.5, false)
        end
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

-- ===================== TECLAS DE TESTE =====================
RegisterKeyBind(Key.F11, { ModifierKey.CONTROL }, function()
    ExecuteInGameThread(function()
        St.stars = math.min(3, St.stars + 1)
        St.count, St.last = 0, os.time()
        Hud.flashUntil = os.clock() + 2.5
        WriteState()
        Log("Teste: nivel de policia " .. St.stars)
    end)
end)
RegisterKeyBind(Key.F11, { ModifierKey.SHIFT }, function()
    ExecuteInGameThread(function()
        St.stars, St.count = 0, 0
        WriteState()
        Log("Teste: policia zerada")
    end)
end)

-- ===================== ROTA DA VIATURA: TECLAS =====================
local function RouteToggle()
    if Route.rec then Route.Stop() return end
    local pawn = GetPawn()
    if not (pawn and Loop.onMap) then Log("Rota: grave no mapa principal (Raven Brooks)") return end
    Route.rec = { t0 = os.time(), saved = 0, seg = nil }
    StopAll(nil)
    Log("Rota: GRAVANDO. Ande ou corra pelo meio das ruas por onde a viatura deve passar; Home de novo termina. (a policia fica parada enquanto grava)")
end
local function RouteUndo()
    if Route.rec then
        Route.rec.seg = nil
        Log("Rota: trecho atual descartado (continua gravando)")
        return
    end
    if #Route.segs == 0 then Log("Rota: nada gravado") return end
    table.remove(Route.segs)
    Route.ver = Route.ver + 1
    Route.Save()
    Log("Rota: ultimo trecho apagado (" .. #Route.segs .. " trecho(s) na rota)")
end
local function OnHome()
    ExecuteInGameThread(function()
        local ok, e = pcall(RouteToggle)
        if not ok then Log("Rota: erro " .. tostring(e)) end
    end)
end
local function OnDel()
    ExecuteInGameThread(function()
        local ok, e = pcall(RouteUndo)
        if not ok then Log("Rota: erro " .. tostring(e)) end
    end)
end
-- Home grava, Delete apaga (Home é do console do jogo). Com Shift (correndo) ou Ctrl (agachado) também.
RegisterKeyBind(Key.HOME, OnHome)
RegisterKeyBind(Key.DEL, OnDel)
for _, m in ipairs({ ModifierKey.SHIFT, ModifierKey.CONTROL }) do
    RegisterKeyBind(Key.HOME, { m }, OnHome)
    RegisterKeyBind(Key.DEL, { m }, OnDel)
end

Route.Load()
do
    local n, L = Route.Total()
    Log(string.format("Rota da viatura: %d trecho(s), %d pontos, %.0f m. Home grava um trecho, Delete apaga o ultimo.", #Route.segs, n, L / 100))
end

math.randomseed(os.time())
SetShared("HN2_PlayerHidden", false)
Log(string.format("Carregado. Nivel de policia: %d estrela(s), %d captura(s) na sequencia. Ctrl+F11 +1 estrela, Shift+F11 zera.",
    St.stars, St.count))
