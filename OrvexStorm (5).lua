local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Success, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/gen2"))()
end)

if not Success or not Rayfield then
    warn("[OrvexStorm] Failed to load Sirius Gen2.")
    return
end

local HUB_NAME = "OrvexStorm"
local CONFIG_FILE = "OrvexStorm_Config.json"

local Config = {
    Language = "PT",
    Unloaded = false,
    HiddenAll = false,
    HideKey = "RightShift",
    Vehicle = {
        Highlight = false,
        Tracer = false,
        Distance = false,
        ShowAI = true,
        IgnoreOwn = false,
        IgnoreDestroyed = false,
        Color = Color3.fromRGB(0, 170, 255),
        AIColor = Color3.fromRGB(0, 220, 180),
        DestroyedColor = Color3.fromRGB(115, 115, 115)
    },
    Drone = {
        Highlight = false,
        Tracer = false,
        Distance = false,
        LeadDot = false,
        ShowAI = true,
        TrackMissiles = false,
        ShowMyDroneLine = true,
        Color = Color3.fromRGB(255, 85, 0),
        AIColor = Color3.fromRGB(255, 170, 0)
    },
    Combat = {
        AimModEnabled = false,
        WindowDeg = 25,
        PullStrength = 3.0,
        FollowStrength = 0.95,
        NoRecoil = false
    },
    Vision = {
        NightVision = false,
        CustomFOVEnabled = false,
        TargetFOV = 70
    },
    Settings = {
        TracerThickness = 1.2,
        TextSize = 13,
        MaxDistance = 8000,
        AntiClutter = true,
        MobileHideBtn = true
    }
}

-- ==========================================
-- SALVAR E CARREGAR CONFIGURAÇÃO (JSON)
-- ==========================================

local function ColorToTable(c)
    return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) }
end

local function TableToColor(t, fallback)
    if type(t) == "table" and #t == 3 then
        return Color3.fromRGB(t[1], t[2], t[3])
    end
    return fallback
end

local function SaveConfig()
    if type(writefile) ~= "function" then return false end
    local payload = {
        Language = Config.Language,
        HideKey = Config.HideKey,
        Vehicle = {
            Highlight = Config.Vehicle.Highlight,
            Tracer = Config.Vehicle.Tracer,
            Distance = Config.Vehicle.Distance,
            ShowAI = Config.Vehicle.ShowAI,
            IgnoreOwn = Config.Vehicle.IgnoreOwn,
            IgnoreDestroyed = Config.Vehicle.IgnoreDestroyed,
            Color = ColorToTable(Config.Vehicle.Color),
            AIColor = ColorToTable(Config.Vehicle.AIColor)
        },
        Drone = {
            Highlight = Config.Drone.Highlight,
            Tracer = Config.Drone.Tracer,
            Distance = Config.Drone.Distance,
            LeadDot = Config.Drone.LeadDot,
            ShowAI = Config.Drone.ShowAI,
            TrackMissiles = Config.Drone.TrackMissiles,
            ShowMyDroneLine = Config.Drone.ShowMyDroneLine,
            Color = ColorToTable(Config.Drone.Color),
            AIColor = ColorToTable(Config.Drone.AIColor)
        },
        Combat = {
            AimModEnabled = Config.Combat.AimModEnabled,
            WindowDeg = Config.Combat.WindowDeg,
            PullStrength = Config.Combat.PullStrength,
            FollowStrength = Config.Combat.FollowStrength,
            NoRecoil = Config.Combat.NoRecoil
        },
        Vision = {
            NightVision = Config.Vision.NightVision,
            CustomFOVEnabled = Config.Vision.CustomFOVEnabled,
            TargetFOV = Config.Vision.TargetFOV
        },
        Settings = {
            TracerThickness = Config.Settings.TracerThickness,
            TextSize = Config.Settings.TextSize,
            MaxDistance = Config.Settings.MaxDistance,
            AntiClutter = Config.Settings.AntiClutter,
            MobileHideBtn = Config.Settings.MobileHideBtn
        }
    }
    local ok, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
    if ok and encoded then
        pcall(function() writefile(CONFIG_FILE, encoded) end)
        return true
    end
    return false
end

local function LoadConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return false end
    local exists = false
    pcall(function() exists = isfile(CONFIG_FILE) end)
    if not exists then return false end

    local ok, raw = pcall(function() return readfile(CONFIG_FILE) end)
    if not ok or type(raw) ~= "string" then return false end

    local decOk, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not decOk or type(data) ~= "table" then return false end

    if data.Language == "PT" or data.Language == "EN" then Config.Language = data.Language end
    if type(data.HideKey) == "string" then Config.HideKey = data.HideKey end

    if type(data.Vehicle) == "table" then
        if data.Vehicle.Highlight ~= nil then Config.Vehicle.Highlight = data.Vehicle.Highlight end
        if data.Vehicle.Tracer ~= nil then Config.Vehicle.Tracer = data.Vehicle.Tracer end
        if data.Vehicle.Distance ~= nil then Config.Vehicle.Distance = data.Vehicle.Distance end
        if data.Vehicle.ShowAI ~= nil then Config.Vehicle.ShowAI = data.Vehicle.ShowAI end
        if data.Vehicle.IgnoreOwn ~= nil then Config.Vehicle.IgnoreOwn = data.Vehicle.IgnoreOwn end
        if data.Vehicle.IgnoreDestroyed ~= nil then Config.Vehicle.IgnoreDestroyed = data.Vehicle.IgnoreDestroyed end
        Config.Vehicle.Color = TableToColor(data.Vehicle.Color, Config.Vehicle.Color)
        Config.Vehicle.AIColor = TableToColor(data.Vehicle.AIColor, Config.Vehicle.AIColor)
    end

    if type(data.Drone) == "table" then
        if data.Drone.Highlight ~= nil then Config.Drone.Highlight = data.Drone.Highlight end
        if data.Drone.Tracer ~= nil then Config.Drone.Tracer = data.Drone.Tracer end
        if data.Drone.Distance ~= nil then Config.Drone.Distance = data.Drone.Distance end
        if data.Drone.LeadDot ~= nil then Config.Drone.LeadDot = data.Drone.LeadDot end
        if data.Drone.ShowAI ~= nil then Config.Drone.ShowAI = data.Drone.ShowAI end
        if data.Drone.TrackMissiles ~= nil then Config.Drone.TrackMissiles = data.Drone.TrackMissiles end
        if data.Drone.ShowMyDroneLine ~= nil then Config.Drone.ShowMyDroneLine = data.Drone.ShowMyDroneLine end
        Config.Drone.Color = TableToColor(data.Drone.Color, Config.Drone.Color)
        Config.Drone.AIColor = TableToColor(data.Drone.AIColor, Config.Drone.AIColor)
    end

    if type(data.Combat) == "table" then
        if data.Combat.AimModEnabled ~= nil then Config.Combat.AimModEnabled = data.Combat.AimModEnabled end
        if type(data.Combat.WindowDeg) == "number" then Config.Combat.WindowDeg = data.Combat.WindowDeg end
        if type(data.Combat.PullStrength) == "number" then Config.Combat.PullStrength = data.Combat.PullStrength end
        if type(data.Combat.FollowStrength) == "number" then Config.Combat.FollowStrength = data.Combat.FollowStrength end
        if data.Combat.NoRecoil ~= nil then Config.Combat.NoRecoil = data.Combat.NoRecoil end
    end

    if type(data.Vision) == "table" then
        if data.Vision.NightVision ~= nil then Config.Vision.NightVision = data.Vision.NightVision end
        if data.Vision.CustomFOVEnabled ~= nil then Config.Vision.CustomFOVEnabled = data.Vision.CustomFOVEnabled end
        if type(data.Vision.TargetFOV) == "number" then Config.Vision.TargetFOV = data.Vision.TargetFOV end
    end

    if type(data.Settings) == "table" then
        if type(data.Settings.TracerThickness) == "number" then Config.Settings.TracerThickness = data.Settings.TracerThickness end
        if type(data.Settings.TextSize) == "number" then Config.Settings.TextSize = data.Settings.TextSize end
        if type(data.Settings.MaxDistance) == "number" then Config.Settings.MaxDistance = data.Settings.MaxDistance end
        if data.Settings.AntiClutter ~= nil then Config.Settings.AntiClutter = data.Settings.AntiClutter end
        if data.Settings.MobileHideBtn ~= nil then Config.Settings.MobileHideBtn = data.Settings.MobileHideBtn end
    end

    return true
end

LoadConfig()

-- ==========================================
-- TRADUÇÕES CURTAS E DIRETAS
-- ==========================================

local Locales = {
    PT = {
        Subtitle = "ESP & Combate",
        TabCar = "Carros",
        SecCar = "Visual",
        SecCarFilter = "Filtros",
        CarHl = "Highlight",
        CarTr = "Linhas",
        CarDist = "Nomes / Dist.",
        CarShowAI = "Mostrar IA",
        CarIgnOwn = "Ignorar Meu Carro",
        CarIgnDest = "Ocultar Destruídos",
        CarColor = "Cor Jogadores",
        CarAIColor = "Cor IA",
        
        TabDrone = "Drones",
        SecDrone = "Visual",
        SecDroneFilter = "Filtros",
        DroneHl = "Highlight",
        DroneTr = "Linhas",
        DroneDist = "Nomes / Dist.",
        DroneLead = "Predição (Lead)",
        DroneMyLine = "Linha Meu Drone",
        DroneShowAI = "Mostrar IA",
        DroneMissiles = "Mísseis / Interc.",
        DroneColor = "Cor Jogadores",
        DroneAIColor = "Cor IA",
        
        TabCombat = "Combate",
        SecAim = "Aim Assist",
        AimEnable = "Ativar Aim Mod",
        AimFov = "FOV Captura",
        AimPull = "Força Pull",
        AimFollow = "Follow Alvo",
        SecRecoil = "Arma",
        NoRecoil = "No Recoil",
        
        TabVision = "Visão",
        SecVision = "Câmera",
        NightVis = "Visão Noturna",
        FovEnable = "Forçar FOV",
        FovSlider = "Valor FOV",
        
        TabSettings = "Config",
        SecLang = "Geral",
        LangDrop = "Idioma",
        HideKeyDrop = "Tecla Ocultar Tudo",
        MobileBtnToggle = "Botão Ocultar (Mobile)",
        HideNowBtn = "Ocultar / Mostrar Tudo",
        
        SecVisualTune = "Otimização ESP",
        AntiClutterToggle = "Anti-Poluição",
        MaxDistSlider = "Distância Máx.",
        TextSizeSlider = "Tamanho Texto",
        TracerThickSlider = "Espessura Linha",
        
        SecProfile = "Perfil",
        SaveBtn = "Salvar Config",
        LoadBtn = "Carregar Config",
        ResetBtn = "Resetar Padrão",
        UnloadBtn = "Descarregar Hub",
        
        NotifySaved = "Configuração salva!",
        NotifyLoaded = "Configuração carregada!",
        NotifyHidden = "Oculto. Pressione a tecla ou o botão para voltar.",
        
        MyDrone = "Meu Drone",
        AITag = " [IA]",
        DestroyedTag = " [Destruído]",
        StealthTag = " [Camuflado]",
        Vehicles = {
            ["Pickup"] = "Picape",
            ["GAZ66"] = "GAZ-66",
            ["ZPUUnimog"] = "Unimog ZPU",
            ["HMMWV"] = "Humvee",
            ["MTLBZU"] = "MT-LB AA",
            ["ZSU57"] = "ZSU-57-2",
            ["Strela1"] = "Strela-1",
            ["Strela10"] = "Strela-10",
            ["Strela10M3"] = "Strela-10M3",
            ["Chaparral"] = "Chaparral",
            ["Carrier"] = "Transportador",
            ["Crotale"] = "Crotale",
            ["S125"] = "S-125",
            ["Default"] = "Veículo"
        },
        Drones = {
            ["shahed_136"] = "Shahed-136",
            ["shahed_131"] = "Shahed-131",
            ["lancet"] = "Lancet",
            ["fpv"] = "FPV",
            ["quad"] = "Quadricóptero",
            ["interceptor"] = "Interceptador",
            ["ShahedGeneric"] = "Shahed",
            ["FPVGeneric"] = "FPV",
            ["LancetGeneric"] = "Lancet",
            ["Default"] = "Drone",
            ["Interceptor"] = "Interceptador",
            ["Missile"] = "Míssil",
            ["Target"] = "Alvo"
        }
    },
    EN = {
        Subtitle = "ESP & Combat",
        TabCar = "Vehicles",
        SecCar = "Visuals",
        SecCarFilter = "Filters",
        CarHl = "Highlight",
        CarTr = "Tracers",
        CarDist = "Names / Dist.",
        CarShowAI = "Show AI",
        CarIgnOwn = "Ignore Own",
        CarIgnDest = "Hide Destroyed",
        CarColor = "Players Color",
        CarAIColor = "AI Color",
        
        TabDrone = "Drones",
        SecDrone = "Visuals",
        SecDroneFilter = "Filters",
        DroneHl = "Highlight",
        DroneTr = "Tracers",
        DroneDist = "Names / Dist.",
        DroneLead = "Lead Dot",
        DroneMyLine = "My Drone Line",
        DroneShowAI = "Show AI",
        DroneMissiles = "Missiles / Interc.",
        DroneColor = "Players Color",
        DroneAIColor = "AI Color",
        
        TabCombat = "Combat",
        SecAim = "Aim Assist",
        AimEnable = "Enable Aim Mod",
        AimFov = "Capture FOV",
        AimPull = "Pull Strength",
        AimFollow = "Target Follow",
        SecRecoil = "Weapon",
        NoRecoil = "No Recoil",
        
        TabVision = "Vision",
        SecVision = "Camera",
        NightVis = "Night Vision",
        FovEnable = "Force FOV",
        FovSlider = "FOV Value",
        
        TabSettings = "Settings",
        SecLang = "General",
        LangDrop = "Language",
        HideKeyDrop = "Hide All Key",
        MobileBtnToggle = "Hide Button (Mobile)",
        HideNowBtn = "Toggle Hide All",
        
        SecVisualTune = "ESP Optimization",
        AntiClutterToggle = "Anti-Clutter",
        MaxDistSlider = "Max Distance",
        TextSizeSlider = "Text Size",
        TracerThickSlider = "Line Thickness",
        
        SecProfile = "Profile",
        SaveBtn = "Save Config",
        LoadBtn = "Load Config",
        ResetBtn = "Reset Default",
        UnloadBtn = "Unload Hub",
        
        NotifySaved = "Config saved!",
        NotifyLoaded = "Config loaded!",
        NotifyHidden = "Hidden. Press key or button to restore.",
        
        MyDrone = "My Drone",
        AITag = " [AI]",
        DestroyedTag = " [Destroyed]",
        StealthTag = " [Stealth]",
        Vehicles = {
            ["Pickup"] = "Pickup",
            ["GAZ66"] = "GAZ-66",
            ["ZPUUnimog"] = "Unimog ZPU",
            ["HMMWV"] = "Humvee",
            ["MTLBZU"] = "MT-LB AA",
            ["ZSU57"] = "ZSU-57-2",
            ["Strela1"] = "Strela-1",
            ["Strela10"] = "Strela-10",
            ["Strela10M3"] = "Strela-10M3",
            ["Chaparral"] = "Chaparral",
            ["Carrier"] = "Carrier",
            ["Crotale"] = "Crotale",
            ["S125"] = "S-125",
            ["Default"] = "Vehicle"
        },
        Drones = {
            ["shahed_136"] = "Shahed-136",
            ["shahed_131"] = "Shahed-131",
            ["lancet"] = "Lancet",
            ["fpv"] = "FPV",
            ["quad"] = "Quadcopter",
            ["interceptor"] = "Interceptor",
            ["ShahedGeneric"] = "Shahed",
            ["FPVGeneric"] = "FPV",
            ["LancetGeneric"] = "Lancet",
            ["Default"] = "Drone",
            ["Interceptor"] = "Interceptor",
            ["Missile"] = "Missile",
            ["Target"] = "Target"
        }
    }
}

local function L()
    return Locales[Config.Language] or Locales.PT
end

local TrackedObjects = {}
local Connections = {}
local HasDrawing = (typeof(Drawing) == "table" or typeof(Drawing) == "function") and Drawing.new ~= nil

local function GetCleanDisplayName(obj, objType)
    local lang = L()
    if objType == "Vehicle" then
        local kind = obj:GetAttribute("Kind")
        if type(kind) == "string" and lang.Vehicles[kind] then
            return lang.Vehicles[kind]
        end
        return lang.Vehicles.Default
    elseif objType == "Drone" then
        local machine = obj:GetAttribute("Machine")
        if type(machine) == "string" then
            if lang.Drones[machine] then
                return lang.Drones[machine]
            end
            local lower = string.lower(machine)
            if string.find(lower, "shahed") then return lang.Drones.ShahedGeneric end
            if string.find(lower, "fpv") or string.find(lower, "quad") then return lang.Drones.FPVGeneric end
            if string.find(lower, "lancet") then return lang.Drones.LancetGeneric end
        end
        return lang.Drones.Default
    elseif objType == "Missile" then
        if string.match(obj.Name, "^Interceptor_") or obj:GetAttribute("Interceptor") ~= nil then
            return lang.Drones.Interceptor
        end
        return lang.Drones.Missile
    end
    return lang.Drones.Target
end

-- Módulos internos
local AirVisuals, Ballistics, GunClient, AimAssistMod, NightVisionMod, DronePredictMod
local OriginalKick = nil

task.spawn(function()
    pcall(function()
        local ddFolder = ReplicatedStorage:WaitForChild("DroneDefense", 10)
        if ddFolder then
            local shared = ddFolder:WaitForChild("Shared", 10)
            if shared then
                Ballistics = require(shared:WaitForChild("Ballistics"))
            end
        end
        local pScripts = LocalPlayer:WaitForChild("PlayerScripts", 10)
        if pScripts then
            local ddClient = pScripts:WaitForChild("DroneDefense", 10)
            if ddClient then
                AirVisuals = require(ddClient:WaitForChild("AirVisuals"))
                GunClient = require(ddClient:WaitForChild("GunClient"))
                AimAssistMod = require(ddClient:WaitForChild("AimAssist"))
                NightVisionMod = require(ddClient:WaitForChild("NightVision"))
                DronePredictMod = require(ddClient:WaitForChild("DronePredict"))
                if GunClient and GunClient.kick then
                    OriginalKick = GunClient.kick
                end
            end
        end
    end)
end)

-- ==========================================
-- GERENCIAMENTO DE UI E MODO OCULTAR TUDO
-- ==========================================

local function GetSiriusGuis()
    local found = {}
    local containers = { CoreGui }
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then table.insert(containers, hui) end
    end
    local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pGui then table.insert(containers, pGui) end

    for _, container in ipairs(containers) do
        for _, gui in ipairs(container:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Name ~= "OrvexMobileToggleGui" then
                local isSirius = false
                if string.find(gui.Name, "Rayfield") or string.find(gui.Name, "Sirius") or gui.Name == HUB_NAME then
                    isSirius = true
                else
                    for _, desc in ipairs(gui:GetDescendants()) do
                        if desc:IsA("TextLabel") and desc.Text == HUB_NAME then
                            isSirius = true
                            break
                        end
                    end
                end
                if isSirius then
                    table.insert(found, gui)
                end
            end
        end
    end
    return found
end

local function DestroyOldSiriusGuis()
    for _, gui in ipairs(GetSiriusGuis()) do
        pcall(function() gui:Destroy() end)
    end
end

local MyDroneLine = nil
if HasDrawing then
    pcall(function()
        MyDroneLine = Drawing.new("Line")
        MyDroneLine.Visible = false
        MyDroneLine.Color = Color3.fromRGB(0, 115, 255)
        MyDroneLine.Thickness = 2
        MyDroneLine.Transparency = 0.9
    end)
end

local function HideEntryVisuals(data)
    if data.Highlight and data.Highlight.Enabled then data.Highlight.Enabled = false end
    if data.TextLabel and data.TextLabel.Visible then data.TextLabel.Visible = false end
    if data.Tracer and data.Tracer.Visible then data.Tracer.Visible = false end
    if data.LeadCircle and data.LeadCircle.Visible then data.LeadCircle.Visible = false end
end

local MobileToggleGui = nil
local MobileToggleBtn = nil

local function SetHideAll(state)
    Config.HiddenAll = state
    for _, gui in ipairs(GetSiriusGuis()) do
        gui.Enabled = not state
    end

    if state then
        if MyDroneLine then MyDroneLine.Visible = false end
        for _, data in pairs(TrackedObjects) do
            HideEntryVisuals(data)
        end
    end

    if MobileToggleBtn then
        MobileToggleBtn.Text = state and "👁️" or "🚫"
        MobileToggleBtn.BackgroundColor3 = state and Color3.fromRGB(0, 140, 255) or Color3.fromRGB(24, 26, 32)
    end
end

-- Botão Flutuante Compacto para Mobile (Ocultar/Mostrar Tudo)
local function CreateMobileHideButton()
    if MobileToggleGui then
        pcall(function() MobileToggleGui:Destroy() end)
        MobileToggleGui = nil
        MobileToggleBtn = nil
    end

    if not Config.Settings.MobileHideBtn or Config.Unloaded then return end

    local parentTarget = CoreGui
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then parentTarget = hui end
    end

    local sg = Instance.new("ScreenGui")
    sg.Name = "OrvexMobileToggleGui"
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 999
    sg.Parent = parentTarget

    local btn = Instance.new("TextButton")
    btn.Name = "PanicBtn"
    btn.Size = UDim2.fromOffset(38, 38)
    btn.Position = UDim2.new(0, 14, 0.5, -19)
    btn.BackgroundColor3 = Config.HiddenAll and Color3.fromRGB(0, 140, 255) or Color3.fromRGB(24, 26, 32)
    btn.BackgroundTransparency = 0.2
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 16
    btn.Font = Enum.Font.GothamBold
    btn.Text = Config.HiddenAll and "👁️" or "🚫"
    btn.AutoButtonColor = true
    btn.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 170, 255)
    stroke.Thickness = 1.5
    stroke.Parent = btn

    -- Suporte a arrastar o botão na tela do celular
    local dragging, dragInput, dragStart, startPos
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = btn.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    btn.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    btn.Activated:Connect(function()
        SetHideAll(not Config.HiddenAll)
    end)

    MobileToggleGui = sg
    MobileToggleBtn = btn
end

-- Atalho de teclado para PC
table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or Config.Unloaded then return end
    local keyEnum = Enum.KeyCode[Config.HideKey]
    if keyEnum and input.KeyCode == keyEnum then
        SetHideAll(not Config.HiddenAll)
    end
end))

-- ==========================================
-- MODIFICADORES DE COMBATE E VISÃO
-- ==========================================

local function ApplyAimAssistTuning()
    if not AimAssistMod then return end
    if not Config.Combat.AimModEnabled then
        pcall(function()
            if AimAssistMod.set then AimAssistMod.set("Medium") end
        end)
        return
    end

    pcall(function()
        if AimAssistMod.set then AimAssistMod.set("High") end
        if type(getupvalues) == "function" and type(setupvalue) == "function" and AimAssistMod.step then
            for idx, upval in pairs(getupvalues(AimAssistMod.step)) do
                if type(upval) == "table" and upval.Window ~= nil and upval.Pull ~= nil then
                    local newTune = table.clone(upval)
                    newTune.Window = math.rad(Config.Combat.WindowDeg)
                    newTune.Keep = math.rad(Config.Combat.WindowDeg + 5)
                    newTune.Full = math.rad(Config.Combat.WindowDeg * 0.6)
                    newTune.Pull = Config.Combat.PullStrength
                    newTune.Follow = Config.Combat.FollowStrength
                    setupvalue(AimAssistMod.step, idx, newTune)
                    break
                end
            end
        end
    end)
end

local function ApplyNoRecoil(state)
    if not GunClient then return end
    pcall(function()
        if state then
            GunClient.kick = function() return CFrame.identity end
        elseif OriginalKick then
            GunClient.kick = OriginalKick
        end
    end)
end

local function ApplyLoadedStates()
    ApplyAimAssistTuning()
    ApplyNoRecoil(Config.Combat.NoRecoil)
    if NightVisionMod and NightVisionMod.set then
        pcall(function() NightVisionMod.set(Config.Vision.NightVision) end)
    end
end

-- ==========================================
-- LIMPEZA TOTAL (UNLOAD)
-- ==========================================

local function RemoveESP(obj)
    local data = TrackedObjects[obj]
    if not data then return end

    if data.Highlight then pcall(function() data.Highlight:Destroy() end) end
    if data.TextLabel then
        pcall(function()
            data.TextLabel.Visible = false
            data.TextLabel:Remove()
        end)
    end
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

local function UnloadHub()
    Config.Unloaded = true
    Config.Combat.AimModEnabled = false
    Config.Combat.NoRecoil = false
    Config.Vision.NightVision = false
    Config.Vision.CustomFOVEnabled = false

    ApplyLoadedStates()

    for _, conn in ipairs(Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Connections)

    for obj in pairs(TrackedObjects) do
        RemoveESP(obj)
    end

    if MyDroneLine then
        pcall(function()
            MyDroneLine.Visible = false
            MyDroneLine:Remove()
        end)
        MyDroneLine = nil
    end

    if MobileToggleGui then
        pcall(function() MobileToggleGui:Destroy() end)
        MobileToggleGui = nil
    end

    DestroyOldSiriusGuis()
end

-- ==========================================
-- INTERFACE DO USUÁRIO (ORGANIZADA E CURTA)
-- ==========================================

local BuildUI

BuildUI = function()
    if Config.Unloaded then return end
    DestroyOldSiriusGuis()

    local lang = L()
    local Window = Rayfield:CreateWindow({
        name = HUB_NAME,
        subtitle = lang.Subtitle,
        sidebarLayout = false
    })

    -- 1. CARROS
    local TabCar = Window:CreateTab({ name = lang.TabCar })
    TabCar:CreateSection({ name = lang.SecCar })

    TabCar:CreateToggle({
        name = lang.CarHl,
        currentValue = Config.Vehicle.Highlight,
        flag = "CarHighlight",
        callback = function(v) Config.Vehicle.Highlight = v end
    })

    TabCar:CreateToggle({
        name = lang.CarTr,
        currentValue = Config.Vehicle.Tracer,
        flag = "CarTracer",
        callback = function(v) Config.Vehicle.Tracer = v end
    })

    TabCar:CreateToggle({
        name = lang.CarDist,
        currentValue = Config.Vehicle.Distance,
        flag = "CarDistance",
        callback = function(v) Config.Vehicle.Distance = v end
    })

    TabCar:CreateColorPicker({
        name = lang.CarColor,
        color = Config.Vehicle.Color,
        flag = "CarColor",
        callback = function(c) Config.Vehicle.Color = c end
    })

    TabCar:CreateColorPicker({
        name = lang.CarAIColor,
        color = Config.Vehicle.AIColor,
        flag = "CarAIColor",
        callback = function(c) Config.Vehicle.AIColor = c end
    })

    TabCar:CreateSection({ name = lang.SecCarFilter })

    TabCar:CreateToggle({
        name = lang.CarShowAI,
        currentValue = Config.Vehicle.ShowAI,
        flag = "CarShowAI",
        callback = function(v) Config.Vehicle.ShowAI = v end
    })

    TabCar:CreateToggle({
        name = lang.CarIgnOwn,
        currentValue = Config.Vehicle.IgnoreOwn,
        flag = "CarIgnoreOwn",
        callback = function(v) Config.Vehicle.IgnoreOwn = v end
    })

    TabCar:CreateToggle({
        name = lang.CarIgnDest,
        currentValue = Config.Vehicle.IgnoreDestroyed,
        flag = "CarIgnoreDestroyed",
        callback = function(v) Config.Vehicle.IgnoreDestroyed = v end
    })

    -- 2. DRONES
    local TabDrone = Window:CreateTab({ name = lang.TabDrone })
    TabDrone:CreateSection({ name = lang.SecDrone })

    TabDrone:CreateToggle({
        name = lang.DroneHl,
        currentValue = Config.Drone.Highlight,
        flag = "DroneHighlight",
        callback = function(v) Config.Drone.Highlight = v end
    })

    TabDrone:CreateToggle({
        name = lang.DroneTr,
        currentValue = Config.Drone.Tracer,
        flag = "DroneTracer",
        callback = function(v) Config.Drone.Tracer = v end
    })

    TabDrone:CreateToggle({
        name = lang.DroneDist,
        currentValue = Config.Drone.Distance,
        flag = "DroneDistance",
        callback = function(v) Config.Drone.Distance = v end
    })

    TabDrone:CreateToggle({
        name = lang.DroneLead,
        currentValue = Config.Drone.LeadDot,
        flag = "DroneLead",
        callback = function(v) Config.Drone.LeadDot = v end
    })

    TabDrone:CreateToggle({
        name = lang.DroneMyLine,
        currentValue = Config.Drone.ShowMyDroneLine,
        flag = "MyDroneBlueLine",
        callback = function(v) Config.Drone.ShowMyDroneLine = v end
    })

    TabDrone:CreateColorPicker({
        name = lang.DroneColor,
        color = Config.Drone.Color,
        flag = "DroneColor",
        callback = function(c) Config.Drone.Color = c end
    })

    TabDrone:CreateColorPicker({
        name = lang.DroneAIColor,
        color = Config.Drone.AIColor,
        flag = "DroneAIColor",
        callback = function(c) Config.Drone.AIColor = c end
    })

    TabDrone:CreateSection({ name = lang.SecDroneFilter })

    TabDrone:CreateToggle({
        name = lang.DroneShowAI,
        currentValue = Config.Drone.ShowAI,
        flag = "DroneShowAI",
        callback = function(v) Config.Drone.ShowAI = v end
    })

    TabDrone:CreateToggle({
        name = lang.DroneMissiles,
        currentValue = Config.Drone.TrackMissiles,
        flag = "DroneMissiles",
        callback = function(v) Config.Drone.TrackMissiles = v end
    })

    -- 3. COMBATE
    local TabCombat = Window:CreateTab({ name = lang.TabCombat })
    TabCombat:CreateSection({ name = lang.SecAim })

    TabCombat:CreateToggle({
        name = lang.AimEnable,
        currentValue = Config.Combat.AimModEnabled,
        flag = "AimModEnable",
        callback = function(v)
            Config.Combat.AimModEnabled = v
            ApplyAimAssistTuning()
        end
    })

    TabCombat:CreateSlider({
        name = lang.AimFov,
        range = {5, 60},
        increment = 1,
        suffix = "°",
        currentValue = Config.Combat.WindowDeg,
        flag = "AimModWindow",
        callback = function(v)
            Config.Combat.WindowDeg = v
            if Config.Combat.AimModEnabled then ApplyAimAssistTuning() end
        end
    })

    TabCombat:CreateSlider({
        name = lang.AimPull,
        range = {0.5, 10.0},
        increment = 0.5,
        suffix = "x",
        currentValue = Config.Combat.PullStrength,
        flag = "AimModPull",
        callback = function(v)
            Config.Combat.PullStrength = v
            if Config.Combat.AimModEnabled then ApplyAimAssistTuning() end
        end
    })

    TabCombat:CreateSlider({
        name = lang.AimFollow,
        range = {0.5, 1.0},
        increment = 0.05,
        suffix = "",
        currentValue = Config.Combat.FollowStrength,
        flag = "AimModFollow",
        callback = function(v)
            Config.Combat.FollowStrength = v
            if Config.Combat.AimModEnabled then ApplyAimAssistTuning() end
        end
    })

    TabCombat:CreateSection({ name = lang.SecRecoil })

    TabCombat:CreateToggle({
        name = lang.NoRecoil,
        currentValue = Config.Combat.NoRecoil,
        flag = "NoRecoilToggle",
        callback = function(v)
            Config.Combat.NoRecoil = v
            ApplyNoRecoil(v)
        end
    })

    -- 4. VISÃO
    local TabVision = Window:CreateTab({ name = lang.TabVision })
    TabVision:CreateSection({ name = lang.SecVision })

    TabVision:CreateToggle({
        name = lang.NightVis,
        currentValue = Config.Vision.NightVision,
        flag = "NightVisionToggle",
        callback = function(v)
            Config.Vision.NightVision = v
            if NightVisionMod and NightVisionMod.set then
                pcall(function() NightVisionMod.set(v) end)
            end
        end
    })

    TabVision:CreateToggle({
        name = lang.FovEnable,
        currentValue = Config.Vision.CustomFOVEnabled,
        flag = "CustomFOVEnable",
        callback = function(v) Config.Vision.CustomFOVEnabled = v end
    })

    TabVision:CreateSlider({
        name = lang.FovSlider,
        range = {5, 120},
        increment = 1,
        suffix = "°",
        currentValue = Config.Vision.TargetFOV,
        flag = "TargetFOVSlider",
        callback = function(v) Config.Vision.TargetFOV = v end
    })

    -- 5. CONFIG
    local TabSettings = Window:CreateTab({ name = lang.TabSettings })
    TabSettings:CreateSection({ name = lang.SecLang })

    TabSettings:CreateDropdown({
        name = lang.LangDrop,
        options = { "Português (BR)", "English (US)" },
        currentOption = (Config.Language == "PT") and "Português (BR)" or "English (US)",
        flag = "HubLanguage",
        callback = function(option)
            local selected = type(option) == "table" and option[1] or option
            local newLang = (selected == "English (US)") and "EN" or "PT"
            if newLang ~= Config.Language then
                Config.Language = newLang
                task.defer(BuildUI)
            end
        end
    })

    TabSettings:CreateDropdown({
        name = lang.HideKeyDrop,
        options = { "RightShift", "Insert", "RightControl", "H", "P" },
        currentOption = Config.HideKey,
        flag = "HideKey",
        callback = function(option)
            local selected = type(option) == "table" and option[1] or option
            if type(selected) == "string" then
                Config.HideKey = selected
            end
        end
    })

    TabSettings:CreateToggle({
        name = lang.MobileBtnToggle,
        currentValue = Config.Settings.MobileHideBtn,
        flag = "MobileHideBtn",
        callback = function(v)
            Config.Settings.MobileHideBtn = v
            CreateMobileHideButton()
        end
    })

    TabSettings:CreateButton({
        name = lang.HideNowBtn,
        callback = function()
            SetHideAll(not Config.HiddenAll)
        end
    })

    TabSettings:CreateSection({ name = lang.SecVisualTune })

    TabSettings:CreateToggle({
        name = lang.AntiClutterToggle,
        currentValue = Config.Settings.AntiClutter,
        flag = "AntiClutter",
        callback = function(v) Config.Settings.AntiClutter = v end
    })

    TabSettings:CreateSlider({
        name = lang.MaxDistSlider,
        range = {1000, 15000},
        increment = 500,
        suffix = "m",
        currentValue = Config.Settings.MaxDistance,
        flag = "MaxDistance",
        callback = function(v) Config.Settings.MaxDistance = v end
    })

    TabSettings:CreateSlider({
        name = lang.TextSizeSlider,
        range = {10, 18},
        increment = 1,
        suffix = "px",
        currentValue = Config.Settings.TextSize,
        flag = "TextSize",
        callback = function(v) Config.Settings.TextSize = v end
    })

    TabSettings:CreateSlider({
        name = lang.TracerThickSlider,
        range = {1.0, 4.0},
        increment = 0.5,
        suffix = "px",
        currentValue = Config.Settings.TracerThickness,
        flag = "TracerThickness",
        callback = function(v) Config.Settings.TracerThickness = v end
    })

    TabSettings:CreateSection({ name = lang.SecProfile })

    TabSettings:CreateButton({
        name = lang.SaveBtn,
        callback = function()
            if SaveConfig() then
                Window:Notify({ title = HUB_NAME, content = lang.NotifySaved, duration = 2.5 })
            end
        end
    })

    TabSettings:CreateButton({
        name = lang.LoadBtn,
        callback = function()
            if LoadConfig() then
                ApplyLoadedStates()
                CreateMobileHideButton()
                task.defer(function()
                    BuildUI()
                end)
            end
        end
    })

    TabSettings:CreateButton({
        name = lang.ResetBtn,
        callback = function()
            Config.Vehicle.Highlight = false
            Config.Vehicle.Tracer = false
            Config.Vehicle.Distance = false
            Config.Vehicle.ShowAI = true
            Config.Vehicle.IgnoreOwn = false
            Config.Vehicle.IgnoreDestroyed = false
            Config.Vehicle.Color = Color3.fromRGB(0, 170, 255)
            Config.Vehicle.AIColor = Color3.fromRGB(0, 220, 180)

            Config.Drone.Highlight = false
            Config.Drone.Tracer = false
            Config.Drone.Distance = false
            Config.Drone.LeadDot = false
            Config.Drone.ShowAI = true
            Config.Drone.TrackMissiles = false
            Config.Drone.ShowMyDroneLine = true
            Config.Drone.Color = Color3.fromRGB(255, 85, 0)
            Config.Drone.AIColor = Color3.fromRGB(255, 170, 0)

            Config.Combat.AimModEnabled = false
            Config.Combat.WindowDeg = 25
            Config.Combat.PullStrength = 3.0
            Config.Combat.FollowStrength = 0.95
            Config.Combat.NoRecoil = false

            Config.Vision.NightVision = false
            Config.Vision.CustomFOVEnabled = false
            Config.Vision.TargetFOV = 70

            Config.Settings.TracerThickness = 1.2
            Config.Settings.TextSize = 13
            Config.Settings.MaxDistance = 8000
            Config.Settings.AntiClutter = true
            Config.Settings.MobileHideBtn = true

            ApplyLoadedStates()
            CreateMobileHideButton()
            task.defer(BuildUI)
        end
    })

    TabSettings:CreateButton({
        name = lang.UnloadBtn,
        callback = function()
            UnloadHub()
        end
    })

    if Config.HiddenAll then
        SetHideAll(true)
    end
end

-- ==========================================
-- DETECÇÃO UNIVERSAL E RENDERIZAÇÃO 2D
-- ==========================================

local IgnoredFolders = {
    ["DDAirLocal"] = true,
    ["DDBlastFX"] = true,
    ["DDDestructionLocal"] = true,
    ["DDLocalEffects"] = true,
    ["DDPersistentFires"] = true,
    ["DDWorldSmoke"] = true,
    ["DDMissileFX"] = true,
    ["DDFarForest"] = true,
    ["DDFarCity"] = true,
    ["DDFarObjectives"] = true,
    ["DDStreetProps"] = true,
    ["DDVegetation"] = true,
    ["DDAimAssist"] = true,
    ["Camera"] = true,
    ["Terrain"] = true
}

local function FindMyDrone()
    if DronePredictMod and DronePredictMod.stats then
        local ok, stats = pcall(function() return DronePredictMod.stats() end)
        if ok and stats and type(stats.Own) == "string" then
            for obj in pairs(TrackedObjects) do
                if obj.Name == stats.Own and obj.Parent then
                    return obj
                end
            end
        end
    end
    return nil
end

local function ClassifyObject(obj)
    if not obj:IsA("Model") then return nil, false end
    local name = obj.Name

    if string.match(name, "^Wreck_") then
        return nil, false
    end

    local parentFolder = obj.Parent
    local isAI = false
    if parentFolder and parentFolder:IsA("Folder") then
        if obj:GetAttribute("AI") == true or obj:GetAttribute("IsAI") == true or obj:GetAttribute("Bot") == true then
            isAI = true
        end
    end

    if string.match(name, "^Vehicle_") or obj:GetAttribute("DriveVersion") ~= nil or obj:GetAttribute("Kind") ~= nil then
        if not isAI and obj:GetAttribute("DriveOwner") == nil and obj:GetAttribute("DriverUserId") == nil then
            if parentFolder and parentFolder.Name == "dSDloDvCH" then
                isAI = true
            end
        end
        return "Vehicle", isAI
    end

    if string.match(name, "^Missile_") or string.match(name, "^Interceptor_") or obj:GetAttribute("Interceptor") ~= nil then
        return "Missile", isAI
    end

    if string.match(name, "^Drone_")
        or obj:GetAttribute("FlightFrame") ~= nil
        or obj:GetAttribute("FlightVelocity") ~= nil
        or obj:GetAttribute("Machine") ~= nil then
        if not isAI and obj:GetAttribute("OwnerUserId") == nil and obj:GetAttribute("PilotUserId") == nil then
            if parentFolder and parentFolder.Name == "dSDloDvCH" then
                isAI = true
            end
        end
        return "Drone", isAI
    end

    return nil, false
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

local function GetDriverName(vehicleModel)
    local driverId = vehicleModel:GetAttribute("DriverUserId")
    if type(driverId) == "number" then
        local p = Players:GetPlayerByUserId(driverId)
        if p then return p.Name end
    end
    return nil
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

local function GetFastPosition(entry, visualModel)
    if visualModel and visualModel.Parent then
        if visualModel:IsA("Model") and visualModel.PrimaryPart then
            return visualModel.PrimaryPart.Position
        elseif visualModel:IsA("BasePart") then
            return visualModel.Position
        end
    end

    local cached = entry.CachedPart
    if cached and cached.Parent then
        return cached.Position
    end

    local obj = entry.Object
    if obj:IsA("Model") then
        if obj.PrimaryPart then
            entry.CachedPart = obj.PrimaryPart
            return obj.PrimaryPart.Position
        end
        local part = obj:FindFirstChildWhichIsA("BasePart", true)
        if part then
            entry.CachedPart = part
            return part.Position
        end
    elseif obj:IsA("BasePart") then
        entry.CachedPart = obj
        return obj.Position
    end
    return nil
end

local function RegisterObject(obj)
    if Config.Unloaded or TrackedObjects[obj] then return end
    if not obj:IsA("Model") then return end
    if obj.Parent and IgnoredFolders[obj.Parent.Name] then return end

    local objType, isAI = ClassifyObject(obj)
    if not objType then return end

    local color = (objType == "Vehicle")
        and (isAI and Config.Vehicle.AIColor or Config.Vehicle.Color)
        or (isAI and Config.Drone.AIColor or Config.Drone.Color)

    local entry = {
        Type = objType,
        IsAI = isAI,
        Object = obj,
        CachedPart = obj.PrimaryPart
    }

    local okHl, hl = pcall(function()
        local h = Instance.new("Highlight")
        h.Name = "ESPHighlight"
        h.FillColor = color
        h.OutlineColor = Color3.new(1, 1, 1)
        h.FillTransparency = 0.6
        h.OutlineTransparency = 0.15
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Enabled = false
        h.Adornee = obj
        h.Parent = CoreGui
        return h
    end)
    if okHl then entry.Highlight = hl end

    if HasDrawing then
        local okTxt, txt = pcall(function()
            local t = Drawing.new("Text")
            t.Visible = false
            t.Center = true
            t.Outline = true
            t.OutlineColor = Color3.new(0, 0, 0)
            t.Color = color
            t.Size = Config.Settings.TextSize
            t.Font = Drawing.Fonts and Drawing.Fonts.UI or 2
            t.Text = ""
            return t
        end)
        if okTxt then entry.TextLabel = txt end

        local okTr, line = pcall(function()
            local l = Drawing.new("Line")
            l.Visible = false
            l.Color = color
            l.Thickness = Config.Settings.TracerThickness
            l.Transparency = 0.65
            return l
        end)
        if okTr then entry.Tracer = line end

        if objType == "Drone" or objType == "Missile" then
            local okLd, circle = pcall(function()
                local c = Drawing.new("Circle")
                c.Visible = false
                c.Color = Color3.fromRGB(255, 255, 0)
                c.Radius = 5
                c.Thickness = 1.5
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

local HookedFolders = {}

local function HookFolder(folder)
    if not folder or not folder:IsA("Folder") or HookedFolders[folder] or IgnoredFolders[folder.Name] then
        return
    end
    HookedFolders[folder] = true

    for _, child in ipairs(folder:GetChildren()) do
        task.defer(RegisterObject, child)
    end

    table.insert(Connections, folder.ChildAdded:Connect(function(child)
        task.defer(RegisterObject, child)
    end))
    table.insert(Connections, folder.ChildRemoved:Connect(RemoveESP))
end

local function SetupDynamicWorkspaceMonitor()
    for _, child in ipairs(Workspace:GetChildren()) do
        if child:IsA("Folder") then
            HookFolder(child)
        end
    end

    table.insert(Connections, Workspace.ChildAdded:Connect(function(child)
        if child:IsA("Folder") then
            HookFolder(child)
        end
    end))
end

-- Loop principal
table.insert(Connections, RunService.RenderStepped:Connect(function()
    if Config.Unloaded then return end

    if Config.Vision.CustomFOVEnabled then
        Camera.FieldOfView = Config.Vision.TargetFOV
    end

    -- Se o modo Ocultar Tudo (Panic) estiver ativo, não desenha nada na tela
    if Config.HiddenAll then
        if MyDroneLine and MyDroneLine.Visible then MyDroneLine.Visible = false end
        return
    end

    local camPos = Camera.CFrame.Position
    local viewport = Camera.ViewportSize
    local screenCenter = Vector2.new(viewport.X * 0.5, viewport.Y)
    local crosshairCenter = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
    local lang = L()

    -- Linha Azul no Próprio Drone
    local myDrone = FindMyDrone()
    if myDrone and myDrone.Parent and Config.Drone.ShowMyDroneLine and MyDroneLine then
        local vis = GetVisualModel(myDrone, false)
        local pos = (vis and vis.PrimaryPart) and vis.PrimaryPart.Position or (myDrone.PrimaryPart and myDrone.PrimaryPart.Position)
        if pos then
            local screenPos, onScreen = Camera:WorldToViewportPoint(pos)
            if onScreen and screenPos.Z > 0 then
                MyDroneLine.From = screenCenter
                MyDroneLine.To = Vector2.new(screenPos.X, screenPos.Y)
                MyDroneLine.Thickness = Config.Settings.TracerThickness + 0.5
                MyDroneLine.Visible = true
            else
                MyDroneLine.Visible = false
            end
        else
            MyDroneLine.Visible = false
        end
    elseif MyDroneLine and MyDroneLine.Visible then
        MyDroneLine.Visible = false
    end

    for obj, data in pairs(TrackedObjects) do
        if not obj or not obj.Parent then
            RemoveESP(obj)
            continue
        end

        if data.Type == "Missile" and not Config.Drone.TrackMissiles then
            HideEntryVisuals(data)
            continue
        end

        local isAI = data.IsAI
        if not isAI and (obj:GetAttribute("AI") == true or obj:GetAttribute("IsAI") == true or obj:GetAttribute("Bot") == true) then
            isAI = true
            data.IsAI = true
        end

        local isDestroyed = (data.Type == "Vehicle") and (obj:GetAttribute("State") == "Destroyed")

        if data.Type == "Vehicle" then
            if isAI and not Config.Vehicle.ShowAI then
                HideEntryVisuals(data)
                continue
            end
            if Config.Vehicle.IgnoreOwn and IsLocalPlayerVehicle(obj) then
                HideEntryVisuals(data)
                continue
            end
            if Config.Vehicle.IgnoreDestroyed and isDestroyed then
                HideEntryVisuals(data)
                continue
            end
        else
            if isAI and not Config.Drone.ShowAI then
                HideEntryVisuals(data)
                continue
            end
        end

        local cfg = (data.Type == "Vehicle") and Config.Vehicle or Config.Drone
        if not (cfg.Highlight or cfg.Distance or cfg.Tracer or cfg.LeadDot) then
            HideEntryVisuals(data)
            continue
        end

        local isAirTarget = (data.Type == "Drone" or data.Type == "Missile")
        local visualModel = isAirTarget and GetVisualModel(obj, cfg.Highlight) or obj
        local targetPos = GetFastPosition(data, visualModel)

        if not targetPos then
            HideEntryVisuals(data)
            continue
        end

        local distNum = (camPos - targetPos).Magnitude
        if distNum > Config.Settings.MaxDistance then
            HideEntryVisuals(data)
            continue
        end

        local activeColor = isAI and cfg.AIColor or cfg.Color
        if isDestroyed then
            activeColor = Config.Vehicle.DestroyedColor
        end

        -- Highlight
        if data.Highlight then
            if cfg.Highlight then
                if data.Highlight.Adornee ~= visualModel then
                    data.Highlight.Adornee = visualModel
                end
                if data.Highlight.FillColor ~= activeColor then
                    data.Highlight.FillColor = activeColor
                end
                data.Highlight.Enabled = true
            elseif data.Highlight.Enabled then
                data.Highlight.Enabled = false
            end
        end

        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPos)
        local isVisibleOnScreen = onScreen and screenPos.Z > 0
        local screenVec = isVisibleOnScreen and Vector2.new(screenPos.X, screenPos.Y) or nil

        -- Texto em Linha Reta
        if data.TextLabel then
            if cfg.Distance and isVisibleOnScreen then
                local distance = math.floor(distNum)
                local distFromCenter = (screenVec - crosshairCenter).Magnitude
                local compactMode = Config.Settings.AntiClutter and (distance > 1500 and distFromCenter > 180)

                if compactMode then
                    data.TextLabel.Text = string.format("%dm", distance)
                    data.TextLabel.Transparency = 0.45
                else
                    local cleanTitle = (obj == myDrone) and lang.MyDrone or GetCleanDisplayName(obj, data.Type)
                    local aiTag = isAI and lang.AITag or ""
                    data.TextLabel.Transparency = 0

                    if data.Type == "Vehicle" then
                        local stateTag = isDestroyed and lang.DestroyedTag or ""
                        local driver = GetDriverName(obj)
                        if driver then
                            data.TextLabel.Text = string.format("%s%s%s (%s) • %dm", cleanTitle, aiTag, stateTag, driver, distance)
                        else
                            data.TextLabel.Text = string.format("%s%s%s • %dm", cleanTitle, aiTag, stateTag, distance)
                        end
                    else
                        local veilTag = (obj:GetAttribute("Veil") == true) and lang.StealthTag or ""
                        local vel = obj:GetAttribute("FlightVelocity")
                        if typeof(vel) == "Vector3" then
                            data.TextLabel.Text = string.format("%s%s%s • %dm (%d st/s)", cleanTitle, aiTag, veilTag, distance, math.floor(vel.Magnitude))
                        else
                            data.TextLabel.Text = string.format("%s%s%s • %dm", cleanTitle, aiTag, veilTag, distance)
                        end
                    end
                end

                data.TextLabel.Color = activeColor
                data.TextLabel.Size = Config.Settings.TextSize
                data.TextLabel.Position = Vector2.new(screenVec.X, screenVec.Y - 18)
                data.TextLabel.Visible = true
            elseif data.TextLabel.Visible then
                data.TextLabel.Visible = false
            end
        end

        -- Tracer
        if data.Tracer then
            if cfg.Tracer and isVisibleOnScreen and obj ~= myDrone then
                data.Tracer.Color = activeColor
                data.Tracer.Thickness = Config.Settings.TracerThickness
                data.Tracer.From = screenCenter
                data.Tracer.To = screenVec
                data.Tracer.Visible = true
            elseif data.Tracer.Visible then
                data.Tracer.Visible = false
            end
        end

        -- Lead Dot
        if data.LeadCircle then
            if cfg.LeadDot and isVisibleOnScreen and obj ~= myDrone then
                local leadPos = GetLeadPosition(obj, targetPos)
                if leadPos then
                    local leadScreen, leadOn = Camera:WorldToViewportPoint(leadPos)
                    if leadOn and leadScreen.Z > 0 then
                        data.LeadCircle.Position = Vector2.new(leadScreen.X, leadScreen.Y)
                        data.LeadCircle.Visible = true
                    else
                        data.LeadCircle.Visible = false
                    end
                else
                    data.LeadCircle.Visible = false
                end
            elseif data.LeadCircle.Visible then
                data.LeadCircle.Visible = false
            end
        end
    end
end))

BuildUI()
CreateMobileHideButton()
SetupDynamicWorkspaceMonitor()

-- Aplica estados carregados do arquivo assim que os módulos estiverem prontos
task.delay(1.5, function()
    if not Config.Unloaded then
        ApplyLoadedStates()
    end
end)
