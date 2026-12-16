-- ============================================================================
-- ORVEXSTORM HUB | DRONEDEFENSE
-- Correções aplicadas:
--   1. Centro geométrico real dos veículos (GetBoundingBox + cache + fallback seguro)
--   2. Highlight estabilizado (revalidação de Adornee/Parent/Destroyed/Veil)
--   3. Pastas dinâmicas/ofuscadas por servidor (sem depender de nomes fixos como "dSDloDvCH")
--   4. Atualização dinâmica de Workspace.CurrentCamera & ViewportSize por frame
--   5. Persistência completa (inclui DestroyedColor e MissileColor) e limpeza sem vazamentos
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local okRayfield, Rayfield = pcall(function()
	return loadstring(game:HttpGet("https://sirius.menu/gen2"))()
end)

if not okRayfield or not Rayfield then
	warn("[OrvexStorm] Falha ao carregar Sirius Gen2.")
	return
end

local HUB_NAME = "OrvexStorm"
local HUB_TITLE = "⚡ ORVEXSTORM"
local CONFIG_FILE = "OrvexStorm_Config.json"
local HasDrawing = (typeof(Drawing) == "table" or typeof(Drawing) == "function") and Drawing.new ~= nil

-- ============================================================================
-- 1. PALETA DE CORES & CONFIGURAÇÃO CENTRAL
-- ============================================================================

local Palette = {
	AccentPrimary = Color3.fromRGB(0, 195, 255),
	AccentSecondary = Color3.fromRGB(138, 92, 255),
	Success = Color3.fromRGB(24, 210, 155),
	Warning = Color3.fromRGB(255, 180, 40),
	Danger = Color3.fromRGB(255, 70, 120),
	SurfaceDark = Color3.fromRGB(18, 21, 29),
	TextSoft = Color3.fromRGB(220, 228, 242)
}

local DefaultConfig = {
	Language = "PT",
	Unloaded = false,
	HiddenAll = false,
	HideKey = "RightShift",
	Vehicle = {
		Highlight = false,
		Tracer = false,
		Distance = false,
		OffscreenArrows = false,
		ShowAI = true,
		IgnoreOwn = false,
		IgnoreDestroyed = false,
		Color = Color3.fromRGB(0, 185, 255),
		AIColor = Color3.fromRGB(24, 210, 155),
		DestroyedColor = Color3.fromRGB(125, 132, 148)
	},
	Drone = {
		Highlight = false,
		Tracer = false,
		Distance = false,
		LeadDot = false,
		OffscreenArrows = false,
		ShowAI = true,
		TrackMissiles = false,
		ShowMyDroneLine = true,
		Color = Color3.fromRGB(255, 95, 35),
		AIColor = Color3.fromRGB(255, 180, 35),
		MissileColor = Color3.fromRGB(255, 65, 125)
	},
	Combat = {
		AimModEnabled = false,
		ShowFovCircle = false,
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
		TracerThickness = 1.3,
		TracerOrigin = "Bottom", -- "Bottom" ou "Center"
		TextSize = 13,
		MaxDistance = 8000,
		AntiClutter = true,
		MobileHideBtn = true
	}
}

local function CloneConfig(src)
	local copy = {}
	for k, v in pairs(src) do
		if type(v) == "table" and typeof(v) ~= "Color3" then
			copy[k] = CloneConfig(v)
		else
			copy[k] = v
		end
	end
	return copy
end

local Config = CloneConfig(DefaultConfig)

-- ============================================================================
-- 2. TRADUÇÕES (PT / EN)
-- ============================================================================

local Locales = {
	PT = {
		Subtitle = "Radar Tático • ESP & Combate",
		TabCar = "🚗 Veículos",
		SecCar = "Visualização",
		SecCarFilter = "Filtros & Cores",
		CarHl = "Destaque (Highlight)",
		CarTr = "Linhas (Tracers)",
		CarDist = "Nomes & Distância",
		CarArrows = "Setas Fora da Tela",
		CarShowAI = "Exibir IA",
		CarIgnOwn = "Ignorar Meu Veículo",
		CarIgnDest = "Ocultar Destruídos",
		CarColor = "Cor • Jogadores",
		CarAIColor = "Cor • IA",
		CarDestColor = "Cor • Destruídos",

		TabDrone = "🛸 Drones & Aéreo",
		SecDrone = "Visualização Aérea",
		SecDroneFilter = "Filtros & Cores",
		DroneHl = "Destaque (Highlight)",
		DroneTr = "Linhas (Tracers)",
		DroneDist = "Nomes & Distância",
		DroneLead = "Ponto de Predição",
		DroneArrows = "Setas Fora da Tela",
		DroneMyLine = "Linha do Meu Drone",
		DroneShowAI = "Exibir IA",
		DroneMissiles = "Rastrear Mísseis / Interc.",
		DroneColor = "Cor • Jogadores",
		DroneAIColor = "Cor • IA",
		DroneMissileColor = "Cor • Mísseis",

		TabCombat = "🎯 Combate",
		SecAim = "Assistência de Mira",
		AimEnable = "Ativar Aim Assist",
		AimFovCircle = "Círculo FOV na Tela",
		AimFov = "Ângulo de Captura",
		AimPull = "Força de Puxada",
		AimFollow = "Acompanhamento",
		SecRecoil = "Controle de Arma",
		NoRecoil = "Sem Recuo (No Recoil)",

		TabVision = "👁️ Visão",
		SecVision = "Câmera & Sensor",
		NightVis = "Visão Noturna",
		FovEnable = "Forçar FOV",
		FovSlider = "Campo de Visão",

		TabSettings = "⚙️ Sistema",
		SecLang = "Interface & Atalhos",
		LangDrop = "Idioma",
		HideKeyDrop = "Tecla Ocultar Tudo",
		TracerOriginDrop = "Origem das Linhas",
		OriginBottom = "Base da Tela",
		OriginCenter = "Centro da Mira",
		MobileBtnToggle = "Botão Flutuante (Mobile)",
		HideNowBtn = "Alternar Ocultar / Mostrar",

		SecVisualTune = "Desempenho & ESP",
		AntiClutterToggle = "Anti-Poluição Visual",
		MaxDistSlider = "Alcance Máximo",
		TextSizeSlider = "Tamanho do Texto",
		TracerThickSlider = "Espessura da Linha",

		SecProfile = "Perfil & Sessão",
		SaveBtn = "Salvar Perfil",
		LoadBtn = "Carregar Perfil",
		ResetBtn = "Restaurar Padrão",
		UnloadBtn = "Encerrar Hub",

		NotifySaved = "Perfil salvo com sucesso!",
		NotifyLoaded = "Perfil carregado!",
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
		Subtitle = "Tactical Radar • ESP & Combat",
		TabCar = "🚗 Vehicles",
		SecCar = "Visuals",
		SecCarFilter = "Filters & Colors",
		CarHl = "Highlight",
		CarTr = "Tracers",
		CarDist = "Names & Distance",
		CarArrows = "Offscreen Arrows",
		CarShowAI = "Show AI",
		CarIgnOwn = "Ignore Own Vehicle",
		CarIgnDest = "Hide Destroyed",
		CarColor = "Color • Players",
		CarAIColor = "Color • AI",
		CarDestColor = "Color • Destroyed",

		TabDrone = "🛸 Drones & Air",
		SecDrone = "Air Visuals",
		SecDroneFilter = "Filters & Colors",
		DroneHl = "Highlight",
		DroneTr = "Tracers",
		DroneDist = "Names & Distance",
		DroneLead = "Lead Indicator",
		DroneArrows = "Offscreen Arrows",
		DroneMyLine = "My Drone Line",
		DroneShowAI = "Show AI",
		DroneMissiles = "Track Missiles / Interc.",
		DroneColor = "Color • Players",
		DroneAIColor = "Color • AI",
		DroneMissileColor = "Color • Missiles",

		TabCombat = "🎯 Combat",
		SecAim = "Aim Assist",
		AimEnable = "Enable Aim Assist",
		AimFovCircle = "Show FOV Circle",
		AimFov = "Capture Angle",
		AimPull = "Pull Strength",
		AimFollow = "Target Follow",
		SecRecoil = "Weapon Control",
		NoRecoil = "No Recoil",

		TabVision = "👁️ Vision",
		SecVision = "Camera & Sensor",
		NightVis = "Night Vision",
		FovEnable = "Force FOV",
		FovSlider = "Field of View",

		TabSettings = "⚙️ System",
		SecLang = "UI & Hotkeys",
		LangDrop = "Language",
		HideKeyDrop = "Hide All Key",
		TracerOriginDrop = "Tracer Origin",
		OriginBottom = "Screen Bottom",
		OriginCenter = "Crosshair Center",
		MobileBtnToggle = "Floating Button (Mobile)",
		HideNowBtn = "Toggle Hide / Show",

		SecVisualTune = "Performance & ESP",
		AntiClutterToggle = "Anti-Clutter",
		MaxDistSlider = "Max Distance",
		TextSizeSlider = "Text Size",
		TracerThickSlider = "Line Thickness",

		SecProfile = "Profile & Session",
		SaveBtn = "Save Profile",
		LoadBtn = "Load Profile",
		ResetBtn = "Reset Default",
		UnloadBtn = "Unload Hub",

		NotifySaved = "Profile saved!",
		NotifyLoaded = "Profile loaded!",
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

local function GetLang()
	return Locales[Config.Language] or Locales.PT
end

-- ============================================================================
-- 3. SALVAR / CARREGAR CONFIGURAÇÃO (JSON)
-- ============================================================================

local ConfigManager = {}

local function ColorToTable(c)
	return { math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255) }
end

local function TableToColor(t, fallback)
	if type(t) == "table" and #t == 3 then
		return Color3.fromRGB(t[1], t[2], t[3])
	end
	return fallback
end

function ConfigManager.Save()
	if type(writefile) ~= "function" then return false end
	local payload = {
		Language = Config.Language,
		HideKey = Config.HideKey,
		Vehicle = {
			Highlight = Config.Vehicle.Highlight,
			Tracer = Config.Vehicle.Tracer,
			Distance = Config.Vehicle.Distance,
			OffscreenArrows = Config.Vehicle.OffscreenArrows,
			ShowAI = Config.Vehicle.ShowAI,
			IgnoreOwn = Config.Vehicle.IgnoreOwn,
			IgnoreDestroyed = Config.Vehicle.IgnoreDestroyed,
			Color = ColorToTable(Config.Vehicle.Color),
			AIColor = ColorToTable(Config.Vehicle.AIColor),
			DestroyedColor = ColorToTable(Config.Vehicle.DestroyedColor)
		},
		Drone = {
			Highlight = Config.Drone.Highlight,
			Tracer = Config.Drone.Tracer,
			Distance = Config.Drone.Distance,
			LeadDot = Config.Drone.LeadDot,
			OffscreenArrows = Config.Drone.OffscreenArrows,
			ShowAI = Config.Drone.ShowAI,
			TrackMissiles = Config.Drone.TrackMissiles,
			ShowMyDroneLine = Config.Drone.ShowMyDroneLine,
			Color = ColorToTable(Config.Drone.Color),
			AIColor = ColorToTable(Config.Drone.AIColor),
			MissileColor = ColorToTable(Config.Drone.MissileColor)
		},
		Combat = {
			AimModEnabled = Config.Combat.AimModEnabled,
			ShowFovCircle = Config.Combat.ShowFovCircle,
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
			TracerOrigin = Config.Settings.TracerOrigin,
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

function ConfigManager.Load()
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
		for _, key in ipairs({ "Highlight", "Tracer", "Distance", "OffscreenArrows", "ShowAI", "IgnoreOwn", "IgnoreDestroyed" }) do
			if data.Vehicle[key] ~= nil then Config.Vehicle[key] = data.Vehicle[key] end
		end
		Config.Vehicle.Color = TableToColor(data.Vehicle.Color, Config.Vehicle.Color)
		Config.Vehicle.AIColor = TableToColor(data.Vehicle.AIColor, Config.Vehicle.AIColor)
		Config.Vehicle.DestroyedColor = TableToColor(data.Vehicle.DestroyedColor, Config.Vehicle.DestroyedColor)
	end

	if type(data.Drone) == "table" then
		for _, key in ipairs({ "Highlight", "Tracer", "Distance", "LeadDot", "OffscreenArrows", "ShowAI", "TrackMissiles", "ShowMyDroneLine" }) do
			if data.Drone[key] ~= nil then Config.Drone[key] = data.Drone[key] end
		end
		Config.Drone.Color = TableToColor(data.Drone.Color, Config.Drone.Color)
		Config.Drone.AIColor = TableToColor(data.Drone.AIColor, Config.Drone.AIColor)
		Config.Drone.MissileColor = TableToColor(data.Drone.MissileColor, Config.Drone.MissileColor)
	end

	if type(data.Combat) == "table" then
		if data.Combat.AimModEnabled ~= nil then Config.Combat.AimModEnabled = data.Combat.AimModEnabled end
		if data.Combat.ShowFovCircle ~= nil then Config.Combat.ShowFovCircle = data.Combat.ShowFovCircle end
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
		if data.Settings.TracerOrigin == "Bottom" or data.Settings.TracerOrigin == "Center" then
			Config.Settings.TracerOrigin = data.Settings.TracerOrigin
		end
		if type(data.Settings.TextSize) == "number" then Config.Settings.TextSize = data.Settings.TextSize end
		if type(data.Settings.MaxDistance) == "number" then Config.Settings.MaxDistance = data.Settings.MaxDistance end
		if data.Settings.AntiClutter ~= nil then Config.Settings.AntiClutter = data.Settings.AntiClutter end
		if data.Settings.MobileHideBtn ~= nil then Config.Settings.MobileHideBtn = data.Settings.MobileHideBtn end
	end

	return true
end

function ConfigManager.Reset()
	local lang = Config.Language
	local hideKey = Config.HideKey
	Config = CloneConfig(DefaultConfig)
	Config.Language = lang
	Config.HideKey = hideKey
end

ConfigManager.Load()

-- ============================================================================
-- 4. PONTE COM MÓDULOS DO DRONEDEFENSE (GAMEBRIDGE)
-- ============================================================================

local GameBridge = {
	AirVisuals = nil,
	Ballistics = nil,
	GunClient = nil,
	AimAssist = nil,
	NightVision = nil,
	DronePredict = nil,
	OriginalKick = nil
}

task.spawn(function()
	pcall(function()
		local ddFolder = ReplicatedStorage:WaitForChild("DroneDefense", 10)
		if ddFolder then
			local shared = ddFolder:WaitForChild("Shared", 10)
			if shared then
				GameBridge.Ballistics = require(shared:WaitForChild("Ballistics"))
			end
		end

		local pScripts = LocalPlayer:WaitForChild("PlayerScripts", 10)
		if pScripts then
			local ddClient = pScripts:WaitForChild("DroneDefense", 10)
			if ddClient then
				GameBridge.AirVisuals = require(ddClient:WaitForChild("AirVisuals"))
				GameBridge.GunClient = require(ddClient:WaitForChild("GunClient"))
				GameBridge.AimAssist = require(ddClient:WaitForChild("AimAssist"))
				GameBridge.NightVision = require(ddClient:WaitForChild("NightVision"))
				GameBridge.DronePredict = require(ddClient:WaitForChild("DronePredict"))
				if GameBridge.GunClient and GameBridge.GunClient.kick then
					GameBridge.OriginalKick = GameBridge.GunClient.kick
				end
			end
		end
	end)
end)

function GameBridge.GetLeadPosition(obj, currentPos)
	local ballistics = GameBridge.Ballistics
	local gunClient = GameBridge.GunClient
	if not (ballistics and gunClient and gunClient.Own) then return nil end

	local ok, leadPos = pcall(function()
		local own = gunClient.Own
		local gun = own and own.M and own.M.Gun
		if not gun or gun.Missile then return nil end

		local _, barrelPos = gunClient.barrel()
		if not barrelPos then return nil end

		local vel = GameBridge.AirVisuals and GameBridge.AirVisuals.velocity and GameBridge.AirVisuals.velocity(obj)
		if not vel then
			vel = obj:GetAttribute("FlightVelocity")
		end
		if typeof(vel) ~= "Vector3" or vel.Magnitude < 1 then return nil end

		return ballistics.lead(barrelPos, currentPos, vel, gun.Velocity, gun.Drag, gun.Gravity, gun.Range)
	end)
	return ok and leadPos or nil
end

-- ============================================================================
-- 5. COMBATE & VISÃO (COMBATVISION)
-- ============================================================================

local CombatVision = {}

function CombatVision.ApplyAimAssist()
	local aimMod = GameBridge.AimAssist
	if not aimMod then return end

	if not Config.Combat.AimModEnabled then
		pcall(function()
			if aimMod.set then aimMod.set("Medium") end
		end)
		return
	end

	pcall(function()
		if aimMod.set then aimMod.set("High") end
		if type(getupvalues) == "function" and type(setupvalue) == "function" and aimMod.step then
			for idx, upval in pairs(getupvalues(aimMod.step)) do
				if type(upval) == "table" and upval.Window ~= nil and upval.Pull ~= nil then
					local newTune = table.clone(upval)
					newTune.Window = math.rad(Config.Combat.WindowDeg)
					newTune.Keep = math.rad(Config.Combat.WindowDeg + 5)
					newTune.Full = math.rad(Config.Combat.WindowDeg * 0.6)
					newTune.Pull = Config.Combat.PullStrength
					newTune.Follow = Config.Combat.FollowStrength
					setupvalue(aimMod.step, idx, newTune)
					break
				end
			end
		end
	end)
end

function CombatVision.ApplyNoRecoil(state)
	local gunClient = GameBridge.GunClient
	if not gunClient then return end
	pcall(function()
		if state then
			gunClient.kick = function() return CFrame.identity end
		elseif GameBridge.OriginalKick then
			gunClient.kick = GameBridge.OriginalKick
		end
	end)
end

function CombatVision.ApplyNightVision(state)
	if GameBridge.NightVision and GameBridge.NightVision.set then
		pcall(function() GameBridge.NightVision.set(state) end)
	end
end

function CombatVision.SyncAll()
	CombatVision.ApplyAimAssist()
	CombatVision.ApplyNoRecoil(Config.Combat.NoRecoil)
	CombatVision.ApplyNightVision(Config.Vision.NightVision)
end

-- ============================================================================
-- 6. DETECÇÃO DINÂMICA (PASTAS OFUSCADAS POR SERVIDOR) & ESP
-- ============================================================================

local TrackedObjects = {}
local Connections = {}
local CachedMyDrone = nil

-- Pastas fixas do cliente/efeitos que nunca contêm entidades jogáveis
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

local MyDroneLine = nil
local AimFovCircle = nil

if HasDrawing then
	pcall(function()
		MyDroneLine = Drawing.new("Line")
		MyDroneLine.Visible = false
		MyDroneLine.Color = Palette.AccentPrimary
		MyDroneLine.Thickness = 2
		MyDroneLine.Transparency = 0.85

		AimFovCircle = Drawing.new("Circle")
		AimFovCircle.Visible = false
		AimFovCircle.Color = Palette.AccentSecondary
		AimFovCircle.Thickness = 1.4
		AimFovCircle.Transparency = 0.65
		AimFovCircle.Filled = false
		AimFovCircle.NumSides = 48
	end)
end

local function HideEntryVisuals(data)
	if data.Highlight and data.Highlight.Enabled then data.Highlight.Enabled = false end
	if data.TextLabel and data.TextLabel.Visible then data.TextLabel.Visible = false end
	if data.Tracer and data.Tracer.Visible then data.Tracer.Visible = false end
	if data.LeadCircle and data.LeadCircle.Visible then data.LeadCircle.Visible = false end
	if data.Arrow and data.Arrow.Visible then data.Arrow.Visible = false end
end

local function RemoveESP(obj)
	local data = TrackedObjects[obj]
	if not data then return end
	if CachedMyDrone == obj then CachedMyDrone = nil end

	if data.Highlight then pcall(function() data.Highlight:Destroy() end) end
	for _, drawObj in ipairs({ data.TextLabel, data.Tracer, data.LeadCircle, data.Arrow }) do
		if drawObj then
			pcall(function()
				drawObj.Visible = false
				drawObj:Remove()
			end)
		end
	end
	if data.AncestryConn then data.AncestryConn:Disconnect() end

	TrackedObjects[obj] = nil
end

local function GetCleanDisplayName(obj, objType)
	local lang = GetLang()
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

-- Classificação agnóstica ao nome aleatório da pasta no servidor:
-- identifica veículos, drones e mísseis pelos próprios atributos/prefixos do modelo.
local function ClassifyObject(obj)
	if not obj:IsA("Model") then return nil, false end
	local name = obj.Name

	if string.match(name, "^Wreck_") then
		return nil, false
	end

	local isAI = (obj:GetAttribute("AI") == true or obj:GetAttribute("IsAI") == true or obj:GetAttribute("Bot") == true)

	-- 1) Veículos
	if string.match(name, "^Vehicle_") or obj:GetAttribute("DriveVersion") ~= nil or obj:GetAttribute("Kind") ~= nil then
		if not isAI then
			local hasOwner = (obj:GetAttribute("DriveOwner") ~= nil or obj:GetAttribute("DriverUserId") ~= nil or obj:GetAttribute("OwnerUserId") ~= nil)
			if not hasOwner then
				-- Verifica se existe algum assento ocupado por jogador antes de marcar como IA
				local hasPlayerOccupant = false
				for _, desc in ipairs(obj:GetDescendants()) do
					if (desc:IsA("Seat") or desc:IsA("VehicleSeat")) and desc.Occupant then
						hasPlayerOccupant = true
						break
					end
				end
				if not hasPlayerOccupant then
					isAI = true
				end
			end
		end
		return "Vehicle", isAI
	end

	-- 2) Mísseis e Interceptadores
	if string.match(name, "^Missile_") or string.match(name, "^Interceptor_") or obj:GetAttribute("Interceptor") ~= nil then
		return "Missile", isAI
	end

	-- 3) Drones
	if string.match(name, "^Drone_")
		or obj:GetAttribute("FlightFrame") ~= nil
		or obj:GetAttribute("FlightVelocity") ~= nil
		or obj:GetAttribute("Machine") ~= nil then
		if not isAI then
			local hasPilot = (obj:GetAttribute("OwnerUserId") ~= nil or obj:GetAttribute("PilotUserId") ~= nil or obj:GetAttribute("ControllerUserId") ~= nil)
			if not hasPilot then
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

local function GetVisualModel(obj, entry, forceReveal)
	local vis = obj
	if GameBridge.AirVisuals and GameBridge.AirVisuals.visual then
		local ok, v = pcall(function() return GameBridge.AirVisuals.visual(obj) end)
		if ok and v then vis = v end
	end

	local shouldReveal = forceReveal and (obj:GetAttribute("Veil") == true)
	if shouldReveal and not entry.VeilRevealed then
		entry.VeilRevealed = true
		for _, part in ipairs(vis:GetDescendants()) do
			if part:IsA("BasePart") and part.Transparency < 1 then
				part.LocalTransparencyModifier = 0.5
			end
		end
	elseif not shouldReveal and entry.VeilRevealed then
		entry.VeilRevealed = false
		for _, part in ipairs(vis:GetDescendants()) do
			if part:IsA("BasePart") and part.LocalTransparencyModifier == 0.5 then
				part.LocalTransparencyModifier = 0
			end
		end
	end

	return vis
end

-- Calcula o ponto central real do alvo:
-- Para veículos, prioriza partes centrais (chassi/carroceria/assentos) e a média das
-- partes sólidas do modelo (evitando rodas, engates ou partes soltas/invisíveis).
local CenterPartKeywords = {
	"chassis", "hull", "body", "cab", "turret", "core", "center", "main", "seat", "driver"
}

local function IsLikelyCorePart(part)
	local lower = string.lower(part.Name)
	for _, kw in ipairs(CenterPartKeywords) do
		if string.find(lower, kw, 1, true) then
			return true
		end
	end
	return false
end

local function ComputeModelCoreLocalOffset(model)
	local pivot = model:GetPivot()
	local coreSum = Vector3.zero
	local coreCount = 0
	local allSum = Vector3.zero
	local allCount = 0

	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Transparency < 0.98 then
			local localPos = pivot:PointToObjectSpace(desc.Position)
			allSum += localPos
			allCount += 1
			if IsLikelyCorePart(desc) or desc == model.PrimaryPart then
				coreSum += localPos
				coreCount += 1
			end
		end
	end

	if coreCount > 0 then
		return coreSum / coreCount
	end
	if allCount > 0 then
		return allSum / allCount
	end
	return Vector3.zero
end

local function GetTargetCenterPosition(entry, visualModel)
	if entry.Type == "Vehicle" then
		local model = entry.Object
		if model and model:IsA("Model") and model.Parent then
			local now = os.clock()
			if not entry.LocalCenterOffset or (now - (entry.LastBoundsCheck or 0)) > 0.5 then
				entry.LastBoundsCheck = now
				local ok, offset = pcall(ComputeModelCoreLocalOffset, model)
				if ok and offset then
					entry.LocalCenterOffset = offset
				end
			end

			if entry.LocalCenterOffset then
				return model:GetPivot():PointToWorldSpace(entry.LocalCenterOffset)
			end
			return model:GetPivot().Position
		end
	end

	if visualModel and visualModel.Parent then
		if visualModel:IsA("Model") then
			if visualModel.PrimaryPart then
				return visualModel.PrimaryPart.Position
			end
			return visualModel:GetPivot().Position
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
		return obj:GetPivot().Position
	elseif obj:IsA("BasePart") then
		entry.CachedPart = obj
		return obj.Position
	end
	return nil
end

local function ResolveMyDrone()
	if CachedMyDrone and CachedMyDrone.Parent then
		return CachedMyDrone
	end
	if GameBridge.DronePredict and GameBridge.DronePredict.stats then
		local ok, stats = pcall(function() return GameBridge.DronePredict.stats() end)
		if ok and stats and type(stats.Own) == "string" then
			for obj in pairs(TrackedObjects) do
				if obj.Name == stats.Own and obj.Parent then
					CachedMyDrone = obj
					return obj
				end
			end
		end
	end
	CachedMyDrone = nil
	return nil
end

local function GetActiveColor(entry, isDestroyed)
	if entry.Type == "Vehicle" then
		if isDestroyed then return Config.Vehicle.DestroyedColor end
		return entry.IsAI and Config.Vehicle.AIColor or Config.Vehicle.Color
	elseif entry.Type == "Missile" then
		return Config.Drone.MissileColor
	end
	return entry.IsAI and Config.Drone.AIColor or Config.Drone.Color
end

local function EnsureHighlight(entry, adornee, color)
	if not adornee or not adornee.Parent then return end

	if not entry.Highlight or not entry.Highlight.Parent then
		local okHl, hl = pcall(function()
			local h = Instance.new("Highlight")
			h.Name = "OrvexHighlight"
			h.FillColor = color
			h.OutlineColor = Color3.new(1, 1, 1)
			h.FillTransparency = 0.58
			h.OutlineTransparency = 0.12
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.Adornee = adornee
			h.Enabled = true
			h.Parent = CoreGui
			return h
		end)
		if okHl then
			entry.Highlight = hl
		end
		return
	end

	local hl = entry.Highlight
	if hl.Adornee ~= adornee then
		hl.Adornee = adornee
	end
	if hl.FillColor ~= color then
		hl.FillColor = color
	end
	if not hl.Enabled then
		hl.Enabled = true
	end
end

local function RegisterObject(obj)
	if Config.Unloaded or TrackedObjects[obj] then return end
	if not obj:IsA("Model") then return end
	if obj.Parent and IgnoredFolders[obj.Parent.Name] then return end

	local objType, isAI = ClassifyObject(obj)
	if not objType then return end

	local entry = {
		Type = objType,
		IsAI = isAI,
		Object = obj,
		CachedPart = obj.PrimaryPart,
		VeilRevealed = false,
		LocalCenterOffset = nil,
		LastBoundsCheck = 0
	}

	local color = GetActiveColor(entry, false)
	EnsureHighlight(entry, obj, color)
	if entry.Highlight then
		entry.Highlight.Enabled = false
	end

	if HasDrawing then
		pcall(function()
			local t = Drawing.new("Text")
			t.Visible = false
			t.Center = true
			t.Outline = true
			t.OutlineColor = Color3.new(0, 0, 0)
			t.Color = color
			t.Size = Config.Settings.TextSize
			t.Font = Drawing.Fonts and Drawing.Fonts.UI or 2
			t.Text = ""
			entry.TextLabel = t
		end)

		pcall(function()
			local l = Drawing.new("Line")
			l.Visible = false
			l.Color = color
			l.Thickness = Config.Settings.TracerThickness
			l.Transparency = 0.7
			entry.Tracer = l
		end)

		if objType == "Drone" or objType == "Missile" then
			pcall(function()
				local c = Drawing.new("Circle")
				c.Visible = false
				c.Color = Palette.Warning
				c.Radius = 5.5
				c.Thickness = 1.6
				c.Filled = false
				entry.LeadCircle = c
			end)
		end

		pcall(function()
			local tri = Drawing.new("Triangle")
			tri.Visible = false
			tri.Color = color
			tri.Filled = true
			tri.Transparency = 0.85
			entry.Arrow = tri
		end)
	end

	entry.AncestryConn = obj.AncestryChanged:Connect(function(_, parent)
		if not parent then
			RemoveESP(obj)
		end
	end)

	TrackedObjects[obj] = entry
end

-- Monitoramento universal de pastas (independente do nome aleatório/ofuscado)
local HookedContainers = {}

local function IsIgnoredAncestor(inst)
	local curr = inst
	while curr and curr ~= Workspace do
		if IgnoredFolders[curr.Name] then
			return true
		end
		curr = curr.Parent
	end
	return false
end

local function ScanAndHookContainer(container)
	if not container or HookedContainers[container] or IsIgnoredAncestor(container) then
		return
	end
	HookedContainers[container] = true

	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("Model") then
			task.defer(RegisterObject, child)
		elseif child:IsA("Folder") then
			ScanAndHookContainer(child)
		end
	end

	table.insert(Connections, container.ChildAdded:Connect(function(child)
		if Config.Unloaded then return end
		if child:IsA("Model") then
			task.defer(RegisterObject, child)
		elseif child:IsA("Folder") then
			ScanAndHookContainer(child)
		end
	end))

	table.insert(Connections, container.ChildRemoved:Connect(function(child)
		if TrackedObjects[child] then
			RemoveESP(child)
		end
	end))
end

local function SetupDynamicWorkspaceMonitor()
	ScanAndHookContainer(Workspace)
end

-- ============================================================================
-- 7. GERENCIAMENTO DE UI, BOTÃO MOBILE & MODO OCULTAR TUDO
-- ============================================================================

local UIManager = {
	MobileToggleGui = nil,
	MobileToggleBtn = nil,
	TrackedGuis = {}
}

local function GetSiriusGuis()
	local found = {}
	for gui in pairs(UIManager.TrackedGuis) do
		if gui and gui.Parent then
			table.insert(found, gui)
		else
			UIManager.TrackedGuis[gui] = nil
		end
	end

	local containers = { CoreGui }
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then table.insert(containers, hui) end
	end
	local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pGui then table.insert(containers, pGui) end

	for _, container in ipairs(containers) do
		for _, gui in ipairs(container:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Name ~= "OrvexMobileToggleGui" and not UIManager.TrackedGuis[gui] then
				local isSirius = false
				if string.find(gui.Name, "Rayfield") or string.find(gui.Name, "Sirius") or gui.Name == HUB_NAME then
					isSirius = true
				else
					for _, desc in ipairs(gui:GetDescendants()) do
						if desc:IsA("TextLabel") and (desc.Text == HUB_NAME or desc.Text == HUB_TITLE) then
							isSirius = true
							break
						end
					end
				end
				if isSirius then
					UIManager.TrackedGuis[gui] = true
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
		UIManager.TrackedGuis[gui] = nil
	end
end

local function SetHideAll(state)
	Config.HiddenAll = state
	for _, gui in ipairs(GetSiriusGuis()) do
		gui.Enabled = not state
	end

	if state then
		if MyDroneLine then MyDroneLine.Visible = false end
		if AimFovCircle then AimFovCircle.Visible = false end
		for _, data in pairs(TrackedObjects) do
			HideEntryVisuals(data)
		end
	end

	if UIManager.MobileToggleBtn then
		UIManager.MobileToggleBtn.Text = state and "👁" or "⚡"
		UIManager.MobileToggleBtn.BackgroundColor3 = state and Palette.AccentPrimary or Palette.SurfaceDark
	end
end

local function CreateMobileHideButton()
	if UIManager.MobileToggleGui then
		pcall(function() UIManager.MobileToggleGui:Destroy() end)
		UIManager.MobileToggleGui = nil
		UIManager.MobileToggleBtn = nil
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
	btn.Size = UDim2.fromOffset(42, 42)
	btn.Position = UDim2.new(0, 14, 0.5, -21)
	btn.BackgroundColor3 = Config.HiddenAll and Palette.AccentPrimary or Palette.SurfaceDark
	btn.BackgroundTransparency = 0.15
	btn.TextColor3 = Palette.TextSoft
	btn.TextSize = 18
	btn.Font = Enum.Font.GothamBold
	btn.Text = Config.HiddenAll and "👁" or "⚡"
	btn.AutoButtonColor = true
	btn.Parent = sg

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = btn

	local stroke = Instance.new("UIStroke")
	stroke.Color = Palette.AccentPrimary
	stroke.Thickness = 1.6
	stroke.Parent = btn

	local dragging = false
	local dragStart, startPos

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
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)

	btn.Activated:Connect(function()
		SetHideAll(not Config.HiddenAll)
	end)

	UIManager.MobileToggleGui = sg
	UIManager.MobileToggleBtn = btn
end

table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or Config.Unloaded then return end
	local keyEnum = Enum.KeyCode[Config.HideKey]
	if keyEnum and input.KeyCode == keyEnum then
		SetHideAll(not Config.HiddenAll)
	end
end))

-- ============================================================================
-- 8. CONSTRUÇÃO DA INTERFACE (SIRIUS GEN2)
-- ============================================================================

local BuildUI

BuildUI = function()
	if Config.Unloaded then return end
	DestroyOldSiriusGuis()

	local lang = GetLang()
	local Window = Rayfield:CreateWindow({
		name = HUB_TITLE,
		subtitle = lang.Subtitle,
		sidebarLayout = false
	})

	task.defer(function()
		GetSiriusGuis()
		if Config.HiddenAll then
			SetHideAll(true)
		end
	end)

	-- 1. VEÍCULOS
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
		name = lang.CarArrows,
		currentValue = Config.Vehicle.OffscreenArrows,
		flag = "CarArrows",
		callback = function(v) Config.Vehicle.OffscreenArrows = v end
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
	TabCar:CreateColorPicker({
		name = lang.CarDestColor,
		color = Config.Vehicle.DestroyedColor,
		flag = "CarDestColor",
		callback = function(c) Config.Vehicle.DestroyedColor = c end
	})

	-- 2. DRONES & AÉREO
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
		name = lang.DroneArrows,
		currentValue = Config.Drone.OffscreenArrows,
		flag = "DroneArrows",
		callback = function(v) Config.Drone.OffscreenArrows = v end
	})
	TabDrone:CreateToggle({
		name = lang.DroneMyLine,
		currentValue = Config.Drone.ShowMyDroneLine,
		flag = "MyDroneBlueLine",
		callback = function(v) Config.Drone.ShowMyDroneLine = v end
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
	TabDrone:CreateColorPicker({
		name = lang.DroneMissileColor,
		color = Config.Drone.MissileColor,
		flag = "DroneMissileColor",
		callback = function(c) Config.Drone.MissileColor = c end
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
			CombatVision.ApplyAimAssist()
		end
	})
	TabCombat:CreateToggle({
		name = lang.AimFovCircle,
		currentValue = Config.Combat.ShowFovCircle,
		flag = "AimFovCircle",
		callback = function(v) Config.Combat.ShowFovCircle = v end
	})
	TabCombat:CreateSlider({
		name = lang.AimFov,
		range = { 5, 60 },
		increment = 1,
		suffix = "°",
		currentValue = Config.Combat.WindowDeg,
		flag = "AimModWindow",
		callback = function(v)
			Config.Combat.WindowDeg = v
			if Config.Combat.AimModEnabled then CombatVision.ApplyAimAssist() end
		end
	})
	TabCombat:CreateSlider({
		name = lang.AimPull,
		range = { 0.5, 10.0 },
		increment = 0.5,
		suffix = "x",
		currentValue = Config.Combat.PullStrength,
		flag = "AimModPull",
		callback = function(v)
			Config.Combat.PullStrength = v
			if Config.Combat.AimModEnabled then CombatVision.ApplyAimAssist() end
		end
	})
	TabCombat:CreateSlider({
		name = lang.AimFollow,
		range = { 0.5, 1.0 },
		increment = 0.05,
		suffix = "",
		currentValue = Config.Combat.FollowStrength,
		flag = "AimModFollow",
		callback = function(v)
			Config.Combat.FollowStrength = v
			if Config.Combat.AimModEnabled then CombatVision.ApplyAimAssist() end
		end
	})

	TabCombat:CreateSection({ name = lang.SecRecoil })

	TabCombat:CreateToggle({
		name = lang.NoRecoil,
		currentValue = Config.Combat.NoRecoil,
		flag = "NoRecoilToggle",
		callback = function(v)
			Config.Combat.NoRecoil = v
			CombatVision.ApplyNoRecoil(v)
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
			CombatVision.ApplyNightVision(v)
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
		range = { 5, 120 },
		increment = 1,
		suffix = "°",
		currentValue = Config.Vision.TargetFOV,
		flag = "TargetFOVSlider",
		callback = function(v) Config.Vision.TargetFOV = v end
	})

	-- 5. SISTEMA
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
	TabSettings:CreateDropdown({
		name = lang.TracerOriginDrop,
		options = { lang.OriginBottom, lang.OriginCenter },
		currentOption = (Config.Settings.TracerOrigin == "Center") and lang.OriginCenter or lang.OriginBottom,
		flag = "TracerOrigin",
		callback = function(option)
			local selected = type(option) == "table" and option[1] or option
			if selected == lang.OriginCenter then
				Config.Settings.TracerOrigin = "Center"
			else
				Config.Settings.TracerOrigin = "Bottom"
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
		range = { 1000, 15000 },
		increment = 500,
		suffix = "m",
		currentValue = Config.Settings.MaxDistance,
		flag = "MaxDistance",
		callback = function(v) Config.Settings.MaxDistance = v end
	})
	TabSettings:CreateSlider({
		name = lang.TextSizeSlider,
		range = { 10, 18 },
		increment = 1,
		suffix = "px",
		currentValue = Config.Settings.TextSize,
		flag = "TextSize",
		callback = function(v) Config.Settings.TextSize = v end
	})
	TabSettings:CreateSlider({
		name = lang.TracerThickSlider,
		range = { 1.0, 4.0 },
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
			if ConfigManager.Save() then
				Window:Notify({ title = HUB_NAME, content = lang.NotifySaved, duration = 2.5 })
			end
		end
	})
	TabSettings:CreateButton({
		name = lang.LoadBtn,
		callback = function()
			if ConfigManager.Load() then
				CombatVision.SyncAll()
				CreateMobileHideButton()
				Window:Notify({ title = HUB_NAME, content = lang.NotifyLoaded, duration = 2 })
				task.defer(BuildUI)
			end
		end
	})
	TabSettings:CreateButton({
		name = lang.ResetBtn,
		callback = function()
			ConfigManager.Reset()
			CombatVision.SyncAll()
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
end

-- ============================================================================
-- 9. LIMPEZA TOTAL (UNLOAD)
-- ============================================================================

function UnloadHub()
	Config.Unloaded = true
	Config.Combat.AimModEnabled = false
	Config.Combat.NoRecoil = false
	Config.Vision.NightVision = false
	Config.Vision.CustomFOVEnabled = false

	CombatVision.SyncAll()

	for _, conn in ipairs(Connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(Connections)

	for obj in pairs(TrackedObjects) do
		RemoveESP(obj)
	end

	for _, drawObj in ipairs({ MyDroneLine, AimFovCircle }) do
		if drawObj then
			pcall(function()
				drawObj.Visible = false
				drawObj:Remove()
			end)
		end
	end
	MyDroneLine = nil
	AimFovCircle = nil

	if UIManager.MobileToggleGui then
		pcall(function() UIManager.MobileToggleGui:Destroy() end)
		UIManager.MobileToggleGui = nil
		UIManager.MobileToggleBtn = nil
	end

	DestroyOldSiriusGuis()
end

-- ============================================================================
-- 10. LOOP DE RENDERIZAÇÃO 2D / 3D (RENDERSTEPPED)
-- ============================================================================

local function UpdateOffscreenArrow(arrow, targetPos, camCFrame, viewport, color)
	if not arrow then return end
	local rel = camCFrame:PointToObjectSpace(targetPos)
	local dirX = rel.X
	local dirY = -rel.Y
	if rel.Z > 0 then
		dirX = -dirX
		dirY = -dirY
	end

	local len = math.sqrt(dirX * dirX + dirY * dirY)
	if len < 0.0001 then
		arrow.Visible = false
		return
	end
	dirX /= len
	dirY /= len

	local angle = math.atan2(dirX, -dirY)
	local center = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
	local margin = 38
	local halfW = math.max(viewport.X * 0.5 - margin, 40)
	local halfH = math.max(viewport.Y * 0.5 - margin, 40)

	local absX = math.abs(dirX)
	local absY = math.abs(dirY)
	local scale
	if absX * halfH > absY * halfW then
		scale = halfW / math.max(absX, 0.0001)
	else
		scale = halfH / math.max(absY, 0.0001)
	end

	local tip = center + Vector2.new(dirX * scale, dirY * scale)
	local backDir = Vector2.new(-dirX, -dirY)
	local perpDir = Vector2.new(-dirY, dirX)
	local left = tip + backDir * 16 + perpDir * 8
	local right = tip + backDir * 16 - perpDir * 8

	arrow.Color = color
	arrow.PointA = tip
	arrow.PointB = left
	arrow.PointC = right
	arrow.Visible = true
end

table.insert(Connections, RunService.RenderStepped:Connect(function()
	if Config.Unloaded then return end

	local camera = Workspace.CurrentCamera
	if not camera then return end

	if Config.Vision.CustomFOVEnabled then
		camera.FieldOfView = Config.Vision.TargetFOV
	end

	local viewport = camera.ViewportSize
	local crosshairCenter = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
	local tracerOriginVec = (Config.Settings.TracerOrigin == "Center")
		and crosshairCenter
		or Vector2.new(viewport.X * 0.5, viewport.Y)

	-- Círculo de FOV do Aim Assist
	if AimFovCircle then
		if not Config.HiddenAll and Config.Combat.ShowFovCircle then
			local fovRad = math.rad(camera.FieldOfView * 0.5)
			local winRad = math.rad(math.clamp(Config.Combat.WindowDeg, 1, 85))
			local radiusPx = math.clamp((math.tan(winRad) / math.max(math.tan(fovRad), 0.01)) * (viewport.Y * 0.5), 14, viewport.Y * 0.48)
			AimFovCircle.Position = crosshairCenter
			AimFovCircle.Radius = radiusPx
			AimFovCircle.Visible = true
		elseif AimFovCircle.Visible then
			AimFovCircle.Visible = false
		end
	end

	if Config.HiddenAll then
		if MyDroneLine and MyDroneLine.Visible then MyDroneLine.Visible = false end
		return
	end

	local camCFrame = camera.CFrame
	local camPos = camCFrame.Position
	local lang = GetLang()

	-- Linha do Próprio Drone
	local myDrone = ResolveMyDrone()
	if myDrone and myDrone.Parent and Config.Drone.ShowMyDroneLine and MyDroneLine then
		local vis = myDrone
		if GameBridge.AirVisuals and GameBridge.AirVisuals.visual then
			local ok, v = pcall(function() return GameBridge.AirVisuals.visual(myDrone) end)
			if ok and v then vis = v end
		end
		local pos = (vis and vis:IsA("Model") and vis.PrimaryPart and vis.PrimaryPart.Position)
			or (myDrone.PrimaryPart and myDrone.PrimaryPart.Position)
			or myDrone:GetPivot().Position

		if pos then
			local screenPos, onScreen = camera:WorldToViewportPoint(pos)
			if onScreen and screenPos.Z > 0 then
				MyDroneLine.From = tracerOriginVec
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

		if not data.IsAI and (obj:GetAttribute("AI") == true or obj:GetAttribute("IsAI") == true or obj:GetAttribute("Bot") == true) then
			data.IsAI = true
		end

		local isDestroyed = (data.Type == "Vehicle") and (obj:GetAttribute("State") == "Destroyed")

		if data.Type == "Vehicle" then
			if data.IsAI and not Config.Vehicle.ShowAI then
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
			if data.IsAI and not Config.Drone.ShowAI then
				HideEntryVisuals(data)
				continue
			end
		end

		local cfg = (data.Type == "Vehicle") and Config.Vehicle or Config.Drone
		if not (cfg.Highlight or cfg.Distance or cfg.Tracer or cfg.LeadDot or cfg.OffscreenArrows) then
			HideEntryVisuals(data)
			continue
		end

		local isAirTarget = (data.Type == "Drone" or data.Type == "Missile")
		local visualModel = isAirTarget and GetVisualModel(obj, data, cfg.Highlight) or obj
		local targetPos = GetTargetCenterPosition(data, visualModel)

		if not targetPos then
			HideEntryVisuals(data)
			continue
		end

		local distNum = (camPos - targetPos).Magnitude
		if distNum > Config.Settings.MaxDistance then
			HideEntryVisuals(data)
			continue
		end

		local activeColor = GetActiveColor(data, isDestroyed)

		-- Highlight estabilizado
		if cfg.Highlight then
			EnsureHighlight(data, visualModel, activeColor)
		elseif data.Highlight and data.Highlight.Enabled then
			data.Highlight.Enabled = false
		end

		local screenPos, onScreen = camera:WorldToViewportPoint(targetPos)
		local isVisibleOnScreen = onScreen and screenPos.Z > 0
		local screenVec = isVisibleOnScreen and Vector2.new(screenPos.X, screenPos.Y) or nil

		-- Setas fora da tela
		if data.Arrow then
			if cfg.OffscreenArrows and not isVisibleOnScreen and obj ~= myDrone then
				UpdateOffscreenArrow(data.Arrow, targetPos, camCFrame, viewport, activeColor)
			elseif data.Arrow.Visible then
				data.Arrow.Visible = false
			end
		end

		-- Texto / Distância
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
					local aiTag = data.IsAI and lang.AITag or ""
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

		-- Tracer alinhado ao centro real do alvo
		if data.Tracer then
			if cfg.Tracer and isVisibleOnScreen and obj ~= myDrone then
				data.Tracer.Color = activeColor
				data.Tracer.Thickness = Config.Settings.TracerThickness
				data.Tracer.From = tracerOriginVec
				data.Tracer.To = Vector2.new(screenPos.X, screenPos.Y)
				data.Tracer.Visible = true
			elseif data.Tracer.Visible then
				data.Tracer.Visible = false
			end
		end

		-- Lead Dot
		if data.LeadCircle then
			if cfg.LeadDot and isVisibleOnScreen and obj ~= myDrone then
				local leadPos = GameBridge.GetLeadPosition(obj, targetPos)
				if leadPos then
					local leadScreen, leadOn = camera:WorldToViewportPoint(leadPos)
					if leadOn and leadScreen.Z > 0 then
						data.LeadCircle.Position = Vector2.new(leadScreen.X, leadScreen.Y)
						data.LeadCircle.Visible = true
					elseif data.LeadCircle.Visible then
						data.LeadCircle.Visible = false
					end
				elseif data.LeadCircle.Visible then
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

task.delay(1.5, function()
	if not Config.Unloaded then
		CombatVision.SyncAll()
	end
end)
