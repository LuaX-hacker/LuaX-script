
--[[
    LuaX GS
    Version: 0.1.0
    Author: LuaX
    Interface foundation
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- CONFIGURATION

local COLORS = {
    Background = Color3.fromRGB(15, 15, 19),
    Panel = Color3.fromRGB(23, 22, 29),
    Sidebar = Color3.fromRGB(19, 18, 24),
    Purple = Color3.fromRGB(135, 78, 205),
    PurpleDark = Color3.fromRGB(65, 39, 92),
    Silver = Color3.fromRGB(195, 195, 205),
    Text = Color3.fromRGB(235, 230, 242),
    Muted = Color3.fromRGB(145, 140, 155)
}

local TABS = {
    "Home",
    "Combat",
    "Digging",
    "Objective",
    "Visual",
    "Settings"
}

-- SCREEN GUI

local gui = Instance.new("ScreenGui")
gui.Name = "LuaXGS"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = playerGui

-- MAIN WINDOW

local window = Instance.new("Frame")
window.Name = "MainWindow"
window.Size = UDim2.fromScale(0.86, 0.68)
window.Position = UDim2.fromScale(0.5, 0.5)
window.AnchorPoint = Vector2.new(0.5, 0.5)
window.BackgroundColor3 = COLORS.Background
window.BorderSizePixel = 0
window.Parent = gui

local constraint = Instance.new("UISizeConstraint")
constraint.MinSize = Vector2.new(320, 260)
constraint.MaxSize = Vector2.new(620, 480)
constraint.Parent = window

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = window

local stroke = Instance.new("UIStroke")
stroke.Color = COLORS.PurpleDark
stroke.Thickness = 1.5
stroke.Parent = window

-- TOP BAR

local topbar = Instance.new("Frame")
topbar.Name = "TopBar"
topbar.Size = UDim2.new(1, 0, 0, 42)
topbar.BackgroundColor3 = COLORS.Panel
topbar.BorderSizePixel = 0
topbar.Parent = window

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.7, 0, 1, 0)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "L U A X   G S"
title.TextColor3 = COLORS.Text
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = topbar

local version = Instance.new("TextLabel")
version.Size = UDim2.fromOffset(65, 20)
version.Position = UDim2.new(1, -112, 0, 11)
version.BackgroundTransparency = 1
version.Text = "v0.1.0"
version.TextColor3 = COLORS.Muted
version.TextSize = 11
version.Font = Enum.Font.Gotham
version.Parent = topbar

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 28)
minimize.Position = UDim2.new(1, -38, 0, 7)
minimize.BackgroundColor3 = COLORS.PurpleDark
minimize.Text = "—"
minimize.TextColor3 = COLORS.Text
minimize.TextSize = 18
minimize.Font = Enum.Font.GothamBold
minimize.Parent = topbar

Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 6)

-- SIDEBAR

local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 112, 1, -42)
sidebar.Position = UDim2.fromOffset(0, 42)
sidebar.BackgroundColor3 = COLORS.Sidebar
sidebar.BorderSizePixel = 0
sidebar.Parent = window

local sidebarLayout = Instance.new("UIListLayout")
sidebarLayout.Padding = UDim.new(0, 7)
sidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
sidebarLayout.Parent = sidebar

local sidebarPadding = Instance.new("UIPadding")
sidebarPadding.PaddingTop = UDim.new(0, 12)
sidebarPadding.Parent = sidebar

-- CONTENT

local content = Instance.new("Frame")
content.Name = "Content"
content.Size = UDim2.new(1, -112, 1, -42)
content.Position = UDim2.fromOffset(112, 42)
content.BackgroundColor3 = COLORS.Background
content.BorderSizePixel = 0
content.Parent = window

local contentPadding = Instance.new("UIPadding")
contentPadding.PaddingTop = UDim.new(0, 18)
contentPadding.PaddingLeft = UDim.new(0, 18)
contentPadding.PaddingRight = UDim.new(0, 18)
contentPadding.Parent = content

local pageTitle = Instance.new("TextLabel")
pageTitle.Size = UDim2.new(1, 0, 0, 32)
pageTitle.BackgroundTransparency = 1
pageTitle.Text = "Welcome, Player."
pageTitle.TextColor3 = COLORS.Text
pageTitle.TextSize = 21
pageTitle.Font = Enum.Font.GothamBold
pageTitle.TextXAlignment = Enum.TextXAlignment.Left
pageTitle.Parent = content

local description = Instance.new("TextLabel")
description.Size = UDim2.new(1, 0, 0, 45)
description.Position = UDim2.fromOffset(0, 38)
description.BackgroundTransparency = 1
description.Text = "LuaX GS v0.1.0\nSelect a category to get started."
description.TextColor3 = COLORS.Muted
description.TextSize = 12
description.Font = Enum.Font.Gotham
description.TextXAlignment = Enum.TextXAlignment.Left
description.TextYAlignment = Enum.TextYAlignment.Top
description.Parent = content

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 0, 48)
status.Position = UDim2.new(0, 0, 0, 105)
status.BackgroundColor3 = COLORS.Panel
status.Text = "  SYSTEM READY"
status.TextColor3 = Color3.fromRGB(180, 140, 235)
status.TextSize = 12
status.Font = Enum.Font.GothamBold
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = content

Instance.new("UICorner", status).CornerRadius = UDim.new(0, 7)

-- TAB NAVIGATION

local selectedTab = "Home"

local function showTab(tabName)

    selectedTab = tabName

    pageTitle.Text = tabName

    local messages = {
        Home = "Welcome to LuaX GS.\nInterface initialized.",
        Combat = "Combat information and weapon guides.",
        Digging = "Underground route planning tools.",
        Objective = "Capture the Flag information.",
        Visual = "Visual information settings.",
        Settings = "Interface and configuration settings."
    }

    description.Text = messages[tabName]

    status.Text = "  MODULE: " .. string.upper(tabName)
end

for index, tabName in ipairs(TABS) do

    local button = Instance.new("TextButton")
    button.Name = tabName .. "Button"
    button.Size = UDim2.new(1, -12, 0, 36)
    button.BackgroundColor3 = COLORS.Panel
    button.BorderSizePixel = 0
    button.Text = tabName
    button.TextColor3 = COLORS.Silver
    button.TextSize = 12
    button.Font = Enum.Font.GothamMedium
    button.LayoutOrder = index
    button.Parent = sidebar

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 6)

    button.Activated:Connect(function()

        showTab(tabName)

        for _, child in ipairs(sidebar:GetChildren()) do
            if child:IsA("TextButton") then
                child.BackgroundColor3 = COLORS.Panel
            end
        end

        button.BackgroundColor3 = COLORS.PurpleDark

    end)

    if tabName == "Home" then
        button.BackgroundColor3 = COLORS.PurpleDark
    end
end

-- DRAG SYSTEM

local dragging = false
local dragStart
local startPosition

topbar.InputBegan:Connect(function(input)

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = window.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)

    if not dragging then return end

    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

        local delta = input.Position - dragStart

        window.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

-- MINIMIZE SYSTEM

local minimized = false

local openButton = Instance.new("TextButton")
openButton.Name = "OpenLuaXGS"
openButton.Size = UDim2.fromOffset(115, 38)
openButton.Position = UDim2.new(0, 15, 0.5, 0)
openButton.BackgroundColor3 = COLORS.PurpleDark
openButton.Text = "LUA X GS  +"
openButton.TextColor3 = COLORS.Text
openButton.TextSize = 12
openButton.Font = Enum.Font.GothamBold
openButton.Visible = false
openButton.Parent = gui

Instance.new("UICorner", openButton).CornerRadius = UDim.new(0, 8)

minimize.Activated:Connect(function()
    minimized = true
    window.Visible = false
    openButton.Visible = true
end)

openButton.Activated:Connect(function()
    minimized = false
    window.Visible = true
    openButton.Visible = false
end)

print("[LuaX GS] v0.1.0 initialized.")
