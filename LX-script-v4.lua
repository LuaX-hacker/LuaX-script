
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
-- 8. SISTEMA DE INTERFACE
--==================================================

local Interface = {}

Interface.Tabs = {}
Interface.CurrentTab = nil

function Interface:Build()
    if LXH.State.Destroyed then
        return false
    end

    local playerGui = LXH.PlayerGui

    -- ScreenGui

    local screenGui = LXH:Create("ScreenGui", {
        Name = "LuaXHub",
        ResetOnSpawn = false,
        IgnoreGuiInset = false,
        DisplayOrder = 100,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, playerGui)

    if not screenGui then
        return false
    end

    LXH.Gui = screenGui

    -- Janela principal

    local main = LXH:Create("Frame", {
        Name = "Main",
        Size = UDim2.fromOffset(540, 380),
        Position = UDim2.new(0.5, -270, 0.5, -190),
        BackgroundColor3 = LXH.Colors.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true
    }, screenGui)

    LXH:Round(main, 10)
    LXH:Outline(main)

    Interface.Main = main

    -- Barra superior

    local topbar = LXH:Create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = LXH.Colors.Panel,
        BorderSizePixel = 0
    }, main)

    Interface.Topbar = topbar

    local title = LXH:Create("TextLabel", {
        Name = "Title",
        Size = UDim2.new(1, -110, 1, 0),
        Position = UDim2.fromOffset(16, 0),
        BackgroundTransparency = 1,
        Text = "LuaX Hub",
        TextColor3 = LXH.Colors.Text,
        TextSize = 17,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, topbar)

    Interface.Title = title

    -- Botão minimizar

    local minimize = LXH:Create("TextButton", {
        Name = "Minimize",
        Size = UDim2.fromOffset(34, 30),
        Position = UDim2.new(1, -78, 0.5, -15),
        BackgroundColor3 = LXH.Colors.Element,
        Text = "—",
        TextColor3 = LXH.Colors.Text,
        TextSize = 17,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, topbar)

    LXH:Round(minimize, 6)

    -- Botão fechar

    local close = LXH:Create("TextButton", {
        Name = "Close",
        Size = UDim2.fromOffset(34, 30),
        Position = UDim2.new(1, -38, 0.5, -15),
        BackgroundColor3 = LXH.Colors.Element,
        Text = "×",
        TextColor3 = LXH.Colors.Red,
        TextSize = 20,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, topbar)

    LXH:Round(close, 6)

    -- Barra lateral

    local sidebar = LXH:Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 145, 1, -48),
        Position = UDim2.fromOffset(0, 48),
        BackgroundColor3 = LXH.Colors.Panel,
        BorderSizePixel = 0
    }, main)

    Interface.Sidebar = sidebar

    -- Área de conteúdo

    local content = LXH:Create("Frame", {
        Name = "Content",
        Size = UDim2.new(1, -157, 1, -64),
        Position = UDim2.fromOffset(153, 56),
        BackgroundTransparency = 1,
        BorderSizePixel = 0
    }, main)

    Interface.Content = content

    -- Layout da barra lateral

    local sidebarLayout = LXH:Create("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, sidebar)

    local sidebarPadding = LXH:Create("UIPadding", {
        PaddingTop = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10)
    }, sidebar)

    -- Minimizar

    LXH.Events:Connect(minimize.MouseButton1Click, function()
        LXH.State.Minimized = not LXH.State.Minimized

        sidebar.Visible = not LXH.State.Minimized
        content.Visible = not LXH.State.Minimized

        local targetSize

        if LXH.State.Minimized then
            targetSize = UDim2.fromOffset(540, 48)
        else
            targetSize = UDim2.fromOffset(540, 380)
        end

        LXH:Tween(main, {
            Size = targetSize
        }, 0.2)
    end)

    -- Fechar

    LXH.Events:Connect(close.MouseButton1Click, function()
        LXH:Shutdown()
    end)

    return true
end

--==================================================
-- 9. SISTEMA DE ABAS
--==================================================

function Interface:AddTab(name)
    if LXH.State.Destroyed or not Interface.Main then
        return nil
    end

    if Interface.Tabs[name] then
        return Interface.Tabs[name]
    end

    local order = 0

    for _ in pairs(Interface.Tabs) do
        order = order + 1
    end

    local button = LXH:Create("TextButton", {
        Name = name .. "Tab",
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = LXH.Colors.Panel,
        Text = name,
        TextColor3 = LXH.Colors.Muted,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
        LayoutOrder = order + 1
    }, Interface.Sidebar)

    LXH:Round(button, 6)

    local page = LXH:Create("ScrollingFrame", {
        Name = name .. "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = LXH:GetAccent(),
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    }, Interface.Content)

    LXH:Create("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    LXH:Create("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 4)
    }, page)

    local tab = {
        Name = name,
        Button = button,
        Page = page
    }

    Interface.Tabs[name] = tab

    LXH.Events:Connect(button.MouseButton1Click, function()
        Interface:SelectTab(name)
    end)

    if not Interface.CurrentTab then
        Interface:SelectTab(name)
    end

    return tab
end

function Interface:SelectTab(name)
    local selected = self.Tabs[name]

    if not selected then
        return false
    end

    for tabName, tab in pairs(self.Tabs) do
        local active = tabName == name

        tab.Page.Visible = active

        LXH:Tween(tab.Button, {
            BackgroundColor3 = active
                and LXH:GetAccent()
                or LXH.Colors.Panel,

            TextColor3 = active
                and LXH.Colors.Text
                or LXH.Colors.Muted
        }, 0.15)
    end

    self.CurrentTab = name

    return true
end

--==================================================
-- 10. INICIALIZAÇÃO DA INTERFACE
--==================================================

LXH.Interface = Interface

if Interface:Build() then
    Interface:AddTab("Home")
    Interface:AddTab("Player")
    Interface:AddTab("Visual")
    Interface:AddTab("Utility")
    Interface:AddTab("Settings")

    print("[LXH] Interface carregada.")
else
    warn("[LXH] Falha ao carregar interface.")
end


--==================================================
-- 11. SISTEMA DE COMPONENTES
--==================================================

local Components = {}

function Components:CreateLabel(parent, text, height, color, fontSize)
    local label = LXH:Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, height or 30),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or LXH.Colors.Text,
        TextSize = fontSize or 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true
    }, parent)

    return label
end

function Components:CreateSection(parent, title)
    local section = LXH:Create("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 1
    }, parent)

    Components:CreateLabel(
        section,
        title,
        30,
        LXH:GetAccent(),
        15
    )

    return section
end

function Components:CreateCard(parent, height)
    local card = LXH:Create("Frame", {
        Size = UDim2.new(1, 0, 0, height or 80),
        BackgroundColor3 = LXH.Colors.Panel,
        BorderSizePixel = 0
    }, parent)

    LXH:Round(card, 8)
    LXH:Outline(card, LXH.Colors.Border, 0.5)

    return card
end

function Components:CreateButton(parent, text, callback)
    local button = LXH:Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = LXH:GetAccent(),
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = LXH.Colors.Text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, parent)

    LXH:Round(button, 7)

    LXH.Events:Connect(button.MouseButton1Click, function()
        LXH:SafeCall(callback)
    end)

    LXH.Events:Connect(button.MouseEnter, function()
        LXH:Tween(button, {
            BackgroundColor3 = LXH.Colors.Hover
        }, 0.12)
    end)

    LXH.Events:Connect(button.MouseLeave, function()
        LXH:Tween(button, {
            BackgroundColor3 = LXH:GetAccent()
        }, 0.12)
    end)

    return button
end

LXH.Components = Components

--==================================================
-- 12. PÁGINA HOME
--==================================================

local Home = {}

function Home:Build()
    local tab = LXH.Interface.Tabs.Home

    if not tab then
        warn("[LXH] Aba Home não encontrada.")
        return false
    end

    local page = tab.Page

    -- Cabeçalho

    Components:CreateSection(page, "INÍCIO")

    Components:CreateLabel(
        page,
        "Bem-vindo ao LuaX Hub.",
        32,
        LXH.Colors.Text,
        20
    )

    Components:CreateLabel(
        page,
        "Uma interface modular desenvolvida por LuaX.",
        35,
        LXH.Colors.Muted,
        12
    )

    -- Cartão de versão

    Components:CreateSection(page, "INFORMAÇÕES")

    local versionCard = Components:CreateCard(page, 75)

    Components:CreateLabel(
        versionCard,
        "VERSÃO",
        22,
        LXH.Colors.Muted,
        11
    ).Position = UDim2.fromOffset(12, 9)

    Components:CreateLabel(
        versionCard,
        "LuaX Hub v" .. LXH.Version,
        28,
        LXH.Colors.Text,
        16
    ).Position = UDim2.fromOffset(12, 34)

    -- Cartão do desenvolvedor

    local authorCard = Components:CreateCard(page, 65)

    Components:CreateLabel(
        authorCard,
        "DESENVOLVEDOR",
        22,
        LXH.Colors.Muted,
        11
    ).Position = UDim2.fromOffset(12, 6)

    Components:CreateLabel(
        authorCard,
        LXH.Author,
        25,
        LXH.Colors.Text,
        15
    ).Position = UDim2.fromOffset(12, 31)

    -- Estado do sistema

    Components:CreateSection(page, "SISTEMA")

    local statusCard = Components:CreateCard(page, 55)

    Components:CreateLabel(
        statusCard,
        "●  Core inicializado",
        30,
        LXH.Accents.Green,
        13
    ).Position = UDim2.fromOffset(12, 12)

    -- Botão de teste

    Components:CreateSection(page, "TESTE")

    Components:CreateButton(
        page,
        "Testar interface",
        function()
            print("[LXH] Interface funcionando corretamente.")
        end
    )

    return true
end

LXH.Home = Home

--==================================================
-- 13. CONSTRUÇÃO DA HOME
--==================================================

Home:Build()


--==================================================
-- 14. INICIALIZAÇÃO
--==================================================

LXH.State.Initialized = true

print("--------------------------------")
print("LuaX Hub v" .. LXH.Version)
print("Core carregado com sucesso.")
print("Desenvolvido por " .. LXH.Author)
print("--------------------------------")

return LXH