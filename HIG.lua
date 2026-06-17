-- ===== CONFIGURAÇÕES DO ESP =====
local Config = {
    -- Cores do Highlight
    FillColor = Color3.fromRGB(175, 25, 255),
    DepthMode = "AlwaysOnTop",
    FillTransparency = 0.5,
    OutlineColor = Color3.fromRGB(255, 255, 255),
    OutlineTransparency = 0,
    
    -- Opções de visibilidade
    ShowName = true,        -- Mostrar nome do jogador
    ShowHealth = true,      -- Mostrar vida do jogador
    ShowDistance = false,   -- Mostrar distância do jogador (opcional)
    
    -- Cores do texto
    NameColor = Color3.fromRGB(255, 255, 255),
    HealthColor = Color3.fromRGB(0, 255, 0),
    HealthColorWarning = Color3.fromRGB(255, 165, 0),
    HealthColorDanger = Color3.fromRGB(255, 0, 0),
    
    -- Tamanhos e fontes
    NameSize = 9,
    HealthSize = 9,
    FontName = Enum.Font.GothamBold,
    FontHealth = Enum.Font.Gotham,
    
    -- Offset do Billboard
    BillboardOffset = Vector3.new(0, 3, 0),
    BillboardSize = UDim2.new(0, 120, 0, 25),
    
    -- Cores do time (para usar com times)
    UseTeamColor = true,    -- Usar a cor do time no highlight
}

-- ===== SISTEMA DE CORES DOS TIMES =====
local TeamColors = {
    ["Vermelho"] = Color3.fromRGB(255, 0, 0),
    ["Azul"] = Color3.fromRGB(0, 0, 255),
    ["Verde"] = Color3.fromRGB(0, 255, 0),
    ["Amarelo"] = Color3.fromRGB(255, 255, 0),
    ["Roxo"] = Color3.fromRGB(128, 0, 128),
    ["Laranja"] = Color3.fromRGB(255, 165, 0),
    ["Rosa"] = Color3.fromRGB(255, 192, 203),
    ["Branco"] = Color3.fromRGB(255, 255, 255),
    ["Preto"] = Color3.fromRGB(0, 0, 0),
    ["Cinza"] = Color3.fromRGB(128, 128, 128),
}

-- Função para obter a cor do time
local function GetTeamColor(player)
    if player.Team then
        local teamName = player.Team.Name
        if TeamColors[teamName] then
            return TeamColors[teamName]
        else
            -- Se o time não estiver na lista, gerar uma cor baseada no nome
            return Color3.fromHSV((string.byte(teamName, 1) or 0) / 255, 0.8, 1)
        end
    end
    return Config.FillColor -- Cor padrão se não tiver time
end

-- ===== CRIAR O ESP COMPLETO =====
local function CreateESP(player)
    -- Verifica se é o próprio jogador
    if player == lp then return end
    
    -- Verifica se é do mesmo time
    if lp.Team and player.Team and lp.Team == player.Team then return end
    
    -- Remove ESP antigo se existir
    local oldESP = Storage:FindFirstChild(player.Name)
    if oldESP then
        oldESP:Destroy()
    end
    
    -- Definir a cor do highlight
    local fillColor = Config.FillColor
    if Config.UseTeamColor and player.Team then
        fillColor = GetTeamColor(player)
    end
    
    -- CRIAR HIGHLIGHT (o ESP em si)
    local highlight = Instance.new("Highlight")
    highlight.Name = player.Name
    highlight.FillColor = fillColor
    highlight.DepthMode = Config.DepthMode
    highlight.FillTransparency = Config.FillTransparency
    highlight.OutlineColor = Config.OutlineColor
    highlight.OutlineTransparency = Config.OutlineTransparency
    highlight.Parent = Storage
    
    if player.Character then
        highlight.Adornee = player.Character
    end
    
    -- CRIAR BILLBOARD (nome e vida)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = player.Name .. "_Billboard"
    billboard.Size = Config.BillboardSize
    billboard.StudsOffset = Config.BillboardOffset
    billboard.AlwaysOnTop = true
    billboard.Parent = Storage
    
    if player.Character then
        billboard.Adornee = player.Character
    end
    
    -- ===== CRIAR OS TEXTOS =====
    local labels = {}
    
    -- Nome do jogador
    if Config.ShowName then
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
        nameLabel.Position = UDim2.new(0, 0, 0, -6)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = player.Name
        nameLabel.TextColor3 = Config.NameColor
        nameLabel.TextSize = Config.NameSize
        nameLabel.Font = Config.FontName
        nameLabel.TextStrokeTransparency = 0.3
        nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        nameLabel.Parent = billboard
        labels.Name = nameLabel
    end
    
    -- Vida do jogador
    if Config.ShowHealth then
        local healthLabel = Instance.new("TextLabel")
        healthLabel.Size = UDim2.new(1, 0, 0.5, 0)
        healthLabel.Position = UDim2.new(0, 0, 0.5, -6)
        healthLabel.BackgroundTransparency = 1
        healthLabel.Text = "[100%]"
        healthLabel.TextColor3 = Config.HealthColor
        healthLabel.TextSize = Config.HealthSize
        healthLabel.Font = Config.FontHealth
        healthLabel.TextStrokeTransparency = 0.3
        healthLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        healthLabel.Parent = billboard
        labels.Health = healthLabel
    end
    
    -- Distância (opcional)
    if Config.ShowDistance then
        local distLabel = Instance.new("TextLabel")
        distLabel.Size = UDim2.new(1, 0, 0.5, 0)
        distLabel.Position = UDim2.new(0, 0, 0, 12)
        distLabel.BackgroundTransparency = 1
        distLabel.Text = "0m"
        distLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        distLabel.TextSize = 8
        distLabel.Font = Enum.Font.Gotham
        distLabel.TextStrokeTransparency = 0.3
        distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        distLabel.Parent = billboard
        labels.Distance = distLabel
    end
    
    -- ===== FUNÇÃO PARA ATUALIZAR A VIDA =====
    local function UpdateHealth()
        if not Config.ShowHealth then return end
        local char = player.Character
        if char and char:FindFirstChild("Humanoid") and labels.Health then
            local humanoid = char.Humanoid
            local healthPercent = math.floor((humanoid.Health / humanoid.MaxHealth) * 100)
            labels.Health.Text = "[" .. healthPercent .. "%]"
            
            if healthPercent > 50 then
                labels.Health.TextColor3 = Config.HealthColor
            elseif healthPercent > 25 then
                labels.Health.TextColor3 = Config.HealthColorWarning
            else
                labels.Health.TextColor3 = Config.HealthColorDanger
            end
        end
    end
    
    -- ===== FUNÇÃO PARA ATUALIZAR A DISTÂNCIA =====
    local function UpdateDistance()
        if not Config.ShowDistance then return end
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") and labels.Distance then
            local dist = (player.Character.HumanoidRootPart.Position - lp.Character.HumanoidRootPart.Position).Magnitude
            labels.Distance.Text = math.floor(dist) .. "m"
        end
    end
    
    -- ===== CONEXÃO PARA QUANDO O PERSONAGEM SPAWNAR =====
    local charConn = player.CharacterAdded:Connect(function(char)
        highlight.Adornee = char
        billboard.Adornee = char
        wait(0.5)
        UpdateHealth()
        
        -- Conectar à mudança de vida
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.HealthChanged:Connect(UpdateHealth)
        end
    end)
    
    -- Se já tiver personagem, atualiza agora
    if player.Character then
        wait(0.5)
        UpdateHealth()
        if player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.HealthChanged:Connect(UpdateHealth)
        end
    end
    
    -- Loop para atualizar distância
    local distLoop
    if Config.ShowDistance then
        distLoop = game:GetService("RunService").Heartbeat:Connect(UpdateDistance)
    end
    
    -- Salvar para limpeza depois
    return {
        Highlight = highlight,
        Billboard = billboard,
        Labels = labels,
        CharConnection = charConn,
        DistLoop = distLoop
    }
end

-- ===== FUNÇÕES PARA ALTERAR CONFIGURAÇÕES EM TEMPO REAL =====
-- Você pode chamar essas funções no console ou em outro script

-- Função para alterar a cor do highlight
function SetHighlightColor(color)
    Config.FillColor = color
    for player, data in pairs(espData) do
        if data.Highlight then
            data.Highlight.FillColor = color
        end
    end
end

-- Função para alterar a transparência
function SetTransparency(transp)
    Config.FillTransparency = transp
    for player, data in pairs(espData) do
        if data.Highlight then
            data.Highlight.FillTransparency = transp
        end
    end
end

-- Função para ligar/desligar nome
function ToggleName(show)
    Config.ShowName = show
    for player, data in pairs(espData) do
        if data.Labels and data.Labels.Name then
            data.Labels.Name.Visible = show
        end
    end
end

-- Função para ligar/desligar vida
function ToggleHealth(show)
    Config.ShowHealth = show
    for player, data in pairs(espData) do
        if data.Labels and data.Labels.Health then
            data.Labels.Health.Visible = show
        end
    end
end

-- Função para ligar/desligar distância
function ToggleDistance(show)
    Config.ShowDistance = show
    for player, data in pairs(espData) do
        if data.Labels and data.Labels.Distance then
            data.Labels.Distance.Visible = show
        end
    end
end

-- Função para usar a cor do time
function ToggleTeamColor(use)
    Config.UseTeamColor = use
    -- Recria todos os ESPs para aplicar a mudança
    for player, _ in pairs(espData) do
        RemoveESP(player)
    end
    wait(0.5)
    for _, player in pairs(Players:GetPlayers()) do
        AddESP(player)
    end
end

-- Função para mudar a cor do nome
function SetNameColor(color)
    Config.NameColor = color
    for player, data in pairs(espData) do
        if data.Labels and data.Labels.Name then
            data.Labels.Name.TextColor3 = color
        end
    end
end

-- ===== EXEMPLOS DE USO =====
--[[
-- Mudar a cor do highlight para vermelho
SetHighlightColor(Color3.fromRGB(255, 0, 0))

-- Esconder o nome dos jogadores
ToggleName(false)

-- Mostrar apenas a vida
ToggleName(false)
ToggleHealth(true)
ToggleDistance(false)

-- Usar cores dos times
ToggleTeamColor(true)

-- Mudar a cor do nome para amarelo
SetNameColor(Color3.fromRGB(255, 255, 0))
]]

-- ===== O RESTANTE DO SCRIPT PERMANECE IGUAL =====
-- (Aqui vai o resto do código que você já tinha:
-- CoreGui, Players, Storage, eventos de adição/remoção,
-- loop de verificação, etc.)
