--[[
    GuestHunterMod - Hello Neighbor 2 (UE4SS)
    Traz o Guest (o da floresta) para o mapa principal e faz ele caçar você o tempo todo (a IA do mod,
    a mesma da versão antiga; a IA da floresta dele fica desligada):
    - ele sempre sabe onde você está e vem atrás de você (com caminho quando dá, direto quando não dá);
    - corre com a corrida do próprio jogo e virado para onde anda;
    - se ficar preso ou muito longe, reaparece atrás de você, só quando você NÃO está olhando;
    - quando chega em você, te pega: animação de captura dele, tela escura e você volta para onde
      entrou no mapa. Depois ele volta a caçar;
    - a música de perigo e o batimento do coração tocam quando ele chega perto e param quando ele se
      afasta ou vai embora;
    - escondido num arbusto (PoliciaMod), ele perde você de vista;
    - pedrada de estilingue (EstilingueMod): ele some na fumaça e fica 1 minuto fora.
    Com o DayNightMod: ele só aparece de noite ou quando chove, e vai embora quando amanhece.
    F3 liga/desliga o Guest (também com Shift/Ctrl/Alt).
--]]

-- ===================== CONFIGURAÇÃO =====================
-- Coletor de lixo do Lua em modo "geracional": sem pausas grandes com muitos objetos temporários
pcall(collectgarbage, "generational")

local Config = {
    Enabled         = true,     -- começa ligado
    OnlyMainMap     = true,     -- só no mapa principal (não cria outro na floresta)
    MainMapWord     = "RavenBrooks",
    SpawnDelay      = 20,       -- s depois de entrar no mapa até ele aparecer
    SpawnMin        = 3000.0,   -- aparece entre 30 e 45 m de você, atrás de você
    SpawnMax        = 4500.0,
    ChaseSpeed      = 480.0,    -- velocidade dele (correndo você ainda consegue fugir)
    TeleportDist    = 6000.0,   -- mais longe que 60 m por alguns segundos: reaparece perto
    TeleportAfter   = 4.0,
    StuckTime       = 12.0,     -- s sem chegar mais perto: reaparece em outro lugar
    CatchDist       = 190.0,    -- distância da captura
    CatchCooldown   = 15.0,     -- s de folga depois de te pegar (ele recomeça de longe)
    CatchMontage    = "/Game/HNMain/Characters/NPC/Guest/Animations/CapturePlayer/AM_Guest_CapturePlayer.AM_Guest_CapturePlayer",
    RepathEvery     = 0.7,      -- s entre pedidos de caminho
    OnlyNightOrRain = true,     -- com o DayNightMod: só aparece de noite ou na chuva
    ArriveDelay     = 15,       -- s depois de anoitecer / começar a chover até ele aparecer
    AwayAfterHit    = 60,       -- s fora depois de uma pedrada de estilingue
    TensionDist     = 2500.0,   -- mais perto que isso: batimento do coração
    MusicDist       = 1200.0,   -- mais perto que isso: música de ataque
    -- classes do Guest (tenta na ordem)
    GuestClasses = {
        "/Game/HNMain/Characters/NPC/Guest/Forest/CH_GuestNew_Forest.CH_GuestNew_Forest_C",
        "/Game/HNMain/Characters/NPC/Guest/CH_Guest.CH_Guest_C",
    },
    ControllerClasses = {
        "/Game/HNMain/Characters/NPC/Guest/Forest/BP_GuestController_Forest.BP_GuestController_Forest_C",
        "/Game/HNMain/Characters/NPC/Bot/BP_BotController.BP_BotController_C",
    },
}
-- sons do Guest (os mesmos que a IA da floresta toca em você)
local W = "/Game/Marketplace/Wwise/Event/"
local SND = {
    music   = { play = W .. "Act2/Prototype/Play_Act2_Environment_Forest_GuestMusic_Attack.Play_Act2_Environment_Forest_GuestMusic_Attack",
                stop = W .. "Act2/Prototype/Stop_Act2_Environment_Forest_GuestMusic_Attack.Stop_Act2_Environment_Forest_GuestMusic_Attack" },
    tension = { play = W .. "Act2/Effects/Play_Guest_near_tension.Play_Guest_near_tension",
                stop = W .. "Act2/Effects/Stop_Guest_near_tension.Stop_Guest_near_tension" },
    breath  = { play = W .. "Characters/Guest/Routine/Play_Guest_breathing.Play_Guest_breathing",
                stop = W .. "Characters/Guest/Routine/Stop_Guest_breathing.Stop_Guest_breathing" },
}
-- ========================================================

local TAG = "[GuestHunterMod] "
local function Log(msg) print(TAG .. msg .. "\n") end
local function V(x, y, z) return { X = x, Y = y, Z = z } end
local REASON = "GuestHunterMod"

local logged = {}
local function LogOnce(key, msg)
    if logged[key] then return end
    logged[key] = true
    Log(msg)
end

local function Dist(a, b)
    local dx, dy, dz = a.X - b.X, a.Y - b.Y, a.Z - b.Z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function Loc(a)
    local l = a:K2_GetActorLocation()
    return V(l.X, l.Y, l.Z)
end

local function Valid(o)
    local ok, v = pcall(function() return o ~= nil and o:IsValid() end)
    return ok and v == true
end

local function Addr(o)
    local ok, a = pcall(function() return o:GetAddress() end)
    return ok and a or nil
end

local assetMiss = {}
local function Asset(path)
    local o = StaticFindObject(path)
    if Valid(o) then return o end
    if assetMiss[path] and os.clock() - assetMiss[path] < 30 then return nil end
    pcall(function() LoadAsset(path) end)
    o = StaticFindObject(path)
    if Valid(o) then assetMiss[path] = nil return o end
    assetMiss[path] = os.clock()
    return nil
end

local function Lib(path)
    local o = StaticFindObject(path)
    if Valid(o) then return o end
    return nil
end
local function AKS() return Lib("/Script/AkAudio.Default__AkGameplayStatics") end
local function BFL() return Lib("/Script/HelloNeighbor2.Default__BFLWwiseSound") end

local function Shared(name)
    local ok, v = pcall(function() return ModRef:GetSharedVariable(name) end)
    if ok then return v end
    return nil
end

-- ===================== JOGADOR =====================
local cachedPC, lastPCSearch = nil, 0
local function GetPawn()
    if not (cachedPC and cachedPC:IsValid()) then
        local now = os.clock()
        if now - lastPCSearch < 1.0 then return nil end
        lastPCSearch = now
        cachedPC = nil
        for _, pc in ipairs(FindAllOf("PlayerController") or {}) do
            if pc:IsValid() and pc:IsLocalPlayerController() then cachedPC = pc break end
        end
        if not cachedPC then return nil end
    end
    local pawn = cachedPC.Pawn
    if pawn and pawn:IsValid() then return pawn end
    return nil
end

local function OnMainMap(pawn)
    if not Config.OnlyMainMap then return true end
    local ok, n = pcall(function() return pawn:GetFullName() end)
    return ok and n and n:find(Config.MainMapWord, 1, true) ~= nil
end

-- ===================== CHÃO / NAVEGAÇÃO =====================
local navSys, KSL, traceMode = nil, nil, nil

local function ProjectToNav(pawn, p, ext)
    if not (navSys and navSys:IsValid()) then
        navSys = StaticFindObject("/Script/NavigationSystem.Default__NavigationSystemV1")
    end
    if not (navSys and navSys:IsValid()) then return nil end
    local out = {}
    local ok, res = pcall(function() return navSys:K2_ProjectPointToNavigation(pawn, p, out, nil, nil, ext) end)
    if ok and res and out.X then return V(out.X, out.Y, out.Z) end
    return nil
end

local function Trace(pawn, from, to)
    if traceMode == false then return nil end
    if not (KSL and KSL:IsValid()) then KSL = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary") end
    if not (KSL and KSL:IsValid()) then return nil end
    local clr = { R = 0.0, G = 0.0, B = 0.0, A = 0.0 }
    local function run(mode)
        local hit = {}
        local ignore = {}
        if mode == 2 then ignore = pawn.Children end
        local res = KSL:LineTraceSingle(pawn, from, to, 0, false, ignore, 0, hit, true, clr, clr, 0.0)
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
    local p
    pcall(function() local q = hit.ImpactPoint; p = V(q.X, q.Y, q.Z) end)
    if not p then pcall(function() local q = hit.Location; p = V(q.X, q.Y, q.Z) end) end
    return p
end

-- Lugar onde o Guest pode ficar em pé, entre minD e maxD de você (atrás de você se behind)
local function FindSpotNearPlayer(pawn, minD, maxD, behind, halfHeight)
    local pl = Loc(pawn)
    local yaw = 0
    pcall(function() yaw = cachedPC:GetControlRotation().Yaw end)
    for _ = 1, 24 do
        local spread = behind and 75 or 180
        local a = math.rad(yaw + 180 + (math.random() * 2 - 1) * spread)
        local d = minD + math.random() * (maxD - minD)
        local x, y = pl.X + math.cos(a) * d, pl.Y + math.sin(a) * d
        local p = ProjectToNav(pawn, V(x, y, pl.Z), V(300, 300, 800))
        if p and math.abs(p.Z - (pl.Z - 90)) < 500 then
            local floor = Trace(pawn, V(p.X, p.Y, p.Z + 150), V(p.X, p.Y, p.Z - 300))
            if floor then return V(p.X, p.Y, floor.Z + halfHeight + 5) end
        end
        local g = Trace(pawn, V(x, y, pl.Z + 1500), V(x, y, pl.Z - 1500))
        if g and math.abs(g.Z - (pl.Z - 90)) < 400 then
            local under = Trace(pawn, V(x, y, g.Z - 60), V(x, y, g.Z - 2000))
            if not (under and under.Z < g.Z - 100) then
                return V(g.X, g.Y, g.Z + halfHeight + 5)
            end
        end
    end
    return nil
end

-- Ele está na sua tela (na sua frente e sem parede no meio)?
local function OnScreen(pawn, gl, pl)
    local fwd
    pcall(function()
        local r = cachedPC:GetControlRotation()
        local yaw, pitch = math.rad(r.Yaw), math.rad(r.Pitch)
        fwd = V(math.cos(pitch) * math.cos(yaw), math.cos(pitch) * math.sin(yaw), math.sin(pitch))
    end)
    if not fwd then return false end
    local dx, dy, dz = gl.X - pl.X, gl.Y - pl.Y, gl.Z - (pl.Z + 60)
    local len = math.sqrt(dx * dx + dy * dy + dz * dz)
    if len < 1 then return true end
    if (dx * fwd.X + dy * fwd.Y + dz * fwd.Z) / len < 0.45 then return false end
    local hit = Trace(pawn, V(pl.X, pl.Y, pl.Z + 60), V(gl.X, gl.Y, gl.Z))
    if hit and Dist(hit, gl) > 150 then return false end
    return true
end

-- ===================== GUEST =====================
local G = {
    bot = nil, ctrl = nil, catching = nil,
    farSince = nil, bestDist = math.huge, bestAt = 0,
    lastRepath = 0, direct = false, cooldownUntil = 0,
    spawnAfter = nil, lastPawnAddr = 0, halfHeight = 95.0,
    awayUntil = 0, lastHit = 0, stopAgainAt = nil, lastSeen = nil, factorSet = false,
}

local function Alive() return G.bot ~= nil and Valid(G.bot) end

local function LoadClass(path)
    local c = StaticFindObject(path)
    if c and c:IsValid() then return c end
    pcall(function() LoadAsset(path) end)
    c = StaticFindObject(path)
    if c and c:IsValid() then return c end
    local asset = path:gsub("_C$", "")
    pcall(function() LoadAsset(asset) end)
    c = StaticFindObject(path)
    if c and c:IsValid() then return c end
    return nil
end

local function GetController(bot)
    local c
    pcall(function() c = bot.Controller end)
    if c and c:IsValid() then return c end
    return nil
end

-- ===================== SONS (música de perigo e batimento) =====================
local Audio = { music = false, tension = false }

local function SoundOn(pawn, key)
    local ev, bfl = Asset(SND[key].play), BFL()
    if ev and bfl and Valid(pawn) then pcall(function() bfl:PlayAkEvent(pawn, ev, "", "") end) end
end

local function SoundOff(pawn, key)
    local aks, bfl = AKS(), BFL()
    local pev, sev = Asset(SND[key].play), Asset(SND[key].stop)
    if sev and bfl and Valid(pawn) then pcall(function() bfl:PlayAkEvent(pawn, sev, "", "") end) end
    if pev and aks then
        pcall(function() aks:ExecuteActionOnEvent(pev, 0, nil, 800, 4, 0) end)
        if Valid(pawn) then pcall(function() aks:ExecuteActionOnEvent(pev, 0, pawn, 800, 4, 0) end) end
    end
end

-- Para tudo que é do Guest (inclusive o que a IA da floresta dele tenha começado)
local function AllSoundsOff(pawn)
    for _, k in ipairs({ "music", "tension", "breath" }) do SoundOff(pawn, k) end
    Audio.music, Audio.tension = false, false
end

-- d = distância do Guest até você (nil = ele não está no mapa)
function Audio.Update(pawn, d)
    local wantT = d ~= nil and d < (Audio.tension and Config.TensionDist * 1.4 or Config.TensionDist)
    local wantM = d ~= nil and d < (Audio.music and Config.MusicDist * 2.0 or Config.MusicDist)
    if wantT ~= Audio.tension then
        Audio.tension = wantT
        if wantT then SoundOn(pawn, "tension") else SoundOff(pawn, "tension") end
    end
    if wantM ~= Audio.music then
        Audio.music = wantM
        if wantM then SoundOn(pawn, "music") else SoundOff(pawn, "music") end
    end
end

-- ===================== CORPO DELE =====================
-- A IA da floresta fica desligada de vez: ela não roda no mapa principal (e a captura dela fecha o jogo)
local function ForestBrainOff(bot, ctrl)
    pcall(function() bot:PauseLogic(REASON) end)
    if ctrl then
        pcall(function()
            local smc = ctrl.StateMachineComponent
            if smc and smc:IsValid() and smc:IsStateMachineActive() then smc:Stop() end
        end)
    end
end

-- Virado para onde anda (sem isso ele desliza de lado / de costas)
local function FaceWhereHeGoes(bot)
    pcall(function() bot.bUseControllerRotationYaw = false end)
    pcall(function() bot.CharacterMovement.bOrientRotationToMovement = true end)
end

-- Corrida do próprio jogo (animação certa), na velocidade do mod
local function RunSpeed(bot)
    pcall(function() bot:SetCharacterSpeedType(2) end)
    local v
    pcall(function() v = bot.CharacterMovement.MaxWalkSpeed end)
    if type(v) == "number" and v > Config.ChaseSpeed * 1.05 then
        if not G.factorSet then
            G.factorSet = true
            pcall(function() bot:SetCharacterSpeedFactor(Config.ChaseSpeed / v) end)
        end
        pcall(function() bot.CharacterMovement.MaxWalkSpeed = Config.ChaseSpeed end)
    end
end

local function SetupBot(bot, pawn)
    pcall(function() bot.DeactivationDistance = 100000000.0 end)
    pcall(function() bot.bDeactivatedByChapter = false end)
    pcall(function() bot:ActivateBot() end)
    pcall(function() G.halfHeight = bot:GetSimpleCollisionHalfHeight() end)
    -- sem controlador: cria um
    local ctrl = GetController(bot)
    if not ctrl then pcall(function() bot:SpawnDefaultController() end) ctrl = GetController(bot) end
    if not ctrl then
        local world
        pcall(function() world = bot:GetWorld() end)
        for _, path in ipairs(Config.ControllerClasses) do
            local cls = LoadClass(path)
            if cls and world then
                local ok, c = pcall(function() return world:SpawnActor(cls, Loc(bot), { Pitch = 0, Yaw = 0, Roll = 0 }) end)
                if ok and c and c:IsValid() then
                    pcall(function() c:Possess(bot) end)
                    ctrl = GetController(bot)
                    if ctrl then break end
                end
            end
        end
    end
    G.ctrl = ctrl
    G.factorSet = false
    ForestBrainOff(bot, ctrl)
    FaceWhereHeGoes(bot)
    RunSpeed(bot)
    AllSoundsOff(pawn)
    Log("Guest pronto. Controlador: " .. (ctrl and ctrl:GetFullName() or "NENHUM"))
end

-- O jogo desliga bots longe do jogador (fica invisível): não deixa
local function KeepActive()
    local bot = G.bot
    pcall(function() bot.DeactivationDistance = 100000000.0 end)
    pcall(function() bot.CheckDistancePeriod = 100000.0 end)
    pcall(function() bot.bDeactivatedByChapter = false end)
    local off = false
    pcall(function() off = bot.bDeactivated == true end)
    if off then
        pcall(function() bot:ActivateBot() end)
        pcall(function() bot.bDeactivated = false end)
        Log("O jogo tinha desativado o Guest; reativado")
    end
    ForestBrainOff(bot, G.ctrl)
    local hidden = false
    pcall(function() hidden = bot.bHidden == true end)
    if hidden then
        pcall(function() bot:SetActorHiddenInGame(false) end)
        pcall(function() bot:SetActorEnableCollision(true) end)
    end
    if not (G.ctrl and G.ctrl:IsValid()) then G.ctrl = GetController(bot) end
    if not G.ctrl then pcall(function() bot:SpawnDefaultController() end) G.ctrl = GetController(bot) end
end

-- É noite ou está chovendo? (o DayNightMod avisa; sem ele, sempre sim)
local function GuestTime()
    if not Config.OnlyNightOrRain then return true end
    local v = Shared("HN2_GuestTime")
    if v ~= nil then return v == true end
    return true
end

local function SpawnGuest(pawn)
    local spot = FindSpotNearPlayer(pawn, Config.SpawnMin, Config.SpawnMax, true, G.halfHeight)
    if not spot then LogOnce("nospot", "Sem lugar para o Guest aparecer agora, tento de novo") return false end
    local world
    pcall(function() world = pawn:GetWorld() end)
    if not world then return false end
    for _, path in ipairs(Config.GuestClasses) do
        local cls = LoadClass(path)
        if cls then
            local ok, bot = pcall(function()
                return world:SpawnActor(cls, spot, { Pitch = 0.0, Yaw = math.random() * 360.0, Roll = 0.0 })
            end)
            if ok and bot and bot:IsValid() then
                G.bot = bot
                G.catching, G.farSince, G.direct = nil, nil, false
                G.bestDist, G.bestAt = math.huge, os.clock()
                G.ctrl = nil
                SetupBot(bot, pawn)
                KeepActive()
                Log("O Guest chegou no mapa principal (" .. path:match("([^%.]+)$") .. "). Corra.")
                return true
            else
                Log("Nao consegui criar " .. path .. ": " .. tostring(bot))
            end
        else
            LogOnce("cls" .. path, "Classe nao encontrada: " .. path)
        end
    end
    return false
end

local function DespawnGuest(pawn, why)
    if Alive() then
        local bot, ctrl = G.bot, GetController(G.bot) or G.ctrl
        pcall(function() bot:K2_DestroyActor() end)
        if ctrl and ctrl:IsValid() then pcall(function() ctrl:K2_DestroyActor() end) end
        if why then Log("O Guest foi embora (" .. why .. ")") end
    end
    AllSoundsOff(pawn)
    G.bot, G.ctrl, G.catching = nil, nil, nil
    G.stopAgainAt = os.clock() + 1.5   -- de novo daqui a pouco
end

local function TeleportNearPlayer(pawn, reason, force)
    if not force and OnScreen(pawn, Loc(G.bot), Loc(pawn)) then return false end -- você está vendo ele: não some
    local spot = FindSpotNearPlayer(pawn, Config.SpawnMin * 0.7, Config.SpawnMax * 0.8, true, G.halfHeight)
    if not spot then return false end
    pcall(function() G.ctrl:StopMovement() end)
    local ok = false
    pcall(function() ok = G.bot:K2_TeleportTo(spot, { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }) == true end)
    if not ok then pcall(function() G.bot:K2_SetActorLocation(spot, false, {}, true) end) end
    G.bestDist, G.bestAt, G.farSince = math.huge, os.clock(), nil
    G.teleports = (G.teleports or 0) + 1
    Log("Guest reapareceu atras de voce (" .. reason .. ")")
    return true
end

-- Captura: animação dele, sua câmera olha para ele, tela escura, você volta para o começo
local montage = nil
local function GetMontage()
    if Valid(montage) then return montage end
    montage = Asset(Config.CatchMontage)
    return montage
end

local function Fade(from, to, secs, hold)
    pcall(function()
        cachedPC.PlayerCameraManager:StartCameraFade(from, to, secs, { R = 0.0, G = 0.0, B = 0.0, A = 1.0 }, false, hold)
    end)
end

local function StartCatch(pawn, now)
    G.catching = { t0 = now, stage = 0 }
    pcall(function() G.ctrl:StopMovement() end)
    pcall(function() G.bot.CharacterMovement:StopMovementImmediately() end)
    pcall(function() pawn.CharacterMovement:StopMovementImmediately() end)
    pcall(function() pawn:DisableInput(cachedPC) end)
    local gl, pl = Loc(G.bot), Loc(pawn)
    -- ele vira para você, você vira para ele
    pcall(function() G.bot:K2_SetActorRotation({ Pitch = 0.0, Yaw = math.deg(math.atan(pl.Y - gl.Y, pl.X - gl.X)), Roll = 0.0 }, false) end)
    pcall(function()
        local dx, dy, dz = gl.X - pl.X, gl.Y - pl.Y, (gl.Z + 60) - (pl.Z + 60)
        local yaw = math.deg(math.atan(dy, dx))
        local pitch = math.deg(math.atan(dz, math.sqrt(dx * dx + dy * dy)))
        cachedPC:SetControlRotation({ Pitch = pitch, Yaw = yaw, Roll = 0.0 })
    end)
    local m = GetMontage()
    if m then
        pcall(function() G.bot:PlayAnimMontage(m, 1.0, FName("None")) end)
    else
        LogOnce("nomontage", "Animacao de captura nao encontrada (a captura acontece sem ela)")
    end
    -- avisa os outros mods (o PoliciaMod conta as capturas para as estrelas)
    pcall(function()
        local n = tonumber(ModRef:GetSharedVariable("HN2_CaughtCount") or 0) or 0
        ModRef:SetSharedVariable("HN2_CaughtCount", n + 1)
    end)
    Log("O Guest te pegou!")
end

local function UpdateCatch(pawn, now)
    local c = G.catching
    local t = now - c.t0
    if c.stage == 0 and t > 1.3 then
        c.stage = 1
        Fade(0.0, 1.0, 0.6, true)
    elseif c.stage == 1 and t > 2.2 then
        c.stage = 2
        -- você volta para onde entrou no mapa
        if G.home then
            pcall(function() pawn:K2_TeleportTo(G.home, G.homeRot or { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }) end)
        end
        pcall(function() pawn:EnableInput(cachedPC) end)
        pcall(function() G.bot:StopAnimMontage(nil) end)
    elseif c.stage == 2 and t > 2.5 then
        c.stage = 3
        if Alive() then TeleportNearPlayer(pawn, "depois da captura", true) end
        Fade(1.0, 0.0, 1.0, false)
        G.catching = nil
        G.teleports = 0
        G.cooldownUntil = now + Config.CatchCooldown
    end
end

-- Movimento: caminho pela navegação; sem caminho, anda direto até o alvo
local function Steer(pawn, gl, target, now, hidden)
    if now - G.lastRepath >= Config.RepathEvery then
        G.lastRepath = now
        RunSpeed(G.bot)
        FaceWhereHeGoes(G.bot)
        local res = 0
        if G.ctrl and G.ctrl:IsValid() then
            local ok, r
            if hidden then
                ok, r = pcall(function() return G.ctrl:MoveToLocation(target, 80.0, true, true, true, false, nil, true) end)
            else
                ok, r = pcall(function() return G.ctrl:MoveToActor(pawn, 60.0, true, true, false, nil, true) end)
            end
            if ok and type(r) == "number" then res = r end
        end
        -- 0 = falhou; também vai direto se não está chegando mais perto
        G.direct = (res == 0) or (not hidden and now - G.bestAt > 2.5)
    end
    if G.direct and not hidden then
        local dx, dy = target.X - gl.X, target.Y - gl.Y
        local len = math.sqrt(dx * dx + dy * dy)
        if len > 1 then
            pcall(function() G.bot:AddMovementInput(V(dx / len, dy / len, 0.0), 1.0, true) end)
        end
    end
end

local function Frame()
    if not Config.Enabled then return end
    local pawn = GetPawn()
    if not pawn then return end
    local now = os.clock()
    local addr = Addr(pawn)
    if addr ~= G.lastPawnAddr then
        if G.catching then pcall(function() pawn:EnableInput(cachedPC) end) end
        G.lastPawnAddr = addr
        G.bot, G.ctrl, G.catching = nil, nil, nil
        G.spawnAfter = now + Config.SpawnDelay
        G.home = nil
        Audio.music, Audio.tension = false, false
        return
    end
    if G.stopAgainAt and now >= G.stopAgainAt then
        G.stopAgainAt = nil
        AllSoundsOff(pawn)
    end
    if not OnMainMap(pawn) then return end
    -- lugar para onde você volta quando ele te pega (onde você entrou no mapa)
    if not G.home then
        local ok, falling = pcall(function() return pawn.CharacterMovement:IsFalling() end)
        if ok and not falling then
            G.home = Loc(pawn)
            pcall(function() local r = pawn:K2_GetActorRotation() G.homeRot = { Pitch = 0.0, Yaw = r.Yaw, Roll = 0.0 } end)
        end
    end
    if G.catching then
        UpdateCatch(pawn, now)
        return
    end

    -- pedrada de estilingue (EstilingueMod): some por 1 minuto
    local hits = tonumber(Shared("HN2_GuestHit") or 0) or 0
    if hits > G.lastHit then
        G.awayUntil = now + Config.AwayAfterHit
        if Alive() then DespawnGuest(pawn, "pedrada de estilingue: volta em 1 minuto") end
    end
    G.lastHit = hits
    if now < G.awayUntil then
        if Alive() then DespawnGuest(pawn, nil) end
        G.spawnAfter = G.awayUntil
        Audio.Update(pawn, nil)
        return
    end

    -- nos bueiros (EstilingueMod): o Guest não entra atrás de você; some e só volta um tempo depois
    -- que você sair
    if Shared("HN2_InSewer") == true then
        if Alive() then DespawnGuest(pawn, "voce entrou no bueiro") end
        G.spawnAfter = now + Config.ArriveDelay
        Audio.Update(pawn, nil)
        return
    end

    -- Só de noite ou na chuva (DayNightMod). Sem o DayNightMod, ele aparece sempre.
    if not GuestTime() then
        if Alive() then
            if not OnScreen(pawn, Loc(G.bot), Loc(pawn)) or now - (G.leaveSince or now) > 20 then
                DespawnGuest(pawn, "amanheceu / parou de chover")
                G.leaveSince = nil
            else
                G.leaveSince = G.leaveSince or now
            end
        end
        G.spawnAfter = nil
        if not Alive() then Audio.Update(pawn, nil) return end
    elseif not Alive() and not G.spawnAfter then
        G.spawnAfter = now + Config.ArriveDelay
        Log("Esta escuro ou chovendo... o Guest esta vindo")
    end

    if not Alive() then
        G.bot = nil
        Audio.Update(pawn, nil)
        if G.spawnAfter and now >= G.spawnAfter then
            local pl = Loc(pawn)
            local ground = Trace(pawn, V(pl.X, pl.Y, pl.Z + 50), V(pl.X, pl.Y, pl.Z - 600))
            if not ground then
                G.spawnAfter = now + 2 -- mapa ainda carregando
            elseif not SpawnGuest(pawn) then
                G.spawnAfter = now + 3
            else
                G.spawnAfter = nil
                G.bornAt, G.teleports, G.noCtrlSince, G.fallSince = now, 0, nil, nil
            end
        end
        return
    end

    -- saúde: sem IA, caindo do mapa ou reaparecendo sem parar -> cria um Guest novo
    local function Respawn(why)
        Log("Recriando o Guest (" .. why .. ")")
        DespawnGuest(pawn, nil)
        G.spawnAfter = now + 3
    end
    if G.ctrl and G.ctrl:IsValid() then
        G.noCtrlSince = nil
    else
        G.noCtrlSince = G.noCtrlSince or now
        if now - G.noCtrlSince > 4 then Respawn("nasceu sem IA") return end
    end
    local falling = false
    pcall(function() falling = G.bot.CharacterMovement:IsFalling() end)
    if falling then
        G.fallSince = G.fallSince or now
        if now - G.fallSince > 4 then Respawn("caiu do mapa") return end
    else
        G.fallSince = nil
    end
    if (G.teleports or 0) >= 4 then Respawn("reaparecia sem conseguir chegar perto") return end
    if now - (G.lastKeep or 0) > 1.0 then
        G.lastKeep = now
        KeepActive()
    end

    local gl, pl = Loc(G.bot), Loc(pawn)
    local d = Dist(gl, pl)
    if now < G.cooldownUntil then
        Audio.Update(pawn, nil)
        return
    end
    Audio.Update(pawn, d)
    local hidden = Shared("HN2_PlayerHidden") == true
    if not hidden then G.lastSeen = pl end

    -- te pegou
    if not hidden and d < Config.CatchDist and math.abs(gl.Z - pl.Z) < 160 then
        StartCatch(pawn, now)
        return
    end

    -- progresso da caçada
    if d < G.bestDist - 50 then
        G.bestDist, G.bestAt = d, now
        if d < 1500 then G.teleports = 0 end
    end
    if not hidden then
        if d > Config.TeleportDist then
            G.farSince = G.farSince or now
            if now - G.farSince > Config.TeleportAfter and TeleportNearPlayer(pawn, "estava longe") then return end
        else
            G.farSince = nil
        end
        if now - G.bestAt > Config.StuckTime and d > 400 then
            if TeleportNearPlayer(pawn, "estava preso") then return end
        end
    end

    Steer(pawn, gl, (hidden and G.lastSeen) or pl, now, hidden)
end

local sharedGuest = nil
local function ShareGuest()
    local b = (G.bot and Valid(G.bot)) and G.bot or nil
    local a = b and Addr(b) or 0
    if a ~= sharedGuest then
        sharedGuest = a
        pcall(function() ModRef:SetSharedVariable("HN2_GuestBot", b) end)
    end
end

local function FrameSafe()
    pcall(ShareGuest)
    local ok, err = pcall(Frame)
    if not ok then
        LogOnce("err" .. tostring(err), "Erro: " .. tostring(err))
        if G.catching then
            G.catching = nil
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
    LoopAsync(33, function() ExecuteInGameThread(FrameSafe) return false end)
end

-- F3 liga/desliga o Guest
local function Toggle()
    Config.Enabled = not Config.Enabled
    if Config.Enabled then
        G.spawnAfter = os.clock() + 3
        Log("Guest LIGADO (aparece em 3 s)")
    else
        local pawn = GetPawn()
        if G.catching then
            if pawn then pcall(function() pawn:EnableInput(cachedPC) end) end
            Fade(1.0, 0.0, 0.3, false)
            G.catching = nil
        end
        DespawnGuest(pawn, "desligado com F3")
        Log("Guest desligado")
    end
end
local function ToggleSafe() local ok, err = pcall(Toggle) if not ok then Log("Erro: " .. tostring(err)) end end
local function OnF3() ExecuteInGameThread(ToggleSafe) end
RegisterKeyBind(Key.F3, OnF3)
RegisterKeyBind(Key.F3, { ModifierKey.SHIFT }, OnF3)
RegisterKeyBind(Key.F3, { ModifierKey.CONTROL }, OnF3)
RegisterKeyBind(Key.F3, { ModifierKey.ALT }, OnF3)

math.randomseed(os.time())
Log("Carregado. F3 liga/desliga o Guest.")
