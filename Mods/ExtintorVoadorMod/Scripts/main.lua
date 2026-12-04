--[[
    ExtintorVoadorMod - Hello Neighbor 2 (UE4SS)
    Só o BOTÃO ESQUERDO com o extintor na mão: o extintor normal do jogo (espuma e som, sem voar).
    BOTÃO ESQUERDO + ESPAÇO (os dois segurados): voa como no Hello Neighbor 2 Alpha 1. O jato te lança
    para cima e te empurra um pouco para o lado contrário de onde você mira.
    - Mirando para baixo você sobe mais rápido; mirando para cima, mais devagar.
    - No ar, WASD controla o voo (o controle extra no ar do Alpha 1) e o jato balança um pouco para os
      lados (instável, como no Alpha 1).
    - Soltou o ESPAÇO ou o botão: o mod para de empurrar e você cai devagar, sem se machucar.
    Valores tirados do extintor do Alpha 1: Power 500, WalkingPower 500, AdditionalFlyControl 2,
    UnsatableSidePushPower 1000, SidePowerSpeedRate 1.
    O mod não mexe no extintor do jogo (nada de ganchos): o som, a espuma e a animação são os do jogo.
    F9 liga/desliga.
]]

-- Coletor de lixo do Lua em modo "geracional": sem pausas grandes com muitos objetos temporários
pcall(collectgarbage, "generational")

local Config = {
    Enabled        = true,
    -- valores do extintor do Hello Neighbor 2 Alpha 1
    Power          = 500.0,   -- força do jato (500 = a do Alpha 1)
    FlyControl     = 2.0,     -- controle extra no ar enquanto voa (AdditionalFlyControl)
    SidePush       = 1000.0,  -- balanço instável para os lados (UnsatableSidePushPower)
    SideRate       = 1.0,     -- velocidade do balanço (SidePowerSpeedRate)
    -- como o mod usa esses valores
    LiftUp         = 1.45,    -- o jato sempre empurra para cima: 1,45x a gravidade (sobe sem mirar para baixo)
    AimLift        = 0.5,     -- mirar para baixo sobe mais rápido; para cima, mais devagar (x a gravidade)
    Recoil         = 0.6,     -- empurrão para o lado contrário de onde você mira (x a gravidade)
    LiftOff        = 450.0,   -- no chão: o jato te tira do chão com esta velocidade (cm/s)
    JumpLaunch     = 800.0,   -- começou a voar (ESPAÇO com o jato): lançado para cima (cm/s)
    MaxUpSpeed     = 950.0,   -- limite de subida (cm/s)
    MaxFlySpeed    = 1400.0,  -- limite de velocidade para os lados no ar (cm/s)
    SideScale      = 0.15,    -- quanto do balanço vira aceleração (1000 x 0,15 = 150 cm/s²)
    SafeFallSpeed  = -700.0,  -- depois de voar, a queda não passa desta velocidade (sem dano)
    SafeFallTime   = 12.0,    -- por quantos segundos depois do jato a queda é suave
}

local TAG = "[ExtintorVoador] "
local function Log(msg) print(TAG .. msg .. "\n") end

local cachedPC, lastPCSearch = nil, -100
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

-- ---------- o extintor está na sua mão? ----------
local held = { actor = nil, logged = false }

local EXT_CLASS = nil
local function IsExtinguisher(a)
    if not (EXT_CLASS and EXT_CLASS:IsValid()) then EXT_CLASS = StaticFindObject("/Script/HelloNeighbor2.Extinguisher") end
    if not (EXT_CLASS and EXT_CLASS:IsValid()) then return false end
    local yes = false
    pcall(function() yes = a:IsA(EXT_CLASS) == true end)
    return yes
end

-- O extintor NA SUA MÃO (o item que o jogo diz que você está segurando). Guardado na bolsa, no chão ou
-- com a bolsa aberta ele não faz nada.
local function HeldExtinguisher(pawn)
    held.actor = nil
    local h
    pcall(function()
        local a = pawn.InventoryComponent.HoldingActor.Actor
        if a and a:IsValid() then h = a end
    end)
    if h and IsExtinguisher(h) then
        local hidden, bag = false, false
        pcall(function() hidden = h.bHidden == true end)
        pcall(function() bag = pawn:IsInventoryOpened() == true end)
        if not hidden and not bag then held.actor = h end
    end
    if held.actor and not held.logged then
        held.logged = true
        Log("Extintor na mao! BOTAO ESQUERDO = extintor normal; BOTAO ESQUERDO + ESPACO = voar")
    elseif not held.actor then
        held.logged = false
    end
    return held.actor
end

-- ---------- teclas ----------
local keys = {}
local inputOK = nil
local function KeyDown(name)
    if not cachedPC then return false end
    keys[name] = keys[name] or { KeyName = FName(name) }
    local down = false
    local ok = pcall(function() down = cachedPC:IsInputKeyDown(keys[name]) == true end)
    if inputOK == nil then
        inputOK = ok
        if not ok then Log("Nao consegui ler as teclas do jogo") end
    end
    return down
end

-- ---------- voo ----------
local fly = { on = false, lastAt = -100, startAt = 0, spaceWas = false, airOrig = nil, frameAt = os.clock() }

-- para onde você mira (a câmera)
local function Aim()
    local f = { X = 1.0, Y = 0.0, Z = 0.0 }
    pcall(function()
        local r = cachedPC:GetControlRotation()
        local yaw, pitch = math.rad(r.Yaw), math.rad(r.Pitch)
        if pitch > math.pi then pitch = pitch - 2 * math.pi end
        local c = math.cos(pitch)
        f = { X = math.cos(yaw) * c, Y = math.sin(yaw) * c, Z = math.sin(pitch) }
    end)
    return f
end

-- controle extra no ar enquanto voa (devolve o do jogo depois)
local function FlyControl(cm, on)
    if on then
        if fly.airOrig == nil then
            pcall(function() fly.airOrig = cm.AirControl end)
            if type(fly.airOrig) ~= "number" then fly.airOrig = false end
        end
        pcall(function() if cm.AirControl ~= Config.FlyControl then cm.AirControl = Config.FlyControl end end)
    elseif fly.airOrig ~= nil then
        local orig = fly.airOrig
        fly.airOrig = nil
        if orig then pcall(function() cm.AirControl = orig end) end
    end
end

local function Frame()
    local now = os.clock()
    local dt = math.min(0.05, math.max(0.0, now - fly.frameAt))
    fly.frameAt = now
    if not Config.Enabled then return end
    local pawn = GetPawn()
    if not pawn then return end
    local ext = HeldExtinguisher(pawn)
    local cm
    pcall(function() cm = pawn.CharacterMovement end)
    if not cm then return end

    local spraying = ext ~= nil and KeyDown("LeftMouseButton")
    local space = KeyDown("SpaceBar")
    -- voa só com o ESPAÇO segurado junto com o jato; só o botão esquerdo é o extintor normal do jogo
    local flying = spraying and space
    local v = { X = 0.0, Y = 0.0, Z = 0.0 }
    pcall(function() local x = cm.Velocity v = { X = x.X, Y = x.Y, Z = x.Z } end)
    local ground = false
    pcall(function() ground = cm:IsMovingOnGround() == true end)

    if flying then
        if not fly.on then fly.on, fly.startAt = true, now end
        fly.lastAt = now
        local gs = 1.0
        pcall(function() local x = cm.GravityScale if type(x) == "number" and x > 0 then gs = x end end)
        local g = 980.0 * gs
        local power = Config.Power / 500.0
        -- o jato sempre empurra para cima (mais se mirar para baixo) e um pouco para o lado contrário de onde
        -- você mira
        local aim = Aim()
        local ax = -aim.X * g * Config.Recoil * power
        local ay = -aim.Y * g * Config.Recoil * power
        local az = g * (Config.LiftUp - aim.Z * Config.AimLift) * power
        -- balanço instável para os lados (como no Alpha 1)
        local hl = math.sqrt(aim.X * aim.X + aim.Y * aim.Y)
        if hl > 0.01 then
            local rx, ry = -aim.Y / hl, aim.X / hl
            local k = now * Config.SideRate
            local wob = math.sin(k * 1.7) * 0.6 + math.sin(k * 3.1 + 1.3) * 0.4
            local side = wob * Config.SidePush * Config.SideScale * power
            ax, ay = ax + rx * side, ay + ry * side
        end
        -- a gravidade o próprio jogo aplica; o mod só soma o jato (impulso de velocidade, sem tirar o
        -- controle do jogo)
        if ground then
            -- no chão: o jato te tira do chão (para onde você olhar)
            local up = math.max(v.Z, Config.LiftOff * power)
            pcall(function() pawn:LaunchCharacter({ X = 0.0, Y = 0.0, Z = up }, false, true) end)
        else
            pcall(function() cm:AddImpulse({ X = ax * dt, Y = ay * dt, Z = az * dt }, true) end)
        end
        -- começou a voar (apertou o ESPAÇO com o jato): lançado para cima (uma vez por toque)
        if not fly.spaceWas then
            local up = math.max(v.Z, Config.JumpLaunch * power)
            pcall(function() pawn:LaunchCharacter({ X = 0.0, Y = 0.0, Z = up }, false, true) end)
        end
        -- limites de velocidade
        if v.Z > Config.MaxUpSpeed then
            pcall(function() pawn:LaunchCharacter({ X = 0.0, Y = 0.0, Z = Config.MaxUpSpeed }, false, true) end)
        end
        local hs = math.sqrt(v.X * v.X + v.Y * v.Y)
        if not ground and hs > Config.MaxFlySpeed then
            local k = Config.MaxFlySpeed / hs
            pcall(function() pawn:LaunchCharacter({ X = v.X * k, Y = v.Y * k, Z = v.Z }, true, true) end)
        end
        FlyControl(cm, not ground)
    else
        fly.on = false
        if ground then FlyControl(cm, false) end
        -- queda suave depois do jato
        if now - fly.lastAt < Config.SafeFallTime then
            if v.Z < Config.SafeFallSpeed then
                pcall(function() pawn:LaunchCharacter({ X = v.X, Y = v.Y, Z = Config.SafeFallSpeed }, true, true) end)
            end
            local st = -1
            pcall(function() st = pawn:GetState() end)
            if st == 3 then pcall(function() pawn:SetState(0) end) end -- caiu feio: levanta na hora
        end
    end
    fly.spaceWas = flying
end

local function FrameSafe()
    local ok, err = pcall(Frame)
    if not ok then Log("Erro: " .. tostring(err)) end
    return false
end

RegisterKeyBind(Key.F9, function()
    Config.Enabled = not Config.Enabled
    Log(Config.Enabled and "Extintor voador LIGADO" or "Extintor voador desligado")
end)

if type(LoopInGameThreadAfterFrames) == "function" then
    LoopInGameThreadAfterFrames(1, FrameSafe)
elseif type(LoopInGameThreadWithDelay) == "function" then
    LoopInGameThreadWithDelay(16, FrameSafe)
else
    LoopAsync(16, function() ExecuteInGameThread(FrameSafe) return false end)
end

Log("Carregado. Extintor na mao: BOTAO ESQUERDO = extintor normal do jogo; BOTAO ESQUERDO + ESPACO = voar. F9 liga/desliga.")
