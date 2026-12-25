
--[[
    LuaX Hub v4.0.0
    Desenvolvido por LuaX

    Arquitetura:
    - Core independente
    - Gerenciamento centralizado de eventos
    - Configurações centralizadas
    - Controle de ciclo de vida
    - Base para sistema modular

    Compatibilidade: Roblox LocalScript
]]

--==================================================
-- 1. IDENTIFICAÇÃO
--==================================================

local LXH = {}

LXH.Name = "LuaX Hub"
LXH.Version = "4.0.0"
LXH.Author = "LuaX"

LXH.State = {
    Initialized = false,
    Destroyed = false,
    Minimized = false
}

--==================================================
-- 2. SERVIÇOS
--==================================================

local Services = {}

local serviceNames = {
    "Players",
    "TweenService",
    "UserInputService",
    "RunService",
    "GuiService"
}

for _, serviceName in ipairs(serviceNames) do
    local success, service = pcall(function()
        return game:GetService(serviceName)
    end)

    if success then
        Services[serviceName] = service
    else
        warn("[LXH] Falha ao carregar serviço:", serviceName)
    end
end

LXH.Services = Services

LXH.Player = Services.Players
    and Services.Players.LocalPlayer

if not LXH.Player then
    warn("[LXH] LocalPlayer não encontrado.")
    return
end

LXH.PlayerGui = LXH.Player:WaitForChild("PlayerGui")

--==================================================
-- 3. CONFIGURAÇÕES
--==================================================

LXH.Defaults = {
    Compact = false,
    HighlightBorder = true,
    Notifications = true,
    Accent = "Purple"
}

LXH.Config = {}

for key, value in pairs(LXH.Defaults) do
    LXH.Config[key] = value
end

LXH.Colors = {
    Background = Color3.fromRGB(13, 13, 19),
    Panel = Color3.fromRGB(22, 22, 32),
    Element = Color3.fromRGB(31, 31, 45),
    Hover = Color3.fromRGB(48, 39, 69),

    Text = Color3.fromRGB(240, 240, 250),
    Muted = Color3.fromRGB(155, 155, 175),

    Red = Color3.fromRGB(240, 85, 100),
    Border = Color3.fromRGB(65, 55, 85)
}

LXH.Accents = {
    Purple = Color3.fromRGB(145, 70, 255),
    Blue = Color3.fromRGB(70, 140, 255),
    Green = Color3.fromRGB(65, 205, 135),
    Pink = Color3.fromRGB(255, 80, 175)
}

--==================================================
-- 4. GERENCIADOR DE EVENTOS
--==================================================

local EventManager = {}

EventManager.Connections = {}

function EventManager:Connect(signal, callback)
    if LXH.State.Destroyed then
        return nil
    end

    if not signal or type(callback) ~= "function" then
        warn("[LXH] Conexão inválida.")
        return nil
    end

    local success, connection = pcall(function()
        return signal:Connect(callback)
    end)

    if not success then
        warn("[LXH] Erro ao conectar evento:", connection)
        return nil
    end

    table.insert(self.Connections, connection)

    return connection
end

function EventManager:Disconnect(connection)
    if not connection then
        return
    end

    pcall(function()
        connection:Disconnect()
    end)

    for index = #self.Connections, 1, -1 do
        if self.Connections[index] == connection then
            table.remove(self.Connections, index)
        end
    end
end

function EventManager:DisconnectAll()
    for index = #self.Connections, 1, -1 do
        local connection = self.Connections[index]

        pcall(function()
            connection:Disconnect()
        end)

        self.Connections[index] = nil
    end
end

LXH.Events = EventManager

--==================================================
-- 5. FUNÇÕES AUXILIARES
--==================================================

function LXH:GetAccent()
    return self.Accents[self.Config.Accent]
        or self.Accents.Purple
end

function LXH:SafeCall(callback, ...)
    if type(callback) ~= "function" then
        return false
    end

    local success, result = pcall(callback, ...)

    if not success then
        warn("[LXH] Erro de execução:", result)
        return false
    end

    return true, result
end

function LXH:Create(className, properties, parent)
    if self.State.Destroyed then
        return nil
    end

    local success, object = pcall(function()
        local instance = Instance.new(className)

        for property, value in pairs(properties or {}) do
            instance[property] = value
        end

        instance.Parent = parent

        return instance
    end)

    if not success then
        warn("[LXH] Erro ao criar objeto:", object)
        return nil
    end

    return object
end

function LXH:Round(object, radius)
    return self:Create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8)
    }, object)
end

function LXH:Outline(object, color, transparency)
    return self:Create("UIStroke", {
        Color = color or self.Colors.Border,
        Thickness = 1,
        Transparency = transparency or 0.3
    }, object)
end

function LXH:Tween(object, properties, duration)
    if self.State.Destroyed or not object or not object.Parent then
        return nil
    end

    local success, animation = pcall(function()
        return Services.TweenService:Create(
            object,
            TweenInfo.new(
                duration or 0.16,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            ),
            properties
        )
    end)

    if not success then
        warn("[LXH] Erro ao criar animação:", animation)
        return nil
    end

    animation:Play()

    return animation
end

--==================================================
-- 6. GERENCIAMENTO DE ESTADO
--==================================================

function LXH:SetConfig(key, value)
    if self.State.Destroyed then
        return false
    end

    if self.Defaults[key] == nil then
        warn("[LXH] Configuração desconhecida:", key)
        return false
    end

    if type(value) ~= type(self.Defaults[key]) then
        warn("[LXH] Tipo de configuração inválido:", key)
        return false
    end

    if key == "Accent" and not self.Accents[value] then
        warn("[LXH] Cor de destaque desconhecida:", value)
        return false
    end

    self.Config[key] = value

    return true
end

function LXH:ResetConfig()
    for key, value in pairs(self.Defaults) do
        self.Config[key] = value
    end
end

--==================================================
-- 7. ENCERRAMENTO DO CORE
--==================================================

function LXH:Shutdown()
    if self.State.Destroyed then
        return
    end

    self.State.Destroyed = true
    self.State.Initialized = false

    self.Events:DisconnectAll()

    if self.Gui and self.Gui.Parent then
        self.Gui:Destroy()
    end

    self.Gui = nil

    print("[LXH] LuaX Hub encerrado.")
end

--==================================================
-- 8. INICIALIZAÇÃO
--==================================================

LXH.State.Initialized = true

print("--------------------------------")
print("LuaX Hub v" .. LXH.Version)
print("Core carregado com sucesso.")
print("Desenvolvido por " .. LXH.Author)
print("--------------------------------")

return LXH