local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Carregamento seguro da biblioteca Sirius Gen2
local Success, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/gen2"))()
end)

if not Success or not Rayfield then
    warn("[ESP Error] Falha ao carregar a biblioteca Sirius Gen2.")
    return
end

-- Carregamento dos módulos internos do DroneDefense
local AirVisuals, Ballistics, GunClient, AimAssistMod, NightVisionMod
pcall(function()
    local ddFolder = ReplicatedStorage:WaitForChild("DroneDefense", 5)
    if ddFolder then
        local shared = ddFolder:WaitForChild("Shared", 5)
        if shared then
            Ballistics = require(shared:WaitForChild("Ballistics"))
        end
    end
    local pScripts = LocalPlayer:WaitForChild("PlayerScripts", 5)
    if pScripts then
        local ddClient = pScripts:WaitForChild("DroneDefense", 5)
        if ddClient then
            AirVisuals = require(ddClient:WaitForChild("AirVisuals"))
            GunClient = require(ddClient:WaitForChild("GunClient"))
            AimAssistMod = require(ddClient:WaitForChild("AimAssist"))
            NightVisionMod = require(ddClient:WaitForChild("NightVision"))
        end
    end
end)

-- Criação da Janela Principal
local Window = Rayfield:CreateWindow({
    name = "DDDynamic Hub Pro",
    subtitle = "ESP + Aim + Drone TP",
    sidebarLayout = false
})

-- Coordenada Alvo fornecida
local TargetDroneCFrame = CFrame.new(
    -544.216, 92.8829, -1408.56,
    -0.994203, 0.0147921, -0.106498,
    0, 0.990491, 0.137575,
    0.10752, 0.136778, -0.984749
)

-- Tabela de Configurações
local Config = {
    Vehicle = {
        Highlight = false,
        Tracer = false,
        Distance = false,
        IgnoreOwn = true,
        IgnoreDestroyed = true,
        Color = Color3.fromRGB(0, 170, 255),
        DestroyedColor = Color3.fromRGB(110, 110, 110)
    },
    Drone = {
        Highlight = false,
        Tracer = false,
        Distance = false,
        LeadDot = false,
        TrackMissiles = false,
        Color = Color3.fromRGB(255, 85, 0)
    },
    MyDrone = {
        ShowBlueTracer = true,
        LockAtTarget = false,
        DetectedModel = nil
    },
    AimAssist = {
        Enabled = false,
        WindowDeg = 25,
        PullStrength = 3.0,
        FollowStrength = 0.95
    }
}

local TrackedObjects = {}
local HasDrawing = (typeof(Drawing) == "table" or typeof(Drawing) == "function") and Drawing.new ~= nil

-- Linha azul exclusiva para identificar o SEU drone
local MyDroneLine = nil
if HasDrawing then
    pcall(function()
        MyDroneLine = Drawing.new("Line")
        MyDroneLine.Visible = false
        MyDroneLine.Color = Color3.fromRGB(0, 110, 255) -- Azul forte
        MyDroneLine.Thickness = 2.5
        MyDroneLine.Transparency = 1
    end)
end

-- ==========================================
-- IDENTIFICAÇÃO E TELEPORTE DO PRÓPRIO DRONE
-- ==========================================

local function FindMyDrone()
    local ddd = Workspace:FindFirstChild("DDDynamic")
    if not ddd then return nil end

    local uid = LocalPlayer.UserId
    local uname = LocalPlayer.Name
    local bestCandidate = nil
    local shortestDist = math.huge

    for _, obj in ipairs(ddd:GetChildren()) do
        if obj:IsA("Model") and string.match(obj.Name, "^Drone_") then
            -- 1. Verifica atributos comuns de propriedade
            for _, attrVal in pairs(obj:GetAttributes()) do
                if attrVal == uid or attrVal == uname then
                    return obj
                end
            end

            -- 2. Verifica se algum ValueObject interno aponta para o jogador
            for _, desc in ipairs(obj:GetDescendants()) do
                if (desc:IsA("IntValue") or desc:IsA("NumberValue")) and desc.Value == uid then
                    return obj
                elseif desc:IsA("StringValue") and desc.Value == uname then
                    return obj
                end
            end

            -- 3. Fallback: se você estiver pilotando o drone, a câmera fica colada nele (< 25 studs)
            local vis = (AirVisuals and AirVisuals.visual) and AirVisuals.visual(obj) or obj
            local part = vis.PrimaryPart or obj.PrimaryPart
            if part then
                local dist = (Camera.CFrame.Position - part.Position).Magnitude
                if dist < 25 and dist < shortestDist then
                    shortestDist = dist
                    bestCandidate = obj
                end
            end
        end
    end

    return bestCandidate
end

local function TeleportMyDrone(targetCF)
    local drone = FindMyDrone()
    Config.MyDrone.DetectedModel = drone

    if not drone then
        Window:Notify({
            title = "Drone não encontrado",
            content = "Pilote ou spawne seu drone primeiro para identificá-lo.",
            duration = 4
        })
        return
    end

    pcall(function()
        -- Atualiza o atributo de voo caso o cliente leia dele
        if drone:GetAttribute("FlightFrame") ~= nil then
            drone:SetAttribute("FlightFrame", targetCF)
        end

        -- Move o modelo principal em DDDynamic
        drone:PivotTo(targetCF)
        for _, part in ipairs(drone:GetDescendants()) do
            if part:IsA("BasePart") then
                part.AssemblyLinearVelocity = Vector3.zero
                part.AssemblyAngularVelocity = Vector3.zero
            end
        end

        -- Move também a cópia visual gerenciada pelo AirVisuals (DDAirLocal)
        if AirVisuals and AirVisuals.visual then
            local vis = AirVisuals.visual(drone)
            if vis and vis ~= drone then
                vis:PivotTo(targetCF)
            end
        end
    end)

    Window:Notify({
        title = "Teleporte Executado",
        content = "Drone " .. drone.Name .. " movido para as coordenadas.",
        duration = 3
    })
end

-- ==========================================
-- MODIFICADOR DO AIM ASSIST NATIVO
-- ==========================================

local function ApplyAimAssistTuning()
    if not Config.AimAssist.Enabled then
        pcall(function()
            if AimAssistMod and AimAssistMod.set then
                AimAssistMod.set("Medium")
            end
        end)
        return
    end

    pcall(function()
        if AimAssistMod and AimAssistMod.set then
            AimAssistMod.set("High")
        end
        
        if type(getupvalues) == "function" and type(setupvalue) == "function" and AimAssistMod and AimAssistMod.step then
            for idx, upval in pairs(getupvalues(AimAssistMod.step)) do
                if type(upval) == "table" and upval.Window ~= nil and upval.Pull ~= nil then
                    local newTune = table.clone(upval)
                    newTune.Window = math.rad(Config.AimAssist.WindowDeg)
                    newTune.Keep = math.rad(Config.AimAssist.WindowDeg + 5)
                    newTune.Full = math.rad(Config.AimAssist.WindowDeg * 0.6)
                    newTune.Pull = Config.AimAssist.PullStrength
                    newTune.Follow = Config.AimAssist.FollowStrength
                    setupvalue(AimAssistMod.step, idx, newTune)
                    break
                end
            end
        end
    end)
end

-- ==========================================
-- INTERFACE DO USUÁRIO (SIRIUS GEN2)
-- ==========================================

-- ABA 1: MEU DRONE (IDENTIFICAÇÃO & TP)
local TabMyDrone = Window:CreateTab({ name = "Meu Drone (TP)" })
TabMyDrone:CreateSection({ name = "Identificação Visual" })

TabMyDrone:CreateToggle({
    name = "Linha Azul no Meu Drone",
    currentValue = true,
    flag = "MyDroneBlueLine",
    callback = function(v)
        Config.MyDrone.ShowBlueTracer = v
        if not v and MyDroneLine then
            MyDroneLine.Visible = false
        end
    end
})

TabMyDrone:CreateButton({
    name = "Verificar Drone Identificado",
    callback = function()
        local d = FindMyDrone()
        Config.MyDrone.DetectedModel = d
        if d then
            Window:Notify({
                title = "Drone Identificado!",
                content = "Modelo: " .. d.Name,
                duration = 4
            })
        else
            Window:Notify({
                title = "Nenhum Drone Detectado",
                content = "Entre no modo de voo do drone e tente novamente.",
                duration = 4
            })
        end
    end
})

TabMyDrone:CreateSection({ name = "Teleporte para Coordenada" })

TabMyDrone:CreateButton({
    name = "Teleportar Meu Drone (1x)",
    callback = function()
        TeleportMyDrone(TargetDroneCFrame)
    end
})

TabMyDrone:CreateToggle({
    name = "Fixar Drone na Coordenada (Loop)",
    currentValue = false,
    flag = "MyDroneLockTP",
    callback = function(v)
        Config.MyDrone.LockAtTarget = v
    end
})

-- ABA 2: ESP CARRO
local TabCar = Window:CreateTab({ name = "ESP Carro" })
TabCar:CreateSection({ name = "Controles - Vehicle" })

TabCar:CreateToggle({
    name = "Highlight (Contorno)",
    currentValue = false,
    flag = "CarHighlight",
    callback = function(v) Config.Vehicle.Highlight = v end
})

TabCar:CreateToggle({
    name = "Linha até o Objeto (Tracer)",
    currentValue = false,
    flag = "CarTracer",
    callback = function(v) Config.Vehicle.Tracer = v end
})

TabCar:CreateToggle({
    name = "Distância e Tripulação",
    currentValue = false,
    flag = "CarDistance",
    callback = function(v) Config.Vehicle.Distance = v end
})

TabCar:CreateToggle({
    name = "Ignorar Meu Próprio Carro",
    currentValue = true,
    flag = "CarIgnoreOwn",
    callback = function(v) Config.Vehicle.IgnoreOwn = v end
})

TabCar:CreateToggle({
    name = "Ocultar Veículos Destruídos",
    currentValue = true,
    flag = "CarIgnoreDestroyed",
    callback = function(v) Config.Vehicle.IgnoreDestroyed = v end
})

TabCar:CreateColorPicker({
    name = "Cor do ESP Carro",
    color = Config.Vehicle.Color,
    flag = "CarColor",
    callback = function(c)
        Config.Vehicle.Color = c
        for _, data in pairs(TrackedObjects) do
            if data.Type == "Vehicle" then
                if data.Highlight then data.Highlight.FillColor = c end
                if data.DistanceLabel then data.DistanceLabel.TextColor3 = c end
                if data.Tracer then data.Tracer.Color = c end
            end
        end
    end
})

-- ABA 3: ESP DRONE & AÉREO
local TabDrone = Window:CreateTab({ name = "ESP Drone" })
TabDrone:CreateSection({ name = "Controles - Drone & Aéreos" })

TabDrone:CreateToggle({
    name = "Highlight (Anti-Camuflagem Veil)",
    currentValue = false,
    flag = "DroneHighlight",
    callback = function(v) Config.Drone.Highlight = v end
})

TabDrone:CreateToggle({
    name = "Linha até o Objeto (Tracer)",
    currentValue = false,
    flag = "DroneTracer",
    callback = function(v) Config.Drone.Tracer = v end
})

TabDrone:CreateToggle({
    name = "Distância e Velocidade (st/s)",
    currentValue = false,
    flag = "DroneDistance",
    callback = function(v) Config.Drone.Distance = v end
})

TabDrone:CreateToggle({
    name = "Ponto de Predição (Lead Dot)",
    currentValue = false,
    flag = "DroneLead",
    callback = function(v) Config.Drone.LeadDot = v end
})

TabDrone:CreateToggle({
    name = "Incluir Mísseis e Interceptadores",
    currentValue = false,
    flag = "DroneMissiles",
    callback = function(v) Config.Drone.TrackMissiles = v end
})

TabDrone:CreateColorPicker({
    name = "Cor do ESP Drone",
    color = Config.Drone.Color,
    flag = "DroneColor",
    callback = function(c)
        Config.Drone.Color = c
        for _, data in pairs(TrackedObjects) do
            if data.Type == "Drone" then
                if data.Highlight then data.Highlight.FillColor = c end
                if data.DistanceLabel then data.DistanceLabel.TextColor3 = c end
                if data.Tracer then data.Tracer.Color = c end
            end
        end
    end
})

-- ABA 4: AIM ASSIST & EXTRAS
local TabAim = Window:CreateTab({ name = "Aim & Extras" })
TabAim:CreateSection({ name = "Modificador de Aim Assist (GunADS)" })

TabAim:CreateToggle({
    name = "Ativar Modificador de Aim Assist",
    currentValue = false,
    flag = "AimModEnable",
    callback = function(v)
        Config.AimAssist.Enabled = v
        ApplyAimAssistTuning()
    end
})

TabAim:CreateSlider({
    name = "Ângulo de Captura (FOV)",
    range = {5, 60},
    increment = 1,
    suffix = "°",
    currentValue = 25,
    flag = "AimModWindow",
    callback = function(v)
        Config.AimAssist.WindowDeg = v
        if Config.AimAssist.Enabled then ApplyAimAssistTuning() end
    end
})

TabAim:CreateSlider({
    name = "Força de Puxada (Pull)",
    range = {0.5, 10.0},
    increment = 0.5,
    suffix = "x",
    currentValue = 3.0,
    flag = "AimModPull",
    callback = function(v)
        Config.AimAssist.PullStrength = v
        if Config.AimAssist.Enabled then ApplyAimAssistTuning() end
    end
})

TabAim:CreateSlider({
    name = "Acompanhamento (Follow)",
    range = {0.5, 1.0},
    increment = 0.05,
    suffix = "",
    currentValue = 0.95,
    flag = "AimModFollow",
    callback = function(v)
        Config.AimAssist.FollowStrength = v
        if Config.AimAssist.Enabled then ApplyAimAssistTuning() end
    end
})

TabAim:CreateSection({ name = "Visão e Ambiente" })

TabAim:CreateToggle({
    name = "Visão Noturna Irrestrita",
    currentValue = false,
    flag = "NightVisionToggle",
    callback = function(v)
        if NightVisionMod and NightVisionMod.set then
            NightVisionMod.set(v)
        end
    end
})

-- ==========================================
-- SISTEMA DE ESP E CÁLCULOS VISUAIS
-- ==========================================

local function GetObjectType(name)
    if string.match(name, "^Vehicle") then
        return "Vehicle"
    elseif string.match(name, "^Drone") then
        return "Drone"
    elseif string.match(name, "^Missile_") or string.match(name, "^Interceptor_") then
        return "Missile"
    end
    return nil
end

local function IsLocalPlayerVehicle(vehicleModel)
    local uid = LocalPlayer.UserId
    if vehicleModel:GetAttribute("DriveOwner") == uid
        or vehicleModel:GetAttribute("DriverUserId") == uid
        or vehicleModel:GetAttribute("GunnerUserId") == uid then
        return true
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.SeatPart and hum.SeatPart:IsDescendantOf(vehicleModel) then
        return true
    end
    return false
end

local function GetCrewInfo(vehicleModel)
    local driverId = vehicleModel:GetAttribute("DriverUserId")
    local gunnerId = vehicleModel:GetAttribute("GunnerUserId")
    local names = {}

    if type(driverId) == "number" then
        local p = Players:GetPlayerByUserId(driverId)
        if p then table.insert(names, p.Name) end
    end
    if type(gunnerId) == "number" and gunnerId ~= driverId then
        local p = Players:GetPlayerByUserId(gunnerId)
        if p then table.insert(names, p.Name) end
    end

    if #names > 0 then
        return " [" .. table.concat(names, ", ") .. "]"
    end
    return ""
end

local function GetVisualModel(obj, forceReveal)
    local vis = obj
    if AirVisuals and AirVisuals.visual then
        local ok, v = pcall(function() return AirVisuals.visual(obj) end)
        if ok and v then vis = v end
    end

    if forceReveal and obj:GetAttribute("Veil") == true then
        for _, part in ipairs(vis:GetDescendants()) do
            if part:IsA("BasePart") and part.Transparency < 1 then
                part.LocalTransparencyModifier = 0.5
            end
        end
    end

    return vis
end

local function GetLeadPosition(obj, currentPos)
    if not (Ballistics and GunClient and GunClient.Own) then return nil end
    local ok, leadPos = pcall(function()
        local own = GunClient.Own
        local gun = own and own.M and own.M.Gun
        if not gun or gun.Missile then return nil end

        local _, barrelPos = GunClient.barrel()
        if not barrelPos then return nil end

        local vel = AirVisuals and AirVisuals.velocity and AirVisuals.velocity(obj)
        if not vel then
            vel = obj:GetAttribute("FlightVelocity")
        end
        if typeof(vel) ~= "Vector3" or vel.Magnitude < 1 then return nil end

        return Ballistics.lead(barrelPos, currentPos, vel, gun.Velocity, gun.Drag, gun.Gravity, gun.Range)
    end)
    if ok then return leadPos end
    return nil
end

local function GetTargetPosition(obj, visualModel)
    local target = visualModel or obj
    if not target or not target.Parent then return nil end
    if target:IsA("Model") then
        if target.PrimaryPart then
            return target.PrimaryPart.Position
        end
        local ok, cf = pcall(function() return target:GetBoundingBox() end)
        if ok and cf then return cf.Position end
    elseif target:IsA("BasePart") then
        return target.Position
    end
    return nil
end

local function RemoveESP(obj)
    local data = TrackedObjects[obj]
    if not data then return end

    if data.Highlight then pcall(function() data.Highlight:Destroy() end) end
    if data.Billboard then pcall(function() data.Billboard:Destroy() end) end
    if data.Tracer then
        pcall(function()
            data.Tracer.Visible = false
            data.Tracer:Remove()
        end)
    end
    if data.LeadCircle then
        pcall(function()
            data.LeadCircle.Visible = false
            data.LeadCircle:Remove()
        end)
    end
    if data.AncestryConn then data.AncestryConn:Disconnect() end

    TrackedObjects[obj] = nil
end

local function RegisterObject(obj)
    if TrackedObjects[obj] then return end
    if not (obj:IsA("Model") or obj:IsA("BasePart")) then return end

    local objType = GetObjectType(obj.Name)
    if not objType then return end

    local color = (objType == "Vehicle") and Config.Vehicle.Color or Config.Drone.Color
    local entry = {
        Type = objType,
        Object = obj
    }

    local okHl, hl = pcall(function()
        local h = Instance.new("Highlight")
        h.Name = "ESPHighlight"
        h.FillColor = color
        h.OutlineColor = Color3.new(1, 1, 1)
        h.FillTransparency = 0.6
        h.OutlineTransparency = 0.1
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Enabled = false
        h.Adornee = obj
        h.Parent = CoreGui
        return h
    end)
    if okHl then entry.Highlight = hl end

    local okBb, bb, lbl = pcall(function()
        local b = Instance.new("BillboardGui")
        b.Name = "ESPDistance"
        b.Size = UDim2.new(0, 220, 0, 40)
        b.StudsOffset = Vector3.new(0, 3.5, 0)
        b.AlwaysOnTop = true
        b.Enabled = false
        b.Adornee = obj
        b.Parent = CoreGui

        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, 0, 1, 0)
        l.BackgroundTransparency = 1
        l.TextColor3 = color
        l.TextStrokeColor3 = Color3.new(0, 0, 0)
        l.TextStrokeTransparency = 0.15
        l.TextSize = 13
        l.Font = Enum.Font.GothamBold
        l.Text = obj.Name
        l.Parent = b
        return b, l
    end)
    if okBb then
        entry.Billboard = bb
        entry.DistanceLabel = lbl
    end

    if HasDrawing then
        local okTr, line = pcall(function()
            local l = Drawing.new("Line")
            l.Visible = false
            l.Color = color
            l.Thickness = 1.5
            l.Transparency = 0.85
            return l
        end)
        if okTr then entry.Tracer = line end

        if objType == "Drone" or objType == "Missile" then
            local okLd, circle = pcall(function()
                local c = Drawing.new("Circle")
                c.Visible = false
                c.Color = Color3.fromRGB(255, 255, 0)
                c.Radius = 6
                c.Thickness = 2
                c.Filled = false
                return c
            end)
            if okLd then entry.LeadCircle = circle end
        end
    end

    entry.AncestryConn = obj.AncestryChanged:Connect(function(_, parent)
        if not parent then
            RemoveESP(obj)
        end
    end)

    TrackedObjects[obj] = entry
end

local function SetupFolderMonitor()
    local targetFolder = Workspace:FindFirstChild("DDDynamic")
    
    if not targetFolder then
        task.spawn(function()
            targetFolder = Workspace:WaitForChild("DDDynamic", 60)
            if targetFolder then
                for _, child in ipairs(targetFolder:GetChildren()) do
                    RegisterObject(child)
                end
                targetFolder.ChildAdded:Connect(RegisterObject)
                targetFolder.ChildRemoved:Connect(RemoveESP)
            end
        end)
        return
    end

    for _, child in ipairs(targetFolder:GetChildren()) do
        RegisterObject(child)
    end

    targetFolder.ChildAdded:Connect(RegisterObject)
    targetFolder.ChildRemoved:Connect(RemoveESP)
end

local function HideEntryVisuals(data)
    if data.Highlight then data.Highlight.Enabled = false end
    if data.Billboard then data.Billboard.Enabled = false end
    if data.Tracer then data.Tracer.Visible = false end
    if data.LeadCircle then data.LeadCircle.Visible = false end
end

-- Loop principal de atualização visual e teleporte
RunService.RenderStepped:Connect(function()
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)

    -- Atualiza detecção e linha azul do SEU drone
    local myDrone = Config.MyDrone.DetectedModel
    if not (myDrone and myDrone.Parent) then
        myDrone = FindMyDrone()
        Config.MyDrone.DetectedModel = myDrone
    end

    if myDrone and myDrone.Parent then
        -- Se o modo Fixar (Loop) estiver ativo, mantém o drone nas coordenadas
        if Config.MyDrone.LockAtTarget then
            pcall(function()
                if myDrone:GetAttribute("FlightFrame") ~= nil then
                    myDrone:SetAttribute("FlightFrame", TargetDroneCFrame)
                end
                myDrone:PivotTo(TargetDroneCFrame)
                local vis = GetVisualModel(myDrone, false)
                if vis and vis ~= myDrone then
                    vis:PivotTo(TargetDroneCFrame)
                end
            end)
        end

        -- Desenha a linha azul até o seu drone
        if MyDroneLine and Config.MyDrone.ShowBlueTracer then
            local vis = GetVisualModel(myDrone, false)
            local pos = GetTargetPosition(myDrone, vis)
            if pos then
                local screenPos, onScreen = Camera:WorldToViewportPoint(pos)
                if onScreen and screenPos.Z > 0 then
                    MyDroneLine.From = screenCenter
                    MyDroneLine.To = Vector2.new(screenPos.X, screenPos.Y)
                    MyDroneLine.Visible = true
                else
                    MyDroneLine.Visible = false
                end
            else
                MyDroneLine.Visible = false
            end
        elseif MyDroneLine then
            MyDroneLine.Visible = false
        end
    elseif MyDroneLine then
        MyDroneLine.Visible = false
    end

    -- Atualiza os demais ESPs
    for obj, data in pairs(TrackedObjects) do
        if not obj or not obj.Parent then
            RemoveESP(obj)
            continue
        end

        if data.Type == "Missile" and not Config.Drone.TrackMissiles then
            HideEntryVisuals(data)
            continue
        end

        if data.Type == "Vehicle" then
            if Config.Vehicle.IgnoreOwn and IsLocalPlayerVehicle(obj) then
                HideEntryVisuals(data)
                continue
            end
            if Config.Vehicle.IgnoreDestroyed and obj:GetAttribute("State") == "Destroyed" then
                HideEntryVisuals(data)
                continue
            end
        end

        local cfg = (data.Type == "Vehicle") and Config.Vehicle or Config.Drone
        local isAirTarget = (data.Type == "Drone" or data.Type == "Missile")
        local visualModel = isAirTarget and GetVisualModel(obj, cfg.Highlight) or obj
        local targetPos = GetTargetPosition(obj, visualModel)

        if not targetPos then
            HideEntryVisuals(data)
            continue
        end

        local activeColor = cfg.Color
        if data.Type == "Vehicle" and obj:GetAttribute("State") == "Destroyed" then
            activeColor = Config.Vehicle.DestroyedColor
        end

        if data.Highlight then
            if data.Highlight.Adornee ~= visualModel then
                data.Highlight.Adornee = visualModel
            end
            data.Highlight.FillColor = activeColor
            data.Highlight.Enabled = cfg.Highlight
        end

        local distance = math.floor((Camera.CFrame.Position - targetPos).Magnitude)
        if data.Billboard and data.DistanceLabel then
            if data.Billboard.Adornee ~= visualModel then
                data.Billboard.Adornee = visualModel
            end
            data.DistanceLabel.TextColor3 = activeColor
            data.Billboard.Enabled = cfg.Distance

            if cfg.Distance then
                local infoText = ""
                if data.Type == "Vehicle" then
                    local crew = GetCrewInfo(obj)
                    local stateTag = (obj:GetAttribute("State") == "Destroyed") and " (Destruído)" or ""
                    infoText = string.format("%s%s%s\n[%d studs]", obj.Name, crew, stateTag, distance)
                else
                    local isMineTag = (obj == myDrone) and " [MEU DRONE]" or ""
                    local vel = obj:GetAttribute("FlightVelocity")
                    local veilTag = (obj:GetAttribute("Veil") == true) and " [CAMUFLADO]" or ""
                    if typeof(vel) == "Vector3" then
                        infoText = string.format("%s%s%s\n[%d studs | %d st/s]", obj.Name, isMineTag, veilTag, distance, math.floor(vel.Magnitude))
                    else
                        infoText = string.format("%s%s%s\n[%d studs]", obj.Name, isMineTag, veilTag, distance)
                    end
                end
                data.DistanceLabel.Text = infoText
            end
        end

        if data.Tracer then
            data.Tracer.Color = activeColor
            if cfg.Tracer and obj ~= myDrone then
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPos)
                if onScreen and screenPos.Z > 0 then
                    data.Tracer.From = screenCenter
                    data.Tracer.To = Vector2.new(screenPos.X, screenPos.Y)
                    data.Tracer.Visible = true
                else
                    data.Tracer.Visible = false
                end
            else
                data.Tracer.Visible = false
            end
        end

        if data.LeadCircle then
            if cfg.LeadDot and obj ~= myDrone then
                local leadPos = GetLeadPosition(obj, targetPos)
                if leadPos then
                    local leadScreen, onScreen = Camera:WorldToViewportPoint(leadPos)
                    if onScreen and leadScreen.Z > 0 then
                        data.LeadCircle.Position = Vector2.new(leadScreen.X, leadScreen.Y)
                        data.LeadCircle.Visible = true
                    else
                        data.LeadCircle.Visible = false
                    end
                else
                    data.LeadCircle.Visible = false
                end
            else
                data.LeadCircle.Visible = false
            end
        end
    end
end)

SetupFolderMonitor()
