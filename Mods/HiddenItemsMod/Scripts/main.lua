--[[
    HiddenItemsMod - Hello Neighbor 2 (UE4SS)  —  TODAS AS CASAS ABERTAS + RANDOMIZER DE ITENS
    - Todas as casas abertas desde o começo, COM os puzzles: Bakery, Mayor, Mayor's Park,
      Neighbor, Taxidermist e Hideout (museu). O mod troca os cenários "fechado" de cada casa pelos
      "aberto" (o mesmo que o jogo faz quando a história avança) e mantém o interior de todas as
      casas carregado. Os caminhos de dia/noite das casas seguem a hora do jogo.
    - Todos os itens principais (tesouras, pé de cabra, alavancas, câmeras, troféus, extintores,
      CHAVES, bonecos e pedaços de foto) trocam de lugar entre si: cada item vai para o lugar
      ORIGINAL de outro item (ex.: a tesoura da casa da árvore aparece na casa do Taxidermist).
    - Lugar em gaveta/armário/prateleira: o item fica preso na gaveta/móvel (sai junto quando a
      gaveta abre), apoiado na mesma altura do item que estava ali. Lugar solto: apoiado no chão.
    - O mod NÃO usa o sistema de gavetas do jogo para itens de outra casa (isso fazia o item mudar
      de casa por dentro do jogo e o jogo travava ao tentar devolver o item depois).
    - Proteção: uma chave nunca vai para a mesma casa do cadeado/porta que ela abre.
    - Ctrl+F2: põe tudo no lugar original e embaralha de novo (use ao começar um jogo novo).
    - O embaralhamento fica salvo em randomizer2.txt (mesmos lugares ao reabrir o jogo).
    - Se o jogo devolver itens ao lugar original (ex.: quando o Neighbor te pega e a casa é
      arrumada), o mod manda cada um de volta para o lugar sorteado e prende de novo na gaveta.
    - Se o jogo criar outro igual a um item, fica só um (o repetido é escondido, não apagado).
    - F1 liga/desliga a visão de itens: nome + distância de cada item na tela, através das paredes.
    - IAs das casas (Baker, Taxidermist, Skipper...): o mod cria todas as IAs que existem no "modo
      livre" (depois de zerar), mesmo fora do capítulo da história delas (SpawnHouseAIs).
      Elas te perseguem: a regra delas passa a ser "atacar sempre que te vê"; se mesmo assim uma
      te vir de perto e não vier, o mod faz ela correr atrás de você (como o Guest) e te pegar.
    - Quando o jogo troca partes do mapa (mudança de capítulo / da casa), o mod espera ele terminar
      antes de carregar de novo (senão o jogo ficava esperando para sempre e travava o seu boneco).
      Se mesmo assim o boneco ficar travado por mais de 8 s, o mod destrava e anota o motivo no log.
    - F8: encostado numa barreira invisível, aperte F8. Se for invisível ela some e o mod lembra
      (barreiras.txt). Se for uma parede de verdade, o mod só avisa no log.
    - Também destranca as portas que o jogo só libera ao passar de fase (door_report.txt).
    - Museu (Hideout): a parte final dele só abre no fim da história. Os itens do museu ficam no
      lugar original e nenhum item de outra casa vai para lá (antes uma chave do porão do Neighbor
      podia parar na jaula do sótão do museu, impossível de pegar). Num save antigo, o mod tira de lá
      o que ainda não foi pego e põe em lugares onde você já pegou alguma coisa (dá para chegar).
    - Chave nunca vai para dentro de móvel trancado por cadeado nem de móvel de puzzle.
    - Porta sem cadeado à vista que continuava trancada: o que prendia ela era uma coisa "da fase"
      que o mod já tinha escondido; agora o mod solta a porta. Cadeado de verdade (com chave no
      mapa) não é mais escondido. F8 perto de uma porta diz no log o que ainda tranca ela.
    - Shift+F2 (socorro): tudo que você ainda não pegou volta para o lugar original do jogo.
--]]

-- ===================== CONFIGURAÇÃO =====================
-- Coletor de lixo do Lua em modo "geracional": sem pausas grandes com muitos objetos temporários
pcall(collectgarbage, "generational")

local Config = {
    UnlockProgress  = true,     -- destranca só as portas que o jogo libera ao passar de fase
    OpenAllHouses   = true,     -- todas as casas abertas desde o começo (com os puzzles)
    KeepHousesLoaded = true,    -- o interior de todas as casas fica carregado (itens vão de uma casa para outra)
    LoadAllHouses   = true,     -- carrega os itens de todas as casas, para embaralhar todos
    IncludeKeys     = true,     -- as chaves também trocam de lugar
    SafeKeys        = true,     -- chave nunca vai para a mesma casa do cadeado/porta que ela abre
    RespectPhases   = false,    -- (para jogar com casas fechadas) itens de casas fechadas ficam fora
    ClosedRadius    = 2000.0,   -- itens a menos de 20 m de uma casa fechada também ficam fora
    RebuildClosedEvery = 30,    -- s para ver se alguma casa abriu
    SettlePerTick   = 12,       -- itens acomodados (gaveta/chão) por ciclo
    ScanInterval    = 1000,     -- ms entre ciclos
    FindEvery       = 3,        -- procura itens novos a cada N ciclos
    SpawnHouseAIs   = true,     -- cria as IAs de todas as casas (mude para false se o jogo travar)
    LateHouses      = { "Hideout" }, -- fim da história (museu): itens de lá ficam no lugar e nada de fora vai para lá
}

-- Itens principais (classes C++ e Blueprints)
local ITEM_CLASSES = {
    -- tesouras
    "Scissors", "BP_Scissors_C", "BP_GardenScissors_C",
    -- pé de cabra
    "BP_Crowbar_C",
    -- alavancas (cabos de alavanca que dá para pegar)
    "LeverHandle", "BP_LeverHandle_Base_C", "BP_LeverHadle_Car_C", "BP_LeverHandle_Attic_C",
    "BP_LeverHandle_CarBattery_C", "BP_LeverHandle_FlowerBook_C", "BP_LeverHandle_HourHand_C",
    "BP_LeverHandle_Lamp_C", "BP_LeverHandle_NeighborHouse_C", "BP_LeverHandle_Valve_C",
    "BP_LeverHandle_TrainPuzzle_C", "BP_TaxidermistLeverHandle_C",
    "BP_TreehouseRobot_LeverHandle_ArmLeft_C", "BP_TreehouseRobot_LeverHandle_ArmRight_C",
    -- câmeras
    "PhotoCamera", "BP_PhotoCamera_C", "BP_Camera_C",
    -- troféus
    "BP_BaseTrophy_C", "BP_Trophy_1_C", "BP_Trophy_2_C", "BP_Trophy_3_C", "BP_Trophy_4_C", "BP_Trophy_5_C",
    -- extintores
    "Extinguisher", "BP_Extinguisher_C", "BP_Extinguisher_Hideout_C",
    -- chaves
    "DoorKey", "BP_BakerBook_Key_C", "BP_BakerFridge_Key_C", "BP_Bakery_Fridge_Key_C", "BP_Barn_Key_C",
    "BP_Basement_Key_C", "BP_Basement_Key1_C", "BP_Basement_Key2_C", "BP_Basement_Key3_C",
    "BP_CatPuzzleKey_C", "BP_HideoutAtticCage_Key_C", "BP_HideoutGarage_Key_C", "BP_HideoutKitchen_Key_C",
    "BP_Hideout_Bossfight_Key_C", "BP_Hideout_Cabinet_Key_C", "BP_Hideout_Hall_Key_C",
    "BP_Hideout_HiddenRoom_Key_C", "BP_Hideout_MainHall_Key_C", "BP_Jukebox_Key_C", "BP_MasterKey_C",
    "BP_NeighborBasement_Key_C", "BP_PoliceCar_Keys_C", "BP_TaxidermistBox_Key_C",
    -- bonecos do Aaron, Mya e Neighbor
    "BP_BaseDoll_C", "BP_AaronDoll_C", "BP_MiaDoll_C", "BP_NeighborDoll_C",
    -- pedaços de foto
    "BP_FramedPhotoPiece_Base_C", "BP_FramedPhotoPiece_1_C", "BP_FramedPhotoPiece_2_C",
    "BP_FramedPhotoPiece_3_C", "BP_FramedPhotoPiece_4_C", "BP_FramedPhotoPiece_5_C",
}

-- Classes que não são itens soltos (ex.: câmera já instalada)
local EXCLUDE_CLASS_WORDS = { "hook", "preplaced", "surveillance", "drone", "storagespace", "keylocker" }

-- Se o item estiver preso num destes, ele já está encaixado num puzzle: não mexe
local PUZZLE_PARENT_WORDS = { "mount", "lever", "puzzle", "robot", "frame", "stand", "socket", "holder", "lock", "pedestal", "slot", "machine" }
-- ========================================================

local TAG = "[HiddenItemsMod] "
local function V(x, y, z) return { X = x, Y = y, Z = z } end
local function Log(msg) print(TAG .. msg .. "\n") end

local logged = {}
local function LogOnce(key, msg)
    if logged[key] then return end
    logged[key] = true
    Log(msg)
end

local function ItemName(a)
    local ok, n = pcall(function() return a:GetFullName() end)
    return ok and n or nil
end

local function SafeCall(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then Log("Erro: " .. tostring(err)) end
    return ok
end

local function HasWord(name, words)
    name = string.lower(name or "")
    for _, w in ipairs(words) do
        if name:find(w, 1, true) then return true end
    end
    return false
end

-- ===================== ARQUIVO DO EMBARALHAMENTO =====================
local function ModDir()
    local src = debug.getinfo(1, "S").source or ""
    src = src:gsub("^@", "")
    local dir = src:match("^(.*[/\\])Scripts[/\\][^/\\]*$")
    return dir or "ue4ss/Mods/HiddenItemsMod/"
end

local STATE_FILE = ModDir() .. "randomizer2.txt"
-- O arquivo da versão anterior ficou bagunçado (itens mudavam de nome ao entrar numa gaveta de
-- outra casa e eram sorteados de novo): fica guardado como randomizer_antigo.txt e não é usado.
do
    local old = ModDir() .. "randomizer.txt"
    local f = io.open(old, "r")
    if f then
        f:close()
        os.remove(ModDir() .. "randomizer_antigo.txt")
        os.rename(old, ModDir() .. "randomizer_antigo.txt")
        Log("Embaralhamento antigo descartado (estava baguncado). Comecando do zero.")
    end
end
local spots = {}   -- [item] = lugar original { x, y, z, yaw, level, parent, place, cls, code, key, pb, rx, ry, rz, ryaw }
local assign = {}  -- [item] = { dest = item dono do lugar, mode = "move" / "copy" }
local taken = {}   -- [item] = { hideOrig } itens que você já pegou (o mod não mexe mais neles)
local alias = {}   -- [nome atual] = item: nome que o jogo deu ao item quando ele passou para outra parte do mapa
local savedExtra = {} -- [nome atual] = true: item repetido (criado pelo jogo) que o mod escondeu
local spotsDirty = false

local function Split(line)
    local parts = {}
    for p in (line .. "|"):gmatch("(.-)|") do table.insert(parts, p) end
    return parts
end

local function NilIfEmpty(s)
    if s == nil or s == "" then return nil end
    return s
end

local function LoadState()
    local f = io.open(STATE_FILE, "r")
    if not f then return end
    for line in f:lines() do
        local p = Split(line)
        if p[1] == "S" and p[2] and tonumber(p[3]) then
            spots[p[2]] = {
                x = tonumber(p[3]), y = tonumber(p[4]), z = tonumber(p[5]), yaw = tonumber(p[6]) or 0,
                level = p[7] or "", parent = NilIfEmpty(p[8]), place = NilIfEmpty(p[9]),
                cls = NilIfEmpty(p[10]), code = NilIfEmpty(p[11]), key = p[12] == "1",
                pb = tonumber(p[13]), rx = tonumber(p[14]), ry = tonumber(p[15]), rz = tonumber(p[16]),
                ryaw = tonumber(p[17]), mb = tonumber(p[18]),
            }
            local sp = spots[p[2]]
            if not (sp.rx and sp.ry and sp.rz) then sp.rx, sp.ry, sp.rz, sp.ryaw = nil, nil, nil, nil end
        elseif p[1] == "A" and p[2] and NilIfEmpty(p[3]) then
            assign[p[2]] = { dest = p[3], mode = (p[4] == "copy") and "copy" or "move" }
        elseif p[1] == "T" and p[2] then
            taken[p[2]] = { hideOrig = p[3] == "H" }
        elseif p[1] == "N" and NilIfEmpty(p[2]) and NilIfEmpty(p[3]) then
            alias[p[2]] = p[3]
        elseif p[1] == "X" and NilIfEmpty(p[2]) then
            savedExtra[p[2]] = true
        end
    end
    f:close()
end

local function WriteState()
    local f = io.open(STATE_FILE, "w")
    if not f then Log("Nao consegui salvar em " .. STATE_FILE) return end
    f:write("# HiddenItemsMod - embaralhamento dos itens. Apague este arquivo (ou use Ctrl+F2) para embaralhar de novo.\n")
    f:write("# S = lugar original de um item | A = item vai para o lugar de outro item | T = item ja pego\n")
    f:write("# N = nome novo que o jogo deu a um item | X = item repetido (criado pelo jogo) escondido pelo mod\n")
    local function num(v) return v and string.format("%.3f", v) or "" end
    for name, s in pairs(spots) do
        f:write(string.format("S|%s|%.2f|%.2f|%.2f|%.2f|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s\n", name, s.x, s.y, s.z, s.yaw or 0,
            s.level or "", s.parent or "", s.place or "", s.cls or "", s.code or "", s.key and "1" or "0",
            num(s.pb), num(s.rx), num(s.ry), num(s.rz), num(s.ryaw), num(s.mb)))
    end
    for name, a in pairs(assign) do
        f:write(string.format("A|%s|%s|%s\n", name, a.dest, a.mode or "move"))
    end
    for name, t in pairs(taken) do
        f:write(string.format("T|%s|%s\n", name, t.hideOrig and "H" or ""))
    end
    for cur, name in pairs(alias) do
        f:write(string.format("N|%s|%s\n", cur, name))
    end
    for cur in pairs(savedExtra) do
        f:write(string.format("X|%s\n", cur))
    end
    f:close()
end

LoadState()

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

-- ===================== PROCURAS NO JOGO (GUARDADAS) =====================
-- FindAllOf passa por TODOS os objetos do jogo (centenas de milhares): cada procura custa caro. O
-- resultado fica guardado por um tempo (o que não muda no mapa: portas, cadeados, pontos de nascimento...);
-- o tempo varia um pouco para as procuras não caírem todas no mesmo quadro.
local scanCache = {}
local function CachedFind(cls, ttl)
    local now = os.clock()
    local c = scanCache[cls]
    if c and now < c.till then return c.list end
    local list = {}
    for _, o in ipairs(FindAllOf(cls) or {}) do table.insert(list, o) end
    ttl = ttl or 20
    scanCache[cls] = { list = list, till = now + ttl * (0.85 + math.random() * 0.3) }
    return list
end

-- Atores no inventário / na mão do jogador (conjunto de endereços + lista)
local function InventoryAddresses(pawn)
    local set, list = {}, {}
    pcall(function()
        local inv = pawn.InventoryComponent
        local h = inv.HoldingActor.Actor
        if h and h:IsValid() then set[h:GetAddress()] = true table.insert(list, h) end
        local items = inv.m_Items
        for i = 1, items:GetArrayNum() do
            local a = items[i].Actor
            if a and a:IsValid() and not set[a:GetAddress()] then
                set[a:GetAddress()] = true
                table.insert(list, a)
            end
        end
    end)
    return set, list
end

-- ===================== DESTRANCAR PORTAS DE FASE =====================
-- Mantém trancadas as portas com tranca do jogador (cadeado, trinco, tábuas, senha, alavanca,
-- item necessário). Destranca só as que o jogo trancou por script (liberadas ao passar de fase).
local PuzzleLock, BlockersOf -- definidas mais abaixo (usam coisas declaradas depois)
local checkedDoors = {}
local doorReport = {}
local REPORT_FILE = ModDir() .. "door_report.txt"

local function ShortName(path)
    path = tostring(path or "")
    return path:match("([^%.:]+)$") or path
end

local function SoftRefName(sp)
    local tries = {
        function() return sp:ToString() end,
        function() return sp:Get():GetFullName() end,
        function() return sp.ObjectID.SubPathString:ToString() end,
    }
    for _, t in ipairs(tries) do
        local ok, s = pcall(t)
        if ok and type(s) == "string" and s ~= "" and s ~= "None" then return s end
    end
    return nil
end

-- Portas ligadas a senha, alavanca, botão... e portas com cadeado
local function PlayerLockIndex()
    local names, addrs, n = {}, {}, 0
    for _, ctrl in ipairs(CachedFind("BaseActorController", 30)) do
        if ctrl:IsValid() then
            pcall(function()
                local arr = ctrl.ControlledObjects
                for i = 1, arr:GetArrayNum() do
                    local s = SoftRefName(arr[i])
                    if s then names[ShortName(s)] = true n = n + 1 end
                end
            end)
        end
    end
    for _, lock in ipairs(CachedFind("BaseLock", 20)) do
        if lock:IsValid() then
            pcall(function()
                local t = lock.m_pLockingActor
                if t and t:IsValid() then addrs[t:GetAddress()] = true end
            end)
        end
    end
    return names, addrs, n
end

local function WriteDoorReport()
    local f = io.open(REPORT_FILE, "w")
    if not f then return end
    f:write("# HiddenItemsMod - portas: o que o mod fez com cada uma\n")
    local list = {}
    for _, line in pairs(doorReport) do table.insert(list, line) end
    table.sort(list)
    for _, line in ipairs(list) do f:write(line .. "\n") end
    f:close()
end

local function UnlockProgressDoors(pawn)
    local doors = CachedFind("BaseDoor", 30)
    local pending = {}
    for _, door in ipairs(doors) do
        if door:IsValid() and not checkedDoors[door:GetAddress()] then table.insert(pending, door) end
    end
    if #pending == 0 then return 0, 0 end

    local ctrlNames, lockAddrs, ctrlRefs = PlayerLockIndex()
    LogOnce("ctrl", "Referencias de controladores lidas: " .. ctrlRefs)
    local unlocked, kept = 0, 0

    for _, door in ipairs(pending) do
        local addr = door:GetAddress()
        checkedDoors[addr] = true
        local name = ItemName(door) or "?"

        local locked = false
        pcall(function() locked = door.bIsLocked == true end)

        local reasons = {}
        pcall(function()
            local bc = door.BlockComponent
            if bc and bc:IsValid() and bc:IsBlocking() then table.insert(reasons, "bloqueio") end
        end)
        if lockAddrs[addr] then table.insert(reasons, "cadeado") end
        pcall(function()
            if ctrlNames[door:GetFName():ToString()] then table.insert(reasons, "controlador") end
        end)
        pcall(function()
            local eq = door:GetEquipmentToOpenDoor(pawn)
            if eq and type(eq) == "userdata" and eq:IsValid() then table.insert(reasons, "item") end
        end)
        local task = ""
        pcall(function()
            local t = door.AvailableAfterProgressTask:ToString()
            if t ~= "None" then task = " tarefa=" .. t end
        end)

        local action
        if not locked then
            action = "livre"
        elseif #reasons > 0 then
            action = "MANTIDA (" .. table.concat(reasons, ",") .. ")"
            kept = kept + 1
            local _, _, desc = BlockersOf(door)
            if desc and desc ~= "" then task = task .. " | prendendo: " .. desc end
        else
            pcall(function() door:SetLock(false) end)
            action = "DESTRANCADA (fase)"
            unlocked = unlocked + 1
        end
        doorReport[addr] = action .. " | " .. name .. task
    end

    WriteDoorReport()
    return unlocked, kept
end

-- ===================== EMBARALHAMENTO (TROCA DE LUGARES) =====================
-- Cada item vai para o lugar ORIGINAL de outro item. Itens guardados em gavetas/armários entram
-- pelo próprio sistema do jogo. Itens de uma casa que vão para outra parte do mapa viram uma
-- cópia no mapa principal (o original some); a cópia de uma chave leva o mesmo código.
local persistentLevel = nil
local closedSet, closedPts, lastClosedBuild, lastClosedLog = {}, {}, -1000, nil
local visibleLevels = {}
local handled, handledBy = {}, {}   -- [endereço] = true / [item] = endereço (já aplicados nesta fase)
local copies, copyAddrs = {}, {}    -- [item] = cópia / [endereço da cópia] = item
local applied, settled = {}, {}     -- [item] = ator no lugar novo / [item] = já acomodado (gaveta, chão)
local hiddenByUs = {}               -- [endereço] = true (original escondido pelo mod)
local takenAddr = {}                -- [endereço] = true: você já pegou (vale mesmo se o jogo mudar o nome do item)
local frozen = {}                   -- [endereço] = { actor, comps, picked } física desligada pelo mod
local spawnBroken = false
local traceBudget = 0
local PLACE_CLASS, MOUNT_CLASS, KEY_CLASS = nil, nil, nil

local function Addr(o)
    local ok, a = pcall(function() return o:GetAddress() end)
    return ok and a or nil
end

local function Dist2D(a, b)
    local dx, dy = a.X - b.X, a.Y - b.Y
    return math.sqrt(dx * dx + dy * dy)
end

local function ShortItem(name)
    return (name or ""):match("([^%.]+)$") or tostring(name)
end

-- "Classe /Game/.../InteractiveObjects_Barn_New.InteractiveObjects_Barn_New:PersistentLevel.Ator"
local function LevelOfName(fullName)
    return (fullName or ""):match("/([^/%.%s]+)%.[^/%s]*:PersistentLevel")
end

-- Caminho do objeto (sem o nome da classe), para achar de novo com StaticFindObject
local function PathOf(obj)
    local ok, n = pcall(function() return obj:GetFullName() end)
    if ok and n then return n:match("^%S+%s+(.+)$") end
    return nil
end

-- Atores criados durante o jogo (cópias) têm nomes como BP_X_C_2147482647
local function IsRuntimeName(name)
    return (name or ""):match("_214%d%d%d%d%d%d%d$") ~= nil
end

-- Quando você pega um item, o jogo passa ele para o mapa principal (o nome muda). A partir daí o mod
-- não mexe mais nele (antes, um item sendo pego podia voltar para a gaveta).
local function WithPlayer(a, key)
    if not persistentLevel or not key then return false end
    local s = spots[key]
    if not s or s.level == persistentLevel then return false end
    local cur = ItemName(a)
    if IsRuntimeName(cur) then return false end
    return LevelOfName(cur) == persistentLevel
end

-- ---------- partes do mapa ----------
local currentWorld = nil -- endereço do mundo onde você está

local levelCache = { list = nil, world = nil, till = 0 }
local function StreamingLevels()
    local now = os.clock()
    if levelCache.list and levelCache.world == currentWorld and now < levelCache.till then return levelCache.list end
    local list = {}
    for _, ls in ipairs(FindAllOf("LevelStreaming") or {}) do
        local mine = ls:IsValid()
        if mine and currentWorld then
            local outer
            pcall(function() outer = ls:GetOuter() end)
            mine = outer ~= nil and Addr(outer) == currentWorld
        end
        if mine then
            local pkg = ""
            pcall(function() pkg = ls:GetWorldAssetPackageFName():ToString() end)
            local short = pkg:match("([^/]+)$")
            if short then table.insert(list, { ls = ls, name = short }) end
        end
    end
    levelCache.list, levelCache.world, levelCache.till = list, currentWorld, now + 60
    return list
end

local levelWatch = { sig = nil, changed = false }
local function RefreshVisibleLevels()
    local set, names = {}, {}
    for _, e in ipairs(StreamingLevels()) do
        local vis = false
        pcall(function() vis = e.ls:IsLevelVisible() == true end)
        if vis then set[e.name] = true table.insert(names, e.name) end
    end
    visibleLevels = set
    table.sort(names)
    local sig = table.concat(names, "|")
    if levelWatch.sig and sig ~= levelWatch.sig then
        scanCache = {}
        levelWatch.changed = true
    end
    levelWatch.sig = sig
end

local function LevelVisible(lv)
    if not lv or lv == "" or lv == persistentLevel then return true end
    return visibleLevels[lv] == true
end

-- Carrega (sem mostrar) as partes do mapa com itens das casas, para embaralhar TODOS os itens
local forcedLevels = {}
local function ForceLoadItemLevels()
    if not Config.LoadAllHouses then return end
    local n = 0
    for _, e in ipairs(StreamingLevels()) do
        if e.name:find("InteractiveObjects_", 1, true) and not forcedLevels[e.name] then
            forcedLevels[e.name] = true
            local loaded = false
            pcall(function() loaded = e.ls:IsLevelLoaded() end)
            if not loaded then
                pcall(function() e.ls:SetShouldBeLoaded(true) end)
                if Config.KeepHousesLoaded then pcall(function() e.ls:SetShouldBeVisible(true) end) end
                n = n + 1
            end
        end
    end
    if n > 0 then Log(string.format("Carregando %d partes do mapa para achar os itens das casas", n)) end
end

-- ---------- todas as casas abertas ----------
-- Cada casa tem os cenários da história: ProgressionProps_<casa>_Closed (tábuas, cercas, fitas)
-- e ProgressionProps_<casa>_Open. O mod deixa só o "aberto". Os caminhos de dia/noite seguem a hora.
-- O interior das casas (objetos, móveis, paredes, luzes) fica sempre carregado.
local HOUSE_CONTENT = { "InteractiveObjects_", "InteriorProps_", "ExteriorProps_", "MainGeometry_",
    "Lighting_", "Particles_", "Decals_", "SoundVolumes_" }
local houseLog = nil

local hourSky, hourSkyAt = nil, -100
local function GameHourNow()
    local h
    pcall(function()
        local txt = ModRef:GetSharedVariable("HN2_Clock")
        if type(txt) == "string" then
            local hh = txt:match("(%d+):")
            if hh then h = tonumber(hh) end
        end
    end)
    if h then return h end
    if not (hourSky and hourSky:IsValid()) then
        if os.clock() - hourSkyAt < 30 then return 12 end
        hourSkyAt, hourSky = os.clock(), nil
        for _, sky in ipairs(FindAllOf("UltraDynamicSky") or {}) do
            if sky:IsValid() then hourSky = sky break end
        end
        if not hourSky then return 12 end
    end
    pcall(function()
        local ts = hourSky.m_pGameTimeSubsystem
        if ts and ts:IsValid() then
            local out = {}
            ts:GetCurrentTime(out)
            h = out.Hours
        end
    end)
    return h or 12
end

local function LevelTarget(name, night)
    if Config.OpenAllHouses then
        if name:match("^ProgressionProps_.+_Closed$") then return false end
        if name:match("^ProgressionProps_.+_Open$") then return true end
        if name:match("^ProgressionProps_.+_Pathway_Day$") then return not night end
        if name:match("^ProgressionProps_.+_Pathway_Night$") then return night end
    end
    if Config.SpawnHouseAIs and name:sub(1, 3) == "AI_" and not HasWord(name, { "forest", "guest" }) then return true end
    if Config.KeepHousesLoaded then
        for _, pre in ipairs(HOUSE_CONTENT) do
            if name:sub(1, #pre) == pre then return true end
        end
    end
    return nil -- o jogo decide (ex.: luta final do Hideout)
end

-- O que fecha uma casa (tábuas, cercas, fitas, paredes invisíveis, portas bloqueadas) fica invisível e
-- deixa de bloquear, MAS continua no mundo. Tirar a parte "fechado" do mapa fazia o jogo travar
-- (a tela portátil de câmeras ficava apontando para coisas que sumiram). Câmeras não são tocadas.
local closedDone = {} -- [endereço do nível] = true
local closedActors = {} -- [endereço] = ator escondido pelo mod (o mod confere de tempos em tempos)

-- Tira a colisão de todas as peças do ator. Peças "instanciadas" (várias cópias da mesma malha, comuns
-- em cercas e portões) não obedecem ao "sem colisão": as cópias delas são apagadas.
local KillCollision
do
    local primClass = nil
    KillCollision = function(a)
        pcall(function()
            if not (primClass and primClass:IsValid()) then
                primClass = StaticFindObject("/Script/Engine.PrimitiveComponent")
            end
            local comps = a:K2_GetComponentsByClass(primClass)
            for i = 1, comps:GetArrayNum() do
                local c = comps[i]
                if c and c:IsValid() then
                    local cname = ""
                    pcall(function() cname = c:GetClass():GetFName():ToString() end)
                    if cname:find("InstancedStaticMesh", 1, true) then
                        pcall(function() c:ClearInstances() end)
                    else
                        pcall(function() c:SetCollisionEnabled(0) end)
                    end
                end
            end
        end)
    end
end
-- Cadeado de verdade: abre com uma chave que existe no mapa e tranca uma porta/móvel que não é "da
-- fase". Fica à vista e funcionando mesmo numa parte "fechado" (antes o mod escondia o cadeado e a
-- porta continuava trancada sem nenhum cadeado à vista).
do
    local lockClass, codesAt, known = nil, -100, {}
    local function StoryLevel(lv)
        return lv ~= nil and (lv:match("^ProgressionProps_.+_Closed$") ~= nil or lv:match("^BlockingVolumes_") ~= nil)
    end
    PuzzleLock = function(a)
        local yes = false
        pcall(function()
            if not (lockClass and lockClass:IsValid()) then lockClass = StaticFindObject("/Script/HelloNeighbor2.BaseLock") end
            if not (lockClass and lockClass:IsValid() and a:IsA(lockClass)) then return end
            local now = os.clock()
            if now - codesAt > 30 then
                codesAt, known = now, {}
                for _, sp in pairs(spots) do
                    if sp.key and sp.code then known[sp.code] = true end
                end
                for _, k in ipairs(FindAllOf("DoorKey") or {}) do
                    pcall(function()
                        local c = k.Code:ToString()
                        if c and c ~= "" and c ~= "None" then known[c] = true end
                    end)
                end
            end
            local has = false
            local arr = a.m_Codes
            for i = 1, arr:GetArrayNum() do
                if known[arr[i]:ToString()] then has = true end
            end
            if not has then return end
            local t = a.m_pLockingActor
            if t and t:IsValid() then
                yes = not StoryLevel(LevelOfName(ItemName(t)))
            else
                yes = true
            end
        end)
        return yes
    end
end

local CAMERA_CLASS = nil
local SKIP_CLOSED_WORDS = { "worldsettings", "levelscriptactor", "navmesh", "navigation", "camera", "light", "sky", "fog", "postprocess", "sound", "audio", "akambient", "akspot", "akreverb", "akacoustic" }

local function DisableClosedProps()
    if not Config.OpenAllHouses then return 0 end
    local levels, names = {}, {}
    for _, e in ipairs(StreamingLevels()) do
        local house = e.name:match("^ProgressionProps_(.+)_Closed$") or e.name:match("^BlockingVolumes_(.+)$")
        if house then
            local lvl
            pcall(function() lvl = e.ls:GetLoadedLevel() end)
            local la = lvl and Addr(lvl)
            if la and not closedDone[la] then
                levels[e.name] = la
                house = house:gsub("_New$", "")
                local dup = false
                for _, h in ipairs(names) do if h == house then dup = true end end
                if not dup then table.insert(names, house) end
            end
        end
    end
    if #names == 0 then return 0 end
    if not (CAMERA_CLASS and CAMERA_CLASS:IsValid()) then CAMERA_CLASS = StaticFindObject("/Script/HelloNeighbor2.Camera") end
    local n, kept = 0, 0
    for _, a in ipairs(FindAllOf("Actor") or {}) do
        if a:IsValid() then
            local lv = LevelOfName(ItemName(a))
            if lv and levels[lv] then
                local skip = false
                pcall(function() skip = CAMERA_CLASS ~= nil and a:IsA(CAMERA_CLASS) == true end)
                if not skip then
                    local cname = ""
                    pcall(function() cname = a:GetClass():GetFName():ToString() end)
                    skip = HasWord(cname, SKIP_CLOSED_WORDS)
                end
                if not skip and PuzzleLock(a) then skip = true kept = kept + 1 end
                if not skip then
                    pcall(function() a:SetActorHiddenInGame(true) end)
                    pcall(function() a:SetActorEnableCollision(false) end)
                    KillCollision(a)
                    closedActors[Addr(a) or 0] = a
                    n = n + 1
                end
            end
        end
    end
    -- paredes feitas direto no nível (BSP), que não são atores
    for _, e in ipairs(StreamingLevels()) do
        if levels[e.name] then
            pcall(function()
                local mc = e.ls:GetLoadedLevel().ModelComponents
                for i = 1, mc:GetArrayNum() do
                    local c = mc[i]
                    if c and c:IsValid() then
                        pcall(function() c:SetCollisionEnabled(0) end)
                        pcall(function() c:SetVisibility(false, false) end)
                    end
                end
            end)
        end
    end
    for _, la in pairs(levels) do closedDone[la] = true end
    table.sort(names)
    Log(string.format("Casas abertas: %s (%d coisas que fechavam as casas sumiram%s)", table.concat(names, ", "), n,
        kept > 0 and string.format("; %d cadeados com chave no mapa ficaram", kept) or ""))
    return n
end

-- O que prende uma porta: lista de { a, name, level, codes, hidden, story } e um texto para o log.
-- "story" = coisa da fase (parte "fechado" / volume de bloqueio) que o mod escondeu e que não é cadeado
-- de puzzle: continuava prendendo a porta mesmo invisível.
BlockersOf = function(door)
    local list, parts = {}, {}
    local bc
    pcall(function() bc = door.BlockComponent end)
    if not (bc and bc:IsValid()) then return list, nil, "" end
    pcall(function()
        local arr = bc.m_BlockingActors
        for i = 1, arr:GetArrayNum() do
            local b = arr[i]
            if b and b:IsValid() then
                local full = ItemName(b) or "?"
                local lv = LevelOfName(full)
                local e = { a = b, name = ShortItem(full), level = lv or "?", codes = {}, hidden = false }
                pcall(function()
                    local cs = b.m_Codes
                    for j = 1, cs:GetArrayNum() do table.insert(e.codes, cs[j]:ToString()) end
                end)
                pcall(function() e.hidden = b.bHidden == true end)
                local storyLevel = lv ~= nil and (lv:match("^ProgressionProps_.+_Closed$") ~= nil or lv:match("^BlockingVolumes_") ~= nil)
                e.story = (closedActors[Addr(b) or 0] ~= nil or storyLevel) and not PuzzleLock(b)
                table.insert(list, e)
                table.insert(parts, string.format("%s[%s%s%s%s]", e.name, e.level,
                    #e.codes > 0 and ("; chave " .. table.concat(e.codes, "+")) or "",
                    e.hidden and "; escondido" or "", e.story and "; da fase" or ""))
            end
        end
    end)
    return list, bc, table.concat(parts, ", ")
end

-- Partes do mapa que o mod mantém carregadas e que o jogo tirou (troca de capítulo / da casa)
local levelWatch = { seen = {}, yield = {} }

-- Pede ao jogo para carregar as partes das casas abertas; devolve quantas ainda estão carregando.
-- Nunca descarrega nada. Se o jogo tirar uma dessas partes (ele faz isso ao trocar o capítulo ou a
-- casa, e trava o seu boneco até terminar), o mod espera 20 s antes de carregar de novo: recarregar
-- na hora fazia o jogo esperar para sempre, com você travado.
local function OpenHouses()
    if not (Config.OpenAllHouses or Config.KeepHousesLoaded) then return 0 end
    local h = GameHourNow()
    local night = h >= 20 or h < 6
    local pending, now, gave = 0, os.clock(), {}
    for _, e in ipairs(StreamingLevels()) do
        if LevelTarget(e.name, night) == true then
            local loaded, visible = false, false
            pcall(function() loaded = e.ls:IsLevelLoaded() == true end)
            pcall(function() visible = e.ls:IsLevelVisible() == true end)
            if loaded and visible then
                levelWatch.seen[e.name] = true
            else
                if levelWatch.seen[e.name] and not levelWatch.yield[e.name] then
                    levelWatch.yield[e.name] = now + 20.0
                    table.insert(gave, e.name)
                end
                if levelWatch.yield[e.name] and now < levelWatch.yield[e.name] then
                    -- o jogo está trocando esta parte: deixa ele terminar
                else
                    levelWatch.yield[e.name] = nil
                    levelWatch.seen[e.name] = nil
                    pcall(function() e.ls:SetShouldBeLoaded(true) end)
                    pcall(function() e.ls:SetShouldBeVisible(true) end)
                    pending = pending + 1
                end
            end
        end
    end
    if #gave > 0 then
        table.sort(gave)
        Log("O jogo esta trocando partes do mapa (" .. table.concat(gave, ", ") .. "): esperei ele terminar")
    end
    DisableClosedProps()
    return pending
end

-- Casas fechadas pela fase atual
local function ClosedHouses()
    local set = {}
    for _, e in ipairs(StreamingLevels()) do
        local h = e.name:match("^ProgressionProps_(.+)_Closed$")
        if h then
            local on = false
            pcall(function() on = e.ls:IsLevelLoaded() end)
            if not on then pcall(function() on = e.ls:ShouldBeLoaded() end) end
            if on then set[h] = true end
        end
    end
    return set
end

local function IsClosedLevel(lv)
    if not Config.RespectPhases or not lv then return false end
    if lv:find("_Closed", 1, true) then return true end
    for h in pairs(closedSet) do
        if lv:find(h, 1, true) then return true end
    end
    return false
end

local function InClosed(x, y)
    if not Config.RespectPhases then return false end
    local r2 = Config.ClosedRadius * Config.ClosedRadius
    for _, p in ipairs(closedPts) do
        local dx, dy = p.X - x, p.Y - y
        if dx * dx + dy * dy < r2 then return true end
    end
    return false
end

-- ---------- posição no mundo (também de itens em partes carregadas mas não mostradas) ----------
local function RotM(r)
    local p, y, ro = math.rad(r.Pitch or 0), math.rad(r.Yaw or 0), math.rad(r.Roll or 0)
    local SP, CP, SY, CY, SR, CR = math.sin(p), math.cos(p), math.sin(y), math.cos(y), math.sin(ro), math.cos(ro)
    return {
        { CP * CY, CP * SY, SP },
        { SR * SP * CY - CR * SY, SR * SP * SY + CR * CY, -SR * CP },
        { -(CR * SP * CY + SR * SY), CY * SR - CR * SP * SY, CR * CP },
    }
end

local function MulVec(M, v)
    return {
        v[1] * M[1][1] + v[2] * M[2][1] + v[3] * M[3][1],
        v[1] * M[1][2] + v[2] * M[2][2] + v[3] * M[3][2],
        v[1] * M[1][3] + v[2] * M[2][3] + v[3] * M[3][3],
    }
end

local function CompLocal(c)
    local l, r, s = { 0, 0, 0 }, { Pitch = 0, Yaw = 0, Roll = 0 }, { 1, 1, 1 }
    pcall(function() local v = c.RelativeLocation l = { v.X, v.Y, v.Z } end)
    pcall(function() local v = c.RelativeRotation r = { Pitch = v.Pitch, Yaw = v.Yaw, Roll = v.Roll } end)
    pcall(function() local v = c.RelativeScale3D s = { v.X, v.Y, v.Z } end)
    return l, RotM(r), s
end

-- Junta as posições relativas de cada coisa em que o item está preso (gaveta -> armário -> ...)
local function ChainTransform(a)
    local comp
    pcall(function() comp = a.RootComponent end)
    if not (comp and comp:IsValid()) then return nil end
    local loc, M = CompLocal(comp)
    local parent
    pcall(function() parent = comp.AttachParent end)
    local guard = 0
    while parent and parent:IsValid() and guard < 16 do
        local pl, PM, ps = CompLocal(parent)
        local w = MulVec(PM, { loc[1] * ps[1], loc[2] * ps[2], loc[3] * ps[3] })
        loc = { pl[1] + w[1], pl[2] + w[2], pl[3] + w[3] }
        M = { MulVec(PM, M[1]), MulVec(PM, M[2]), MulVec(PM, M[3]) }
        local nxt
        pcall(function() nxt = parent.AttachParent end)
        parent, guard = nxt, guard + 1
    end
    return { loc = V(loc[1], loc[2], loc[3]), yaw = math.deg(math.atan(M[1][2], M[1][1])) }
end

local function WorldTransform(a, name)
    if LevelVisible(LevelOfName(name or ItemName(a))) then
        local t
        pcall(function()
            local p = a:K2_GetActorLocation()
            local r = a:K2_GetActorRotation()
            t = { loc = V(p.X, p.Y, p.Z), yaw = r.Yaw }
        end)
        if t and (t.loc.X ~= 0 or t.loc.Y ~= 0 or t.loc.Z ~= 0) then return t end
    end
    return ChainTransform(a)
end

local function RefreshClosed(items)
    if not Config.RespectPhases then closedSet, closedPts = {}, {} return end
    closedSet = ClosedHouses()
    local pts = {}
    local function add(a)
        local name = ItemName(a)
        if IsClosedLevel(LevelOfName(name)) then
            local t = WorldTransform(a, name)
            if t then table.insert(pts, t.loc) end
        end
    end
    for _, d in ipairs(CachedFind("BaseDoor", 30)) do if d:IsValid() then add(d) end end
    for _, a in ipairs(items) do if a:IsValid() then add(a) end end
    closedPts = pts
    lastClosedBuild = os.clock()
    local names = {}
    for h in pairs(closedSet) do table.insert(names, h) end
    table.sort(names)
    local txt = table.concat(names, ", ")
    if txt ~= lastClosedLog then
        lastClosedLog = txt
        Log("Casas fechadas pela fase (os itens delas entram quando abrirem): " .. (txt ~= "" and txt or "nenhuma"))
    end
end

-- ---------- raios (line trace) ----------
local KSL = nil
local traceMode = nil -- 1 = tabela vazia, 2 = lista do jogador, false = não funciona
local function Trace(pawn, from, to)
    if traceMode == false then return nil end
    if not (KSL and KSL:IsValid()) then KSL = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary") end
    if not (KSL and KSL:IsValid()) then return nil end
    traceBudget = traceBudget - 1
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
            if ok then traceMode = 2 else
                traceMode = false
                Log("Raios de chao nao funcionam: " .. tostring(res))
                return nil
            end
        end
    end
    if not ok or not res then return nil end
    local p
    pcall(function() local q = hit.ImpactPoint; p = V(q.X, q.Y, q.Z) end)
    if not p then pcall(function() local q = hit.Location; p = V(q.X, q.Y, q.Z) end) end
    return p
end

-- ---------- itens ----------
local function ShouldSkipClass(a)
    local cname = ""
    pcall(function() cname = a:GetClass():GetFName():ToString() end)
    return HasWord(cname, EXCLUDE_CLASS_WORDS)
end

local function IsKey(a)
    local yes = false
    pcall(function()
        if not (KEY_CLASS and KEY_CLASS:IsValid()) then KEY_CLASS = StaticFindObject("/Script/HelloNeighbor2.DoorKey") end
        yes = a:IsA(KEY_CLASS) == true
    end)
    if yes then return true end
    local cname = ""
    pcall(function() cname = string.lower(a:GetClass():GetFName():ToString()) end)
    return cname:find("key", 1, true) ~= nil
end

-- Preso em algo: só não mexe se for um puzzle (item já instalado / encaixado)
local function CanMoveFromParent(a)
    local ok, parent = pcall(function() return a:GetAttachParentActor() end)
    if not ok or not parent or not parent:IsValid() then return true end
    local isMount = false
    pcall(function()
        if not (MOUNT_CLASS and MOUNT_CLASS:IsValid()) then
            MOUNT_CLASS = StaticFindObject("/Script/HelloNeighbor2.BaseMountActor")
        end
        isMount = parent:IsA(MOUNT_CLASS) == true
    end)
    if isMount then return false end
    local pname = ""
    pcall(function() pname = parent:GetClass():GetFName():ToString() end)
    return not HasWord(pname, PUZZLE_PARENT_WORDS)
end

local function IsHidden(a)
    local ok, h = pcall(function() return a.bHidden end)
    return ok and h == true
end

local function ClassPath(a)
    local ok, n = pcall(function() return a:GetClass():GetFullName() end)
    if ok and n then return n:match("^%S+%s+(%S+)$") end
    return nil
end

-- Cada item é reconhecido pelo nome que tinha quando o mod o viu pela primeira vez. O jogo pode
-- mudar o nome de um item (quando ele passa a pertencer a outra parte do mapa): o mod guarda o nome
-- novo (linhas N do arquivo) e continua reconhecendo o item, mesmo depois de fechar e abrir o jogo.
local seenAs = {}      -- [endereço] = { key, cls, short }
local renamedSeen = {} -- [endereço] = true (já avisado no log)
local function ShortObj(name) return (name or ""):match("([^%.:]+)$") end
local function ItemKey(a)
    local addr = Addr(a)
    local name = ItemName(a)
    if not (addr and name) then return nil end
    local cls, short = ClassPath(a), ShortObj(name)
    local e = seenAs[addr]
    -- mesmo ator (endereço, classe e nome curto iguais); o nome original de outro item é outro item
    if e and e.cls == cls and e.short == short and (e.key == name or not spots[name]) then
        if e.key ~= name then
            if alias[name] ~= e.key then
                alias[name] = e.key
                spotsDirty = true
            end
            if not renamedSeen[addr] then
                renamedSeen[addr] = true
                Log(string.format("O jogo passou %s para outra parte do mapa (%s): o mod continua reconhecendo",
                    ShortItem(e.key), tostring(LevelOfName(name))))
            end
        end
        return e.key
    end
    -- primeira vez neste ator: se o jogo já tinha mudado o nome dele antes, usa o nome original
    local key = name
    local orig = alias[name]
    if orig and orig ~= name and not spots[name] and spots[orig]
        and (spots[orig].cls == nil or spots[orig].cls == cls) then
        key = orig
    end
    seenAs[addr] = { key = key, cls = cls, short = short }
    renamedSeen[addr] = (key ~= name) or nil
    return key
end

local function AdoptIdentity(a, name, key)
    local addr = Addr(a)
    if not addr then return end
    seenAs[addr] = { key = key, cls = ClassPath(a), short = ShortObj(name) }
    renamedSeen[addr] = true
    if not spots[name] and alias[name] ~= key then
        alias[name] = key
        spotsDirty = true
    end
end

local function LoadClass(path)
    if not path then return nil end
    local c = StaticFindObject(path)
    if c and c:IsValid() then return c end
    pcall(function() LoadAsset(path) end)
    c = StaticFindObject(path)
    if c and c:IsValid() then return c end
    local asset = path:gsub("_C$", "")
    if asset ~= path then
        pcall(function() LoadAsset(asset) end)
        c = StaticFindObject(path)
        if c and c:IsValid() then return c end
    end
    return nil
end

local function GetWorld(pawn)
    local ok, w = pcall(function() return pawn:GetWorld() end)
    if ok and w and w:IsValid() then return w end
    return nil
end

-- Todos os itens principais existentes no mapa (sem repetir)
local function FindItems()
    local list, seen = {}, {}
    for _, cls in ipairs(ITEM_CLASSES) do
        for _, a in ipairs(FindAllOf(cls) or {}) do
            if a:IsValid() then
                local addr = a:GetAddress()
                if not seen[addr] then
                    seen[addr] = true
                    if not ShouldSkipClass(a) then table.insert(list, a) end
                end
            end
        end
    end
    return list
end

-- Procura de itens aos poucos: as 63 classes de uma vez travavam o jogo a cada 3 s. Agora uma classe a cada
-- 2 quadros, uma volta completa a cada 30 s; classes que só repetem itens de outra (filhas) saem das
-- próximas voltas, e classes sem nenhum item no mapa são vistas só 1 volta em 4.
local ItemScan = { i = nil, list = nil, seen = nil, result = nil, at = -1000, every = 30, frame = 0,
                   redundant = {}, empty = {}, round = 0 }
function ItemScan.Start()
    ItemScan.i, ItemScan.list, ItemScan.seen = 1, {}, {}
    ItemScan.round = ItemScan.round + 1
end
function ItemScan.Reset()
    ItemScan.i, ItemScan.list, ItemScan.seen, ItemScan.result, ItemScan.at = nil, nil, nil, nil, -1000
end
function ItemScan.Step()
    if not ItemScan.i then return end
    ItemScan.frame = ItemScan.frame + 1
    if ItemScan.frame % 2 == 1 then return end
    local cls
    while ItemScan.i <= #ITEM_CLASSES do
        local c = ITEM_CLASSES[ItemScan.i]
        if ItemScan.redundant[c] or ((ItemScan.empty[c] or 0) >= 3 and ItemScan.round % 4 ~= 0) then
            ItemScan.i = ItemScan.i + 1
        else
            cls = c
            break
        end
    end
    if cls then
        local found, new = 0, 0
        for _, a in ipairs(FindAllOf(cls) or {}) do
            if a:IsValid() then
                found = found + 1
                local addr = a:GetAddress()
                if not ItemScan.seen[addr] then
                    ItemScan.seen[addr] = true
                    new = new + 1
                    if not ShouldSkipClass(a) then table.insert(ItemScan.list, a) end
                end
            end
        end
        if found == 0 then ItemScan.empty[cls] = (ItemScan.empty[cls] or 0) + 1 else ItemScan.empty[cls] = 0 end
        if found > 0 and new == 0 then ItemScan.redundant[cls] = true end
        ItemScan.i = ItemScan.i + 1
    end
    if ItemScan.i > #ITEM_CLASSES then
        ItemScan.result, ItemScan.at, ItemScan.i = ItemScan.list, os.clock(), nil
    end
end

-- ---------- física / esconder ----------
-- Desliga a física para o item não cair se o chão daquela parte do mapa descarregar
local function FreezePhysics(a, track)
    local list = {}
    pcall(function()
        local comps = a:K2_GetComponentsByClass(StaticFindObject("/Script/Engine.PrimitiveComponent"))
        for i = 1, comps:GetArrayNum() do
            local c = comps[i]
            if c and c:IsValid() then
                local sim = false
                pcall(function() sim = c:IsSimulatingPhysics(FName("None")) end)
                if sim then
                    pcall(function() c:SetSimulatePhysics(false) end)
                    table.insert(list, c)
                end
            end
        end
    end)
    if track and #list > 0 then frozen[a:GetAddress()] = { actor = a, comps = list, picked = false } end
end

local function HideOriginal(a)
    FreezePhysics(a, false)
    pcall(function() a:SetActorHiddenInGame(true) end)
    pcall(function() a:SetActorEnableCollision(false) end)
    hiddenByUs[Addr(a)] = true
end

local function RevealOriginal(a)
    pcall(function() a:SetActorHiddenInGame(false) end)
    pcall(function() a:SetActorEnableCollision(true) end)
    hiddenByUs[Addr(a)] = nil
end

-- ---------- lugar original de cada item ----------
-- Distância entre o centro do item e a parte de baixo dele, só pelo que aparece (malhas). A medida
-- antiga incluía a esfera invisível de "pegar" que alguns itens têm (pé de cabra: 43!), e o item de
-- outro tamanho que vinha para o lugar dele ficava enterrado dentro do móvel.
local MeshPB
do
    local meshClass = nil
    MeshPB = function(a)
        local pb
        pcall(function()
            if not (KSL and KSL:IsValid()) then KSL = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary") end
            if not (meshClass and meshClass:IsValid()) then meshClass = StaticFindObject("/Script/Engine.MeshComponent") end
            local comps = a:K2_GetComponentsByClass(meshClass)
            local bottom
            for i = 1, comps:GetArrayNum() do
                local c = comps[i]
                if c and c:IsValid() then
                    local vis = true
                    pcall(function() vis = c:IsVisible() == true and not c.bHiddenInGame end)
                    if vis then
                        local o, e = {}, {}
                        local ok = pcall(function() KSL:GetComponentBounds(c, o, e, 0.0) end)
                        if not (ok and o.Z and e.Z) then
                            o, e = {}, {}
                            ok = pcall(function() KSL:GetComponentBounds(c, o, e, {}) end)
                        end
                        if ok and o.Z and e.Z then
                            local b = o.Z - e.Z
                            if not bottom or b < bottom then bottom = b end
                        end
                    end
                end
            end
            if bottom then
                local l = a:K2_GetActorLocation()
                local d = l.Z - bottom
                if d > -50 and d < 150 then pb = d end
            end
        end)
        return pb
    end
end

local function CaptureSpot(a, name)
    if spots[name] then return spots[name] end
    local t = WorldTransform(a, name)
    if not t then return nil end
    local s = {
        x = t.loc.X, y = t.loc.Y, z = t.loc.Z, yaw = t.yaw or 0,
        level = LevelOfName(name) or "", key = IsKey(a), cls = ClassPath(a),
    }
    pcall(function()
        local root = a.RootComponent
        local parent = root.AttachParent
        if parent and parent:IsValid() then
            s.parent = PathOf(parent)
            if not (PLACE_CLASS and PLACE_CLASS:IsValid()) then
                PLACE_CLASS = StaticFindObject("/Script/HelloNeighbor2.ObjectPlaceComponent")
            end
            if PLACE_CLASS and parent:IsA(PLACE_CLASS) then s.place = s.parent end
            -- posição dentro da gaveta/móvel (vale com a gaveta aberta ou fechada)
            local sock = "None"
            pcall(function() sock = root.AttachSocketName:ToString() end)
            if sock == "None" or sock == "" then
                local rl, rr = root.RelativeLocation, root.RelativeRotation
                local rx, ry, rz, ryaw = rl.X, rl.Y, rl.Z, rr.Yaw
                if rx and ry and rz then s.rx, s.ry, s.rz, s.ryaw = rx, ry, rz, ryaw or 0 end
            end
        end
    end)
    -- altura entre o centro e a parte de baixo do item (quem vier para cá fica apoiado na mesma altura)
    if LevelVisible(LevelOfName(name)) then
        pcall(function()
            local o, e = {}, {}
            a:GetActorBounds(true, o, e, false)
            if not (e.Z and e.Z > 0.5) then a:GetActorBounds(false, o, e, false) end
            if o.Z and e.Z and e.Z > 0.5 then
                local pb = s.z - (o.Z - e.Z)
                if pb > -50 and pb < 150 then s.pb = pb end
            end
        end)
        s.mb = MeshPB(a)
    end
    if s.key then pcall(function() s.code = a.Code:ToString() end) end
    spots[name] = s
    spotsDirty = true
    return s
end

local function Eligible(a, name, inv)
    if inv[Addr(a)] then return false end
    if not Config.IncludeKeys and IsKey(a) then return false end
    if IsHidden(a) then return false end
    if not CanMoveFromParent(a) then return false end
    if IsClosedLevel(LevelOfName(name)) then return false end
    return true
end

-- ---------- chaves ----------
local lockHouse = {} -- [código da chave] = casa do cadeado que ela abre

local function HouseOf(level)
    if not level or level == "" or level == persistentLevel then return "mapa" end
    local h = level:gsub("^[^_]+_", ""):gsub("_New$", "")
    return h
end

local function RefreshLocks()
    local t = {}
    for _, l in ipairs(CachedFind("BaseLock", 20)) do
        if l:IsValid() then
            local house = HouseOf(LevelOfName(ItemName(l)))
            pcall(function()
                local arr = l.m_Codes
                for i = 1, arr:GetArrayNum() do
                    local c = arr[i]:ToString()
                    if c and c ~= "" then t[c] = house end
                end
            end)
        end
    end
    lockHouse = t
end

-- A chave pode ir para o lugar 'd'? (não pode ser na casa do cadeado dela, nem na casa de onde veio)
local function KeyOK(n, d)
    local s, ds = spots[n], spots[d]
    if not (s and ds) then return true end
    local forbidden = (s.code and lockHouse[s.code]) or HouseOf(s.level)
    local dh = HouseOf(ds.level)
    return dh ~= forbidden and dh ~= HouseOf(s.level)
end

-- ---------- segurança do sorteio ----------
-- Museu (Hideout): a parte final dele só abre no fim da história (uma chave do porão do Neighbor foi
-- parar na jaula do sótão do museu). Os itens de lá ficam no lugar e nada de fora vai para lá.
-- Chave também não vai para dentro de móvel trancado por cadeado nem de móvel de puzzle.
local Safe = { repaired = false, lockedAt = -100, lockedSet = {},
    puzzleWords = { "triggerable", "cashregister", "stuffedbear", "glassbookcase", "safe", "cage", "puzzle" } }

function Safe.IsLate(name)
    local sp = spots[name]
    if not sp then return false end
    local h = HouseOf(sp.level)
    for _, w in ipairs(Config.LateHouses or {}) do
        if h == w or h:sub(1, #w + 1) == w .. "_" then return true end
    end
    return false
end

-- O que cada cadeado ainda fechado tranca (porta, gaveta, armário...)
function Safe.RefreshLocked(force)
    local now = os.clock()
    if not force and now - Safe.lockedAt < 20 then return end
    Safe.lockedAt = now
    local set = {}
    for _, l in ipairs(CachedFind("BaseLock", 20)) do
        if l:IsValid() then
            pcall(function()
                local st = 0
                pcall(function() st = tonumber(l.m_eState) or 0 end)
                local t = l.m_pLockingActor
                if st == 0 and t and t:IsValid() then set[Addr(t) or 0] = true end
            end)
        end
    end
    Safe.lockedSet = set
end

-- O lugar está dentro de um móvel trancado (ou de puzzle)?
function Safe.InLockedStorage(d)
    local sp = spots[d]
    if not (sp and sp.parent) then return false end
    if HasWord(sp.parent:match("PersistentLevel%.(.+)$") or sp.parent, Safe.puzzleWords) then return true end
    local inside = false
    pcall(function()
        local c = StaticFindObject(sp.parent)
        if not (c and c:IsValid()) then return end
        local a = c:GetOwner()
        for _ = 1, 4 do
            if not (a and a:IsValid()) then break end
            if Safe.lockedSet[Addr(a) or 0] then inside = true break end
            a = a:GetAttachParentActor()
        end
    end)
    return inside
end

-- ---------- sorteio ----------
local function OpenSpot(n)
    local s = spots[n]
    return s ~= nil and s.level == persistentLevel
end

local function ModeFor(name, dest)
    if Config.KeepHousesLoaded then return "move" end
    local lv, dl = spots[name].level, spots[dest].level
    if lv == persistentLevel or lv == dl then return "move" end
    return "copy"
end

local function SetAssign(name, dest)
    assign[name] = { dest = dest, mode = ModeFor(name, dest) }
end

local function Shuffled(t)
    local c = {}
    for i, v in ipairs(t) do c[i] = v end
    for i = #c, 2, -1 do
        local j = math.random(i)
        c[i], c[j] = c[j], c[i]
    end
    return c
end

-- Desfaz o que já foi aplicado de um item (para ele ir para um lugar novo)
local function IsCameraActor(a)
    local yes = false
    pcall(function()
        if not (CAMERA_CLASS and CAMERA_CLASS:IsValid()) then CAMERA_CLASS = StaticFindObject("/Script/HelloNeighbor2.Camera") end
        yes = CAMERA_CLASS ~= nil and a:IsA(CAMERA_CLASS) == true
    end)
    return yes
end

local function Redo(name)
    local c = copies[name]
    if c and c:IsValid() and not IsCameraActor(c) then pcall(function() c:K2_DestroyActor() end) end
    if c then copyAddrs[Addr(c) or 0] = nil end
    copies[name], applied[name], settled[name] = nil, nil, nil
    local addr = handledBy[name]
    if addr then handled[addr] = nil handledBy[name] = nil end
end

-- Sorteia os lugares dos itens novos. Na primeira vez embaralha todos; depois (uma casa abriu),
-- os itens novos se misturam com a mesma quantidade de itens já embaralhados que você ainda não
-- pegou. Chaves primeiro, e só em lugares do mapa aberto. Ninguém fica no próprio lugar se der.
local function AssignNew(new)
    local group, pool = {}, {}
    for _, n in ipairs(new) do
        table.insert(group, n)
        table.insert(pool, n)
    end
    local olds = {}
    for other, a in pairs(assign) do
        if not taken[other] and spots[other] and spots[a.dest] and not Safe.IsLate(other) and not Safe.IsLate(a.dest) then
            table.insert(olds, other)
        end
    end
    olds = Shuffled(olds)
    for i = 1, math.min(#olds, #new) do
        local o = olds[i]
        table.insert(group, o)
        table.insert(pool, assign[o].dest)
        Redo(o)
    end
    local keys, others = {}, {}
    for _, n in ipairs(group) do
        if Config.SafeKeys and spots[n].key then table.insert(keys, n) else table.insert(others, n) end
    end
    local order = Shuffled(keys)
    for _, n in ipairs(Shuffled(others)) do table.insert(order, n) end
    local free = {}
    for _, d in ipairs(pool) do free[d] = true end
    Safe.RefreshLocked(true)
    local lockedSpot = {}
    for d in pairs(free) do lockedSpot[d] = Safe.InLockedStorage(d) end
    for _, n in ipairs(order) do
        local isKey = Config.SafeKeys and spots[n].key
        local myHouse = HouseOf(spots[n].level)
        local choices = {}
        -- 1: outra casa (e regra da chave)  2: qualquer lugar menos o próprio (e regra da chave)
        -- 3: qualquer lugar menos o próprio  4: qualquer um
        for pass = 1, 4 do
            for d in pairs(free) do
                local keyOk = not isKey or pass >= 3
                    or (not lockedSpot[d] and ((Config.OpenAllHouses and KeyOK(n, d)) or (not Config.OpenAllHouses and OpenSpot(d))))
                local ok = keyOk and (d ~= n or pass == 4)
                if ok and pass == 1 then ok = HouseOf(spots[d].level) ~= myHouse end
                if ok then table.insert(choices, d) end
            end
            if #choices > 0 then break end
        end
        local d = choices[math.random(#choices)]
        free[d] = nil
        SetAssign(n, d)
    end
    return #group
end

-- ---------- colocar no lugar ----------
-- O mod NÃO chama o sistema de gavetas do jogo (SetNewObject/RemoveCurrentObject): ele fazia o item
-- passar a pertencer à outra casa e o jogo travava ao tentar devolvê-lo depois. O item só é posto
-- no lugar e preso na gaveta/móvel (sai junto quando a gaveta abre).

-- Onde fica o lugar agora, no mundo (segue a gaveta/móvel, aberta ou fechada)
local function SpotWorld(s)
    if s.parent and s.rx then
        local p = StaticFindObject(s.parent)
        if p and p:IsValid() then
            local w
            pcall(function()
                local pl = p:K2_GetComponentLocation()
                local pr = p:K2_GetComponentRotation()
                local sx, sy, sz = 1.0, 1.0, 1.0
                pcall(function()
                    local q = p:K2_GetComponentScale()
                    if q.X and q.Y and q.Z then sx, sy, sz = q.X, q.Y, q.Z end
                end)
                local v = MulVec(RotM({ Pitch = pr.Pitch, Yaw = pr.Yaw, Roll = pr.Roll }), { s.rx * sx, s.ry * sy, s.rz * sz })
                w = { x = pl.X + v[1], y = pl.Y + v[2], z = pl.Z + v[3], yaw = (pr.Yaw or 0) + (s.ryaw or 0) }
            end)
            if w and w.x == w.x and w.y == w.y and w.z == w.z then return w, p end
        end
    end
    return { x = s.x, y = s.y, z = s.z, yaw = s.yaw or 0 }, nil
end

-- Põe o ator no ponto do lugar de 'dest' (a acomodação fina vem depois, em Settle)
local function PutAt(a, name, dest, isOriginal)
    local s = spots[dest]
    if not s then return end
    FreezePhysics(a, true)
    pcall(function() a:K2_DetachFromActor(1, 1, 1) end)
    local w = SpotWorld(s)
    pcall(function() a:K2_SetActorRotation({ Pitch = 0.0, Yaw = w.yaw, Roll = 0.0 }, true) end)
    pcall(function() a:K2_SetActorLocation(V(w.x, w.y, w.z + 2.0), false, {}, true) end)
end

local function BottomOffset(a)
    local off = 2.0
    pcall(function()
        local o, e = {}, {}
        a:GetActorBounds(true, o, e, false)
        if not (e.Z and e.Z > 0.5) then a:GetActorBounds(false, o, e, false) end
        if o.Z and e.Z then
            local l = a:K2_GetActorLocation()
            local d = l.Z - (o.Z - e.Z)
            if d > -50 and d < 150 then off = d + 1.0 end
        end
    end)
    return off
end

-- Em que o item fica preso: no lugar original dele, na própria peça; num lugar de outro item que
-- era de gaveta, na gaveta (a peça onde o lugar está), nunca no "lugar de objeto" do jogo.
local function AttachTarget(s, own, p)
    if not (p and p:IsValid()) then return nil end
    if own or not s.place then return p end
    local up
    pcall(function() up = p.AttachParent end)
    if up and up:IsValid() then return up end
    local root
    pcall(function() root = p:GetOwner().RootComponent end)
    if root and root:IsValid() and Addr(root) ~= Addr(p) then return root end
    return nil
end

-- Acomoda o item no lugar: na altura de apoio do item que estava ali, preso na gaveta/móvel
local function Settle(a, dest, pawn, name)
    local s = spots[dest]
    if not s then return "sem lugar" end
    local w, p = SpotWorld(s)
    pcall(function() a:K2_DetachFromActor(1, 1, 1) end)
    pcall(function() a:K2_SetActorRotation({ Pitch = 0.0, Yaw = w.yaw, Roll = 0.0 }, true) end)
    pcall(function() a:K2_SetActorLocation(V(w.x, w.y, w.z + 2.0), false, {}, true) end)
    local z
    local off = MeshPB(a)
    if s.mb or s.pb then
        -- a parte de baixo (do que aparece) fica onde estava a do item original. Sem a medida nova,
        -- supõe no máximo 3 de altura (o item fica um pouco alto até o mod medir; nunca enterrado)
        local support = s.mb and (w.z - s.mb) or (w.z - math.min(s.pb, 3.0))
        z = support + (off and (off + 0.5) or BottomOffset(a))
    else
        -- sem a medida: apoia no móvel/chão logo embaixo do lugar
        pcall(function() a:SetActorEnableCollision(false) end)
        local hit = Trace(pawn, V(w.x, w.y, w.z + (s.place and 2.0 or 15.0)), V(w.x, w.y, w.z - 120.0))
        pcall(function() a:SetActorEnableCollision(true) end)
        z = hit and (hit.Z + BottomOffset(a)) or w.z
    end
    pcall(function() a:K2_SetActorLocation(V(w.x, w.y, z), false, {}, true) end)
    if not p and s.parent then p = StaticFindObject(s.parent) end
    local target = AttachTarget(s, name == dest, p)
    if target then
        local ok = pcall(function() a:K2_AttachToComponent(target, FName("None"), 1, 1, 1, false) end)
        if ok then return s.place and "gaveta" or "preso" end
    end
    return "solto"
end

-- ---------- cópias ----------
local function SpawnCopy(pawn, name, dest)
    local s, d = spots[name], spots[dest]
    if spawnBroken or not (s and d and s.cls) then return nil end
    local cls = LoadClass(s.cls)
    local world = GetWorld(pawn)
    if not (cls and world) then return nil end
    local ok, c = pcall(function()
        return world:SpawnActor(cls, V(d.x, d.y, d.z + 50.0), { Pitch = 0.0, Yaw = d.yaw or 0, Roll = 0.0 })
    end)
    if not ok then
        spawnBroken = true
        Log("Nao consigo criar copias de itens (" .. tostring(c) .. "). Itens de casas vao ser so movidos.")
        return nil
    end
    if not (c and c:IsValid()) then return nil end
    if s.code then pcall(function() c.Code = s.code end) end -- chave: mesmo código, abre a mesma porta
    PutAt(c, name, dest, false)
    return c
end

-- Se o jogo salvou uma cópia de antes, usa ela em vez de criar outra (a mais perto do lugar,
-- que não esteja com você nem encaixada em nada)
local function AdoptCopy(name, dest, items, inv)
    local s, d = spots[name], spots[dest]
    local best, bestD = nil, math.huge
    for _, a in ipairs(items) do
        if a:IsValid() and not copyAddrs[Addr(a)] and not inv[Addr(a)] then
            local n = ItemName(a)
            if n and IsRuntimeName(n) and ClassPath(a) == s.cls then
                local attached = false
                pcall(function() local p = a:GetAttachParentActor() attached = p ~= nil and p:IsValid() end)
                local l
                pcall(function() local p = a:K2_GetActorLocation() l = V(p.X, p.Y, p.Z) end)
                if l and not attached then
                    local dd = Dist2D(l, V(d.x, d.y, d.z))
                    if dd < bestD then best, bestD = a, dd end
                end
            end
        end
    end
    return best
end

local function EnsureCopies(pawn, items, inv)
    local made = 0
    for name, asg in pairs(assign) do
        if asg.mode == "copy" and not taken[name] and spots[name] and spots[asg.dest] then
            if spawnBroken then
                asg.mode = "move"
                Redo(name)
            else
                local c = copies[name]
                if not (c and c:IsValid()) then
                    local adopted = AdoptCopy(name, asg.dest, items, inv)
                    if adopted then PutAt(adopted, name, asg.dest, false) end
                    c = adopted or SpawnCopy(pawn, name, asg.dest)
                    if c then
                        copies[name] = c
                        copyAddrs[Addr(c)] = name
                        applied[name], settled[name] = c, nil
                        made = made + 1
                    end
                end
            end
        end
    end
    return made
end

-- ---------- aplicar ----------
local revealNames = {} -- originais escondidos numa sessão anterior que voltam a aparecer

local function ApplyOriginal(a, name)
    local asg = assign[name]
    local addr = Addr(a)
    if asg.mode == "copy" then
        HideOriginal(a) -- a cópia está no lugar novo
    else
        if hiddenByUs[addr] or revealNames[name] then
            RevealOriginal(a)
            revealNames[name] = nil
        end
        PutAt(a, name, asg.dest, true)
        applied[name], settled[name] = a, nil
    end
    handled[addr] = true
    handledBy[name] = addr
end

local function SettlePass(pawn, inv)
    local budget = Config.SettlePerTick
    for name, a in pairs(applied) do
        if budget <= 0 then break end
        local asg = assign[name]
        if not (a and a:IsValid()) or not asg or taken[name] then
            applied[name], settled[name] = nil, nil
        elseif WithPlayer(a, name) then
            takenAddr[Addr(a) or 0] = true
            if not taken[name] then taken[name] = { hideOrig = false } spotsDirty = true end
            applied[name], settled[name] = nil, nil
        elseif not inv[Addr(a)] then
            local s = spots[asg.dest]
            if not (s and LevelVisible(s.level)) then
                settled[name] = nil -- aquela parte do mapa não está aparecendo: acomoda quando aparecer
            elseif not settled[name] then
                budget = budget - 1
                settled[name] = true
                local ok, err = pcall(Settle, a, asg.dest, pawn, name)
                if not ok then Log("Erro ao acomodar " .. ShortItem(name) .. ": " .. tostring(err)) end
                local own = spots[name]
                if ok and own and not own.mb then
                    own.mb = MeshPB(a)
                    if own.mb then
                        spotsDirty = true
                        for other, oa in pairs(assign) do
                            if oa.dest == name and other ~= name and settled[other] then settled[other] = nil end
                        end
                    end
                end
            end
        end
    end
end

-- O jogo às vezes devolve itens ao lugar original (ex.: quando o Neighbor te pega, a casa é
-- arrumada). O mod manda cada um de novo para o lugar sorteado. Só se o jogo devolver o mesmo item
-- 5 vezes em menos de 2 minutos o mod dá um tempo, para não ficar brigando com o jogo.
-- Também prende de novo na gaveta/móvel o item que se soltou (o jogo recarregou aquela parte do mapa).
local returnsDone, lastReturnAt = {}, {}
local reattachDone, lastReattachAt = {}, {}
local attachedOnce = {} -- [item|lugar] = true: já foi visto preso na gaveta/móvel daquele lugar
local looseSince = {}   -- [item] = { t, x, y, z }: visto solto pela primeira vez (espera confirmar)
local extraOf, extraActor = {}, {} -- [endereço] = item / ator: repetido escondido pelo mod
local function DistW(l, w)
    local dx, dy, dz = l.X - w.x, l.Y - w.y, l.Z - w.z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function AttachedTo(a)
    local cur
    pcall(function() cur = a.RootComponent.AttachParent end)
    if cur and cur:IsValid() then return cur end
    return nil
end

-- Pode agir de novo neste item? No máximo 'max' vezes, 20 s entre uma e outra; zera depois de 2 min.
local function Allowed(done, last, name, now, max)
    if now - (last[name] or -1000) > 120 then done[name] = 0 end
    if (done[name] or 0) >= max or now - (last[name] or -1000) <= 20 then return false end
    done[name] = (done[name] or 0) + 1
    last[name] = now
    return true
end

local function NameList(t)
    local out = {}
    for i, v in ipairs(t) do
        if i > 8 then table.insert(out, "...") break end
        table.insert(out, v)
    end
    return table.concat(out, ", ")
end

local lastSendBackCheck = -100
local function SendBackReturned(items, inv)
    local now = os.clock()
    if now - lastSendBackCheck < 3 then return end
    lastSendBackCheck = now
    local back, loose = {}, {}
    for _, a in ipairs(items) do
        if a:IsValid() then
            local addr = Addr(a)
            if handled[addr] and not inv[addr] and not copyAddrs[addr] and not takenAddr[addr] and not extraOf[addr] then
                local name = ItemKey(a)
                if name and WithPlayer(a, name) then
                    takenAddr[addr] = true
                    if assign[name] and not taken[name] then taken[name] = { hideOrig = false } spotsDirty = true end
                    name = nil
                end
                local asg = name and assign[name]
                local mine = asg and applied[name] and Addr(applied[name]) == addr
                if mine and asg.mode ~= "copy" and asg.dest ~= name and not taken[name] and settled[name] then
                    local s, d = spots[name], spots[asg.dest]
                    if s and d and LevelVisible(d.level) and CanMoveFromParent(a) then
                        local l
                        pcall(function() local q = a:K2_GetActorLocation() l = V(q.X, q.Y, q.Z) end)
                        local dw, dp = SpotWorld(d)
                        if l and DistW(l, SpotWorld(s)) < 40 and DistW(l, dw) > 120 then
                            if Allowed(returnsDone, lastReturnAt, name, now, 5) then
                                PutAt(a, name, asg.dest, true)
                                applied[name], settled[name] = a, nil
                                table.insert(back, ShortItem(name))
                            end
                        elseif l and d.parent and DistW(l, dw) < 150 then
                            if not dp then dp = StaticFindObject(d.parent) end
                            local want = AttachTarget(d, false, dp)
                            local cur = AttachedTo(a)
                            local tag = name .. "|" .. asg.dest
                            if want and cur and Addr(cur) == Addr(want) then
                                attachedOnce[tag] = true
                                looseSince[name] = nil
                            elseif want and attachedOnce[tag] then
                                -- só prende de novo se continuar solto e parado no mesmo ponto
                                -- (se estiver se mexendo, é você pegando)
                                local first = looseSince[name]
                                if not first or DistW(l, first) > 5 then
                                    looseSince[name] = { t = now, x = l.X, y = l.Y, z = l.Z }
                                elseif now - first.t >= 2.5 and Allowed(reattachDone, lastReattachAt, name, now, 3) then
                                    looseSince[name] = nil
                                    settled[name] = nil -- acomoda e prende de novo
                                    table.insert(loose, ShortItem(name))
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    if #back > 0 then
        Log(string.format("O jogo devolveu %d itens ao lugar original (%s): mandei de volta para o lugar sorteado",
            #back, NameList(back)))
    end
    if #loose > 0 then
        Log(string.format("%d itens tinham se soltado da gaveta/movel (%s): presos de novo", #loose, NameList(loose)))
    end
end

-- Sobras da versão antiga (que espalhava itens): originais que ela escondeu voltam a aparecer, e as
-- cópias que ela deixou exatamente nos lugares dela são removidas. Roda uma vez só.
local OLD_FILE = ModDir() .. "hidden_items.txt"
local cleanupDone = false
local function CleanupOldVersion(items, inv)
    cleanupDone = true
    local f = io.open(OLD_FILE, "r")
    if not f then return end
    local hiddenCopy, keepHidden, oldSpots = {}, {}, {}
    for line in f:lines() do
        local p = Split(line)
        if p[1] and not p[1]:find("^#") then
            if p[2] == "TAKEN" then
                if p[3] == "H" then keepHidden[p[1]] = true end
            elseif tonumber(p[2]) then
                if p[7] == "copy" then hiddenCopy[p[1]] = true end
                if p[8] and p[8] ~= "" then
                    table.insert(oldSpots, { cls = p[8], x = tonumber(p[2]), y = tonumber(p[3]), z = tonumber(p[4]) })
                end
            end
        end
    end
    f:close()
    local shown, removed = 0, 0
    for _, a in ipairs(items) do
        if a:IsValid() then
            local name = ItemName(a)
            local addr = Addr(a)
            if name and not IsRuntimeName(name) and hiddenCopy[name] and not keepHidden[name] and IsHidden(a) then
                RevealOriginal(a)
                shown = shown + 1
            elseif name and IsRuntimeName(name) and not inv[addr] then
                local attached = false
                pcall(function() local q = a:GetAttachParentActor() attached = q ~= nil and q:IsValid() end)
                if not attached then
                    local cls = ClassPath(a)
                    local l
                    pcall(function() local q = a:K2_GetActorLocation() l = V(q.X, q.Y, q.Z) end)
                    if l then
                        for _, o in ipairs(oldSpots) do
                            if o.cls == cls and Dist2D(l, V(o.x, o.y, o.z)) < 300 and math.abs(l.Z - o.z) < 300 then
                                pcall(function() a:K2_DestroyActor() end)
                                removed = removed + 1
                                break
                            end
                        end
                    end
                end
            end
        end
    end
    os.rename(OLD_FILE, ModDir() .. "hidden_items_antigo.txt")
    Log(string.format("Limpeza da versao antiga: %d originais voltaram a aparecer, %d copias antigas removidas", shown, removed))
end

local lastDiag = nil

-- Item criado pelo jogo durante a partida (nome terminado em número): o mod não mexe, só avisa
local gameMadeSeen = {}
local function NoteGameMade(a)
    local addr = Addr(a)
    if not addr or gameMadeSeen[addr] then return end
    gameMadeSeen[addr] = true
    local cls = ClassPath(a)
    local l
    pcall(function() local q = a:K2_GetActorLocation() l = V(q.X, q.Y, q.Z) end)
    local near, nd = nil, 200
    if l then
        for n, sp in pairs(spots) do
            if sp.cls == cls then
                local d = DistW(l, sp)
                if d < nd then near, nd = n, d end
            end
        end
    end
    Log("O jogo criou um item: " .. ShortItem(ItemName(a))
        .. (near and (" (no lugar original de " .. ShortItem(near) .. ")") or ""))
end

-- O jogo às vezes cria outro igual a um item que já trocou de lugar (quando recarrega uma parte do
-- mapa, por exemplo depois que o Neighbor te pega). Fica só um: o que está no lugar sorteado. O
-- outro fica escondido (não é apagado). Se o que ficou sumir do jogo, o escondido volta a aparecer.
local function ResolveExtras(byKey)
    local hid, back = {}, {}
    for addr, name in pairs(extraOf) do
        local a = extraActor[addr]
        if not (a and a:IsValid()) then
            extraOf[addr], extraActor[addr] = nil, nil
        elseif not taken[name] and not byKey[name] then
            RevealOriginal(a)
            savedExtra[ItemName(a) or ""] = nil
            extraOf[addr], extraActor[addr] = nil, nil
            handled[addr] = nil -- vai para o lugar sorteado
            spotsDirty = true
            table.insert(back, ShortItem(name))
        else
            handled[addr] = true
            hiddenByUs[addr] = true
        end
    end
    for name, list in pairs(byKey) do
        if #list > 1 then
            local ap = applied[name]
            local apAddr = ap and Addr(ap)
            local keep = nil
            for _, b in ipairs(list) do
                if Addr(b) == apAddr and not IsHidden(b) then keep = b end
            end
            if not keep then
                for _, b in ipairs(list) do
                    if not IsHidden(b) then keep = b break end
                end
            end
            keep = keep or list[1]
            local keepAddr = Addr(keep)
            for _, b in ipairs(list) do
                local ba = Addr(b)
                if ba ~= keepAddr then
                    HideOriginal(b)
                    extraOf[ba], extraActor[ba] = name, b
                    handled[ba] = true
                    local bn = ItemName(b)
                    if bn then savedExtra[bn] = true end
                    spotsDirty = true
                    table.insert(hid, ShortItem(name))
                end
            end
            if keepAddr ~= apAddr then
                local kn = ItemName(keep) or ""
                if IsHidden(keep) and (hiddenByUs[keepAddr] or savedExtra[kn]) then
                    RevealOriginal(keep)
                    savedExtra[kn] = nil
                end
                handled[keepAddr] = nil -- vai para o lugar sorteado
            end
        elseif #list == 1 then
            local b = list[1]
            local bn = ItemName(b) or ""
            if savedExtra[bn] and IsHidden(b) then
                -- escondido numa sessão anterior e o outro não existe mais: volta a aparecer
                RevealOriginal(b)
                savedExtra[bn] = nil
                handled[Addr(b)] = nil
                spotsDirty = true
                table.insert(back, ShortItem(name))
            end
        end
    end
    if #hid > 0 then
        Log(string.format("O jogo criou outro igual de %d itens (%s): ficou so um, o repetido foi escondido",
            #hid, NameList(hid)))
    end
    if #back > 0 then
        Log(string.format("Item repetido voltou a aparecer porque o outro sumiu (%s)", NameList(back)))
    end
end

-- Item com nome desconhecido parado no lugar sorteado (ou no original) de um item conhecido da
-- mesma classe que está sem ator: é o mesmo item, só que o jogo mudou o nome dele.
local function RecoverIdentity(a, liveKeys)
    local cls = ClassPath(a)
    if not cls then return nil end
    local l
    pcall(function() local q = a:K2_GetActorLocation() l = V(q.X, q.Y, q.Z) end)
    if not l then return nil end
    local best, bd = nil, 25
    for key, asg in pairs(assign) do
        local sp = spots[key]
        if not liveKeys[key] and sp and sp.cls == cls then
            for _, sn in ipairs({ asg.dest, key }) do
                local t = spots[sn]
                if t then
                    local w = SpotWorld(t)
                    local dx, dy = l.X - w.x, l.Y - w.y
                    local d = math.sqrt(dx * dx + dy * dy)
                    if d < bd and math.abs(l.Z - w.z) < 60 then best, bd = key, d end
                end
            end
        end
    end
    return best
end

-- O jogo às vezes cria outra cópia de um item bem no lugar original dele (acha que o item se perdeu,
-- ou o armário repõe o item). Se o item de verdade está no lugar sorteado (e você não pegou), a cópia
-- é escondida: fica só um. Item que esteve com você nunca é escondido.
local function RegenOf(a)
    local cls = ClassPath(a)
    if not cls then return nil end
    local l
    pcall(function() local q = a:K2_GetActorLocation() l = V(q.X, q.Y, q.Z) end)
    if not l then return nil end
    for key, sp in pairs(spots) do
        if sp.cls == cls and assign[key] and not taken[key] and DistW(l, sp) < 150 then
            local real = applied[key]
            if real and real:IsValid() and Addr(real) ~= Addr(a) and not IsHidden(real) then return key end
        end
    end
    return nil
end

-- Save antigo: o que ainda não foi pego e está num lugar do museu vai para um lugar onde você já
-- pegou alguma coisa (então dá para chegar lá). Chave segue a regra das chaves. Roda uma vez.
function Safe.Repair()
    if Safe.repaired then return false end
    Safe.repaired = true
    local occupant = {}
    for n, a in pairs(assign) do occupant[a.dest] = n end
    local homeless = {}
    for n, a in pairs(assign) do
        if not taken[n] and spots[n] and spots[a.dest] and a.dest ~= n and Safe.IsLate(a.dest) and not Safe.IsLate(n) then
            table.insert(homeless, n)
        end
    end
    if #homeless == 0 then return false end
    Safe.RefreshLocked(true)
    local free = {}
    for d in pairs(spots) do
        local occ = occupant[d]
        if assign[d] and not Safe.IsLate(d) and (occ == nil or taken[occ]) then free[d] = true end
    end
    table.sort(homeless, function(x, y)
        local kx, ky = spots[x].key and 1 or 0, spots[y].key and 1 or 0
        if kx ~= ky then return kx > ky end
        return x < y
    end)
    local moved = {}
    for _, n in ipairs(homeless) do
        local isKey = spots[n].key
        local pick
        -- 1: lugar onde você já pegou algo (e regra da chave)  2: qualquer lugar livre (e regra)  3: qualquer livre
        for pass = 1, 3 do
            local choices = {}
            for d in pairs(free) do
                local occ = occupant[d]
                local ok = pass >= 2 or (occ ~= nil and taken[occ] ~= nil)
                if ok and isKey and pass < 3 then ok = KeyOK(n, d) and not Safe.InLockedStorage(d) end
                if ok then table.insert(choices, d) end
            end
            if #choices > 0 then
                table.sort(choices)
                pick = choices[math.random(#choices)]
                break
            end
        end
        Redo(n)
        if pick then
            free[pick] = nil
            SetAssign(n, pick)
        else
            pick = n
            SetAssign(n, n) -- sem lugar livre: volta para o lugar original dele (fora do museu)
        end
        table.insert(moved, ShortItem(n) .. " -> " .. HouseOf(spots[pick].level) .. " (lugar de " .. ShortItem(pick) .. ")")
    end
    spotsDirty = true
    Log(string.format("Museu: %d itens estavam em lugares do museu que so abrem no fim da historia. Foram para lugares onde voce ja pegou coisas: %s",
        #moved, table.concat(moved, ", ")))
    return true
end

-- Shift+F2 (socorro): tudo que você ainda não pegou volta para o lugar original do jogo. O jogo normal
-- sempre dá para terminar, então isso tira qualquer item de um lugar impossível.
function Safe.Rescue()
    local n = 0
    for name, a in pairs(assign) do
        if not taken[name] and spots[name] and a.dest ~= name then
            Redo(name)
            SetAssign(name, name)
            n = n + 1
        end
    end
    WriteState()
    Log(string.format("Socorro (Shift+F2): %d itens que voce ainda nao pegou voltaram para o lugar original do jogo", n))
end

local function Process(pawn, items)
    if not persistentLevel then persistentLevel = LevelOfName(ItemName(pawn)) end
    local inv = InventoryAddresses(pawn)
    local changed = false
    traceBudget = 200

    if not cleanupDone then
        CleanupOldVersion(items, inv)
        items = FindItems()
    end
    if Config.KeepHousesLoaded then
        for name, asg in pairs(assign) do
            if asg.mode == "copy" then
                asg.mode = "move"
                Redo(name)
                revealNames[name] = true
                changed = true
            end
        end
    end
    if Safe.Repair() then changed = true end
    local made = EnsureCopies(pawn, items, inv)

    -- itens novos: guarda o lugar original e sorteia
    local new, inNew, byKey = {}, {}, {}
    local why = {}
    local function count(k) why[k] = (why[k] or 0) + 1 end
    -- quais itens conhecidos têm ator agora
    local liveKeys, recovered = {}, {}
    for _, a in ipairs(items) do
        if a:IsValid() and not copyAddrs[Addr(a)] then
            local k = ItemKey(a)
            if k then liveKeys[k] = true end
        end
    end
    for _, a in ipairs(items) do
        if a:IsValid() then
            local addr = Addr(a)
            if not copyAddrs[addr] then
                local name = ItemKey(a)
                if not name or IsRuntimeName(name) then
                    local rk = (name and not inv[addr] and not takenAddr[addr]) and RegenOf(a) or nil
                    if inv[addr] then count("com voce")
                    elseif takenAddr[addr] then count("ja pego")
                    elseif rk then
                        HideOriginal(a)
                        AdoptIdentity(a, name, rk)
                        extraOf[addr], extraActor[addr] = rk, a
                        handled[addr] = true
                        savedExtra[name] = true
                        spotsDirty = true
                        count("repetido escondido")
                        Log("O jogo criou outra copia de " .. ShortItem(rk)
                            .. " no lugar original dele: escondida (o item esta no lugar sorteado)")
                    else
                        count("criado pelo jogo")
                        NoteGameMade(a)
                    end
                elseif takenAddr[addr] then count("ja pego")
                elseif extraOf[addr] then count("repetido escondido")
                elseif WithPlayer(a, name) then
                    takenAddr[addr] = true
                    if assign[name] and not taken[name] then taken[name] = { hideOrig = false } changed = true end
                    count("ja pego")
                elseif assign[name] then
                    count("ja sorteado")
                    if not taken[name] and not inv[addr] and CanMoveFromParent(a) then
                        byKey[name] = byKey[name] or {}
                        table.insert(byKey[name], a)
                    end
                elseif taken[name] then count("ja pego")
                elseif inv[addr] then count("com voce")
                elseif not Config.IncludeKeys and IsKey(a) then count("chave")
                elseif IsHidden(a) then count("escondido pelo jogo")
                elseif not CanMoveFromParent(a) then count("encaixado")
                elseif IsClosedLevel(LevelOfName(name)) then count("casa fechada:" .. tostring(LevelOfName(name)))
                else
                    local rk = RecoverIdentity(a, liveKeys)
                    if rk then
                        AdoptIdentity(a, name, rk)
                        liveKeys[rk] = true
                        table.insert(recovered, ShortItem(rk))
                        count("ja sorteado")
                        if not taken[rk] then
                            byKey[rk] = byKey[rk] or {}
                            table.insert(byKey[rk], a)
                        end
                    else
                        local s = CaptureSpot(a, name)
                        if not s then count("sem posicao")
                        elseif InClosed(s.x, s.y) then count("perto de casa fechada")
                        elseif inNew[name] then count("repetido")
                        elseif Safe.IsLate(name) then count("museu (fica no lugar)")
                        else inNew[name] = true table.insert(new, name) count("entra no sorteio") end
                    end
                end
            end
        end
    end
    local diagKey = {}
    for k, v in pairs(why) do table.insert(diagKey, k .. "=" .. v) end
    table.sort(diagKey)
    local txt = table.concat(diagKey, ", ")
    if txt ~= lastDiag and txt ~= "" then lastDiag = txt Log("Itens no mapa: " .. txt) end
    if #recovered > 0 then
        Log(string.format("Reconheci %d itens que o jogo tinha renomeado antes (%s)", #recovered, NameList(recovered)))
    end
    if #new > 0 then
        local n = AssignNew(new)
        changed = true
        made = made + EnsureCopies(pawn, items, inv)
        Log(string.format("%d itens trocaram de lugar", n))
    end
    ResolveExtras(byKey)

    -- originais: vão para o lugar novo, ou somem (quando quem vai é a cópia)
    for _, a in ipairs(items) do
        if a:IsValid() then
            local addr = Addr(a)
            if not handled[addr] and not copyAddrs[addr] and not inv[addr] and not takenAddr[addr] then
                local name = ItemKey(a)
                if name and not IsRuntimeName(name) then
                    local t = taken[name]
                    if t then
                        if t.hideOrig then HideOriginal(a) end
                        handled[addr] = true
                    elseif assign[name] and spots[assign[name].dest] then
                        if assign[name].mode ~= "copy" and not CanMoveFromParent(a) then
                            handled[addr] = true -- você encaixou num puzzle: fica lá
                        else
                            SafeCall(ApplyOriginal, a, name)
                        end
                    end
                end
            end
        end
    end

    SettlePass(pawn, inv)
    SendBackReturned(items, inv)
    if changed or spotsDirty then
        spotsDirty = false
        WriteState()
    end
end

-- Itens que você pegar ficam marcados para não voltarem ao lugar sorteado.
-- Item que o mod congelou volta a ter física depois que você pega e solta.
local function MarkTaken(pawn)
    local changed = false
    local inv, list = InventoryAddresses(pawn)
    for _, a in ipairs(list) do
        local ad = Addr(a)
        if ad then takenAddr[ad] = true end
        local orig = copyAddrs[Addr(a)]
        if orig then
            if not taken[orig] then taken[orig] = { hideOrig = true } changed = true end
        else
            local name = ItemKey(a)
            if name and assign[name] and not taken[name] then taken[name] = { hideOrig = false } changed = true end
        end
    end
    for addr, f in pairs(frozen) do
        if not f.actor:IsValid() then
            frozen[addr] = nil
        elseif inv[addr] then
            f.picked = true
        elseif f.picked then
            local attached = false
            pcall(function()
                local p = f.actor:GetAttachParentActor()
                attached = p ~= nil and p:IsValid()
            end)
            if not attached then
                for _, c in ipairs(f.comps) do pcall(function() c:SetSimulatePhysics(true) end) end
            end
            frozen[addr] = nil
        end
    end
    if changed then WriteState() end
end

-- Ctrl+F2: põe tudo de volta no lugar original e embaralha de novo
local function ResetAll(pawn)
    local inv = pawn and InventoryAddresses(pawn) or {}
    for _, a in pairs(extraActor) do
        if a:IsValid() then RevealOriginal(a) end
    end
    extraOf, extraActor, savedExtra = {}, {}, {}
    for _, c in pairs(copies) do
        if c:IsValid() and not inv[Addr(c)] and not IsCameraActor(c) then pcall(function() c:K2_DestroyActor() end) end
    end
    if pawn then
        for _, a in ipairs(FindItems()) do
            local name = ItemKey(a)
            if name and not IsRuntimeName(name) and not inv[Addr(a)] and spots[name] then
                if hiddenByUs[Addr(a)] then RevealOriginal(a) end
                local asg = assign[name]
                if asg and asg.mode == "move" then
                    PutAt(a, name, name, true)
                    if LevelVisible(spots[name].level) then pcall(Settle, a, name, pawn, name) end
                end
            end
        end
    end
    assign, taken = {}, {}
    copies, copyAddrs, handled, handledBy, applied, settled, frozen = {}, {}, {}, {}, {}, {}, {}
    returnsDone, lastReturnAt, takenAddr = {}, {}, {}
    reattachDone, lastReattachAt = {}, {}
    WriteState()
    Log("Tudo de volta no lugar: embaralhando de novo...")
end

-- ===================== IAS DAS CASAS E BARREIRAS =====================
-- Tudo numa tabela só (HW): o Lua aceita no máximo 200 variáveis no arquivo.
local HW = {
    botTries = {}, botLast = {}, botSeen = {}, botCheck = -100,   -- IAs
    wakeTries = {}, wakeLast = {}, wakeState = {},                -- IAs paradas que o mod acorda
    spawned = {}, ours = {}, attackSet = {}, nativeAt = {},        -- IAs criadas pelo mod
    chase = {}, catchUntil = {}, catching = nil, trail = {}, trailAt = -100, -- perseguição
    noHunt = { "imbir" },                                          -- não caçam (bicho de estimação)
    lockAt = -100, frozenSince = nil,                              -- boneco travado
    keepAt = -100,                                                 -- o que fechava as casas
    barrierFile = ModDir() .. "barreiras.txt", barrierPaths = {}, barrierDone = {}, barrierAt = -100,
    meshWords = { "invisible", "collision", "blocker", "blocking", "nodraw", "barrier" },
    reportDone = false, readyAt = nil,
}

-- Os pontos onde as IAs nascem (BotStart) ficam no mapa principal; cada um só cria a IA nos capítulos
-- da lista dele. O mod cria as IAs dos pontos que existem no "modo livre" (Chapter_free), que foram
-- feitos para conviver: Baker, Taxidermist, Skipper... (o Guest não é tocado: é do GuestHunterMod).
function HW.FreeModeBot(bs)
    local yes = false
    pcall(function()
        local arr = bs.SpawnChapters
        for i = 1, arr:GetArrayNum() do
            if arr[i]:ToString() == "Chapter_free" then yes = true end
        end
    end)
    return yes
end

-- O jogo desativa (e esconde) a IA que está fora do capítulo dela: só os itens que ela carrega ficam à
-- vista (ex.: a chave no bolso da Baker flutuando). Quando você chega perto, o mod acorda a IA do jeito
-- que o jogo faz quando a casa dela fica ativa. Se o jogo desativar de novo várias vezes seguidas,
-- o mod dá um tempo.
function HW.WakeBot(bot, pl)
    local ba = Addr(bot)
    if not (ba and pl) then return nil end
    local off = false
    pcall(function() off = bot.bDeactivated == true end)
    if not off then return nil end
    local l
    pcall(function() local q = bot:K2_GetActorLocation() l = V(q.X, q.Y, q.Z) end)
    if not l then return nil end
    local range = 6000.0
    pcall(function()
        local d = bot.DeactivationDistance
        if d and d > 1000 then range = d * 0.9 end
    end)
    local dx, dy, dz = l.X - pl.X, l.Y - pl.Y, l.Z - pl.Z
    if dx * dx + dy * dy + dz * dz > range * range then return nil end
    local now = os.clock()
    if now - (HW.wakeLast[ba] or -1000) > 60 then HW.wakeTries[ba] = 0 end
    if (HW.wakeTries[ba] or 0) >= 5 or now - (HW.wakeLast[ba] or -1000) < 8 then return nil end
    HW.wakeTries[ba] = (HW.wakeTries[ba] or 0) + 1
    HW.wakeLast[ba] = now
    pcall(function() bot.bDeactivatedByChapter = false end)
    pcall(function() bot:ActivateBot() end)
    local still = true
    pcall(function() still = bot.bDeactivated == true end)
    if still then
        -- não bastou: avisa a IA que a casa dela ficou ativa (o que o jogo faz no capítulo dela)
        pcall(function()
            local r = bot:GetOwnedResidence()
            if r and r:IsValid() then bot:OnResidenceActivated(r) end
        end)
        pcall(function() if bot.bDeactivated then bot:ActivateBot() end end)
        pcall(function() still = bot.bDeactivated == true end)
    end
    if not still then pcall(function() if bot.bHidden then bot:SetActorHiddenInGame(false) end end) end
    return still and "continua parada" or "acordou"
end

function HW.SpawnHouseBots(pawn)
    if not Config.SpawnHouseAIs then return end
    local now = os.clock()
    if now - HW.botCheck < 5 then return end
    HW.botCheck = now
    local pl
    pcall(function() local q = pawn:K2_GetActorLocation() pl = V(q.X, q.Y, q.Z) end)
    local made, present, woke = {}, {}, {}
    for _, bs in ipairs(CachedFind("BotStart", 60)) do
        if bs:IsValid() then
            local full = ItemName(bs) or ""
            local inWorld = true
            if currentWorld then pcall(function() inWorld = Addr(bs:GetWorld()) == currentWorld end) end
            if inWorld and not HasWord(full, { "guest", "forest" }) then
                local short = ShortItem(full)
                local bot
                pcall(function() bot = bs.BotPawn end)
                if bot and bot:IsValid() then
                    local ba = Addr(bot)
                    local res = HW.WakeBot(bot, pl)
                    if res and HW.wakeState[ba] ~= res then
                        HW.wakeState[ba] = res
                        local bn = "?"
                        pcall(function() bn = bot:GetClass():GetFName():ToString() end)
                        table.insert(woke, bn .. " " .. res)
                    end
                    if ba and HW.spawned[short] and not HW.ours[ba] then
                        local bn = "?"
                        pcall(function() bn = bot:GetClass():GetFName():ToString() end)
                        if not HasWord(bn, HW.noHunt) then
                            HW.ours[ba] = { bot = bot, name = bn:gsub("^CH_", ""):gsub("_C$", "") }
                        end
                    end
                    if ba and HW.ours[ba] then HW.SetAttackAlways(bot, pawn, HW.ours[ba].name) end
                    if ba and not HW.botSeen[ba] then
                        HW.botSeen[ba] = true
                        pcall(function() bot.bDeactivatedByChapter = false end)
                        local bn, off = "?", false
                        pcall(function() bn = bot:GetClass():GetFName():ToString() end)
                        pcall(function() off = bot.bDeactivated == true end)
                        table.insert(present, bn .. (off and " (parada)" or ""))
                    end
                elseif HW.FreeModeBot(bs) and (HW.botTries[short] or 0) < 3
                    and now - (HW.botLast[short] or -1000) > 20 then
                    HW.botTries[short] = (HW.botTries[short] or 0) + 1
                    HW.botLast[short] = now
                    HW.spawned[short] = true
                    pcall(function() bs.bAlwaysSpawn = true end)
                    local ok, err = pcall(function() bs:SpawnBot() end)
                    table.insert(made, short .. (ok and "" or (" (erro: " .. tostring(err) .. ")")))
                end
            end
        end
    end
    if #made > 0 then Log("IAs: mandei nascer " .. NameList(made)) end
    if #present > 0 then Log("IAs no mapa: " .. NameList(present)) end
    if #woke > 0 then Log("IAs perto de voce: " .. NameList(woke)) end
end

-- ===== IAs: te perseguir =====
-- O jogo só deixa a IA de uma casa te atacar dentro da casa dela, e só no capítulo dela. O mod muda a
-- regra dela para "sempre" (a IA do próprio jogo te persegue e te pega). Se mesmo assim ela te vir de
-- perto por 3 s e não vier, o mod faz ela correr atrás de você (como o Guest); se ela te pegar, a tela
-- escurece e você é jogado para um lugar por onde passou, a mais de 20 m dela.

-- Classe do jogador e as classes "pai" dele (a regra de ataque da IA pode estar em qualquer uma)
function HW.PlayerClasses(pawn)
    local list = {}
    pcall(function()
        local c = pawn:GetClass()
        for i = 1, 6 do
            if not (c and c:IsValid()) then break end
            local n = c:GetFName():ToString()
            if n == "BaseCharacter" or n == "Character" or n == "Pawn" or n == "Actor" then break end
            if i == 1 or n:lower():find("player", 1, true) then table.insert(list, c) end
            c = c:GetSuperStruct()
        end
    end)
    return list
end

function HW.SetAttackAlways(bot, pawn, name)
    local ctrl, bs
    pcall(function() ctrl = bot.Controller end)
    if not (ctrl and ctrl:IsValid()) then return end
    pcall(function() bs = ctrl.m_pBehaviorSettings end)
    if not (bs and bs:IsValid()) then pcall(function() bs = ctrl:GetBotBehaviorSettings() end) end
    if not (bs and bs:IsValid()) then return end
    local sa = Addr(bs)
    if not sa or HW.attackSet[sa] then return end
    HW.attackSet[sa] = true
    local done = {}
    for _, c in ipairs(HW.PlayerClasses(pawn)) do
        if pcall(function() bs:SetTargetAttackType(c, 1) end) then
            local cn = "?"
            pcall(function() cn = c:GetFName():ToString() end)
            table.insert(done, cn)
        end
    end
    Log(string.format("%s: agora te ataca sempre que te ve (%s)", name,
        #done > 0 and table.concat(done, ", ") or "nao consegui mudar a regra"))
end

-- A IA do jogo já está te perseguindo / pegando?
function HW.NativeChasing(ctrl)
    local n = ""
    pcall(function()
        local st = ctrl.CurrentBotState
        if st and st:IsValid() then n = st:GetClass():GetFName():ToString() end
    end)
    return HasWord(n, { "attack", "catch", "follow" }), n
end

-- A IA consegue te ver (sem parede no meio)?
function HW.CanSee(pawn, bl, pl)
    local dx, dy = pl.X - bl.X, pl.Y - bl.Y
    local len = math.sqrt(dx * dx + dy * dy)
    if len < 1 then return true end
    local from = V(bl.X + dx / len * 40.0, bl.Y + dy / len * 40.0, bl.Z + 60.0)
    local hit = Trace(pawn, from, V(pl.X, pl.Y, pl.Z + 40.0))
    if not hit then return true end
    local hx, hy, hz = hit.X - pl.X, hit.Y - pl.Y, hit.Z - (pl.Z + 40.0)
    return hx * hx + hy * hy + hz * hz < 150.0 * 150.0
end

function HW.StartChase(bot, ctrl, ba, info, pawn, now)
    HW.chase[ba] = { since = now, lastRepath = now }
    pcall(function() bot:PauseLogic("HiddenItemsMod") end)
    pcall(function() bot.CharacterMovement.MaxWalkSpeed = 450.0 end)
    pcall(function() ctrl:MoveToActor(pawn, 60.0, true, true, false, nil, true) end)
    Log(info.name .. " te viu: correndo atras de voce")
end

function HW.StopChase(ba)
    local info = HW.ours[ba]
    local bot = info and info.bot
    if bot and bot:IsValid() then
        local ctrl
        pcall(function() ctrl = bot.Controller end)
        if ctrl and ctrl:IsValid() then pcall(function() ctrl:StopMovement() end) end
        pcall(function() bot:ResumeLogic("HiddenItemsMod") end)
    end
    HW.chase[ba] = nil
end

function HW.Fade(from, to, secs, hold)
    pcall(function()
        cachedPC.PlayerCameraManager:StartCameraFade(from, to, secs, { R = 0.0, G = 0.0, B = 0.0, A = 1.0 }, false, hold)
    end)
end

-- Um lugar por onde você passou, a mais de 20 m da IA (o mais recente)
function HW.TrailSpot(bl)
    local last
    for _, tp in ipairs(HW.trail) do
        last = tp
        local dx, dy = tp.X - bl.X, tp.Y - bl.Y
        if dx * dx + dy * dy > 2000.0 * 2000.0 then return tp end
    end
    return last
end

function HW.StartCatch(pawn, ba, info, bl, pl, now)
    HW.catching = { t0 = now, ba = ba, name = info.name, bl = bl }
    local ctrl
    pcall(function() ctrl = info.bot.Controller end)
    if ctrl then pcall(function() ctrl:StopMovement() end) end
    pcall(function() info.bot.CharacterMovement:StopMovementImmediately() end)
    pcall(function() pawn.CharacterMovement:StopMovementImmediately() end)
    pcall(function() pawn:DisableInput(cachedPC) end)
    pcall(function()
        info.bot:K2_SetActorRotation({ Pitch = 0.0, Yaw = math.deg(math.atan(pl.Y - bl.Y, pl.X - bl.X)), Roll = 0.0 }, false)
    end)
    pcall(function()
        local dx, dy, dz = bl.X - pl.X, bl.Y - pl.Y, (bl.Z + 60.0) - (pl.Z + 60.0)
        cachedPC:SetControlRotation({ Pitch = math.deg(math.atan(dz, math.sqrt(dx * dx + dy * dy))),
            Yaw = math.deg(math.atan(dy, dx)), Roll = 0.0 })
    end)
    HW.Fade(0.0, 1.0, 0.8, true)
    Log(info.name .. " te pegou!")
    -- avisa os outros mods (o PoliciaMod conta as capturas para as estrelas)
    pcall(function()
        local n = tonumber(ModRef:GetSharedVariable("HN2_CaughtCount") or 0) or 0
        ModRef:SetSharedVariable("HN2_CaughtCount", n + 1)
    end)
end

-- A polícia (PoliciaMod) está guiando essa IA? Então o mod das casas não mexe nela.
function HW.PoliceOwns(ba)
    local owns = false
    pcall(function()
        local a, b = ModRef:GetSharedVariable("HN2_PoliceA"), ModRef:GetSharedVariable("HN2_PoliceB")
        owns = ba ~= nil and ((a ~= nil and a ~= 0 and ba == a) or (b ~= nil and b ~= 0 and ba == b))
    end)
    return owns
end

function HW.FinishCatch(pawn, now)
    local c = HW.catching
    HW.catching = nil
    local dest = c and c.bl and HW.TrailSpot(c.bl)
    if dest then
        pcall(function() pawn:K2_TeleportTo(dest, { Pitch = 0.0, Yaw = 0.0, Roll = 0.0 }) end)
    end
    pcall(function() pawn:EnableInput(cachedPC) end)
    HW.Fade(1.0, 0.0, 1.0, false)
    if c then
        HW.StopChase(c.ba)
        HW.catchUntil[c.ba] = now + 20.0
    end
end

-- Roda a cada ciclo (1 s): vê quem te enxerga, persegue e pega
function HW.HuntTick(pawn)
    if not Config.SpawnHouseAIs then return end
    local now = os.clock()
    local pl
    pcall(function() local q = pawn:K2_GetActorLocation() pl = V(q.X, q.Y, q.Z) end)
    if not pl then return end
    if HW.catching then
        if now - HW.catching.t0 >= 1.0 then HW.FinishCatch(pawn, now) end
        return
    end
    if now - HW.trailAt >= 2.0 then
        HW.trailAt = now
        local falling = false
        pcall(function() falling = pawn.CharacterMovement:IsFalling() end)
        if not falling then
            table.insert(HW.trail, 1, pl)
            if #HW.trail > 40 then table.remove(HW.trail) end
        end
    end
    for ba, info in pairs(HW.ours) do
        local bot = info.bot
        if HW.PoliceOwns(ba) then
            if HW.chase[ba] then HW.StopChase(ba) end
            info.seeSince = nil
        elseif not (bot and bot:IsValid()) then
            HW.ours[ba], HW.chase[ba] = nil, nil
        else
            local off, ctrl, bl = false, nil, nil
            pcall(function() off = bot.bDeactivated == true end)
            pcall(function() ctrl = bot.Controller end)
            pcall(function() local q = bot:K2_GetActorLocation() bl = V(q.X, q.Y, q.Z) end)
            if off or not (ctrl and ctrl:IsValid()) or not bl then
                if HW.chase[ba] then HW.StopChase(ba) end
                info.seeSince = nil
            else
                local dx, dy, dz = bl.X - pl.X, bl.Y - pl.Y, bl.Z - pl.Z
                local d = math.sqrt(dx * dx + dy * dy + dz * dz)
                local c = HW.chase[ba]
                if c then
                    if d < 170.0 and math.abs(dz) < 160.0 then
                        HW.StartCatch(pawn, ba, info, bl, pl, now)
                        return
                    elseif d > 2500.0 or now - c.since > 45.0 then
                        HW.StopChase(ba)
                        Log(info.name .. " desistiu de te perseguir")
                    elseif now - c.lastRepath >= 0.9 then
                        c.lastRepath = now
                        pcall(function() ctrl:MoveToActor(pawn, 60.0, true, true, false, nil, true) end)
                    end
                elseif now > (HW.catchUntil[ba] or 0) and d < 1500.0 then
                    local native, sname = HW.NativeChasing(ctrl)
                    if native then
                        info.seeSince = nil
                        if now - (HW.nativeAt[ba] or -1000) > 30 then
                            HW.nativeAt[ba] = now
                            Log(info.name .. " esta te perseguindo (" .. sname .. ")")
                        end
                    elseif HW.CanSee(pawn, bl, pl) then
                        info.seeSince = info.seeSince or now
                        if now - info.seeSince >= 3.0 then
                            info.seeSince = nil
                            HW.StartChase(bot, ctrl, ba, info, pawn, now)
                        end
                    else
                        info.seeSince = nil
                    end
                else
                    info.seeSince = nil
                end
            end
        end
    end
end

-- As áreas das casas podem travar você enquanto carregam a casa; com as casas sempre carregadas pelo
-- mod, isso não é preciso (e podia te deixar travado para sempre).
function HW.NoAreaLocks()
    local now = os.clock()
    if now - HW.lockAt < 10 then return end
    HW.lockAt = now
    local n = 0
    for _, a in ipairs(CachedFind("SafeArea", 60)) do
        if a:IsValid() then
            local can = false
            pcall(function() can = a.bCanLockPlayer == true end)
            if can then
                pcall(function() a.bCanLockPlayer = false end)
                n = n + 1
            end
        end
    end
    if n > 0 then Log(string.format("%d areas de casa nao travam mais o seu boneco", n)) end
end

function HW.CutscenePlaying()
    local yes = false
    pcall(function()
        for _, sp in ipairs(FindAllOf("LevelSequencePlayer") or {}) do
            if sp:IsValid() and sp:IsPlaying() then yes = true break end
        end
    end)
    return yes
end

-- Boneco travado (parado até no ar, sem controle) por mais de 8 s, sem cena do jogo passando:
-- o mod destrava e anota no log o que estava acontecendo.
function HW.FreezeWatch(pawn)
    local now = os.clock()
    local td, mode, state, input = 1.0, -1, -1, true
    pcall(function() td = pawn.CustomTimeDilation end)
    pcall(function() mode = pawn.CharacterMovement.MovementMode end)
    pcall(function() state = pawn:GetState() end)
    pcall(function() input = pawn:InputEnabled() end)
    local frozen = (type(td) == "number" and td < 0.1) or mode == 0 or state == 1 or input == false
    if state == 2 or state == 5 then frozen = false end -- escondido num móvel / escalando
    if not frozen or HW.catching then
        HW.frozenSince = nil
        return
    end
    HW.frozenSince = HW.frozenSince or now
    if now - HW.frozenSince < 8.0 or HW.CutscenePlaying() then return end
    HW.frozenSince = nil
    -- o que estava acontecendo (para o log)
    local area, pending = "?", {}
    pcall(function() area = SoftRefName(pawn.CurrentArea) or "?" end)
    pcall(function()
        local sm = FindFirstOf("SublevelManager")
        local a, d = sm.ActivateList, sm.DeactivateList
        for i = 1, a:GetArrayNum() do table.insert(pending, "+" .. a[i]:ToString()) end
        for i = 1, d:GetArrayNum() do table.insert(pending, "-" .. d[i]:ToString()) end
    end)
    local trig = {}
    pcall(function()
        local pl = pawn:K2_GetActorLocation()
        for _, t in ipairs(FindAllOf("CatchTrigger") or {}) do
            if t:IsValid() then
                local q = t:K2_GetActorLocation()
                local dx, dy = q.X - pl.X, q.Y - pl.Y
                if dx * dx + dy * dy < 4000.0 * 4000.0 then table.insert(trig, ShortItem(ItemName(t))) end
            end
        end
    end)
    -- destrava
    pcall(function() pawn:RestoreTimeDelationRatio() end)
    pcall(function() pawn.CustomTimeDilation = 1.0 end)
    if state == 1 then pcall(function() pawn:SetState(0) end) end
    pcall(function() pawn:ActivatePlayerInput(true, true, true, false, true) end)
    pcall(function() pawn:EnableInput(cachedPC) end)
    if mode == 0 then pcall(function() pawn.CharacterMovement:SetMovementMode(3, 0) end) end
    HW.Fade(1.0, 0.0, 0.5, false)
    Log(string.format("Seu boneco estava travado (tempo=%s movimento=%s estado=%s controle=%s | area=%s | trocando=%s | capturas perto=%s): destravei",
        tostring(td), tostring(mode), tostring(state), tostring(input), ShortItem(area),
        #pending > 0 and table.concat(pending, ",") or "nada", #trig > 0 and table.concat(trig, ",") or "nenhuma"))
end

-- Novo mapa / novo personagem: ninguém fica pausado pelo mod
function HW.ResetHunt()
    for ba in pairs(HW.chase) do HW.StopChase(ba) end
    HW.chase, HW.catching, HW.trail = {}, nil, {}
end

-- O que fechava as casas fica escondido e sem colisão; se o jogo ligar de novo, o mod desliga.
function HW.KeepClosedPropsOff()
    local now = os.clock()
    if now - HW.keepAt < 10 then return end
    HW.keepAt = now
    local fixed = 0
    for addr, a in pairs(closedActors) do
        if not a:IsValid() then
            closedActors[addr] = nil
        else
            local hidden, coll = true, false
            pcall(function() hidden = a.bHidden == true end)
            pcall(function() coll = a:GetActorEnableCollision() == true end)
            if not hidden or coll then
                pcall(function() a:SetActorHiddenInGame(true) end)
                pcall(function() a:SetActorEnableCollision(false) end)
                fixed = fixed + 1
            end
        end
    end
    if fixed > 0 then
        Log(string.format("O jogo tinha ligado de novo %d coisas que fechavam as casas: desliguei", fixed))
    end
end

-- Porta sem cadeado à vista que continua trancada: o que prende ela pode ser uma coisa "da fase"
-- (tábua, corrente, cadeado de casa fechada) que o mod escondeu. O mod solta essas coisas da porta e
-- ela destranca quando não sobra nada prendendo. Cadeado de verdade continua lá.
function HW.FreeStoryDoors(force)
    local now = os.clock()
    if not force and now - (HW.doorAt or -100) < 10 then return end
    HW.doorAt = now
    local freed = {}
    for _, d in ipairs(CachedFind("Passage", 60)) do
        if d:IsValid() then
            local list, bc = BlockersOf(d)
            local blocking = false
            pcall(function() blocking = bc ~= nil and bc:IsBlocking() == true end)
            if blocking and #list > 0 then
                local story, real = {}, 0
                for _, e in ipairs(list) do
                    if e.story then table.insert(story, e) else real = real + 1 end
                end
                if #story > 0 then
                    for _, e in ipairs(story) do pcall(function() bc:RemoveBlockingActor(e.a) end) end
                    local still = true
                    pcall(function() still = bc:IsBlocking() == true end)
                    if not still then pcall(function() if d.bIsLocked then d:SetLock(false) end end) end
                    table.insert(freed, string.format("%s (%d coisa(s) da fase%s)", ShortItem(ItemName(d)), #story,
                        real > 0 and string.format("; ainda tem %d tranca(s) de verdade", real) or ""))
                    local addr = Addr(d)
                    if addr and doorReport[addr] then
                        doorReport[addr] = doorReport[addr] .. " | MOD SOLTOU " .. #story .. " coisa(s) da fase"
                    end
                end
            end
        end
    end
    if #freed > 0 then
        Log("Portas soltas do que era da fase (estava escondido pelo mod): " .. NameList(freed))
        WriteDoorReport()
    end
end

-- F8 perto de uma porta: diz no log se ela está trancada, o que prende ela e quais chaves você tem
function HW.DoorInfo(pawn)
    local p = pawn:K2_GetActorLocation()
    local best, bd = nil, 300.0
    for _, d in ipairs(FindAllOf("BaseDoor") or {}) do
        if d:IsValid() and not (ItemName(d) or ""):find("Fictive", 1, true) then
            local q
            pcall(function() q = d:K2_GetActorLocation() end)
            if q then
                local dx, dy, dz = q.X - p.X, q.Y - p.Y, q.Z - p.Z
                local dist = math.sqrt(dx * dx + dy * dy + dz * dz)
                if dist < bd then best, bd = d, dist end
            end
        end
    end
    if not best then return false end
    local locked, state, steps = false, "?", "?"
    pcall(function() locked = best.bIsLocked == true end)
    pcall(function() state = tostring(best.State) end)
    local list, bc, desc = BlockersOf(best)
    local blocking = false
    pcall(function() blocking = bc ~= nil and bc:IsBlocking() == true end)
    pcall(function() steps = tostring(bc.LeftUnblockSteps) .. "/" .. tostring(bc.StepToUnblock) end)
    local have = {}
    local _, invList = InventoryAddresses(pawn)
    for _, a in ipairs(invList) do
        pcall(function()
            local c = a.Code:ToString()
            if c and c ~= "" and c ~= "None" then table.insert(have, c) end
        end)
    end
    Log(string.format("F8: porta %s a %d cm | trancada=%s | presa=%s (%d coisa(s)) | passos=%s | estado=%s | prendendo: %s | suas chaves: %s",
        ShortItem(ItemName(best)), math.floor(bd), locked and "sim" or "nao", blocking and "sim" or "nao", #list, steps, state,
        desc ~= "" and desc or "nada", #have > 0 and table.concat(have, ", ") or "nenhuma"))
    HW.FreeStoryDoors(true)
    return true
end

-- F8: tira a barreira invisível que está na sua frente e lembra dela (barreiras.txt)
do
    local f = io.open(HW.barrierFile, "r")
    if f then
        for line in f:lines() do
            local bp = line:match("^B|(.+)$")
            if bp then HW.barrierPaths[bp] = true end
        end
        f:close()
    end
end

function HW.SaveBarriers()
    local f = io.open(HW.barrierFile, "w")
    if not f then return end
    f:write("# HiddenItemsMod - barreiras invisiveis tiradas com F8 (apague uma linha para a barreira voltar)\n")
    for bp in pairs(HW.barrierPaths) do f:write("B|" .. bp .. "\n") end
    f:close()
end

-- Tira a barreira: peça instanciada (cerca, portão) tem as cópias apagadas; volume deixa de bloquear
-- mas continua avisando quando alguém passa (as áreas das casas usam isso); malha fica sem colisão.
function HW.Unblock(comp)
    local cname = ""
    pcall(function() cname = comp:GetClass():GetFName():ToString() end)
    local ok
    if cname:find("InstancedStaticMesh", 1, true) then
        ok = pcall(function() comp:ClearInstances() end)
    elseif HasWord(cname, { "brush", "box", "capsule", "sphere", "shape" }) then
        ok = pcall(function() comp:SetCollisionResponseToAllChannels(1) end)
    else
        ok = pcall(function() comp:SetCollisionEnabled(0) end)
    end
    if ok then HW.barrierDone[Addr(comp) or 0] = true end
    return ok
end

function HW.ApplySavedBarriers()
    local now = os.clock()
    if now - HW.barrierAt < 10 then return end
    HW.barrierAt = now
    for bp in pairs(HW.barrierPaths) do
        local c = StaticFindObject(bp)
        if c and c:IsValid() and not HW.barrierDone[Addr(c) or 0] then HW.Unblock(c) end
    end
end

function HW.InvisibleReason(actor, comp)
    local why
    pcall(function() if actor and actor.bHidden then why = "ator escondido" end end)
    if not why then pcall(function() if comp.bHiddenInGame then why = "peca escondida" end end) end
    if not why then pcall(function() if comp:IsVisible() == false then why = "peca invisivel" end end) end
    local cname = ""
    pcall(function() cname = comp:GetClass():GetFName():ToString() end)
    if not why and HasWord(cname, { "brush", "box", "capsule", "sphere", "shape" }) then why = "volume" end
    if not why then
        local mesh = ""
        pcall(function() local m = comp.StaticMesh if m and m:IsValid() then mesh = m:GetFName():ToString() end end)
        if HasWord(mesh, HW.meshWords) then why = "malha " .. mesh end
    end
    return why, cname
end

function HW.ProbeBarrier()
    local pawn = GetPawn()
    if not pawn then return end
    local okDoor, errDoor = pcall(HW.DoorInfo, pawn)
    if not okDoor then Log("F8: erro ao ver a porta: " .. tostring(errDoor)) end
    if not (KSL and KSL:IsValid()) then KSL = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary") end
    if not (KSL and KSL:IsValid()) then Log("F8: nao consegui usar os raios do jogo") return end
    local yaw = 0
    pcall(function() yaw = cachedPC.PlayerCameraManager:GetCameraRotation().Yaw end)
    local fx, fy = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
    local p = pawn:K2_GetActorLocation()
    local rad, hh = 30.0, 80.0
    pcall(function()
        rad = pawn.CapsuleComponent:GetScaledCapsuleRadius() * 0.8
        hh = pawn.CapsuleComponent:GetScaledCapsuleHalfHeight() * 0.8
    end)
    local profile = "Pawn"
    pcall(function() profile = pawn.CapsuleComponent:GetCollisionProfileName():ToString() end)
    local clr = { R = 0.0, G = 0.0, B = 0.0, A = 0.0 }
    local found
    local hit = {}
    local ok, res = pcall(function()
        return KSL:CapsuleTraceSingleByProfile(pawn, V(p.X, p.Y, p.Z), V(p.X + fx * 150.0, p.Y + fy * 150.0, p.Z),
            rad, hh, FName(profile), false, {}, 0, hit, true, clr, clr, 0.0)
    end)
    if ok and res then found = hit end
    if not found then
        for _, dz in ipairs({ -40.0, 0.0, 50.0 }) do
            local h2 = {}
            local ok2, res2 = pcall(function()
                return KSL:LineTraceSingleByProfile(pawn, V(p.X, p.Y, p.Z + dz), V(p.X + fx * 150.0, p.Y + fy * 150.0, p.Z + dz),
                    FName(profile), false, {}, 0, h2, true, clr, clr, 0.0)
            end)
            if ok2 and res2 then found = h2 break end
        end
    end
    if not found then Log("F8: nada bloqueando na sua frente (ate 1,5 m)") return end
    local actor, comp
    pcall(function() actor = found.Actor:Get() end)
    pcall(function() comp = found.Component:Get() end)
    if not (comp and comp:IsValid()) then Log("F8: bateu em algo, mas o jogo nao disse o que e") return end
    local an = (actor and ItemName(actor)) or ItemName(comp) or "?"
    local why, cname = HW.InvisibleReason(actor, comp)
    local lv = LevelOfName(an) or LevelOfName(ItemName(comp)) or "?"
    if why then
        if HW.Unblock(comp) then
            local cp = PathOf(comp)
            if cp then
                HW.barrierPaths[cp] = true
                HW.SaveBarriers()
            end
            Log(string.format("F8: barreira invisivel tirada: %s (%s, %s) na parte %s", ShortItem(an), cname, why, lv))
        else
            Log("F8: nao consegui tirar a barreira " .. ShortItem(an))
        end
    else
        Log(string.format("F8: na sua frente tem %s (%s) na parte %s: e uma coisa visivel, nao mexi",
            ShortItem(an), cname, lv))
    end
end

-- Relatório para diagnóstico: partes do mapa, volumes que bloqueiam e pontos das IAs
function HW.WriteHouseReport()
    if HW.reportDone then return end
    HW.reportDone = true
    local f = io.open(ModDir() .. "casas_report.txt", "w")
    if not f then return end
    f:write("# HiddenItemsMod - partes do mapa, IAs e barreiras (diagnostico)\n")
    local chapter = "?"
    pcall(function() chapter = FindFirstOf("ProgressionSubsystem").CurrentChapterName:ToString() end)
    f:write("capitulo atual: " .. chapter .. "\n\n# partes do mapa | carregada | visivel\n")
    local rows = {}
    for _, e in ipairs(StreamingLevels()) do
        local l, v = false, false
        pcall(function() l = e.ls:IsLevelLoaded() == true end)
        pcall(function() v = e.ls:IsLevelVisible() == true end)
        table.insert(rows, string.format("%s | %s | %s", e.name, l and "sim" or "nao", v and "sim" or "nao"))
    end
    table.sort(rows)
    for _, r in ipairs(rows) do f:write(r .. "\n") end
    f:write("\n# volumes que bloqueiam (BlockingVolume) por parte do mapa\n")
    local byLevel = {}
    for _, v in ipairs(FindAllOf("BlockingVolume") or {}) do
        if v:IsValid() then
            local lv = LevelOfName(ItemName(v)) or "?"
            byLevel[lv] = (byLevel[lv] or 0) + 1
        end
    end
    rows = {}
    for lv, c in pairs(byLevel) do table.insert(rows, lv .. " = " .. c) end
    table.sort(rows)
    for _, r in ipairs(rows) do f:write(r .. "\n") end
    f:write("\n# pontos de nascimento das IAs (BotStart)\n")
    for _, bs in ipairs(CachedFind("BotStart", 60)) do
        if bs:IsValid() then
            local chs, st, always, cls, bot = {}, "?", "?", "?", "nenhuma"
            pcall(function()
                local arr = bs.SpawnChapters
                for i = 1, arr:GetArrayNum() do table.insert(chs, arr[i]:ToString()) end
            end)
            pcall(function() st = tostring(bs.SpawnType) end)
            pcall(function() always = tostring(bs.bAlwaysSpawn) end)
            pcall(function() cls = SoftRefName(bs.ClassBot) or "?" end)
            pcall(function()
                local b = bs.BotPawn
                if b and b:IsValid() then bot = b:GetClass():GetFName():ToString() end
            end)
            local full = ItemName(bs) or "?"
            f:write(string.format("%s | %s | tipo=%s | sempre=%s | capitulos=%s | classe=%s | IA=%s\n",
                tostring(LevelOfName(full)), ShortItem(full), st, always, table.concat(chs, ","), cls, bot))
        end
    end
    f:close()
    Log("Relatorio das casas salvo (casas_report.txt)")
end

function HW.ProbeSafe() SafeCall(HW.ProbeBarrier) end
function HW.OnF8() ExecuteInGameThread(HW.ProbeSafe) end

-- ===================== VISÃO DE ITENS (F1) =====================
-- Mostra o nome e a distância de cada item na tela, através das paredes.
local ESP_RULES = { -- { palavra na classe, nome na tela, cor }
    { "aaron",        "Boneco do Aaron",    { 1.0, 0.4, 1.0 } },
    { "mia",          "Boneca da Mya",      { 1.0, 0.4, 1.0 } },
    { "doll",         "Boneco do Neighbor", { 1.0, 0.4, 1.0 } },
    { "photopiece",   "Pedaco de foto",     { 0.4, 1.0, 1.0 } },
    { "scissor",      "Tesoura",            { 1.0, 0.6, 0.2 } },
    { "crowbar",      "Pe de cabra",        { 1.0, 0.3, 0.3 } },
    { "lever",        "Alavanca",           { 0.5, 1.0, 0.4 } },
    { "camera",       "Camera",             { 0.6, 0.7, 1.0 } },
    { "trophy",       "Trofeu",             { 1.0, 0.85, 0.1 } },
    { "extinguisher", "Extintor",           { 1.0, 0.2, 0.2 } },
    { "key",          "Chave",              { 1.0, 1.0, 0.3 } },
}

local ESP = { on = false, widget = nil, canvas = nil, pool = {}, targets = {}, queued = false, lastText = 0 }

local function EspLabel(a)
    local c = ""
    pcall(function() c = string.lower(a:GetClass():GetFName():ToString()) end)
    for _, r in ipairs(ESP_RULES) do
        if c:find(r[1], 1, true) then return r[2], r[3] end
    end
    return "Item", { 1, 1, 1 }
end

local function EspCreateWidget(pc)
    local wbl = StaticFindObject("/Script/UMG.Default__WidgetBlueprintLibrary")
    if not (wbl and wbl:IsValid()) then Log("Visao de itens: WidgetBlueprintLibrary nao encontrada") return false end
    local widget
    for _, path in ipairs({ "/Script/LevelSequence.LevelSequenceBurnIn", "/Script/HelloNeighbor2.BaseUserWidget" }) do
        local cls = StaticFindObject(path)
        if cls and cls:IsValid() then
            local ok, w = pcall(function() return wbl:Create(pc, cls, pc) end)
            if ok and w and w:IsValid() then widget = w break end
        end
    end
    if not widget then Log("Visao de itens: nao consegui criar a tela") return false end

    local tree = widget.WidgetTree
    if not (tree and tree:IsValid()) then
        tree = StaticConstructObject(StaticFindObject("/Script/UMG.WidgetTree"), widget)
        widget.WidgetTree = tree
    end
    local canvas = StaticConstructObject(StaticFindObject("/Script/UMG.CanvasPanel"), tree)
    tree.RootWidget = canvas
    widget:AddToViewport(50)
    widget:SetVisibility(3) -- HitTestInvisible: não pega cliques do mouse
    ESP.widget, ESP.canvas, ESP.pool = widget, canvas, {}
    return true
end

local function EspGetLabel(i)
    local e = ESP.pool[i]
    if e then return e end
    local tb = StaticConstructObject(StaticFindObject("/Script/UMG.TextBlock"), ESP.widget.WidgetTree)
    pcall(function() tb.Font.Size = 13 end)
    pcall(function() tb:SetShadowOffset({ X = 1.5, Y = 1.5 }) end)
    pcall(function() tb:SetShadowColorAndOpacity({ R = 0, G = 0, B = 0, A = 1 }) end)
    local slot = ESP.canvas:AddChildToCanvas(tb)
    pcall(function() slot:SetAutoSize(true) end)
    pcall(function() slot:SetAlignment({ X = 0.5, Y = 1.0 }) end)
    e = { tb = tb, slot = slot, shown = true, text = nil, color = nil }
    ESP.pool[i] = e
    return e
end

local function EspShow(e, show)
    if e.shown == show then return end
    e.shown = show
    pcall(function() e.tb:SetVisibility(show and 4 or 1) end) -- SelfHitTestInvisible / Collapsed
end

local function EspSetTargets(items)
    local t = {}
    for _, a in ipairs(items) do
        if a:IsValid() then
            local name, color = EspLabel(a)
            table.insert(t, { actor = a, name = name, color = color })
        end
    end
    ESP.targets = t
end

local function EspHideAll()
    for _, e in ipairs(ESP.pool) do EspShow(e, false) end
end

local function EspUpdate()
    if not ESP.on then return end
    local pawn = GetPawn()
    if not pawn or not cachedPC then return end
    if not (ESP.widget and ESP.widget:IsValid() and ESP.canvas and ESP.canvas:IsValid()) then
        if not EspCreateWidget(cachedPC) then ESP.on = false return end
    end
    local wll = StaticFindObject("/Script/UMG.Default__WidgetLayoutLibrary")
    if not (wll and wll:IsValid()) then return end

    local pl = pawn:K2_GetActorLocation()
    local inv = InventoryAddresses(pawn)
    local now = os.clock()
    local updateText = now - ESP.lastText > 0.4
    if updateText then ESP.lastText = now end

    local n = 0
    for _, t in ipairs(ESP.targets) do
        local a = t.actor
        if a:IsValid() and not inv[a:GetAddress()] and not IsHidden(a) then
            local l = a:K2_GetActorLocation()
            local out = {}
            local ok, onScreen = pcall(function()
                return wll:ProjectWorldLocationToWidgetPosition(cachedPC, V(l.X, l.Y, l.Z + 25.0), out, false)
            end)
            if ok and onScreen and out.X then
                n = n + 1
                local e = EspGetLabel(n)
                if updateText or not e.text then
                    local dx, dy, dz = l.X - pl.X, l.Y - pl.Y, l.Z - pl.Z
                    local text = string.format("%s  %dm", t.name, math.floor(math.sqrt(dx * dx + dy * dy + dz * dz) / 100 + 0.5))
                    if text ~= e.text then
                        e.text = text
                        pcall(function() e.tb:SetText(FText(text)) end)
                    end
                end
                if e.color ~= t.color then
                    e.color = t.color
                    pcall(function()
                        e.tb:SetColorAndOpacity({ SpecifiedColor = { R = t.color[1], G = t.color[2], B = t.color[3], A = 1.0 }, ColorUseRule = 0 })
                    end)
                end
                pcall(function() e.slot:SetPosition({ X = out.X, Y = out.Y }) end)
                EspShow(e, true)
            end
        end
    end
    for i = n + 1, #ESP.pool do EspShow(ESP.pool[i], false) end
end

local function EspToggle()
    ESP.on = not ESP.on
    if ESP.on then
        EspSetTargets(FindItems())
        Log(string.format("Visao de itens LIGADA (%d itens no mapa)", #ESP.targets))
    else
        EspHideAll()
        Log("Visao de itens desligada")
    end
end

-- ===================== LOOP =====================
local pawnSince = nil
local lastPawnAddr = 0
local housesOpenedAt = nil
local forceStartedAt = nil
local housesReady = false
local cachedItems, tickCount = nil, 0

-- As casas já abriram/carregaram? (espera no máximo 40 s antes do primeiro embaralhamento)
local function ForcedLevelsReady()
    if not (Config.LoadAllHouses or Config.OpenAllHouses or Config.KeepHousesLoaded) then return true end
    if not forceStartedAt then
        ForceLoadItemLevels()
        OpenHouses()
        forceStartedAt = os.clock()
        return false
    end
    if housesReady then return true end
    local pending = OpenHouses()
    if pending == 0 or os.clock() - forceStartedAt > 40 then
        housesReady = true
        HW.readyAt = os.clock()
        Log(pending == 0 and "Todas as casas carregadas" or ("Casas carregadas (faltaram " .. pending .. " partes)"))
        return true
    end
    return false
end

local function Tick()
    local pawn = GetPawn()
    if not pawn then pawnSince = nil return end
    pcall(function() currentWorld = Addr(pawn:GetWorld()) end)

    -- Nova fase / novo personagem: recomeça
    local addr = pawn:GetAddress()
    if addr ~= lastPawnAddr then
        lastPawnAddr = addr
        pawnSince = os.clock()
        handled, handledBy, checkedDoors, doorReport = {}, {}, {}, {}
        copies, copyAddrs, frozen, applied, settled, hiddenByUs = {}, {}, {}, {}, {}, {}
        cachedItems, tickCount, persistentLevel = nil, 0, nil
        ItemScan.Reset()
        scanCache, levelCache.list, levelWatch.sig = {}, nil, nil
        forcedLevels, forceStartedAt, lastClosedBuild, housesReady = {}, nil, -1000, false
        closedDone = {}
        housesOpenedAt = nil
        SafeCall(HW.ResetHunt)
        return
    end
    if os.clock() - pawnSince < 5.0 then return end -- espera a fase carregar
    SafeCall(HW.FreezeWatch, pawn)

    tickCount = tickCount + 1
    local scanNow = (tickCount % Config.FindEvery) == 1 or not cachedItems

    if Config.UnlockProgress and scanNow then
        local unlocked, kept = UnlockProgressDoors(pawn)
        if unlocked + kept > 0 then
            Log(string.format("Portas de fase destrancadas: %d | portas com tranca mantidas: %d", unlocked, kept))
        end
    end
    if not housesOpenedAt then housesOpenedAt = os.clock() return end
    if os.clock() - housesOpenedAt < 3.0 then return end
    if not ForcedLevelsReady() then return end

    MarkTaken(pawn)
    if scanNow then
        OpenHouses()      -- mantém as casas abertas (o jogo pode tentar fechar de novo)
        RefreshLocks()
        -- itens: procurados aos poucos (um pouco por quadro), uma volta a cada 30 s
        if not ItemScan.i and (not ItemScan.result or os.clock() - ItemScan.at >= ItemScan.every) then ItemScan.Start() end
        cachedItems = ItemScan.result or cachedItems
        RefreshVisibleLevels()
        if levelWatch.changed then
            -- partes do mapa trocaram: itens guardados podem ter sido apagados; procura de novo agora
            levelWatch.changed = false
            ItemScan.Reset()
            cachedItems = nil
        end
        if not persistentLevel then persistentLevel = LevelOfName(ItemName(pawn)) end
        if cachedItems and os.clock() - lastClosedBuild > Config.RebuildClosedEvery then RefreshClosed(cachedItems) end
        if cachedItems and ESP.on then EspSetTargets(cachedItems) end
        HW.KeepClosedPropsOff()
        SafeCall(HW.FreeStoryDoors)
        HW.NoAreaLocks()
        HW.ApplySavedBarriers()
        HW.SpawnHouseBots(pawn)
        if HW.readyAt and os.clock() - HW.readyAt > 30 then HW.WriteHouseReport() end
    end
    SafeCall(HW.HuntTick, pawn)
    if cachedItems then Process(pawn, cachedItems) end
end

math.randomseed(os.time())


-- Tudo roda dentro do jogo (game thread), sem criar funções novas a cada vez:
-- criar muitas funções em outra thread fazia o UE4SS travar o jogo.
local function TickSafe()
    local ok, err = pcall(Tick)
    if not ok then Log("Erro: " .. tostring(err)) end
    return false
end

local function EspFrame()
    if ItemScan.i then
        local ok, err = pcall(ItemScan.Step)
        if not ok then
            ItemScan.i = nil
            Log("Procura de itens: erro - " .. tostring(err))
        end
    end
    if ESP.on then
        local ok, err = pcall(EspUpdate)
        if not ok then
            Log("Visao de itens: erro - " .. tostring(err))
            ESP.on = false
            pcall(EspHideAll)
        end
    end
    return false
end

local function EspAsyncDone() ESP.queued = false EspFrame() end

if type(LoopInGameThreadWithDelay) == "function" then
    LoopInGameThreadWithDelay(Config.ScanInterval, TickSafe)
else
    LoopAsync(Config.ScanInterval, function() ExecuteInGameThread(TickSafe) return false end)
end

if type(LoopInGameThreadAfterFrames) == "function" then
    LoopInGameThreadAfterFrames(1, EspFrame)
elseif type(LoopInGameThreadWithDelay) == "function" then
    LoopInGameThreadWithDelay(33, EspFrame)
else
    LoopAsync(33, function()
        if ESP.on and not ESP.queued then
            ESP.queued = true
            ExecuteInGameThread(EspAsyncDone)
        end
        return false
    end)
end

-- F1 liga/desliga a visão de itens (também com Shift/Ctrl/Alt segurado)
local function EspToggleSafe() SafeCall(EspToggle) end
local function OnF1() ExecuteInGameThread(EspToggleSafe) end
RegisterKeyBind(Key.F1, OnF1)
RegisterKeyBind(Key.F1, { ModifierKey.SHIFT }, OnF1)
RegisterKeyBind(Key.F1, { ModifierKey.CONTROL }, OnF1)
RegisterKeyBind(Key.F1, { ModifierKey.ALT }, OnF1)

-- Ctrl+F2 desfaz e sorteia tudo de novo
local function ResetSafe() SafeCall(ResetAll, GetPawn()) end
RegisterKeyBind(Key.F2, { ModifierKey.CONTROL }, function() ExecuteInGameThread(ResetSafe) end)

-- Shift+F2 (socorro): o que você ainda não pegou volta para o lugar original do jogo
Safe.RescueSafe = function() SafeCall(Safe.Rescue) end
RegisterKeyBind(Key.F2, { ModifierKey.SHIFT }, function() ExecuteInGameThread(Safe.RescueSafe) end)

-- F8 tira a barreira invisível da sua frente (também com Shift/Ctrl/Alt segurado)
RegisterKeyBind(Key.F8, HW.OnF8)
RegisterKeyBind(Key.F8, { ModifierKey.SHIFT }, HW.OnF8)
RegisterKeyBind(Key.F8, { ModifierKey.CONTROL }, HW.OnF8)
RegisterKeyBind(Key.F8, { ModifierKey.ALT }, HW.OnF8)

Log("Carregado (modo troca de lugares). Ctrl+F2 embaralha de novo, Shift+F2 socorro (o que falta volta ao lugar original), F1 mostra os itens, F8 tira barreira invisivel / diz o que tranca a porta. Arquivo: " .. STATE_FILE)
