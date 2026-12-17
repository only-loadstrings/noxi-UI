-- NOXI V3.1
-- Lucide Roblox Integration
-- SPDM Documentation Integration

do
    -- CLIENT INFORMATION

    local detect = identifyexecutor or getexecutorname

    if ready and type(detect) == "function" then

        local ok, name, version = pcall(detect)

        if ok and type(name) == "string" then

            local suffix = version
                and (" "..tostring(version))
                or ""

            status.Text =
                status.Text.."  •  "..name..suffix

            status.TextSize = 12

            status.TextTruncate =
                Enum.TextTruncate.AtEnd
        end
    end

    -- NAMED COMPILATION

    local native = compile

    if type(native) == "function" then

        compile = function(source)

            local ok, fn, err = pcall(
                native,
                source,
                "=Noxi"
            )

            if not ok then
                return native(source)
            end

            return fn, err
        end
    end

    -- LUCIDE ICON LIBRARY
    -- github.com/latte-soft/lucide-roblox

    local atlas = {

        ["−"] = {
            16898613613,771,196,true
        },

        ["×"] = {
            16898613869,869,906,true
        },

        Execute = {
            16898613699,918,257
        },

        ["..."] = {
            16898613509,771,906
        },

        Console = {
            16898613869,820,257
        },

        Retour = {
            16898612629,98,918
        },

        Effacer = {
            16898613869,918,514
        },

        Annuler = {
            16898613869,404,820
        },

        Sauver = {
            16898613699,918,453
        },

        ["Sauvé"] = {
            16898612819,710,869
        },

        Restaurer = {
            16898613699,967,355
        },

        Animations = {
            16898613777,918,49
        },

        Police = {
            16898613869,967,257
        }
    }

    -- ICON RENDERER

    local function decorate(button)

        local function lookup()

            return atlas[button.Text]
                or atlas[button.Text:match("^%a+")]
        end

        if not lookup() then
            return
        end

        local icon = Instance.new("ImageLabel")

        icon.Name = "Lucide"
        icon.BackgroundTransparency = 1
        icon.Active = false

        icon.ImageRectSize = Vector2.new(48,48)
        icon.Size = UDim2.fromOffset(16,16)

        icon.ImageColor3 = button.TextColor3

        icon.Parent = button

        -- Fallback si l'image ne charge pas

        local function fallback()

            local data = lookup()

            button.TextTransparency =
                data and data[4]
                and icon.IsLoaded
                and 1 or 0
        end

        -- Dynamic icons

        local function refresh()

            local data = lookup()

            icon.Visible = data ~= nil

            if data then

                local width = button.Size.X.Offset

                local left = data[4]
                    and (width-16)/2
                    or (width >= 150 and 14 or 6)

                icon.Position = UDim2.new(
                    0,left,
                    .5,-8
                )

                icon.ImageRectOffset = Vector2.new(
                    data[2],
                    data[3]
                )

                icon.Image =
                    "rbxassetid://"..data[1]
            end

            fallback()
        end

        icon:GetPropertyChangedSignal(
            "IsLoaded"
        ):Connect(fallback)

        button:GetPropertyChangedSignal(
            "Text"
        ):Connect(refresh)

        refresh()
    end

    -- APPLY ICONS

    for _, container in ipairs({
        main,
        editor,
        settings
    }) do

        for _, child in ipairs(
            container:GetChildren()
        ) do

            if child:IsA("TextButton") then
                decorate(child)
            end
        end
    end

    print("[Noxi] V3.1 loaded successfully.")
end
