--[[
    NOXI V4 | AURORA
    Mobile Edition

    Lucide Icons
    github.com/latte-soft/lucide-roblox

    Pour tes expériences Roblox
]]

local Players = game:GetService("Players")
local touch = game:GetService("UserInputService")
local ts = game:GetService("TweenService")

local me = Players.LocalPlayer

if not me then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    me = Players.LocalPlayer
end

local root = me:WaitForChild("PlayerGui",15)

assert(root,"Noxi : PlayerGui indisponible")

local old = root:FindFirstChild("Noxi4")
    or root:FindFirstChild("NoxiTouch3")

-- INITIALIZATION

local gui = Instance.new("ScreenGui")

gui.Name = "NoxiBoot"
gui.DisplayOrder = 120
gui.ResetOnSpawn = false
gui.Parent = root

local U = UDim2.new
local P = UDim2.fromOffset
local V = Vector2.new
local C = Color3.fromRGB

-- COLORS

local ink = C(18,18,24)
local card = C(31,31,41)
local soft = C(45,45,58)

local white = C(248,248,255)
local muted = C(175,175,195)

-- BOOT SCREEN

local boot = Instance.new("TextButton")

boot.Size = U(.9,0,0,86)
boot.Position = U(.05,0,.5,-43)
boot.BackgroundColor3 = ink
boot.TextColor3 = white
boot.Text = "Noxi  /  Démarrage…"
boot.TextWrapped = true
boot.TextSize = 15
boot.Parent = gui

local function start()

    assert(
        touch.TouchEnabled,
        "Écran tactile requis"
    )

    -- THEMES

    local themes = {
        C(192,168,255),
        C(128,235,213),
        C(255,185,151)
    }

    local theme = 1
    local animate = true
    local accents = {}

    local function tint(object,key)

        accents[object] = key
        object[key] = themes[theme]

        return object
    end

    -- UI LIBRARY

    local function make(class,parent,size,at,bg,r)

        local object = Instance.new(class)

        object.Size = size
        object.Position = at
        object.BorderSizePixel = 0

        object.BackgroundTransparency =
            bg and 0 or 1

        if bg then
            object.BackgroundColor3 = bg
        end

        if r then

            local corner = Instance.new(
                "UICorner",
                object
            )

            corner.CornerRadius = UDim.new(0,r)
        end

        object.Parent = parent

        return object
    end

    local function frame(...)
        return make("Frame",...)
    end

    local function edge(object,color,alpha)

        local stroke = Instance.new(
            "UIStroke",
            object
        )

        stroke.Color = color
        stroke.Transparency = alpha

        return stroke
    end

    local function label(
        parent,str,size,at,n,color,bg,action
    )

        local button = make(
            action and "TextButton" or "TextLabel",
            parent,
            size,
            at,
            bg,
            14
        )

        button.Text = str
        button.TextSize = n
        button.TextColor3 = color

        button.Font = action
            and Enum.Font.GothamBold
            or Enum.Font.GothamMedium

        button.TextTruncate =
            Enum.TextTruncate.AtEnd

        if action then
            button.Activated:Connect(action)
        end

        return button
    end

    local function primary(...)
        return tint(
            label(...),
            "BackgroundColor3"
        )
    end

    -- MAIN WINDOW

    local win = frame(
        gui,
        P(370,450),
        U(.5,0,.5,0),
        ink,
        24
    )

    win.Visible = false
    win.Active = true
    win.AnchorPoint = V(.5,.5)

    edge(win,white,.82)

    local scale = Instance.new("UIScale",win)

    local finger
    local delta

    -- RESPONSIVE LAYOUT

    local function fit()

        local s = gui.AbsoluteSize

        if s.X < 32 or s.Y < 32 then
            return
        end

        local k = math.clamp(
            math.min(
                (s.X-16)/360,
                (s.Y-14)/312
            ),
            .1,
            1.12
        )

        scale.Scale = k

        win.Size = P(
            math.min(526,(s.X-16)/k),
            math.min(466,(s.Y-14)/k)
        )

        win.Position = U(.5,0,.5,0)
        finger = nil
    end

    gui:GetPropertyChangedSignal(
        "AbsoluteSize"
    ):Connect(fit)

    fit()

    -- FLOATING NAVIGATION

    local dock = frame(
        win,
        U(1,-28,0,54),
        U(0,14,1,-66),
        card,
        19
    )

    local pill = tint(
        frame(
            dock,
            U(.25,-8,1,-8),
            P(4,4),
            white,
            15
        ),
        "BackgroundColor3"
    )

    local pages = {}
    local tabs = {}
    local icons = {}

    local code

    local function show(index)

        if code then
            code:ReleaseFocus()
        end

        for i,page in ipairs(pages) do

            page.Visible = index == i

            tabs[i].TextColor3 =
                index == i and ink or muted

            icons[i].ImageColor3 =
                tabs[i].TextColor3
        end

        ts:Create(
            pill,
            TweenInfo.new(
                animate and .2 or 0,
                Enum.EasingStyle.Quint
            ),
            {
                Position = U(
                    (index-1)/4,
                    4,
                    0,
                    4
                )
            }
        ):Play()
    end

    -- LUCIDE ICONS

    local atlas = {
        {"Accueil",16898613509,820,147},
        {"Éditeur",16898613044,404,820},
        {"Console",16898613869,820,257},
        {"Réglages",16898613777,771,257}
    }

    for i,data in ipairs(atlas) do

        pages[i] = frame(
            win,
            U(1,-28,1,-126),
            P(14,50)
        )

        local button = label(
            dock,
            "",
            U(.25,0,1,0),
            U((i-1)/4,0,0,0),
            11,
            white,
            nil,
            function()
                show(i)
            end
        )

        tabs[i] = label(
            button,
            data[1],
            U(1,0,0,16),
            P(0,31),
            11,
            white
        )

        local icon = make(
            "ImageLabel",
            button,
            P(20,20),
            U(.5,-10,0,8)
        )

        icons[i] = icon

        icon.ImageRectSize = V(48,48)

        icon.ImageRectOffset = V(
            data[3],
            data[4]
        )

        icon.Image = "rbxassetid://"..data[2]

        local function align()

            tabs[i].Position = P(
                0,
                icon.IsLoaded and 31 or 19
            )
        end

        icon:GetPropertyChangedSignal(
            "IsLoaded"
        ):Connect(align)

        align()
    end

    -- TOP BAR

    local grip = frame(
        win,
        U(1,-94,0,48),
        P(0,0)
    )

    grip.Active = true

    local logo = label(
        grip,
        "N",
        P(27,27),
        P(16,11),
        17,
        ink,
        white
    )

    tint(logo,"BackgroundColor3")

    label(
        grip,
        "Noxi",
        P(56,44),
        P(44,2),
        18,
        white
    ).Font = Enum.Font.GothamBold

    -- DRAG HANDLE

    frame(
        grip,
        P(32,4),
        U(.5,31,0,22),
        soft,
        2
    )

    -- MOBILE DRAG

    grip.InputBegan:Connect(function(t)

        if not finger
            and t.UserInputType ==
                Enum.UserInputType.Touch then

            finger = t

            delta = win.AbsolutePosition
                + win.AbsoluteSize/2
                - V(t.Position.X,t.Position.Y)
        end
    end)

    local drag = touch.TouchMoved:Connect(function(t)

        if t ~= finger then
            return
        end

        local position = V(
            t.Position.X,
            t.Position.Y
        ) + delta - gui.AbsolutePosition

        local half = win.AbsoluteSize/2
        local maximum = gui.AbsoluteSize-half

        win.Position = P(
            math.clamp(
                position.X,
                half.X,
                math.max(half.X,maximum.X)
            ),
            math.clamp(
                position.Y,
                half.Y,
                math.max(half.Y,maximum.Y)
            )
        )
    end)

    local stop = touch.TouchEnded:Connect(function(t)

        if finger == t then
            finger = nil
        end
    end)

    gui.Destroying:Connect(function()

        drag:Disconnect()
        stop:Disconnect()
    end)

    -- FLOATING BUTTON

    local bubble = primary(
        gui,
        "N",
        P(48,48),
        U(1,-56,.33,0),
        21,
        ink,
        white,
        function()
            win.Visible = true
        end
    )

    bubble.Visible = false

    win:GetPropertyChangedSignal("Visible"):Connect(function()

        bubble.Visible = not win.Visible
    end)

    -- MINIMIZE

    label(
        win,
        "−",
        P(44,46),
        U(1,-94,0,1),
        22,
        muted,
        nil,
        function()

            code:ReleaseFocus()
            win.Visible = false
        end
    )

    -- CLOSE

    label(
        win,
        "×",
        P(44,46),
        U(1,-50,0,1),
        23,
        white,
        nil,
        function()

            show(1)
            win.Visible = false
        end
    )

    local home,editor,console,prefs =
        table.unpack(pages)

    -- HOME / AURORA BACKGROUND

    local hero = frame(
        home,
        U(1,0,1,-54),
        P(0,0),
        white,
        20
    )

    local gradient = Instance.new(
        "UIGradient",
        hero
    )

    gradient.Rotation = 65

    local function paint()

        for object,key in pairs(accents) do
            object[key] = themes[theme]
        end

        gradient.Color = ColorSequence.new(
            card:Lerp(themes[theme],.28),
            card
        )
    end

    edge(hero,white,.9)

    local sky = frame(
        hero,
        U(1,-24,1,-12),
        P(12,6)
    )

    sky.ClipsDescendants = true

    -- ORBITAL RINGS

    for i = 1,3 do

        local radius = 44+(i-1)*32

        local ring = frame(
            sky,
            P(radius*2,radius*2),
            U(
                .5,-radius,
                .5,-radius-24
            ),
            nil,
            radius
        )

        edge(
            ring,
            white,
            .68+i*.08
        )
    end

    -- STARS

    for i = 1,14 do

        local x = i%2 == 0 and .12 or .88
        local size = i%3 == 0 and 4 or 2

        local dot = frame(
            sky,
            P(size,size),
            U(
                x,
                math.sin(i*9)*30,
                (i*37%91)/100,
                0
            ),
            white,
            5
        )

        dot.BackgroundTransparency =
            .12+i%4*.18
    end

    -- ROBLOX AVATAR

    local face = make(
        "ImageLabel",
        hero,
        P(74,74),
        U(.5,-37,.5,-61),
        soft,
        37
    )

    tint(
        edge(face,white,0),
        "Color"
    )

    face.Image =
        "rbxthumb://type=AvatarHeadShot&id="
        ..me.UserId
        .."&w=420&h=420"

    -- WELCOME

    label(
        hero,
        "Salut, "..me.DisplayName,
        U(1,-16,0,25),
        U(0,8,.5,18),
        18,
        white
    ).Font = Enum.Font.GothamBold

    label(
        hero,
        "@"..me.Name,
        U(1,0,0,18),
        U(0,0,.5,43),
        12,
        muted
    )

    primary(
        home,
        "Ouvrir l’éditeur   →",
        U(1,0,0,46),
        U(0,0,1,-46),
        15,
        ink,
        white,
        function()
            show(2)
        end
    )

    -- EDITOR AND CONSOLE PANELS

    local function pane(page,title)

        local box = frame(
            page,
            U(1,0,1,-54),
            P(0,0),
            card,
            16
        )

        local head = label(
            box,
            title,
            U(1,-28,0,30),
            P(14,0),
            12,
            muted
        )

        head.TextXAlignment =
            Enum.TextXAlignment.Left

        local sc = make(
            "ScrollingFrame",
            box,
            U(1,-12,1,-36),
            P(6,30)
        )

        sc.CanvasSize = P(0,0)
        sc.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sc.ScrollBarThickness = 3

        local text = make(
            page == editor
                and "TextBox"
                or "TextLabel",
            sc,
            U(1,-16,0,70),
            P(7,0)
        )

        text.Font = Enum.Font.Code
        text.TextSize = 16
        text.TextColor3 = white

        text.TextXAlignment =
            Enum.TextXAlignment.Left

        text.TextYAlignment =
            Enum.TextYAlignment.Top

        text.AutomaticSize = Enum.AutomaticSize.Y
        text.TextWrapped = true

        local function height()

            text.Size = U(
                1,-16,
                0,
                math.max(
                    52,
                    sc.AbsoluteSize.Y/scale.Scale-4
                )
            )
        end

        sc:GetPropertyChangedSignal(
            "AbsoluteSize"
        ):Connect(height)

        height()

        return text,head,sc
    end

    local file

    code,file = pane(
        editor,
        "main.luau"
    )

    local log,caption,output = pane(
        console,
        "Console"
    )

    log.Text = "Aucun résultat pour le moment."

    code.ClearTextOnFocus = false
    code.MultiLine = true
    code.PlaceholderText = "Écris ton code ici…"

    -- RESTORE PREVIOUS SESSION

    local previous = old and
        old:FindFirstChildWhichIsA("TextBox",true)

    local saved = old and old:GetAttribute("Saved")

    if saved then
        gui:SetAttribute("Saved",saved)
    end

    local demo = [[local p = game:GetService("Players").LocalPlayer
print("Salut", p.Name)
return 6 * 7]]

    local undo
    local save
    local clear
    local play
    local restore

    -- CLIENT INFORMATION

    local client = ""

    local detect =
        identifyexecutor or getexecutorname

    if type(detect) == "function" then

        local ok,name,version = pcall(detect)

        if ok and name then

            client = "   /   "
                ..tostring(name)
                .." "
                ..tostring(version or "")
        end
    end

    -- EXECUTION

    local busy = false
    local serial = 0

    local function run(source,id)

        assert(
            type(loadstring) == "function",
            "loadstring indisponible sur ce client."
        )

        assert(
            source:find("%S"),
            "Éditeur vide."
        )

        local ok,fn,err = pcall(
            loadstring,
            source,
            "=Noxi"
        )

        if not ok then
            fn,err = loadstring(source)
        end

        assert(
            type(fn) == "function",
            err or "Compilation impossible"
        )

        local lines = {}
        local total = 0

        -- CONSOLE OUTPUT

        local function write(...)

            if id ~= serial or total >= 5000 then
                return
            end

            local args = {}

            for i = 1,select("#",...) do

                args[i] = tostring(
                    (select(i,...))
                )
            end

            local message = table.concat(
                args,
                "  "
            )

            total += #message+1

            table.insert(
                lines,
                total > 5000
                    and "Sortie tronquée"
                    or message
            )

            log.Text = table.concat(
                lines,
                "\n"
            )
        end

        -- CAPTURE PRINT / WARN

        local capture = pcall(function()

            local env = getfenv(fn)

            setfenv(fn,setmetatable({

                print = write,

                warn = function(...)
                    write("!",...)
                end

            },{
                __index = env
            }))
        end)

        local result = fn()

        if result ~= nil then
            write(result)
        end

        if #lines == 0 then

            log.Text = capture
                and "Terminé."
                or "Voir la console du client."
        end
    end

    -- EXECUTE BUTTON

    play = primary(
        editor,
        "Execute",
        U(.4,-4,0,46),
        U(0,0,1,-46),
        14,
        ink,
        white,
        function()

            if busy then
                return
            end

            busy = true
            play.Text = "…"

            code:ReleaseFocus()

            task.wait()

            serial += 1

            log.Text = ""
            caption.Text = "En cours…"

            log.TextColor3 = C(
                163,242,208
            )

            output.CanvasPosition = V(0,0)

            show(3)

            local ok,err = pcall(
                run,
                code.Text,
                serial
            )

            caption.Text = ok
                and "Terminé"
                or "Erreur"

            if not ok then

                log.TextColor3 = C(
                    255,158,168
                )

                log.Text = log.Text
                    ..(log.Text == "" and "" or "\n")
                    ..tostring(err)
            end

            busy = false
            play.Text = "Execute"
        end
    )

    -- SAVE BUTTON

    save = label(
        editor,
        "Sauver",
        U(.3,-5,0,46),
        U(.4,4,1,-46),
        13,
        white,
        soft,
        function()

            saved = code.Text

            gui:SetAttribute(
                "Saved",
                saved
            )

            save.Text = "Sauvé"

            restore.Text =
                "Restaurer la sauvegarde"
        end
    )

    -- CLEAR BUTTON

    clear = label(
        editor,
        "Effacer",
        U(.3,-7,0,46),
        U(.7,7,1,-46),
        13,
        white,
        soft,
        function()

            if code.Text == "" then

                code.Text = undo or ""

            else

                undo = code.Text
                code.Text = ""
            end
        end
    )

    -- LIVE EDITOR INFO

    local function changed()

        local _,lines = code.Text:gsub("\n","")

        file.Text = "main.luau   /   "
            ..(lines+1)
            .." L"
            ..client

        save.Text = saved == code.Text
            and "Sauvé"
            or "Sauver"

        clear.Text = code.Text == ""
            and undo
            and "Annuler"
            or "Effacer"
    end

    code:GetPropertyChangedSignal(
        "Text"
    ):Connect(changed)

    code.Text = previous
        and previous.Text
        or demo

    changed()

    -- CONSOLE BUTTONS

    primary(
        console,
        "Retour au code",
        U(.65,-4,0,46),
        U(0,0,1,-46),
        14,
        ink,
        white,
        function()
            show(2)
        end
    )

    label(
        console,
        "Vider",
        U(.35,-4,0,46),
        U(.65,4,1,-46),
        14,
        white,
        soft,
        function()

            if not busy then

                serial += 1

                log.Text = ""
                caption.Text = "Console"
            end
        end
    )

    -- LUCIDE BUTTON ICONS

    local function glyph(button,id,x,y)

        local icon = make(
            "ImageLabel",
            button,
            P(16,16),
            U(0,14,.5,-8)
        )

        icon.ImageColor3 = button.TextColor3

        icon.ImageRectSize = V(48,48)
        icon.ImageRectOffset = V(x,y)

        icon.Image = "rbxassetid://"..id

        return icon
    end

    glyph(
        play,
        16898613699,
        918,
        257
    )

    -- SETTINGS PAGE

    local function row(i,title,id,x,y,callback)

        local button

        button = label(
            prefs,
            title,
            U(1,0,.25,-4),
            U(0,0,(i-1)/4,2),
            14,
            white,
            card,
            function()
                button.Text = callback()
            end
        )

        glyph(button,id,x,y)

        return button
    end

    -- THEME SWITCHER

    local palette = row(
        1,
        "Couleur   /   Iris",
        16898613613,
        453,
        918,
        function()

            theme = theme%3+1

            paint()

            local names = {
                "Iris",
                "Menthe",
                "Pêche"
            }

            return "Couleur   /   "..names[theme]
        end
    )

    tint(
        palette,
        "TextColor3"
    )

    -- FONT SIZE

    row(
        2,
        "Police   /   16 px",
        16898613869,
        967,
        257,
        function()

            local size = code.TextSize >= 20
                and 14
                or code.TextSize+2

            code.TextSize = size
            log.TextSize = size

            return "Police   /   "..size.." px"
        end
    )

    -- ANIMATIONS

    row(
        3,
        "Animations   /   Oui",
        16898613777,
        918,
        49,
        function()

            animate = not animate

            return animate
                and "Animations   /   Oui"
                or "Animations   /   Non"
        end
    )

    -- RESTORE

    restore = row(
        4,
        "Restaurer la sauvegarde",
        16898613699,
        967,
        355,
        function()

            if not saved then
                return "Aucune sauvegarde"
            end

            undo = code.Text
            code.Text = saved

            show(2)

            return "Restaurer la sauvegarde"
        end
    )

    -- FINAL INITIALIZATION

    paint()
    show(1)

    gui.Name = "Noxi4"
    win.Visible = true

    if old then
        old:Destroy()
    end

    boot:Destroy()
end

task.wait()

local ok,err = pcall(start)

if not ok then

    boot.ZIndex = 99
    boot.Text = "Noxi  /  "..tostring(err)

    boot.Activated:Connect(function()
        gui:Destroy()
    end)

    warn(boot.Text)
end
