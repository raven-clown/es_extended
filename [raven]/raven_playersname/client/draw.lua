NameDraw = {}

--@ Puts a label over a head. The style "game" is drawn with the bars and the text of the game. The other styles come from
--@ a page that draws all labels into one picture, and only when one changes, so a frame costs one sprite for each name

local OWN <const> = GetCurrentResourceName()
local DICT <const> = "raven_playersname"
local PICTURE <const> = "labels"
--@ The picture has 2 by 16 places of 512 by 128, drawn at half that size to stay sharp on large screens
local WIDTH <const>, HEIGHT <const> = 1024, 2048
local PLACE_W <const>, PLACE_H <const> = 256.0, 64.0
--@ How high one and two lines of the style "plain" stand in their place
local PAGE_TEXT <const> = { [0] = 0.0, 21.0, 36.0 }
--@ _DRAW_SPRITE_UV, from game build 1868 up
local DRAW_SPRITE_UV <const> = 0x95812F9B26074726
local TEXT_WIDTH_BEGIN <const>, TEXT_WIDTH_END <const> = 0x54CE8AC98E120CAB, 0x85F061DA64ED2F67
local START_MS <const> = 15000
local PX <const> = 1.0 / 1080.0

local look <const>, game <const> = Config.Look, Config.Game
local styled <const> = look.style ~= "game"
local ownFont <const> = type(game.font) == "table"
local page, ready, failed = nil, false, false
local ratio = 16 / 9
local font = nil
local onReady = nil

local function send(message)
    if page and ready then
        SendDuiMessage(page, json.encode(message))
    end
end

local function startPage()
    if page or failed then
        return
    end
    if GetGameBuildNumber() < 1868 then
        failed = true
        return
    end
    --@ The page asks for its settings first and says when it uses them, a label that came before that would get the wrong colors
    RegisterNUICallback("setup", function(_, answer)
        answer({
            style = look.style,
            bars = look.bars,
            barStyle = look.barStyle,
            separator = look.separator,
            colors = Config.Colors,
            armor = Config.ArmorColor,
        })
    end)
    RegisterNUICallback("ready", function(_, answer)
        ready, failed = true, false
        answer({})
        onReady()
    end)
    page = CreateDui(("https://cfx-nui-%s/html/index.html?resource=%s"):format(OWN, OWN), WIDTH, HEIGHT)
    CreateRuntimeTextureFromDuiHandle(CreateRuntimeTxd(DICT), PICTURE, GetDuiHandle(page))
    SetTimeout(START_MS, function()
        if not ready then
            failed = true
            print("[raven_playersname] The page did not start, every name uses the style \"game\"")
        end
    end)
end

--@ painted runs every time the page starts and shows nothing yet
function NameDraw.start(painted)
    onReady = painted
    if styled then
        startPage()
    end
end

function NameDraw.stop()
    if page then
        DestroyDui(page)
        page, ready = nil, false
    end
end

--@ The bars of a label for the style "game", ready to draw
---@return table? { tall, { height, value, r, g, b } }
local function barsOf(label, armorColor)
    local bars = { tall = game.frame }
    local function add(height, value, color)
        if value then
            local r, g, b = NameLabel.rgb(color)
            bars[#bars + 1] = { height = height, value = value, r = r, g = g, b = b }
            bars.tall = bars.tall + height + game.frame
        end
    end
    add(game.health, label.health, label.healthColor)
    add(game.armor, label.armor, armorColor)
    return #bars > 0 and bars or nil
end

--@ A label is new or changed. change is what NameSlots gave for it
function NameDraw.put(entry, change)
    if not change then
        return
    end
    local label = change.label
    entry.pieces = {}
    for i = 1, #label.lines do
        entry.pieces[i] = NameLabel.pieces(label.lines[i], look.separator)
    end
    entry.bars = barsOf(label, entry.armorColor)
    entry.paged = styled or not ownFont and not NameLabel.latin(label, look.separator)
    if not entry.paged then
        return
    end
    startPage()
    if not styled then
        --@ The game draws the bars
        label = { lines = label.lines, talking = label.talking }
    end
    send({ action = "label", place = change.place, serial = change.serial, label = label })
end

--@ Once for every look around, the player may have changed the size of the window
function NameDraw.measure()
    ratio = GetAspectRatio(false)
end

local function drawPage(entry, y, scale, alpha)
    local u, v = entry.place % 2 * 0.5, entry.place // 2 / 16.0
    local h = PLACE_H * scale * PX
    Citizen.InvokeNative(DRAW_SPRITE_UV, DICT, PICTURE, 0.0, y - h * 0.5, PLACE_W * scale * PX / ratio, h,
        u + 0.0, v + 0.0, u + 0.5, v + 0.0625, 0.0, 255, 255, 255, alpha)
end

local function gameFont()
    if not font then
        font = game.font
        if ownFont then
            RegisterFontFile(font.file)
            font = RegisterFontId(font.name)
        end
    end
    return font
end

--@ Measured once at size 1.0 for a shape of the window, the width grows with the size
local function width(piece)
    if piece.ratio ~= ratio then
        Citizen.InvokeNative(TEXT_WIDTH_BEGIN, "STRING")
        AddTextComponentSubstringPlayerName(piece.text)
        SetTextFont(gameFont())
        SetTextScale(0.0, 1.0)
        piece.width = Citizen.InvokeNative(TEXT_WIDTH_END, true, Citizen.ResultAsFloat())
        piece.ratio = ratio
    end
    return piece.width
end

local function drawPiece(piece, x, y, size, centre, alpha)
    if not piece.r then
        piece.r, piece.g, piece.b = NameLabel.rgb(piece.color)
    end
    SetTextFont(gameFont())
    SetTextScale(0.0, size)
    SetTextCentre(centre)
    SetTextOutline()
    SetTextColour(piece.r, piece.g, piece.b, alpha)
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(piece.text)
    EndTextCommandDisplayText(x, y)
end

local function drawLine(pieces, y, size, alpha)
    if #pieces == 1 then
        drawPiece(pieces[1], 0.0, y, size, true, alpha)
        return
    end
    local whole = 0.0
    for i = 1, #pieces do
        whole = whole + width(pieces[i]) * size
    end
    local x = -whole * 0.5
    for i = 1, #pieces do
        drawPiece(pieces[i], x, y, size, false, alpha)
        x = x + width(pieces[i]) * size
    end
end

--@ One black frame around both bars. Returns the height
local function drawBars(bars, bottom, scale, alpha)
    local px, py = scale * PX / ratio, scale * PX
    local parts = look.barStyle == "blocks" and 5 or 1
    local step = game.width / parts
    DrawRect(0.0, bottom - bars.tall * py * 0.5, (game.width + 2 * game.frame) * px, bars.tall * py, 0, 0, 0, alpha)
    local y = bottom - (bars.tall - game.frame) * py
    for i = 1, #bars do
        local bar = bars[i]
        local h = bar.height * py
        if game.empty > 0 and bar.value < 100 then
            DrawRect(0.0, y + h * 0.5, game.width * px, h, bar.r, bar.g, bar.b, math.floor(alpha * game.empty))
        end
        for part = 0, parts - 1 do
            local full = math.max(0.0, math.min(1.0, bar.value / 100.0 * parts - part)) * (step - (parts > 1 and 1.0 or 0.0))
            if full > 0.0 then
                DrawRect((part * step + (full - game.width) * 0.5) * px, y + h * 0.5, full * px, h, bar.r, bar.g, bar.b, alpha)
            end
        end
        y = y + h + game.frame * py
    end
    return bars.tall * py
end

local function drawGame(entry, scale, alpha)
    local y = 0.0
    local gap = game.gap * scale * PX
    local bars = entry.bars
    if bars and look.bars == "below" then
        y = y - drawBars(bars, y, scale, alpha) - gap
    end
    if entry.paged and not failed then
        --@ Until the page is there only the bars show, the game would write boxes
        if ready then
            drawPage(entry, y, scale, alpha)
        end
        y = y - PAGE_TEXT[#entry.label.lines] * scale * PX
    else
        local size = game.textScale * scale
        for i = #entry.pieces, 1, -1 do
            local own = i == 1 and size or size * 0.8
            y = y - GetRenderedCharacterHeight(own, gameFont()) * 1.3
            drawLine(entry.pieces[i], y, own, alpha)
        end
    end
    if bars and look.bars ~= "below" then
        drawBars(bars, y - (#entry.pieces > 0 and gap or 0.0), scale, alpha)
    end
end

--@ at is the head of the player, strength 0.0 to 1.0
function NameDraw.label(entry, at, scale, strength)
    local alpha = math.floor(255 * strength)
    if alpha <= 0 or styled and not ready and not failed then
        return
    end
    SetDrawOrigin(at.x, at.y, at.z + look.height, 0)
    if styled and ready then
        drawPage(entry, 0.0, scale, alpha)
    else
        drawGame(entry, scale, alpha)
    end
end

function NameDraw.done()
    ClearDrawOrigin()
end

AddEventHandler("onResourceStop", function(resource)
    if resource == OWN then
        NameDraw.stop()
    end
end)
