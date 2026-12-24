--[[
    LuaX Hub v3.0.1
    Desenvolvido por LuaX
    Interface modular em Luau
    Compatibilidade: Roblox LocalScript / contexto cliente autorizado
]]

--==================================================
-- 1. SERVIÇOS
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

if not player then
    warn("[LuaX Hub] LocalPlayer não encontrado.")
    return
end

local playerGui = player:WaitForChild("PlayerGui")
local VERSION = "3.0.1"

--==================================================
-- 2. CORES E CONFIGURAÇÕES
--==================================================

local COLORS = {
    Background = Color3.fromRGB(13, 13, 19),
    Panel = Color3.fromRGB(22, 22, 32),
    Element = Color3.fromRGB(31, 31, 45),
    Hover = Color3.fromRGB(48, 39, 69),
    Text = Color3.fromRGB(240, 240, 250),
    Muted = Color3.fromRGB(155, 155, 175),
    Red = Color3.fromRGB(240, 85, 100),
    Border = Color3.fromRGB(65, 55, 85)
}

local ACCENTS = {
    Purple = Color3.fromRGB(145, 70, 255),
    Blue = Color3.fromRGB(70, 140, 255),
    Green = Color3.fromRGB(65, 205, 135),
    Pink = Color3.fromRGB(255, 80, 175)
}

local DEFAULTS = {
    Compact = false,
    HighlightBorder = true,
    Notifications = true,
    Accent = "Purple"
}

local CONFIG = {
    Compact = DEFAULTS.Compact,
    HighlightBorder = DEFAULTS.HighlightBorder,
    Notifications = DEFAULTS.Notifications,
    Accent = DEFAULTS.Accent
}

--==================================================
-- 3. LIMPEZA E GERENCIAMENTO DE EVENTOS
--==================================================

local oldGui = playerGui:FindFirstChild("LuaXHub")

if oldGui then
    oldGui:Destroy()
end

local connections = {}
local destroyed = false
local minimized = false
local notifications = {}
local toggles = {}
local accentTargets = {}
local pages = {}
local tabButtons = {}
local selectedTab

local function connect(signal, callback)
    if destroyed then
        return nil
    end

    local connection = signal:Connect(callback)
    table.insert(connections, connection)

    return connection
end

local function disconnectConnection(connection)
    if not connection then
        return
    end

    pcall(function()
        connection:Disconnect()
    end)

    for index = #connections, 1, -1 do
        if connections[index] == connection then
            table.remove(connections, index)
        end
    end
end

local function disconnectAll()
    for _, connection in ipairs(connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end

    table.clear(connections)
end

local function registerAccent(object, property)
    if not object or not property then
        return
    end

    table.insert(accentTargets, {
        Object = object,
        Property = property
    })
end

--==================================================
-- 4. FUNÇÕES AUXILIARES
--==================================================

local function getAccent()
    return ACCENTS[CONFIG.Accent] or ACCENTS.Purple
end

local function safeCall(callback, ...)
    if type(callback) ~= "function" then
        return
    end

    local success, err = pcall(callback, ...)

    if not success then
        warn("[LuaX Hub] Erro no callback:", err)
    end
end

local function create(className, properties, parent)
    local object = Instance.new(className)

    for property, value in pairs(properties or {}) do
        object[property] = value
    end

    object.Parent = parent

    return object
end

local function round(object, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius or 8)
    }, object)
end

local function outline(object, color, transparency)
    return create("UIStroke", {
        Color = color or COLORS.Border,
        Thickness = 1,
        Transparency = transparency or 0.3
    }, object)
end

local function tween(object, properties, duration)
    if destroyed or not object or not object.Parent then
        return nil
    end

    local success, animation = pcall(function()
        return TweenService:Create(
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
        return nil
    end

    animation:Play()

    return animation
end


--==================================================
-- 5. INTERFACE PRINCIPAL
--==================================================

local gui = create("ScreenGui", {
    Name = "LuaXHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = false,
    DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local main = create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    Size = UDim2.fromOffset(540, 380),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, gui)

round(main, 12)

local mainStroke = outline(main, getAccent(), 0.15)
registerAccent(mainStroke, "Color")

local topbar = create("Frame", {
    Name = "Topbar",
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0
}, main)

local title = create("TextLabel", {
    Name = "Title",
    Position = UDim2.new(0, 14, 0, 0),
    Size = UDim2.new(1, -110, 1, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "LuaX Hub | v" .. VERSION,
    TextColor3 = COLORS.Text,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left
}, topbar)

local minimizeButton = create("TextButton", {
    Name = "Minimize",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -46, 0.5, 0),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = COLORS.Element,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "-",
    TextColor3 = COLORS.Text,
    TextSize = 18,
    AutoButtonColor = false
}, topbar)

round(minimizeButton, 7)

local closeButton = create("TextButton", {
    Name = "Close",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -9, 0.5, 0),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = COLORS.Red,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamBold,
    Text = "X",
    TextColor3 = COLORS.Text,
    TextSize = 12,
    AutoButtonColor = false
}, topbar)

round(closeButton, 7)

local sidebar = create("Frame", {
    Name = "Sidebar",
    Position = UDim2.new(0, 0, 0, 46),
    Size = UDim2.new(0, 126, 1, -46),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0
}, main)

create("UIPadding", {
    PaddingTop = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 9),
    PaddingRight = UDim.new(0, 9)
}, sidebar)

local tabList = create("Frame", {
    Name = "TabList",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1
}, sidebar)

create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, tabList)

local content = create("Frame", {
    Name = "Content",
    Position = UDim2.new(0, 126, 0, 46),
    Size = UDim2.new(1, -126, 1, -46),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, main)

--==================================================
-- 6. TAMANHO RESPONSIVO
--==================================================

local normalSize = UDim2.fromOffset(540, 380)
local compactSize = UDim2.fromOffset(420, 300)
local savedSize = normalSize

local function resizeForScreen()
    if destroyed or minimized then
        return
    end

    local camera = workspace.CurrentCamera

    if not camera then
        return
    end

    local viewport = camera.ViewportSize
    local target = CONFIG.Compact and compactSize or normalSize

    -- Mantém a janela dentro do espaço disponível.
    local width = math.max(
        250,
        math.min(target.X.Offset, viewport.X - 24)
    )

    local height = math.max(
        220,
        math.min(target.Y.Offset, viewport.Y - 48)
    )

    main.Size = UDim2.fromOffset(width, height)
end

local function bindCamera()
    local camera = workspace.CurrentCamera

    if camera then
        connect(
            camera:GetPropertyChangedSignal("ViewportSize"),
            resizeForScreen
        )
    end
end

bindCamera()
resizeForScreen()

--==================================================
-- 7. ARRASTAR POR TOQUE OU MOUSE
--==================================================

local dragging = false
local dragStart
local startPosition
local dragInput

connect(topbar.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        dragInput = input
    end
end)

connect(topbar.InputChanged, function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

        dragInput = input
    end
end)

connect(UserInputService.InputChanged, function(input)
    if not dragging or not dragStart or not startPosition then
        return
    end

    local isMouse =
        input.UserInputType == Enum.UserInputType.MouseMovement

    local isTouch =
        input.UserInputType == Enum.UserInputType.Touch

    if not isMouse and not isTouch then
        return
    end

    if isTouch and input ~= dragInput then
        return
    end

    local delta = input.Position - dragStart

    main.Position = UDim2.new(
        startPosition.X.Scale,
        startPosition.X.Offset + delta.X,
        startPosition.Y.Scale,
        startPosition.Y.Offset + delta.Y
    )
end)

connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = false
        dragInput = nil
    end
end)


-- ==========================================
-- 8. BOTÕES E AÇÕES
-- ==========================================

local function makeButton(parent, text, height)
    local button = create("TextButton", {
        Size = UDim2.new(1, 0, 0, height or 36),
        BackgroundColor3 = COLORS.Element,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.Gotham,
        Text = text or "Botão",
        TextColor3 = COLORS.Text,
        TextSize = 13,
        TextWrapped = true,
    }, parent)

    round(button, 7)

    connect(button.MouseEnter, function()
        if button.Parent then
            tween(button, {
                BackgroundColor3 = COLORS.Hover
            })
        end
    end)

    connect(button.MouseLeave, function()
        if button.Parent then
            tween(button, {
                BackgroundColor3 = COLORS.Element
            })
        end
    end)

    return button
end

local function addAction(parent, text, callback)
    local button = makeButton(parent, text)

    connect(button.Activated, function()
        safeCall(callback)
    end)

    return button
end


-- ==========================================
-- 9. SISTEMA DE NOTIFICAÇÕES
-- ==========================================

local notificationHolder = create("Frame", {
    Name = "NotificationHolder",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -12, 0, 12),
    Size = UDim2.new(0, 270, 1, -24),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, gui)

create("UIListLayout", {
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 8),
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Top,
}, notificationHolder)

local function removeAccentTargetsFor(root)
    for index = #accentTargets, 1, -1 do
        local target = accentTargets[index].Object
        local remove = target == nil or target.Parent == nil

        if not remove and root then
            local success, result = pcall(function()
                return target == root or target:IsDescendantOf(root)
            end)

            remove = success and result
        end

        if remove then
            table.remove(accentTargets, index)
        end
    end
end

local function removeNotification(notification)
    for index = #notifications, 1, -1 do
        if notifications[index] == notification then
            table.remove(notifications, index)
        end
    end

    removeAccentTargetsFor(notification)

    if notification and notification.Parent then
        notification:Destroy()
    end
end

local function notify(titleText, messageText)
    if destroyed or not CONFIG.Notifications then
        return
    end

    local notification = create("Frame", {
        Name = "Notification",
        Size = UDim2.new(1, 0, 0, 76),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, notificationHolder)

    table.insert(notifications, notification)

    round(notification, 9)

    local stroke = outline(notification, getAccent(), 0.15)
    registerAccent(stroke, "Color")

    local titleLabel = create("TextLabel", {
        Name = "Title",
        Position = UDim2.new(0, 12, 0, 7),
        Size = UDim2.new(1, -24, 0, 20),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = tostring(titleText or "LuaX Hub"),
        TextColor3 = getAccent(),
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, notification)

    registerAccent(titleLabel, "TextColor3")

    local messageLabel = create("TextLabel", {
        Name = "Message",
        Position = UDim2.new(0, 12, 0, 29),
        Size = UDim2.new(1, -24, 1, -35),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = tostring(messageText or ""),
        TextColor3 = COLORS.Muted,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, notification)

    task.delay(3.5, function()
        if destroyed then
            removeNotification(notification)
            return
        end

        if not notification or not notification.Parent then
            removeNotification(notification)
            return
        end

        tween(notification, {
            BackgroundTransparency = 1,
        }, 0.2)

        task.wait(0.22)
        removeNotification(notification)
    end)

    return notification
end


-- ==========================================
-- 10. SISTEMA DE PÁGINAS E ABAS
-- ==========================================

local function createPage(name)
    local page = create("ScrollingFrame", {
        Name = name .. "Page",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = getAccent(),
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)

    registerAccent(page, "ScrollBarImageColor3")

    create("UIPadding", {
        PaddingTop = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
    }, page)

    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 10),
    }, page)

    pages[name] = page

    return page
end

local function addSection(parent, titleText)
    local section = create("Frame", {
        Name = "Section",
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)

    local label = create("TextLabel", {
        Name = "SectionTitle",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = tostring(titleText or "Seção"),
        TextColor3 = getAccent(),
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, section)

    registerAccent(label, "TextColor3")

    return section
end

local function addInfo(parent, text)
    local label = create("TextLabel", {
        Name = "Info",
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = tostring(text or ""),
        TextColor3 = COLORS.Muted,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutomaticSize = Enum.AutomaticSize.Y,
    }, parent)

    return label
end

local function selectTab(name)
    if destroyed or not pages[name] then
        return
    end

    selectedTab = name

    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end

    for tabName, button in pairs(tabButtons) do
        local selected = tabName == name

        button.BackgroundColor3 = selected
            and getAccent()
            or COLORS.Element

        button.TextColor3 = COLORS.Text
    end
end

local function addTab(name, iconText)
    if pages[name] then
        warn("LuaX Hub: a aba '" .. name .. "' já existe.")
        return pages[name]
    end

    local button = create("TextButton", {
        Name = name .. "Tab",
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = COLORS.Element,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.Gotham,
        Text = (iconText and (iconText .. "  ") or "") .. name,
        TextColor3 = COLORS.Text,
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, tabList)

    round(button, 7)

    local page = createPage(name)

    tabButtons[name] = button

    connect(button.Activated, function()
        selectTab(name)
    end)

    connect(button.MouseEnter, function()
        if selectedTab ~= name and button.Parent then
            tween(button, {
                BackgroundColor3 = COLORS.Hover
            })
        end
    end)

    connect(button.MouseLeave, function()
        if selectedTab ~= name and button.Parent then
            tween(button, {
                BackgroundColor3 = COLORS.Element
            })
        end
    end)

    if not selectedTab then
        selectTab(name)
    end

    return page
end


-- ==========================================
-- 11. TOGGLES (INTERRUPTORES)
-- ==========================================

local function addToggle(parent, labelText, defaultValue, callback)
    local state = defaultValue == true

    local row = create("Frame", {
        Name = "Toggle",
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = COLORS.Element,
        BorderSizePixel = 0,
    }, parent)

    round(row, 7)

    local label = create("TextLabel", {
        Name = "Label",
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(1, -68, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = tostring(labelText or "Opção"),
        TextColor3 = COLORS.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, row)

    local switch = create("TextButton", {
        Name = "Switch",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -9, 0.5, 0),
        Size = UDim2.fromOffset(42, 23),
        BackgroundColor3 = state and getAccent() or COLORS.Hover,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, row)

    round(switch, 12)

    local knob = create("Frame", {
        Name = "Knob",
        Position = state
            and UDim2.new(1, -20, 0.5, -8)
            or UDim2.new(0, 4, 0.5, -8),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = COLORS.Text,
        BorderSizePixel = 0,
    }, switch)
 
    round(knob, 8)
 
    local function updateVisual()
        tween(switch, {
            BackgroundColor3 = state and getAccent() or COLORS.Hover
        })
 
        tween(knob, {
            Position = state
                and UDim2.new(1, -20, 0.5, -8)
                or UDim2.new(0, 4, 0.5, -8)
        })
    end
 
    local function setState(value, skipCallback)
        state = value == true
        updateVisual()
 
        if not skipCallback then
            safeCall(callback, state)
        end
    end
 
    connect(switch.Activated, function()
        setState(not state, false)
    end)
 
    connect(row.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            setState(not state, false)
        end
    end)
 
    table.insert(toggles, {
        Label = labelText,
        Set = setState,
        Get = function()
            return state
        end,
        Object = row,
    })
 
    if callback then
        safeCall(callback, state)
    end
 
    return {
        Frame = row,
        Set = setState,
        Get = function()
            return state
        end,
    }
end
 
 
-- ==========================================
-- 12. CAIXA DE TEXTO
-- ==========================================
 
local function addTextbox(parent, labelText, placeholder, callback)
    local container = create("Frame", {
        Name = "TextboxContainer",
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
 
    create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = tostring(labelText or "Texto"),
        TextColor3 = COLORS.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, container)
 
    local input = create("TextBox", {
        Name = "Input",
        Position = UDim2.new(0, 0, 0, 25),
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = COLORS.Element,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        Font = Enum.Font.Gotham,
        PlaceholderText = placeholder or "Digite aqui...",
        PlaceholderColor3 = COLORS.Muted,
        Text = "",
        TextColor3 = COLORS.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, container)
 
    round(input, 7)
 
    create("UIPadding", {
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    }, input)
 
    connect(input.FocusLost, function(enterPressed)
        safeCall(callback, input.Text, enterPressed)
    end)
 
    return {
        Frame = container,
        Input = input,
        Get = function()
            return input.Text
        end,
        Set = function(value)
            input.Text = tostring(value or "")
        end,
    }
end
 
 
-- ==========================================
-- 13. SLIDER (CONTROLE DESLIZANTE)
-- ==========================================
 
local function addSlider(parent, labelText, minimum, maximum, defaultValue, callback)
    minimum = tonumber(minimum) or 0
    maximum = tonumber(maximum) or 100
 
    if maximum < minimum then
        minimum, maximum = maximum, minimum
    end
 
    local range = maximum - minimum
    local value = math.clamp(tonumber(defaultValue) or minimum, minimum, maximum)
 
    local container = create("Frame", {
        Name = "SliderContainer",
        Size = UDim2.new(1, 0, 0, 64),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
 
    local label = create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, -55, 0, 22),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = tostring(labelText or "Valor"),
        TextColor3 = COLORS.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, container)
 
    local valueLabel = create("TextLabel", {
        Name = "Value",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 0),
        Size = UDim2.fromOffset(50, 22),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = tostring(value),
        TextColor3 = getAccent(),
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, container)
 
    registerAccent(valueLabel, "TextColor3")
 
    local track = create("TextButton", {
        Name = "Track",
        Position = UDim2.new(0, 0, 0, 31),
        Size = UDim2.new(1, 0, 0, 10),
        BackgroundColor3 = COLORS.Hover,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, container)
 
    round(track, 5)
 
    local fill = create("Frame", {
        Name = "Fill",
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = getAccent(),
        BorderSizePixel = 0,
    }, track)
 
    round(fill, 5)
    registerAccent(fill, "BackgroundColor3")
 
    local knob = create("Frame", {
        Name = "Knob",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = COLORS.Text,
        BorderSizePixel = 0,
    }, track)
 
    round(knob, 8)
 
    local function setValue(newValue, skipCallback)
        value = math.clamp(tonumber(newValue) or minimum, minimum, maximum)
 
        local alpha = 0
        if range > 0 then
            alpha = (value - minimum) / range
        end
 
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valueLabel.Text = tostring(value)
 
        if not skipCallback then
            safeCall(callback, value)
        end
    end
 
    local sliding = false
 
    local function updateFromInput(input)
        if not track.Parent or range <= 0 then
            return
        end
 
        local width = track.AbsoluteSize.X
        if width <= 0 then
            return
        end
 
        local alpha = math.clamp(
            (input.Position.X - track.AbsolutePosition.X) / width,
            0,
            1
        )
 
        setValue(minimum + range * alpha, false)
    end
 
    connect(track.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            updateFromInput(input)
        end
    end)
 
    connect(UserInputService.InputChanged, function(input)
        if not sliding then
            return
        end
 
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            updateFromInput(input)
        end
    end)
 
    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end)
 
    setValue(value, true)
 
    return {
        Frame = container,
        Get = function()
            return value
        end,
        Set = function(newValue)
            setValue(newValue, false)
        end,
    }
end
 
 
-- ==========================================
-- 14. DROPDOWN (MENU DE OPÇÕES)
-- ==========================================
 
local function addDropdown(parent, labelText, options, defaultValue, callback)
    options = options or {}
 
    local selected = defaultValue
 
    if selected == nil then
        selected = options[1]
    end
 
    local container = create("Frame", {
        Name = "DropdownContainer",
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = false,
    }, parent)
 
    create("TextLabel", {
        Name = "Label",
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = tostring(labelText or "Opções"),
        TextColor3 = COLORS.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, container)
 
    local selector = create("TextButton", {
        Name = "Selector",
        Position = UDim2.new(0, 0, 0, 25),
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = COLORS.Element,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.Gotham,
        Text = "",
        TextColor3 = COLORS.Text,
        TextSize = 12,
    }, container)
 
    round(selector, 7)
 
    local selectedLabel = create("TextLabel", {
        Name = "Selected",
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(1, -38, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = tostring(selected or "Selecione..."),
        TextColor3 = COLORS.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, selector)
 
    local arrow = create("TextLabel", {
        Name = "Arrow",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -10, 0, 0),
        Size = UDim2.fromOffset(18, 36),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = "v",
        TextColor3 = getAccent(),
        TextSize = 13,
    }, selector)
 
    registerAccent(arrow, "TextColor3")
 
    local optionList = create("Frame", {
        Name = "Options",
        Position = UDim2.new(0, 0, 0, 64),
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 20,
    }, container)
 
    round(optionList, 7)
    outline(optionList, COLORS.Border, 0.2)
 
    local optionLayout = create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
    }, optionList)
 
    local open = false
    local optionButtons = {}
    local optionConnections = {}
 
    local function clearOptions()
        for _, connection in ipairs(optionConnections) do
            disconnectConnection(connection)
        end
 
        table.clear(optionConnections)
 
        for _, button in ipairs(optionButtons) do
            if button and button.Parent then
                button:Destroy()
            end
        end
 
        table.clear(optionButtons)
    end
 
    local function closeDropdown()
        open = false
 
        tween(optionList, {
            Size = UDim2.new(1, 0, 0, 0)
        }, 0.12)
 
        task.delay(0.13, function()
            if not open and optionList.Parent then
                optionList.Visible = false
            end
        end)
    end
 
    local function setSelected(value, skipCallback)
        selected = value
        selectedLabel.Text = tostring(value or "Selecione...")
 
        closeDropdown()
 
        if not skipCallback then
            safeCall(callback, selected)
        end
    end
 
    local function rebuildOptions()
        clearOptions()
 
        for index, option in ipairs(options) do
            local optionButton = create("TextButton", {
                Name = "Option" .. index,
                Size = UDim2.new(1, 0, 0, 30),
                BackgroundColor3 = COLORS.Panel,
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Font = Enum.Font.Gotham,
                Text = tostring(option),
                TextColor3 = COLORS.Text,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 21,
                LayoutOrder = index,
            }, optionList)
 
            create("UIPadding", {
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 6),
            }, optionButton)
 
            table.insert(optionButtons, optionButton)
 
            connect(optionButton.MouseEnter, function()
                if optionButton.Parent then
                    tween(optionButton, {
                        BackgroundColor3 = COLORS.Hover
                    })
                end
            end)
 
            connect(optionButton.MouseLeave, function()
                if optionButton.Parent then
                    tween(optionButton, {
                        BackgroundColor3 = COLORS.Panel
                    })
                end
            end)
 
            local connection = optionButton.Activated:Connect(function()
                setSelected(option, false)
            end)
 
            table.insert(optionConnections, connection)
            table.insert(connections, connection)
        end
 
        local totalHeight = math.min(#options * 32, 160)
        optionList.Size = UDim2.new(1, 0, 0, 0)
        optionList.Visible = false
        optionList:SetAttribute("TargetHeight", totalHeight)
    end
 
    connect(selector.Activated, function()
        if open then
            closeDropdown()
            return
        end
 
        open = true
        optionList.Visible = true
 
        local targetHeight = optionList:GetAttribute("TargetHeight") or 0
 
        tween(optionList, {
            Size = UDim2.new(1, 0, 0, targetHeight)
        }, 0.15)
    end)
 
    rebuildOptions()
 
    return {
        Frame = container,
 
        Get = function()
            return selected
        end,
 
        Set = function(value)
            setSelected(value, false)
        end,
 
        SetOptions = function(newOptions)
            options = newOptions or {}
 
            local found = false
 
            for _, option in ipairs(options) do
                if option == selected then
                    found = true
                    break
                end
            end
 
            if not found then
                selected = options[1]
                selectedLabel.Text = tostring(selected or "Selecione...")
            end
 
            rebuildOptions()
        end,
    }
end
 
 
-- ==========================================
-- 15. ATUALIZAÇÃO DA COR DE DESTAQUE
-- ==========================================
 
local function refreshAccent()
    local accent = getAccent()
 
    for index = #accentTargets, 1, -1 do
        local target = accentTargets[index]
        local object = target.Object
 
        if not object or not object.Parent then
            table.remove(accentTargets, index)
        else
            local success = pcall(function()
                object[target.Property] = accent
            end)
 
            if not success then
                table.remove(accentTargets, index)
            end
        end
    end
 
    if mainStroke and mainStroke.Parent then
        mainStroke.Color = accent
    end
 
    for name, button in pairs(tabButtons) do
        if button and button.Parent then
            button.BackgroundColor3 = name == selectedTab
                and accent
                or COLORS.Element
        end
    end
 
    for _, notification in ipairs(notifications) do
        if notification and notification.Parent then
            local stroke = notification:FindFirstChildOfClass("UIStroke")
 
            if stroke then
                stroke.Color = accent
            end
 
            local titleLabel = notification:FindFirstChild("Title")
 
            if titleLabel and titleLabel:IsA("TextLabel") then
                titleLabel.TextColor3 = accent
            end
        end
    end
end
 
 
-- ==========================================
-- 16. HOME
-- ==========================================
 
local homePage = addTab("Home", "⌂")
 
addSection(homePage, "Bem-vindo ao LuaX Hub")
 
addInfo(homePage,
    "LuaX Hub v" .. VERSION ..
    " | Interface modular e configurável."
)
 
addAction(homePage, "Mostrar notificação de teste", function()
    notify("LuaX Hub", "Sistema de notificações funcionando.")
end)
 
addAction(homePage, "Atualizar interface", function()
    resizeForScreen()
    refreshAccent()
    notify("LuaX Hub", "Interface atualizada.")
end)
 
 
-- ==========================================
-- 17. PLAYER + COORDENADAS XYZ
-- ==========================================
 
local playerPage = addTab("Player", "P")
 
addSection(playerPage, "Informações do personagem")
 
local playerNameLabel = addInfo(
    playerPage,
    "Jogador: " .. player.Name
)
 
local healthLabel = addInfo(
    playerPage,
    "Vida: aguardando personagem..."
)
 
local positionLabel = addInfo(
    playerPage,
    "Posição XYZ: aguardando personagem..."
)
 
local stateLabel = addInfo(
    playerPage,
    "Estado: aguardando personagem..."
)
 
local function getCharacterInfo()
    local character = player.Character
 
    if not character then
        return nil, nil, nil
    end
 
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
 
    return character, humanoid, root
end
 
local function updatePlayerInfo()
    if destroyed then
        return
    end
 
    local character, humanoid, root = getCharacterInfo()
 
    if not character then
        healthLabel.Text = "Vida: personagem não carregado"
        positionLabel.Text = "Posição XYZ: indisponível"
        stateLabel.Text = "Estado: sem personagem"
        return
    end
 
    if humanoid then
        healthLabel.Text = string.format(
            "Vida: %.0f / %.0f",
            humanoid.Health,
            humanoid.MaxHealth
        )
 
        stateLabel.Text = "Estado: " ..
            humanoid:GetState().Name
    else
        healthLabel.Text = "Vida: Humanoid não encontrado"
        stateLabel.Text = "Estado: desconhecido"
    end
 
    if root then
        local position = root.Position
 
        positionLabel.Text = string.format(
            "Posição XYZ: X %.1f | Y %.1f | Z %.1f",
            position.X,
            position.Y,
            position.Z
        )
    else
        positionLabel.Text = "Posição XYZ: aguardando HumanoidRootPart"
    end
end
 
-- Atualiza os dados do personagem periodicamente.
task.spawn(function()
    while not destroyed do
        updatePlayerInfo()
        task.wait(0.15)
    end
end)
 
addAction(playerPage, "Atualizar informações agora", function()
    updatePlayerInfo()
end)
 
addInfo(playerPage,
    "X = esquerda/direita; Y = altura; Z = profundidade. " ..
    "As coordenadas usam a origem do mundo Roblox."
)
 
 
-- ==========================================
-- 18. VISUAL
-- ==========================================
 
local visualPage = addTab("Visual", "V")
 
addSection(visualPage, "Configurações visuais")
 
local compactToggle = addToggle(
    visualPage,
    "Interface compacta",
    CONFIG.Compact,
    function(enabled)
        CONFIG.Compact = enabled
 
        if not minimized then
            resizeForScreen()
        end
    end
)
 
local borderToggle = addToggle(
    visualPage,
    "Borda destacada",
    CONFIG.HighlightBorder,
    function(enabled)
        CONFIG.HighlightBorder = enabled
 
        if mainStroke then
            mainStroke.Transparency = enabled and 0.15 or 1
        end
    end
)
 
 
-- ==========================================
-- 19. UTILITY
-- ==========================================
 
local utilityPage = addTab("Utility", "U")
 
addSection(utilityPage, "Ferramentas")
 
addAction(utilityPage, "Exibir coordenadas atuais", function()
    local _, _, root = getCharacterInfo()
 
    if not root then
        notify("Player", "Personagem ainda não carregado.")
        return
    end
 
    local position = root.Position
 
    notify(
        "Coordenadas XYZ",
        string.format(
            "X: %.2f | Y: %.2f | Z: %.2f",
            position.X,
            position.Y,
            position.Z
        )
    )
end)
 
local utilityPage = addTab("Utility", "U")
 
 
addAction(utilityPage, "Nameless Admin", function()
    local success, err = pcall(function()
        local url = "https://raw.githubusercontent.com/ltseverydayyou/Nameless-Admin/main/Source.lua"
 
        local source = game:HttpGet(url)
        local execute, compileError = loadstring(source)
 
        if not execute then
            error(compileError or "Falha ao compilar o script.")
        end
 
        execute()
    end)
 
    if success then
        notify("Nameless Admin", "Script executado.")
    else
        warn("LuaX Hub | Nameless Admin: " .. tostring(err))
        notify("Nameless Admin", "Falha ao carregar. Confira o console.")
    end
end)
 
 
addAction(utilityPage, "Recalcular interface", function()
    resizeForScreen()
    updatePlayerInfo()
    notify("Utility", "Atualização concluída.")
end)
 
 
-- ==========================================
-- 20. SETTINGS
-- ==========================================
 
local settingsPage = addTab("Settings", "S")
 
addSection(settingsPage, "Aparência")
 
local accentDropdown = addDropdown(
    settingsPage,
    "Cor de destaque",
    {"Purple", "Blue", "Green", "Pink"},
    CONFIG.Accent,
    function(value)
        if ACCENTS[value] then
            CONFIG.Accent = value
            refreshAccent()
        end
    end
)
 
local notificationsToggle = addToggle(
    settingsPage,
    "Notificações ativadas",
    CONFIG.Notifications,
    function(enabled)
        CONFIG.Notifications = enabled
    end
)
 
addSection(settingsPage, "Configuração")
 
addAction(settingsPage, "Restaurar configurações padrão", function()
    CONFIG.Compact = DEFAULTS.Compact
    CONFIG.HighlightBorder = DEFAULTS.HighlightBorder
    CONFIG.Notifications = DEFAULTS.Notifications
    CONFIG.Accent = DEFAULTS.Accent
 
    compactToggle.Set(DEFAULTS.Compact, true)
    borderToggle.Set(DEFAULTS.HighlightBorder, true)
    notificationsToggle.Set(DEFAULTS.Notifications, true)
    accentDropdown.Set(DEFAULTS.Accent)
 
    if mainStroke then
        mainStroke.Transparency =
            CONFIG.HighlightBorder and 0.15 or 1
    end
 
    resizeForScreen()
    refreshAccent()
 
    notify("Configurações", "Valores padrão restaurados.")
end)
 
 
-- ==========================================
-- 21. MINIMIZAR E RESTAURAR
-- ==========================================
 
local function setMinimized(value)
    if destroyed then
        return
    end
 
    minimized = value == true
 
    if minimized then
        savedSize = main.Size
 
        sidebar.Visible = false
        content.Visible = false
 
        tween(main, {
            Size = UDim2.new(0, 250, 0, 46)
        }, 0.18)
 
        minimizeButton.Text = "+"
    else
        sidebar.Visible = true
        content.Visible = true
 
        main.Size = savedSize
 
        minimizeButton.Text = "-"
 
        resizeForScreen()
    end
end
 
connect(minimizeButton.Activated, function()
    setMinimized(not minimized)
end)
 
 
-- ==========================================
-- 22. FECHAMENTO SEGURO
-- ==========================================
 
local function shutdown()
    if destroyed then
        return
    end
 
    destroyed = true
    dragging = false
    sliding = false
 
    -- Desconecta os eventos registrados pelo sistema.
    disconnectAll()
 
    -- Remove as notificações registradas.
    for index = #notifications, 1, -1 do
        local notification = notifications[index]
 
        if notification and notification.Parent then
            notification:Destroy()
        end
 
        notifications[index] = nil
    end
 
    -- Remove referências visuais e controles.
    table.clear(accentTargets)
    table.clear(toggles)
    table.clear(pages)
    table.clear(tabButtons)
 
    -- Destrói a interface.
    if gui and gui.Parent then
        gui:Destroy()
    end
end
 
connect(closeButton.Activated, function()
    shutdown()
end)
 
 
-- ==========================================
-- 23. ATUALIZAÇÃO DE BORDA E CORES
-- ==========================================
 
local function updateBorder()
    if not mainStroke then
        return
    end
 
    mainStroke.Color = getAccent()
    mainStroke.Transparency =
        CONFIG.HighlightBorder and 0.15 or 1
end
 
local originalRefreshAccent = refreshAccent
 
refreshAccent = function()
    originalRefreshAccent()
    updateBorder()
end
 
 
-- ==========================================
-- 24. ATUALIZAÇÃO DE CÂMERA
-- ==========================================
 
connect(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
    if destroyed then
        return
    end
 
    bindCamera()
    resizeForScreen()
end)
 
 
-- ==========================================
-- 25. INICIALIZAÇÃO FINAL
-- ==========================================
 
-- Sincroniza o estado inicial dos controles.
compactToggle.Set(CONFIG.Compact, true)
borderToggle.Set(CONFIG.HighlightBorder, true)
notificationsToggle.Set(CONFIG.Notifications, true)

-- Aplica a aparência configurada.
refreshAccent()
updateBorder()
resizeForScreen()
updatePlayerInfo()
 
-- Seleciona a aba inicial.
selectTab("Home")
 
-- Notificação de inicialização.
notify(
    "LuaX Hub v" .. VERSION,
    "Interface inicializada com sucesso."
)
 
print("LuaX Hub v" .. VERSION .. " inicializado.")
 