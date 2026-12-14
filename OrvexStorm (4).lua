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
    warn("[ESP Error] Failed to load Sirius Gen2 library.")
    return
end

local HUB_NAME = "OrvexStorm"

-- Estado Persistente / Persistent State
local Config = {
    Language = "PT",
    Unloaded = false,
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
        AntiClutter = true
    }
}

-- Tabela de Traduções / Localization Table
local Locales = {
    PT = {
        Subtitle = "ESP Limpo + Combate & Visão",
        TabCar = "ESP Carro",
        SecCar = "Controles - Veículos",
        CarHl = "Highlight (Contorno)",
        CarTr = "Linha até o Carro (Tracer)",
        CarDist = "Texto em Linha Reta (Nome/Dist)",
        CarShowAI = "Mostrar Veículos de IA",
        CarIgnOwn = "Ignorar Meu Próprio Carro",
        CarIgnDest = "Ocultar Veículos Destruídos",
        CarColor = "Cor do ESP Carro (Jogadores)",
        CarAIColor = "Cor do ESP Carro (IA)",
        
        TabDrone = "ESP Drone",
        SecDrone = "Controles - Drones e Aéreos",
        DroneHl = "Highlight (Anti-Camuflagem)",
        DroneTr = "Linha até o Drone (Tracer)",
        DroneDist = "Texto em Linha Reta (Nome/Dist)",
        DroneLead = "Ponto de Predição (Lead Dot)",
        DroneShowAI = "Mostrar Drones de IA",
        DroneMyLine = "Linha Azul no Meu Drone",
        DroneMissiles = "Incluir Mísseis e Interceptadores",
        DroneColor = "Cor do ESP Drone (Jogadores)",
        DroneAIColor = "Cor do ESP Drone (IA)",
        
        TabCombat = "Combate",
        SecAim = "Modificador de Aim Assist (GunADS)",
        AimEnable = "Ativar Aim Assist Modificado",
        AimFov = "Ângulo de Captura (FOV)",
        AimPull = "Força de Puxada (Pull)",
        AimFollow = "Acompanhamento de Alvo (Follow)",
        SecRecoil = "Estabilidade da Arma",
        NoRecoil = "Sem Recuo de Câmera (No Recoil)",
        
        TabVision = "Visão",
        SecVision = "Visão Noturna e Zoom",
        NightVis = "Visão Noturna Irrestrita",
        FovEnable = "Forçar Campo de Visão (Zoom)",
        FovSlider = "Ajuste de Zoom / FOV",
        
        TabSettings = "Configuração",
        SecLang = "Idioma do Sistema",
        LangDrop = "Idioma (Language)",
        SecVisualTune = "Otimização e Anti-Poluição",
        AntiClutterToggle = "Anti-Poluição (Ocultar Nomes Distantes)",
        MaxDistSlider = "Distância Máxima do ESP",
        TextSizeSlider = "Tamanho da Fonte",
        TracerThickSlider = "Espessura das Linhas",
        SecHubMgmt = "Gerenciamento do Hub",
        ResetBtn = "Resetar Todas as Configurações",
        UnloadBtn = "Fechar e Descarregar Hub (Unload)",
        
        MyDrone = "Meu Drone",
        AITag = " [IA]",
        DestroyedTag = " [Destruído]",
        StealthTag = " [Camuflado]",
        Vehicles = {
            ["Pickup"] = "Picape Armada",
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
            ["fpv"] = "Drone FPV",
            ["quad"] = "Quadricóptero",
            ["interceptor"] = "Interceptador",
            ["ShahedGeneric"] = "Shahed",
            ["FPVGeneric"] = "Drone FPV",
            ["LancetGeneric"] = "Lancet",
            ["Default"] = "Drone",
            ["Interceptor"] = "Interceptador",
            ["Missile"] = "Míssil",
            ["Target"] = "Alvo"
        }
    },
    EN = {
        Subtitle = "Clean ESP + Combat & Vision",
        TabCar = "Vehicle ESP",
        SecCar = "Controls - Vehicles",
        CarHl = "Highlight (Outline)",
        CarTr = "Line to Vehicle (Tracer)",
        CarDist = "Single-Line Text (Name/Dist)",
        CarShowAI = "Show AI Vehicles",
        CarIgnOwn = "Ignore My Own Vehicle",
        CarIgnDest = "Hide Destroyed Vehicles",
        CarColor = "Vehicle ESP Color (Players)",
        CarAIColor = "Vehicle ESP Color (AI)",
        
        TabDrone = "Drone ESP",
        SecDrone = "Controls - Drones & Aerial",
        DroneHl = "Highlight (Anti-Stealth)",
        DroneTr = "Line to Drone (Tracer)",
        DroneDist = "Single-Line Text (Name/Dist)",
        DroneLead = "Prediction Dot (Lead Dot)",
        DroneShowAI = "Show AI Drones",
        DroneMyLine = "Blue Line on My Drone",
        DroneMissiles = "Include Missiles & Interceptors",
        DroneColor = "Drone ESP Color (Players)",
        DroneAIColor = "Drone ESP Color (AI)",
        
        TabCombat = "Combat",
        SecAim = "Aim Assist Modifier (GunADS)",
        AimEnable = "Enable Modified Aim Assist",
        AimFov = "Capture Angle (FOV)",
        AimPull = "Pull Strength",
        AimFollow = "Target Tracking (Follow)",
        SecRecoil = "Weapon Stability",
        NoRecoil = "No Camera Recoil",
        
        TabVision = "Vision",
        SecVision = "Night Vision & Zoom",
        NightVis = "Unrestricted Night Vision",
        FovEnable = "Force Field of View (Zoom)",
        FovSlider = "Zoom / FOV Adjustment",
        
        TabSettings = "Settings",
        SecLang = "System Language",
        LangDrop = "Language (Idioma)",
        SecVisualTune = "Performance & Anti-Clutter",
        AntiClutterToggle = "Anti-Clutter (Fade Far Labels)",
        MaxDistSlider = "Max ESP Distance",
        TextSizeSlider = "Text Font Size",
        TracerThickSlider = "Tracer Line Thickness",
        SecHubMgmt = "Hub Management",
        ResetBtn = "Reset All Settings",
        UnloadBtn = "Close & Unload Hub",
        
        MyDrone = "My Drone",
        AITag = " [AI]",
        DestroyedTag = " [Destroyed]",
        StealthTag = " [Stealth]",
        Vehicles = {
            ["Pickup"] = "Armed Pickup",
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
            ["fpv"] = "FPV Drone",
            ["quad"] = "Quadcopter",
            ["interceptor"] = "Interceptor",
            ["ShahedGeneric"] = "Shahed",
            ["FPVGeneric"] = "FPV Drone",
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

-- Módulos internos carregados em segundo plano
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
-- LIMPEZA DE UI (SEM DUPLICAR MENUS)
-- ==========================================

local function DestroyOldSiriusGuis()
    local containers = { CoreGui }
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then table.insert(containers, hui) end
    end
    local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pGui then table.insert(containers, pGui) end

    for _, container in ipairs(containers) do
        for _, gui in ipairs(container:GetChildren()) do
            if gui:IsA("ScreenGui") then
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
                    pcall(function() gui:Destroy() end)
                end
            end
        end
    end
end

-- ==========================================
-- MODIFICADORES DE COMBATE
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

-- ==========================================
-- GERENCIAMENTO DE MEMÓRIA DO ESP
-- ==========================================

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

    ApplyAimAssistTuning()
    ApplyNoRecoil(false)
    if NightVisionMod and NightVisionMod.set then
        pcall(function() NightVisionMod.set(false) end)
    end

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

    DestroyOldSiriusGuis()
end

-- ==========================================
-- INTERFACE DO USUÁRIO (SIRIUS GEN2)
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

    -- ABA 1: ESP CARRO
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

    -- ABA 2: ESP DRONE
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
        name = lang.DroneShowAI,
        currentValue = Config.Drone.ShowAI,
        flag = "DroneShowAI",
        callback = function(v) Config.Drone.ShowAI = v end
    })

    TabDrone:CreateToggle({
        name = lang.DroneMyLine,
        currentValue = Config.Drone.ShowMyDroneLine,
        flag = "MyDroneBlueLine",
        callback = function(v) Config.Drone.ShowMyDroneLine = v end
    })

    TabDrone:CreateToggle({
        name = lang.DroneMissiles,
        currentValue = Config.Drone.TrackMissiles,
        flag = "DroneMissiles",
        callback = function(v) Config.Drone.TrackMissiles = v end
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

    -- ABA 3: COMBATE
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

    -- ABA 4: VISÃO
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
        callback = function(v)
            Config.Vision.CustomFOVEnabled = v
        end
    })

    TabVision:CreateSlider({
        name = lang.FovSlider,
        range = {5, 120},
        increment = 1,
        suffix = "°",
        currentValue = Config.Vision.TargetFOV,
        flag = "TargetFOVSlider",
        callback = function(v)
            Config.Vision.TargetFOV = v
        end
    })

    -- ABA 5: CONFIGURAÇÃO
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

    TabSettings:CreateSection({ name = lang.SecVisualTune })

    TabSettings:CreateToggle({
        name = lang.AntiClutterToggle,
        currentValue = Config.Settings.AntiClutter,
        flag = "AntiClutter",
        callback = function(v)
            Config.Settings.AntiClutter = v
        end
    })

    TabSettings:CreateSlider({
        name = lang.MaxDistSlider,
        range = {1000, 15000},
        increment = 500,
        suffix = " st",
        currentValue = Config.Settings.MaxDistance,
        flag = "MaxDistance",
        callback = function(v)
            Config.Settings.MaxDistance = v
        end
    })

    TabSettings:CreateSlider({
        name = lang.TextSizeSlider,
        range = {10, 18},
        increment = 1,
        suffix = "px",
        currentValue = Config.Settings.TextSize,
        flag = "TextSize",
        callback = function(v)
            Config.Settings.TextSize = v
        end
    })

    TabSettings:CreateSlider({
        name = lang.TracerThickSlider,
        range = {1.0, 4.0},
        increment = 0.5,
        suffix = "px",
        currentValue = Config.Settings.TracerThickness,
        flag = "TracerThickness",
        callback = function(v)
            Config.Settings.TracerThickness = v
        end
    })

    TabSettings:CreateSection({ name = lang.SecHubMgmt })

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
            ApplyAimAssistTuning()
            ApplyNoRecoil(false)

            Config.Vision.NightVision = false
            Config.Vision.CustomFOVEnabled = false
            Config.Vision.TargetFOV = 70
            if NightVisionMod and NightVisionMod.set then
                pcall(function() NightVisionMod.set(false) end)
            end

            Config.Settings.TracerThickness = 1.2
            Config.Settings.TextSize = 13
            Config.Settings.MaxDistance = 8000
            Config.Settings.AntiClutter = true

            task.defer(BuildUI)
        end
    })

    TabSettings:CreateButton({
        name = lang.UnloadBtn,
        callback = function()
            UnloadHub()
        end
    })
end

-- ==========================================
-- DETECÇÃO UNIVERSAL E ALTA PERFORMANCE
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

-- Cache de parte raiz para evitar GetBoundingBox() pesado a cada frame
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

    -- Highlight (só é criado/ativado quando necessário)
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

    -- Texto 2D em Linha Reta via Drawing.new("Text") (Zero Lag e Zero Caixas na Tela)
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

local function HideEntryVisuals(data)
    if data.Highlight and data.Highlight.Enabled then data.Highlight.Enabled = false end
    if data.TextLabel and data.TextLabel.Visible then data.TextLabel.Visible = false end
    if data.Tracer and data.Tracer.Visible then data.Tracer.Visible = false end
    if data.LeadCircle and data.LeadCircle.Visible then data.LeadCircle.Visible = false end
end

-- Loop principal otimizado
table.insert(Connections, RunService.RenderStepped:Connect(function()
    if Config.Unloaded then return end

    local camPos = Camera.CFrame.Position
    local viewport = Camera.ViewportSize
    local screenCenter = Vector2.new(viewport.X * 0.5, viewport.Y)
    local crosshairCenter = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
    local lang = L()

    if Config.Vision.CustomFOVEnabled then
        Camera.FieldOfView = Config.Vision.TargetFOV
    end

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

    -- Atualização leve dos objetos rastreados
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
        
        -- Se nenhuma opção visual estiver ligada para este tipo, pula cálculos pesados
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

        -- 1. Highlight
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

        -- Projeta posição na tela uma única vez para Texto e Linha
        local screenPos, onScreen = Camera:WorldToViewportPoint(targetPos)
        local isVisibleOnScreen = onScreen and screenPos.Z > 0
        local screenVec = isVisibleOnScreen and Vector2.new(screenPos.X, screenPos.Y) or nil

        -- 2. Texto em Linha Reta (Zero Caixas / Zero Sobreposição Pesada)
        if data.TextLabel then
            if cfg.Distance and isVisibleOnScreen then
                local distance = math.floor(distNum)
                local distFromCenter = (screenVec - crosshairCenter).Magnitude

                -- Anti-Poluição: se estiver longe (> 1500 studs) e fora do centro da mira (> 180px), mostra só a distância compacta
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

        -- 3. Tracer (Linha)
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

        -- 4. Lead Dot (Predição)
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
SetupDynamicWorkspaceMonitor()
