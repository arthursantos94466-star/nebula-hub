local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ==========================================
-- JANELA PRINCIPAL (RAYFIELD GEN2)
-- ==========================================
local Window = Rayfield:CreateWindow({
    name = "Hub Teste • Delta",
    subtitle = "Mobile & PC",
    sidebarLayout = true,
    theme = "default"
})

local TabFarm = Window:CreateTab({ name = "Farm" })
local TabVisual = Window:CreateTab({ name = "Visual" })
local TabTeleporte = Window:CreateTab({ name = "Teleporte" })
local TabOficina = Window:CreateTab({ name = "Oficina" })
local TabMercado = Window:CreateTab({ name = "Mercado" })

-- ==========================================
-- CACHE DE ATMs E FUNÇÕES AUXILIARES
-- ==========================================
local CacheATMs = {} -- [NomeATM] = CFrame

local function getHRP()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function teleportarPara(cf)
    local hrp = getHRP()
    if hrp and cf then
        hrp.CFrame = cf
        return true
    end
    return false
end

local function getCFrameObjeto(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj.CFrame end
    if obj:IsA("Model") then
        if obj.PrimaryPart then return obj.PrimaryPart.CFrame end
        local part = obj:FindFirstChildWhichIsA("BasePart", true)
        if part then return part.CFrame end
    end
    local part = obj:FindFirstChildWhichIsA("BasePart", true)
    return part and part.CFrame or nil
end

-- Verifica se o caixa já está explodido (CrimeDano.Queimado)
local function isATMQueimado(atm)
    if not atm then return false end
    local crimeDano = atm:FindFirstChild("CrimeDano")
    if crimeDano then
        local queimado = crimeDano:FindFirstChild("Queimado")
        if queimado then
            if queimado:IsA("BoolValue") then
                return queimado.Value == true
            elseif queimado:IsA("BasePart") then
                return queimado.Transparency < 1
            else
                return true
            end
        end
    end
    return false
end

-- Localiza o prompt exato: ATM.ATM.ATM.CrimeATM.ProximityPrompt (com fallback recursivo)
local function getPromptATM(atm)
    if not atm then return nil end
    local atm1 = atm:FindFirstChild("ATM")
    local atm2 = atm1 and atm1:FindFirstChild("ATM")
    local crimeATM = atm2 and atm2:FindFirstChild("CrimeATM")
    local prompt = crimeATM and crimeATM:FindFirstChildOfClass("ProximityPrompt")
    if prompt then return prompt end

    local fallback = atm:FindFirstChild("CrimeATM", true)
    if fallback then
        return fallback:IsA("ProximityPrompt") and fallback or fallback:FindFirstChildOfClass("ProximityPrompt")
    end
    return nil
end

-- Verifica se a bomba ainda está em contagem (ATM.ATM.ATM.BombaContagem)
local function getBombaContagem(atm)
    if not atm then return nil end
    local atm1 = atm:FindFirstChild("ATM")
    local atm2 = atm1 and atm1:FindFirstChild("ATM")
    if atm2 and atm2:FindFirstChild("BombaContagem") then
        return atm2:FindFirstChild("BombaContagem")
    end
    return atm:FindFirstChild("BombaContagem", true)
end

local function registrarATMsNoCache()
    local pastaATMs = Workspace:FindFirstChild("Crimes") and Workspace.Crimes:FindFirstChild("ATMs")
    if not pastaATMs then return end
    for _, atm in ipairs(pastaATMs:GetChildren()) do
        local prompt = getPromptATM(atm)
        local cf = (prompt and getCFrameObjeto(prompt.Parent)) or getCFrameObjeto(atm)
        if cf then
            CacheATMs[atm.Name] = cf
        end
    end
end

-- Registra imediatamente ao iniciar e monitora novos carregamentos (StreamingEnabled)
registrarATMsNoCache()
task.spawn(function()
    while task.wait(2) do
        registrarATMsNoCache()
    end
end)

local function ativarPrompt(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") then return end
    prompt.HoldDuration = 0
    if typeof(fireproximityprompt) == "function" then
        fireproximityprompt(prompt)
    else
        prompt:InputHoldBegin()
        task.wait(0.03)
        prompt:InputHoldEnd()
    end
end

-- Coleta simultânea em área (raio determinado) de todos os dinheiros no local
local function coletarDinheiroNoRaio(centroPos, raio)
    local pastaDinheiro = Workspace:FindFirstChild("DinheiroNoChao")
    if not pastaDinheiro then return 0 end

    local alvosNoRaio = {}
    for _, item in ipairs(pastaDinheiro:GetChildren()) do
        local parteDinheiro = item:FindFirstChild("Dinheiro") or item:FindFirstChildWhichIsA("BasePart", true) or (item:IsA("BasePart") and item or nil)
        local prompt = (parteDinheiro and parteDinheiro:FindFirstChildOfClass("ProximityPrompt")) or item:FindFirstChildWhichIsA("ProximityPrompt", true)
        local cf = getCFrameObjeto(parteDinheiro) or getCFrameObjeto(item)

        if cf and prompt and prompt.Enabled then
            local dist = (cf.Position - centroPos).Magnitude
            if dist <= raio then
                table.insert(alvosNoRaio, {
                    item = item,
                    cf = cf,
                    prompt = prompt,
                    dist = dist
                })
            end
        end
    end

    if #alvosNoRaio == 0 then return 0 end

    -- Teleporta para o primeiro monte de dinheiro da área para garantir proximidade de rede
    local hrp = getHRP()
    if hrp then
        hrp.CFrame = alvosNoRaio[1].cf + Vector3.new(0, 2, 0)
        task.wait(0.2)
    end

    -- Dispara TODOS os prompts dentro do raio simultaneamente (sem esperar um por um)
    for _, alvo in ipairs(alvosNoRaio) do
        if alvo.prompt and alvo.prompt.Parent and alvo.prompt.Enabled then
            alvo.prompt.HoldDuration = 0
            alvo.prompt.MaxActivationDistance = math.max(alvo.prompt.MaxActivationDistance, raio + 15)
            task.spawn(function()
                ativarPrompt(alvo.prompt)
            end)
        end
    end

    task.wait(0.35)

    -- Segunda passada rápida caso algum maço tenha ficado fora do alcance da primeira posição
    for _, alvo in ipairs(alvosNoRaio) do
        if alvo.item and alvo.item.Parent and alvo.prompt and alvo.prompt.Parent and alvo.prompt.Enabled then
            if getHRP() then
                getHRP().CFrame = alvo.cf + Vector3.new(0, 2, 0)
            end
            task.spawn(function()
                ativarPrompt(alvo.prompt)
            end)
            task.wait(0.08)
        end
    end

    return #alvosNoRaio
end

-- Verifica saldo no leaderstats
local function getDinheiroJogador()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if not ls then return 0 end
    for _, v in ipairs(ls:GetChildren()) do
        if v:IsA("IntValue") or v:IsA("NumberValue") then
            local n = v.Name:lower()
            if n:find("dinheiro") or n:find("money") or n:find("cash") or n:find("saldo") or n:find("grana") then
                return v.Value
            end
        end
    end
    local firstNum = ls:FindFirstChildWhichIsA("IntValue") or ls:FindFirstChildWhichIsA("NumberValue")
    return firstNum and firstNum.Value or 0
end

-- Verifica item na Backpack ou equipado no Character
local function verificarItemNoInventario(nomeItem)
    local alvo = nomeItem:lower()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, item in ipairs(bp:GetChildren()) do
            if item.Name:lower():find(alvo) then return item end
        end
    end
    local char = LocalPlayer.Character
    if char then
        for _, item in ipairs(char:GetChildren()) do
            if item:IsA("Tool") and item.Name:lower():find(alvo) then return item end
        end
    end
    return nil
end

-- Coordenada do Mercado Negro
local CF_MERCADO_NEGRO = CFrame.new(1990.77, 46.3094, -1893.45, 0.97456, -3.79781e-08, -0.224126, 2.67682e-08, 1, -5.30543e-08, 0.224126, 4.57051e-08, 0.97456)

local comprandoAgora = false
local function comprarNoMercado(itemNome, custo)
    if comprandoAgora then return false end
    local saldo = getDinheiroJogador()
    if saldo < custo then
        Window:Notify({
            title = "Saldo Insuficiente",
            content = string.format("Você tem R$ %d, mas %s custa R$ %d.", saldo, itemNome, custo),
            duration = 4
        })
        return false
    end

    local hrp = getHRP()
    if not hrp then return false end

    comprandoAgora = true
    local posOriginal = hrp.CFrame

    hrp.CFrame = CF_MERCADO_NEGRO
    task.wait(1.2)

    local ok = pcall(function()
        local Event = ReplicatedStorage.Crimes.Remotes.Shop
        Event:InvokeServer("Buy", itemNome, "MercadoNegro")
    end)

    task.wait(0.8)

    if getHRP() then
        getHRP().CFrame = posOriginal
    end
    task.wait(0.3)

    comprandoAgora = false

    local itemRecebido = verificarItemNoInventario(itemNome)
    if ok and itemRecebido then
        Window:Notify({
            title = "Compra Concluída",
            content = itemNome .. " confirmado no inventário!",
            duration = 3
        })
        return true
    else
        Window:Notify({
            title = "Aviso de Compra",
            content = "Teleporte concluído. Verifique seu inventário.",
            duration = 3
        })
        return ok
    end
end

-- ==========================================
-- 1. CATEGORIA: FARM
-- ==========================================
TabFarm:CreateSection({ name = "Automação" })

-- Função 1: Clique Instantâneo
local cliqueInstantaneoAtivo = false
local connPromptHold = nil

TabFarm:CreateToggle({
    name = "Clique Instantâneo",
    description = "Remove o tempo de segurar nos ProximityPrompts.",
    value = false,
    callback = function(state)
        cliqueInstantaneoAtivo = state
        if state then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") then
                    obj.HoldDuration = 0
                end
            end
            connPromptHold = ProximityPromptService.PromptButtonHoldBegan:Connect(function(prompt)
                if cliqueInstantaneoAtivo then
                    prompt.HoldDuration = 0
                    ativarPrompt(prompt)
                end
            end)
        else
            if connPromptHold then
                connPromptHold:Disconnect()
                connPromptHold = nil
            end
        end
    end
})

-- Função 2: Auto Lockpick
local autoLockpickAtivo = false
local ultimoDisparoLockpick = 0

local function buscarInterfaceLockpick()
    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not playerGui then return nil, nil end
    local frameLockpick = playerGui:FindFirstChild("Lockpick", true)
    if not frameLockpick or not frameLockpick.Parent then return nil, nil end

    local pontaAgulha, botaoDestravar = nil, nil
    for _, obj in ipairs(frameLockpick:GetDescendants()) do
        if obj:IsA("Frame") and obj.Size == UDim2.fromOffset(16, 16) then
            pontaAgulha = obj
        elseif obj:IsA("TextButton") and obj.Text == "DESTRAVAR" then
            botaoDestravar = obj
        end
    end
    return pontaAgulha, botaoDestravar
end

TabFarm:CreateToggle({
    name = "Auto Lockpick",
    description = "Destrava automaticamente quando a agulha entra na zona laranja.",
    value = false,
    callback = function(state)
        autoLockpickAtivo = state
        if getgenv().AutoLockpickConn then
            getgenv().AutoLockpickConn:Disconnect()
            getgenv().AutoLockpickConn = nil
        end
        if state then
            getgenv().AutoLockpickConn = RunService.RenderStepped:Connect(function()
                if not autoLockpickAtivo or os.clock() - ultimoDisparoLockpick < 0.36 then return end
                local pontaAgulha, botaoDestravar = buscarInterfaceLockpick()
                if not pontaAgulha or not botaoDestravar then return end

                local cor = pontaAgulha.BackgroundColor3
                if cor.R < 0.99 or cor.G < 0.99 or cor.B < 0.99 then
                    ultimoDisparoLockpick = os.clock()
                    if typeof(firesignal) == "function" then
                        firesignal(botaoDestravar.MouseButton1Click)
                    else
                        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                        task.delay(0.02, function()
                            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Space, false, game)
                        end)
                    end
                end
            end)
        end
    end
})

-- Função 3: Auto Caixa (ATM) com Coleta Simultânea em Raio
local autoCaixaAtivo = false
local raioColetaATM = 35 -- Raio em studs ao redor do caixa explodido

TabFarm:CreateSlider({
    name = "Raio de Coleta do Dinheiro (ATM)",
    description = "Distância máxima ao redor do caixa para pegar todos os maços de uma vez.",
    range = { 10, 80 },
    increment = 5,
    suffix = "studs",
    value = 35,
    callback = function(val)
        raioColetaATM = val
    end
})

TabFarm:CreateToggle({
    name = "Auto Caixa (ATM)",
    description = "Ignora caixas queimados, planta bomba, espera explosão e pega TODO dinheiro no raio.",
    value = false,
    callback = function(state)
        autoCaixaAtivo = state
        if not state then return end

        task.spawn(function()
            while autoCaixaAtivo do
                local hrp = getHRP()
                if not hrp then task.wait(1) continue end

                -- 1. Verifica inventário pela Bomba
                local bomba = verificarItemNoInventario("Bomba")
                if not bomba then
                    Window:Notify({ title = "Auto Caixa", content = "Sem Bomba no inventário. Indo comprar...", duration = 2 })
                    local comprou = comprarNoMercado("Bomba", 3500)
                    if not comprou then
                        autoCaixaAtivo = false
                        break
                    end
                    task.wait(0.5)
                    bomba = verificarItemNoInventario("Bomba")
                end

                if not bomba then
                    Window:Notify({ title = "Auto Caixa", content = "Bomba não encontrada no inventário.", duration = 3 })
                    autoCaixaAtivo = false
                    break
                end

                -- 2. Atualiza cache e ordena todos os ATMs conhecidos (mais perto -> mais longe)
                registrarATMsNoCache()
                local listaOrdenada = {}
                for nomeATM, cfATM in pairs(CacheATMs) do
                    local d = (hrp.Position - cfATM.Position).Magnitude
                    table.insert(listaOrdenada, { nome = nomeATM, cf = cfATM, dist = d })
                end
                table.sort(listaOrdenada, function(a, b) return a.dist < b.dist end)

                if #listaOrdenada == 0 then
                    Window:Notify({ title = "Auto Caixa", content = "Nenhum ATM registrado no cache ainda.", duration = 3 })
                    task.wait(3)
                    continue
                end

                local encontrouCaixaValido = false

                for _, alvo in ipairs(listaOrdenada) do
                    if not autoCaixaAtivo then break end

                    -- Teleporta perto do ATM do cache para carregar o modelo no Workspace
                    getHRP().CFrame = alvo.cf * CFrame.new(0, 0, 2.5)
                    task.wait(0.85)

                    registrarATMsNoCache()
                    local pastaATMs = Workspace:FindFirstChild("Crimes") and Workspace.Crimes:FindFirstChild("ATMs")
                    local objATM = pastaATMs and pastaATMs:FindFirstChild(alvo.nome)

                    -- Pula se o caixa já estiver explodido (CrimeDano.Queimado)
                    if objATM and isATMQueimado(objATM) then
                        continue
                    end

                    local promptATM = getPromptATM(objATM)

                    if promptATM and promptATM.Enabled then
                        encontrouCaixaValido = true

                        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                        if hum and bomba.Parent == LocalPlayer.Backpack then
                            hum:EquipTool(bomba)
                            task.wait(0.25)
                        end

                        promptATM.HoldDuration = 0
                        ativarPrompt(promptATM)
                        Window:Notify({ title = "Auto Caixa", content = "Bomba colocada em " .. alvo.nome .. "! Aguardando detonação...", duration = 4 })

                        task.wait(0.6)

                        -- Aguarda até o caixa queimar (explodir) ou atingir 16s
                        local inicioEspera = os.clock()
                        while autoCaixaAtivo and (os.clock() - inicioEspera < 18) do
                            local queimado = isATMQueimado(objATM)
                            local contagem = getBombaContagem(objATM)
                            if queimado or (not contagem and (os.clock() - inicioEspera >= 15.2)) then
                                break
                            end
                            task.wait(0.3)
                        end
                        if not autoCaixaAtivo then break end

                        -- Pequena pausa para os objetos Dinheiro spawnarem em workspace.DinheiroNoChao
                        task.wait(0.6)

                        -- Coleta SIMULTANEAMENTE todos os maços de dinheiro dentro do raio do caixa
                        local qtdPega = coletarDinheiroNoRaio(alvo.cf.Position, raioColetaATM)
                        if qtdPega == 0 then
                            -- Tenta novamente após 0.6s caso o servidor tenha atrasado o spawn das notas
                            task.wait(0.6)
                            qtdPega = coletarDinheiroNoRaio(alvo.cf.Position, raioColetaATM)
                        end

                        Window:Notify({
                            title = "Auto Caixa",
                            content = string.format("Coleta concluída (%d maços no raio de %d studs)!", qtdPega, raioColetaATM),
                            duration = 3
                        })
                        break
                    end
                end

                if not encontrouCaixaValido and autoCaixaAtivo then
                    Window:Notify({ title = "Auto Caixa", content = "Todos os ATMs estão queimados ou em cooldown. Aguardando...", duration = 3 })
                    task.wait(4)
                end

                task.wait(1.2)
            end
        end)
    end
})

TabFarm:CreateButton({
    name = "Pegar Todo Dinheiro no Raio Agora",
    description = "Teleporta e dispara simultaneamente todos os prompts de DinheiroNoChao próximos.",
    callback = function()
        local hrp = getHRP()
        if not hrp then return end
        local qtd = coletarDinheiroNoRaio(hrp.Position, raioColetaATM)
        Window:Notify({
            title = "Coleta em Área",
            content = qtd > 0 and (qtd .. " maços de dinheiro coletados!") or "Nenhum dinheiro encontrado nesse raio.",
            duration = 2
        })
    end
})

-- Função 4: Auto Moto (Placeholder)
TabFarm:CreateButton({
    name = "Auto Moto (Em breve)",
    description = "Reservado para implementação futura.",
    callback = function()
        Window:Notify({ title = "Auto Moto", content = "Função ainda não implementada.", duration = 2 })
    end
})

-- Função 5: Auto Tirar Peças + Iniciar (Ignora motos que ainda têm CrimeRoubo ativo)
local autoPecasAtivo = false

local function motoPrecisaSerRoubada(driveSeat)
    local crimeRoubo = driveSeat:FindFirstChild("CrimeRoubo")
    if crimeRoubo then
        local promptRoubo = crimeRoubo:FindFirstChildWhichIsA("ProximityPrompt")
        if promptRoubo and promptRoubo.Enabled then
            return true
        end
    end
    return false
end

TabFarm:CreateToggle({
    name = "Auto Tirar Peças + Iniciar",
    description = "Ignora motos não roubadas (CrimeRoubo), inicia desmanche e tira as 5 peças.",
    value = false,
    callback = function(state)
        autoPecasAtivo = state
        if not state then return end

        task.spawn(function()
            while autoPecasAtivo do
                local hrp = getHRP()
                local pastaMotos = Workspace:FindFirstChild("MotosDaCidade")
                if hrp and pastaMotos then
                    local motoMaisPerto, menorDist = nil, math.huge

                    for _, moto in ipairs(pastaMotos:GetChildren()) do
                        local ds = moto:FindFirstChild("DriveSeat")
                        if ds and not motoPrecisaSerRoubada(ds) then
                            local crimeDesmanche = ds:FindFirstChild("CrimeDesmanche")
                            local pIniciar = crimeDesmanche and crimeDesmanche:FindFirstChildWhichIsA("ProximityPrompt")
                            local crimeEtapa = ds:FindFirstChild("CrimeEtapa")
                            local pEtapa = crimeEtapa and crimeEtapa:FindFirstChildWhichIsA("ProximityPrompt")

                            if (pIniciar and pIniciar.Enabled) or (pEtapa and pEtapa.Enabled) then
                                local d = (hrp.Position - ds.Position).Magnitude
                                if d < menorDist then
                                    menorDist = d
                                    motoMaisPerto = moto
                                end
                            end
                        end
                    end

                    if motoMaisPerto and motoMaisPerto:FindFirstChild("DriveSeat") then
                        local ds = motoMaisPerto.DriveSeat
                        hrp.CFrame = ds.CFrame * CFrame.new(0, 2, 2)
                        task.wait(0.35)

                        local crimeDesmanche = ds:FindFirstChild("CrimeDesmanche")
                        local promptIniciar = crimeDesmanche and crimeDesmanche:FindFirstChildWhichIsA("ProximityPrompt")
                        if promptIniciar and promptIniciar.Enabled then
                            promptIniciar.HoldDuration = 0
                            ativarPrompt(promptIniciar)
                            task.wait(0.6)
                        end

                        for i = 1, 5 do
                            if not autoPecasAtivo then break end
                            local crimeEtapa = ds:FindFirstChild("CrimeEtapa")
                            local promptEtapa = crimeEtapa and crimeEtapa:FindFirstChildWhichIsA("ProximityPrompt")
                            if promptEtapa then
                                promptEtapa.HoldDuration = 0
                                ativarPrompt(promptEtapa)
                            end
                            task.wait(0.55)
                        end
                    end
                end
                task.wait(1)
            end
        end)
    end
})

-- ==========================================
-- 2. CATEGORIA: VISUAL (ESP & VIEW)
-- ==========================================
TabVisual:CreateSection({ name = "ESP" })

local function criarESP(adornee, tagName, texto, cor)
    if not adornee then return end
    if not adornee:FindFirstChild(tagName .. "_HL") then
        local hl = Instance.new("Highlight")
        hl.Name = tagName .. "_HL"
        hl.Adornee = adornee
        hl.FillColor = cor
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
        hl.Parent = adornee
    end
    if not adornee:FindFirstChild(tagName .. "_BB") then
        local bb = Instance.new("BillboardGui")
        bb.Name = tagName .. "_BB"
        bb.Adornee = adornee
        bb.Size = UDim2.new(0, 140, 0, 30)
        bb.StudsOffset = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop = true
        bb.Parent = adornee

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Text = texto
        lbl.TextColor3 = cor
        lbl.TextStrokeTransparency = 0
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 13
        lbl.Parent = bb
    end
end

local function limparESP(raiz, tagName)
    if not raiz then return end
    for _, obj in ipairs(raiz:GetDescendants()) do
        if obj.Name == tagName .. "_HL" or obj.Name == tagName .. "_BB" then
            obj:Destroy()
        end
    end
end

-- ESP Polícia
local espPoliciaAtivo = false
TabVisual:CreateToggle({
    name = "ESP Polícia",
    description = "Destaca jogadores no time Polícia.",
    value = false,
    callback = function(state)
        espPoliciaAtivo = state
        if not state then
            for _, p in ipairs(Players:GetPlayers()) do
                if p.Character then limparESP(p.Character, "ESP_Policia") end
            end
            return
        end
        task.spawn(function()
            while espPoliciaAtivo do
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then
                        if p.Team and p.Team.Name == "Polícia" then
                            criarESP(p.Character, "ESP_Policia", "🚓 " .. p.Name, Color3.fromRGB(40, 120, 255))
                        else
                            limparESP(p.Character, "ESP_Policia")
                        end
                    end
                end
                task.wait(1)
            end
        end)
    end
})

-- ESP Cidadão
local espCidadaoAtivo = false
TabVisual:CreateToggle({
    name = "ESP Cidadão",
    description = "Destaca jogadores no time Cidadão.",
    value = false,
    callback = function(state)
        espCidadaoAtivo = state
        if not state then
            for _, p in ipairs(Players:GetPlayers()) do
                if p.Character then limparESP(p.Character, "ESP_Cidadao") end
            end
            return
        end
        task.spawn(function()
            while espCidadaoAtivo do
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then
                        if p.Team and p.Team.Name == "Cidadão" then
                            criarESP(p.Character, "ESP_Cidadao", "👤 " .. p.Name, Color3.fromRGB(235, 235, 235))
                        else
                            limparESP(p.Character, "ESP_Cidadao")
                        end
                    end
                end
                task.wait(1)
            end
        end)
    end
})

-- ESP Caixa (ATM)
local espAtmAtivo = false
TabVisual:CreateToggle({
    name = "ESP Caixa (ATM)",
    description = "Mostra os caixas carregados em workspace.Crimes.ATMs.",
    value = false,
    callback = function(state)
        espAtmAtivo = state
        local pasta = Workspace:FindFirstChild("Crimes") and Workspace.Crimes:FindFirstChild("ATMs")
        if not state then
            limparESP(pasta, "ESP_ATM")
            return
        end
        task.spawn(function()
            while espAtmAtivo do
                pasta = Workspace:FindFirstChild("Crimes") and Workspace.Crimes:FindFirstChild("ATMs")
                if pasta then
                    for _, atm in ipairs(pasta:GetChildren()) do
                        local queimado = isATMQueimado(atm)
                        local txt = queimado and ("🔥 " .. atm.Name .. " (Queimado)") or ("🏧 " .. atm.Name)
                        local cor = queimado and Color3.fromRGB(220, 60, 60) or Color3.fromRGB(45, 220, 90)
                        criarESP(atm, "ESP_ATM", txt, cor)
                    end
                end
                task.wait(1.5)
            end
        end)
    end
})

-- ESP Moto
local espMotoAtivo = false
TabVisual:CreateToggle({
    name = "ESP Moto",
    description = "Mostra as motos carregadas em workspace.MotosDaCidade.",
    value = false,
    callback = function(state)
        espMotoAtivo = state
        local pasta = Workspace:FindFirstChild("MotosDaCidade")
        if not state then
            limparESP(pasta, "ESP_Moto")
            return
        end
        task.spawn(function()
            while espMotoAtivo do
                pasta = Workspace:FindFirstChild("MotosDaCidade")
                if pasta then
                    for _, moto in ipairs(pasta:GetChildren()) do
                        criarESP(moto, "ESP_Moto", "🏍️ " .. moto.Name, Color3.fromRGB(255, 170, 30))
                    end
                end
                task.wait(1.5)
            end
        end)
    end
})

-- ==========================================
-- VIEW (ESPECTAR) MOTOS - PLAYER & MAPA
-- ==========================================
local function resetarCameraPlayer()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        Camera.CameraSubject = hum
    end
end

local function espectarModelo(modelo)
    if not modelo or not modelo.Parent then
        Window:Notify({ title = "View (Espectar)", content = "Moto não está mais carregada no Workspace.", duration = 2 })
        return
    end
    local alvo = modelo:FindFirstChild("DriveSeat") or modelo.PrimaryPart or modelo:FindFirstChildWhichIsA("BasePart", true)
    if alvo then
        Camera.CameraSubject = alvo
        Window:Notify({ title = "View Ativado", content = "Observando: " .. modelo.Name, duration = 2 })
    end
end

-- View 1: Moto Spawnada pelo Player (workspace.SpawnedVehicles)
TabVisual:CreateSection({ name = "View • Moto Player (SpawnedVehicles)" })

local mapaViewPlayer = {}
local viewPlayerSelecionada = nil

local function listarMotosViewPlayer()
    mapaViewPlayer = {}
    local opcoes = {}
    local pasta = Workspace:FindFirstChild("SpawnedVehicles")
    if not pasta then return { "Nenhuma moto encontrada" } end

    for idx, moto in ipairs(pasta:GetChildren()) do
        local label = string.format("[%d] %s", idx, moto.Name)
        mapaViewPlayer[label] = moto
        table.insert(opcoes, label)
    end

    if #opcoes == 0 then return { "Nenhuma moto encontrada" } end
    viewPlayerSelecionada = opcoes[1]
    return opcoes
end

local dropdownViewPlayer = TabVisual:CreateDropdown({
    name = "Motos Spawnadas (Player)",
    options = listarMotosViewPlayer(),
    callback = function(val)
        viewPlayerSelecionada = val
    end
})

local grupoViewPlayer = TabVisual:CreateGroup()
grupoViewPlayer:CreateButton({
    name = "Espectar Moto Player",
    callback = function()
        local moto = viewPlayerSelecionada and mapaViewPlayer[viewPlayerSelecionada]
        espectarModelo(moto)
    end
})
grupoViewPlayer:CreateButton({
    name = "Atualizar",
    callback = function()
        local nova = listarMotosViewPlayer()
        dropdownViewPlayer:Refresh(nova)
        if nova[1] then dropdownViewPlayer:Set(nova[1]) end
    end
})
grupoViewPlayer:CreateButton({
    name = "Parar View",
    callback = function()
        resetarCameraPlayer()
    end
})

-- View 2: Moto Spawnada pelo Mapa (workspace.MotosDaCidade)
TabVisual:CreateSection({ name = "View • Moto Mapa (MotosDaCidade)" })

local mapaViewCidade = {}
local viewCidadeSelecionada = nil

local function listarMotosViewCidade()
    mapaViewCidade = {}
    local opcoes = {}
    local pasta = Workspace:FindFirstChild("MotosDaCidade")
    if not pasta then return { "Nenhuma moto encontrada" } end

    for idx, moto in ipairs(pasta:GetChildren()) do
        local label = string.format("[%d] %s", idx, moto.Name)
        mapaViewCidade[label] = moto
        table.insert(opcoes, label)
    end

    if #opcoes == 0 then return { "Nenhuma moto encontrada" } end
    viewCidadeSelecionada = opcoes[1]
    return opcoes
end

local dropdownViewCidade = TabVisual:CreateDropdown({
    name = "Motos do Mapa (MotosDaCidade)",
    options = listarMotosViewCidade(),
    callback = function(val)
        viewCidadeSelecionada = val
    end
})

local grupoViewCidade = TabVisual:CreateGroup()
grupoViewCidade:CreateButton({
    name = "Espectar Moto Mapa",
    callback = function()
        local moto = viewCidadeSelecionada and mapaViewCidade[viewCidadeSelecionada]
        espectarModelo(moto)
    end
})
grupoViewCidade:CreateButton({
    name = "Atualizar",
    callback = function()
        local nova = listarMotosViewCidade()
        dropdownViewCidade:Refresh(nova)
        if nova[1] then dropdownViewCidade:Set(nova[1]) end
    end
})
grupoViewCidade:CreateButton({
    name = "Parar View",
    callback = function()
        resetarCameraPlayer()
    end
})

-- ==========================================
-- 3. CATEGORIA: TELEPORTE
-- ==========================================
TabTeleporte:CreateSection({ name = "Locais Fixos" })

TabTeleporte:CreateButton({
    name = "Motoka Loko",
    callback = function()
        teleportarPara(CFrame.new(1991.4, 46.2441, -1891.77, -0.204811, -3.87989e-08, 0.978802, -7.65633e-09, 1, 3.80371e-08, -0.978802, 2.96395e-10, -0.204811))
    end
})

TabTeleporte:CreateButton({
    name = "Oficina",
    callback = function()
        teleportarPara(CFrame.new(548.243, 23.0624, 513.44, 0.602882, -1.18196e-08, 0.79783, -1.7867e-09, 1, 1.61648e-08, -0.79783, -1.11709e-08, 0.602882))
    end
})

TabTeleporte:CreateButton({
    name = "Desmanche",
    callback = function()
        teleportarPara(CFrame.new(2009.74, 56.5176, -121.005, 0.167922, 8.0375e-08, -0.9858, -3.04475e-08, 1, 7.63463e-08, 0.9858, 1.71949e-08, 0.167922))
    end
})

-- Teleporte Caixa (ATM) - Mais perto ao mais longe
TabTeleporte:CreateSection({ name = "Teleporte Caixa (ATM)" })

local mapaATMs = {}
local atmSelecionado = nil

local function listarATMsOrdenados()
    registrarATMsNoCache()
    mapaATMs = {}
    local opcoes = {}
    local hrp = getHRP()

    local listaTemp = {}
    for nome, cf in pairs(CacheATMs) do
        local dist = hrp and math.floor((hrp.Position - cf.Position).Magnitude) or 0
        table.insert(listaTemp, { nome = nome, cf = cf, dist = dist })
    end

    table.sort(listaTemp, function(a, b) return a.dist < b.dist end)

    for _, item in ipairs(listaTemp) do
        local label = string.format("%s (%dm)", item.nome, item.dist)
        mapaATMs[label] = item.cf
        table.insert(opcoes, label)
    end

    if #opcoes == 0 then return { "Nenhum ATM encontrado" } end
    atmSelecionado = opcoes[1]
    return opcoes
end

local dropdownATM = TabTeleporte:CreateDropdown({
    name = "Caixas (Mais perto -> Mais longe)",
    options = listarATMsOrdenados(),
    callback = function(val)
        atmSelecionado = val
    end
})

local grupoATM = TabTeleporte:CreateGroup()
grupoATM:CreateButton({
    name = "Teleportar ATM",
    callback = function()
        local cf = atmSelecionado and mapaATMs[atmSelecionado]
        if cf then
            teleportarPara(cf * CFrame.new(0, 0, 3))
        else
            Window:Notify({ title = "Teleporte ATM", content = "Atualize a lista e selecione um caixa.", duration = 2 })
        end
    end
})
grupoATM:CreateButton({
    name = "Atualizar Lista",
    callback = function()
        local novaLista = listarATMsOrdenados()
        dropdownATM:Refresh(novaLista)
        if novaLista[1] then dropdownATM:Set(novaLista[1]) end
    end
})

-- Teleporte Moto Mapa (MotosDaCidade) - Mais perto ao mais longe
TabTeleporte:CreateSection({ name = "Teleporte Moto (Mapa)" })

local mapaMotosCidade = {}
local motoCidadeSelecionada = nil

local function listarMotosCidadeOrdenadas()
    mapaMotosCidade = {}
    local opcoes = {}
    local hrp = getHRP()
    local pasta = Workspace:FindFirstChild("MotosDaCidade")
    if not pasta then return { "Nenhuma moto encontrada" } end

    local listaTemp = {}
    for _, moto in ipairs(pasta:GetChildren()) do
        local cf = getCFrameObjeto(moto)
        if cf then
            local dist = hrp and math.floor((hrp.Position - cf.Position).Magnitude) or 0
            table.insert(listaTemp, { nome = moto.Name, cf = cf, dist = dist })
        end
    end

    table.sort(listaTemp, function(a, b) return a.dist < b.dist end)

    for _, item in ipairs(listaTemp) do
        local label = string.format("%s (%dm)", item.nome, item.dist)
        mapaMotosCidade[label] = item.cf
        table.insert(opcoes, label)
    end

    if #opcoes == 0 then return { "Nenhuma moto encontrada" } end
    motoCidadeSelecionada = opcoes[1]
    return opcoes
end

local dropdownMotoCidade = TabTeleporte:CreateDropdown({
    name = "Motos do Mapa (Mais perto -> Mais longe)",
    options = listarMotosCidadeOrdenadas(),
    callback = function(val)
        motoCidadeSelecionada = val
    end
})

local grupoMotoCidade = TabTeleporte:CreateGroup()
grupoMotoCidade:CreateButton({
    name = "Teleportar Moto Mapa",
    callback = function()
        local cf = motoCidadeSelecionada and mapaMotosCidade[motoCidadeSelecionada]
        if cf then
            teleportarPara(cf + Vector3.new(0, 3, 0))
        else
            Window:Notify({ title = "Teleporte Moto", content = "Atualize a lista e selecione uma moto.", duration = 2 })
        end
    end
})
grupoMotoCidade:CreateButton({
    name = "Atualizar Lista",
    callback = function()
        local novaLista = listarMotosCidadeOrdenadas()
        dropdownMotoCidade:Refresh(novaLista)
        if novaLista[1] then dropdownMotoCidade:Set(novaLista[1]) end
    end
})

-- Teleporte Moto Player (SpawnedVehicles) - Mais perto ao mais longe
TabTeleporte:CreateSection({ name = "Teleporte Moto Player" })

local mapaMotosPlayer = {}
local motoPlayerSelecionada = nil

local function listarMotosPlayerOrdenadas()
    mapaMotosPlayer = {}
    local opcoes = {}
    local hrp = getHRP()
    local pasta = Workspace:FindFirstChild("SpawnedVehicles")
    if not pasta then return { "Nenhuma moto encontrada" } end

    local listaTemp = {}
    for _, moto in ipairs(pasta:GetChildren()) do
        local cf = getCFrameObjeto(moto)
        if cf then
            local dist = hrp and math.floor((hrp.Position - cf.Position).Magnitude) or 0
            table.insert(listaTemp, { nome = moto.Name, cf = cf, dist = dist })
        end
    end

    table.sort(listaTemp, function(a, b) return a.dist < b.dist end)

    for _, item in ipairs(listaTemp) do
        local label = string.format("%s (%dm)", item.nome, item.dist)
        mapaMotosPlayer[label] = item.cf
        table.insert(opcoes, label)
    end

    if #opcoes == 0 then return { "Nenhuma moto encontrada" } end
    motoPlayerSelecionada = opcoes[1]
    return opcoes
end

local dropdownMotoPlayer = TabTeleporte:CreateDropdown({
    name = "Motos Player (Mais perto -> Mais longe)",
    options = listarMotosPlayerOrdenadas(),
    callback = function(val)
        motoPlayerSelecionada = val
    end
})

local grupoMotoPlayer = TabTeleporte:CreateGroup()
grupoMotoPlayer:CreateButton({
    name = "Teleportar Moto Player",
    callback = function()
        local cf = motoPlayerSelecionada and mapaMotosPlayer[motoPlayerSelecionada]
        if cf then
            teleportarPara(cf + Vector3.new(0, 3, 0))
        else
            Window:Notify({ title = "Teleporte Moto Player", content = "Atualize a lista e selecione uma moto.", duration = 2 })
        end
    end
})
grupoMotoPlayer:CreateButton({
    name = "Atualizar Lista",
    callback = function()
        local novaLista = listarMotosPlayerOrdenadas()
        dropdownMotoPlayer:Refresh(novaLista)
        if novaLista[1] then dropdownMotoPlayer:Set(novaLista[1]) end
    end
})

-- ==========================================
-- 4. CATEGORIA: OFICINA
-- ==========================================
TabOficina:CreateSection({ name = "Proteção e Performance" })

-- 1. Anti RagDoll (Anti Queda)
TabOficina:CreateButton({
    name = "Anti RagDoll (Anti Queda)",
    description = "Desativa o sistema de quedas da moto em ReplicatedStorage.Moto.Config.",
    callback = function()
        local ok, err = pcall(function()
            local Moto = ReplicatedStorage:WaitForChild("Moto")
            local Config = require(Moto:WaitForChild("Config"))
            Config.Queda.Ativa = false
            Config.Queda.VelocidadeMinima = 999999
            Config.Queda.PerdaDeVelocidade = 999999
            Config.Queda.TomboGraus = 180
            Config.Queda.TempoNoChao = 0
            Config.Queda.Impulso = 0
            Config.Queda.GarupaCaiJunto = false
            Config.Queda.SemSubirDepois = 0
        end)
        if ok then
            Window:Notify({ title = "Oficina", content = "Anti RagDoll (Anti Queda) aplicado!", duration = 3 })
        else
            Window:Notify({ title = "Erro", content = tostring(err), duration = 4 })
        end
    end
})

-- Função auxiliar de Grip nas rodas físicas
local function aplicarGripNasRodas(moto)
    if not moto then return end
    local tunerModule = moto:FindFirstChild("Tuner")
    if tunerModule and tunerModule:IsA("ModuleScript") then
        local cfg = require(tunerModule)
        cfg.FTireFriction = 5.0
        cfg.RTireFriction = 5.0
        cfg.FTireCompound = 3
        cfg.RTireCompound = 3
        cfg.CGHeight = 0.30
        cfg.WeightDistribution = 50
        cfg.FGyroDamp = 280
        cfg.RGyroDamp = 280
        cfg.SteerAngle = 16
        cfg.LeanProgressiveness = 22
        cfg.TCS = true
        cfg.TCSThreshold = 4
        cfg.TCSGradient = 8
        cfg.TCSLimit = 10
    end

    local fSec = moto:FindFirstChild("FrontSection")
    local rSec = moto:FindFirstChild("RearSection")
    local rodas = {}
    if fSec and fSec:FindFirstChild("Wheel") then table.insert(rodas, fSec.Wheel) end
    if rSec and rSec:FindFirstChild("Wheel") then table.insert(rodas, rSec.Wheel) end

    for _, roda in ipairs(rodas) do
        if roda:IsA("BasePart") then
            roda.CustomPhysicalProperties = PhysicalProperties.new(1.5, 5.0, 0.0, 100.0, 100.0)
        end
        for _, sub in ipairs(roda:GetDescendants()) do
            if sub:IsA("BasePart") then
                sub.CustomPhysicalProperties = PhysicalProperties.new(1.5, 5.0, 0.0, 100.0, 100.0)
            end
        end
    end
end

-- 2. Tunar Moto (COM GRIP INTEGRADO)
local gripTunarLoop = false

TabOficina:CreateButton({
    name = "Tunar Moto (Potência + Freios + Grip)",
    description = "Aumenta potência (480HP), câmbio rápido, freios ABS e aplica Grip máximo nas rodas.",
    callback = function()
        local spawned = Workspace:FindFirstChild("SpawnedVehicles")
        local count = 0
        if spawned then
            for _, moto in ipairs(spawned:GetChildren()) do
                local tunerModule = moto:FindFirstChild("Tuner")
                if tunerModule and tunerModule:IsA("ModuleScript") then
                    local cfg = require(tunerModule)
                    cfg.Engine = true
                    cfg.Horsepower = 480
                    cfg.Redline = 12500
                    cfg.PeakRPM = 11000
                    cfg.MH_PeakRPM = 11000
                    cfg.MT_PeakRPM = 12000
                    cfg.RevAccel = 1200
                    cfg.RevBounce = 450
                    cfg.NeutralRev = true

                    cfg.Turbochargers = 2
                    cfg.T_Boost = 18
                    cfg.T_Efficiency = 10
                    cfg.Superchargers = 1
                    cfg.S_Boost = 14
                    cfg.S_Efficiency = 10

                    cfg.Flywheel = 150
                    cfg.QuickShifter = true
                    cfg.QuickShiftTime = 0.05
                    cfg.ShiftUpTime = 0.04
                    cfg.ShiftDnTime = 0.04
                    cfg.RPMEngage = 3000
                    cfg.ClutchEngage = 75
                    cfg.TransModes = { "Auto", "DCT" }
                    cfg.AutoShiftMode = "RPM"
                    cfg.AutoShiftType = "DCT"
                    cfg.AutoUpThresh = 300
                    cfg.AutoDownThresh = 2000
                    cfg.Clutch = false

                    cfg.FinalDrive = 2.65
                    cfg.Ratios = { 0, 3.40, 2.45, 1.85, 1.45, 1.15, 0.92 }

                    cfg.Limiter = false
                    cfg.SpeedLimit = 999
                    cfg.Drag = 0.15

                    cfg.FBrakeForce = 700
                    cfg.RBrakeForce = 600
                    cfg.PBrakeForce = 900
                    cfg.LinkedBrakes = true
                    cfg.BrakesRatio = 55
                    cfg.ABS = true
                    cfg.ABSThreshold = 10

                    aplicarGripNasRodas(moto)
                    count += 1
                end
            end
        end

        if not gripTunarLoop then
            gripTunarLoop = true
            task.spawn(function()
                while gripTunarLoop do
                    local char = LocalPlayer.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    local seat = hum and hum.SeatPart
                    if seat and seat.Parent then
                        aplicarGripNasRodas(seat.Parent)
                    end
                    task.wait(1)
                end
            end)
        end

        Window:Notify({
            title = "Oficina • Tunar Moto",
            content = count > 0 and ("Tunagem + Grip aplicados em " .. count .. " moto(s)! Desça e suba na moto.") or "Nenhuma moto encontrada.",
            duration = 3
        })
    end
})

-- 3. Antissuperaquecimento (Separado)
local antiSuperaquecimentoAtivo = false

local function matarEngineOverheat(raiz)
    if not raiz then return end
    for _, obj in ipairs(raiz:GetDescendants()) do
        if obj:IsA("LocalScript") and obj.Name == "EngineOverheat" then
            if obj:FindFirstChild("Blown") then obj.Blown.Value = false end
            if obj:FindFirstChild("Celsius") then obj.Celsius.Value = 85 end
            if obj.Parent and obj.Parent:FindFirstChild("Temp") then
                obj.Parent.Temp.Text = "85°c"
                obj.Parent.Temp.TextColor3 = Color3.fromRGB(255, 255, 255)
            end
            obj.Disabled = true
        elseif obj.Name == "IsOn" and obj:IsA("BoolValue") then
            obj.Value = true
        end
    end
end

LocalPlayer:WaitForChild("PlayerGui").DescendantAdded:Connect(function(desc)
    if antiSuperaquecimentoAtivo and desc.Name == "EngineOverheat" and desc:IsA("LocalScript") then
        task.wait(0.05)
        matarEngineOverheat(LocalPlayer.PlayerGui)
    end
end)

TabOficina:CreateToggle({
    name = "Antissuperaquecimento (Travar 85°C)",
    description = "Impede o motor de esquentar e desligar aos 130°C (100% seguro).",
    value = false,
    callback = function(state)
        antiSuperaquecimentoAtivo = state
        if state then
            matarEngineOverheat(LocalPlayer:FindFirstChild("PlayerGui"))
            matarEngineOverheat(Workspace:FindFirstChild("SpawnedVehicles"))
            task.spawn(function()
                while antiSuperaquecimentoAtivo do
                    matarEngineOverheat(LocalPlayer:FindFirstChild("PlayerGui"))
                    task.wait(0.5)
                end
            end)
        end
    end
})

-- ==========================================
-- FUNÇÃO NEUTRO (N) EM QUALQUER MARCHA
-- ==========================================
TabOficina:CreateSection({ name = "Câmbio e Corte de Giro" })

local function jogarNoNeutroQualquerMarcha()
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not pGui then return end

    for _, interface in ipairs(pGui:GetChildren()) do
        local driveScript = interface:FindFirstChild("Drive")
        local buttons = interface:FindFirstChild("Buttons")
        local values = interface:FindFirstChild("Values")

        if driveScript and values then
            if getsenv then
                pcall(function()
                    local env = getsenv(driveScript)
                    if env and debug and debug.getupvalues and debug.setupvalue then
                        for _, fn in pairs(env) do
                            if type(fn) == "function" then
                                local ups = debug.getupvalues(fn)
                                for idx, val in pairs(ups) do
                                    if type(val) == "number" and val >= 1 and val <= 8 and values:FindFirstChild("Gear") and val == values.Gear.Value then
                                        debug.setupvalue(fn, idx, 0)
                                    end
                                end
                            end
                        end
                    end
                end)
            end

            if buttons then
                local downBtn = buttons:FindFirstChild("DownGear")
                if downBtn and getconnections then
                    for i = 1, 6 do
                        for _, conn in ipairs(getconnections(downBtn.MouseButton1Down)) do
                            conn:Fire()
                        end
                        task.wait(0.015)
                    end
                end
            end

            if values:FindFirstChild("Gear") then
                values.Gear.Value = 0
            end
        end
    end
end

local function atualizarBotaoNeutroFlutuante(visivel)
    local guiParent = pcall(function() return CoreGui.Name end) and CoreGui or LocalPlayer:WaitForChild("PlayerGui")
    local antigo = guiParent:FindFirstChild("BotaoNeutroOficinaMobile")
    if antigo then antigo:Destroy() end

    if not visivel then return end

    local sg = Instance.new("ScreenGui")
    sg.Name = "BotaoNeutroOficinaMobile"
    sg.ResetOnSpawn = false
    sg.Parent = guiParent

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 110, 0, 44)
    btn.Position = UDim2.new(0.80, 0, 0.44, 0)
    btn.BackgroundColor3 = Color3.fromRGB(220, 45, 45)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.Text = "NEUTRO (N)"
    btn.Active = true
    btn.Draggable = true
    btn.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 1.5
    stroke.Parent = btn

    btn.MouseButton1Click:Connect(function()
        jogarNoNeutroQualquerMarcha()
        btn.BackgroundColor3 = Color3.fromRGB(40, 190, 80)
        task.wait(0.15)
        btn.BackgroundColor3 = Color3.fromRGB(220, 45, 45)
    end)
end

local neutroAtivo = false
TabOficina:CreateToggle({
    name = "Neutro (N) em Qualquer Marcha",
    description = "Cria botão flutuante (e tecla N) para jogar no Neutro acima da 2ª marcha e cortar giro.",
    value = false,
    callback = function(state)
        neutroAtivo = state
        atualizarBotaoNeutroFlutuante(state)
    end
})

TabOficina:CreateButton({
    name = "Jogar no Neutro (N) Agora",
    description = "Coloca a moto imediatamente no Neutro (Gear 0) em qualquer marcha.",
    callback = function()
        jogarNoNeutroQualquerMarcha()
    end
})

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if neutroAtivo and input.KeyCode == Enum.KeyCode.N then
        jogarNoNeutroQualquerMarcha()
    end
end)

-- ==========================================
-- CONTROLE DE GRAU CORRIGIDO (SEM TREMER)
-- ==========================================
TabOficina:CreateSection({ name = "Controle de Grau (Suave • Sem Tremer)" })

local modoGrau = "Normal"
local grauTravadoAtivo = false

local function getMotoAtual()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if seat and seat.Parent and seat.Parent:FindFirstChild("Body") then
        return seat.Parent
    end
    return nil
end

local function atualizarBotaoGrauFlutuante(visivel)
    local guiParent = pcall(function() return CoreGui.Name end) and CoreGui or LocalPlayer:WaitForChild("PlayerGui")
    local antigo = guiParent:FindFirstChild("BotaoGrauTravadoMobile")
    if antigo then antigo:Destroy() end

    if not visivel then return end

    local sg = Instance.new("ScreenGui")
    sg.Name = "BotaoGrauTravadoMobile"
    sg.ResetOnSpawn = false
    sg.Parent = guiParent

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 115, 0, 44)
    btn.Position = UDim2.new(0.80, 0, 0.35, 0)
    btn.BackgroundColor3 = grauTravadoAtivo and Color3.fromRGB(40, 190, 80) or Color3.fromRGB(220, 45, 45)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.Text = grauTravadoAtivo and "GRAU: ON" or "GRAU: OFF"
    btn.Active = true
    btn.Draggable = true
    btn.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = btn

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Thickness = 1.5
    stroke.Parent = btn

    btn.MouseButton1Click:Connect(function()
        grauTravadoAtivo = not grauTravadoAtivo
        btn.BackgroundColor3 = grauTravadoAtivo and Color3.fromRGB(40, 190, 80) or Color3.fromRGB(220, 45, 45)
        btn.Text = grauTravadoAtivo and "GRAU: ON" or "GRAU: OFF"
    end)
end

local toggleGrauTravado, toggleAntiGrau

toggleGrauTravado = TabOficina:CreateToggle({
    name = "Grau Automático / Botão Travado",
    description = "Empina suave sem tremer e deixa fazer curvas livremente.",
    value = false,
    callback = function(state)
        if state then
            modoGrau = "Travado"
            grauTravadoAtivo = true
            if toggleAntiGrau and toggleAntiGrau.value then
                toggleAntiGrau:Set(false, true)
            end
            atualizarBotaoGrauFlutuante(true)
        else
            grauTravadoAtivo = false
            if modoGrau == "Travado" then modoGrau = "Normal" end
            atualizarBotaoGrauFlutuante(false)
        end
    end
})

toggleAntiGrau = TabOficina:CreateToggle({
    name = "Zero Empinada (Anti-Grau)",
    description = "Evita empinar na arrancada sem puxar a moto para o chão.",
    value = false,
    callback = function(state)
        if state then
            modoGrau = "AntiGrau"
            grauTravadoAtivo = false
            atualizarBotaoGrauFlutuante(false)
            if toggleGrauTravado and toggleGrauTravado.value then
                toggleGrauTravado:Set(false, true)
            end
        else
            if modoGrau == "AntiGrau" then modoGrau = "Normal" end
        end
    end
})

RunService.Heartbeat:Connect(function()
    local moto = getMotoAtual()
    if not moto then return end

    local body = moto:FindFirstChild("Body")
    local weight = body and body:FindFirstChild("Weight")
    if not weight then return end

    local gyro = weight:FindFirstChild("wheelie")
    if not gyro then
        gyro = Instance.new("BodyGyro")
        gyro.Name = "wheelie"
        gyro.Parent = weight
    end

    if modoGrau == "Travado" and grauTravadoAtivo then
        gyro.D = 85
        gyro.P = 550
        gyro.MaxTorque = Vector3.new(650, 0, 0)
        local lookFlat = Vector3.new(weight.CFrame.LookVector.X, 0, weight.CFrame.LookVector.Z)
        if lookFlat.Magnitude > 0.01 then
            gyro.CFrame = CFrame.new(weight.Position, weight.Position + lookFlat.Unit) * CFrame.Angles(math.rad(34), 0, 0)
        end
    elseif modoGrau == "AntiGrau" then
        local pitchAtual = math.asin(math.clamp(weight.CFrame.LookVector.Y, -1, 1))
        if pitchAtual > math.rad(8) then
            gyro.D = 90
            gyro.P = 600
            gyro.MaxTorque = Vector3.new(750, 0, 0)
            local lookFlat = Vector3.new(weight.CFrame.LookVector.X, 0, weight.CFrame.LookVector.Z)
            if lookFlat.Magnitude > 0.01 then
                gyro.CFrame = CFrame.new(weight.Position, weight.Position + lookFlat.Unit) * CFrame.Angles(0, 0, 0)
            end
        else
            gyro.MaxTorque = Vector3.new(0, 0, 0)
        end
    end
end)

-- ==========================================
-- 5. CATEGORIA: MERCADO
-- ==========================================
TabMercado:CreateSection({ name = "Mercado Negro (Com Intervalo de Segurança)" })

TabMercado:CreateButton({
    name = "Comprar Lockpick (R$ 800)",
    description = "Verifica saldo, teleporta, aguarda, compra Lockpick e volta.",
    callback = function()
        task.spawn(function()
            comprarNoMercado("Lockpick", 800)
        end)
    end
})

TabMercado:CreateButton({
    name = "Comprar Bomba (R$ 3.500)",
    description = "Verifica saldo, teleporta, aguarda, compra Bomba e volta.",
    callback = function()
        task.spawn(function()
            comprarNoMercado("Bomba", 3500)
        end)
    end
})
