--[[
    DayNightMod - Hello Neighbor 2 (UE4SS)

    CICLO DE 24 HORAS
    O céu do mapa principal (Ultra Dynamic Sky) segue o relógio do próprio jogo, que vem parado.
    O mod faz esse relógio andar: 1 dia inteiro = DayMinutes minutos de verdade
    (madrugada, manhã, tarde, entardecer, noite). A hora fica salva entre uma sessão e outra.

    CHUVA (como na vida real)
    A cada hora do jogo existe uma chance pequena de começar a chover, nunca logo depois de outra
    chuva. Na chuva: céu fechado (nuvens do próprio céu do jogo, que escurecem o sol), chuva do
    próprio jogo em volta de você (some debaixo de telhado), som de chuva tocado dentro do jogo e,
    às vezes, tempestade com raios e trovões.

    Avisa o GuestHunterMod quando é noite ou está chovendo (variável HN2_GuestTime).
    Teclas: F5 = adianta 3 horas | F6 = liga/desliga a chuva | F7 = escreve o estado no log
--]]

-- ===================== CONFIGURAÇÃO =====================
-- Coletor de lixo do Lua em modo "geracional": sem pausas grandes com muitos objetos temporários
pcall(collectgarbage, "generational")

local Config = {
    DayMinutes       = 24.0,  -- minutos de verdade para um dia inteiro do jogo
    StartHour        = 9,     -- hora inicial se não tiver hora salva
    DarkFrom         = 19,    -- para o Guest: escuro das 19h...
    DarkUntil        = 6,     -- ...até as 6h

    RainChancePerHour = 0.04, -- chance de começar a chover a cada hora do jogo
    MinDryHours      = 10,    -- horas do jogo sem chover depois de uma chuva
    RainMinHours     = 1,     -- duração da chuva (horas do jogo)
    RainMaxHours     = 4,
    StormChance      = 0.25,  -- chance da chuva ser tempestade (raios e trovões)

    RainClouds       = 7.0,   -- nuvens do céu na chuva (0 a 10)
    OvercastNight    = 0.5,   -- claridade da noite nublada em relação à noite normal
    RainSystems      = 25,    -- chuvas em volta de você (5x5)
    RainSpacing      = 500.0,
    RainHeight       = 600.0,
    RainParticles    = "/Game/HNMain/Effects/Particles/Niagara/HeavyRain/NS_HeavyRain.NS_HeavyRain",

    RainVolume       = 0.8,   -- volume da chuva lá fora (0 a 1)
    IndoorVolume     = 0.3,   -- debaixo de telhado
    ThunderVolume    = 1.0,
    ThunderMin       = 15,    -- s entre raios na tempestade
    ThunderMax       = 40,

    DiagEvery        = 5.0,   -- s entre linhas de diagnóstico no log (no começo)
}
-- ========================================================

local TAG = "[DayNightMod] "
local function Log(msg) print(TAG .. msg .. "\n") end
local onceKeys = {}
local function LogOnce(k, msg) if not onceKeys[k] then onceKeys[k] = true Log(msg) end end
local function V(x, y, z) return { X = x, Y = y, Z = z } end
local function Lerp(a, b, t) return a + (b - a) * t end

local function ModDir()
    local src = debug.getinfo(1, "S").source or ""
    src = src:gsub("^@", "")
    return src:match("^(.*[/\\])Scripts[/\\][^/\\]*$") or "ue4ss/Mods/DayNightMod/"
end
local DIR = ModDir()
local AUDIO_DIR = DIR .. "audio"
local STATE_FILE = DIR .. "daynight_state.txt"

-- ===================== ESTADO =====================
local S = {
    minutes = Config.StartHour * 60.0,  -- hora do mod (0..1440)
    loadedFromFile = false,
    raining = false, storm = false, rainLeft = 0, dryMinutes = 0,
    rainAmt = 0, flash = 0, nextThunder = 0, thunderAt = nil, thunderCount = 0,
    lastHour = nil,
}

do
    local f = io.open(STATE_FILE, "r")
    if f then
        local m, r, left, dry = f:read("*l"), f:read("*l"), f:read("*l"), f:read("*l")
        f:close()
        if tonumber(m) then S.minutes = tonumber(m) % 1440 S.loadedFromFile = true end
        if r == "1" and tonumber(left) and tonumber(left) > 0 then S.raining, S.rainLeft = true, tonumber(left) end
        if tonumber(dry) then S.dryMinutes = tonumber(dry) end
    end
end

local function SaveState()
    local f = io.open(STATE_FILE, "w")
    if not f then return end
    f:write(string.format("%.1f\n%s\n%.1f\n%.1f\n", S.minutes, S.raining and "1" or "0",
        S.raining and S.rainLeft or 0, S.dryMinutes))
    f:close()
end

local function Hour() return math.floor(S.minutes / 60) % 24 end

local function IsDark()
    local h = Hour()
    if Config.DarkFrom > Config.DarkUntil then return h >= Config.DarkFrom or h < Config.DarkUntil end
    return h >= Config.DarkFrom and h < Config.DarkUntil
end

local function ClockText()
    local h, m = Hour(), math.floor(S.minutes % 60)
    local part = (h >= 5 and h < 12) and "manha" or (h >= 12 and h < 18) and "tarde" or (h >= 18 and h < 20) and "entardecer" or "noite"
    return string.format("%02d:%02d (%s)%s", h, m, part, S.raining and (S.storm and " tempestade" or " chovendo") or "")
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

local function Loc(a)
    local l = a:K2_GetActorLocation()
    return V(l.X, l.Y, l.Z)
end

local function Addr(o)
    local ok, a = pcall(function() return o:GetAddress() end)
    return ok and a or nil
end

-- ===================== CÉU E RELÓGIO DO JOGO =====================
-- O céu (Ultra Dynamic Sky) guarda qual relógio do jogo ele segue; é nesse que o mod mexe.
local function SkyAndClock(pawn)
    local sky, clock
    for _, s in ipairs(FindAllOf("UltraDynamicSky") or {}) do
        if s:IsValid() then
            local g
            pcall(function() g = s.m_pGameTimeSubsystem end)
            if g and g:IsValid() then return s, g end
            sky = sky or s
        end
    end
    -- sem o ponteiro: o relógio do mesmo mundo que você
    local world
    pcall(function() world = pawn:GetWorld() end)
    local wa = world and Addr(world)
    for _, t in ipairs(FindAllOf("GameTimeSubsystem") or {}) do
        if t:IsValid() then
            local w
            pcall(function() w = t.m_pTimeWorld end)
            if w and wa and Addr(w) == wa then clock = t break end
        end
    end
    return sky, clock
end

local function ReadClock(clock)
    local m
    pcall(function()
        local out = {}
        clock:GetCurrentTime(out)
        if out.Hours then m = out.Hours * 60 + out.Minutes + (out.Seconds or 0) / 60 end
    end)
    return m
end

-- O relógio do jogo só anda até uma "hora alvo" e para lá (SetTime não funciona nele).
-- O mod põe a hora dele como alvo: o jogo anda até ela, e o céu e as luzes acompanham.
-- jump = pula direto (F5, carregar o jogo, ou quando o jogo mudou a própria hora).
local function WriteClock(clock, jump)
    local h, m = Hour(), math.floor(S.minutes % 60)
    local sec = math.floor((S.minutes * 60) % 60)
    local t = { Hours = h, Minutes = m, Seconds = sec }
    local ok = pcall(function() clock:SetTargetTime(t, true) end)
    if ok and jump then pcall(function() clock:FastForwardTimeToTarget(1) end) end
    return ok
end

-- ===================== CHUVA: VISUAL =====================
local W = { ppv = nil, ppOn = nil, sky = nil, baseClouds = nil, lastClouds = nil }

local function SpawnPPV(pawn)
    local world
    pcall(function() world = pawn:GetWorld() end)
    if not world then return nil end
    local cls = StaticFindObject("/Script/Engine.PostProcessVolume")
    -- tira filtros antigos do próprio mod (de antes de recarregar os mods)
    for _, old in ipairs(FindAllOf("PostProcessVolume") or {}) do
        if old:IsValid() then
            local mine = false
            pcall(function() mine = old.Priority == 10000.0 and old.bUnbound == true end)
            if mine then pcall(function() old:K2_DestroyActor() end) end
        end
    end
    local ok, v = pcall(function() return world:SpawnActor(cls, Loc(pawn), { Pitch = 0, Yaw = 0, Roll = 0 }) end)
    if not (ok and v and v:IsValid()) then return nil end
    pcall(function() v.bUnbound = true end)
    pcall(function() v.bEnabled = true end)
    pcall(function() v.Priority = 10000.0 end)
    pcall(function() v.BlendWeight = 1.0 end)
    W.ppOn = nil
    return v
end

local function SetVec4(st, field, a)
    pcall(function()
        local v = st[field]
        v.X, v.Y, v.Z, v.W = a, a, a, 1.0
    end)
end

local function ApplyRainLook(pawn, sky)
    local r = S.rainAmt
    -- nuvens do céu do jogo (o próprio céu escurece o sol e aumenta a neblina quando está nublado)
    if sky and sky:IsValid() then
        if W.sky ~= Addr(sky) then
            W.sky = Addr(sky)
            pcall(function() W.baseClouds = sky.CloudCoverage end)
            -- nuvens normais do mapa (se o céu já estiver fechado por uma chuva anterior, usa o padrão)
            W.baseClouds = math.min(tonumber(W.baseClouds) or 1.0, 3.0)
            W.lastClouds = nil
            pcall(function() sky.bDimDirectionalLightsWithCloudCoverage = true end)
            -- noite nublada: metade da claridade da noite normal (nem breu, nem cara de fim de tarde)
            pcall(function()
                local nb = sky.NightBrightness
                if type(nb) == "number" then sky.OvercastNightBrightness = nb * Config.OvercastNight end
            end)
        end
        local want = Lerp(W.baseClouds, math.max(W.baseClouds, Config.RainClouds), r)
        if not W.lastClouds or math.abs(want - W.lastClouds) > 0.02 then
            W.lastClouds = want
            pcall(function() sky.CloudCoverage = want end)
        end
    end
    -- imagem um pouco mais cinza na chuva + clarão dos raios (desligado quando não chove)
    if not (W.ppv and W.ppv:IsValid()) and os.clock() - (W.ppvTry or -100) > 10 then
        W.ppvTry = os.clock()
        W.ppv = SpawnPPV(pawn)
    end
    if W.ppv and W.ppv:IsValid() then
        local st = W.ppv.Settings
        local on = r > 0.001 or S.flash > 0
        if on ~= W.ppOn then
            W.ppOn = on
            pcall(function() st.bOverride_AutoExposureBias = on end)
            pcall(function() st.bOverride_ColorSaturation = on end)
        end
        if on then
            pcall(function() st.AutoExposureBias = S.flash * 2.5 end)
            SetVec4(st, "ColorSaturation", Lerp(1.0, 0.85, r))
        end
    end
end

-- ===================== CHUVA: PARTÍCULAS =====================
local R = { fx = {}, sys = nil, under = false, lastRoof = 0 }

local function KillRain()
    for _, fx in ipairs(R.fx) do
        if fx and fx:IsValid() then
            pcall(function() fx:Deactivate() end)
            pcall(function() fx:K2_DestroyComponent(fx) end)
        end
    end
    R.fx = {}
end

local function SpawnRain(pawn)
    if not (R.sys and R.sys:IsValid()) then
        R.sys = StaticFindObject(Config.RainParticles)
        if not (R.sys and R.sys:IsValid()) then
            pcall(function() LoadAsset(Config.RainParticles) end)
            R.sys = StaticFindObject(Config.RainParticles)
        end
    end
    local lib = StaticFindObject("/Script/Niagara.Default__NiagaraFunctionLibrary")
    if not (R.sys and R.sys:IsValid() and lib and lib:IsValid()) then LogOnce("norainfx", "Efeito de chuva do jogo nao encontrado") return end
    local root
    pcall(function() root = pawn:K2_GetRootComponent() end)
    if not root then return end
    local side = math.max(1, math.floor(math.sqrt(Config.RainSystems) + 0.5))
    local half = (side - 1) / 2
    for ix = 0, side - 1 do
        for iy = 0, side - 1 do
            local off = V((ix - half) * Config.RainSpacing, (iy - half) * Config.RainSpacing, Config.RainHeight)
            local ok, fx = pcall(function()
                return lib:SpawnSystemAttached(R.sys, root, FName("None"), off, { Pitch = 0, Yaw = 0, Roll = 0 }, 0, false, true, 0, false)
            end)
            if ok and fx and fx:IsValid() then
                pcall(function() fx:SetAbsolute(false, true, false) end)
                table.insert(R.fx, fx)
            end
        end
    end
end

local KSL, traceMode = nil, nil
local function RoofAbove(pawn)
    if traceMode == false then return false end
    if not (KSL and KSL:IsValid()) then KSL = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary") end
    local pl = Loc(pawn)
    local clr = { R = 0.0, G = 0.0, B = 0.0, A = 0.0 }
    local function run(mode)
        local hit = {}
        local ignore = {}
        if mode == 2 then ignore = pawn.Children end
        return KSL:LineTraceSingle(pawn, V(pl.X, pl.Y, pl.Z + 100), V(pl.X, pl.Y, pl.Z + 3000), 0, false, ignore, 0, hit, true, clr, clr, 0.0)
    end
    local ok, res
    if traceMode then ok, res = pcall(run, traceMode) else
        ok, res = pcall(run, 1)
        if ok then traceMode = 1 else
            ok, res = pcall(run, 2)
            if ok then traceMode = 2 else traceMode = false return false end
        end
    end
    return ok and res == true
end

-- ===================== CHUVA: SOM (dentro do jogo) =====================
-- MediaPlayer + MediaSoundComponent (o sistema de mídia da Unreal que o jogo usa nas TVs).
local A = { owner = nil, comp = nil, mp = nil, opened = false, playing = false, vol = 0,
            tcomp = nil, tmp = nil, lastThunder = 0, failed = false }

local function Identity()
    return { Rotation = { X = 0.0, Y = 0.0, Z = 0.0, W = 1.0 }, Translation = { X = 0.0, Y = 0.0, Z = 0.0 }, Scale3D = { X = 1.0, Y = 1.0, Z = 1.0 } }
end

local function MakeSound(pawn, loop)
    local compCls = StaticFindObject("/Script/MediaAssets.MediaSoundComponent")
    local mpCls = StaticFindObject("/Script/MediaAssets.MediaPlayer")
    if not (compCls and compCls:IsValid() and mpCls and mpCls:IsValid()) then return nil end
    local comp
    pcall(function() comp = pawn:AddComponentByClass(compCls, false, Identity(), false) end)
    if not (comp and comp:IsValid()) then return nil end
    local mp = StaticConstructObject(mpCls, pawn)
    if not (mp and mp:IsValid()) then return nil end
    pcall(function() comp.bAllowSpatialization = false end)
    pcall(function() mp.PlayOnOpen = true end)
    pcall(function() mp:SetLooping(loop) end)
    pcall(function() comp:SetMediaPlayer(mp) end)
    pcall(function() comp:SetVolumeMultiplier(0.0) end)
    pcall(function() comp:Activate(true) end)
    pcall(function() comp:Start() end)
    pcall(function() comp:SetEnableEnvelopeFollowing(true) end)
    return comp, mp
end

local function UpdateSound(pawn, dt)
    if A.failed then return end
    if A.owner ~= Addr(pawn) or not (A.comp and A.comp:IsValid() and A.mp and A.mp:IsValid()) then
        A.owner = Addr(pawn)
        A.comp, A.mp = MakeSound(pawn, true)
        A.tcomp, A.tmp = MakeSound(pawn, false)
        A.opened, A.playing, A.vol = false, false, 0
        if not A.comp then A.failed = true Log("Nao consegui criar o som dentro do jogo") return end
    end
    local target = S.rainAmt * (R.under and Config.IndoorVolume or Config.RainVolume)
    A.vol = A.vol + (target - A.vol) * math.min(1, dt * 1.5)
    if math.abs(A.vol - target) < 0.005 then A.vol = target end
    if A.vol > 0.005 then
        if not A.opened then
            A.opened = true
            local ok = pcall(function() A.mp:OpenFile(AUDIO_DIR .. "\\rain.mp3") end)
            if not ok then Log("Nao consegui abrir audio\\rain.mp3") end
        elseif not A.playing then
            pcall(function() A.mp:Play() end)
        end
        A.playing = true
    elseif A.playing then
        pcall(function() A.mp:Pause() end)
        A.playing = false
    end
    pcall(function() A.comp:SetVolumeMultiplier(A.vol) end)
    if S.thunderCount ~= A.lastThunder then
        A.lastThunder = S.thunderCount
        if A.tmp and A.tmp:IsValid() then
            pcall(function() A.tcomp:SetVolumeMultiplier(Config.ThunderVolume) end)
            pcall(function() A.tmp:OpenFile(AUDIO_DIR .. (math.random() < 0.5 and "\\thunder1.mp3" or "\\thunder2.mp3")) end)
        end
    end
end

-- ===================== CHUVA: LIGA / DESLIGA =====================
local function StartRain(hours)
    S.raining = true
    S.storm = math.random() < Config.StormChance
    S.rainLeft = hours * 60
    Log(string.format("Comecou %s as %s, por %d hora(s) do jogo", S.storm and "uma tempestade" or "a chover", ClockText(), hours))
end

local function StopRain()
    S.raining, S.storm = false, false
    S.dryMinutes = 0
    Log("Parou de chover: " .. ClockText())
end

-- A cada hora do jogo que passa sozinha
local function HourPassed()
    if S.raining then return end
    if S.dryMinutes < Config.MinDryHours * 60 then return end
    if math.random() < Config.RainChancePerHour then
        StartRain(math.random(Config.RainMinHours, Config.RainMaxHours))
    end
end

local function UpdateRain(pawn, dt, now)
    local target = S.raining and 1 or 0
    S.rainAmt = S.rainAmt + (target - S.rainAmt) * math.min(1, dt / 6.0)
    if math.abs(S.rainAmt - target) < 0.01 then S.rainAmt = target end

    if now - R.lastRoof > 0.5 then R.lastRoof = now R.under = RoofAbove(pawn) end
    local want = S.raining and S.rainAmt > 0.3 and not R.under
    local have = #R.fx > 0 and R.fx[1]:IsValid()
    if want and not have then KillRain() SpawnRain(pawn)
    elseif not want and have then KillRain() end

    S.flash = math.max(0, S.flash - dt * 6)
    if S.storm and S.rainAmt > 0.7 then
        if S.nextThunder == 0 then S.nextThunder = now + math.random(Config.ThunderMin, Config.ThunderMax) end
        if now >= S.nextThunder then
            S.flash = 1.0
            S.thunderAt = now + 0.5 + math.random() * 1.5
            S.nextThunder = now + math.random(Config.ThunderMin, Config.ThunderMax)
        end
        if S.thunderAt and now >= S.thunderAt then S.thunderAt = nil S.thunderCount = S.thunderCount + 1 end
    else
        S.nextThunder = 0
    end
end

-- ===================== AVISO PARA O GUEST =====================
local lastFlag
local function ShareFlag()
    local flag = IsDark() or S.raining
    pcall(function() ModRef:SetSharedVariable("HN2_GuestTime", flag) end)
    pcall(function() ModRef:SetSharedVariable("HN2_Clock", ClockText()) end)
    if flag ~= lastFlag then lastFlag = flag Log((flag and "Escuro/chuva: " or "Claro: ") .. ClockText()) end
end

-- ===================== DIAGNÓSTICO =====================
local D = { last = 0, count = 0 }
local function Diag(sky, clock, force)
    local now = os.clock()
    local every = D.count < 40 and Config.DiagEvery or 60
    if not force and now - D.last < every then return end
    D.last, D.count = now, D.count + 1
    local gm = clock and ReadClock(clock)
    local tod, clouds, anim = "?", "?", "?"
    if sky and sky:IsValid() then
        pcall(function() tod = string.format("%.1f", sky.TimeOfDay) end)
        pcall(function() clouds = string.format("%.2f", sky.CloudCoverage) end)
        pcall(function() anim = tostring(sky.bAnimateTimeOfDay) end)
    end
    local playing = "?"
    if A.mp and A.mp:IsValid() then pcall(function() playing = tostring(A.mp:IsPlaying()) end) end
    if A.comp and A.comp:IsValid() then
        pcall(function() playing = playing .. string.format(" nivel=%.4f", A.comp:GetEnvelopeValue()) end)
    end
    if A.tcomp and A.tcomp:IsValid() then
        pcall(function() playing = playing .. string.format(" trovao=%.4f", A.tcomp:GetEnvelopeValue()) end)
    end
    if sky and sky:IsValid() then
        pcall(function() playing = playing .. string.format(" | noite=%.2f noiteNublada=%.2f", sky.NightBrightness, sky.OvercastNightBrightness) end)
    end
    Log(string.format("Diag: mod=%s | relogio do jogo=%s | ceu TimeOfDay=%s anima=%s nuvens=%s | chuva=%.2f particulas=%d telhado=%s som=%s vol=%.2f",
        ClockText(), gm and string.format("%02d:%02d", math.floor(gm / 60) % 24, math.floor(gm % 60)) or "?",
        tod, anim, clouds, S.rainAmt, #R.fx, tostring(R.under), playing, A.vol))
end

-- ===================== LOOP =====================
local L = { lastClock = nil, lastPawn = nil, lastWrite = 0, lastSave = 0, synced = false }

local function Tick()
    local now = os.clock()
    local dt = math.min(1.0, now - (L.lastClock or now))
    L.lastClock = now
    local pawn = GetPawn()
    if not pawn then return end

    local pa = Addr(pawn)
    if pa ~= L.lastPawn then
        L.lastPawn = pa
        L.synced = false
        L.jumped = false
        W.ppv, W.sky = nil, nil
        L.sky, L.clock, L.findAt = nil, nil, nil
        R.fx = {}
    end

    -- céu e relógio: procura uma vez e guarda (procurar no jogo todo custa caro; antes eram 2 procuras a
    -- cada 100 ms). Sem o céu, procura de novo só a cada 30 s.
    if not (L.clock and L.clock:IsValid()) then
        if now - (L.findAt or -100) < 2.0 then return end
        L.findAt, L.skyAt = now, now
        L.sky, L.clock = SkyAndClock(pawn)
    elseif now - (L.skyAt or 0) > ((L.sky and L.sky:IsValid()) and 5 or 30) then
        L.skyAt = now
        L.sky = SkyAndClock(pawn)
    end
    local sky, clock = L.sky, L.clock
    if not clock then
        LogOnce("noclock", "Relogio do jogo ainda nao encontrado (carregando o mapa?)")
        return
    end
    if not L.synced then
        L.synced = true
        if not S.loadedFromFile then
            local gm = ReadClock(clock)
            if gm then S.minutes = gm end
        end
        S.loadedFromFile = true
        Log("Mapa pronto. Ceu: " .. (sky and "Ultra Dynamic Sky" or "nao encontrado") .. " | hora: " .. ClockText())
    end

    -- relógio do mod
    local adv = dt * 1440.0 / (Config.DayMinutes * 60.0)
    local before = Hour()
    S.minutes = (S.minutes + adv) % 1440
    if S.raining then
        S.rainLeft = S.rainLeft - adv
        if S.rainLeft <= 0 then StopRain() end
    else
        S.dryMinutes = S.dryMinutes + adv
    end
    if Hour() ~= before then HourPassed() end

    -- o relógio do jogo vai junto (o céu segue ele)
    if now - L.lastWrite >= 0.5 or S.forceWrite then
        L.lastWrite = now
        local jump = S.forceWrite or not L.jumped
        S.forceWrite = false
        -- se o jogo mudou a própria hora (ou ficou muito para trás), pula em vez de correr até lá
        if not jump then
            local gm = ReadClock(clock)
            if gm then
                local d = (S.minutes - gm) % 1440
                if d > 30 and d < 1435 then jump = true end
            end
        end
        if WriteClock(clock, jump) then
            L.jumped = true
            LogOnce("write", "Relogio do jogo seguindo o mod")
        end
    end

    UpdateRain(pawn, dt, now)
    ApplyRainLook(pawn, sky)
    UpdateSound(pawn, dt)
    ShareFlag()
    Diag(sky, clock, false)
    if now - L.lastSave > 20 then L.lastSave = now SaveState() end
end

local function TickSafe()
    local ok, err = pcall(Tick)
    if not ok then LogOnce("e" .. tostring(err), "Erro: " .. tostring(err)) end
    return false
end

if type(LoopInGameThreadWithDelay) == "function" then
    LoopInGameThreadWithDelay(100, TickSafe)
else
    LoopAsync(100, function() ExecuteInGameThread(TickSafe) return false end)
end

-- ===================== TECLAS =====================
local function Bind(key, fn)
    local function safe() local ok, err = pcall(fn) if not ok then Log("Erro: " .. tostring(err)) end end
    local function cb() ExecuteInGameThread(safe) end
    RegisterKeyBind(key, cb)
    RegisterKeyBind(key, { ModifierKey.SHIFT }, cb)
    RegisterKeyBind(key, { ModifierKey.CONTROL }, cb)
end

Bind(Key.F5, function()
    S.minutes = (S.minutes + 180) % 1440
    S.forceWrite = true
    Log("Adiantou 3 horas: " .. ClockText())
end)

Bind(Key.F6, function()
    if S.raining then StopRain() else StartRain(math.random(Config.RainMinHours, Config.RainMaxHours)) end
end)

Bind(Key.F7, function()
    local pawn = GetPawn()
    if pawn then
        local sky, clock = SkyAndClock(pawn)
        Diag(sky, clock, true)
    end
end)

math.randomseed(os.time())
Log("Carregado. F5 adianta 3h, F6 chuva, F7 estado.")
