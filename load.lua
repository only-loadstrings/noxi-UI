--[[
    NOXI UI
    LocalScript | Roblox Studio
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("NoxiUI")

if old then
    old:Destroy()
end

-- Configuration

local animations = true
local minimized = false
local selectedTab = "Home"
local savedText = ""

local colors = {
    Background = Color3.fromRGB(35, 35, 35),
    Secondary = Color3.fromRGB(46, 46, 46),
    Navigation = Color3.fromRGB(66, 66, 66),
    Selected = Color3.fromRGB(96, 96, 96),
    White = Color3.fromRGB(255, 255, 255),
    Muted = Color3.fromRGB(170, 170, 170)
}

-- Fonctions

local function create(class, properties, parent)
    local object = Instance.new(class)

    for property, value in pairs(properties) do
        object[property] = value
    end

    object.Parent = parent

    return object
end

local function corner(object, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, object)
end

local function stroke(object, color, transparency)
    return create("UIStroke", {
        Color = color,
        Thickness = 1,
        Transparency = transparency or 0
    }, object)
end

local function tween(object, properties, duration)
    if not animations then
        for property, value in pairs(properties) do
            object[property] = value
        end
        return
    end

    local animation = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.2,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out
        ),
        properties
    )

    animation:Play()
    return animation
end

local function label(parent, text, size, position, textSize)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Size = size,
        Position = position,
        Text = text,
        TextColor3 = colors.White,
        Font = Enum.Font.GothamBold,
        TextSize = textSize or 11,
        BorderSizePixel = 0
    }, parent)
end

local function button(parent, text, size, position)
    return create("TextButton", {
        BackgroundTransparency = 1,
        Size = size,
        Position = position,
        Text = text,
        TextColor3 = colors.White,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = false,
        BorderSizePixel = 0
    }, parent)
end

-- ScreenGui

local gui = create("ScreenGui", {
    Name = "NoxiUI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

-- Fenêtre principale

local main = create("CanvasGroup", {
    Name = "Main",
    Size = UDim2.fromOffset(388, 206),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = colors.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    GroupTransparency = 1
}, gui)

corner(main, 11)

local scale = create("UIScale", {
    Scale = 1
}, main)

local function resize()
    local viewport = workspace.CurrentCamera.ViewportSize

    scale.Scale = math.min(
        1,
        (viewport.X - 20) / 388,
        (viewport.Y - 20) / 206
    )
end

resize()

workspace.CurrentCamera:GetPropertyChangedSignal(
    "ViewportSize"
):Connect(resize)

-- Barre supérieure

local topbar = create("Frame", {
    Name = "Topbar",
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundTransparency = 1,
    Active = true,
    ZIndex = 5
}, main)

local title = label(
    topbar,
    "Noxi",
    UDim2.fromOffset(100, 26),
    UDim2.fromOffset(9, 0),
    11
)

title.TextXAlignment = Enum.TextXAlignment.Left

local minimize = button(
    topbar,
    "−",
    UDim2.fromOffset(16, 24),
    UDim2.new(1, -36, 0, 0)
)

minimize.TextSize = 17

local close = button(
    topbar,
    "×",
    UDim2.fromOffset(16, 24),
    UDim2.new(1, -23, 0, 0)
)

close.TextSize = 18

close.MouseEnter:Connect(function()
    tween(close, {
        TextColor3 = Color3.fromRGB(255, 100, 100)
    })
end)

close.MouseLeave:Connect(function()
    tween(close, {
        TextColor3 = colors.White
    })
end)

-- Pages

local pages = {}

local function newPage(name)
    local page = create("Frame", {
        Name = name,
        Size = UDim2.new(1, 0, 0, 132),
        Position = UDim2.fromOffset(0, 26),
        BackgroundTransparency = 1,
        Visible = name == "Home"
    }, main)

    pages[name] = page
    return page
end

local home = newPage("Home")
local editor = newPage("Editor")
local settings = newPage("Settings")

-- HOME

local avatar = create("ImageLabel", {
    Name = "ProfilePicture",
    Size = UDim2.fromOffset(64, 64),
    Position = UDim2.new(0.5, 0, 0, 7),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundColor3 = colors.White,
    BorderSizePixel = 0,
    ScaleType = Enum.ScaleType.Crop,
    Image = ""
}, home)

corner(avatar, 100)

task.spawn(function()
    for attempt = 1, 5 do
        local success, image, ready = pcall(function()
            return Players:GetUserThumbnailAsync(
                player.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size420x420
            )
        end)

        if success and ready then
            avatar.Image = image
            break
        end

        task.wait(1)
    end
end)

local welcome = label(
    home,
    "Welcome, " .. player.Name,
    UDim2.new(1, 0, 0, 20),
    UDim2.fromOffset(0, 81),
    11
)

-- EDITOR

local editorFrame = create("Frame", {
    Size = UDim2.new(1, -32, 0, 96),
    Position = UDim2.fromOffset(16, 3),
    BackgroundColor3 = Color3.fromRGB(27, 27, 27),
    BorderSizePixel = 0
}, editor)

corner(editorFrame, 8)
stroke(editorFrame, Color3.fromRGB(65, 65, 65), 0.3)

local scroll = create("ScrollingFrame", {
    Size = UDim2.new(1, -12, 1, -12),
    Position = UDim2.fromOffset(6, 6),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.XY,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = colors.Selected
}, editorFrame)

local code = create("TextBox", {
    Name = "Code",
    Size = UDim2.new(1, -5, 1, 0),
    AutomaticSize = Enum.AutomaticSize.XY,
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "-- Write your code here...",
    PlaceholderColor3 = Color3.fromRGB(120, 120, 120),
    TextColor3 = Color3.fromRGB(230, 230, 230),
    Font = Enum.Font.Code,
    TextSize = 13,
    MultiLine = true,
    ClearTextOnFocus = false,
    TextWrapped = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    BorderSizePixel = 0
}, scroll)

local function smallButton(parent, text, x, width)
    local b = button(
        parent,
        text,
        UDim2.fromOffset(width, 22),
        UDim2.fromOffset(x, 105)
    )

    b.BackgroundTransparency = 0
    b.BackgroundColor3 = colors.Navigation
    b.TextSize = 10

    corner(b, 6)

    b.MouseEnter:Connect(function()
        tween(b, {
            BackgroundColor3 = colors.Selected
        })
    end)

    b.MouseLeave:Connect(function()
        tween(b, {
            BackgroundColor3 = colors.Navigation
        })
    end)

    return b
end

local save = smallButton(editor, "Save", 16, 53)
local load = smallButton(editor, "Load", 75, 53)
local clear = smallButton(editor, "Clear", 134, 53)

local status = label(
    editor,
    "0 chars",
    UDim2.fromOffset(170, 22),
    UDim2.fromOffset(201, 105),
    10
)

status.TextColor3 = colors.Muted
status.TextXAlignment = Enum.TextXAlignment.Right

code:GetPropertyChangedSignal("Text"):Connect(function()
    status.Text = tostring(utf8.len(code.Text) or #code.Text)
        .. " chars"
end)

save.Activated:Connect(function()
    savedText = code.Text
    status.Text = "Saved!"
end)

load.Activated:Connect(function()
    code.Text = savedText
    status.Text = "Loaded!"
end)

clear.Activated:Connect(function()
    code.Text = ""
end)

-- SETTINGS

local function toggleSetting(text, y, default, callback)
    local enabled = default

    local row = create("Frame", {
        Size = UDim2.new(1, -36, 0, 32),
        Position = UDim2.fromOffset(18, y),
        BackgroundColor3 = colors.Secondary,
        BorderSizePixel = 0
    }, settings)

    corner(row, 7)

    local textLabel = label(
        row,
        text,
        UDim2.new(1, -65, 1, 0),
        UDim2.fromOffset(11, 0),
        11
    )

    textLabel.TextXAlignment = Enum.TextXAlignment.Left

    local toggle = button(
        row,
        "",
        UDim2.fromOffset(30, 16),
        UDim2.new(1, -41, 0.5, -8)
    )

    toggle.BackgroundTransparency = 0
    corner(toggle, 20)

    local circle = create("Frame", {
        Size = UDim2.fromOffset(12, 12),
        BackgroundColor3 = colors.White,
        BorderSizePixel = 0
    }, toggle)

    corner(circle, 20)

    local function update()
        tween(toggle, {
            BackgroundColor3 = enabled
                and Color3.fromRGB(125, 125, 125)
                or Color3.fromRGB(62, 62, 62)
        })

        tween(circle, {
            Position = enabled
                and UDim2.fromOffset(16, 2)
                or UDim2.fromOffset(2, 2)
        })
    end

    update()

    toggle.Activated:Connect(function()
        enabled = not enabled
        callback(enabled)
        update()
    end)
end

toggleSetting("Animations", 5, true, function(value)
    animations = value
end)

toggleSetting("Transparent background", 43, false, function(value)
    tween(main, {
        BackgroundTransparency = value and 0.25 or 0
    })
end)

toggleSetting("Display name", 81, false, function(value)
    welcome.Text = "Welcome, "
        .. (value and player.DisplayName or player.Name)
end)

-- NAVIGATION

local navigation = create("Frame", {
    Name = "Navigation",
    Size = UDim2.fromOffset(98, 28),
    Position = UDim2.new(0.5, 0, 1, -15),
    AnchorPoint = Vector2.new(0.5, 1),
    BackgroundColor3 = colors.Navigation,
    BorderSizePixel = 0
}, main)

corner(navigation, 50)
stroke(navigation, Color3.fromRGB(100, 100, 100), 0.35)

local indicator = create("Frame", {
    Name = "Indicator",
    Size = UDim2.fromOffset(20, 20),
    Position = UDim2.fromOffset(11, 4),
    BackgroundColor3 = colors.Selected,
    BorderSizePixel = 0,
    ZIndex = 1
}, navigation)

corner(indicator, 5)

-- Icônes dessinées avec des éléments Roblox

local function line(parent, x1, y1, x2, y2, thickness)
    local dx = x2 - x1
    local dy = y2 - y1

    local element = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(
            (x1 + x2) / 2,
            (y1 + y2) / 2
        ),
        Size = UDim2.fromOffset(
            math.sqrt(dx * dx + dy * dy),
            thickness or 1.6
        ),
        Rotation = math.deg(math.atan2(dy, dx)),
        BackgroundColor3 = colors.White,
        BorderSizePixel = 0,
        ZIndex = 4
    }, parent)

    corner(element, 3)
end

local function switchTab(name, x)
    if selectedTab == name then
        return
    end

    selectedTab = name

    tween(indicator, {
        Position = UDim2.fromOffset(x, 4)
    }, 0.25)

    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end

    local page = pages[name]

    page.Position = UDim2.fromOffset(0, 31)

    tween(page, {
        Position = UDim2.fromOffset(0, 26)
    }, 0.22)
end

local function navButton(name, x)
    local tab = button(
        navigation,
        "",
        UDim2.fromOffset(20, 20),
        UDim2.fromOffset(x, 4)
    )

    tab.Name = name
    tab.ZIndex = 3

    tab.Activated:Connect(function()
        switchTab(name, x)
    end)

    return tab
end

-- Icône Home

local homeButton = navButton("Home", 11)

line(homeButton, 4, 9, 10, 4)
line(homeButton, 10, 4, 16, 9)
line(homeButton, 4, 9, 4, 16)
line(homeButton, 16, 9, 16, 16)
line(homeButton, 4, 16, 8, 16)
line(homeButton, 12, 16, 16, 16)
line(homeButton, 8, 16, 8, 11)
line(homeButton, 8, 11, 12, 11)
line(homeButton, 12, 11, 12, 16)

-- Icône Editor </>

local editorButton = navButton("Editor", 39)

line(editorButton, 6, 6, 2, 10, 2)
line(editorButton, 2, 10, 6, 14, 2)
line(editorButton, 12, 3, 8, 17, 2)
line(editorButton, 14, 6, 18, 10, 2)
line(editorButton, 18, 10, 14, 14, 2)

-- Icône Settings

local settingsButton = navButton("Settings", 67)

local gear = label(
    settingsButton,
    "⚙",
    UDim2.fromScale(1, 1),
    UDim2.fromOffset(0, 0),
    17
)

gear.Font = Enum.Font.SourceSans
gear.ZIndex = 4

-- DÉPLACEMENT PC / MOBILE

local dragging = false
local dragStart
local startPosition
local dragTouch

topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        dragTouch = input

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                dragTouch = nil
            end
        end)
    end
end)

UIS.InputChanged:Connect(function(input)
    if not dragging then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input == dragTouch then

        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

-- MINIMIZE

minimize.Activated:Connect(function()
    minimized = not minimized

    if minimized then
        minimize.Text = "+"
        navigation.Visible = false
        pages[selectedTab].Visible = false

        tween(main, {
            Size = UDim2.fromOffset(388, 26)
        }, 0.25)
    else
        minimize.Text = "−"

        tween(main, {
            Size = UDim2.fromOffset(388, 206)
        }, 0.25)

        navigation.Visible = true
        pages[selectedTab].Visible = true
    end
end)

-- FERMETURE / RÉOUVERTURE

local opened = true

local function setOpen(value)
    opened = value

    if value then
        main.Visible = true

        tween(main, {
            GroupTransparency = 0
        }, 0.2)
    else
        tween(main, {
            GroupTransparency = 1
        }, 0.2)

        task.delay(animations and 0.2 or 0, function()
            if not opened then
                main.Visible = false
            end
        end)
    end
end

close.Activated:Connect(function()
    setOpen(false)
end)

UIS.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end

    if input.KeyCode == Enum.KeyCode.RightShift then
        setOpen(not opened)
    end
end)

-- Animation d'ouverture

tween(main, {
    GroupTransparency = 0
}, 0.35)
