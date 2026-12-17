--[[
    NOXI MOBILE V2
    Mobile Edition
    LocalScript
]]

local input = game:GetService("UserInputService")

-- Mobile uniquement
if not input.TouchEnabled
    or input.KeyboardEnabled
    or input.MouseEnabled then
    return
end

local player = game.Players.LocalPlayer
local parent = player:WaitForChild("PlayerGui")

if parent:FindFirstChild("NoxiMobile") then
    return
end

local TS = game:GetService("TweenService")

local rgb = Color3.fromRGB
local pos = UDim2.fromOffset
local box = UDim2.new

-- THEME

local white = rgb(247,247,250)
local dim = rgb(177,178,188)
local dark = rgb(24,24,27)
local gray = rgb(52,52,57)
local accent = rgb(180,235,213)

local animate = true

-- FONCTIONS UI

local function make(class, root, size, at, bg, radius)
    local o = Instance.new(class)

    o.Size = size
    o.Position = at
    o.BorderSizePixel = 0
    o.BackgroundTransparency = bg and 0 or 1

    if bg then
        o.BackgroundColor3 = bg
    end

    if radius then
        Instance.new("UICorner", o).CornerRadius =
            UDim.new(0, radius)
    end

    o.Parent = root

    return o
end

local function text(root, str, size, at, bg, action)
    local o = make(
        action and "TextButton" or "TextLabel",
        root, size, at, bg, 12
    )

    o.Text = str
    o.TextColor3 = white
    o.Font = Enum.Font.GothamMedium
    o.TextSize = 14

    if action then
        o.Activated:Connect(action)
    end

    return o
end

-- INTERFACE PRINCIPALE

local gui = Instance.new("ScreenGui")

gui.Name = "NoxiMobile"
gui.ResetOnSpawn = false
gui.DisplayOrder = 70
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = parent

local panel = make(
    "Frame",
    gui,
    pos(420,312),
    box(.5,0,.5,0),
    rgb(35,35,38),
    22
)

panel.AnchorPoint = Vector2.new(.5,.5)
panel.Active = true

local border = Instance.new("UIStroke",panel)
border.Color = rgb(73,73,79)
border.Thickness = 1

local scale = Instance.new("UIScale",panel)

local finger
local offset

-- RESPONSIVE

local function resize()
    finger = nil
    panel.Position = box(.5,0,.5,0)

    local s = gui.AbsoluteSize

    if s.X <= 16 or s.Y <= 12 then
        return
    end

    local k = math.clamp(
        math.min(
            (s.X-16)/340,
            (s.Y-12)/260
        ),
        .1,
        1
    )

    scale.Scale = k

    panel.Size = pos(
        math.min(440,(s.X-16)/k),
        math.min(324,(s.Y-12)/k)
    )
end

gui:GetPropertyChangedSignal(
    "AbsoluteSize"
):Connect(resize)

resize()

-- NAVIGATION

local pages = {}
local tabs = {}

local nav = make(
    "Frame",
    panel,
    pos(300,46),
    box(.5,-150,1,-57),
    gray,
    23
)

local pill = make(
    "Frame",
    nav,
    pos(96,40),
    pos(4,3),
    rgb(82,82,89),
    20
)

local function show(i)
    for n,page in ipairs(pages) do
        page.Visible = n == i
        tabs[n].TextColor3 = n == i and white or dim
    end

    local p = pos(4+(i-1)*98,3)

    TS:Create(
        pill,
        TweenInfo.new(
            animate and .18 or 0,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out
        ),
        {Position = p}
    ):Play()
end

for i,name in ipairs({
    "Accueil",
    "</> Code",
    "Réglages"
}) do

    pages[i] = make(
        "Frame",
        panel,
        box(1,-28,1,-108),
        pos(14,44)
    )

    tabs[i] = text(
        nav,
        name,
        pos(98,46),
        pos(3+(i-1)*98,0),
        nil,
        function()
            show(i)
        end
    )
end

local home, editor, settings = table.unpack(pages)

-- TITRE

local title = text(
    panel,
    "Noxi",
    pos(88,44),
    pos(0,0)
)

title.Font = Enum.Font.GothamBold
title.TextSize = 18

-- DRAG MOBILE

local grip = make(
    "Frame",
    panel,
    box(1,-94,0,44),
    pos(0,0)
)

grip.Active = true

grip.InputBegan:Connect(function(t)
    if t.UserInputType == Enum.UserInputType.Touch
        and not finger then

        finger = t

        offset = panel.AbsolutePosition
            + panel.AbsoluteSize/2
            - Vector2.new(t.Position.X,t.Position.Y)
    end
end)

input.TouchMoved:Connect(function(t)
    if finger ~= t then
        return
    end

    local center = Vector2.new(
        t.Position.X,
        t.Position.Y
    ) + offset - gui.AbsolutePosition

    local h = panel.AbsoluteSize/2
    local m = gui.AbsoluteSize - h

    panel.Position = pos(
        math.clamp(center.X,h.X,math.max(h.X,m.X)),
        math.clamp(center.Y,h.Y,math.max(h.Y,m.Y))
    )
end)

input.TouchEnded:Connect(function(t)
    if finger == t then
        finger = nil
    end
end)

-- FLOATING BUTTON

local bubble = text(
    gui,
    "N",
    pos(48,48),
    box(1,-56,.32,0),
    accent,
    function()
        panel.Visible = true
    end
)

bubble.TextColor3 = dark
bubble.TextSize = 22
bubble.Font = Enum.Font.GothamBold
bubble.Visible = false

panel:GetPropertyChangedSignal("Visible"):Connect(function()
    bubble.Visible = not panel.Visible
end)

-- MINIMIZE

text(
    panel,
    "−",
    pos(44,44),
    box(1,-92,0,0),
    nil,
    function()
        panel.Visible = false
    end
).TextSize = 23

-- CLOSE

text(
    panel,
    "×",
    pos(44,44),
    box(1,-48,0,0),
    nil,
    function()
        show(1)
        panel.Visible = false
    end
).TextSize = 23

-- HOME

local face = make(
    "ImageLabel",
    home,
    pos(82,82),
    box(.5,-41,.5,-71),
    gray,
    41
)

local avatarStroke = Instance.new("UIStroke",face)
avatarStroke.Color = accent
avatarStroke.Thickness = 2

task.spawn(function()
    for _ = 1,5 do

        local ok,url,ready = pcall(function()
            return game.Players:GetUserThumbnailAsync(
                player.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size420x420
            )
        end)

        if ok and ready then
            face.Image = url
            return
        end

        task.wait(1)
    end
end)

local hello = text(
    home,
    "Welcome, "..player.DisplayName,
    box(1,0,0,26),
    box(0,0,.5,22)
)

hello.Font = Enum.Font.GothamBold
hello.TextSize = 17
hello.TextTruncate = Enum.TextTruncate.AtEnd

text(
    home,
    "@"..player.Name,
    box(1,0,0,20),
    box(0,0,.5,49)
).TextColor3 = dim

-- INTERPRÉTEUR LOCAL

local function run(source)

    local vars = {
        name = player.Name,
        displayName = player.DisplayName,
        userId = player.UserId
    }

    local funcs = {
        ["math.sqrt"] = math.sqrt,
        ["math.abs"] = math.abs,
        ["math.floor"] = math.floor,
        ["math.ceil"] = math.ceil,
        ["math.round"] = math.round,
        ["math.min"] = math.min,
        ["math.max"] = math.max,
        tostring = tostring
    }

    local prec = {
        [".."] = 1,
        ["+"] = 2,
        ["-"] = 2,
        ["*"] = 3,
        ["/"] = 3,
        ["%"] = 3
    }

    local out = {}
    local line = 0
    local total = 0

    local function write(str)
        total += #str

        assert(
            total <= 4000 and #out < 80,
            "Console pleine"
        )

        table.insert(out,str)
    end

    local function execute()

        assert(#source <= 6000,"Code trop long")

        for s in (source.."\n"):gmatch("([^\n]*)\n") do

            line += 1

            local p = 1

            local function take(pattern)

                p = s:match("^%s*()",p)

                local token,nextPos =
                    s:match("^("..pattern..")()",p)

                if token then
                    p = nextPos
                end

                return token
            end

            local function expr(min,depth)

                assert(
                    depth < 28,
                    "Expression trop complexe"
                )

                local v
                local q = take("[\"']")

                if q then

                    local last = s:find(q,p,true)

                    assert(last,"Guillemet manquant")

                    v = s:sub(p,last-1)
                    p = last+1

                elseif take("%(") then

                    v = expr(1,depth+1)
                    assert(take("%)"),"Il manque )")

                elseif take("%-") then

                    v = -expr(4,depth+1)

                else

                    v = tonumber(
                        take("%d+%.%d+")
                        or take("%d+")
                    )

                    if not v then

                        local id =
                            take("math%.[%a_]+")
                            or take("[%a_][%w_]*")

                        assert(id,"Valeur attendue")

                        if take("%(") then

                            local fn = assert(
                                funcs[id],
                                "Fonction inconnue : "..id
                            )

                            local args = {}

                            repeat
                                table.insert(
                                    args,
                                    expr(1,depth+1)
                                )
                            until not take(",")

                            assert(
                                take("%)"),
                                "Il manque )"
                            )

                            v = fn(table.unpack(args))

                        else

                            v = assert(
                                vars[id],
                                "Variable inconnue : "..id
                            )

                        end
                    end
                end

                while true do

                    local before = p

                    if take("%-%-") then
                        p = before
                        break
                    end

                    local op =
                        take("%.%.")
                        or take("[+%-%*/%%]")

                    if not op or prec[op] < min then
                        p = before
                        break
                    end

                    local b = expr(
                        prec[op]+1,
                        depth+1
                    )

                    if op == "+" then
                        v += b
                    elseif op == "-" then
                        v -= b
                    elseif op == "*" then
                        v *= b
                    elseif op == "/" then
                        v /= b
                    elseif op == "%" then
                        v %= b
                    else
                        v = v .. b
                    end

                    assert(
                        type(v) ~= "string" or #v <= 4000,
                        "Texte trop long"
                    )
                end

                return v
            end

            if take("%-%-") or p > #s then
                continue
            end

            local isLocal = take("local%s+")

            local id = assert(
                take("[%a_][%w_]*"),
                "Instruction attendue"
            )

            if not isLocal
                and (id == "print" or id == "warn") then

                assert(take("%("),"Il manque (")

                local items = {}

                if not take("%)") then

                    repeat

                        table.insert(
                            items,
                            tostring(expr(1,1))
                        )

                    until not take(",")

                    assert(take("%)"),"Il manque )")
                end

                write(
                    (id == "warn" and "! " or "> ")
                    .. table.concat(items,"  ")
                )

            else

                assert(
                    take("="),
                    "Utilise print(), warn() ou une variable"
                )

                vars[id] = expr(1,1)
            end

            take(";")

            assert(
                take("%-%-") or p > #s,
                "Texte inattendu"
            )
        end
    end

    local ok,err = pcall(execute)

    if not ok then

        table.insert(
            out,
            "Ligne "..math.max(1,line)
            .." · "
            ..tostring(err):gsub("^.-:%d+: ","")
        )

    elseif #out == 0 then

        return "Terminé. Utilise print() pour afficher une valeur.",true

    end

    return table.concat(out,"\n"),ok
end

-- EDITOR

local demo = [[print("Salut, " .. displayName)
local x = 6 * 7
print("Résultat", x)]]

local scroll = make(
    "ScrollingFrame",
    editor,
    box(1,0,1,-51),
    pos(0,0),
    dark,
    12
)

scroll.CanvasSize = pos(0,0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = accent
scroll.ClipsDescendants = true

local function area(class)

    local a = make(
        class,
        scroll,
        box(1,-22,0,32),
        pos(11,7)
    )

    a.AutomaticSize = Enum.AutomaticSize.Y
    a.TextXAlignment = Enum.TextXAlignment.Left
    a.TextYAlignment = Enum.TextYAlignment.Top
    a.Font = Enum.Font.Code
    a.TextSize = 16
    a.TextWrapped = true
    a.TextColor3 = white

    return a
end

local code = area("TextBox")
local log = area("TextLabel")

code.ClearTextOnFocus = false
code.MultiLine = true
code.Text = demo
code.PlaceholderText = "print(42)"
code.PlaceholderColor3 = dim

log.Visible = false
log.Text = "Aucune exécution."

local function fit()

    local h = math.max(
        44,
        scroll.AbsoluteSize.Y/scale.Scale-14
    )

    code.Size = box(1,-22,0,h)
    log.Size = box(1,-22,0,h)
end

scroll:GetPropertyChangedSignal(
    "AbsoluteSize"
):Connect(fit)

fit()

local undo
local toggle
local clear

-- CONSOLE

local function console(on)

    code:ReleaseFocus()

    code.Visible = not on
    log.Visible = on

    toggle.Text = on and "Retour" or "Console"
    clear.Visible = not on

    scroll.CanvasPosition = Vector2.zero
end

-- EXECUTE

local play = text(
    editor,
    "Execute",
    box(.36,-4,0,44),
    box(0,0,1,-44),
    accent,
    function()

        code:ReleaseFocus()

        local result,ok = run(code.Text)

        log.Text = result

        log.TextColor3 = ok
            and accent
            or rgb(255,154,154)

        console(true)
    end
)

play.TextColor3 = dark
play.Font = Enum.Font.GothamBold

-- CONSOLE BUTTON

toggle = text(
    editor,
    "Console",
    box(.33,-4,0,44),
    box(.36,2,1,-44),
    gray,
    function()
        console(not log.Visible)
    end
)

-- CLEAR / UNDO

clear = text(
    editor,
    "Effacer",
    box(.31,-4,0,44),
    box(.69,4,1,-44),
    gray,
    function()

        code:ReleaseFocus()

        if code.Text == "" then

            code.Text = undo or ""
            undo = nil

        else

            undo = code.Text
            code.Text = ""

        end
    end
)

code:GetPropertyChangedSignal("Text"):Connect(function()

    clear.Text = (
        code.Text == "" and undo
    ) and "Annuler" or "Effacer"

end)

-- SETTINGS

local motion
local font

motion = text(
    settings,
    "Animations   •   Oui",
    box(1,0,0,44),
    box(0,0,.5,-71),
    gray,
    function()

        animate = not animate

        motion.Text = "Animations   •   "
            ..(animate and "Oui" or "Non")
    end
)

font = text(
    settings,
    "Police du code   •   16",
    box(1,0,0,44),
    box(0,0,.5,-22),
    gray,
    function()

        local size = code.TextSize == 20
            and 14
            or code.TextSize+2

        code.TextSize = size
        log.TextSize = size

        font.Text = "Police du code   •   "..size
    end
)

text(
    settings,
    "Insérer la démo",
    box(1,0,0,44),
    box(0,0,.5,27),
    gray,
    function()

        code.Text = code.Text == ""
            and demo
            or code.Text.."\n"..demo

        console(false)
        show(2)
    end
)

-- INITIALISATION

show(1)

print("Noxi Mobile V2 loaded successfully!")
