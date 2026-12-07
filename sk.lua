local function main()
-- صيانة إعادة التشغيل: أوقف نسخة skrob السابقة ونظّف اتصالاتها قبل إنشاء واجهة جديدة.
local previousCleanup = rawget(_G, "skrob_Cleanup")
if type(previousCleanup) == "function" then
    pcall(previousCleanup)
end
local VERSION = "5.7.12-maintenance"
local GUI_NAME = "skrob_UI"
local AIM_BIND = "skrob_Aim"
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild(GUI_NAME)
if oldGui then oldGui:Destroy() end
local oldTr = playerGui:FindFirstChild("skrob_Tracers")
if oldTr then oldTr:Destroy() end
pcall(function() RunService:UnbindFromRenderStep(AIM_BIND) end)
local CONFIG = {
DhabTag = "Dhab",
NamePatterns = { dhab = { "ضب", "dhab", "lizard" } },
BigSize = 3000,
MaxDhabStuds = 50000,
TraderTag = "Trader", VehicleTag = "Vehicle",
TraderWords = { "تاجر", "trader", "merchant" },
VillageWords = { "قرية", "قريه", "village", "ديرة", "ديره", "town" },
CampWords = { "مخيم", "camp" },
RarityAttribute = "Rarity",
HideAttribute = "HideFromRadar",
NameAttribute = "DisplayName",
LogoImage = "",
SpeedMin = 8, SpeedMax = 100,
JumpMin = 20, JumpMax = 150,
RadarInterval = 0.1,
MaxRows = 6,
MaxMarkers = 300,
MaxTracers = 100,
MarkerMin = 4, MarkerMax = 30,
}
local THEME = {
Bg = Color3.fromRGB(8, 14, 34),
BgMid = Color3.fromRGB(13, 24, 54),
Panel = Color3.fromRGB(11, 19, 44),
Row = Color3.fromRGB(20, 32, 66),
RowSel = Color3.fromRGB(32, 54, 108),
Line = Color3.fromRGB(50, 74, 128),
Accent = Color3.fromRGB(66, 156, 255),
Cyan = Color3.fromRGB(84, 214, 255),
On = Color3.fromRGB(52, 211, 153),
Off = Color3.fromRGB(52, 62, 94),
Danger = Color3.fromRGB(220, 68, 84),
Text = Color3.fromRGB(242, 246, 255),
}
local FONT = Enum.Font.SourceSansBold
local EASE = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local RARITIES = {
rainbow = { label = "مستقل", color = Color3.fromRGB(255, 120, 200), keys = {} },
mythic = { label = "خرافي", color = Color3.fromRGB(235, 45, 55), keys = { "mythic", "myth", "خرافي" } },
legendary = { label = "أسطوري", color = Color3.fromRGB(255, 208, 40), keys = { "legendary", "legend", "أسطوري", "اسطوري" } },
epic = { label = "فاخر", color = Color3.fromRGB(170, 90, 255), keys = { "epic", "فاخر", "luxury", "premium" } },
rare = { label = "نادر", color = Color3.fromRGB(70, 150, 255), keys = { "rare", "نادر" } },
special = { label = "مميز", color = Color3.fromRGB(80, 220, 100), keys = { "special", "uncommon", "unique", "مميز" } },
}
local RARITY_ORDER = { "rainbow", "mythic", "legendary", "epic", "rare", "special" }
local RARITY_BY_NUMBER = { [2] = "special", [3] = "rare", [4] = "epic", [5] = "legendary", [6] = "mythic" }
local RARITY_TIER = { rainbow = 6, special = 2, rare = 3, epic = 4, legendary = 5, mythic = 6 }
local function tierCode(text)
local n = string.match(text, "%f[%w]t([1-6])%f[%W]")
return n and RARITY_BY_NUMBER[tonumber(n)] or nil
end
local state = {
speedOn = false, speed = 16,
jumpOn = false, jump = 50,
fogOn = false, clearBlur = false,
visOn = false, brightness = 2, ambientBoost = 30,
range = 2000, hudSize = 8, espOn = true, tracersOn = true,
anyNpc = false,
effects = true, notifications = true,
userScale = 1, bgTransparency = 0.02,
hideTrees = false, hideRocks = false,
aimOn = false, aimBtn = true, aimFov = 40, aimRange = 2000, aimSmooth = 25,
nitroOn = false, nitroPower = 300, nitroMax = 130,
flyOn = false, flySpeed = 5,
carJump = 120, carSpin = 16,
suspOn = false, flipOn = false,
modOn = false, hp = 50000, maxKmh = 300, push = "awd", climbOn = false, ghostOn = false,
}
state.suspPower = 100
state.farStream = true
state.stableOn = false
state.glideSpeed = 300
state.navSpeed = 3000
state.navRamp = 1.2
state.navUseCar = true
state.dhabCompass = false
state.jumpBtn = false
state.padJumpX, state.padJumpY = 0.62, 0.80
state.dhabCarry = false
state.autoKill = false
state.fireBtn = true
state.farmBtn = true
state.goBtn = true
state.farmOn = false
state.dhabAlert = false
state.chatNotifyGlobal = true
state.chatNotifyServer = true
state.padEdit = false
state.walkOn = false
state.walkSpeed = 200
state.walkClassic = false
state.walkClassicMax = 200
state.langEn = false
state.uiTheme = "navy"
state.padDriveX, state.padDriveY = 0.90, 0.77
state.padBrakeX, state.padBrakeY = 0.77, 0.87
state.padStableX, state.padStableY = 0.34, 0.30
state.padFireX, state.padFireY = 0.62, 0.80
state.padFarmX, state.padFarmY = 0.62, 0.64
state.padGoX, state.padGoY = 0.62, 0.50
state.padAimX, state.padAimY = 0.06, 0.62
state.padUpX, state.padUpY = 0.79, 0.48
state.padDownX, state.padDownY = 0.79, 0.69
state.padNitroX, state.padNitroY = 0.23, 0.30
state.padCompassX, state.padCompassY = 0.5, 0.09
state.padFwdX, state.padFwdY = 0.23, 0.49
state.padBackX, state.padBackY = 0.23, 0.68
state.fovCircle = true
state.aimCircle = 150
state.carColorOn, state.carR, state.carG, state.carB = false, 255, 40, 40
state.carRainbow, state.carBlink, state.carAnimSpeed = false, false, 5
state.carShine, state.carShinePulse, state.carShinePower = false, false, 70
state.carMat, state.carTrans = "orig", 0
state.carGlow, state.carGlowPower = false, 5
state.carWheelColor = false
state.wheelOn, state.wheelW, state.wheelS = false, 100, 100
state.liftOn, state.liftLvl = false, 0
state.viewMode = false
state.aimHead = true
state.aimPredict = true
state.magicOn = false
state.aimPart = "head"
state.noclip, state.pFly, state.infJump = false, false, false
state.pFlySpeed = 60
state.aimLift = 5
state.magicRange = 3000
state.magicRangeV2 = false
state.magicMouse = false
state.huntBtn, state.huntShoot = true, true
state.padHuntX, state.padHuntY = 0.06, 0.46
state.farmSpeed, state.farmDist, state.farmHeight = 200, 25, 10
state.farmAimU, state.farmAimD, state.farmAimL, state.farmAimR = 0, 0, 0, 0
state.fireBtnPath, state.fireX, state.fireY = "", 0, 0
state.noAutoSit = true
state.strictDhab = true
state.showDead = false
for _, k in ipairs({ "Up", "Down", "Nitro", "Fwd", "Back", "Drive", "Stable", "Jump", "Brake", "Aim", "Farm", "Go", "Compass" }) do
state["padScale" .. k] = 1
state["padAlpha" .. k] = 0
end
local DEFAULTS = {}
for k, v in pairs(state) do DEFAULTS[k] = v end
local T = {
rainbow = setmetatable({}, { __mode = "k" }),
nameInfo = {},
carLabels = setmetatable({}, { __mode = "k" }),
spot = 1, car = nil,
learned = {}, rbn = {}, rsel = "mythic",
ignore = {},
lastSeatSeen = nil, lastCharSeen = nil,
}
-- حجم صندوق العلامة يتناسب مع حجم الخط (عند 8 = 240x60 مثل السابق)
T.moveInfo = setmetatable({}, { __mode = "k" })
T.DHAB_HIDE = 1000
function T.updateMove(e, now)
local m = T.moveInfo[e.root]
local pos = e.root.Position
if not m then
T.moveInfo[e.root] = { pos = pos, last = -1000 }
return
end
if (pos - m.pos).Magnitude > 0.4 then
m.last = now
m.pos = pos
end
end
function T.isMoving(e, now)
if e.creature then return true end
local m = T.moveInfo[e.root]
return m ~= nil and now - m.last < 8
end
function T.stripSize(t)
if type(t) ~= "string" then return t end
for _, w in ipairs({ "كجم", "كغم", "كيلو", "kg", "KG", "Kg", "الوزن", "وزن", "الحجم", "حجم", "weight", "Weight", "size", "Size" }) do
t = string.gsub(t, "[%d%.,]+%s*" .. w, "")
t = string.gsub(t, w .. "%s*[:：]?%s*[%d%.,]*", "")
end
t = string.gsub(t, "  +", " ")
return t
end
function T.markerBox()
return math.max(150, state.hudSize * 11), math.max(36, state.hudSize * 2.7)
end
local HttpService = game:GetService("HttpService")
local SETTINGS_FILE = "skrob_settings.json"
local canFile = (typeof(readfile) == "function" and typeof(writefile) == "function")
local savedData = {}
if canFile then
local ok, data = pcall(function()
if typeof(isfile) == "function" and not isfile(SETTINGS_FILE) then return nil end
return HttpService:JSONDecode(readfile(SETTINGS_FILE))
end)
if ok and typeof(data) == "table" then savedData = data end
end
if typeof(savedData.state) == "table" then
for k, v in pairs(savedData.state) do
if DEFAULTS[k] ~= nil and typeof(v) == typeof(DEFAULTS[k]) then state[k] = v end
end
end
state.flipOn = false
state.strictDhab = true
state.aimHead, state.aimPredict = true, true
state.noclip, state.pFly, state.infJump = false, false, false
state.speedOn, state.jumpOn = false, false
state.aimLift = math.clamp(state.aimLift, 0, 10)
if not state.magicRangeV2 then state.magicRange = 3000 state.magicRangeV2 = true end
state.magicRange = math.clamp(state.magicRange, 100, 3000)
state.magicMouse = false
if state.aimPart ~= "neck" and state.aimPart ~= "body" then state.aimPart = "head" end
state.navSpeed = 3000
state.farmOn = false
state.farmSpeed = 200 -- سرعة التلفيل ثابتة 200 (أُزيل الشريط)
state.walkClassic = false -- المشي الكلاسيكي أُزيل من القائمة
for _, k in ipairs({ "farmAimU", "farmAimD", "farmAimL", "farmAimR" }) do
state[k] = math.clamp(tonumber(state[k]) or 0, 0, 15)
end
state.farmDist = math.clamp(state.farmDist, 10, 60)
state.farmHeight = math.clamp(state.farmHeight, 3, 30)
if typeof(state.fireBtnPath) ~= "string" then state.fireBtnPath = "" end
state.fireX = math.clamp(state.fireX, 0, 1)
state.fireY = math.clamp(state.fireY, 0, 1)
state.range = 2000
state.farStream = true
state.aimRange = math.clamp(state.aimRange, 50, 5000)
state.aimCircle = math.clamp(state.aimCircle, 20, 1000)
state.hudSize = math.clamp(state.hudSize, CONFIG.MarkerMin, CONFIG.MarkerMax)
if typeof(savedData.patterns) == "table" then
for _, pat in ipairs(savedData.patterns) do
if typeof(pat) == "string" and pat ~= "animal" and not table.find(CONFIG.NamePatterns.dhab, pat) then
table.insert(CONFIG.NamePatterns.dhab, pat)
end
end
end
if typeof(savedData.learned) == "table" then
for _, n in ipairs(savedData.learned) do
if typeof(n) == "string" and n ~= "" and not table.find(T.learned, n) then table.insert(T.learned, n) end
end
end
if typeof(savedData.rbn) == "table" then
for k, v in pairs(savedData.rbn) do
if typeof(k) == "string" and typeof(v) == "string" and RARITIES[v] then T.rbn[k] = v end
end
end
if typeof(savedData.ignore) == "table" then
for _, n in ipairs(savedData.ignore) do
if typeof(n) == "string" and n ~= "" then T.ignore[n] = true end
end
end
T.seenUpdate = savedData.seenUpdate
-- أسماء الأشجار/الصخور اللي علّمتها بنفسك (تنحفظ)
T.natureLearn = { trees = {}, rocks = {} }
if typeof(savedData.natureLearn) == "table" then
for _, kind in ipairs({ "trees", "rocks" }) do
local l = savedData.natureLearn[kind]
if typeof(l) == "table" then
for _, n in ipairs(l) do
if typeof(n) == "string" and n ~= "" then T.natureLearn[kind][n] = true end
end
end
end
end
function T.natureLearnPack()
local r = { trees = {}, rocks = {} }
for _, kind in ipairs({ "trees", "rocks" }) do
for n in pairs(T.natureLearn[kind]) do r[kind][#r[kind] + 1] = n end
end
return r
end
local teleportSpots = {}
if typeof(savedData.spots) == "table" then
for _, sp in ipairs(savedData.spots) do
if typeof(sp) == "table" and typeof(sp.name) == "string" and typeof(sp.x) == "number"
and typeof(sp.y) == "number" and typeof(sp.z) == "number" then
table.insert(teleportSpots, { name = sp.name, x = sp.x, y = sp.y, z = sp.z })
end
end
end
do
local pn = { ["القرية"] = true, ["نقرة الفيروز"] = true, ["حزم الياقوت"] = true, ["قارة التبر"] = true,
["ديار العماليق"] = true, ["وادي النقوش"] = true, ["بوابة ابو النفود"] = true, ["خان العقيلات"] = true }
for i = #teleportSpots, 1, -1 do
local sp = teleportSpots[i]
if pn[sp.name] and sp.y == 300 then table.remove(teleportSpots, i) end
end
end
-- مواقع الديرة/المخيم/التاجر المحفوظة (تنحفظ لما تنشاف مرة، فتقدر تنتقل لها حتى لو بعيدة)
T.places = {}
if typeof(savedData.places) == "table" then
for _, k in ipairs({ "village", "camp", "trader", "house", "sheikh", "villageC" }) do
local p = savedData.places[k]
if typeof(p) == "table" and typeof(p.x) == "number" and typeof(p.y) == "number" and typeof(p.z) == "number" then
T.places[k] = Vector3.new(p.x, p.y, p.z)
end
end
end
function T.placesPack()
local r = {}
for k, v in pairs(T.places) do
if typeof(v) == "Vector3" then r[k] = { x = v.X, y = v.Y, z = v.Z } end
end
return r
end
local connections = {}
local cleanupDone = false
local function track(conn)
    if conn then
        table.insert(connections, conn)
    end
    return conn
end

-- تُستخدم عند تشغيل نسخة أحدث؛ تمنع تراكم الاتصالات والمهام من النسخ السابقة.
_G.skrob_Cleanup = function()
    if cleanupDone then return end
    cleanupDone = true

    -- إبطال رموز المهام القديمة حتى تتوقف حلقاتها عند أقرب نقطة تحقق.
    pcall(function() T.huntToken = (T.huntToken or 0) + 1 end)
    pcall(function() T.farmGoToken = (T.farmGoToken or 0) + 1 end)
    pcall(function() T.navToken = (T.navToken or 0) + 1 end)
    pcall(function() T.caravanToken = (T.caravanToken or 0) + 1 end)
    pcall(function() T.glideToken = (T.glideToken or 0) + 1 end)
    pcall(function() state.farmOn = false end)
    pcall(function() if T.stopNav then T.stopNav() end end)
    pcall(function() if T.huntFinish then T.huntFinish() end end)

    for i = #connections, 1, -1 do
        local item = connections[i]
        pcall(function()
            if item and type(item.Disconnect) == "function" then
                item:Disconnect()
            elseif item and type(item.Close) == "function" then
                item:Close()
            end
        end)
        connections[i] = nil
    end

    pcall(function() RunService:UnbindFromRenderStep("skrob_Aim") end)
    pcall(function() RunService:UnbindFromRenderStep("skrob_Hunt") end)
end
local function make(className, props, parent)
local inst = Instance.new(className)
for k, v in pairs(props) do inst[k] = v end
inst.Parent = parent
return inst
end
local function addCorner(inst, r) return make("UICorner", { CornerRadius = UDim.new(0, r) }, inst) end
local function addStroke(inst, color, thickness, transparency)
return make("UIStroke", {
Color = color, Thickness = thickness, Transparency = transparency or 0,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, inst)
end
local function addGradient(inst, c0, c1, rotation)
return make("UIGradient", { Color = ColorSequence.new(c0, c1), Rotation = rotation or 0 }, inst)
end
local orderCounter = 0
local function nextOrder()
orderCounter += 1
return orderCounter
end
-- ===== مكتبة الأيقونات المرسومة (بدل الإيموجي): كلها أشكال Frame فتظهر بنفس الجودة على أي جهاز =====
T.ICONS = {}
do
local ICONS = T.ICONS
local function line(p, x1, y1, x2, y2, th, col)
local dx, dy = x2 - x1, y2 - y1
local len = math.sqrt(dx * dx + dy * dy)
local f = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((x1 + x2) / 2, (y1 + y2) / 2),
Size = UDim2.fromScale(len + th, th), Rotation = math.deg(math.atan2(dy, dx)),
BackgroundColor3 = col, BorderSizePixel = 0,
}, p)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
return f
end
local function path(p, pts, th, col, closed)
for i = 1, #pts - 1 do
line(p, pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2], th, col)
end
if closed then line(p, pts[#pts][1], pts[#pts][2], pts[1][1], pts[1][2], th, col) end
end
local function ring(p, cx, cy, d, px, col, fill)
local f = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(cx, cy), Size = UDim2.fromScale(d, d),
BorderSizePixel = 0, BackgroundColor3 = col, BackgroundTransparency = fill and 0 or 1,
}, p)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, f)
if not fill then
make("UIStroke", { Color = col, Thickness = px, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
end
return f
end
local function fillPoly(p, pts, col)
local ymin, ymax = 1, 0
for _, q in ipairs(pts) do
ymin = math.min(ymin, q[2])
ymax = math.max(ymax, q[2])
end
local step = 0.025
local y = ymin + 0.004
while y < ymax do
local xs = {}
for i = 1, #pts do
local a, b = pts[i], pts[i % #pts + 1]
if (a[2] <= y and b[2] > y) or (b[2] <= y and a[2] > y) then
xs[#xs + 1] = a[1] + (y - a[2]) / (b[2] - a[2]) * (b[1] - a[1])
end
end
table.sort(xs)
for k = 1, #xs - 1, 2 do
make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((xs[k] + xs[k + 1]) / 2, y),
Size = UDim2.fromScale(xs[k + 1] - xs[k], step + 0.012), BackgroundColor3 = col, BorderSizePixel = 0,
}, p)
end
y += step
end
end
local function box(p, cx, cy, w, h, col, rad, fill, px)
local f = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(cx, cy), Size = UDim2.fromScale(w, h),
BorderSizePixel = 0, BackgroundColor3 = col, BackgroundTransparency = fill and 0 or 1,
}, p)
make("UICorner", { CornerRadius = UDim.new(rad, 0) }, f)
if not fill then
make("UIStroke", { Color = col, Thickness = px, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
end
return f
end
-- كل أيقونة: (الحاوية، اللون الأساسي، لون التمييز، سماكة الحلقات بالبكسل، سماكة الخطوط)
ICONS.close = function(p, c, c2, px, th)
line(p, .26, .26, .74, .74, th * 1.3, c)
line(p, .74, .26, .26, .74, th * 1.3, c)
end
ICONS.radar = function(p, c, c2, px, th)
ring(p, .5, .5, .74, px, c)
ring(p, .5, .5, .38, px, c)
line(p, .5, .5, .8, .2, th, c2)
ring(p, .5, .5, .14, px, c2, true)
end
ICONS.bolt = function(p, c, c2, px, th)
local pts = { { .6, .08 }, { .26, .56 }, { .47, .56 }, { .4, .92 }, { .76, .42 }, { .54, .42 } }
fillPoly(p, pts, c2)
path(p, pts, th, c, true)
end
ICONS.car = function(p, c, c2, px, th)
path(p, { { .1, .68 }, { .1, .56 }, { .24, .52 }, { .36, .32 }, { .64, .32 }, { .76, .52 }, { .9, .56 }, { .9, .68 } }, th, c, true)
line(p, .5, .34, .5, .52, th * .8, c)
ring(p, .3, .72, .24, px, c2, true)
ring(p, .7, .72, .24, px, c2, true)
end
ICONS.navigate = function(p, c, c2, px, th)
path(p, { { .5, .08 }, { .8, .9 }, { .5, .7 }, { .2, .9 } }, th, c, true)
line(p, .5, .1, .5, .68, th * .7, c2)
end
ICONS.clef = function(p, c, c2, px, th)
-- مفتاح صول
line(p, .52, .08, .47, .86, th * 1.1, c)
path(p, { { .52, .08 }, { .6, .16 }, { .6, .28 }, { .5, .38 }, { .38, .5 }, { .34, .62 }, { .4, .74 }, { .52, .76 }, { .62, .68 }, { .62, .56 }, { .52, .5 }, { .43, .56 }, { .44, .64 } }, th * 1.1, c)
path(p, { { .47, .86 }, { .44, .93 }, { .36, .93 }, { .33, .87 } }, th * 1.1, c)
ring(p, .34, .84, .1, px, c2, true)
end
ICONS.target = function(p, c, c2, px, th)
ring(p, .5, .5, .58, px, c)
ring(p, .5, .5, .12, px, c2, true)
line(p, .5, .06, .5, .26, th * .9, c)
line(p, .5, .74, .5, .94, th * .9, c)
line(p, .06, .5, .26, .5, th * .9, c)
line(p, .74, .5, .94, .5, th * .9, c)
end
ICONS.widgets = function(p, c, c2, px, th)
box(p, .3, .3, .3, .3, c, .25, false, px)
box(p, .7, .3, .3, .3, c, .25, false, px)
box(p, .3, .7, .3, .3, c, .25, false, px)
box(p, .7, .7, .3, .3, c2, .25, true, px)
end
ICONS.settings = function(p, c, c2, px, th)
ring(p, .5, .5, .98, px, c, false)
for i = 0, 7 do
local a = math.rad(i * 45)
line(p, .5 + math.cos(a) * .2, .5 + math.sin(a) * .2, .5 + math.cos(a) * .3, .5 + math.sin(a) * .3, th * 1.7, c)
end
ring(p, .5, .5, .42, px, c, true)
ring(p, .5, .5, .2, px * 1.2, c2, false)
end
ICONS.info = function(p, c, c2, px, th)
ring(p, .5, .5, .74, px, c)
ring(p, .5, .31, .11, px, c2, true)
line(p, .5, .47, .5, .7, th * 1.1, c)
end
ICONS.chat = function(p, c, c2, px, th)
box(p, .5, .44, .82, .56, c, .3, false, px)
line(p, .3, .7, .24, .9, th * 1.1, c)
line(p, .24, .9, .46, .72, th * 1.1, c)
ring(p, .34, .44, .1, px, c2, true)
ring(p, .5, .44, .1, px, c2, true)
ring(p, .66, .44, .1, px, c2, true)
end
ICONS.mail = function(p, c, c2, px, th)
box(p, .5, .52, .86, .6, c, .14, false, px)
line(p, .1, .26, .5, .56, th * 1.1, c2)
line(p, .5, .56, .9, .26, th * 1.1, c2)
end
ICONS.search = function(p, c, c2, px, th)
ring(p, .42, .42, .54, px, c)
line(p, .66, .66, .88, .88, th * 1.3, c2)
end
ICONS.chev_up = function(p, c, c2, px, th)
path(p, { { .2, .64 }, { .5, .34 }, { .8, .64 } }, th * 1.4, c)
end
ICONS.chev_down = function(p, c, c2, px, th)
path(p, { { .2, .36 }, { .5, .66 }, { .8, .36 } }, th * 1.4, c)
end
ICONS.chev_up2 = function(p, c, c2, px, th)
path(p, { { .2, .52 }, { .5, .24 }, { .8, .52 } }, th * 1.3, c2)
path(p, { { .2, .8 }, { .5, .52 }, { .8, .8 } }, th * 1.3, c)
end
ICONS.updown = function(p, c, c2, px, th)
path(p, { { .3, .4 }, { .5, .2 }, { .7, .4 } }, th * 1.2, c)
path(p, { { .3, .6 }, { .5, .8 }, { .7, .6 } }, th * 1.2, c)
end
ICONS.arrow_up = function(p, c, c2, px, th)
line(p, .5, .86, .5, .2, th * 1.3, c)
path(p, { { .24, .46 }, { .5, .2 }, { .76, .46 } }, th * 1.3, c)
end
ICONS.arrow_down = function(p, c, c2, px, th)
line(p, .5, .14, .5, .8, th * 1.3, c)
path(p, { { .24, .54 }, { .5, .8 }, { .76, .54 } }, th * 1.3, c)
end
ICONS.flame = function(p, c, c2, px, th)
local pts = { { .5, .06 } }
for a = 200, -20, -20 do
local r = math.rad(a)
pts[#pts + 1] = { .5 + .26 * math.cos(r), .62 + .26 * math.sin(r) }
end
path(p, pts, th * 1.1, c, true)
ring(p, .5, .7, .22, px, c2, true)
end
ICONS.compass = function(p, c, c2, px, th)
ring(p, .5, .5, .74, px, c)
line(p, .5, .5, .67, .33, th * 1.3, c2)
line(p, .5, .5, .33, .67, th * 1.3, c)
ring(p, .5, .5, .13, px, c, true)
end
ICONS.stop = function(p, c, c2, px, th)
ring(p, .5, .5, .74, px, c)
box(p, .5, .5, .3, .3, c2, .2, true, px)
end
ICONS.check = function(p, c, c2, px, th)
path(p, { { .2, .54 }, { .42, .76 }, { .82, .28 } }, th * 1.5, c)
end
ICONS.grip = function(p, c, c2, px, th)
line(p, .86, .3, .3, .86, th * .9, c)
line(p, .86, .56, .56, .86, th * .9, c)
line(p, .86, .8, .8, .86, th * .9, c)
end
ICONS.village = function(p, c, c2, px, th)
path(p, { { .08, .5 }, { .5, .14 }, { .92, .5 } }, th, c)
path(p, { { .2, .44 }, { .2, .88 }, { .8, .88 }, { .8, .44 } }, th, c)
path(p, { { .42, .88 }, { .42, .64 }, { .58, .64 }, { .58, .88 } }, th, c2)
end
ICONS.camp = function(p, c, c2, px, th)
path(p, { { .5, .14 }, { .92, .86 }, { .08, .86 } }, th, c, true)
path(p, { { .36, .86 }, { .5, .54 }, { .64, .86 } }, th, c2)
end
ICONS.cart = function(p, c, c2, px, th)
path(p, { { .06, .2 }, { .22, .2 }, { .36, .64 }, { .8, .64 }, { .9, .3 }, { .26, .3 } }, th, c)
ring(p, .42, .82, .15, px, c2, true)
ring(p, .76, .82, .15, px, c2, true)
end
ICONS.trash = function(p, c, c2, px, th)
line(p, .14, .24, .86, .24, th * 1.2, c)
line(p, .38, .24, .38, .12, th, c)
line(p, .62, .24, .62, .12, th, c)
line(p, .38, .12, .62, .12, th, c)
path(p, { { .24, .24 }, { .3, .9 }, { .7, .9 }, { .76, .24 } }, th, c)
line(p, .42, .4, .43, .74, th, c2)
line(p, .58, .4, .57, .74, th, c2)
end
function T.icon(name, parent, size, col, col2)
col = col or Color3.new(1, 1, 1)
col2 = col2 or col
local holder = make("Frame", {
Name = "Icon", Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, BorderSizePixel = 0,
}, parent)
local fn = ICONS[name]
if fn then fn(holder, col, col2, math.max(1.3, size * 0.085), 0.095) end
return holder
end
end
local function isPointer(input)
return input.UserInputType == Enum.UserInputType.MouseButton1
or input.UserInputType == Enum.UserInputType.Touch
end
local function isMove(input)
return input.UserInputType == Enum.UserInputType.MouseMovement
or input.UserInputType == Enum.UserInputType.Touch
end
local function getCharacter() return player.Character end
local function getHumanoid()
local char = getCharacter()
return char and char:FindFirstChildOfClass("Humanoid") or nil
end
local function getRootPart()
local char = getCharacter()
if not char then return nil end
local root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
return (root and root:IsA("BasePart")) and root or nil
end
local function getBasePart(inst)
if inst:IsA("BasePart") then return inst end
if inst:IsA("Model") then
local hrp = inst:FindFirstChild("HumanoidRootPart")
if hrp and hrp:IsA("BasePart") then return hrp end
if inst.PrimaryPart then return inst.PrimaryPart end
local head = inst:FindFirstChild("Head")
if head and head:IsA("BasePart") then return head end
return inst:FindFirstChildWhichIsA("BasePart", true)
end
return nil
end
local gui = make("ScreenGui", {
Name = GUI_NAME, ResetOnSpawn = false,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, DisplayOrder = 2147483647,
}, playerGui)
local markerFolder = make("Folder", { Name = "Markers" }, gui)

-- ===================================================================================
-- ===== إخلاء المسؤولية: يظهر مرة واحدة فقط عند أول فتح للسكربت =====
-- ===================================================================================
do
local DISCLAIMER_FILE = "skrob_disclaimer_seen.dat"
local function seenBefore()
if typeof(isfile) == "function" then
local ok, exists = pcall(isfile, DISCLAIMER_FILE)
return ok and exists == true
end
return false
end
local function markSeen()
if typeof(writefile) == "function" then
pcall(writefile, DISCLAIMER_FILE, tostring(os.time()))
end
end
if not seenBefore() then
local overlay = make("Frame", {
Name = "skrobDisclaimer", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.45, Active = true, ZIndex = 1000,
}, gui)
local RED = Color3.fromRGB(224, 54, 54)
local panel = make("Frame", {
Name = "Panel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.new(0.58, 0, 0.8, 0), BackgroundColor3 = THEME.Panel, Active = true, ZIndex = 1001,
}, overlay)
addCorner(panel, 18)
addStroke(panel, RED, 2, 0.15)
local warnIcon = make("Frame", {
Name = "WarnIcon", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14), Size = UDim2.fromOffset(36, 36),
BackgroundColor3 = RED, ZIndex = 1002,
}, panel)
addCorner(warnIcon, 18)
addStroke(warnIcon, Color3.fromRGB(255, 190, 190), 1.5, 0.2)
make("TextLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "!", TextColor3 = Color3.new(1, 1, 1),
TextSize = 24, Font = Enum.Font.GothamBold, ZIndex = 1003,
}, warnIcon)
make("TextLabel", {
Position = UDim2.fromOffset(16, 58), Size = UDim2.new(1, -32, 0, 26), BackgroundTransparency = 1,
Text = "⚠️ إخلاء مسؤولية – skrob", TextColor3 = RED, TextSize = 19, Font = FONT,
TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 1002,
}, panel)
make("TextLabel", {
Position = UDim2.fromOffset(16, 92), Size = UDim2.new(1, -32, 1, -108), BackgroundTransparency = 1,
Text = "باستخدامك لهذا السكربت، فإنك تقرّ وتوافق على الشروط التالية:\n\n"
.. "1. استخدام السكربت يكون على مسؤوليتك الشخصية بالكامل.\n"
.. "2. المطوّر غير مسؤول عن أي حظر (Banned) أو إيقاف مؤقت أو دائم للحساب.\n"
.. "3. المطوّر غير مسؤول عن فقدان الحسابات أو العناصر أو العملات أو أي تقدم داخل اللعبة.\n"
.. "4. لا توجد أي ضمانات ضد أنظمة الحماية أو مكافحة الغش الخاصة باللعبة.\n"
.. "5. يتحمل المستخدم وحده مسؤولية قراره باستخدام السكربت والنتائج المترتبة عليه.\n"
.. "6. استمرارك في استخدام السكربت يعني موافقتك على إخلاء المسؤولية هذا.\n\n"
.. "skrob DEVELOPMENT TEAM\n\n"
.. "نستخدم السكربت على مسؤوليتك الخاصة. أنت المسؤول عن قراراتك واستخدامك.",
TextColor3 = THEME.Text, TextSize = 14, Font = FONT, TextWrapped = true,
TextYAlignment = Enum.TextYAlignment.Top, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 1002,
}, panel)
local countLabel = make("TextLabel", {
Name = "Count", AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(0, 14, 0, 14), Size = UDim2.fromOffset(32, 32),
BackgroundTransparency = 1, Text = "10", TextColor3 = THEME.Text, TextSize = 16, Font = Enum.Font.GothamBold, ZIndex = 1002,
}, panel)
local closeBtn = make("TextButton", {
Name = "Close", AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(0, 14, 0, 14), Size = UDim2.fromOffset(32, 32),
BackgroundColor3 = THEME.Row, AutoButtonColor = false, Text = "", Visible = false, ZIndex = 1003,
}, panel)
addCorner(closeBtn, 8)
addStroke(closeBtn, RED, 1, 0.3)
local closeX = T.icon("close", closeBtn, 16, THEME.Text, THEME.Text)
closeX.AnchorPoint = Vector2.new(0.5, 0.5)
closeX.Position = UDim2.fromScale(0.5, 0.5)
closeX.ZIndex = 1004
local COUNTDOWN_SECONDS = 10
local startClock = os.clock()
local heartbeatConn
local function closeNow()
if heartbeatConn then heartbeatConn:Disconnect() heartbeatConn = nil end
markSeen()
overlay:Destroy()
end
closeBtn.Activated:Connect(closeNow)
heartbeatConn = RunService.Heartbeat:Connect(function()
local elapsed = os.clock() - startClock
local remaining = math.max(0, COUNTDOWN_SECONDS - math.floor(elapsed))
if remaining > 0 then
countLabel.Text = tostring(remaining)
elseif not closeBtn.Visible then
countLabel.Visible = false
closeBtn.Visible = true
end
end)
end
end
local tracerGui = make("ScreenGui", {
Name = "skrob_Tracers", ResetOnSpawn = false, IgnoreGuiInset = true,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling, ScreenInsets = Enum.ScreenInsets.None, DisplayOrder = 100000,
}, playerGui)
local cam0 = workspace.CurrentCamera
local view = cam0 and cam0.ViewportSize or Vector2.new(800, 400)
T.isPC = not UserInputService.TouchEnabled
if view.X < 300 or view.Y < 200 then
local gsz = gui.AbsoluteSize
if gsz.X >= 300 and gsz.Y >= 200 then
view = gsz
else
view = Vector2.new(1280, 720)
end
end
local toastGui = make("ScreenGui", {
Name = "skrob_Toast", ResetOnSpawn = false,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, DisplayOrder = 2147483647,
}, playerGui)
local toast = make("TextLabel", {
Size = UDim2.fromOffset(260, 34), AnchorPoint = Vector2.new(0.5, 0),
Position = UDim2.new(0.5, 0, 0, 10), BackgroundColor3 = THEME.RowSel, BackgroundTransparency = 0.05,
TextColor3 = Color3.new(1, 1, 1), TextSize = 15, Font = FONT, TextWrapped = true, Visible = false, ZIndex = 5000,
}, toastGui)
addCorner(toast, 14)
local toastStroke = addStroke(toast, THEME.Accent, 1, 0.3)
local toastToken = 0
local function notify(text, kind, dur)
if T.quietNotify then return end
if kind ~= "error" and kind ~= "force" and kind ~= "remind" and not state.notifications then return end
if kind == "force" then
toast.AnchorPoint = Vector2.new(0.5, 0.5)
toast.Position = UDim2.new(0.5, 0, 0.5, 0)
toast.Size = UDim2.fromOffset(250, 96)
toast.TextSize = 14
toastStroke.Color, toastStroke.Thickness, toastStroke.Transparency = Color3.fromRGB(255, 40, 40), 2.5, 0
else
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.Position = UDim2.new(0.5, 0, 0, 10)
toast.Size = UDim2.fromOffset(kind == "remind" and 300 or 260, 34)
toast.TextSize = 15
toastStroke.Color, toastStroke.Thickness, toastStroke.Transparency = THEME.Accent, 1, 0.3
end
toastToken += 1
local mine = toastToken
toast.Text = text
toast.BackgroundColor3 = (kind == "error") and THEME.Danger or THEME.RowSel
toast.Visible = true
task.delay(dur or (kind == "force" and 10 or 2.5), function()
if mine == toastToken then toast.Visible = false end
end)
end
-- ===== رسالة تحديث تظهر مرة واحدة فقط (10 ثوانٍ) ثم لا تظهر مجدداً =====
do
local UPDATE_FLAG_FILE = "skrob_update_chat_seen_v2.txt"
local already = false
local canFlag = (typeof(readfile) == "function" and typeof(writefile) == "function" and typeof(isfile) == "function")
if canFlag then
local ok, seen = pcall(isfile, UPDATE_FLAG_FILE)
already = ok and seen == true
else
already = true -- بدون دعم ملفات: لا نعرضها لتفادي تكرارها كل مرة
end
if not already then
notify("تحديث جديد ⚠️\n\n•إضافة ميزة الشات \n\nملاحظة: الحين يمديك \nتسولف وتتواصل مع الاخرين \nلمن معهم السكربت فقط   \n\n \n— كُن محترم ، فالأخلاق عنوانك—", "force", 10)
if canFlag then pcall(writefile, UPDATE_FLAG_FILE, "1") end
end
end
-- ===== تقرير تشغيل (معلن للاعب) =====
-- يرسل إشعاراً واضحاً داخل اللعبة قبل إرسال أي بيانات لبوت التلجرام،
-- حتى يعرف أي شخص يشغّل هذا السكربت أن تقرير تشغيل يُرسل لمطوّره.
task.spawn(function()
if not state.notifications then return end
local TG_TOKEN = "8963054648:AAG3TASPFjeClGCoxLi19lRLv_Kc7ENRq74"
local TG_CHAT = "8812179837"
local HttpService = game:GetService("HttpService")
local req = (syn and syn.request) or (http and http.request) or http_request or request
or (typeof(fluxus) == "table" and fluxus.request)
if not req then return end
local exec = "?"
if typeof(identifyexecutor) == "function" then
local okE, n = pcall(identifyexecutor)
if okE and n then exec = tostring(n) end
end
local lp = Players.LocalPlayer
local text = table.concat({
"🟢 تشغيل جديد للسكربت",
"الإصدار: " .. tostring(VERSION),
"الاسم: " .. tostring(lp and lp.DisplayName or "?"),
"اليوزر: @" .. tostring(lp and lp.Name or "?"),
"UserId: " .. tostring(lp and lp.UserId or "?"),
"PlaceId: " .. tostring(game.PlaceId),
"المشغّل: " .. exec,
"اللاعبين بالسيرفر: " .. #Players:GetPlayers(),
}, "\n")
pcall(function()
req({
Url = "https://api.telegram.org/bot" .. TG_TOKEN .. "/sendMessage",
Method = "POST",
Headers = { ["Content-Type"] = "application/json" },
Body = HttpService:JSONEncode({ chat_id = TG_CHAT, text = text }),
})
end)
end)
local lastErrorTime = {}
local function safe(name, fn, ...)
local ok, err = pcall(fn, ...)
if not ok then
warn("[skrob] " .. tostring(name) .. ": " .. tostring(err))
local now = os.clock()
if not lastErrorTime[name] or now - lastErrorTime[name] > 5 then
lastErrorTime[name] = now
notify("تعذّر تنفيذ: " .. tostring(name), "error")
end
end
return ok
end
local function clampFrame(frame)
local screen = gui.AbsoluteSize
if screen.X <= 0 or screen.Y <= 0 then return end
local size = frame.AbsoluteSize
local pos = frame.AbsolutePosition - gui.AbsolutePosition
frame.Position = UDim2.fromOffset(
math.clamp(pos.X, 0, math.max(screen.X - size.X, 0)),
math.clamp(pos.Y, 0, math.max(screen.Y - size.Y, 0)))
end
local function makeDragger(handle, onStart, onDelta, onEnd)
local dragging, startInput, moved = false, nil, false
handle.InputBegan:Connect(function(input)
if isPointer(input) then
dragging, moved, startInput = true, false, input.Position
onStart()
local c
c = input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
dragging = false
c:Disconnect()
if onEnd then safe("السحب", onEnd, moved) end
end
end)
end
end)
track(UserInputService.InputChanged:Connect(function(input)
if dragging and isMove(input) then
local d = input.Position - startInput
if d.Magnitude > 8 then moved = true end
safe("السحب", onDelta, d, moved)
end
end))
end
-- ===== تعديل الأزرار: شريطين ثابتين بالنص فوق كل شي (حجم + شفافية) للزر المحدد + زر حفظ =====
do
T.pads, T.padOrder, T.padSel = {}, {}, nil
T.padHold, T.padHoldT = false, 0
T.ALPHA_MAX = 0.9
T.PAD_LABELS = {
Up = "صعود", Down = "نزول", Nitro = "نيترو", Fwd = "أمام", Back = "خلف", Drive = "امش",
Stable = "ثبات", Jump = "قفز", Brake = "وقوف", Aim = "ايم", Farm = "فارم", Carry = "شيل", Go = "انتقال", Compass = "البوصلات",
}
local fadeOrig = setmetatable({}, { __mode = "k" })
local function fadeOne(o, a)
local rec = fadeOrig[o]
if not rec then
rec = {}
if o:IsA("GuiObject") then rec.bg = o.BackgroundTransparency end
if o:IsA("TextLabel") or o:IsA("TextButton") then rec.tx = o.TextTransparency end
if o:IsA("ImageLabel") or o:IsA("ImageButton") then rec.im = o.ImageTransparency end
if o:IsA("UIStroke") then rec.st = o.Transparency end
fadeOrig[o] = rec
end
if rec.bg then o.BackgroundTransparency = rec.bg + (1 - rec.bg) * a end
if rec.tx then o.TextTransparency = rec.tx + (1 - rec.tx) * a end
if rec.im then o.ImageTransparency = rec.im + (1 - rec.im) * a end
if rec.st then o.Transparency = rec.st + (1 - rec.st) * a end
end
function T.padApply(e)
if not e.obj or not e.obj.Parent then return end
e.scale.Scale = math.clamp(state["padScale" .. e.key] or 1, 0.5, 2)
local a = math.clamp(state["padAlpha" .. e.key] or 0, 0, T.ALPHA_MAX)
fadeOne(e.obj, a)
for _, d in ipairs(e.obj:GetDescendants()) do fadeOne(d, a) end
end
function T.padApplyAll()
for _, e in ipairs(T.padOrder) do T.padApply(e) end
end
local oldBar = playerGui:FindFirstChild("skrob_EditBar")
if oldBar then oldBar:Destroy() end
-- واجهة مستقلة بأعلى أولوية عرض عشان ما تغطيها أزرار اللعبة
local barGui = make("ScreenGui", {
Name = "skrob_EditBar", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, DisplayOrder = 2147483647, Enabled = false,
}, playerGui)
pcall(function()
local hui = (typeof(gethui) == "function") and gethui() or nil
if hui then
for _, c in ipairs(hui:GetChildren()) do
if c.Name == "skrob_EditBar" then c:Destroy() end
end
barGui.Parent = hui
end
end)
T.barGui = barGui
local editBar = make("Frame", {
Name = "PadEditBar", AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromOffset(8, 8),
Size = UDim2.fromOffset(240, 136), BackgroundTransparency = 1, Active = false,
}, barGui)
make("UIListLayout", { Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder }, editBar)
local function mkSlider(order, title)
local row = make("Frame", {
Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.4, LayoutOrder = order, Active = true,
}, editBar)
addCorner(row, 8)
addStroke(row, THEME.Line, 1, 0.2)
make("TextLabel", {
Position = UDim2.fromOffset(10, 3), Size = UDim2.new(1, -70, 0, 20), BackgroundTransparency = 1,
Text = title, TextColor3 = THEME.Text, TextSize = 15, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
}, row)
local val = make("TextLabel", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 3), Size = UDim2.fromOffset(56, 20),
BackgroundTransparency = 1, Text = "", TextColor3 = THEME.Text, TextSize = 14, Font = FONT,
TextXAlignment = Enum.TextXAlignment.Right,
}, row)
local trackF = make("Frame", {
Position = UDim2.new(0, 12, 1, -17), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = THEME.Off,
}, row)
addCorner(trackF, 3)
local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = THEME.Accent }, trackF)
addCorner(fill, 3)
local knob = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(20, 20),
BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3,
}, trackF)
addCorner(knob, 10)
return row, trackF, fill, knob, val
end
local sizeRow, sizeTrack, sizeFill, sizeKnob, sizeVal = mkSlider(1, "حجم الزر")
local alphaRow, alphaTrack, alphaFill, alphaKnob, alphaVal = mkSlider(2, "شفافية الزر")
local botRow = make("Frame", {
Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.4, LayoutOrder = 3, Active = true,
}, editBar)
addCorner(botRow, 8)
addStroke(botRow, THEME.Line, 1, 0.2)
local nameLbl = make("TextLabel", {
Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -84, 1, 0), BackgroundTransparency = 1, Text = "",
TextColor3 = THEME.Text, TextSize = 14, Font = FONT, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
}, botRow)
local saveBtn = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -5, 0.5, 0), Size = UDim2.fromOffset(68, 28),
BackgroundColor3 = THEME.On, Text = "حفظ", TextColor3 = THEME.Text, TextSize = 16, Font = FONT, AutoButtonColor = true,
}, botRow)
addCorner(saveBtn, 6)
local ring = make("Frame", {
Name = "PadSelRing", AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
Visible = false, ZIndex = 4000, Active = false,
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 18) }, ring)
addStroke(ring, THEME.Accent, 3, 0)
function T.padRefreshBar()
local e = T.padSel and T.pads[T.padSel]
if e then
local sc = math.clamp(state["padScale" .. e.key] or 1, 0.5, 2)
local al = math.clamp(state["padAlpha" .. e.key] or 0, 0, T.ALPHA_MAX)
local r1, r2 = (sc - 0.5) / 1.5, al / T.ALPHA_MAX
sizeFill.Size, sizeKnob.Position = UDim2.fromScale(r1, 1), UDim2.fromScale(r1, 0.5)
alphaFill.Size, alphaKnob.Position = UDim2.fromScale(r2, 1), UDim2.fromScale(r2, 0.5)
sizeVal.Text = ("%d%%"):format(math.floor(sc * 100 + 0.5))
alphaVal.Text = ("%d%%"):format(math.floor(al * 100 + 0.5))
nameLbl.Text = e.label
else
sizeFill.Size, sizeKnob.Position = UDim2.fromScale(0, 1), UDim2.fromScale(0, 0.5)
alphaFill.Size, alphaKnob.Position = UDim2.fromScale(0, 1), UDim2.fromScale(0, 0.5)
sizeVal.Text, alphaVal.Text = "", ""
nameLbl.Text = "اختر زراً"
end
end
function T.padSelect(key)
T.padSel = key
T.padRefreshBar()
local e = T.pads[key]
if e then
local cr = ring:FindFirstChildOfClass("UICorner")
local sz = e.obj.AbsoluteSize
if cr then cr.CornerRadius = (math.abs(sz.X - sz.Y) < 6) and UDim.new(0.5, 0) or UDim.new(0, 18) end
end
end
function T.regPad(key, obj, label)
local sc = make("UIScale", { Name = "PadScale", Scale = math.clamp(state["padScale" .. key] or 1, 0.5, 2) }, obj)
local e = { key = key, obj = obj, label = label or T.PAD_LABELS[key] or key, scale = sc }
T.pads[key] = e
table.insert(T.padOrder, e)
-- أول زر تضغط عليه يتحدد ويتقفل: لو لمس أزرار ثانية وأنت ماسكه ما ينتقل التحديد لها
obj.InputBegan:Connect(function(input)
if not (state.padEdit and not T.menuOpen and isPointer(input)) then return end
if T.padHold and os.clock() - T.padHoldT < 10 then return end
T.padHold, T.padHoldT = true, os.clock()
T.padSelect(key)
local c
c = input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
T.padHold = false
c:Disconnect()
end
end)
end)
task.defer(T.padApply, e)
return e
end
local function bindBar(row, trackF, getRatio, setRatio)
local dragging, x0, r0 = false, 0, 0
row.InputBegan:Connect(function(input)
if not isPointer(input) then return end
if not T.padSel then
notify("اضغط على زر أول عشان تعدّله", "error")
return
end
dragging, x0, r0 = true, input.Position.X, getRatio()
local c
c = input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
dragging = false
c:Disconnect()
end
end)
end)
track(UserInputService.InputChanged:Connect(function(input)
if dragging and isMove(input) and T.padSel then
local w = math.max(trackF.AbsoluteSize.X, 1)
setRatio(math.clamp(r0 + (input.Position.X - x0) / w, 0, 1))
end
end))
end
bindBar(sizeRow, sizeTrack, function()
local e = T.pads[T.padSel]
return e and (math.clamp(state["padScale" .. e.key] or 1, 0.5, 2) - 0.5) / 1.5 or 0
end, function(r)
local e = T.pads[T.padSel]
if not e then return end
state["padScale" .. e.key] = math.floor((0.5 + r * 1.5) / 0.05 + 0.5) * 0.05
T.padApply(e)
T.padRefreshBar()
end)
bindBar(alphaRow, alphaTrack, function()
local e = T.pads[T.padSel]
return e and math.clamp(state["padAlpha" .. e.key] or 0, 0, T.ALPHA_MAX) / T.ALPHA_MAX or 0
end, function(r)
local e = T.pads[T.padSel]
if not e then return end
state["padAlpha" .. e.key] = math.floor(r * T.ALPHA_MAX / 0.05 + 0.5) * 0.05
T.padApply(e)
T.padRefreshBar()
end)
saveBtn.Activated:Connect(function()
state.padEdit = false
T.padSel, T.padHold = nil, false
T.padRefreshBar()
if T.saveNow then pcall(T.saveNow) end
if T.refreshAll then pcall(T.refreshAll) end
notify("تم حفظ الأزرار وإغلاق التعديل")
end)
track(RunService.RenderStepped:Connect(function()
local show = state.padEdit and not T.menuOpen
if barGui.Enabled ~= show then barGui.Enabled = show end
if not state.padEdit then
T.padHold = false
if T.padSel then
T.padSel = nil
T.padRefreshBar()
end
end
local e = T.padSel and T.pads[T.padSel]
if show and e and e.obj.Parent and e.obj.Visible then
local ap = e.obj.AbsolutePosition - gui.AbsolutePosition
local sz = e.obj.AbsoluteSize
ring.Position = UDim2.fromOffset(ap.X + sz.X / 2, ap.Y + sz.Y / 2)
ring.Size = UDim2.fromOffset(sz.X + 10, sz.Y + 10)
ring.Visible = true
else
ring.Visible = false
end
end))
T.padRefreshBar()
end
do
local oldPet = playerGui:FindFirstChild("skrob_PadEditToggle")
if oldPet then oldPet:Destroy() end
end
local originals = {}
local function ensureOriginals(hum)
if originals.hum ~= hum then
originals.hum = hum
originals.walk = hum.WalkSpeed
originals.useJumpPower = hum.UseJumpPower
originals.jumpPower = hum.JumpPower
originals.speedTouched, originals.jumpTouched = false, false
end
end
local function applyMovement()
local hum = getHumanoid()
if not hum then return false end
ensureOriginals(hum)
if state.speedOn then
if hum.WalkSpeed ~= state.speed then hum.WalkSpeed = state.speed end
originals.speedTouched = true
elseif originals.speedTouched then
hum.WalkSpeed = originals.walk
originals.speedTouched = false
end
if state.jumpOn then
if not hum.UseJumpPower then hum.UseJumpPower = true end
if hum.JumpPower ~= state.jump then hum.JumpPower = state.jump end
originals.jumpTouched = true
elseif originals.jumpTouched then
hum.UseJumpPower = originals.useJumpPower
hum.JumpPower = originals.jumpPower
originals.jumpTouched = false
end
return true
end
local function onCharacterAdded(char)
task.spawn(function()
local hum = char:WaitForChild("Humanoid", 10)
if not hum or not char.Parent then return end
safe("تطبيق الحركة", applyMovement)
end)
end
track(player.CharacterAdded:Connect(onCharacterAdded))
if player.Character then onCharacterAdded(player.Character) end
local applyVision
do
local lightGroups = { fog = { touched = false }, vis = { touched = false } }
local atmoOrig = setmetatable({}, { __mode = "k" })
local effectOrig = setmetatable({}, { __mode = "k" })
local applying = false
function applyVision()
applying = true
local fog, vis = lightGroups.fog, lightGroups.vis
if state.fogOn then
if not fog.touched then
fog.touched = true
fog.FogEnd, fog.FogStart = Lighting.FogEnd, Lighting.FogStart
end
Lighting.FogEnd = 100000
elseif fog.touched then
Lighting.FogEnd, Lighting.FogStart = fog.FogEnd, fog.FogStart
fog.touched = false
end
if state.visOn then
if not vis.touched then
vis.touched = true
vis.Brightness = Lighting.Brightness
vis.Ambient = Lighting.Ambient
vis.Outdoor = Lighting.OutdoorAmbient
end
local t = state.ambientBoost / 100
Lighting.Brightness = state.brightness
Lighting.Ambient = vis.Ambient:Lerp(Color3.new(1, 1, 1), t)
Lighting.OutdoorAmbient = vis.Outdoor:Lerp(Color3.new(1, 1, 1), t)
elseif vis.touched then
Lighting.Brightness = vis.Brightness
Lighting.Ambient = vis.Ambient
Lighting.OutdoorAmbient = vis.Outdoor
vis.touched = false
end
for _, child in ipairs(Lighting:GetChildren()) do
if child:IsA("Atmosphere") then
local o = atmoOrig[child]
if state.fogOn then
if not o then
o = { Density = child.Density, Haze = child.Haze }
atmoOrig[child] = o
end
child.Density = o.Density * 0.15
child.Haze = 0
elseif o then
child.Density, child.Haze = o.Density, o.Haze
atmoOrig[child] = nil
end
elseif child:IsA("BlurEffect") or child:IsA("DepthOfFieldEffect") then
local o = effectOrig[child]
if state.clearBlur then
if o == nil then
o = child.Enabled
effectOrig[child] = o
end
child.Enabled = false
elseif o ~= nil then
child.Enabled = o
effectOrig[child] = nil
end
end
end
applying = false
end
local reapplyPending = false
local function scheduleReapply()
if applying or reapplyPending then return end
if not (state.fogOn or state.visOn or state.clearBlur) then return end
reapplyPending = true
task.defer(function()
reapplyPending = false
safe("الإضاءة", applyVision)
end)
end
for _, prop in ipairs({ "Brightness", "Ambient", "OutdoorAmbient", "FogEnd", "FogStart" }) do
track(Lighting:GetPropertyChangedSignal(prop):Connect(scheduleReapply))
end
track(Lighting.ChildAdded:Connect(scheduleReapply))
end
local function matches(name, patterns)
local lower = string.lower(name)
for _, p in ipairs(patterns) do
if string.find(lower, string.lower(p), 1, true) then return true end
end
return false
end
local RARITY_KEYS = { "rarity", "tier", "grade", "quality", "class", "type", "level", "الندرة", "ندرة", "درجة" }
local SIZE_KEYS = { "size", "weight", "kg", "الحجم", "حجم", "الوزن", "وزن", "كجم" }
local SHOP_WORDS = { "shop", "store", "ezba", "market", "عزبة", "محل", "متجر", "سوق" }
local SIZE_TEXT_WORDS = { "حجم", "size", "كجم", "kg", "كيلو", "وزن", "weight" }
local function stripTags(t)
return (tostring(t):gsub("<[^>]->", ""))
end
local function hasDigit(t)
return string.find(t, "%d") ~= nil or string.find(t, "\217[\160-\169]") ~= nil
end
local function hasArabic(t)
if type(t) ~= "string" then return false end
return string.find(t, "[\216-\219]") ~= nil
end
T.billText = setmetatable({}, { __mode = "k" })
-- توحيد النص العربي: حذف التشكيل والتطويل، وتوحيد الألف والياء والتاء المربوطة
T.normCache, T.normCount = {}, 0
function T.arNorm(t)
local hit = T.normCache[t]
if hit then return hit end
local raw = t
t = string.lower(stripTags(tostring(t)))
local ok, res = pcall(function()
local out = {}
for _, cp in utf8.codes(t) do
if (cp >= 0x064B and cp <= 0x065F) or cp == 0x0670 or cp == 0x0640
or (cp >= 0x200B and cp <= 0x200F) or (cp >= 0x202A and cp <= 0x202E)
or (cp >= 0x2066 and cp <= 0x2069) or cp == 0xFEFF then
-- تشكيل/تطويل: يُحذف
else
if cp == 0x0623 or cp == 0x0625 or cp == 0x0622 then cp = 0x0627
elseif cp == 0x0649 then cp = 0x064A
elseif cp == 0x0629 then cp = 0x0647
elseif cp == 0x06CC then cp = 0x064A
elseif cp == 0x06A9 then cp = 0x0643
elseif cp == 0x00A0 then cp = 0x20 end
out[#out + 1] = utf8.char(cp)
end
end
return (string.gsub(table.concat(out), "%s+", " "))
end)
res = ok and res or t
if T.normCount > 4000 then T.normCache, T.normCount = {}, 0 end
T.normCache[raw] = res
T.normCount += 1
return res
end
-- الضبان الملوّنة المستقلة (من الصور)
T.specialNames = {}
T.specialDisplay = {}
for _, nm in ipairs({
{ "ضب الياقوت", "الياقوت" },
"ضب الكهرمان",
"ضب التبر",
"ضب الفيروز",
"ضب الألماس",
"الضب الملبوس",
"الجلمود",
"الفَرْقَد",
"ضب الحِمَم",
"ضب العَسجد",
"ضب اللُّجين",
"أبو مشلح",
"ضب الصهير",
"ضب الأبيض",
"أبو جمرة",
"ضب الشاهد",
"ضب العقيان",
"أبو نفود",
"أبو صخر",
}) do
if type(nm) == "table" then
table.insert(T.specialNames, T.arNorm(nm[2]))
table.insert(T.specialDisplay, nm[1])
else
table.insert(T.specialNames, T.arNorm(nm))
table.insert(T.specialDisplay, nm)
end
end
-- الاسم الجوهري: بدون "ضب" و"ال" والمسافات (لمطابقة نص يحمل الاسم فقط مثل "الفضي")
function T.coreOf(nt)
nt = string.gsub(nt, "[%s_%-]+", "")
nt = string.gsub(nt, "^الضب", "")
nt = string.gsub(nt, "^ضب", "")
nt = string.gsub(nt, "^ال", "")
return nt
end
-- كل الأسماء المعروفة (للعرض على العلامة مهما كانت الندرة)
T.knownNames, T.knownDisplay = {}, {}
for _, nm in ipairs({
"ضب أصفر",
"ضب أبو نقط",
"ضب الغضا",
"ضب الحزم",
"ضب الشيح",
"ضب جوفي",
"ضب الهبوب",
"ضب الوسم",
"ضب المرتع",
"ضب الكاهل",
"ضب الفيضة",
"ضب الخزامى",
"ضب الردع",
"ضب السوم",
"ضب الشقعة",
"ضب العصاري",
"ضب الغبار",
"ضب القضى",
"ضب النخل",
"ضب قصيمي",
"ضب نقودي",
"ضب أبو ذيل",
"ضب الأرط",
"ضب البلق",
"ضب البطحاء",
"ضب النمام",
"ضب الدهناء",
"ضب صمّاني",
"ضب الدحول",
"ضب مزخرف",
"ضب حايلي",
"ضب الشفق",
"ضب الثويرات",
"ضب الحنظل",
"ضب الأفلاج",
"ضب الأحساء",
"ضب جبلي",
"سيول الوديان",
"ضب الشاهق",
"أبو صخر",
"ضب العجاج",
"ضب الخشم",
"ضب الجرف",
"ضب الغدير",
"ضب الهضبة",
"ضب الدخان",
"ضب القليب",
"ضب التوييرات",
"ضب الحماد",
"ضب السهباء",
"ضب السيل",
"ضب الموسع",
"ضب العين",
"ضب الكثيب",
"ضب أحمد",
"ضب أحمر",
"ضب السبخة",
"ضب طويق",
"ضب الحرّة",
"ضب القمر",
"ضب العروق",
"ضب الدبدبة",
"ضب القارة",
"ضب الهجير",
"ضب العارض",
"ضب النقا",
"ضب الملح",
"ضب الدرع",
"ضب الترس",
"ضب السيف",
"ضب الرمح",
"ضب الكهف",
"ضب الدلّة",
"ضب الهيل",
"ضب الخفّاف",
"ضب الرمضاء",
"ضب المنجل",
"ضب الحجير",
"ضب الحديد",
"ضب الحصن",
"ضب الخفاف",
"ضب أبو نايف",
"ضب البرج",
"ضب النرس",
"ضب الرماد",
"ضب أبو قرنين",
"ضب البرج",
"ضب العود",
"ضب الكبريت",
"ضب الطوق",
"ضب اللابة",
"ضب الربع الخالي",
"ضب وبار",
"الضب الذهبي",
"ضب حسمى",
"ضب السراب",
"ضب سهيل",
"ضب الحافة",
"ضب القدر",
"ضب حنيفة",
"ضب أبو شراع",
"ضب الجوزاء",
"ضب المرزم",
"ضب الشولة",
"ضب المجرّة",
"ضب البرّاق",
"ضب الزمرد",
"ضب الصدى",
"ضب الزعفران",
"ضب الخنجر",
"ضب الجمشت",
"ضب السبج",
"ضب الشرار",
"ضب الزوبعة",
"ضب الأصيل",
"ضب الوهج",
"ضب العقيق",
"ضب الجافورة",
"ضب النحاس",
"ضب النعام",
"ضب السدو",
"ضب الثريا",
"ضب الوعبة",
"ضب طميّة",
"أبو الضبان",
"ضب الدبران",
"ضب الشعرى",
"الطود",
"ضب التنين",
"سلطان الأقاصي",
"ضب الصوّان",
"ضب اللازورد",
"ضب البِلّور",
"ضب الياقوت",
"ضب الكهرمان",
"ضب التبر",
"ضب الفيروز",
"ضب الألماس",
"الضب الملبوس",
"الجلمود",
"الفَرْقَد",
"ضب الحِمَم",
"ضب العَسجد",
"ضب اللُّجين",
"أبو مشلح",
"ضب الصهير",
"ضب الأبيض",
"أبو جمرة",
"ضب الشاهد",
"ضب العقيان",
"أبو نفود",
}) do
local nn = T.arNorm(nm)
T.coreMap = T.coreMap or {}
T.coreMap[T.coreOf(nn)] = nm
local dup = false
for _, x in ipairs(T.knownNames) do if x == nn then dup = true break end end
if not dup then
table.insert(T.knownNames, nn)
table.insert(T.knownDisplay, nm)
end
end
-- أسماء الضبان مع ندرتها (T1..T6): تُضاف للأسماء المعروفة وتحدد الندرة بالاسم
T.nameTier = T.nameTier or {}
for line in string.gmatch([==[
ضب أصفر - T2
ضب أبو نقط - T2
ضب الغضا - T2
ضب الحزم - T2
ضب الشيح - T2
ضب جوفي - T2
ضب الهبوب - T2
ضب الوسم - T2
ضب المرتع - T2
ضب الكاهل - T2
ضب الفيضة - T2
ضب الخزامى - T2
ضب الردع - T2
ضب السوم - T2
ضب الشقعة - T2
ضب العصاري - T2
ضب الغبار - T2
ضب القضى - T2
ضب النخل - T2
ضب قصيمي - T2
ضب نقودي - T2
ضب أبو ذيل - T2
ضب الأرط - T2
ضب البلق - T2
ضب البطحاء - T2
ضب النمام - T2
ضب الدهناء - T3
ضب صمّاني - T3
ضب الدحول - T3
ضب مزخرف - T3
ضب حايلي - T3
ضب الشفق - T3
ضب الثويرات - T3
ضب الحنظل - T3
ضب الأفلاج - T3
ضب الأحساء - T3
ضب جبلي - T3
سيول الوديان - T3
ضب الشاهق - T3
أبو صخر - T3
ضب العجاج - T3
ضب الخشم - T3
ضب الجرف - T3
ضب الغدير - T3
ضب الهضبة - T3
ضب الدخان - T3
ضب القليب - T3
ضب التوييرات - T3
ضب الحماد - T3
ضب السهباء - T3
ضب السيل - T3
ضب الموسع - T3
ضب العين - T3
ضب الكثيب - T3
ضب أحمد - T3
ضب أحمر - T3
ضب السبخة - T4
ضب طويق - T4
ضب الحرّة - T4
ضب القمر - T4
ضب العروق - T4
ضب الدبدبة - T4
ضب القارة - T4
ضب الهجير - T4
ضب العارض - T4
ضب النقا - T4
ضب الملح - T4
ضب الدرع - T4
ضب الترس - T4
ضب السيف - T4
ضب الرمح - T4
ضب الكهف - T4
ضب الدلّة - T4
ضب الهيل - T4
ضب الخفّاف - T4
ضب الرمضاء - T4
ضب المنجل - T4
ضب الحجير - T4
ضب الحديد - T4
ضب الحصن - T4
ضب الخفاف - T4
ضب أبو نايف - T4
ضب البرج - T4
ضب النرس - T4
ضب الرماد - T4
ضب أبو قرنين - T4
ضب البرج - T4
ضب العود - T4
ضب الكبريت - T4
ضب الطوق - T4
ضب اللابة - T4
ضب الربع الخالي - T5
ضب وبار - T5
الضب الذهبي - T5
ضب حسمى - T5
ضب السراب - T5
ضب سهيل - T5
ضب الحافة - T5
ضب القدر - T5
ضب حنيفة - T5
ضب أبو شراع - T5
ضب الجوزاء - T5
ضب المرزم - T5
ضب الشولة - T5
ضب المجرّة - T5
ضب البرّاق - T5
ضب الزمرد - T5
ضب الصدى - T5
ضب الزعفران - T5
ضب الخنجر - T5
ضب الجمشت - T5
ضب السبج - T5
ضب الشرار - T5
ضب الزوبعة - T5
ضب الأصيل - T5
ضب الوهج - T5
ضب العقيق - T5
ضب الجافورة - T5
ضب النحاس - T5
ضب النعام - T5
ضب السدو - T6
ضب الثريا - T6
ضب الوعبة - T6
ضب طميّة - T6
أبو الضبان - T6
ضب الدبران - T6
ضب الشعرى - T6
الطود - T6
ضب التنين - T6
سلطان الأقاصي - T6
ضب الصوّان - T6
ضب اللازورد - T6
ضب البِلّور - T6
]==], "[^\n]+") do
local nm, tr = string.match(line, "^(.-)%s*%-%s*T(%d)%s*$")
if nm and tr then
local nn = T.arNorm(nm)
T.coreMap = T.coreMap or {}
T.coreMap[T.coreOf(nn)] = nm
T.nameTier[T.coreOf(nn)] = tonumber(tr)
local dup = false
for _, x in ipairs(T.knownNames) do if x == nn then dup = true break end end
if not dup then
table.insert(T.knownNames, nn)
table.insert(T.knownDisplay, nm)
end
end
end
-- الأطول أولاً حتى لا يغطي اسم قصير على اسم أطول يحتويه
do
local idxs = {}
for i = 1, #T.knownNames do idxs[i] = i end
table.sort(idxs, function(a, b) return #T.knownNames[a] > #T.knownNames[b] end)
local kn, kd = {}, {}
for i, j in ipairs(idxs) do kn[i], kd[i] = T.knownNames[j], T.knownDisplay[j] end
T.knownNames, T.knownDisplay = kn, kd
end
-- يستخرج اسم الضب من نص لوحة مثل "[T6] ضب الألماس" (يشيل وسم الندرة والأرقام والحجم)
function T.extractName(raw)
local t = stripTags(raw)
t = string.gsub(t, "%[[^%]]*%]", " ")
t = string.gsub(t, "%f[%w][tT]%d%f[%W]", " ")
t = string.gsub(t, "^%s+", "")
t = string.gsub(t, "%s+$", "")
if t == "" or #t > 40 or hasDigit(t) or not hasArabic(t) then return nil end
local lt = string.lower(t)
if matches(lt, SIZE_TEXT_WORDS) then return nil end
for _, key in ipairs(RARITY_ORDER) do
if lt == string.lower(RARITIES[key].label) then return nil end
for _, w in ipairs(RARITIES[key].keys) do
if lt == string.lower(w) then return nil end
end
end
return t
end
local function textLooksDhab(raw, needHumanoidForRarity, model)
if type(raw) ~= "string" or raw == "" then return false end
local t = string.lower(stripTags(raw))
if #t > 90 then return false end
if hasDigit(t) and matches(t, SIZE_TEXT_WORDS) then return true end
if tierCode(t) then
return model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil
end
for _, key in ipairs(RARITY_ORDER) do
for _, w in ipairs(RARITIES[key].keys) do
if string.find(t, w, 1, true) then
if needHumanoidForRarity then
return model ~= nil and model:FindFirstChildOfClass("Humanoid") ~= nil
end
return true
end
end
end
return false
end
local HUE_RARITY = { mythic = 0, legendary = 0.13, special = 0.357, rare = 0.594, epic = 0.747 }
local function colorRarity(col)
local h, sat, v = col:ToHSV()
if sat < 0.35 or v < 0.5 then return nil end
local best, bd
for key, hh in pairs(HUE_RARITY) do
local d = math.abs(h - hh)
d = math.min(d, 1 - d)
if not bd or d < bd then best, bd = key, d end
end
if bd and bd <= 0.08 then return best end
return nil
end
T.lifeInfo = setmetatable({}, { __mode = "k" })
function T.lifeCached(inst, now)
local c = T.lifeInfo[inst]
if c and now - c.t < 10 then return c.v end
local v = T.lifeLike(inst)
T.lifeInfo[inst] = { t = now - math.random() * 5, v = v }
return v
end
-- هل الموديل "كائن حي"؟ (له Humanoid أو AnimationController أو Animator أو مفاصل Motor6D أو عظام Bone)
-- الجدران والطاولات والأقفاص ما فيها هذي الأشياء
function T.lifeLike(m)
if not m:IsA("Model") then return false end
return m:FindFirstChildOfClass("Humanoid") ~= nil
or m:FindFirstChildOfClass("AnimationController") ~= nil
or m:FindFirstChildWhichIsA("Animator", true) ~= nil
or m:FindFirstChildWhichIsA("Motor6D", true) ~= nil
or m:FindFirstChildWhichIsA("Bone", true) ~= nil
end
-- مشي على كل أبناء الخريطة بدون GetDescendants الضخمة (التي تجمّد الإطار): تُجمع على دفعات صغيرة مع تنازل للإطار
function T.walkAll(root, budget)
budget = budget or 0.0012
local out, n = {}, 0
local stack, sp = { root }, 1
local t0, c = os.clock(), 0
while sp > 0 do
local inst = stack[sp]
stack[sp] = nil
sp -= 1
local kids = inst:GetChildren()
for i = 1, #kids do
local k = kids[i]
n += 1
out[n] = k
sp += 1
stack[sp] = k
end
c += 1
if c % 24 == 0 and os.clock() - t0 > budget then
task.wait()
t0 = os.clock()
end
end
return out
end
local scanState = { list = {}, t = -100, busy = false, dirty = false }
local function getDhabMatches()
local s = scanState
local now = os.clock()
-- فحص كامل للخريطة: كل 5 ثوانٍ، أو بعد 1.5 ثانية إذا ظهر كائن جديد (بدل 2 / 0.8 سابقاً لتخفيف الحمل)
if not s.busy and (now - s.t > 15 or (s.dirty and now - s.t > 4)) then
s.busy = true
s.dirty = false
task.spawn(function()
local startT = os.clock()
local list, seen, accepted = {}, {}, {}
local vcache, bcache = {}, {}
local patterns = CONFIG.NamePatterns.dhab
local hasLearned = #T.learned > 0
local function isVehicleModel(m)
local c = vcache[m]
if c == nil then
c = false
if m:FindFirstChildWhichIsA("VehicleSeat", true) or m:FindFirstChildWhichIsA("Seat", true) then
local ok, sz = pcall(function() return m:GetExtentsSize() end)
c = not (ok and math.max(sz.X, sz.Y, sz.Z) > 80)
end
vcache[m] = c
end
return c
end
local function badChain(inst)
local m = inst:IsA("Model") and inst or inst:FindFirstAncestorOfClass("Model")
local depth = 0
while m and depth < 6 do
local c = bcache[m]
if c == nil then
c = Players:GetPlayerFromCharacter(m) ~= nil or isVehicleModel(m)
bcache[m] = c
end
if c then return true end
m = m:FindFirstAncestorOfClass("Model")
depth += 1
end
return false
end
local function consider(inst)
if seen[inst] then return end
seen[inst] = true
if T.ignore[inst.Name] then return end
if badChain(inst) then return end
local p, d = inst.Parent, 0
while p and p ~= workspace and d < 8 do
if accepted[p] then return end
p = p.Parent
d += 1
end
local ok, sz = pcall(function()
if inst:IsA("Model") then return inst:GetExtentsSize() end
return inst.Size
end)
if ok and sz and math.max(sz.X, sz.Y, sz.Z) > CONFIG.MaxDhabStuds then return end
accepted[inst] = true
list[#list + 1] = inst
end
local function modelOf(inst)
local m = inst:FindFirstAncestorOfClass("Model")
if not m then return nil end
while true do
local p = m.Parent
if p and p:IsA("Model") and (p:FindFirstChildOfClass("Humanoid") or p:FindFirstChildOfClass("AnimationController")) then m = p else break end
end
return m
end
local function pickTarget(t)
if t:IsA("BasePart") then
local pm = t:FindFirstAncestorOfClass("Model")
if pm then
local okz, sz = pcall(function() return pm:GetExtentsSize() end)
if okz and math.max(sz.X, sz.Y, sz.Z) <= CONFIG.MaxDhabStuds then return pm end
end
end
return t
end
local function labelCheck(inst)
do
local bb0 = inst:FindFirstAncestorWhichIsA("BillboardGui") or inst:FindFirstAncestorWhichIsA("SurfaceGui")
if bb0 and #inst.Text > 0 and #inst.Text <= 80 then
local tg = bb0.Adornee or bb0.Parent
if tg and tg:IsA("Attachment") then tg = tg.Parent end
if tg and tg:IsDescendantOf(workspace) then
local rec = T.billText[tg]
if not rec then rec = setmetatable({}, { __mode = "k" }) T.billText[tg] = rec end
rec[inst] = true
end
end
end
local tt = string.lower(stripTags(inst.Text))
if #tt <= 60 and ((hasDigit(tt) and matches(tt, SIZE_TEXT_WORDS)) or tierCode(tt)) then
local bb = inst:FindFirstAncestorWhichIsA("BillboardGui") or inst:FindFirstAncestorWhichIsA("SurfaceGui")
local tgt = bb and (bb.Adornee or bb.Parent) or nil
if tgt and tgt:IsA("Attachment") then tgt = tgt.Parent end
if tgt and (tgt:IsA("BasePart") or tgt:IsA("Model")) and tgt:IsDescendantOf(workspace) then
consider(pickTarget(tgt))
return
end
end
local m = modelOf(inst)
if m and not seen[m] and textLooksDhab(inst.Text, true, m) then consider(m) end
end
local ok = pcall(function()
local descendants = T.walkAll(workspace)
local metadataModels = {}
local t0 = os.clock()
local scanNo = (T.scanNo or 0) + 1
T.scanNo = scanNo
T.attrSeen = T.attrSeen or setmetatable({}, { __mode = "k" })
local attrSeen = T.attrSeen
for mi, d in ipairs(descendants) do
if mi % 64 == 0 and os.clock() - t0 > 0.0012 then task.wait() t0 = os.clock() end
local hasMeta = false
local isVal = d:IsA("ValueBase")
if isVal then
local k = string.lower(d.Name)
hasMeta = matches(k, SIZE_KEYS) or matches(k, RARITY_KEYS)
end
-- GetAttributes يخلق جدول لكل كائن: نتخطاه للكائنات اللي ما تحمل بيانات (ديكال/لحام/صوت...)، وللأجزاء نعيد فحصها كل 6 مسحات فقط
local doAttr = false
if isVal or d:IsA("Model") then
doAttr = true
elseif d:IsA("BasePart") then
local last = attrSeen[d]
if not last or scanNo - last >= 6 then
attrSeen[d] = scanNo
doAttr = true
end
elseif d:IsA("Folder") or d:IsA("Configuration") then
doAttr = true
end
if doAttr then
for k in pairs(d:GetAttributes()) do
k = string.lower(k)
if matches(k, SIZE_KEYS) or matches(k, RARITY_KEYS) then hasMeta = true break end
end
end
if hasMeta then
local m = d:IsA("Model") and d or d:FindFirstAncestorOfClass("Model")
while m do
metadataModels[m] = true
local parent = m.Parent
m = parent and parent:FindFirstAncestorOfClass("Model") or nil
end
end
end
for i, inst in ipairs(descendants) do
if inst:IsA("Model") then
if not Players:GetPlayerFromCharacter(inst) then
local nm = inst.Name
local hit = CollectionService:HasTag(inst, CONFIG.DhabTag)
or matches(nm, patterns) or (hasLearned and matches(nm, T.learned))
or inst:GetAttribute(CONFIG.RarityAttribute) ~= nil
or metadataModels[inst] == true
if not hit and (inst:FindFirstChildOfClass("Humanoid") or inst:FindFirstChildOfClass("AnimationController")) then hit = true end
if hit and not matches(nm, CONFIG.TraderWords) and not matches(nm, SHOP_WORDS) then consider(inst) end
end
elseif inst:IsA("BasePart") then
if not inst:FindFirstAncestorOfClass("Model")
and (matches(inst.Name, patterns) or (hasLearned and matches(inst.Name, T.learned))) then
consider(inst)
end
elseif inst:IsA("TextLabel") then
labelCheck(inst)
end
if i % 64 == 0 and os.clock() - t0 > 0.0012 then task.wait() t0 = os.clock() end
end
if scanNo % 4 == 1 then
local pgi = 0
for _, d in ipairs(playerGui:GetDescendants()) do
pgi += 1
if pgi % 200 == 0 then task.wait() end
if d:IsA("TextLabel") and not d:IsDescendantOf(gui) then labelCheck(d) end
end
end
end)
if ok then
s.list = list
for k, ts in pairs(T.fast) do if ts < startT then T.fast[k] = nil end end
end
s.t, s.busy = os.clock(), false
end)
end
return s.list
end
T.fast = setmetatable({}, { __mode = "k" })
track(workspace.DescendantAdded:Connect(function(inst)
if inst:IsA("Humanoid") or inst:IsA("AnimationController") or inst:IsA("Animator") then
local m = inst:IsA("Animator") and inst:FindFirstAncestorOfClass("Model") or inst.Parent
if m and m:IsA("Model") and not Players:GetPlayerFromCharacter(m) then
T.fast[m] = os.clock()
scanState.dirty = true
end
elseif inst:IsA("Model") then
if matches(inst.Name, CONFIG.NamePatterns.dhab) and not Players:GetPlayerFromCharacter(inst) then
T.fast[inst] = os.clock()
scanState.dirty = true
end
elseif inst:IsA("TextLabel") then
if tierCode(string.lower(stripTags(inst.Text))) then
scanState.dirty = true
-- لوحة ضب جديدة: نضيف مجسّمه فوراً للمتابعة السريعة بدل انتظار المسح الكامل
local bb = inst:FindFirstAncestorWhichIsA("BillboardGui")
local tg = bb and (bb.Adornee or bb.Parent)
if tg and tg:IsA("Attachment") then tg = tg.Parent end
local mdl = tg and (tg:IsA("Model") and tg or tg:FindFirstAncestorOfClass("Model"))
if mdl and not Players:GetPlayerFromCharacter(mdl) then T.fast[mdl] = os.clock() end
end
end
end))
track(CollectionService:GetInstanceAddedSignal(CONFIG.DhabTag):Connect(function()
scanState.dirty = true
scanState.t = -100
end))
track(CollectionService:GetInstanceRemovedSignal(CONFIG.DhabTag):Connect(function()
scanState.dirty = true
scanState.t = -100
end))
local TYPE_KEYWORDS = { "الفرقد", "الملكي", "الذهبي", "الأسود", "الأبيض", "الأحمر", "الأزرق", "الفضي", "الناري", "الصحراوي", "الخرافي" }
local TYPE_ATTRS = { "DisplayName", "DhabName", "TypeName", "Species", "Name", "Type" }
local function cleanTypeName(raw)
if type(raw) ~= "string" then return nil end
local t = stripTags(raw):gsub("^%s+", ""):gsub("%s+$", "")
if t == "" or #t > 40 or hasDigit(t) or not hasArabic(t) then return nil end
local lt = string.lower(t)
if tierCode(lt) then return nil end
for _, w in ipairs(SIZE_TEXT_WORDS) do
if lt == w then return nil end
end
for _, key in ipairs(RARITY_ORDER) do
if lt == string.lower(RARITIES[key].label) then return nil end
for _, w in ipairs(RARITIES[key].keys) do
if lt == string.lower(w) then return nil end
end
end
return t
end
-- استخراج اسم نوع الضب (مثل: الضب الفرقد) من بيانات اللعبة نفسها: خصائص، نصوص اللوحات، ثم اسم الموديل.
-- الكلمات المعروفة تُقدَّم، وإذا ما وُجدت يؤخذ أول اسم عربي حقيقي (فلا نعتمد على قائمة ثابتة فقط).
function T.typeName(inst)
local cands = {}
local function add(raw)
local t = cleanTypeName(raw)
if t then cands[#cands + 1] = t end
end
for _, a in ipairs(TYPE_ATTRS) do add(inst:GetAttribute(a)) end
local n = 0
for _, d in ipairs(inst:GetDescendants()) do
n += 1
if n > 500 then break end
if d:IsA("TextLabel") or d:IsA("TextButton") then
add(d.Text)
elseif d:IsA("StringValue") then
add(d.Value)
end
for _, a in ipairs(TYPE_ATTRS) do add(d:GetAttribute(a)) end
end
add(inst.Name)
for _, t in ipairs(cands) do
for _, kw in ipairs(TYPE_KEYWORDS) do
if string.find(t, kw, 1, true) then return t end
end
end
return cands[1]
end
T.firstSeen = setmetatable({}, { __mode = "k" })
local infoCache = setmetatable({}, { __mode = "k" })
local function getInfo(inst, force)
local c = infoCache[inst]
if not force then
if c then
local fa = T.fast and T.fast[inst]
local fs = T.firstSeen and T.firstSeen[inst]
local fresh = (fa and os.clock() - fa < 8) or (fs and os.clock() - fs < 10)
local ttl = c.rarity and ((c.specialName or c.knownName or c.labelName or c.nameText) and 5 or 1.0) or (fresh and 0.1 or 0.8)
if os.clock() - c.t < ttl then return c end
end
if (T.infoBudget or 0) <= 0 then return c end
T.infoBudget -= 1
end
local cands = {}
local numTier, sizeNum
local function addText(t)
if type(t) == "string" and t ~= "" then
cands[#cands + 1] = string.lower(stripTags(t))
end
end
local function parseNumber(t)
for i = 0, 9 do t = string.gsub(t, utf8.char(0x660 + i), tostring(i)) end
local best
for n in string.gmatch(t, "[%d%.,]+") do
n = string.gsub(n, ",", "")
n = string.gsub(n, "%.+$", "")
local v = tonumber(n)
if v and (not best or v > best) then best = v end
end
return best
end
for k, v in pairs(inst:GetAttributes()) do
local lk = string.lower(k)
if type(v) == "string" then
addText(v)
if not sizeNum and matches(lk, SIZE_KEYS) then sizeNum = parseNumber(v) end
elseif type(v) == "number" then
if matches(lk, SIZE_KEYS) then sizeNum = sizeNum or v
elseif matches(lk, RARITY_KEYS) then numTier = numTier or v end
end
end
for _, ch in ipairs(inst:GetChildren()) do
if ch:IsA("ValueBase") then
local lk = string.lower(ch.Name)
local v = ch.Value
if type(v) == "string" then
addText(v)
if not sizeNum and matches(lk, SIZE_KEYS) then sizeNum = parseNumber(v) end
elseif type(v) == "number" then
if matches(lk, SIZE_KEYS) then sizeNum = sizeNum or v
elseif matches(lk, RARITY_KEYS) then numTier = numTier or v end
end
end
end
local n = 0
local nameText
local labelName
local colors = {}
for _, d in ipairs(inst:GetDescendants()) do
n += 1
if n > 500 then break end
if d:IsA("TextLabel") or d:IsA("TextButton") then
local t = stripTags(d.Text)
if t ~= "" then
addText(t)
if not labelName then labelName = T.extractName(t) end
if not sizeNum and (matches(t, SIZE_TEXT_WORDS) or matches(string.lower(d.Name), SIZE_KEYS)) then
sizeNum = parseNumber(t)
end
if not nameText and #t <= 40 and not hasDigit(t) then
local lt = string.lower(t)
local bad = tierCode(lt) ~= nil or matches(lt, SIZE_TEXT_WORDS)
or lt == "name" or lt == "dhab" or lt == "animal" or lt == "creature"
if not bad then
for _, key in ipairs(RARITY_ORDER) do
for _, w in ipairs(RARITIES[key].keys) do
if string.find(lt, w, 1, true) then bad = true end
end
end
end
if not bad then nameText = t end
end
colors[#colors + 1] = d.TextColor3
end
elseif d:IsA("Highlight") then
colors[#colors + 1] = d.FillColor
colors[#colors + 1] = d.OutlineColor
elseif d:IsA("ProximityPrompt") then
addText(d.ObjectText)
addText(d.ActionText)
end
-- بيانات بعض الضبان الجديدة تكون داخل أجزاء فرعية.
if d:IsA("ValueBase") then
local lk = string.lower(d.Name)
local v = d.Value
if type(v) == "string" then
addText(v)
if not sizeNum and matches(lk, SIZE_KEYS) then sizeNum = parseNumber(v) end
elseif type(v) == "number" then
if matches(lk, SIZE_KEYS) then sizeNum = sizeNum or v
elseif matches(lk, RARITY_KEYS) then numTier = numTier or v end
end
end
for ak, av in pairs(d:GetAttributes()) do
local lk = string.lower(ak)
if type(av) == "string" then
addText(av)
if not sizeNum and matches(lk, SIZE_KEYS) then sizeNum = parseNumber(av) end
elseif type(av) == "number" then
if matches(lk, SIZE_KEYS) then sizeNum = sizeNum or av
elseif matches(lk, RARITY_KEYS) then numTier = numTier or av end
end
end
end
do
local function addBill(t)
local rec = t and T.billText[t]
if rec then
for lb in pairs(rec) do
if lb.Parent then
local bt = stripTags(lb.Text)
addText(bt)
labelName = labelName or T.extractName(bt)
if not sizeNum and matches(bt, SIZE_TEXT_WORDS) then sizeNum = parseNumber(bt) end
end
end
end
end
addBill(inst)
if inst:IsA("Model") then
addBill(inst.PrimaryPart)
addBill(inst:FindFirstChild("HumanoidRootPart"))
addBill(inst:FindFirstChild("Head"))
end
do
local pc = 0
for _, d in ipairs(inst:GetDescendants()) do
if d:IsA("BasePart") then
pc += 1
if pc > 40 then break end
addBill(d)
end
end
end
end
addText(inst.Name)
local nameCands = {}
for i = 1, #cands do nameCands[i] = cands[i] end
local p = inst.Parent
for _ = 1, 3 do
if p and p ~= workspace then
local before = #cands
addText(p.Name)
if #cands > before and #p:GetChildren() <= 1 then nameCands[#nameCands + 1] = cands[#cands] end
p = p.Parent
end
end
local special, specialName = false, nil
for _, text in ipairs(nameCands) do
if #text <= 80 and hasArabic(text) then
local nt = T.arNorm(text)
for idx, nm in ipairs(T.specialNames) do
if string.find(nt, nm, 1, true) then special, specialName = true, T.specialDisplay[idx] break end
end
if special then break end
end
end
local knownName
if not special then
for _, text in ipairs(nameCands) do
if #text <= 80 and hasArabic(text) then
local nt = T.arNorm(text)
for idx, nm in ipairs(T.knownNames) do
if string.find(nt, nm, 1, true) then knownName = T.knownDisplay[idx] break end
end
if knownName then break end
end
end
if not knownName and T.coreMap then
for _, text in ipairs(nameCands) do
if #text <= 40 and hasArabic(text) then
local hit = T.coreMap[T.coreOf(T.arNorm(text))]
if hit then knownName = hit break end
end
end
end
end
local rarity
local textRarity = false
if sizeNum and sizeNum >= CONFIG.BigSize then rarity = "mythic" end
if not rarity then
for _, text in ipairs(cands) do
local r = tierCode(text)
if r then rarity = r textRarity = true break end
end
end
if not rarity then
for _, text in ipairs(cands) do
for _, key in ipairs(RARITY_ORDER) do
for _, w in ipairs(RARITIES[key].keys) do
if string.find(text, w, 1, true) then rarity = key textRarity = true break end
end
if rarity then break end
end
if rarity then break end
end
end
if not rarity and numTier then
rarity = RARITY_BY_NUMBER[math.floor(numTier)]
if rarity then textRarity = true end
end
if not rarity then
for _, col in ipairs(colors) do
local r = colorRarity(col)
if r then rarity = r break end
end
end
-- الدليل: وسم/اسم ضب، أو نص ندرة صريح، أو كائن حي عليه بيانات ندرة/حجم. أي كائن بلا ندرة معروفة يُتجاهل.
local creature = T.lifeLike(inst)
local named = CollectionService:HasTag(inst, CONFIG.DhabTag)
or (matches(inst.Name, CONFIG.NamePatterns.dhab) and not matches(inst.Name, SHOP_WORDS))
or (#T.learned > 0 and matches(inst.Name, T.learned))
local metadata = sizeNum ~= nil or numTier ~= nil
-- ضب فقط: وسم/اسم ضب، أو اسم أبيه ضب، أو اسم ضب معروف، أو كلمة ضب في نصوصه. غير كذا (سيارة/لاعب/حيوان) يُستبعد
local dhabWord = false
local notDhab = false
do
-- أي شي داخل شخصية لاعب (حتى الضب اللي يشيله) أو عامل/تاجر/حارس = مو علامة ضب
local anc = inst
for _ = 1, 8 do
if not anc or anc == workspace or anc == game then break end
if anc:IsA("Model") and Players:GetPlayerFromCharacter(anc) then notDhab = true break end
anc = anc.Parent
end
if not notDhab then
-- أي كائن له مالك (كلب/صقر/حيوان أليف للاعب) مو ضب
for k in pairs(inst:GetAttributes()) do
local lk = string.lower(k)
if string.find(lk, "owner", 1, true) or string.find(lk, "userid", 1, true) or string.find(lk, "playerid", 1, true) then notDhab = true break end
end
end
if not notDhab then
local bad = { "عامل", "عمال", "عاملة", "worker", "تاجر", "trader", "merchant", "شيخ", "حارس", "guard", "بائع", "seller", "npc_", "villager", "كلب", "صقر", "dog", "falcon", "hawk", "eagle", "bird", "طير", "حمام" }
for _, text in ipairs(nameCands) do
if #text <= 80 then
local lt = string.lower(T.arNorm(text))
for _, w in ipairs(bad) do
if string.find(lt, T.arNorm(w), 1, true) then notDhab = true break end
end
if notDhab then break end
end
end
end
if not notDhab then
local vm = inst:IsA("Model") and inst or inst:FindFirstAncestorOfClass("Model")
for _ = 1, 3 do
if not vm then break end
if vm:FindFirstChildWhichIsA("VehicleSeat", true) or vm:FindFirstChildWhichIsA("Seat", true) then
local okv, vsz = pcall(function() return vm:GetExtentsSize() end)
if okv and math.max(vsz.X, vsz.Y, vsz.Z) <= 80 then notDhab = true break end
end
vm = vm.Parent and vm.Parent:IsA("Model") and vm.Parent or nil
end
end
if not notDhab and CollectionService:HasTag(inst, CONFIG.VehicleTag) then notDhab = true end
if not notDhab then
local rp = inst:IsA("BasePart") and inst or (inst:IsA("Model") and (inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true)) or nil)
if rp then
local okc, parts = pcall(function() return rp:GetConnectedParts(true) end)
if okc and parts then
for i, pt in ipairs(parts) do
if i > 80 then break end
if pt:IsA("VehicleSeat") or pt:IsA("Seat") then notDhab = true break end
end
end
end
end
end
local evidence = (named or special or knownName ~= nil or dhabWord) and not notDhab
if sizeNum and sizeNum >= CONFIG.BigSize then rarity = "mythic" end
if special then rarity = "rainbow" end
local sizeText
if sizeNum then
sizeText = (math.floor(sizeNum + 0.5) == sizeNum) and tostring(sizeNum) or string.format("%.1f", sizeNum)
else
local ok, sz = pcall(function()
if inst:IsA("Model") then return inst:GetExtentsSize() end
return inst.Size
end)
sizeText = (ok and sz) and string.format("%.1f", math.max(sz.X, sz.Y, sz.Z)) or "?"
end
c = { t = os.clock() - math.random() * 2, specialName = specialName, knownName = knownName, labelName = labelName, creature = (creature == true), rarity = rarity, sizeNum = sizeNum, sizeText = sizeText, nameText = nameText, evidence = evidence, typeName = (rarity ~= nil) and T.typeName(inst) or nil }
infoCache[inst] = c
return c
end
function T.realName(t)
if t and T.coreOf(T.arNorm(t)) ~= "" then return t end
return nil
end
function T.computeTypeName(e, info)
local realName = T.realName
return info.specialName or realName(T.extractName(e.name)) or realName(T.extractName(e.inst.Name)) or info.knownName or realName(info.labelName) or realName(info.typeName)
end
local function applyDhabInfo(e)
if e.rarity then
-- الاسم يتجدد: إذا ما عُرف بعد، نعيد القراءة كل ثانية ونصف حتى يظهر
if not e.typeName and (not e.nameT or os.clock() - e.nameT > 1.5) then
e.nameT = os.clock()
local info2 = getInfo(e.inst)
if info2 then
e.typeName = T.computeTypeName(e, info2)
if not e.dispName then
local cn = e.inst:GetAttribute(CONFIG.NameAttribute)
e.dispName = (typeof(cn) == "string" and cn ~= "") and cn or info2.nameText or nil
end
end
end
return
end
local info = getInfo(e.inst)
if not info then
e.skip = true
return
end
local r = T.rbn[e.name] or T.rbn[e.inst.Name] or info.rarity
e.evidence = info.evidence
e.creature = info.creature
if info.sizeNum and info.sizeNum >= CONFIG.BigSize and r ~= "rainbow" then r = "mythic" end
if not r or not RARITIES[r] then
e.skip = true
return
end
e.skip = false
e.rarity = r
e.hasSize = info.sizeNum ~= nil
local customName = e.inst:GetAttribute(CONFIG.NameAttribute)
e.dispName = (typeof(customName) == "string" and customName ~= "") and customName
or info.nameText or ((e.name and e.name ~= "") and e.name or nil)
e.color = RARITIES[r].color
e.rarityLabel = RARITIES[r].label
e.sizeText = info.sizeText
e.typeName = T.computeTypeName(e, info)
e.big = info.sizeNum ~= nil and info.sizeNum >= CONFIG.BigSize
end
local function dumpInfo(inst)
local lines = { "الاسم: " .. inst.Name .. " (" .. inst.ClassName .. ")" }
local chain, p = {}, inst.Parent
for _ = 1, 4 do
if p and p ~= workspace then
table.insert(chain, p.Name)
p = p.Parent
end
end
if #chain > 0 then lines[#lines + 1] = "داخل: " .. table.concat(chain, " < ") end
for k, v in pairs(inst:GetAttributes()) do
lines[#lines + 1] = "خاصية " .. k .. " = " .. tostring(v)
end
local n = 0
for _, ch in ipairs(inst:GetChildren()) do
if ch:IsA("ValueBase") then
n += 1
if n <= 10 then lines[#lines + 1] = "قيمة " .. ch.Name .. " = " .. tostring(ch.Value) end
end
end
n = 0
for _, d in ipairs(inst:GetDescendants()) do
if d:IsA("TextLabel") and d.Text ~= "" then
n += 1
if n <= 10 then lines[#lines + 1] = "نص: " .. stripTags(d.Text) end
end
end
n = 0
for _, d in ipairs(inst:GetDescendants()) do
if d:IsA("TextLabel") and d.Text ~= "" then
n += 1
if n <= 6 then
local c3 = d.TextColor3
lines[#lines + 1] = string.format("لون النص %d: %d,%d,%d", n, math.floor(c3.R * 255 + 0.5), math.floor(c3.G * 255 + 0.5), math.floor(c3.B * 255 + 0.5))
end
end
end
lines[#lines + 1] = "اسم معتمد: " .. ((#T.learned > 0 and matches(inst.Name, T.learned)) and "نعم" or "لا")
local info = getInfo(inst, true)
lines[#lines + 1] = "النتيجة: " .. (info.rarity and RARITIES[info.rarity].label or "-") .. " | الحجم " .. tostring(info.sizeText) .. " | دليل: " .. tostring(info.evidence)
return table.concat(lines, "\n")
end
function T.isDeadRaw(inst)
if not inst or not inst.Parent then return true end
if not inst:IsA("Model") then return false end
local hum = inst:FindFirstChildOfClass("Humanoid")
if hum and hum.MaxHealth > 0 and (hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead) then return true end
for _, a in ipairs({ "Dead", "IsDead", "Died", "dead", "isDead" }) do
if inst:GetAttribute(a) == true then return true end
end
for _, a in ipairs({ "Health", "HP", "health", "hp" }) do
local v = inst:GetAttribute(a)
if type(v) == "number" and v <= 0 then return true end
end
return false
end
T.deadCache = setmetatable({}, { __mode = "k" })
function T.isDead(inst)
if not inst or not inst.Parent then return true end
local now = os.clock()
local c = T.deadCache[inst]
if c and now - c.t < 0.4 then return c.v end
local v = T.isDeadRaw(inst)
T.deadCache[inst] = { t = now, v = v }
return v
end
function T.collectDhabRaw(deadOnly)
local result, seen, rootSeen = {}, {}, {}
-- استبعاد كل ما يخص شخصيتي وسيارتي (المصدر المحتمل للعلامات حول السيارة أثناء القيادة)
local char = getCharacter()
local hum = getHumanoid()
local seat = hum and hum.SeatPart
local mineAsm = seat and seat.AssemblyRootPart or nil
local mineModel
if seat then
mineModel = seat:FindFirstAncestorOfClass("Model")
while mineModel and mineModel.Parent and mineModel.Parent:IsA("Model") do mineModel = mineModel.Parent end
end
local function consider(inst)
if seen[inst] then return end
seen[inst] = true
if T.ignore[inst.Name] then return end
local isD = T.isDead(inst)
if deadOnly then
if not isD then return end
elseif isD then
return
end
if inst:IsDescendantOf(workspace) and inst:GetAttribute(CONFIG.HideAttribute) ~= true then
if char and (inst == char or inst:IsDescendantOf(char)) then return end
if mineModel and (inst == mineModel or inst:IsDescendantOf(mineModel)) then return end
local root = getBasePart(inst)
if root and root.Parent and not rootSeen[root] and not (mineAsm and root.AssemblyRootPart == mineAsm) then
rootSeen[root] = true
local custom = inst:GetAttribute(CONFIG.NameAttribute)
table.insert(result, {
inst = inst, root = root,
name = (typeof(custom) == "string" and custom ~= "") and custom or inst.Name,
})
end
end
end
for _, inst in ipairs(CollectionService:GetTagged(CONFIG.DhabTag)) do consider(inst) end
for _, inst in ipairs(getDhabMatches()) do consider(inst) end
for inst in pairs(T.fast) do
if inst.Parent then consider(inst) else T.fast[inst] = nil end
end
return result, "لا ضبان"
end
T.dhabCache = { t = -100 }
local function collectDhab()
local now = os.clock()
local hum0 = getHumanoid()
local seat0 = hum0 and hum0.SeatPart or nil
local c = T.dhabCache
if c.v and now - c.t < 0.25 and c.seat == seat0 and c.char == getCharacter() then return c.v, "لا ضبان" end
local res = T.collectDhabRaw()
c.t, c.v, c.seat, c.char = now, res, seat0, getCharacter()
return res, "لا ضبان"
end
local function collectPlayers()
local result = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= player and plr:GetAttribute(CONFIG.HideAttribute) ~= true then
local char = plr.Character
local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or char:FindFirstChild("Head"))
if root and root:IsA("BasePart") then
table.insert(result, { inst = plr, root = root, name = plr.DisplayName, color = Color3.fromRGB(120, 255, 160) })
end
end
end
return result, "لا لاعبين"
end
local function matchPlace(inst, words)
if not (inst:IsA("Model") or inst:IsA("BasePart")) then return false end
if not matches(inst.Name, words) then return false end
if Players:GetPlayerFromCharacter(inst) then return false end
local pm = inst:FindFirstAncestorOfClass("Model")
if pm then
if inst:IsA("BasePart") then return false end
if matches(pm.Name, words) or Players:GetPlayerFromCharacter(pm) then return false end
end
return true
end
local function makeScanner(matcher)
local s = { list = {}, set = {}, pend = {}, t = -100, busy = false, pruneT = 0 }
-- أي كائن جديد يدخل الخريطة يُفحص لحظياً (بدون مسح كامل)
track(workspace.DescendantAdded:Connect(function(inst)
if not (inst:IsA("BasePart") or inst:IsA("Model") or inst:IsA("TextLabel") or inst:IsA("ProximityPrompt")) then return end
local okM, hit = pcall(matcher, inst)
if okM and hit then
if s.busy then s.pend[#s.pend + 1] = inst end
if not s.set[inst] then
s.set[inst] = true
s.list[#s.list + 1] = inst
end
end
end))
local function get()
local now = os.clock()
-- مسح كامل نادر (كل 60 ثانية) للأشياء اللي تغيّر اسمها، على دفعات صغيرة
if not s.busy and now - s.t > 60 then
s.busy = true
s.pend = {}
task.spawn(function()
local list, set = {}, {}
local ok = pcall(function()
local all = T.walkAll(workspace)
local t0 = os.clock()
for i, inst in ipairs(all) do
if matcher(inst) and not set[inst] then
set[inst] = true
list[#list + 1] = inst
end
if i % 64 == 0 and os.clock() - t0 > 0.0012 then task.wait() t0 = os.clock() end
end
end)
if ok then
for _, inst in ipairs(s.pend) do
if not set[inst] then
set[inst] = true
list[#list + 1] = inst
end
end
s.list, s.set = list, set
end
s.pend = {}
s.t, s.busy = os.clock(), false
end)
elseif now - s.pruneT > 10 then
-- تنظيف الكائنات المحذوفة من القائمة التراكمية
s.pruneT = now
local nl, ns = {}, {}
for _, inst in ipairs(s.list) do
if inst.Parent then
nl[#nl + 1] = inst
ns[inst] = true
end
end
s.list, s.set = nl, ns
end
return s.list
end
return get, s
end
local PLACE_WORDS = {}
for _, w in ipairs(CONFIG.VillageWords) do table.insert(PLACE_WORDS, w) end
for _, w in ipairs(CONFIG.CampWords) do table.insert(PLACE_WORDS, w) end
local villageGet, villageScan = makeScanner(function(inst) return matchPlace(inst, PLACE_WORDS) end)
local carGet, carScan = makeScanner(function(inst) return inst:IsA("VehicleSeat") end)
local function buildCollector(getList, tag, color, hint, mapFn)
return function()
local result, seen = {}, {}
local function consider(inst)
if mapFn then inst = mapFn(inst) end
if not inst or seen[inst] then return end
seen[inst] = true
if inst:IsDescendantOf(workspace) and inst:GetAttribute(CONFIG.HideAttribute) ~= true then
local root = getBasePart(inst)
if root then
local custom = inst:GetAttribute(CONFIG.NameAttribute)
table.insert(result, {
inst = inst, root = root, color = color,
name = (typeof(custom) == "string" and custom ~= "") and custom or inst.Name,
})
end
end
end
if tag then
for _, inst in ipairs(CollectionService:GetTagged(tag)) do consider(inst) end
end
for _, inst in ipairs(getList()) do consider(inst) end
return result, hint
end
end
local function carMap(inst)
local hum = getHumanoid()
local mySeat = hum and hum.SeatPart
local model = inst:IsA("VehicleSeat") and (inst:FindFirstAncestorOfClass("Model") or inst) or inst
if mySeat and (model == mySeat or model:IsAncestorOf(mySeat)) then return nil end
return model
end
-- ===== شيخ النفود: كشف + رادار خاص + تنبيه الرسبنة =====
T.sk = { alert = false, waiting = false, present = nil, lastAlert = -100, busy = false, near = {} }
do
local function sheikhName(s)
local l = string.lower(tostring(s))
if not (string.find(l, "شيخ", 1, true) or string.find(l, "sheik", 1, true) or string.find(l, "shaik", 1, true)) then return false end
local n = string.gsub(l, "[%s_%-%.]+", "")
if string.find(n, "شيخالنفود", 1, true) or string.find(n, "شيخنفود", 1, true) or string.find(n, "شيخالنفوذ", 1, true) then return true end
local a = string.find(n, "sheikh", 1, true) or string.find(n, "shaikh", 1, true) or string.find(n, "sheik", 1, true) or string.find(n, "شيخ", 1, true)
local b = string.find(n, "nafud", 1, true) or string.find(n, "nufud", 1, true) or string.find(n, "nafoud", 1, true) or string.find(n, "نفود", 1, true) or string.find(n, "نفوذ", 1, true)
return a ~= nil and b ~= nil
end
T.sheikhName = sheikhName
-- يحوّل أي عنصر مطابق (مجسم / جزء / نص / زر تفاعل) إلى المجسم الحقيقي للشيخ
local function sheikhTarget(inst)
if inst:IsA("Model") then
if Players:GetPlayerFromCharacter(inst) then return nil end
return inst
end
local hum, small
local m, depth = inst:FindFirstAncestorOfClass("Model"), 0
while m and depth < 6 do
if Players:GetPlayerFromCharacter(m) then return nil end
if not hum and m:FindFirstChildOfClass("Humanoid") then hum = m end
if not small then
local ok, sz = pcall(function() return m:GetExtentsSize() end)
if ok and math.max(sz.X, sz.Y, sz.Z) <= 40 then small = m end
end
m = m:FindFirstAncestorOfClass("Model")
depth += 1
end
local t = hum or small
if t then return t end
if inst:IsA("BasePart") then return inst end
return inst:FindFirstAncestorWhichIsA("BasePart")
end
local function matcher(inst)
if inst:IsA("BasePart") or inst:IsA("Model") then
return sheikhName(inst.Name)
elseif inst:IsA("TextLabel") then
local t = inst.Text
return t ~= "" and #t < 80 and sheikhName(stripTags(t))
elseif inst:IsA("ProximityPrompt") then
return sheikhName(inst.ObjectText)
end
return false
end
T.sheikhGet, T.sheikhScan = makeScanner(matcher)
function T.notSheikh(inst)
if sheikhName(inst.Name) then return nil end
return inst
end
function T.collectSheikh()
local result, seen = {}, {}
for _, inst in ipairs(T.sheikhGet()) do
local tg = inst.Parent and sheikhTarget(inst)
if tg and not seen[tg] and tg:IsDescendantOf(workspace) and tg:GetAttribute(CONFIG.HideAttribute) ~= true then
seen[tg] = true
local root = getBasePart(tg)
if root then
result[#result + 1] = { inst = tg, root = root, color = Color3.fromRGB(255, 120, 220), name = "شيخ النفود" }
end
end
end
-- أي لاعب يقرب من الشيخ (أو من مكانه المحفوظ): علامة حمراء قوية له
local anchor = (result[1] and result[1].root.Position) or T.places.sheikh
if anchor then
local nearNow = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= player then
local ch = plr.Character
local hr = ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
if hr and hr:IsA("BasePart") and (hr.Position - anchor).Magnitude <= 250 then
nearNow[plr.UserId] = true
result[#result + 1] = { inst = ch, root = hr, color = Color3.fromRGB(255, 60, 60), name = plr.DisplayName .. " ◄ عند الشيخ" }
if not T.sk.near[plr.UserId] and os.clock() - (T.sk.nearAlert or -100) > 5 then
T.sk.nearAlert = os.clock()
notify(plr.DisplayName .. " راح لشيخ النفود", "force")
end
end
end
end
T.sk.near = nearNow
end
return result, "ما رسبن"
end
-- مراقب الرسبنة: يرسل رسالة لما يظهر الشيخ، ويحفظ آخر مكان له، ويبقي منطقته محمّلة لرادار بعيد
function T.startSheikhWatch()
-- رصد فوري لرسبنة الشيخ بدون انتظار المسح الدوري
track(workspace.DescendantAdded:Connect(function(inst)
if inst:IsA("Model") then
local nm = inst.Name
local lw = string.lower(nm)
if (string.find(nm, "شيخ", 1, true) or string.find(lw, "sheik", 1, true) or string.find(lw, "shaik", 1, true)) and T.sheikhName(nm) then
local l = T.sheikhScan.list
l[#l + 1] = inst
T.sk.wake = true
end
end
end))
task.spawn(function()
while gui.Parent do
local sk = T.sk
if sk.alert or sk.waiting or (T.sheikhRadar and T.sheikhRadar.enabled) then
pcall(function()
local list = T.collectSheikh()
local present = #list > 0
if present then T.places.sheikh = list[1].root.Position end
if sk.present ~= nil and present and not sk.present and os.clock() - sk.lastAlert > 20 then
sk.lastAlert, sk.waiting = os.clock(), false
notify("شيخ الضبان رسبن ويمكنك التنقل إليه", "force")
end
sk.present = present
local pos = T.places.sheikh
if pos and (sk.waiting or (T.sheikhRadar and T.sheikhRadar.enabled)) then
local okS, st = pcall(function() return workspace.StreamingEnabled end)
if okS and st == true then
task.spawn(function() pcall(function() player:RequestStreamAroundAsync(pos, 1.5) end) end)
end
end
end)
end
local waited = 0
while waited < 3 and not T.sk.wake do
task.wait(0.25)
waited += 0.25
end
T.sk.wake = false
end
end)
end
end
-- ===== رادار الجرابيع: كشف بالاسم، كل الأنواع وتظهر بأسمائها =====
do
local SEP = "[%s_%-%.%d%(%)%[%]:,/\\|]+"
local function toks(raw)
local s = string.gsub(tostring(raw), "(%l)(%u)", "%1 %2")
s = string.lower(s)
s = string.gsub(s, SEP, " ")
local out = {}
for w in string.gmatch(s, "%S+") do out[#out + 1] = w end
return out
end
local SKIP = {
toy = true, statue = true, spawn = true, spawner = true, point = true, icon = true, trap = true,
["تمثال"] = true, ["لعبة"] = true, ["لعبه"] = true, ["نقطة"] = true, ["نقطه"] = true, ["فخ"] = true, ["رسبن"] = true,
}
local function isJerboa(w)
return string.sub(w, 1, 5) == "jerbo" or string.find(w, "جربوع", 1, true) ~= nil or string.find(w, "جرابيع", 1, true) ~= nil
end
local function preJerboa(raw, low)
return string.find(low, "jerbo", 1, true) ~= nil or string.find(raw, "جرب", 1, true) ~= nil
end
local function nameOk(raw, pre, isTok)
raw = tostring(raw)
if raw == "" or #raw > 60 then return false end
if not pre(raw, string.lower(raw)) then return false end
local hit = false
for _, w in ipairs(toks(raw)) do
if SKIP[w] then return false end
if isTok(w) then hit = true end
end
return hit
end
local function makeMatcher(pre, isTok)
return function(inst)
if inst:IsA("Model") or inst:IsA("BasePart") then
return nameOk(inst.Name, pre, isTok)
elseif inst:IsA("TextLabel") then
local t = inst.Text
return t ~= "" and nameOk(stripTags(t), pre, isTok)
elseif inst:IsA("ProximityPrompt") then
return nameOk(inst.ObjectText, pre, isTok)
end
return false
end
end
local TR = { jerboa = "جربوع", jerboas = "جرابيع" }
local function display(raw, fallback)
local s = string.gsub(stripTags(tostring(raw)), "(%l)(%u)", "%1 %2")
s = string.gsub(s, "[_%-]+", " ")
s = string.gsub(s, "%s*%d+%s*$", "")
s = string.gsub(s, "^%s+", "")
s = string.gsub(s, "%s+$", "")
local words = {}
for w in string.gmatch(s, "%S+") do words[#words + 1] = TR[string.lower(w)] or w end
local out = table.concat(words, " ")
if out == "" then return fallback end
return out
end
local function resolve(inst)
if inst:IsA("TextLabel") then
local bb = inst:FindFirstAncestorWhichIsA("BillboardGui") or inst:FindFirstAncestorWhichIsA("SurfaceGui")
if not bb then return nil end
inst = bb.Adornee or bb.Parent
elseif inst:IsA("ProximityPrompt") then
inst = inst.Parent
end
if inst and inst:IsA("Attachment") then inst = inst.Parent end
return inst
end
local function target(inst)
if inst:IsA("Model") then
if Players:GetPlayerFromCharacter(inst) then return nil end
return inst
end
local small
local m, depth = inst:FindFirstAncestorOfClass("Model"), 0
while m and depth < 5 do
if Players:GetPlayerFromCharacter(m) then return nil end
if not small then
local ok, sz = pcall(function() return m:GetExtentsSize() end)
if ok and math.max(sz.X, sz.Y, sz.Z) <= 60 then small = m end
end
m = m:FindFirstAncestorOfClass("Model")
depth += 1
end
if small then return small end
if inst:IsA("BasePart") then return inst end
return nil
end
local function build(pre, isTok, color, fallback, hint)
local get = makeScanner(makeMatcher(pre, isTok))
return function()
local result, byTg = {}, {}
for _, inst in ipairs(get()) do
if #result >= 80 then break end
if inst.Parent then
local base = resolve(inst)
local tg = base and target(base)
if tg and tg:IsDescendantOf(workspace) and tg:GetAttribute(CONFIG.HideAttribute) ~= true then
local okD, dead = pcall(T.isDead, tg)
if not (okD and dead) then
local raw = inst.Name
if inst:IsA("TextLabel") then raw = inst.Text elseif inst:IsA("ProximityPrompt") then raw = inst.ObjectText end
local nm = display(raw, fallback)
local ex = byTg[tg]
if not ex then
local root = getBasePart(tg)
if root then
ex = { inst = tg, root = root, color = color, name = nm }
byTg[tg] = ex
result[#result + 1] = ex
end
elseif (utf8.len(nm) or 0) > (utf8.len(ex.name) or 0) then
ex.name = nm
end
end
end
end
end
return result, hint
end
end
T.collectJerboa = build(preJerboa, isJerboa, Color3.fromRGB(255, 200, 90), "جربوع", "ما لقيت جرابيع")
end
local collectCars = buildCollector(carGet, CONFIG.VehicleTag, Color3.fromRGB(90, 220, 255), "لا سيارات", carMap)
local collectVillage = buildCollector(villageGet, nil, Color3.fromRGB(255, 170, 60), "لا أماكن")
local radars = {
{ key = "dhab", short = "الضبان", title = "رادار الضبان", hasRarity = true, collect = collectDhab },
{ key = "players", short = "اللاعبون", title = "كشف اللاعبين", collect = collectPlayers },
{ key = "cars", short = "السيارات", title = "كشف السيارات", collect = collectCars },
{ key = "village", short = "الديرة", title = "كشف الديرة", collect = collectVillage },
{ key = "sheikh", short = "شيخ النفود", title = "رادار شيخ النفود", collect = T.collectSheikh, fixedRange = 100000, markSize = 26 },
{ key = "jerboa", short = "الجرابيع", title = "رادار الجرابيع", collect = T.collectJerboa },
}
local dhabRadar, playersRadar, carsRadar, villageRadar = radars[1], radars[2], radars[3], radars[4]
T.sheikhRadar = radars[5]
T.jerboaRadar = radars[6]
villageRadar.noMarkers = true
local function resetRadarState(radar)
radar.enabled = false
radar.markers = true
radar.visible = {}
radar.rarityFilter = false
radar.rarityPick = "all"
radar.rarities = {}
radar.pickOn = false
radar.pickName = ""
end
for _, radar in ipairs(radars) do
radar.markerMap = {}
resetRadarState(radar)
end
local function passFilters(radar, e)
if radar.rarityFilter and radar.rarities and next(radar.rarities) ~= nil and not radar.rarities[e.rarity] then return false end
if radar.pickOn and radar.pickName ~= "" and e.name ~= radar.pickName then return false end
return true
end
local function dhabNameOptions()
local opts = { { key = "", label = "كل الأسماء" } }
local names, arr = {}, {}
for _, e in ipairs(collectDhab()) do
if not names[e.name] then
names[e.name] = true
applyDhabInfo(e)
if not e.skip then
T.nameInfo[e.name] = { color = e.color }
arr[#arr + 1] = { key = e.name, label = e.name, color = e.color }
end
end
end
table.sort(arr, function(a, b) return a.label < b.label end)
for _, o in ipairs(arr) do opts[#opts + 1] = o end
return opts
end
local entryColor, clearMarkers, clearRadar, updateRadar
do
local ARROWS = { "↑", "↗", "→", "↘", "↓", "↙", "←", "↖" }
local function directionArrow(fwd, right, from, to)
local delta = to - from
local flat = Vector3.new(delta.X, 0, delta.Z)
if flat.Magnitude < 2 then return "•" end
local angle = math.deg(math.atan2(flat:Dot(right), flat:Dot(fwd)))
return ARROWS[math.floor((angle + 22.5) / 45) % 8 + 1]
end
local function cameraBasis()
local cam = workspace.CurrentCamera
local fwd = Vector3.new(0, 0, -1)
if cam then
local look = cam.CFrame.LookVector
local flat = Vector3.new(look.X, 0, look.Z)
if flat.Magnitude > 1e-3 then fwd = flat.Unit end
end
return fwd, fwd:Cross(Vector3.yAxis)
end
function entryColor(e)
if e.rarity == "rainbow" then return Color3.fromHSV((os.clock() * 0.5) % 1, 0.8, 1) end
return e.color or Color3.new(1, 1, 1)
end
local function esc(str)
return (tostring(str):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end
function clearMarkers(radar)
for inst, m in pairs(radar.markerMap) do
m.gui:Destroy()
radar.markerMap[inst] = nil
end
end
function clearRadar(radar)
clearMarkers(radar)
radar.visible = {}
if radar.status then radar.status.Text = radar.short .. ": متوقف" end
end
-- الوزن الحقيقي بالكيلو (منقول من السكربت القديم)
T.factsCache = setmetatable({}, { __mode = "k" })
function T.kgFromText(raw)
if type(raw) ~= "string" or raw == "" then return nil end
local t = string.lower(stripTags(raw))
for i = 0, 9 do t = string.gsub(t, utf8.char(0x660 + i), tostring(i)) end
local n
for _, w in ipairs({ "كجم", "كغم", "كيلو", "kg" }) do
local a, b = string.find(t, w, 1, true)
if a then
local after = string.match(string.sub(t, b + 1), "^[%s:%-=]*(%d[%d%.,]*)")
local before = string.match(string.sub(t, 1, a - 1), "(%d[%d%.,]*)%s*$")
local pick = after or before
if pick then
n = tonumber((string.gsub(pick, ",", "")))
if n then break end
end
end
end
if n and n > 0 then return n end
return nil
end
function T.fmtKg(v)
if v >= 10 then return tostring(math.floor(v + 0.5)) end
return (string.gsub(string.format("%.1f", v), "%.0$", ""))
end
function T.dhabFacts(inst, root)
local now = os.clock()
local c = T.factsCache[inst]
if c and now - c.t < 3 then return c end
local arabic, kg
local function kgName(lk)
if string.find(lk, "ref", 1, true) or string.find(lk, "max", 1, true) or string.find(lk, "min", 1, true) or string.find(lk, "base", 1, true) then return false end
return lk == "kg" or string.find(lk, "kg", 1, true) ~= nil or string.find(lk, "weight", 1, true) ~= nil
or string.find(lk, "mass", 1, true) ~= nil or string.find(lk, "وزن", 1, true) ~= nil or string.find(lk, "كجم", 1, true) ~= nil
end
local function scan(o)
for k, v in pairs(o:GetAttributes()) do
local lk = string.lower(k)
if not kg and kgName(lk) then
if type(v) == "number" and v > 0 then kg = v
elseif type(v) == "string" then kg = T.kgFromText(v) or tonumber((string.gsub(v, ",", ""))) end
end
if lk == "arabic" and not arabic and type(v) == "string" and v ~= "" and #v <= 40 and hasArabic(v) then arabic = v end
end
if o:IsA("StringValue") and string.lower(o.Name) == "arabic" and not arabic then
local v = o.Value
if v ~= "" and #v <= 40 and hasArabic(v) then arabic = v end
elseif (o:IsA("NumberValue") or o:IsA("IntValue")) and kgName(string.lower(o.Name)) and not kg and o.Value > 0 then
kg = o.Value
elseif o:IsA("StringValue") and kgName(string.lower(o.Name)) and not kg then
kg = T.kgFromText(o.Value) or tonumber((string.gsub(o.Value, ",", "")))
elseif (o:IsA("TextLabel") or o:IsA("TextButton")) and not kg then
kg = T.kgFromText(o.Text)
end
end
scan(inst)
if root and root ~= inst then scan(root) end
do
local p = inst.Parent
for _ = 1, 3 do
if p and p ~= workspace and p ~= game then
for k, v in pairs(p:GetAttributes()) do
if not kg and kgName(string.lower(k)) and type(v) == "number" and v > 0 then kg = v end
end
p = p.Parent
end
end
end
local n = 0
for _, d in ipairs(inst:GetDescendants()) do
n = n + 1
if n > 300 then break end
scan(d)
if arabic and kg then break end
end
if not kg then
local function bill(t)
local rec = t and T.billText[t]
if rec then
for lb in pairs(rec) do
if lb.Parent and not kg then kg = T.kgFromText(lb.Text) end
end
end
end
bill(inst)
bill(root)
if inst:IsA("Model") then
bill(inst.PrimaryPart)
bill(inst:FindFirstChild("HumanoidRootPart"))
bill(inst:FindFirstChild("Head"))
end
local pc = 0
for _, d in ipairs(inst:GetDescendants()) do
if d:IsA("BasePart") then
pc += 1
if pc > 40 then break end
bill(d)
end
end
end
c = { t = now, arabic = arabic, kg = kg }
T.factsCache[inst] = c
return c
end
local function createMarker(radar, adornee)
local bw, bh = T.markerBox()
local ts = state.hudSize
if radar.markSize then ts, bw, bh = radar.markSize, 340, radar.markSize * 3 end
local bb = make("BillboardGui", {
Name = radar.key, Size = UDim2.fromOffset(bw, bh), StudsOffset = Vector3.new(0, 3, 0),
AlwaysOnTop = true, Adornee = adornee, MaxDistance = math.huge,
}, markerFolder)
local label = make("TextLabel", {
Name = "KeepColor", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
TextColor3 = Color3.new(1, 1, 1), TextSize = ts, Font = FONT, TextWrapped = false,
RichText = true, TextStrokeTransparency = radar.markSize and 0 or 0.25, TextStrokeColor3 = Color3.new(0, 0, 0),
}, bb)
return { gui = bb, label = label }
end
T.ghosts = {}
function T.ghostStep(radar, entries, visible, origin, fwd, right, now, limit)
local G = T.ghosts
local n0 = #visible
for i = 1, n0 do
local e = visible[i]
if not e.ghost then
local g = G[e.inst]
if not g then g = {} G[e.inst] = g end
g.e, g.pos, g.last = e, e.root.Position, now
g.dead = T.isDead(e.inst)
end
end
for inst, g in pairs(G) do
local gone = not inst:IsDescendantOf(workspace)
if not gone then
if g.dead then G[inst] = nil end
else
local drop = g.dead or now - g.last > 60 or (g.pos - origin).Magnitude < 100
if not drop then
for i = 1, n0 do
local e = visible[i]
if not e.ghost and e.name == g.e.name and (e.root.Position - g.pos).Magnitude < 150 then drop = true break end
end
end
if drop then
if g.part then g.part:Destroy() end
G[inst] = nil
else
if not g.part then
local pt = Instance.new("Part")
pt.Anchored, pt.CanCollide, pt.CanQuery, pt.CanTouch = true, false, false, false
pt.Transparency, pt.Size, pt.Position = 1, Vector3.new(1, 1, 1), g.pos
pt.Parent = workspace
g.part = pt
local ge = table.clone(g.e)
ge.ghost, ge.inst, ge.root = true, pt, pt
g.ge = ge
end
local ge = g.ge
ge.distance = (g.pos - origin).Magnitude
if ge.distance <= limit and passFilters(radar, ge) then
ge.arrow = directionArrow(fwd, right, origin, g.pos)
visible[#visible + 1] = ge
end
end
end
end
end
function T.nextGhostPos()
local list = {}
for _, g in pairs(T.ghosts) do
if g.part then list[#list + 1] = g.pos end
end
if #list == 0 then return nil end
T.gi = (T.gi or 0) + 1
return list[(T.gi % #list) + 1]
end
function T.strongDhab(e)
local inst = e.inst
if not inst then return false end
if CollectionService:HasTag(inst, CONFIG.DhabTag) then return true end
return matches(inst.Name, CONFIG.NamePatterns.dhab) and not matches(inst.Name, SHOP_WORDS)
end
function updateRadar(radar)
local myRoot = getRootPart()
if not myRoot then
radar.status.Text = radar.short .. ": بانتظار الشخصية"
radar.visible = {}
clearMarkers(radar)
return
end
if radar.hasRarity then T.infoBudget = 12 end
local entries, hint = radar.collect()
-- تدوير نقطة البداية كل دورة حتى لا يتجوّع أي كائن (الميزانية محدودة)
if radar.hasRarity and #entries > 1 then
local n = #entries
T.rr = ((T.rr or 0) + 17) % n
local re = table.create(n)
for k = 1, n do re[k] = entries[(k + T.rr - 1) % n + 1] end
entries = re
end
local fwd, right = cameraBasis()
local limit = state.range
if radar.fixedRange then limit = radar.fixedRange end
local origin = myRoot.Position
local now = os.clock()
local visible = {}
for _, e in ipairs(entries) do
local d = (e.root.Position - origin).Magnitude
-- هستيريسز: الهدف الظاهر حالياً يبقى حتى يتجاوز المدى بـ 40 م لمنع الوميض عند الحافة
local lim = (radar.markerMap[e.inst] and not radar.hasRarity) and (limit + 40) or limit
if d <= lim then
if radar.hasRarity then
if not T.firstSeen[e.inst] then T.firstSeen[e.inst] = now end
T.updateMove(e, now)
-- الجامد غير الحي (جدار/طاولة/قفص) ما يستاهل فحص ثقيل
if T.lifeCached(e.inst, now) or T.isMoving(e, now) or T.strongDhab(e) then
applyDhabInfo(e)
else
e.skip = true
end
if not e.skip then T.nameInfo[e.name] = { color = e.color } end
end
local showIt = true
if radar.hasRarity and (e.skip or (not e.evidence) or (not e.creature and not T.isMoving(e, now) and not T.strongDhab(e))) then showIt = false end
if showIt and radar.hasRarity and d < 30 then
local mv = myRoot.AssemblyLinearVelocity
if mv.Magnitude > 8 and (e.root.AssemblyLinearVelocity - mv).Magnitude < 12 then showIt = false end
end
if showIt and passFilters(radar, e) then
e.distance = d
e.arrow = directionArrow(fwd, right, origin, e.root.Position)
table.insert(visible, e)
end
end
end
if radar.hasRarity then T.ghostStep(radar, entries, visible, origin, fwd, right, now, limit) end
table.sort(visible, function(a, b) return a.distance < b.distance end)
radar.visible = visible
if #entries == 0 then
radar.status.Text = radar.short .. ": " .. (hint or "لا أهداف")
else
local n = visible[1]
if n then
radar.status.Text = ("%s: %d  •  الأقرب %d م %s"):format(radar.short, #visible, math.floor(n.distance + 0.5), n.arrow)
else
radar.status.Text = radar.short .. ": لا أهداف بالمدى"
end
end
local alive = {}
-- قائمة العرض الموحّدة: العلامة والخط يشتغلون ويطفون مع بعض على نفس الشرط
local mlist = visible
if radar.hasRarity then
mlist = {}
if radar.markers and state.espOn then
for _, e in ipairs(visible) do
if e.distance <= T.DHAB_HIDE and #mlist < CONFIG.MaxMarkers then mlist[#mlist + 1] = e end
end
end
radar.shown = mlist
end
if radar.markers and state.espOn and not radar.noMarkers then
local bw, bh = T.markerBox()
local wantTs = state.hudSize
if radar.markSize then wantTs, bw, bh = radar.markSize, 340, radar.markSize * 3 end
for i, e in ipairs(mlist) do
if i > CONFIG.MaxMarkers then break end
alive[e.inst] = true
local m = radar.markerMap[e.inst]
if not m or not m.gui.Parent then
m = createMarker(radar, e.root)
radar.markerMap[e.inst] = m
end
m.last = now
if m.gui.Adornee ~= e.root then m.gui.Adornee = e.root end
m.entry = e
local dist = math.floor(e.distance + 0.5)
local txt
if e.rarity then
local sz
do
local okK, facts = pcall(T.dhabFacts, e.inst, e.root)
local kg = okK and facts and facts.kg or nil
if kg then e.kgVal = kg end
if e.kgVal then sz = T.fmtKg(e.kgVal)
elseif e.hasSize and e.sizeText and e.sizeText ~= "?" then sz = esc(e.sizeText) end
end
if sz and e.big then sz = '<font color="#FF9628">' .. sz .. "</font>" end
local line2 = sz and ("حجم " .. sz .. " . " .. dist) or ("المسافة " .. dist)
local nmSrc = e.typeName or e.dispName
local nm = (nmSrc and hasArabic(nmSrc)) and esc(nmSrc) or nil
txt = (nm or e.rarityLabel) .. "\n" .. line2
else
if radar.markSize then
local dtxt = dist >= 1000 and string.format("%.1f كم", dist / 1000) or (dist .. " م")
txt = esc(e.name) .. "\n" .. dtxt
else
txt = ("%s · %d م"):format(esc(e.name), dist)
end
end
if m.label.Text ~= txt and (not m.txtT or now - m.txtT > 0.15) then
m.label.Text = txt
m.txtT = now
end
m.label.TextColor3 = entryColor(e)
if m.label.TextSize ~= wantTs then
m.label.TextSize = wantTs
m.gui.Size = UDim2.fromOffset(bw, bh)
end
end
end
for inst, m in pairs(radar.markerMap) do
if not alive[inst] then
local ad = m.gui.Adornee
if not ad or not ad.Parent or not m.last or now - m.last > (radar.hasRarity and 0.3 or 2) or (m.entry and T.isDead(m.entry.inst)) then
m.gui:Destroy()
radar.markerMap[inst] = nil
end
end
end
end
end
local function applyHudSize()
local bw, bh = T.markerBox()
for _, radar in ipairs(radars) do
if not radar.markSize then
for _, m in pairs(radar.markerMap) do
m.label.TextSize = state.hudSize
m.gui.Size = UDim2.fromOffset(bw, bh)
end
end
end
end
local drawHud
do
local tracerLines = {}
local function getTracer(i)
local f = tracerLines[i]
if not f then
f = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, Visible = false, ZIndex = 2000,
BackgroundTransparency = 0,
}, tracerGui)
tracerLines[i] = f
end
return f
end
function drawHud()
local rc = Color3.fromHSV((os.clock() * 0.5) % 1, 0.8, 1)
for dot in pairs(T.rainbow) do
if dot.Parent then dot.BackgroundColor3 = rc else T.rainbow[dot] = nil end
end
for _, m in pairs(dhabRadar.markerMap) do
if m.entry and m.entry.rarity == "rainbow" then m.label.TextColor3 = rc end
end
end
local fovCircle = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0,
Visible = false, ZIndex = 3000,
}, tracerGui)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, fovCircle)
addStroke(fovCircle, Color3.new(1, 1, 1), 1.5, 0.15)
-- مركز الضب الفعلي: حدود الأجزاء المرئية فقط (بدون أجزاء شفافة أو مجسّات ضخمة)، ويُحدَّث كل ثانية كإزاحة عن الجذر
local centerCache = setmetatable({}, { __mode = "k" })
local function entryCenter(e)
local root = e.root
if not e.inst:IsA("Model") then return root.Position end
local c = centerCache[e.inst]
local now = os.clock()
if (not c or now - c.t > 1) and (T.centerBudget or 0) > 0 then
T.centerBudget -= 1
local lo, hi
for _, d in ipairs(e.inst:GetDescendants()) do
if d:IsA("BasePart") and d.Transparency < 0.9 then
local sz = d.Size
if math.max(sz.X, sz.Y, sz.Z) < 60 then
local cf = d.CFrame
local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
local h = Vector3.new(
math.abs(r.X) * sz.X + math.abs(u.X) * sz.Y + math.abs(l.X) * sz.Z,
math.abs(r.Y) * sz.X + math.abs(u.Y) * sz.Y + math.abs(l.Y) * sz.Z,
math.abs(r.Z) * sz.X + math.abs(u.Z) * sz.Y + math.abs(l.Z) * sz.Z) / 2
local p1, p2 = cf.Position - h, cf.Position + h
lo = lo and Vector3.new(math.min(lo.X, p1.X), math.min(lo.Y, p1.Y), math.min(lo.Z, p1.Z)) or p1
hi = hi and Vector3.new(math.max(hi.X, p2.X), math.max(hi.Y, p2.Y), math.max(hi.Z, p2.Z)) or p2
end
end
end
local loff = Vector3.zero
if lo and hi then loff = root.CFrame:PointToObjectSpace((lo + hi) / 2) end
c = { t = now, loff = loff }
centerCache[e.inst] = c
end
if not c then return root.Position end
-- الإزاحة بإحداثيات الجذر المحلية: الخط يتبع بطن الضب حتى لو لف أو تحرك
return root.CFrame:PointToWorldSpace(c.loff)
end
local function drawTracers()
local used = 0
T.centerBudget = 3
-- الحاوية تبقى حيّة وفوق كل واجهات اللعبة (لو انحذفت أو غيّرت اللعبة ترتيبها نعيدها)
if tracerGui.Parent ~= playerGui then pcall(function() tracerGui.Parent = playerGui end) end
if not tracerGui.Enabled then tracerGui.Enabled = true end
if tracerGui.DisplayOrder < 2147483000 then tracerGui.DisplayOrder = 2147483000 end
local cam = workspace.CurrentCamera
local vp = tracerGui.AbsoluteSize
if cam and vp.X <= 0 then vp = cam.ViewportSize end
local showCircle = state.aimOn and state.fovCircle
fovCircle.Visible = showCircle == true
if showCircle then
local r = state.aimCircle
fovCircle.Size = UDim2.fromOffset(r * 2, r * 2)
fovCircle.Position = UDim2.fromOffset(vp.X / 2, vp.Y / 2)
end
if cam and state.espOn and state.tracersOn and dhabRadar.enabled then
-- الحساب كله بإحداثيات الكاميرا ثم يُحوَّل لإحداثيات الواجهة بنسبة المقاسين فلا تنزاح الخطوط
local cv = cam.ViewportSize
local kx, ky = vp.X / cv.X, vp.Y / cv.Y
local center = cv / 2
local m = 2
local origin = Vector2.new(cv.X / 2, cv.Y)
local o = Vector2.new(origin.X * kx, origin.Y * ky)
for _, e in ipairs(dhabRadar.shown or {}) do
if used >= CONFIG.MaxTracers then break end
if e.root and e.root.Parent then
local okE, err2 = pcall(function()
local okC, cpos = pcall(entryCenter, e)
local pt = cam:WorldToViewportPoint(okC and cpos or e.root.Position)
local p = Vector2.new(pt.X, pt.Y)
if pt.Z <= 0 then
local d = center - p
if d.Magnitude < 1 then d = Vector2.new(0, 1) end
p = center + d.Unit * 10000
end
local d = p - center
local sx = (math.abs(d.X) > 0) and ((center.X - m) / math.abs(d.X)) or math.huge
local sy = (math.abs(d.Y) > 0) and ((center.Y - m) / math.abs(d.Y)) or math.huge
p = center + d * math.min(sx, sy, 1)
p = Vector2.new(p.X * kx, p.Y * ky)
local diff = p - o
local len = diff.Magnitude
if len > 1 then
local mid = (o + p) / 2
used += 1
local f = getTracer(used)
f.BackgroundColor3 = entryColor(e)
f.Size = UDim2.fromOffset(len, 1)
f.Position = UDim2.fromOffset(mid.X, mid.Y)
f.Rotation = math.deg(math.atan2(diff.Y, diff.X))
f.Visible = true
end
end)
if not okE and not T.tracerWarned then
T.tracerWarned = true
warn("[skrob] tracer: " .. tostring(err2))
end
end
end
end
for i = used + 1, #tracerLines do tracerLines[i].Visible = false end
end
pcall(function() RunService:UnbindFromRenderStep("skrob_Tracers") end)
RunService:BindToRenderStep("skrob_Tracers", Enum.RenderPriority.Camera.Value + 1, function() pcall(drawTracers) end)
track({ Disconnect = function() pcall(function() RunService:UnbindFromRenderStep("skrob_Tracers") end) end })
end
-- تحميل المناطق البعيدة (StreamingEnabled): مسح دائري 16 اتجاه × 4 حلقات حتى نصف قطر المدى (2000)
-- كل طلب في مهمة منفصلة بمهلة ثانية حتى لا يتجمد الحلقة، وتقل الحمولة (طلب كل 0.2 ثانية)
task.spawn(function()
-- شبكة نقاط حول اللاعب من حدّ تحميل اللعبة حتى المدى (2000)، كل ~300 خطوة نقطة، فيتحمّل أي ضب يرسبن بالمنطقة فوراً
local offs, offsKey = {}, nil
local idx, streamBusy = 0, 0
local hbDt = 1 / 60
-- متوسط زمن الإطار (ناعم): التحميل البعيد يتوقف تلقائياً إذا الجهاز تحت 40 إطار/ثانية ويرجع لما يتحسن
track(RunService.Heartbeat:Connect(function(dt) hbDt = hbDt * 0.9 + dt * 0.1 end))
local function rebuild()
local okR, base = pcall(function() return workspace.StreamingTargetRadius end)
base = (okR and typeof(base) == "number") and base or 500
local from = math.clamp(base * 0.85, 250, state.range - 200)
offs = {}
local r = from
while r <= state.range + 1 do
local n = math.max(8, math.ceil(2 * math.pi * r / 300))
for i = 0, n - 1 do
local a = (i / n) * 2 * math.pi + r * 0.001
offs[#offs + 1] = Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
end
r += 330
end
offsKey = state.range
end
while gui.Parent do
local okS, streaming = pcall(function() return workspace.StreamingEnabled end)
if okS and streaming == true and state.farStream and dhabRadar.enabled then
local root = getRootPart()
if offsKey ~= state.range or #offs == 0 then rebuild() end
local gp = root and T.nextGhostPos and T.nextGhostPos() or nil
if gp and streamBusy < 2 and hbDt < 0.025 then
streamBusy += 1
task.spawn(function()
pcall(function() player:RequestStreamAroundAsync(gp, 0.6) end)
streamBusy -= 1
end)
end
if root and #offs > 0 then
for _ = 1, 1 do
if streamBusy >= 3 or hbDt > 0.025 then break end
idx = idx % #offs + 1
local pos = root.Position + offs[idx]
streamBusy += 1
task.spawn(function()
pcall(function() player:RequestStreamAroundAsync(pos, 0.6) end)
streamBusy -= 1
end)
end
end
end
task.wait(hbDt > 0.02 and 0.6 or 0.35)
end
end)
pcall(function() RunService:UnbindFromRenderStep("skrob_Magic") end)
pcall(function() if typeof(_G) == "table" and typeof(_G.skrob_Magic) == "table" then _G.skrob_Magic.get = nil end end)
local aimTarget, aimAcc = nil, 0
local function myExclude()
local ex = {}
local char = getCharacter()
if char then ex[#ex + 1] = char end
local hum = getHumanoid()
local seat = hum and hum.SeatPart
if seat then
local m = seat:FindFirstAncestorOfClass("Model")
while m and m.Parent and m.Parent:IsA("Model") do m = m.Parent end
if m then ex[#ex + 1] = m end
end
return ex
end
-- فحص رؤية صارم: أي جدار/صخرة/شجرة/تضاريس بين الكاميرا والنقطة = غير ظاهر (بدون أي استثناء للمسافة)
local function canSeePoint(cam, pos, base)
local origin = cam.CFrame.Position
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local ex = table.clone(base)
for _ = 1, 12 do
params.FilterDescendantsInstances = ex
local res = workspace:Raycast(origin, pos - origin, params)
if not res then return true end
local part = res.Instance
if part:IsA("Terrain") then return false end
local pm = part:FindFirstAncestorOfClass("Model")
local living = pm and (pm:FindFirstChildOfClass("Humanoid") or pm:FindFirstChildOfClass("AnimationController")) ~= nil
if living then
ex[#ex + 1] = pm
elseif part.Transparency >= 0.9 or (not part.CanCollide and part.Transparency >= 0.5) then
ex[#ex + 1] = part
else
return false
end
end
return false
end
T.velTrack = setmetatable({}, { __mode = "k" })
function T.targetVel(root)
local now = os.clock()
local t = T.velTrack[root]
local av = root.AssemblyLinearVelocity
if not t then
T.velTrack[root] = { pos = root.Position, time = now, vel = av }
return av
end
local dt = now - t.time
if dt >= 0.05 then
t.vel = t.vel:Lerp((root.Position - t.pos) / dt, 0.5)
t.pos, t.time = root.Position, now
end
if av.Magnitude > t.vel.Magnitude then return av end
return t.vel
end
T.headCache = setmetatable({}, { __mode = "k" })
function T.headPart(inst)
local c = T.headCache[inst]
if c ~= nil then
if c == false then return nil end
if c.Parent then return c end
end
local found = false
if inst:IsA("Model") then
for _, d in ipairs(inst:GetDescendants()) do
if d:IsA("BasePart") then
local n = string.lower(d.Name)
if string.find(n, "head", 1, true) or string.find(n, "skull", 1, true) then found = d break end
end
end
end
T.headCache[inst] = found
return found or nil
end
function T.bbox(e)
local ok, cf, size = pcall(function()
if e.inst:IsA("Model") then return e.inst:GetBoundingBox() end
return e.inst.CFrame, e.inst.Size
end)
if ok then return cf, size end
return nil, nil
end
-- نقطة الرأس: جزء اسمه Head/Skull إن وجد، وإلا تقدير طرف الجسم الأمامي
function T.headPoint(e, cf, size)
local hp = T.headPart(e.inst)
if hp then return hp.Position end
if cf and size then
local axis, half
if size.X >= size.Z then axis, half = cf.RightVector, size.X / 2 else axis, half = cf.LookVector, size.Z / 2 end
local v = T.targetVel(e.root)
local flat = Vector3.new(v.X, 0, v.Z)
local sign
if flat.Magnitude > 1 then
sign = (flat:Dot(axis) >= 0) and 1 or -1
else
sign = (e.root.CFrame.LookVector:Dot(axis) >= 0) and 1 or -1
end
return cf.Position + axis * sign * half * 0.85 + Vector3.new(0, size.Y * 0.1, 0)
end
return e.root.Position
end
local function aimPoints(e, raw)
local cf, size = T.bbox(e)
local head = T.headPoint(e, cf, size)
local center = cf and cf.Position or e.root.Position
local up = Vector3.new(0, size and size.Y or 2, 0)
local neck = head:Lerp(center, 0.4)
local b1, b2, b3 = center, center + up * 0.3, center - up * 0.2
local pts
if state.aimPart == "neck" then
pts = { neck, head, b1, b2, b3 }
elseif state.aimPart == "body" then
pts = { b1, b2, b3, neck, head }
else
pts = { head, neck, b1, b2, b3 }
end
if state.aimPredict then
local cam = workspace.CurrentCamera
if cam then
local dist = (e.root.Position - cam.CFrame.Position).Magnitude
local v = T.targetVel(e.root)
if v.Magnitude > 0.5 and v.Magnitude < 200 then
local lead = v * math.clamp(dist / 2500, 0, 0.3)
for i, p in ipairs(pts) do pts[i] = p + lead end
end
end
end
-- رفع التصويب فوق الرأس بشوي: تعويض نزول الرصاصة مع المسافة (لا يُطبّق على الرصاص السحري)
if not raw and state.aimLift > 0 then
local cam2 = workspace.CurrentCamera
if cam2 then
local dist2 = (e.root.Position - cam2.CFrame.Position).Magnitude
local up = Vector3.new(0, state.aimLift * (0.1 + dist2 * 0.0006), 0)
for i, p in ipairs(pts) do pts[i] = p + up end
end
end
return pts
end
local function visiblePoint(e, cam, base, center, radius)
local ex = table.clone(base)
ex[#ex + 1] = e.inst
local pts = aimPoints(e)
local function check(p)
local v = cam:WorldToViewportPoint(p)
if v.Z <= 0 then return nil end
local d = (Vector2.new(v.X, v.Y) - center).Magnitude
if d <= radius and canSeePoint(cam, p, ex) then return d end
return nil
end
if state.aimHead then
local d = check(pts[1])
if d then return pts[1], d end
end
local bestPt, bestD
for i = 1, #pts do
if not (state.aimHead and i == 1) then
local d = check(pts[i])
if d and (not bestD or d < bestD) then bestPt, bestD = pts[i], d end
end
end
return bestPt, bestD
end
local function findAimTarget()
local cam = workspace.CurrentCamera
local myRoot = getRootPart()
if not cam or not myRoot then return nil end
local entries = dhabRadar.collect()
local center = cam.ViewportSize / 2
local base = myExclude()
local best, bestD
for _, e in ipairs(entries) do
applyDhabInfo(e)
local allowed = not e.skip and not T.isDead(e.inst) and T.isMoving(e, os.clock()) and e.evidence and passFilters(dhabRadar, e)
if allowed and e.root.Parent then
local dist = (e.root.Position - myRoot.Position).Magnitude
if dist <= state.aimRange then
local pt, d = visiblePoint(e, cam, base, center, state.aimCircle)
if pt and (not bestD or d < bestD) then best, bestD = e, d end
end
end
end
return best
end
local function aimStep(dt)
if not state.aimOn then
aimTarget = nil
T.lastLocked = nil
return
end
aimAcc += dt
if aimAcc >= 0.06 then
aimAcc = 0
if not aimTarget then aimTarget = findAimTarget() end
end
local cam = workspace.CurrentCamera
local mr = getRootPart()
if cam and aimTarget and aimTarget.root.Parent and not T.isDead(aimTarget.inst)
and (not mr or (aimTarget.root.Position - mr.Position).Magnitude <= state.aimRange + 50) then
T.targetVel(aimTarget.root)
local pt = visiblePoint(aimTarget, cam, myExclude(), cam.ViewportSize / 2, state.aimCircle * 1.4)
if pt then
local goal = CFrame.lookAt(cam.CFrame.Position, pt)
if T.lastLocked ~= aimTarget then
T.lastLocked = aimTarget
cam.CFrame = goal
else
cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(state.aimSmooth / 100, 0.02, 1))
end
else
aimTarget = nil
T.lastLocked = nil
end
else
aimTarget = nil
T.lastLocked = nil
end
end
RunService:BindToRenderStep(AIM_BIND, Enum.RenderPriority.Camera.Value + 1, function(dt)
pcall(aimStep, dt)
end)
-- ===== الرصاص السحري: أي طلقة تنطلق (حتى للسماء) تتحول للضب الأقرب لمنتصف الشاشة =====
T.mg = { t = 0, v = nil }
T.hitPtCache = setmetatable({}, { __mode = "k" })
function T.hitPoint(e)
local inst = e.inst
if not inst or not inst.Parent then return e.root.Position end
if inst:IsA("BasePart") then return inst.Position end
local now = os.clock()
local c = T.hitPtCache[inst]
local part
if c and c.part.Parent and now - c.t < 1.5 and c.part:IsDescendantOf(inst) then
part = c.part
else
local best, bv
for _, d in ipairs(inst:GetDescendants()) do
if d:IsA("BasePart") and d.CanQuery and d.Transparency < 0.95 then
local sz = d.Size
if math.max(sz.X, sz.Y, sz.Z) < 60 then
local vol = sz.X * sz.Y * sz.Z
if not bv or vol > bv then best, bv = d, vol end
end
end
end
part = best or e.root
T.hitPtCache[inst] = { t = now, part = part }
end
return part.Position
end
function T.magicTarget()
local now = os.clock()
if now - T.mg.t < 0.05 then return T.mg.v end
-- الفارم الجوي: الرصاص السحري دائماً على ضب الفارم الحالي (حتى لو واقف)
if state.farmOn and T.farmTarget and T.farmTarget.root.Parent and T.farmTarget.inst.Parent and not T.isDead(T.farmTarget.inst) then
local fe = T.farmTarget
local okp, hp = pcall(T.farmAimPt, fe)
T.mg.t, T.mg.v = now, { inst = fe.inst, root = fe.root, pos = (okp and hp) or fe.root.Position }
return T.mg.v
end
T.mg.t, T.mg.v = now, nil
local cam = workspace.CurrentCamera
local myRoot = getRootPart()
if not cam or not myRoot then return nil end
local look = cam.CFrame.LookVector
local best, bestDot
for _, e in ipairs(dhabRadar.collect()) do
applyDhabInfo(e)
local offE = e.root.Parent and (e.root.Position - cam.CFrame.Position) or nil
-- البعيد عن مدى الرادار ما نتتبع حركته، فما نشترط الحركة عليه (عشان الرصاص يوصل لأي ضب حي مهما بعد)
local farOut = offE ~= nil and offE.Magnitude > state.range
local allowed = not e.skip and not T.isDead(e.inst) and (farOut or T.isMoving(e, now)) and e.evidence and passFilters(dhabRadar, e)
if allowed and e.root.Parent then
local off = offE
local dist = off.Magnitude
if dist <= state.magicRange and dist > 1 then
local dot = look:Dot(off.Unit)
if aimTarget and aimTarget == e then dot = dot + 10 end
if not bestDot or dot > bestDot then best, bestDot = e, dot end
end
end
end
if best then
local okh, pos = pcall(T.hitPoint, best)
if not okh or not pos then pos = best.root.Position end
T.mg.v = { inst = best.inst, root = best.root, pos = pos }
end
return T.mg.v
end
-- خط الطلقة المرئي (رصاصة ظاهرة من السلاح للهدف)
function T.magicTracer(toPos)
local now = os.clock()
if T.mgTr and now - T.mgTr < 0.04 then return end
T.mgTr = now
local char = player.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
local tool = char and char:FindFirstChildOfClass("Tool")
local h = tool and (tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true))
local from = h and h.Position or (root and root.Position + Vector3.new(0, 1.5, 0))
if not from then return end
local len = (toPos - from).Magnitude
if len < 1 then return end
len = math.min(len, 3000)
local p = Instance.new("Part")
p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
p.Material = Enum.Material.Neon
p.Color = Color3.fromRGB(255, 200, 60)
p.Size = Vector3.new(0.2, 0.2, len)
p.CFrame = CFrame.lookAt(from, toPos) * CFrame.new(0, 0, -len / 2)
p.Parent = workspace
game:GetService("Debris"):AddItem(p, 0.15)
end
function T.installMagic()
local MG = (typeof(_G) == "table") and _G or nil
if not MG then return false end
local M = MG.skrob_Magic
if not M then M = {}; MG.skrob_Magic = M end
M.get = function()
if not state.magicOn then return nil end
if os.clock() - (T.mgFire or 0) > 0.7 then return nil end
return T.magicTarget()
end
M.tracer = function(pos) end
-- نافذة الإطلاق: التحويل يشتغل فقط لحظة الإطلاق (عشان ما يتدخل بالكاميرا)
if not T.mgHB then
T.mgHB = true
T.mgFire = 0
local cur, conn, acc = nil, nil, 0
track(UserInputService.InputBegan:Connect(function(input, processed)
local t = input.UserInputType
if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 or (t == Enum.UserInputType.Touch and processed) or input.KeyCode == Enum.KeyCode.ButtonR2 then
T.mgFire = os.clock()
end
end))
track(RunService.Heartbeat:Connect(function(dt)
if state.magicOn and (UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2)) then
T.mgFire = os.clock()
end
acc += dt
if acc < 0.25 then return end
acc = 0
local char = player.Character
local tool = char and char:FindFirstChildOfClass("Tool")
if tool == cur then return end
if conn then pcall(function() conn:Disconnect() end) conn = nil end
cur = tool
if tool then
conn = tool.Activated:Connect(function()
T.mgFire = os.clock()
end)
end
end))
end
if M.installed then
if state.magicMouse then pcall(T.installMagicMouse) end
return true
end
if typeof(hookmetamethod) ~= "function" or typeof(getnamecallmethod) ~= "function" then return false end
local isMine = (typeof(checkcaller) == "function") and checkcaller or function() return false end
local function wrap(f)
if typeof(newcclosure) == "function" then return newcclosure(f) end
return f
end
local setNC = (typeof(setnamecallmethod) == "function") and setnamecallmethod or nil
local canSkip = typeof(getcallingscript) == "function"
local minLen = canSkip and 15 or 40
local function skipCaller()
if not canSkip then return false end
local ok2, sc = pcall(getcallingscript)
if not ok2 or typeof(sc) ~= "Instance" then return false end
local n = sc:GetFullName()
return string.find(n, "PlayerModule", 1, true) ~= nil or string.find(n, "CoreGui", 1, true) ~= nil or string.find(n, "CoreScripts", 1, true) ~= nil
end
local ok = pcall(function()
local oldNC
oldNC = hookmetamethod(game, "__namecall", wrap(function(self, ...)
local method = getnamecallmethod()
if M.get and not M.busy and os.clock() - (T.mgFire or 0) < 0.7 and not isMine() then
local isRay = (self == workspace) and (method == "Raycast" or method == "FindPartOnRayWithWhitelist" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRay")
local isCamRay = (method == "ViewportPointToRay" or method == "ScreenPointToRay") and self == workspace.CurrentCamera
if (isRay or isCamRay) and not skipCaller() then
M.busy = true
local override, camTgt
local args = { ... }
pcall(function()
local char = Players.LocalPlayer and Players.LocalPlayer.Character
local tool = char and char:FindFirstChildOfClass("Tool")
if not tool then return end
local hum0 = char:FindFirstChildOfClass("Humanoid")
if hum0 and hum0.SeatPart then return end
local tgt = M.get()
if not tgt then return end
if isCamRay then
camTgt = tgt
return
end
local origin, dir
if method == "Raycast" then
origin, dir = args[1], args[2]
elseif typeof(args[1]) == "Ray" then
origin, dir = args[1].Origin, args[1].Direction
end
if typeof(origin) ~= "Vector3" or typeof(dir) ~= "Vector3" or dir.Magnitude < minLen then return end
local cam = workspace.CurrentCamera
local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true)
local head = char:FindFirstChild("Head")
local near = (cam and (origin - cam.CFrame.Position).Magnitude < 25)
or (handle and (origin - handle.Position).Magnitude < 30)
or (head and (origin - head.Position).Magnitude < 25)
if not near then return end
if cam and dir.Unit:Dot(cam.CFrame.LookVector) < 0.35 then return end
-- نمدّ طول الشعاع ليوصل للضب مهما كان بعيد (قبل كان يفشل لو الضب أبعد من مدى السلاح)
local off = tgt.pos - origin
local newDir = off.Unit * math.max(dir.Magnitude, off.Magnitude + 60)
if method == "Raycast" then
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Include
rp.FilterDescendantsInstances = { tgt.inst }
override = { true, origin, newDir, rp }
else
override = { false, Ray.new(origin, newDir), { tgt.inst } }
end
M.tracer(tgt.pos)
end)
M.busy = false
if override then
if setNC then setNC(method) end
if override[1] then return oldNC(self, override[2], override[3], override[4]) end
return workspace.FindPartOnRayWithWhitelist(workspace, override[2], override[3])
end
if camTgt then
if setNC then setNC(method) end
local r = oldNC(self, ...)
if typeof(r) == "Ray" then
return Ray.new(r.Origin, (camTgt.pos - r.Origin).Unit * r.Direction.Magnitude)
end
return r
end
end
if setNC then setNC(method) end
end
return oldNC(self, ...)
end))
end)
if ok then M.installed = true end
if ok and state.magicMouse then pcall(T.installMagicMouse) end
return ok
end
-- هوك الماوس (Mouse.Hit/Target): اختياري ومطفي افتراضياً لأنه أكثر شي يسبب فصل
function T.installMagicMouse()
local MG = (typeof(_G) == "table") and _G or nil
if not MG or not state.magicMouse then return false end
local M = MG.skrob_Magic
if not M or not M.get then return false end
if M.idxDone then return true end
if typeof(hookmetamethod) ~= "function" then return false end
local isMine = (typeof(checkcaller) == "function") and checkcaller or function() return false end
local function wrap(f)
if typeof(newcclosure) == "function" then return newcclosure(f) end
return f
end
local ok = pcall(function()
local oldIdx
oldIdx = hookmetamethod(game, "__index", wrap(function(self, key)
if (key == "Hit" or key == "Target" or key == "UnitRay") and not M.inIdx and M.get
and os.clock() - (T.mgFire or 0) < 0.45 and not isMine() then
M.inIdx = true
local res
pcall(function()
if typeof(self) ~= "Instance" or not self:IsA("Mouse") then return end
local char = Players.LocalPlayer and Players.LocalPlayer.Character
local tool = char and char:FindFirstChildOfClass("Tool")
if not tool then return end
local hum0 = char:FindFirstChildOfClass("Humanoid")
if hum0 and hum0.SeatPart then return end
local tgt = M.get()
if not tgt then return end
if key == "Hit" then
res = CFrame.new(tgt.pos)
elseif key == "Target" then
res = tgt.root
else
local real = oldIdx(self, "UnitRay")
if typeof(real) == "Ray" then res = Ray.new(real.Origin, (tgt.pos - real.Origin).Unit) end
end
end)
M.inIdx = false
if res ~= nil then return res end
end
return oldIdx(self, key)
end))
end)
if ok then M.idxDone = true end
return ok
end
local carFlags, lastSeat, getCar, carStep, padsReset
do
local controlsModule = nil
local controlsTried = 0
local function getMoveVector()
if not controlsModule and os.clock() - controlsTried > 3 then
controlsTried = os.clock()
pcall(function()
local ps = player:FindFirstChild("PlayerScripts")
local pm = ps and ps:FindFirstChild("PlayerModule")
if pm then controlsModule = require(pm):GetControls() end
end)
end
if controlsModule then
local ok, v = pcall(function() return controlsModule:GetMoveVector() end)
if ok and typeof(v) == "Vector3" then return v end
end
local x, z = 0, 0
if UserInputService:IsKeyDown(Enum.KeyCode.D) then x += 1 end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then x -= 1 end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then z += 1 end
if UserInputService:IsKeyDown(Enum.KeyCode.W) then z -= 1 end
return Vector3.new(x, 0, z)
end
carFlags = { up = false, down = false, nitro = false, fwd = false, back = false, drive = false, brake = false, stableTap = false, jumpTap = false }
lastSeat = nil
function getCar()
local hum = getHumanoid()
local seat = hum and hum.SeatPart
if not seat then return nil, nil, hum end
local root = seat.AssemblyRootPart or seat
if not root or root.Anchored then return nil, nil, hum end
return seat, root, hum
end
local function padButton(text, flagKey, key, iconName)
local b = make("TextButton", {
Size = UDim2.fromOffset(62, 62), AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(state["pad" .. key .. "X"], state["pad" .. key .. "Y"]),
BackgroundColor3 = THEME.RowSel, BackgroundTransparency = 0.15,
Text = text, TextColor3 = THEME.Text, TextSize = 22, Font = FONT, AutoButtonColor = false,
ZIndex = 3501, Visible = false,
}, gui)
addCorner(b, 31)
addStroke(b, THEME.Accent, 1.5, 0.3)
if iconName then
local isz = (key == "Up" or key == "Down") and 30 or (key == "Nitro" and 38 or 24)
local ic = T.icon(iconName, b, isz, THEME.Text, THEME.Cyan)
ic.Name = "PadIcon"
ic.AnchorPoint = Vector2.new(0.5, 0.5)
ic.Position = UDim2.fromScale(0.5, text ~= "" and 0.34 or 0.5)
if text ~= "" then
b.TextYAlignment = Enum.TextYAlignment.Bottom
make("UIPadding", { PaddingBottom = UDim.new(0, 6) }, b)
end
end
b.InputBegan:Connect(function(input)
if isPointer(input) and not state.padEdit then
carFlags[flagKey] = true
local c
c = input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
carFlags[flagKey] = false
c:Disconnect()
end
end)
end
end)
local startPos
makeDragger(b, function() startPos = b.Position end, function(d)
if state.padEdit and startPos then
local sz = gui.AbsoluteSize
if sz.X > 0 and sz.Y > 0 then
b.Position = UDim2.fromScale(math.clamp(startPos.X.Scale + d.X / sz.X, 0.04, 0.96),
math.clamp(startPos.Y.Scale + d.Y / sz.Y, 0.06, 0.94))
end
end
end, function()
if state.padEdit then
state["pad" .. key .. "X"] = b.Position.X.Scale
state["pad" .. key .. "Y"] = b.Position.Y.Scale
end
end)
T.regPad(key, b)
return b
end
local padUp = padButton("", "up", "Up", "chev_up")
local padDown = padButton("", "down", "Down", "chev_down")
local padNitro = padButton("", "nitro", "Nitro", "bolt")
local padFwd = padButton("أمام", "fwd", "Fwd", "arrow_up")
local padBack = padButton("خلف", "back", "Back", "arrow_down")
padFwd.TextSize, padBack.TextSize = 13, 13
local padDrive = padButton("امش", "drive", "Drive", "arrow_up")
padDrive.Size = UDim2.fromOffset(84, 124)
padDrive.TextSize = 18
padDrive.PadIcon.Size = UDim2.fromOffset(44, 44)
padDrive.PadIcon.Position = UDim2.fromScale(0.5, 0.4)
padDrive.BackgroundTransparency = 0.35
local padStable = padButton("ثبات", "stableTap", "Stable", "compass")
padStable.TextSize = 12
padStable.PadIcon.Size = UDim2.fromOffset(22, 22)
padStable.PadIcon.Position = UDim2.fromScale(0.5, 0.27)
local stablePrev = false
padStable.BackgroundTransparency = 0.25
local padJump = padButton("قفز", "jumpTap", "Jump", "chev_up2")
padJump.TextSize = 15
local jumpPrev = false
local padBrake = padButton("وقوف", "brake", "Brake", "stop")
padBrake.Size = UDim2.fromOffset(84, 70)
padBrake.TextSize = 16
padBrake.PadIcon.Size = UDim2.fromOffset(28, 28)
padBrake.BackgroundTransparency = 0.35
local dc = padDrive:FindFirstChildOfClass("UICorner")
if dc then dc.CornerRadius = UDim.new(0, 22) end
function padsReset()
for _, p in ipairs({ { padUp, "Up" }, { padDown, "Down" }, { padNitro, "Nitro" }, { padFwd, "Fwd" }, { padBack, "Back" }, { padDrive, "Drive" }, { padBrake, "Brake" }, { padStable, "Stable" }, { padJump, "Jump" } }) do
p[1].Position = UDim2.fromScale(state["pad" .. p[2] .. "X"], state["pad" .. p[2] .. "Y"])
end
end
function T.classicSteer(seat, mv, dt)
local steer = 0
if seat:IsA("VehicleSeat") then steer = seat.SteerFloat end
if math.abs(steer) < 0.05 then steer = mv.X end
steer = math.clamp(steer, -1, 1)
if math.abs(steer) < 0.05 then return 0 end
local spd = T.classicV or 0
local rate = 1.9 - 1.0 * math.clamp(spd / 250, 0, 1)
return -steer * rate * dt
end
function carStep(dt)
local seat, root, hum = getCar()
if hum and hum.SeatPart then lastSeat = hum.SeatPart end
if state.walkClassic then state.walkOn = true end
local hideAll = T.menuOpen == true
local ed = state.padEdit and not hideAll
local inCar = seat ~= nil and not hideAll
padUp.Visible, padDown.Visible = ed or (inCar and state.flyOn), ed or (inCar and state.flyOn)
padNitro.Visible = ed or (inCar and state.nitroOn)
padFwd.Visible, padBack.Visible = ed or (inCar and state.flyOn), ed or (inCar and state.flyOn)
padDrive.Visible = ed or (inCar and (state.walkOn or state.walkClassic) and not state.flyOn)
padBrake.Visible = padDrive.Visible
padJump.Visible = not hideAll and (state.jumpBtn or state.padEdit)
if carFlags.jumpTap and not jumpPrev and not state.padEdit and T.carKick then T.carKick() end
jumpPrev = carFlags.jumpTap
padStable.Visible = ed or inCar
if carFlags.stableTap and not stablePrev and not state.padEdit then state.stableOn = not state.stableOn end
stablePrev = carFlags.stableTap
padStable.BackgroundColor3 = state.stableOn and THEME.On or THEME.RowSel
local st = state.stableOn and "ثبات\nشغّال" or "ثبات\nمطفي"
if padStable.Text ~= st then padStable.Text = st end
if not seat then return end
if T.navBusy then return end
local cf = seat.CFrame
local fwd = cf.LookVector
local mass = root.AssemblyMass
local mv = getMoveVector()
if state.flyOn then
local cam = workspace.CurrentCamera
if cam then
local ccf = cam.CFrame
local dir = ccf.RightVector * mv.X + ccf.LookVector * (-mv.Z)
local up = 0
if carFlags.up or UserInputService:IsKeyDown(Enum.KeyCode.E) then up += 1 end
if carFlags.down or UserInputService:IsKeyDown(Enum.KeyCode.Q) then up -= 1 end
dir = dir + Vector3.new(0, up, 0) + fwd * ((carFlags.fwd and 1 or 0) - (carFlags.back and 1 or 0))
root.AssemblyLinearVelocity = dir * (math.min(state.flySpeed, 13) * 20)
root.AssemblyAngularVelocity = Vector3.zero
local flatS = Vector3.new(fwd.X, 0, fwd.Z)
local flatC = Vector3.new(ccf.LookVector.X, 0, ccf.LookVector.Z)
if flatS.Magnitude > 0.1 and flatC.Magnitude > 0.1 then
local ang = math.atan2(flatS:Cross(flatC).Y, flatS:Dot(flatC))
local rc = root.CFrame
local sc = cf
local relRot = (sc:Inverse() * rc).Rotation
local targetRot = CFrame.lookAt(Vector3.zero, flatS) * relRot
local nc = rc.Rotation:Lerp(targetRot, 0.35)
root.CFrame = CFrame.new(rc.Position) * CFrame.Angles(0, ang * 0.2, 0) * nc
end
end
return
end
if state.walkOn and carFlags.brake and not state.flyOn then
local cur = root.AssemblyLinearVelocity
if state.walkClassic then
-- فرملة تدريجية: تنقص السرعة بمعدل ثابت حتى الوقوف
local sp0 = math.sqrt(cur.X * cur.X + cur.Z * cur.Z)
local ns = math.max(0, sp0 - 300 * dt)
local k = sp0 > 0.01 and (ns / sp0) or 0
root.AssemblyLinearVelocity = Vector3.new(cur.X * k, cur.Y, cur.Z * k)
T.classicV = ns
else
root.AssemblyLinearVelocity = Vector3.new(cur.X * 0.2, cur.Y, cur.Z * 0.2)
end
local av0 = root.AssemblyAngularVelocity
root.AssemblyAngularVelocity = Vector3.new(av0.X * 0.5, av0.Y * 0.3, av0.Z * 0.5)
elseif state.walkOn and carFlags.drive then
local cam = workspace.CurrentCamera
local flat = Vector3.new(fwd.X, 0, fwd.Z)
if flat.Magnitude > 0.05 then
flat = flat.Unit
if state.walkClassic then
-- كلاسيكي: اللف بأزرار اللعبة نفسها (يمين/يسار) وليس بالشاشة
local ang = T.classicSteer(seat, mv, dt)
if ang ~= 0 then
local rc = root.CFrame
root.CFrame = CFrame.new(rc.Position) * CFrame.Angles(0, ang, 0) * (rc - rc.Position)
local nf = CFrame.Angles(0, ang, 0):VectorToWorldSpace(flat)
flat = Vector3.new(nf.X, 0, nf.Z).Unit
end
elseif cam then
local flatC = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
if flatC.Magnitude > 0.1 then
flatC = flatC.Unit
local ang = math.atan2(flat:Cross(flatC).Y, flat:Dot(flatC))
local rc = root.CFrame
root.CFrame = CFrame.new(rc.Position) * CFrame.Angles(0, ang * 0.25, 0) * (rc - rc.Position)
local nf = CFrame.Angles(0, ang * 0.25, 0):VectorToWorldSpace(flat)
flat = Vector3.new(nf.X, 0, nf.Z).Unit
end
end
local cur = root.AssemblyLinearVelocity
local sp = math.clamp(state.walkSpeed, 10, 250)
if state.walkClassic then
-- تسارع تدريجي من الصفر: قوي في البداية ويخف كلما اقتربت من أقصى سرعة (مثل سيارة حقيقية)
local vmax = math.clamp(state.walkSpeed, 10, 250)
local vf = math.max(0, cur.X * flat.X + cur.Z * flat.Z)
local v = math.min(T.classicV or 0, vf + 20)
v = math.min(vmax, v + 120 * (1 - 0.6 * math.clamp(v / vmax, 0, 1)) * dt)
T.classicV = v
sp = v
end
root.AssemblyLinearVelocity = Vector3.new(flat.X * sp, cur.Y, flat.Z * sp)
local av = root.AssemblyAngularVelocity
root.AssemblyAngularVelocity = Vector3.new(av.X, 0, av.Z)
end
end
if state.walkClassic and state.walkOn and not state.flyOn and not carFlags.drive and not carFlags.brake then
local ang = T.classicSteer(seat, mv, dt)
local cur = root.AssemblyLinearVelocity
if ang ~= 0 and math.sqrt(cur.X * cur.X + cur.Z * cur.Z) > 3 then
local rc = root.CFrame
root.CFrame = CFrame.new(rc.Position) * CFrame.Angles(0, ang, 0) * (rc - rc.Position)
local nv = CFrame.Angles(0, ang, 0):VectorToWorldSpace(Vector3.new(cur.X, 0, cur.Z))
root.AssemblyLinearVelocity = Vector3.new(nv.X, cur.Y, nv.Z)
end
end
if state.modOn then
local throttle = 0
if seat:IsA("VehicleSeat") then throttle = seat.ThrottleFloat end
if throttle == 0 then throttle = -mv.Z end
throttle = math.clamp(throttle, -1, 1)
local vel = root.AssemblyLinearVelocity
if throttle ~= 0 and vel:Dot(fwd) * throttle < state.maxKmh then
local accel = state.hp / 50000 * 90
if state.climbOn and fwd.Y > 0.12 then accel *= 1.6 end
local pos = root.AssemblyCenterOfMass
if state.push == "front" then pos += fwd * 3 elseif state.push == "rear" then pos -= fwd * 3 end
root:ApplyImpulseAtPosition(fwd * throttle * accel * mass * dt, pos)
end
if state.climbOn then
root:ApplyImpulse(Vector3.new(0, -1, 0) * mass * 35 * dt)
end
end
if state.nitroOn and (carFlags.nitro or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)) then
local vel = root.AssemblyLinearVelocity
if vel.Magnitude < state.nitroMax then
root.AssemblyLinearVelocity = vel + fwd * (state.nitroPower * 0.6) * dt
end
end
end
end
local function carKick()
local seat, root = getCar()
if not seat then
notify("اركب سيارة أولاً", "error")
return
end
T.kickUntil = os.clock() + 1.2
local v = root.AssemblyLinearVelocity
root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, 0) + state.carJump, v.Z)
root.AssemblyAngularVelocity = Vector3.zero
end
-- إصلاح: كان الربط T.carKick داخل الدالة بعد return المبكر فلا يُعيَّن إلا بعد أول استدعاء من القائمة
T.carKick = carKick
local function reenterCar()
local hum = getHumanoid()
local hrp = getRootPart()
local seat = (hum and hum.SeatPart) or lastSeat
if not hum or not hrp or not seat or not seat.Parent then
notify("ما في سيارة سابقة", "error")
return
end
if T.allowSeat then T.allowSeat(6) end
hum.Sit = false
task.wait(0.15)
hrp.CFrame = seat.CFrame * CFrame.new(0, 2, 0)
pcall(function() seat:Sit(hum) end)
end
local ghostOrig = {}
local function ghostRestore(all, keep)
for part in pairs(ghostOrig) do
if all or not (keep and keep[part]) then
if part.Parent then part.CanCollide = true end
ghostOrig[part] = nil
end
end
end
local function ghostStep()
if not state.ghostOn then
ghostRestore(true)
return
end
local seat, root = getCar()
if not seat then
ghostRestore(true)
return
end
local params = OverlapParams.new()
local ex = { getCharacter() }
local model = seat:FindFirstAncestorOfClass("Model")
if model then table.insert(ex, model) end
params.FilterDescendantsInstances = ex
params.FilterType = Enum.RaycastFilterType.Exclude
local keep = {}
local ry = root.Position.Y
for _, part in ipairs(workspace:GetPartBoundsInRadius(root.Position, 45, params)) do
if part.CanCollide or ghostOrig[part] then
local top = part.Position.Y + part.Size.Y / 2
local big = math.max(part.Size.X, part.Size.Y, part.Size.Z) > 150
local pm = part:FindFirstAncestorOfClass("Model")
local living = pm and pm:FindFirstChildOfClass("Humanoid") ~= nil
if (top > ry + 0.5 or ghostOrig[part]) and not big and not living then
ghostOrig[part] = true
part.CanCollide = false
keep[part] = true
end
end
end
ghostRestore(false, keep)
end
local applyNature
do
local NATURE = {
-- إنجليزي: يطابق بداية الكلمة (فلا تتأثر street بكلمة tree)، عربي: يطابق أي جزء من الاسم
treeEng = { "tree", "palm", "acacia", "ghaf", "sidr", "sidra", "talh", "samr", "arak", "athl", "tamarisk", "eucalyptus",
"bush", "shrub", "plant", "foliage", "leaf", "leaves", "trunk", "branch", "canopy", "vegetation", "flora", "pine", "oak" },
treeAr = { "شجر", "شجيرة", "نخل", "نخيل", "سدر", "غاف", "سمر", "طلح", "أراك", "اراك", "أثل", "اثل", "غضا", "عوسج", "نبات", "جذع", "أغصان", "اغصان" },
rockEng = { "rock", "stone", "boulder", "cliff", "pebble" },
rockAr = { "صخر", "حجر" },
treeTags = { "Tree", "Trees", "Palm", "Foliage", "Bush", "Plant" },
rockTags = { "Rock", "Rocks", "Stone", "Boulder" },
}
local natureOrig = setmetatable({}, { __mode = "k" })
local natureKind = setmetatable({}, { __mode = "k" })
local function nameHas(name, eng, arab)
local spaced = string.gsub(name, "(%l)(%u)", "%1 %2")
spaced = string.lower(spaced)
for tok in string.gmatch(spaced, "%a+") do
for _, kw in ipairs(eng) do
if string.sub(tok, 1, #kw) == kw then return true end
end
end
for _, w in ipairs(arab) do
if string.find(name, w, 1, true) then return true end
end
return false
end
local function hasAnyTag(inst, tags)
for _, t in ipairs(tags) do
if CollectionService:HasTag(inst, t) then return true end
end
return false
end
local function natureClassify(part)
local cached = natureKind[part]
if cached ~= nil then return cached end
local kind, inst, depth = false, part, 0
local size = part.Size
if math.max(size.X, size.Y, size.Z) > 400 then
natureKind[part] = false
return false
end
while inst and inst ~= workspace and depth < 12 do
if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid") then
kind = false
break
end
if not kind then
local nm = inst.Name
if T.natureLearn.trees[nm] or hasAnyTag(inst, NATURE.treeTags) or nameHas(nm, NATURE.treeEng, NATURE.treeAr) then
kind = "trees"
elseif T.natureLearn.rocks[nm] or hasAnyTag(inst, NATURE.rockTags) or nameHas(nm, NATURE.rockEng, NATURE.rockAr) then
kind = "rocks"
end
end
inst = inst.Parent
depth += 1
end
natureKind[part] = kind
return kind
end
local function natureApply(part)
if not part:IsA("BasePart") or part:IsA("Terrain") then return end
local kind = natureClassify(part)
local want = (kind == "trees" and state.hideTrees) or (kind == "rocks" and state.hideRocks)
local o = natureOrig[part]
if want then
if not o then
natureOrig[part] = { collide = part.CanCollide }
end
part.LocalTransparencyModifier = 1
part.CanCollide = false
elseif o then
part.LocalTransparencyModifier = 0
part.CanCollide = o.collide
natureOrig[part] = nil
end
end
local natureBusy, natureAgain = false, false
function applyNature()
if natureBusy then
natureAgain = true
return
end
natureBusy = true
task.spawn(function()
repeat
natureAgain = false
pcall(function()
if state.hideTrees or state.hideRocks then
for i, inst in ipairs(workspace:GetDescendants()) do
natureApply(inst)
if i % 1500 == 0 then task.wait() end
end
end
for part in pairs(natureOrig) do natureApply(part) end
end)
until not natureAgain
natureBusy = false
end)
end
track(workspace.DescendantAdded:Connect(function(inst)
if state.hideTrees or state.hideRocks then
task.defer(function() pcall(natureApply, inst) end)
end
end))
function T.natureRecheck()
for k in pairs(natureKind) do natureKind[k] = nil end
applyNature()
end
-- تعليم: وجّه الكاميرا على الشجرة/الصخرة واضغط، فيحفظ اسمها ويخفي كل ما يحمل نفس الاسم
function T.natureLearnAim(kind)
local cam = workspace.CurrentCamera
if not cam then return end
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = myExclude()
local res = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 400, params)
if not res then
notify("وجّه منتصف الشاشة على الشجرة ثم اضغط", "error")
return
end
local part = res.Instance
if part:IsA("Terrain") then
notify("اللي قدامك تضاريس مو شجرة", "error")
return
end
local GENERIC = { part = true, meshpart = true, model = true, folder = true, union = true, unionoperation = true,
mesh = true, handle = true, group = true, wedge = true, wedgepart = true, basepart = true, base = true,
baseplate = true, map = true, default = true, environment = true, world = true }
local picked, chain = nil, {}
local inst, d = part, 0
while inst and inst ~= workspace and d < 4 do
chain[#chain + 1] = inst.Name
if not picked and not GENERIC[string.lower(inst.Name)] and not string.match(inst.Name, "^%d+$") then picked = inst.Name end
inst = inst.Parent
d += 1
end
if not picked then
notify("اسمها عام (" .. table.concat(chain, " < ") .. ") ما قدرت أعلّمها", "error")
return
end
T.natureLearn[kind][picked] = true
T.natureRecheck()
notify("تم تعليم: " .. picked)
end
end
local function setRadar(radar, v)
radar.enabled = v
if v then updateRadar(radar) else clearRadar(radar) end
end
local function toggleSpeed(v)
state.speedOn = v
if not applyMovement() and v then notify("الشخصية غير متوفرة", "error") end
end
local function toggleJump(v)
state.jumpOn = v
if not applyMovement() and v then notify("الشخصية غير متوفرة", "error") end
end
local W = math.min(T.isPC and 720 or 600, view.X - 16)
local H = math.min(T.isPC and 480 or 400, view.Y - 16)
local SB = (W >= 520) and 150 or 118
local window = make("Frame", {
Name = "Window", Size = UDim2.fromOffset(W, H),
Position = UDim2.fromOffset(math.max((view.X - W) / 2, 0), math.max((view.Y - H) / 2, 0)),
BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = state.bgTransparency,
ClipsDescendants = true, Visible = false, Active = true,
}, gui)
addCorner(window, 20)
do
local ws = addStroke(window, THEME.Accent, 1.5, 0.35)
make("UIGradient", { Color = ColorSequence.new(THEME.Accent, THEME.Cyan), Rotation = 45 }, ws)
end
addGradient(window, THEME.Bg, THEME.BgMid, 135)
local uiScale = make("UIScale", { Scale = state.userScale }, window)
local header = make("Frame", {
Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Active = true,
}, window)
local logo = make("Frame", {
Position = UDim2.fromOffset(10, 6), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = Color3.new(1, 1, 1),
}, header)
addCorner(logo, 18)
addGradient(logo, THEME.Accent, THEME.Cyan, 45)
addStroke(logo, Color3.new(1, 1, 1), 1.5, 0.65)
do
local div = make("Frame", {
AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(1, -28, 0, 1),
BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
}, header)
make("UIGradient", {
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }),
}, div)
end
if CONFIG.LogoImage ~= "" then
make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = CONFIG.LogoImage }, logo)
else
make("TextLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "skrob",
TextColor3 = THEME.Text, TextSize = 12, Font = Enum.Font.GothamBlack,
}, logo)
end
make("TextLabel", {
Position = UDim2.fromOffset(54, 0), Size = UDim2.new(0.5, 0, 1, 0), BackgroundTransparency = 1,
Text = "skrob  |  صيد الضبان", TextColor3 = THEME.Text, TextSize = 20, Font = FONT,
TextXAlignment = Enum.TextXAlignment.Left,
}, header)
local closeButton = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
Size = UDim2.fromOffset(34, 34), BackgroundColor3 = THEME.Danger, BackgroundTransparency = 0.1,
Text = "", AutoButtonColor = false,
}, header)
addCorner(closeButton, 17)
addStroke(closeButton, Color3.fromRGB(255, 130, 140), 1, 0.5)
do
local ic = T.icon("close", closeButton, 16, Color3.new(1, 1, 1))
ic.AnchorPoint = Vector2.new(0.5, 0.5)
ic.Position = UDim2.fromScale(0.5, 0.5)
end
local sidebar = make("Frame", {
Position = UDim2.fromOffset(8, 54), Size = UDim2.new(0, SB, 1, -62), BackgroundTransparency = 1,
}, window)
local searchWrap = make("Frame", {
Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = THEME.Row,
}, sidebar)
addCorner(searchWrap, 19)
local searchStroke = addStroke(searchWrap, THEME.Line, 1, 0.4)
do
local ic = T.icon("search", searchWrap, 18, THEME.Text, THEME.Cyan)
ic.AnchorPoint = Vector2.new(0.5, 0.5)
ic.Position = UDim2.fromOffset(19, 19)
end
local searchBox = make("TextBox", {
Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -40, 1, 0), BackgroundTransparency = 1,
Text = "", PlaceholderText = "بحث", PlaceholderColor3 = Color3.fromRGB(170, 180, 205),
TextColor3 = THEME.Text, TextSize = 16, Font = FONT, ClearTextOnFocus = false,
TextXAlignment = Enum.TextXAlignment.Left,
}, searchWrap)
searchBox.Focused:Connect(function()
TweenService:Create(searchStroke, TweenInfo.new(0.15), { Color = THEME.Accent, Transparency = 0 }):Play()
end)
searchBox.FocusLost:Connect(function()
TweenService:Create(searchStroke, TweenInfo.new(0.15), { Color = THEME.Line, Transparency = 0.4 }):Play()
end)
local navList = make("ScrollingFrame", {
Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 1, -46), BackgroundTransparency = 1,
BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y,
CanvasSize = UDim2.new(), ElasticBehavior = Enum.ElasticBehavior.Never, ScrollingEnabled = false,
}, sidebar)
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, navList)
local content = make("Frame", {
Position = UDim2.new(0, SB + 16, 0, 54), Size = UDim2.new(1, -(SB + 24), 1, -62),
BackgroundColor3 = THEME.Panel,
}, window)
addCorner(content, 18)
addStroke(content, THEME.Line, 1, 0.6)
local pages, navButtons, currentPage = {}, {}, nil
local searchables = {}
local buildPage = nil
local tpWarnShow -- يُسنَد لاحقاً: يعرض تحذير التنقل
local function showPage(name)
local changed = currentPage ~= name
currentPage = name
if changed and name == "التنقل" and tpWarnShow then tpWarnShow() end
for pageName, page in pairs(pages) do
local on = (pageName == name)
if on and changed and state.effects ~= false then
page.Position = UDim2.fromOffset(4, 16)
page.Visible = true
TweenService:Create(page, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(4, 4) }):Play()
else
page.Visible = on
if on then page.Position = UDim2.fromOffset(4, 4) end
end
local b = navButtons[pageName]
TweenService:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = on and 0 or 1 }):Play()
local ind = b:FindFirstChild("Ind")
if ind then
TweenService:Create(ind, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = on and 0 or 1 }):Play()
end
end
end
local function newPage(name, icon)
local btn = make("TextButton", {
Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = THEME.RowSel, BackgroundTransparency = 1,
AutoButtonColor = false, Text = "", LayoutOrder = nextOrder(),
}, navList)
addCorner(btn, 14)
addGradient(btn, Color3.new(1, 1, 1), Color3.fromRGB(176, 205, 250), 0)
do
local ind = make("Frame", {
Name = "Ind", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(3, 24),
BackgroundColor3 = THEME.Cyan, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
}, btn)
addCorner(ind, 2)
end
do
local ic = T.icon(icon, btn, 22, THEME.Text, THEME.Cyan)
ic.AnchorPoint = Vector2.new(0.5, 0.5)
ic.Position = UDim2.new(0, 22, 0.5, 0)
end
make("TextLabel", {
Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -44, 1, 0), BackgroundTransparency = 1,
Text = name, TextSize = 17, Font = FONT, TextColor3 = THEME.Text, TextXAlignment = Enum.TextXAlignment.Left,
}, btn)
navButtons[name] = btn
local col = make("ScrollingFrame", {
Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1,
BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.Accent,
AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false,
ElasticBehavior = Enum.ElasticBehavior.Never,
}, content)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, col)
make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 12),
PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10) }, col)
pages[name] = col
btn.Activated:Connect(function() showPage(name) end)
buildPage = name
return col
end

-- ===================================================================================
-- ===== تحذير التنقل: يظهر مرة وحدة فقط عند أول دخول لقسم التنقل (صيد الضبان) في كل تشغيل للسكربت =====
-- ===================================================================================
do
local TP_RED = Color3.fromRGB(224, 54, 54)
local overlay
local function build()
overlay = make("Frame", {
Name = "skrobTeleportWarn", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 0.45, Active = true, Visible = false, ZIndex = 900,
}, gui)
local panel = make("Frame", {
Name = "Panel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.new(0.56, 0, 0, 320), BackgroundColor3 = THEME.Panel, Active = true, ZIndex = 901,
}, overlay)
addCorner(panel, 18)
addStroke(panel, TP_RED, 2, 0.15)
make("TextLabel", {
Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -32, 0, 26), BackgroundTransparency = 1,
Text = "⚠️ تحذير – ميزة التنقل (Teleport)", TextColor3 = TP_RED, TextSize = 18, Font = FONT,
TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 902,
}, panel)
make("TextLabel", {
Position = UDim2.fromOffset(16, 46), Size = UDim2.new(1, -32, 1, -62), BackgroundTransparency = 1,
Text = "يرجى استخدام ميزة التنقل بحذر وعدم تكرار عمليات الانتقال بشكل سريع أو مبالغ فيه.\n\n"
.. "قد يؤدي الاستخدام المتكرر للتنقل إلى اكتشاف نشاط غير طبيعي من أنظمة الحماية الخاصة باللعبة، مما قد يعرّض حسابك للحظر المؤقت أو الدائم.\n\n"
.. "ننصح بترك فواصل زمنية بين عمليات التنقل وتجنب الاستخدام المفرط.\n\n"
.. "skrob غير مسؤول عن أي عقوبات أو حظر ناتج عن سوء استخدام هذه الميزة.\n\n"
.. "استخدم الميزة على مسؤوليتك الشخصية. ⚠️",
TextColor3 = TP_RED, TextSize = 14, Font = FONT, TextWrapped = true,
TextYAlignment = Enum.TextYAlignment.Top, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 902,
}, panel)
local closeBtn = make("TextButton", {
Name = "Close", AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(0, 14, 0, 14), Size = UDim2.fromOffset(30, 30),
BackgroundColor3 = THEME.Row, AutoButtonColor = false, Text = "", ZIndex = 903,
}, panel)
addCorner(closeBtn, 8)
addStroke(closeBtn, TP_RED, 1, 0.3)
local closeX = T.icon("close", closeBtn, 14, THEME.Text, THEME.Text)
closeX.AnchorPoint = Vector2.new(0.5, 0.5)
closeX.Position = UDim2.fromScale(0.5, 0.5)
closeX.ZIndex = 904
closeBtn.Activated:Connect(function() overlay.Visible = false end)
end
local tpWarnShown = false -- يظهر مرة وحدة فقط لكل تشغيل للسكربت
tpWarnShow = function()
if tpWarnShown then return end
tpWarnShown = true
if not overlay then build() end
overlay.Visible = true
end
end
-- ===================================================================================
-- ===== قسم الأخبار 📬: رسائل من المطوّر تصل للاعبين + إشعار + رقم أحمر على القسم =====
-- الأخبار نصوص فقط (تُعرض كنص عادي ولا تُنفَّذ أبداً). السكربت الخاص بالإرسال: skrob_NewsSender.lua
-- ===================================================================================
T.initNews = function() -- داخل دالة حتى لا يتجاوز حد 200 متغير محلي
local NEWS_DB_URL = "https://planning-with-ai-23ec6-default-rtdb.asia-southeast1.firebasedatabase.app" -- رابط Firebase Realtime Database بدون / بالنهاية
local NEWS_NODE = "skrob_news" -- لازم يطابق NODE في سكربت الإرسال
local POLL = 20 -- كل كم ثانية يفحص الأخبار والرسائل الجديدة
local SEEN_FILE = "skrob_news_seen.txt"
local HS = game:GetService("HttpService")
local RED = Color3.fromRGB(235, 40, 40)
local MUTED = Color3.fromRGB(140, 160, 200)
local N = { items = {}, views = {}, badges = {}, lastSeen = "", known = {}, firstDone = false, status = "…", alive = true, busy = false }
T.News = N

local canFile = typeof(readfile) == "function" and typeof(writefile) == "function" and typeof(isfile) == "function"
if canFile then
local okH, has = pcall(isfile, SEEN_FILE)
if okH and has then
local okR, s = pcall(readfile, SEEN_FILE)
if okR and type(s) == "string" then N.lastSeen = (string.gsub(s, "%s+", "")) end
end
end

local function httpGet(url)
-- request لا يجمّد اللعبة أثناء الانتظار (عكس HttpGet عند بعض المشغّلات)، فنقدّمه
local rq = (syn and syn.request) or (http and http.request) or http_request or request
if rq then
local ok2, res = pcall(rq, { Url = url, Method = "GET" })
if ok2 and type(res) == "table" and type(res.Body) == "string" and res.StatusCode == 200 and res.Body ~= "" then
return res.Body
end
end
local ok, body = pcall(function() return game:HttpGet(url) end)
if ok and type(body) == "string" and body ~= "" then return body end
return nil
end

local function fmtTime(ts)
if not ts or ts <= 0 then return "" end
local ok, s = pcall(os.date, "%Y/%m/%d  %H:%M", math.floor(ts / 1000))
return ok and s or ""
end

local function isShown(inst)
local p = inst
while p and p:IsA("GuiObject") do
if not p.Visible then return false end
p = p.Parent
end
return p ~= nil
end

function N.unread()
local c = 0
for _, it in ipairs(N.items) do
if it.key > N.lastSeen then c += 1 end
end
return c
end

-- الرقم الأحمر (على زر القسم، وعلى زر فتح القائمة من برا)
function N.refreshBadges()
local c = N.unread()
local txt = c > 99 and "99+" or tostring(c)
for _, bd in ipairs(N.badges) do
if bd.frame and bd.frame.Parent then
bd.frame.Visible = c > 0
bd.label.Text = txt
bd.frame.Size = UDim2.fromOffset(c > 9 and 28 or 20, 20)
end
end
end

function N.addBadge(parent, mode)
if not parent then return end
local f = make("Frame", {
Name = "NewsBadge", Size = UDim2.fromOffset(20, 20), BackgroundColor3 = RED, BorderSizePixel = 0,
Visible = false, ZIndex = 60,
}, parent)
if mode == "float" then
f.AnchorPoint = Vector2.new(0.5, 0.5)
f.Position = UDim2.fromScale(0.86, 0.14)
else
f.AnchorPoint = Vector2.new(1, 0.5)
f.Position = UDim2.new(1, -8, 0.5, 0)
end
addCorner(f, 10)
addStroke(f, Color3.new(1, 1, 1), 1, 0.2)
local l = make("TextLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "0", TextColor3 = Color3.new(1, 1, 1),
TextSize = 13, Font = FONT, ZIndex = 61,
}, f)
N.badges[#N.badges + 1] = { frame = f, label = l }
N.refreshBadges()
end

function N.markRead()
local last = N.items[#N.items]
if not last or last.key <= N.lastSeen then return end
N.lastSeen = last.key
if canFile then pcall(writefile, SEEN_FILE, N.lastSeen) end
N.refreshBadges()
end

local function label(parent, text, size, col, order)
return make("TextLabel", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = text,
TextColor3 = col, TextSize = size, Font = FONT, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Right,
TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = order,
}, parent)
end

local function renderView(v)
local pg = v.page
if not pg or not pg.Parent then return end
for _, ch in ipairs(pg:GetChildren()) do
if ch.Name == "NewsItem" then ch:Destroy() end
end
if N.status == "off" then
v.status.Text = "قسم الأخبار غير مفعّل بعد"
elseif N.status == "ok" then
v.status.Text = "آخر الأخبار من مطوّر السكربت (" .. tostring(#N.items) .. ")"
else
v.status.Text = N.status
end
local list = N.items
if #list == 0 then
local empty = make("TextLabel", {
Name = "NewsItem", Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1,
Text = N.status == "off" and "لم يتم ضبط رابط الأخبار في السكربت." or "لا توجد أخبار حالياً.",
TextColor3 = MUTED, TextSize = 16, Font = FONT, TextWrapped = true, LayoutOrder = 1,
}, pg)
return
end
for i = #list, 1, -1 do
local it = list[i]
local isNew = it.key > N.lastSeen
local card = make("Frame", {
Name = "NewsItem", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.1, LayoutOrder = 1 + (#list - i),
}, pg)
addCorner(card, 12)
addStroke(card, isNew and RED or THEME.Line, isNew and 1.5 or 1, isNew and 0.1 or 0.5)
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, card)
make("UIPadding", {
PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
}, card)
if isNew then label(card, "● جديد", 13, RED, 0) end
if it.t ~= "" then label(card, it.t, 17, THEME.Text, 1) end
label(card, it.m, 15, THEME.Text, 2)
local tm = fmtTime(it.ts)
if tm ~= "" then label(card, tm, 12, MUTED, 3) end
end
end

function N.render()
for _, v in ipairs(N.views) do pcall(renderView, v) end
end

-- زر الأخبار الدائري في ترويسة النافذة (بدل زر القائمة الجانبية)
function N.headerBtn(header, rightOffset, onClick)
local hb = make("TextButton", {
Name = "NewsHeaderBtn", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -rightOffset, 0.5, 0),
Size = UDim2.fromOffset(44, 44), BackgroundColor3 = THEME.Panel, BackgroundTransparency = 0.05, Text = "",
AutoButtonColor = false, ZIndex = 5,
}, header)
addCorner(hb, 22)
addStroke(hb, THEME.Accent, 1.2, 0.35)
local ic = T.icon("mail", hb, 22, THEME.Text, THEME.Cyan)
ic.AnchorPoint = Vector2.new(0.5, 0)
ic.Position = UDim2.new(0.5, 0, 0, 5)
ic.ZIndex = 6
make("TextLabel", {
Position = UDim2.new(0, 0, 1, -17), Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1, Text = "الأخبار",
TextColor3 = THEME.Text, TextSize = 11, Font = FONT, ZIndex = 6,
}, hb)
hb.Activated:Connect(function() pcall(onClick) end)
return hb
end

function N.attach(page, navBtn)
if not page then return end
local v = { page = page, nav = navBtn }
N.views[#N.views + 1] = v
local head = make("Frame", {
Name = "NewsHead", Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.1, LayoutOrder = 0,
}, page)
addCorner(head, 12)
addStroke(head, THEME.Line, 1, 0.5)
v.status = make("TextLabel", {
Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -112, 1, 0), BackgroundTransparency = 1, Text = "",
TextColor3 = THEME.Text, TextSize = 15, Font = FONT, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
}, head)
local rb = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(86, 30),
BackgroundColor3 = THEME.Accent, Text = "تحديث", TextColor3 = THEME.Text, TextSize = 15, Font = FONT, AutoButtonColor = false,
}, head)
addCorner(rb, 10)
rb.Activated:Connect(function()
task.spawn(function()
pcall(N.fetch)
N.busy = false
if N.Msgs then pcall(N.Msgs.fetch) N.Msgs.busy = false end
end)
end)
if navBtn then
-- عند فتح القسم: نعرض (جديد) أولاً ثم نعتبرها مقروءة فيختفي الرقم الأحمر
navBtn.Activated:Connect(function()
task.delay(0.05, function()
N.render()
N.markRead()
end)
end)
end
pcall(renderView, v)
end

local function toast(n, last)
local msg
if n == 1 and last then
local ttl = last.t ~= "" and last.t or string.sub(last.m, 1, 28)
msg = "📬 خبر جديد: " .. string.sub(ttl, 1, 28)
else
msg = "📬 لديك " .. tostring(n) .. " أخبار جديدة"
end
pcall(notify, msg, "remind", 6)
end

function N.fetch()
if N.busy then return end
if NEWS_DB_URL == "" then
N.status = "off"
N.render()
return
end
N.busy = true
local url = NEWS_DB_URL .. "/" .. NEWS_NODE .. '.json?orderBy=%22$key%22&limitToLast=30'
local body = httpGet(url)
if not body then
N.busy = false
if #N.items == 0 then N.status = "تعذّر الاتصال بالأخبار" N.render() end
return
end
local ok, data = pcall(function() return HS:JSONDecode(body) end)
if not ok then
N.busy = false
return
end
local list = {}
if type(data) == "table" then
for k, val in pairs(data) do
if type(val) == "table" and type(val.m) == "string" and val.m ~= "" then
list[#list + 1] = {
key = tostring(k),
t = type(val.t) == "string" and string.sub(val.t, 1, 80) or "",
m = string.sub(val.m, 1, 800),
ts = tonumber(val.ts) or 0,
}
end
end
end
table.sort(list, function(a, b) return a.key < b.key end)
N.status = "ok"
local newOnes = {}
for _, it in ipairs(list) do
if not N.known[it.key] then
N.known[it.key] = true
if it.key > N.lastSeen then newOnes[#newOnes + 1] = it end
end
end
N.items = list
N.render()
N.refreshBadges()
if not N.firstDone then
N.firstDone = true
local c = N.unread()
if c > 0 then toast(c, list[#list]) end
elseif #newOnes > 0 then
toast(#newOnes, newOnes[#newOnes])
end
-- لو القسم مفتوح قدامه الحين نعتبرها مقروءة
for _, v in ipairs(N.views) do
if isShown(v.page) then N.markRead() break end
end
N.busy = false
end

-- ===================================================================================
-- ===== الرسائل الإدارية 💬: نافذة داخل واجهة السكربت + إشعار + تُغلق بعد القراءة =====
-- نصوص فقط (لا تُنفَّذ أبداً). تظهر لكل اللاعبين، أو للاعب محدد إذا حدّد المرسل اسمه.
-- ===================================================================================
local MSG_NODE = "skrob_msgs" -- لازم يطابق MSG_NODE في سكربت الإرسال
local MSG_SEEN_FILE = "skrob_msgs_seen.txt"
local M = { dismissed = {}, order = {}, known = {}, queue = {}, cur = nil, ui = nil, busy = false, firstDone = false }
N.Msgs = M
local msgSeenExists = false
if canFile then
local okH, has = pcall(isfile, MSG_SEEN_FILE)
if okH and has then
msgSeenExists = true
local okR, sv = pcall(readfile, MSG_SEEN_FILE)
if okR and type(sv) == "string" then
for k in string.gmatch(sv, "%d+") do
if not M.dismissed[k] then
M.dismissed[k] = true
M.order[#M.order + 1] = k
end
end
end
end
end

local function saveMsgSeen()
if not canFile then return end
while #M.order > 200 do M.dismissed[table.remove(M.order, 1)] = nil end
pcall(writefile, MSG_SEEN_FILE, table.concat(M.order, "\n"))
end

local function dismissKey(key)
if M.dismissed[key] then return end
M.dismissed[key] = true
M.order[#M.order + 1] = key
saveMsgSeen()
end

local GOLD = Color3.fromRGB(255, 214, 102)
local GOLD_DK = Color3.fromRGB(184, 134, 11)
local GOLD_SEQ = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(122, 86, 16)),
ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 232, 140)),
ColorSequenceKeypoint.new(0.5, Color3.fromRGB(190, 140, 14)),
ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 240, 170)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(122, 86, 16)),
})
local HIDE_POS = UDim2.new(0.5, 0, 0, -360)
local SHOW_POS = UDim2.new(0.5, 0, 0, 14)

local function buildMsgUi()
if M.ui and M.ui.card.Parent then return M.ui end
local vw = toastGui.AbsoluteSize.X
if vw < 200 then vw = view.X end
local card = make("Frame", {
Name = "skrob_DevMsg", AnchorPoint = Vector2.new(0.5, 0), Position = HIDE_POS,
Size = UDim2.fromOffset(math.min(390, vw - 24), 0), AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.03, Visible = false, ZIndex = 6000,
}, toastGui)
card:SetAttribute("skrobNoTheme", true)
addCorner(card, 18)
addGradient(card, Color3.fromRGB(22, 34, 76), Color3.fromRGB(6, 10, 28), 90)
local st = addStroke(card, Color3.new(1, 1, 1), 2.5, 0)
local gg = make("UIGradient", { Color = GOLD_SEQ, Rotation = 0 }, st)
local inner = make("Frame", {
Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1, ZIndex = 6001,
}, card)
addCorner(inner, 13)
addStroke(inner, GOLD, 1, 0.55)
local list = make("Frame", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 6002,
}, card)
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, list)
make("UIPadding", {
PaddingTop = UDim.new(0, 18), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20),
}, list)
make("TextLabel", {
Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = "✦  رسالة من المطور  ✦", TextColor3 = GOLD,
TextSize = 21, Font = FONT, TextStrokeTransparency = 0.6, TextStrokeColor3 = Color3.fromRGB(80, 50, 0),
ZIndex = 6003, LayoutOrder = 1,
}, list)
local line = make("Frame", {
Size = UDim2.new(0.9, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 6003, LayoutOrder = 2,
}, list)
make("UIGradient", {
Color = ColorSequence.new(GOLD_DK, GOLD),
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }),
}, line)
local ttl = make("TextLabel", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "",
TextColor3 = Color3.fromRGB(255, 244, 205), TextSize = 18, Font = FONT, TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6003, LayoutOrder = 3, Visible = false,
}, list)
local body = make("TextLabel", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Text = "",
TextColor3 = Color3.fromRGB(236, 242, 255), TextSize = 17, Font = FONT, TextWrapped = true, RichText = false,
TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 6003, LayoutOrder = 4,
}, list)
local tmL = make("TextLabel", {
Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(196, 164, 92),
TextSize = 12, Font = FONT, ZIndex = 6003, LayoutOrder = 5,
}, list)
-- جوهرة ذهبية أعلى الإطار
local gem = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(13, 13),
BackgroundColor3 = GOLD, Rotation = 45, BorderSizePixel = 0, ZIndex = 6010,
}, card)
addStroke(gem, Color3.fromRGB(255, 250, 225), 1.2, 0.1)
local gem2 = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.fromOffset(9, 9),
BackgroundColor3 = GOLD_DK, Rotation = 45, BorderSizePixel = 0, ZIndex = 6010,
}, card)
addStroke(gem2, Color3.fromRGB(255, 250, 225), 1, 0.2)
local function fitInner()
local sz = card.AbsoluteSize
inner.Size = UDim2.fromOffset(math.max(sz.X - 12, 10), math.max(sz.Y - 12, 10))
end
card:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitInner)
local hit = make("TextButton", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 6020,
}, card)
hit.Activated:Connect(function() M.close() end)
M.shimmer = game:GetService("TweenService"):Create(gg, TweenInfo.new(3.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 })
M.ui = { card = card, title = ttl, body = body, time = tmL }
return M.ui
end

-- نغمة رسالة المطور: ثلاث نغمات صاعدة هادئة (من صوت النظام نفسه بسرعات مختلفة)
function M.chime()
task.spawn(function()
local SoundService = game:GetService("SoundService")
local notes = { 1.0, 1.26, 1.5, 2.0 }
for i, sp in ipairs(notes) do
pcall(function()
local snd = Instance.new("Sound")
snd.SoundId = "rbxasset://sounds/electronicpingshort.wav"
snd.Volume = (i == #notes) and 0.55 or 0.4
snd.PlaybackSpeed = sp
snd.Parent = SoundService
snd:Play()
game:GetService("Debris"):AddItem(snd, 3)
end)
task.wait(i == #notes - 1 and 0.16 or 0.11)
end
end)
end

function M.showNext()
if M.cur then return end
local nxt = table.remove(M.queue, 1)
if not nxt then return end
local ui = buildMsgUi()
M.cur = nxt
M.tok = (M.tok or 0) + 1
local tok = M.tok
ui.title.Text = nxt.t
ui.title.Visible = nxt.t ~= ""
ui.body.Text = nxt.m
local tm = fmtTime(nxt.ts)
local more = #M.queue > 0 and ("  •  +" .. tostring(#M.queue) .. " رسائل أخرى") or ""
local parts = {}
if tm ~= "" then parts[#parts + 1] = tm end
if more ~= "" then parts[#parts + 1] = string.gsub(more, "^%s*•%s*", "") end
parts[#parts + 1] = "اضغط للإغلاق"
ui.time.Text = table.concat(parts, "  •  ")
ui.card.Position = HIDE_POS
ui.card.Visible = true
pcall(function() M.shimmer:Play() end)
pcall(M.chime)
game:GetService("TweenService"):Create(ui.card, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = SHOW_POS }):Play()
dismissKey(nxt.key)
local dur = math.clamp(8 + #nxt.m / 9, 9, 26)
task.delay(dur, function()
if M.cur == nxt and M.tok == tok then M.close() end
end)
end

function M.close()
local cur = M.cur
if not cur then return end
M.cur = nil
dismissKey(cur.key)
local tok = M.tok
local ui = M.ui
if ui and ui.card.Parent then
local tw = game:GetService("TweenService"):Create(ui.card, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = HIDE_POS })
tw.Completed:Connect(function()
if M.tok == tok and ui.card.Parent then
ui.card.Visible = false
pcall(function() M.shimmer:Cancel() end)
end
end)
tw:Play()
end
task.delay(0.6, function() pcall(M.showNext) end)
end

function M.fetch()
if M.busy then return end
if NEWS_DB_URL == "" then return end
M.busy = true
local body = httpGet(NEWS_DB_URL .. "/" .. MSG_NODE .. '.json?orderBy=%22$key%22&limitToLast=20')
if not body then
M.busy = false
return
end
local ok, data = pcall(function() return HS:JSONDecode(body) end)
if not ok then
M.busy = false
return
end
local me = string.lower(player.Name)
local list, live = {}, {}
if type(data) == "table" then
for k, val in pairs(data) do
if type(val) == "table" and type(val.m) == "string" and val.m ~= "" then
local to = type(val.to) == "string" and string.lower((string.gsub((string.gsub(val.to, "%s+", "")), "^@+", ""))) or ""
if to == "" or to == me or to == string.lower((string.gsub(player.DisplayName or "", "%s+", ""))) then
list[#list + 1] = {
key = tostring(k),
t = type(val.t) == "string" and string.sub(val.t, 1, 80) or "",
m = string.sub(val.m, 1, 800),
ts = tonumber(val.ts) or 0,
}
end
end
end
end
table.sort(list, function(a, b) return a.key < b.key end)
for _, it in ipairs(list) do live[it.key] = true end
local cutoff = (os.time() - 86400) * 1000
local fresh = {}
for _, it in ipairs(list) do
if not M.known[it.key] then
M.known[it.key] = true
if not M.dismissed[it.key] then
if not msgSeenExists and not M.firstDone and it.ts > 0 and it.ts < cutoff then
dismissKey(it.key) -- أول تشغيل: لا نغرق اللاعب برسائل قديمة
else
M.queue[#M.queue + 1] = it
fresh[#fresh + 1] = it
end
end
end
end
-- الرسالة اللي انحذفت من القاعدة تختفي من الانتظار / من النافذة
for i = #M.queue, 1, -1 do
if not live[M.queue[i].key] then table.remove(M.queue, i) end
end
if M.cur and not live[M.cur.key] then
M.cur = nil
M.tok = (M.tok or 0) + 1
if M.ui and M.ui.card.Parent then
M.ui.card.Visible = false
pcall(function() M.shimmer:Cancel() end)
end
end
M.firstDone = true
pcall(M.showNext)
M.busy = false
end

pcall(track, { Disconnect = function() N.alive = false end })
task.spawn(function()
task.wait(4)
while N.alive do
pcall(N.fetch)
N.busy = false
pcall(M.fetch)
M.busy = false
task.wait(POLL)
end
end)


-- ===================================================================================
-- ===== نبضة الاتصال (مجهولة: معرّف عشوائي + وقت فقط) كل 30 ثانية في skrob_online =====
-- لا يظهر أي عدّاد في هذا السكربت؛ العدّ يظهر فقط في سكربت إرسال الأخبار.
-- ===================================================================================
local ONLINE_NODE = "skrob_online"
local ON = { id = (string.gsub(HS:GenerateGUID(false), "-", "")), srvNow = nil }
N.Online = ON
local function dbReq(method, path, body)
local rq = (syn and syn.request) or (http and http.request) or http_request or request or (typeof(fluxus) == "table" and fluxus.request)
if not rq then return nil end
local ok, res = pcall(rq, {
Url = NEWS_DB_URL .. "/" .. path, Method = method,
Headers = { ["Content-Type"] = "application/json" }, Body = body,
})
if ok and type(res) == "table" then return res.StatusCode or 0, tostring(res.Body or "") end
return nil
end

function ON.ping()
local code, body = dbReq("PUT", ONLINE_NODE .. "/" .. ON.id .. ".json", '{"ts":{".sv":"timestamp"}}')
if not code or code < 200 or code >= 300 then return false end
local okJ, d = pcall(function() return HS:JSONDecode(body) end)
if okJ and type(d) == "table" and tonumber(d.ts) then ON.srvNow = tonumber(d.ts) end
return true
end

task.spawn(function()
task.wait(5)
while N.alive do
pcall(ON.ping)
task.wait(30)
end
end)
pcall(track, { Disconnect = function()
N.alive = false
task.spawn(function() pcall(dbReq, "DELETE", ONLINE_NODE .. "/" .. ON.id .. ".json") end)
end })

-- قسم الأخبار في القائمة الرئيسية (صيد الضبان)
do
local okP, mp = pcall(newPage, "الأخبار", "mail")
if okP and mp then
local hb = N.headerBtn(header, (W >= 480 and 104 or 34) + 60, function() showPage("الأخبار") end)
if navButtons["الأخبار"] then navButtons["الأخبار"].Visible = false end
N.attach(mp, hb)
N.addBadge(hb, "float")
end
end
end
T.initNews()

local isOpen = false
function T.keepTop()
local MAX = 2147483647
for _, g in ipairs(playerGui:GetChildren()) do
if g:IsA("ScreenGui") and g ~= gui and g ~= tracerGui and g ~= toastGui and g ~= T.barGui and g.DisplayOrder >= MAX then
g.DisplayOrder = MAX - 1
end
end
if gui.DisplayOrder ~= MAX then gui.DisplayOrder = MAX end
end
local function setOpen(open)
if isOpen == open then return end
isOpen = open
T.menuOpen = open
if open then
pcall(T.keepTop)
window.Visible = true
if state.effects then
uiScale.Scale = state.userScale * 0.9
TweenService:Create(uiScale, EASE, { Scale = state.userScale }):Play()
else
uiScale.Scale = state.userScale
end
else
if state.effects then
local quick = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
TweenService:Create(uiScale, quick, { Scale = state.userScale * 0.92 }):Play()
task.delay(0.18, function()
if not isOpen then window.Visible = false end
end)
else
window.Visible = false
end
end
end
closeButton.Activated:Connect(function() setOpen(false) end)
local resizeHandle
local maxed = false
do
local dragOrigin
makeDragger(header, function() dragOrigin = window.Position end, function(d)
if maxed then return end
window.Position = UDim2.fromOffset(dragOrigin.X.Offset + d.X, dragOrigin.Y.Offset + d.Y)
clampFrame(window)
end)
resizeHandle = make("TextButton", {
AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4), Size = UDim2.fromOffset(22, 22),
BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.3, Text = "",
TextColor3 = THEME.Text, TextSize = 11, Font = FONT, AutoButtonColor = false, Active = true, ZIndex = 5,
}, window)
addCorner(resizeHandle, 8)
do
local ic = T.icon("grip", resizeHandle, 14, THEME.Text)
ic.AnchorPoint = Vector2.new(0.5, 0.5)
ic.Position = UDim2.fromScale(0.5, 0.5)
end
local resizeStart
makeDragger(resizeHandle, function() resizeStart = window.Size end, function(d)
if maxed then return end
local s = uiScale.Scale
window.Size = UDim2.fromOffset(
math.clamp(resizeStart.X.Offset + d.X / s, 380, 760),
math.clamp(resizeStart.Y.Offset + d.Y / s, 280, 640))
clampFrame(window)
end)
end
local refreshers = {}
local function refreshAll()
for _, r in ipairs(refreshers) do r() end
end
T.refreshAll = refreshAll
local function register(row, text, isTitle)
table.insert(searchables, { row = row, text = string.lower(text), raw = text, page = buildPage, title = isTitle })
end
local function rowFrame(parent, height, className)
local row = make(className or "Frame", {
Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = THEME.Row, LayoutOrder = nextOrder(),
}, parent)
if className == "TextButton" then
row.AutoButtonColor = false
row.Text = ""
end
addCorner(row, 14)
addStroke(row, THEME.Line, 1, 0.62)
addGradient(row, Color3.new(1, 1, 1), Color3.fromRGB(192, 208, 236), 90)
return row
end
local function section(parent, text)
T.curSection = text
local label = make("TextLabel", {
Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = text,
TextColor3 = Color3.fromRGB(165, 192, 238), TextSize = 15, Font = FONT,
TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrder(),
}, parent)
make("UIPadding", { PaddingLeft = UDim.new(0, 14) }, label)
do
local bar = make("Frame", {
AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -10, 0.5, 0), Size = UDim2.fromOffset(4, 14),
BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
}, label)
addCorner(bar, 2)
addGradient(bar, THEME.Accent, THEME.Cyan, 90)
end
register(label, text, true)
return label
end
local function rowLabel(row, text, rightSpace)
return make("TextLabel", {
Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -(rightSpace + 20), 1, 0),
BackgroundTransparency = 1, Text = text, TextColor3 = THEME.Text, TextSize = 17, Font = FONT,
TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
}, row)
end
local function createToggle(parent, text, getter, onChange)
local row = rowFrame(parent, 50, "TextButton")
rowLabel(row, text, 70)
local rail = make("Frame", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
Size = UDim2.fromOffset(52, 28), BackgroundColor3 = THEME.Off,
}, row)
addCorner(rail, 14)
local railStroke = addStroke(rail, THEME.Line, 1, 0.45)
local knob = make("Frame", {
Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = Color3.new(1, 1, 1),
}, rail)
addCorner(knob, 11)
local lastOn
local function refresh()
local on = getter()
if on == lastOn then return end
lastOn = on
local info = TweenInfo.new(state.effects and 0.15 or 0)
TweenService:Create(knob, info, { Position = on and UDim2.fromOffset(27, 3) or UDim2.fromOffset(3, 3) }):Play()
TweenService:Create(rail, info, { BackgroundColor3 = on and THEME.On or THEME.Off }):Play()
TweenService:Create(railStroke, info, { Color = on and THEME.On or THEME.Line, Transparency = on and 0.1 or 0.45 }):Play()
end
row.Activated:Connect(function()
safe(text, function() onChange(not getter()) end)
refreshAll()
end)
table.insert(refreshers, refresh)
register(row, text)
if not T.noReg then
T.toggleReg = T.toggleReg or {}
T.toggleReg[#T.toggleReg + 1] = { page = buildPage, sec = T.curSection, get = getter, set = onChange }
end
refresh()
return row
end
local function createSlider(parent, text, getter, setter, minV, maxV, stepV, formatter)
local box = rowFrame(parent, 64)
rowLabel(box, text, 90).Size = UDim2.new(1, -110, 0, 30)
local valueLabel = make("TextLabel", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 0), Size = UDim2.fromOffset(90, 30),
BackgroundTransparency = 1, TextColor3 = THEME.Cyan, TextSize = 16, Font = FONT,
TextXAlignment = Enum.TextXAlignment.Right,
}, box)
local trackFrame = make("Frame", {
Position = UDim2.new(0, 14, 1, -22), Size = UDim2.new(1, -28, 0, 8), BackgroundColor3 = THEME.Off,
}, box)
addCorner(trackFrame, 4)
local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, trackFrame)
addCorner(fill, 4)
addGradient(fill, THEME.Accent, THEME.Cyan, 0)
local knob = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(20, 20),
BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3,
}, trackFrame)
addCorner(knob, 10)
addStroke(knob, THEME.Accent, 2, 0.1)
local hit = make("TextButton", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(44, 44),
BackgroundTransparency = 1, Text = "", ZIndex = 4,
}, knob)
local function refresh()
local v = getter()
local ratio = math.clamp((v - minV) / (maxV - minV), 0, 1)
fill.Size = UDim2.fromScale(ratio, 1)
knob.Position = UDim2.fromScale(ratio, 0.5)
valueLabel.Text = formatter and formatter(v) or tostring(v)
end
local function setFromX(x)
local w = trackFrame.AbsoluteSize.X
if w <= 0 then return end
local ratio = math.clamp((x - trackFrame.AbsolutePosition.X) / w, 0, 1)
local v = minV + ratio * (maxV - minV)
v = math.clamp(math.floor(v / stepV + 0.5) * stepV, minV, maxV)
if v ~= getter() then safe(text, setter, v) end
refresh()
end
local dragging, scroller, grab = false, nil, 0
hit.InputBegan:Connect(function(input)
if isPointer(input) then
dragging = true
grab = (knob.AbsolutePosition.X + knob.AbsoluteSize.X / 2) - input.Position.X
scroller = box:FindFirstAncestorOfClass("ScrollingFrame")
if scroller then scroller.ScrollingEnabled = false end
local c
c = input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
dragging = false
if scroller then scroller.ScrollingEnabled = true end
c:Disconnect()
end
end)
end
end)
track(UserInputService.InputChanged:Connect(function(input)
if dragging and isMove(input) then setFromX(input.Position.X + grab) end
end))
table.insert(refreshers, refresh)
register(box, text)
refresh()
end
-- أزرار + / - لقيمة رقمية (تُستخدم لحجم العلامات)
function T.createStepper(parent, text, getter, setter, minV, maxV, stepV)
local row = rowFrame(parent, 56)
rowLabel(row, text, 190)
local function mk(sym, xoff, delta)
local b = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, xoff, 0.5, 0), Size = UDim2.fromOffset(44, 38),
BackgroundColor3 = THEME.Accent, Text = sym, TextColor3 = THEME.Text, TextSize = 26, Font = FONT,
AutoButtonColor = false,
}, row)
addCorner(b, 10)
b.Activated:Connect(function()
safe(text, function() setter(math.clamp(getter() + delta, minV, maxV)) end)
refreshAll()
end)
return b
end
mk("+", -10, stepV)
local val = make("TextLabel", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -58, 0.5, 0), Size = UDim2.fromOffset(48, 38),
BackgroundTransparency = 1, TextColor3 = THEME.Text, TextSize = 18, Font = FONT,
}, row)
mk("-", -110, -stepV)
table.insert(refreshers, function() val.Text = tostring(getter()) end)
register(row, text)
val.Text = tostring(getter())
return row
end
local function createChips(parent, text, values, getter, onPick, formatter)
local box = rowFrame(parent, 74)
rowLabel(box, text, 0).Size = UDim2.new(1, -28, 0, 30)
local holder = make("Frame", {
BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -24, 0, 34),
}, box)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) }, holder)
local n = #values
local chips = {}
for _, v in ipairs(values) do
local chip = make("TextButton", {
Size = UDim2.new(1 / n, -(6 * (n - 1)) / n, 1, 0), BackgroundColor3 = THEME.Off,
Text = formatter and formatter(v) or tostring(v), TextColor3 = THEME.Text, TextSize = 16, Font = FONT,
AutoButtonColor = false,
}, holder)
addCorner(chip, 9)
chip.Activated:Connect(function()
safe(text, onPick, v)
refreshAll()
end)
chips[v] = chip
end
local function refresh()
for v, chip in pairs(chips) do
chip.BackgroundColor3 = (getter() == v) and THEME.Accent or THEME.Off
end
end
table.insert(refreshers, refresh)
register(box, text)
refresh()
end
local function createDropdown(parent, text, options, getter, setter)
local holder = make("Frame", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
LayoutOrder = nextOrder(),
}, parent)
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
local head = rowFrame(holder, 56)
head.LayoutOrder = 1
rowLabel(head, text, 190)
local btn = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(176, 38),
BackgroundColor3 = THEME.Panel, AutoButtonColor = false, Text = "",
}, head)
addCorner(btn, 10)
addStroke(btn, THEME.Line, 1, 0.3)
local dot = make("Frame", {
Position = UDim2.fromOffset(10, 12), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1),
}, btn)
addCorner(dot, 7)
local valueLabel = make("TextLabel", {
Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -62, 1, 0), BackgroundTransparency = 1,
TextColor3 = THEME.Text, TextSize = 17, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
}, btn)
do
local ic = T.icon("updown", btn, 18, THEME.Text)
ic.AnchorPoint = Vector2.new(1, 0.5)
ic.Position = UDim2.new(1, -10, 0.5, 0)
end
local list = make("Frame", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.Row,
Visible = false, LayoutOrder = 2,
}, holder)
addCorner(list, 12)
addStroke(list, THEME.Line, 1, 0.55)
make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, list)
make("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, list)
local optButtons = {}
for _, opt in ipairs(options) do
local ob = make("TextButton", {
Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = THEME.RowSel, BackgroundTransparency = 1,
AutoButtonColor = false, Text = "", LayoutOrder = nextOrder(),
}, list)
addCorner(ob, 9)
local od = make("Frame", {
Position = UDim2.fromOffset(10, 12), Size = UDim2.fromOffset(14, 14),
BackgroundColor3 = opt.color or Color3.new(1, 1, 1),
}, ob)
addCorner(od, 7)
if opt.noDot then od.Visible = false end
if opt.rainbow then T.rainbow[od] = true end
make("TextLabel", {
Position = UDim2.fromOffset(opt.noDot and 12 or 34, 0), Size = UDim2.new(1, -44, 1, 0), BackgroundTransparency = 1,
Text = opt.label, TextColor3 = THEME.Text, TextSize = 17, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
}, ob)
ob.Activated:Connect(function()
safe(text, setter, opt.key)
list.Visible = false
refreshAll()
end)
optButtons[opt.key] = ob
end
btn.Activated:Connect(function() list.Visible = not list.Visible end)
local function refresh()
local cur = getter()
for _, opt in ipairs(options) do
if opt.key == cur then
valueLabel.Text = opt.label
dot.BackgroundColor3 = opt.color or Color3.new(1, 1, 1)
dot.Visible = not opt.noDot
valueLabel.Position = UDim2.fromOffset(opt.noDot and 12 or 32, 0)
valueLabel.Size = UDim2.new(1, opt.noDot and -42 or -62, 1, 0)
T.rainbow[dot] = opt.rainbow and true or nil
end
optButtons[opt.key].BackgroundTransparency = (opt.key == cur) and 0 or 1
end
end
table.insert(refreshers, refresh)
register(holder, text)
refresh()
end
local function createMultiDropdown(parent, text, options, selected)
local holder = make("Frame", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
LayoutOrder = nextOrder(),
}, parent)
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
local head = rowFrame(holder, 56)
head.LayoutOrder = 1
rowLabel(head, text, 190)
local btn = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(176, 38),
BackgroundColor3 = THEME.Panel, AutoButtonColor = false, Text = "",
}, head)
addCorner(btn, 10)
addStroke(btn, THEME.Line, 1, 0.3)
local dot = make("Frame", {
Position = UDim2.fromOffset(10, 12), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1),
}, btn)
addCorner(dot, 7)
local valueLabel = make("TextLabel", {
Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -62, 1, 0), BackgroundTransparency = 1,
TextColor3 = THEME.Text, TextSize = 17, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
}, btn)
do
local ic = T.icon("updown", btn, 18, THEME.Text)
ic.AnchorPoint = Vector2.new(1, 0.5)
ic.Position = UDim2.new(1, -10, 0.5, 0)
end
local list = make("Frame", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.Row,
Visible = false, LayoutOrder = 2,
}, holder)
addCorner(list, 12)
addStroke(list, THEME.Line, 1, 0.55)
make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, list)
make("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, list)
local optButtons, checks = {}, {}
for _, opt in ipairs(options) do
local ob = make("TextButton", {
Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = THEME.RowSel, BackgroundTransparency = 1,
AutoButtonColor = false, Text = "", LayoutOrder = nextOrder(),
}, list)
addCorner(ob, 9)
local od = make("Frame", {
Position = UDim2.fromOffset(10, 12), Size = UDim2.fromOffset(14, 14),
BackgroundColor3 = opt.color or Color3.new(1, 1, 1),
}, ob)
addCorner(od, 7)
if opt.noDot then od.Visible = false end
if opt.rainbow then T.rainbow[od] = true end
make("TextLabel", {
Position = UDim2.fromOffset(opt.noDot and 12 or 34, 0), Size = UDim2.new(1, -74, 1, 0), BackgroundTransparency = 1,
Text = opt.label, TextColor3 = THEME.Text, TextSize = 17, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
}, ob)
checks[opt.key] = T.icon("check", ob, 20, THEME.On)
checks[opt.key].AnchorPoint = Vector2.new(1, 0.5)
checks[opt.key].Position = UDim2.new(1, -8, 0.5, 0)
checks[opt.key].Visible = false
ob.Activated:Connect(function()
if opt.key == "all" then
for k in pairs(selected) do selected[k] = nil end
else
selected[opt.key] = (not selected[opt.key]) or nil
end
refreshAll()
end)
optButtons[opt.key] = ob
end
btn.Activated:Connect(function() list.Visible = not list.Visible end)
local function refresh()
local names, firstOpt = {}, nil
for _, opt in ipairs(options) do
if opt.key ~= "all" and selected[opt.key] then
names[#names + 1] = opt.label
firstOpt = firstOpt or opt
end
end
local none = #names == 0
if none then
valueLabel.Text = "الكل"
dot.Visible = false
valueLabel.Position = UDim2.fromOffset(12, 0)
valueLabel.Size = UDim2.new(1, -42, 1, 0)
T.rainbow[dot] = nil
elseif #names == 1 then
valueLabel.Text = names[1]
dot.Visible = true
dot.BackgroundColor3 = firstOpt.color or Color3.new(1, 1, 1)
valueLabel.Position = UDim2.fromOffset(32, 0)
valueLabel.Size = UDim2.new(1, -62, 1, 0)
T.rainbow[dot] = firstOpt.rainbow and true or nil
else
valueLabel.Text = table.concat(names, "، ")
dot.Visible = false
valueLabel.Position = UDim2.fromOffset(12, 0)
valueLabel.Size = UDim2.new(1, -42, 1, 0)
T.rainbow[dot] = nil
end
for _, opt in ipairs(options) do
local on = (opt.key == "all") and none or (selected[opt.key] == true)
optButtons[opt.key].BackgroundTransparency = on and 0 or 1
checks[opt.key].Visible = on
end
end
table.insert(refreshers, refresh)
register(holder, text)
refresh()
end
local function createDynDropdown(parent, text, getOptions, getter, setter, describe, onDelete)
local holder = make("Frame", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
LayoutOrder = nextOrder(),
}, parent)
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, holder)
local head = rowFrame(holder, 56)
head.LayoutOrder = 1
rowLabel(head, text, 190)
local btn = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(176, 38),
BackgroundColor3 = THEME.Panel, AutoButtonColor = false, Text = "",
}, head)
addCorner(btn, 10)
addStroke(btn, THEME.Line, 1, 0.3)
local dot = make("Frame", {
Position = UDim2.fromOffset(10, 12), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = Color3.new(1, 1, 1),
}, btn)
addCorner(dot, 7)
local valueLabel = make("TextLabel", {
Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -62, 1, 0), BackgroundTransparency = 1,
TextColor3 = THEME.Text, TextSize = 17, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
}, btn)
do
local ic = T.icon("updown", btn, 18, THEME.Text)
ic.AnchorPoint = Vector2.new(1, 0.5)
ic.Position = UDim2.new(1, -10, 0.5, 0)
end
local list = make("Frame", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = THEME.Row,
Visible = false, LayoutOrder = 2,
}, holder)
addCorner(list, 12)
addStroke(list, THEME.Line, 1, 0.55)
make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, list)
make("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }, list)
local function rebuild()
for _, c in ipairs(list:GetChildren()) do
if c:IsA("TextButton") then c:Destroy() end
end
local opts = getOptions()
local cur = getter()
for i, opt in ipairs(opts) do
if i > 40 then break end
local ob = make("TextButton", {
Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = THEME.RowSel,
BackgroundTransparency = (opt.key == cur) and 0 or 1,
AutoButtonColor = false, Text = "", LayoutOrder = i,
}, list)
addCorner(ob, 9)
local od = make("Frame", {
Position = UDim2.fromOffset(10, 12), Size = UDim2.fromOffset(14, 14),
BackgroundColor3 = opt.color or Color3.new(1, 1, 1),
}, ob)
addCorner(od, 7)
if opt.rainbow then T.rainbow[od] = true end
make("TextLabel", {
Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, onDelete and -78 or -44, 1, 0), BackgroundTransparency = 1,
Text = opt.label, TextColor3 = THEME.Text, TextSize = 17, Font = FONT,
TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
}, ob)
ob.Activated:Connect(function()
safe(text, setter, opt.key)
list.Visible = false
refreshAll()
end)
if onDelete then
local xb = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(26, 26),
BackgroundColor3 = THEME.Danger, BackgroundTransparency = 0.15, Text = "", AutoButtonColor = false, ZIndex = 3,
}, ob)
addCorner(xb, 13)
local ic = T.icon("close", xb, 14, Color3.new(1, 1, 1))
ic.AnchorPoint = Vector2.new(0.5, 0.5)
ic.Position = UDim2.fromScale(0.5, 0.5)
xb.Activated:Connect(function()
safe(text, onDelete, opt.key)
local n2 = rebuild()
list.Visible = n2 > 0
refreshAll()
end)
end
end
return #opts
end
btn.Activated:Connect(function()
if list.Visible then
list.Visible = false
else
local n = 0
safe(text, function() n = rebuild() end)
list.Visible = n > 0
end
end)
local function refresh()
local label, color, rainbow = describe(getter())
valueLabel.Text = label
dot.Visible = color ~= nil
valueLabel.Position = UDim2.fromOffset(color and 32 or 12, 0)
valueLabel.Size = UDim2.new(1, color and -62 or -42, 1, 0)
if color then dot.BackgroundColor3 = color end
T.rainbow[dot] = rainbow and true or nil
end
table.insert(refreshers, refresh)
register(holder, text)
refresh()
end
local function createButton(parent, text, callback, danger)
local btn = rowFrame(parent, 46, "TextButton")
btn.BackgroundColor3 = danger and THEME.Danger or THEME.RowSel
do
local bst = btn:FindFirstChildOfClass("UIStroke")
if bst then
bst.Color = danger and THEME.Danger or THEME.Accent
bst.Transparency = 0.4
end
end
-- نص يبدأ بـ {اسم_أيقونة} يرسم الأيقونة المطابقة على يسار الزر
local iconName, rest = string.match(text, "^{(%w+)}(.*)$")
if iconName then text = rest end
make("TextLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = text,
TextColor3 = THEME.Text, TextSize = 17, Font = FONT,
}, btn)
if iconName then
local ic = T.icon(iconName, btn, 24, THEME.Text, THEME.Cyan)
ic.AnchorPoint = Vector2.new(0, 0.5)
ic.Position = UDim2.new(0, 14, 0.5, 0)
end
btn.Activated:Connect(function() safe(text, callback) end)
register(btn, text)
return btn
end
local function createInfo(parent, text, searchable)
local row = rowFrame(parent, 0)
row.AutomaticSize = Enum.AutomaticSize.Y
row.Size = UDim2.new(1, 0, 0, 0)
make("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, row)
local label = make("TextLabel", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
Text = text, TextWrapped = true, TextColor3 = THEME.Text, TextSize = 16, Font = FONT,
TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
}, row)
if searchable then register(row, text) end
return label, row
end
local function createTextField(parent, text, placeholder)
local row = rowFrame(parent, 56)
rowLabel(row, text, 170)
local box = make("TextBox", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(156, 38),
BackgroundColor3 = THEME.Panel, Text = "", PlaceholderText = placeholder,
PlaceholderColor3 = Color3.fromRGB(170, 180, 205), TextColor3 = THEME.Text, TextSize = 16, Font = FONT,
ClearTextOnFocus = false,
}, row)
addCorner(box, 10)
addStroke(box, THEME.Line, 1, 0.3)
register(row, text)
return box
end
local function createInput(parent, text, placeholder, onSubmit)
local row = rowFrame(parent, 56)
rowLabel(row, text, 170)
local box = make("TextBox", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(156, 38),
BackgroundColor3 = THEME.Panel, Text = "", PlaceholderText = placeholder,
PlaceholderColor3 = Color3.fromRGB(170, 180, 205), TextColor3 = THEME.Text, TextSize = 16, Font = FONT,
ClearTextOnFocus = false,
}, row)
addCorner(box, 10)
addStroke(box, THEME.Line, 1, 0.3)
box.FocusLost:Connect(function()
local t = box.Text
if t ~= "" then
safe(text, onSubmit, t)
box.Text = ""
end
end)
register(row, text)
return row
end
do
local radarPage = newPage("الرادار", "radar")
section(radarPage, "الكشف (ESP)")
createToggle(radarPage, "تشغيل الكشف (ESP)", function() return state.espOn end, function(v)
state.espOn = v
if not v then
for _, radar in ipairs(radars) do clearMarkers(radar) end
end
end)
createToggle(radarPage, "رادار الضبان", function() return dhabRadar.enabled end, function(v) setRadar(dhabRadar, v) end)
createToggle(radarPage, "كشف اللاعبين", function() return playersRadar.enabled end, function(v) setRadar(playersRadar, v) end)
createToggle(radarPage, "كشف السيارات", function() return carsRadar.enabled end, function(v) setRadar(carsRadar, v) end)
createToggle(radarPage, "كشف الديرة", function() return villageRadar.enabled end, function(v) setRadar(villageRadar, v) end)
createToggle(radarPage, "كشف شيخ النفود", function() return T.sheikhRadar.enabled end, function(v) setRadar(T.sheikhRadar, v) end)
createToggle(radarPage, "تنبيه رسبنة شيخ الضبان", function() return T.sk.alert end, function(v) T.sk.alert = v end)
createToggle(radarPage, "رادار الجرابيع (كل الأنواع بأسمائها)", function() return T.jerboaRadar.enabled end, function(v) setRadar(T.jerboaRadar, v) end)
createToggle(radarPage, "الخطوط (Tracers)", function() return state.tracersOn end, function(v) state.tracersOn = v end)
local RARITY_OPTIONS = { { key = "all", label = "الكل", noDot = true } }
for _, key in ipairs(RARITY_ORDER) do
table.insert(RARITY_OPTIONS, {
key = key, label = RARITIES[key].label, color = RARITIES[key].color, rainbow = (key == "rainbow"),
})
end
section(radarPage, "الكشف حسب الندرة")
createToggle(radarPage, "تشغيل الكشف حسب الندرة", function() return dhabRadar.rarityFilter end,
function(v) dhabRadar.rarityFilter = v end)
createMultiDropdown(radarPage, "الندرة", RARITY_OPTIONS, dhabRadar.rarities)
section(radarPage, "العرض")
createToggle(radarPage, "علامات فوق الأهداف", function() return dhabRadar.markers end, function(v)
for _, radar in ipairs(radars) do
radar.markers = v
if not v then clearMarkers(radar) end
end
end)
T.createStepper(radarPage, "حجم العلامات + / -", function() return state.hudSize end,
function(v) state.hudSize = v; applyHudSize() end, CONFIG.MarkerMin, CONFIG.MarkerMax, 1)
createSlider(radarPage, "حجم الخط", function() return state.hudSize end,
function(v) state.hudSize = v; applyHudSize() end, CONFIG.MarkerMin, CONFIG.MarkerMax, 1, function(v) return tostring(v) end)
createSlider(radarPage, "مدى الرادار", function() return state.range end,
function(v) state.range = v end, 100, 2000, 50, function(v) return v .. " Studs" end)
for _, radar in ipairs(radars) do
radar.status = { Text = "" }
end
end
do
local speedPage = newPage("اللاعب", "bolt")
section(speedPage, "السرعة")
createToggle(speedPage, "تشغيل السرعة", function() return state.speedOn end, function(v)
state.speedOn = v
applyMovement()
end)
createSlider(speedPage, "سرعة اللاعب", function() return state.speed end,
function(v) state.speed = v; applyMovement() end, 16, CONFIG.SpeedMax, 2,
function(v) return v <= 16 and "عادي" or tostring(v) end)
do
local note = createInfo(speedPage, "السرعه الموصى بها 32 ما يعلق", false)
note.Name = "KeepColor"
note.TextColor3 = Color3.fromRGB(255, 70, 70)
note.TextSize = 13
end
section(speedPage, "القفز")
createToggle(speedPage, "تشغيل القفز", function() return state.jumpOn end, function(v)
state.jumpOn = v
applyMovement()
end)
createSlider(speedPage, "قوة القفز", function() return state.jump end,
function(v) state.jump = v; applyMovement() end, 50, CONFIG.JumpMax, 5,
function(v) return v <= 50 and "عادي" or tostring(v) end)
do
local note = createInfo(speedPage, "القوة الموصى بها 70 او 65 مايعلق", false)
note.Name = "KeepColor"
note.TextColor3 = Color3.fromRGB(255, 70, 70)
note.TextSize = 13
end
section(speedPage, "ميزات اللاعب")
createToggle(speedPage, "اختراق الجدران", function() return state.noclip end, function(v) state.noclip = v end)
track(RunService.Stepped:Connect(function()
if not state.noclip then return end
local char = getCharacter()
if not char then return end
for _, d in ipairs(char:GetDescendants()) do
if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false end
end
end))
end
do
local carPage = newPage("السيارة", "car")
section(carPage, "تيربو")
createToggle(carPage, "تيربو (Shift أو زر التيربو)", function() return state.nitroOn end, function(v) state.nitroOn = v end)
createSlider(carPage, "قوة التيربو", function() return state.nitroPower end,
function(v) state.nitroPower = v end, 100, 5000, 50, function(v) return v .. "%" end)
do
local note = createInfo(carPage, "قوة التيربو الموصى بها: 1000", false)
note.Name = "KeepColor"
note.TextColor3 = Color3.fromRGB(255, 70, 70)
note.TextSize = 13
end
createSlider(carPage, "أقصى سرعة للتيربو", function() return state.nitroMax end,
function(v) state.nitroMax = v end, 50, 700, 10, function(v) return v .. " سرعة" end)
do
local note = createInfo(carPage, "أقصى سرعة للتيربو الموصى بها: 250 (ما يعلق)", false)
note.Name = "KeepColor"
note.TextColor3 = Color3.fromRGB(255, 70, 70)
note.TextSize = 13
end
section(carPage, "طيران السيارة (VFly)")
createToggle(carPage, "تشغيل طيران السيارة (VFly)", function() return state.flyOn end, function(v)
state.flyOn = v
if not v then carFlags.up, carFlags.down = false, false end
end)
createSlider(carPage, "سرعة الطيران (1-13)", function() return state.flySpeed end,
function(v) state.flySpeed = v end, 1, 13, 1, function(v) return v .. "x" end)
section(carPage, "قفزة السيارة")
createSlider(carPage, "قوة القفزة", function() return state.carJump end,
function(v) state.carJump = v end, 50, 300, 10)
createButton(carPage, "قفزة عمودية", function() carKick() end)
createToggle(carPage, "زر القفز على الشاشة", function() return state.jumpBtn end,
function(v) state.jumpBtn = v end)
section(carPage, "المساعدات")
createToggle(carPage, "تقوية المساعدات (ثبات بدون نقز)", function() return state.suspOn end,
function(v) state.suspOn = v end)
createSlider(carPage, "قوة المساعدات", function() return state.suspPower end,
function(v) state.suspPower = v end, 0, 300, 10, function(v) return v .. "%" end)
createToggle(carPage, "ثبات الاتجاه (ما تحوص ولا تلف مع السرعة)", function() return state.stableOn end,
function(v) state.stableOn = v end)
section(carPage, "أزرار السيارة")
createToggle(carPage, "تحريك الأزرار (اسحب أي زر لمكانه)", function() return state.padEdit end,
function(v) state.padEdit = v end)
section(carPage, "مشي بدون بنزين")
createToggle(carPage, "مشي بدون بنزين (زر للأمام فقط)", function() return state.walkOn end,
function(v)
state.walkOn = v
if not v then state.walkClassic = false end
refreshAll()
end)
createSlider(carPage, "سرعة المشي", function() return state.walkSpeed end,
function(v) state.walkSpeed = v end, 10, 250, 10, function(v) return v .. " سرعة" end)
section(carPage, "تعديل السيارة")
createToggle(carPage, "جعل العوائق غير قابلة للمس", function() return state.ghostOn end, function(v)
state.ghostOn = v
if not v then ghostRestore(true) end
end)
createButton(carPage, "إعادة الدخول للسيارة", reenterCar)
do
local C = {
orig = setmetatable({}, { __mode = "k" }),
wo = setmetatable({}, { __mode = "k" }),
so = setmetatable({}, { __mode = "k" }),
springs = {}, modeCar = nil, liftMode = nil, base = nil,
body = nil, wheels = nil, scanT = -100, car = nil, light = nil, dirty = false, acc = 0, quick = nil,
GREEN = Color3.fromRGB(60, 255, 90),
WHEEL_WORDS = { "wheel", "tire", "tyre", "كفر", "عجل", "تاير", "جنط" },
SKIP_WORDS = { "light", "lamp", "glass", "window", "windshield", "نور", "ضوء", "مصباح", "زجاج", "شباك" },
MATS = { Plastic = Enum.Material.Plastic, SmoothPlastic = Enum.Material.SmoothPlastic,
Metal = Enum.Material.Metal, Foil = Enum.Material.Foil, Neon = Enum.Material.Neon },
MAT_LABEL = { orig = "أصلية", Plastic = "عادية", SmoothPlastic = "ناعمة", Metal = "معدن", Foil = "فويل", Neon = "نيون" },
QUICK = {
{ "أحمر", 230, 30, 30 }, { "أزرق", 30, 90, 240 }, { "أخضر", 30, 200, 80 },
{ "أسود", 15, 15, 15 }, { "أبيض", 245, 245, 245 }, { "ذهبي", 255, 190, 30 },
},
FXKEYS = { "carColorOn", "carR", "carG", "carB", "carRainbow", "carBlink", "carAnimSpeed", "carShine",
"carShinePulse", "carShinePower", "carMat", "carTrans", "carGlow", "carGlowPower", "carWheelColor",
"wheelOn", "wheelW", "wheelS", "liftOn", "liftLvl", "viewMode" },
VIEW = { orig = setmetatable({}, { __mode = "k" }), on = false, acc = 0, pos = nil },
VIEW_T = 0.65,
hoverParams = RaycastParams.new(),
}
C.hoverParams.FilterType = Enum.RaycastFilterType.Exclude
T.CarFX = C
state.viewMode = false
state.liftLvl = math.clamp(math.floor(state.liftLvl), 0, 5)

function C.topModel(seat)
local m = seat:FindFirstAncestorOfClass("Model")
while m and m.Parent and m.Parent:IsA("Model") do m = m.Parent end
return m
end

function C.info(p)
local o = C.orig[p]
if not o then
local inc = p.Transparency < 0.5 and p.Material ~= Enum.Material.Glass
and p.Material ~= Enum.Material.Neon and p.Material ~= Enum.Material.ForceField
and not matches(p.Name, C.SKIP_WORDS)
o = { inc = inc, c = p.Color, m = p.Material, r = p.Reflectance, t = p.Transparency }
C.orig[p] = o
end
return o
end

function C.setProp(p, o, prop, on, val, orig)
if on then
if p[prop] ~= val then p[prop] = val end
o["x" .. prop] = true
elseif o["x" .. prop] then
p[prop] = orig
o["x" .. prop] = nil
end
end

function C.scan(car)
local body, wheels, cyl, springs = {}, {}, {}, {}
for _, d in ipairs(car:GetDescendants()) do
if d:IsA("BasePart") then
local s = d.Size
local mx = math.max(s.X, s.Y, s.Z)
local par = d.Parent
local isW = C.wo[d] ~= nil or ((matches(d.Name, C.WHEEL_WORDS) or (par and par ~= car and matches(par.Name, C.WHEEL_WORDS))) and mx < 30)
if isW then
wheels[#wheels + 1] = d
else
if d:IsA("Part") and d.Shape == Enum.PartType.Cylinder and mx < 12 then cyl[#cyl + 1] = d end
body[#body + 1] = d
end
elseif d:IsA("SpringConstraint") then
springs[#springs + 1] = d
end
end
if #wheels == 0 and #cyl > 0 then
local set = {}
for _, w in ipairs(cyl) do set[w] = true end
local nb = {}
for _, b in ipairs(body) do if not set[b] then nb[#nb + 1] = b end end
wheels, body = cyl, nb
end
C.body, C.wheels, C.scanT, C.springs = body, wheels, os.clock(), springs
end

function C.setSpring(d, o, l)
if d.MaxLength < o.max + l then
pcall(function() d.MaxLength = o.max + l end)
pcall(function() d.FreeLength = o.free + l end)
pcall(function() d.MinLength = o.min + l end)
else
pcall(function() d.MinLength = o.min + l end)
pcall(function() d.FreeLength = o.free + l end)
pcall(function() d.MaxLength = o.max + l end)
end
end

function C.restoreAll()
for d, o in pairs(C.so) do
if o.on then
if d.Parent then C.setSpring(d, o, 0) end
o.on, o.l = nil, nil
end
end
for p, o in pairs(C.orig) do
if p.Parent then
if o.xColor then p.Color = o.c end
if o.xMaterial then p.Material = o.m end
if o.xReflectance then p.Reflectance = o.r end
if o.xTransparency then p.Transparency = o.t end
end
o.xColor, o.xMaterial, o.xReflectance, o.xTransparency = nil, nil, nil, nil
end
for w, o in pairs(C.wo) do
if o.on then
if w.Parent then w.Size = o.size end
o.on = nil
end
end
if C.light then C.light:Destroy() C.light = nil end
end

function C.step()
local any = state.carColorOn or state.carRainbow or state.carBlink or state.carMat ~= "orig"
or state.carShine or state.carShinePulse or state.carTrans > 0 or state.carGlow
or state.wheelOn or state.carWheelColor or state.liftOn
if not any then
if C.dirty then C.dirty = false C.restoreAll() end
return
end
C.dirty = true
local seat, root = getCar()
if not seat then return end
local car = C.topModel(seat)
if not car then return end
local now = os.clock()
if C.car ~= car or not C.body or now - C.scanT > 3 then
C.car = car
C.scan(car)
end
local colorize = state.carColorOn or state.carRainbow or state.carBlink
local col
if state.carRainbow then
col = Color3.fromHSV((now * state.carAnimSpeed * 0.1) % 1, 0.9, 1)
else
col = Color3.fromRGB(state.carR, state.carG, state.carB)
if state.carBlink and math.floor(now * state.carAnimSpeed * 1.5) % 2 == 1 then
col = Color3.new(1 - col.R, 1 - col.G, 1 - col.B)
end
end
local mat = C.MATS[state.carMat]
local refl = state.carShinePower / 100
if state.carShinePulse then refl = refl * (0.5 + 0.5 * math.sin(now * 4)) end
local shineOn = state.carShine or state.carShinePulse
local trans = state.carTrans / 100
for _, p in ipairs(C.body) do
if p.Parent then
local o = C.info(p)
if o.inc then
C.setProp(p, o, "Color", colorize, col, o.c)
C.setProp(p, o, "Material", mat ~= nil, mat, o.m)
C.setProp(p, o, "Reflectance", shineOn, refl, o.r)
C.setProp(p, o, "Transparency", trans > 0, trans, o.t)
end
end
end
-- الكفرات: العرض على محور الدوران، والحجم يُطبَّق على القطرين بنفس النسبة فيبقى الكفر دائري
local wheelTint = colorize and state.carWheelColor
local ws, ss = state.wheelW / 100, state.wheelS / 100
for _, w in ipairs(C.wheels) do
if w.Parent then
local o = C.info(w)
C.setProp(w, o, "Color", wheelTint, col, o.c)
local wo = C.wo[w]
if not wo then
local s = w.Size
local axis, mn = "X", s.X
if s.Y < mn then axis, mn = "Y", s.Y end
if s.Z < mn then axis, mn = "Z", s.Z end
wo = { size = s, axis = axis }
C.wo[w] = wo
end
if state.wheelOn then
local s = wo.size
local n
if wo.axis == "X" then n = Vector3.new(s.X * ws, s.Y * ss, s.Z * ss)
elseif wo.axis == "Y" then n = Vector3.new(s.X * ss, s.Y * ws, s.Z * ss)
else n = Vector3.new(s.X * ss, s.Y * ss, s.Z * ws) end
if (w.Size - n).Magnitude > 0.01 then w.Size = n end
wo.on = true
elseif wo.on then
w.Size = wo.size
wo.on = nil
end
end
end
-- رفع السيارة
local lift = state.liftOn and math.clamp(state.liftLvl, 0, 5) * 4 or 0
C.liftMode = (#C.springs > 0) and "spring" or "hover"
if state.liftOn and C.modeCar ~= car then
C.modeCar = car
notify(C.liftMode == "spring" and "رفع السيارة: عن طريق المساعدات" or "رفع السيارة: بالتحليق (لو ما تحركت استخدم تيربو أو مشي بدون بنزين)")
end
for _, d in ipairs(C.springs) do
if d.Parent then
local o = C.so[d]
if not o then
o = { free = d.FreeLength, min = d.MinLength, max = d.MaxLength }
C.so[d] = o
end
if lift > 0 then
if o.l ~= lift then
C.setSpring(d, o, lift)
o.l, o.on = lift, true
end
elseif o.on then
C.setSpring(d, o, 0)
o.l, o.on = nil, nil
end
end
end
if state.carGlow and root then
if not C.light or C.light.Parent ~= root then
if C.light then C.light:Destroy() end
local l = Instance.new("PointLight")
l.Name, l.Shadows, l.Parent = "skrobGlow", false, root
C.light = l
end
C.light.Color = col
C.light.Brightness = state.carGlowPower
C.light.Range = math.min(12 + state.carGlowPower * 4, 60)
elseif C.light then
C.light:Destroy()
C.light = nil
end
end

track(RunService.Heartbeat:Connect(function(dt)
C.acc += dt
local fast = state.carRainbow or state.carBlink or state.carShinePulse or state.carGlow
if C.acc < (fast and 0.04 or 0.25) then return end
C.acc = 0
safe("ألوان السيارة", C.step)
end))

-- رفع السيارة: المساعدات ترفع، وهذا يكمّل الارتفاع الناقص حتى يوصل المستوى المطلوب
track(RunService.Heartbeat:Connect(function()
if not state.liftOn or state.liftLvl <= 0 or state.flyOn or T.navBusy then
C.base = nil
return
end
local seat, root = getCar()
if not seat then
C.base = nil
return
end
C.hoverParams.FilterDescendantsInstances = { C.topModel(seat) or seat, getCharacter() }
local hit = workspace:Raycast(root.Position, Vector3.new(0, -3000, 0), C.hoverParams)
if not hit then return end
local d = hit.Distance
if not C.base then C.base = d end
local target = C.base + math.min(state.liftLvl, 5) * 4
local lo = (C.liftMode == "hover") and -120 or 0
local vy = math.clamp((target - d) * 6, lo, 120)
local v = root.AssemblyLinearVelocity
if (vy > 0 and v.Y < vy) or vy < 0 then
root.AssemblyLinearVelocity = Vector3.new(v.X, vy, v.Z)
end
end))

-- وضع التعديل: القائمة تصغر وتنزاح للزاوية وتصير شفافة عشان تشوف السيارة
function C.viewApply()
local V = C.VIEW
if not V.on then
V.on = true
V.pos = window.Position
window.Position = UDim2.fromOffset(4, 4)
task.defer(function() pcall(clampFrame, window) end)
end
window.BackgroundTransparency = 0.92
local target = state.userScale * 0.55
if uiScale.Scale ~= target then uiScale.Scale = target end
for _, d in ipairs(window:GetDescendants()) do
if (d:IsA("Frame") or d:IsA("TextButton") or d:IsA("ScrollingFrame") or d:IsA("TextBox"))
and d.BackgroundTransparency < C.VIEW_T and d.AbsoluteSize.Y >= 30 and not d:IsDescendantOf(sidebar) then
if V.orig[d] == nil then V.orig[d] = d.BackgroundTransparency end
d.BackgroundTransparency = C.VIEW_T
end
end
end

function C.viewRestore()
local V = C.VIEW
if not V.on then return end
V.on = false
window.BackgroundTransparency = state.bgTransparency
uiScale.Scale = state.userScale
for d, t in pairs(V.orig) do
if d.Parent and math.abs(d.BackgroundTransparency - C.VIEW_T) < 0.001 then d.BackgroundTransparency = t end
V.orig[d] = nil
end
if V.pos then
window.Position = V.pos
V.pos = nil
task.defer(function() pcall(clampFrame, window) end)
end
end

track(RunService.Heartbeat:Connect(function(dt)
local V = C.VIEW
V.acc += dt
if V.acc < 0.25 then return end
V.acc = 0
if state.viewMode and isOpen then
safe("وضع التعديل", C.viewApply)
elseif not state.viewMode and V.on then
safe("وضع التعديل", C.viewRestore)
end
end))

-- إطار أخضر على كل ميزة جديدة
function C.green(parent)
local last, lo
for _, c in ipairs(parent:GetChildren()) do
if c:IsA("GuiObject") and (not lo or c.LayoutOrder > lo) then last, lo = c, c.LayoutOrder end
end
if not last then return end
local st = last:FindFirstChildOfClass("UIStroke") or addStroke(last, C.GREEN, 2, 0)
st.Color, st.Thickness, st.Transparency = C.GREEN, 2, 0
end
function C.quickPick(v)
local q = C.QUICK[v]
state.carR, state.carG, state.carB = q[2], q[3], q[4]
state.carColorOn, state.carRainbow = true, false
C.quick = v
end
function C.quickLabel(v) return C.QUICK[v][1] end
function C.quickGet() return C.quick end
function C.matLabel(v) return C.MAT_LABEL[v] end
function C.matGet() return state.carMat end
function C.matPick(v) state.carMat = v end
local function add(fn, ...)
fn(carPage, ...)
C.green(carPage)
end

section(carPage, "وضع التعديل (جديد)")
add(createToggle, "وضع التعديل: قائمة صغيرة وشفافة بالزاوية عشان أشوف السيارة", function() return state.viewMode end, function(v) state.viewMode = v end)

section(carPage, "ألوان ولمعان السيارة (جديد)")
add(createToggle, "تغيير لون السيارة", function() return state.carColorOn end, function(v) state.carColorOn = v end)
add(createSlider, "اللون: أحمر", function() return state.carR end, function(v) state.carR = v; C.quick = nil end, 0, 255, 5)
add(createSlider, "اللون: أخضر", function() return state.carG end, function(v) state.carG = v; C.quick = nil end, 0, 255, 5)
add(createSlider, "اللون: أزرق", function() return state.carB end, function(v) state.carB = v; C.quick = nil end, 0, 255, 5)
add(createChips, "ألوان جاهزة", { 1, 2, 3 }, C.quickGet, C.quickPick, C.quickLabel)
add(createChips, "ألوان جاهزة ", { 4, 5, 6 }, C.quickGet, C.quickPick, C.quickLabel)
add(createToggle, "تلوين متحرك (قوس قزح)", function() return state.carRainbow end, function(v) state.carRainbow = v end)
add(createToggle, "وميض الألوان (شرطة)", function() return state.carBlink end, function(v) state.carBlink = v end)
add(createSlider, "سرعة التلوين والوميض", function() return state.carAnimSpeed end, function(v) state.carAnimSpeed = v end, 1, 20, 1)
add(createToggle, "لمعان السيارة", function() return state.carShine end, function(v) state.carShine = v end)
add(createToggle, "لمعان نابض (يلمع ويخفت)", function() return state.carShinePulse end, function(v) state.carShinePulse = v end)
add(createSlider, "قوة اللمعان", function() return state.carShinePower end, function(v) state.carShinePower = v end, 0, 100, 5, function(v) return v .. "%" end)
add(createChips, "خامة السيارة", { "orig", "SmoothPlastic", "Metal" }, C.matGet, C.matPick, C.matLabel)
add(createChips, "خامة السيارة ", { "Foil", "Neon", "Plastic" }, C.matGet, C.matPick, C.matLabel)
add(createSlider, "شفافية الهيكل", function() return state.carTrans end, function(v) state.carTrans = v end, 0, 80, 5, function(v) return v .. "%" end)
add(createToggle, "إضاءة تحت السيارة (بلون السيارة)", function() return state.carGlow end, function(v) state.carGlow = v end)
add(createSlider, "قوة الإضاءة", function() return state.carGlowPower end, function(v) state.carGlowPower = v end, 1, 10, 1)
add(createToggle, "تلوين الكفرات مع السيارة", function() return state.carWheelColor end, function(v) state.carWheelColor = v end)

section(carPage, "رفع السيارة (جديد)")
add(createToggle, "رفع السيارة", function() return state.liftOn end, function(v) state.liftOn = v end)
add(createSlider, "مستوى الرفع (0 - 5)", function() return state.liftLvl end, function(v)
state.liftLvl = v
state.liftOn = v > 0
end, 0, 5, 1, function(v) return v == 0 and "مطفي" or ("مستوى " .. v) end)

section(carPage, "حجم الكفرات (جديد)")
add(createToggle, "تغيير حجم الكفرات", function() return state.wheelOn end, function(v) state.wheelOn = v end)
add(createSlider, "عرض الكفر", function() return state.wheelW end, function(v) state.wheelW = v end, 60, 250, 5, function(v) return v .. "%" end)
add(createSlider, "سمك الكفر (حجم الدائرة)", function() return state.wheelS end, function(v) state.wheelS = v end, 70, 200, 5, function(v) return v .. "%" end)
add(createButton, "إرجاع السيارة والكفرات للأصل", function()
for _, k in ipairs(C.FXKEYS) do state[k] = DEFAULTS[k] end
C.quick = nil
refreshAll()
notify("تم إرجاع شكل السيارة")
end, true)
end
end
do
local tpPage = newPage("التنقل", "navigate")
local sitOn
local holdToken = 0
local function topObjOf(inst)
local m = inst:FindFirstAncestorOfClass("Model")
local obj = m
while obj and obj.Parent and obj.Parent:IsA("Model") do obj = obj.Parent end
return obj or inst
end
-- القلص/الكرفان: كل موديل مربوط بالسيارة (لحام أو قيد أو حبل) ننقله معها بنفس الوضع النسبي
function T.attachedFor(obj, pv)
local found, seen = {}, { [obj] = true }
local queue, qi = { obj }, 1
local function consider(other, from)
if not (other and other:IsA("BasePart")) or other == from or other:IsDescendantOf(from) then return end
if other.Anchored then return end
local top = topObjOf(other)
if seen[top] or top == workspace then return end
if top:IsA("Model") then
if Players:GetPlayerFromCharacter(top) then return end
local okz, sz = pcall(function() return top:GetExtentsSize() end)
if okz and math.max(sz.X, sz.Y, sz.Z) > 400 then return end
end
seen[top] = true
found[#found + 1] = top
queue[#queue + 1] = top
end
local function fromJoint(j, part, cur)
if j:IsA("JointInstance") or j:IsA("WeldConstraint") then
consider(j.Part0 == part and j.Part1 or j.Part0, cur)
elseif j:IsA("Constraint") then
local a0, a1 = j.Attachment0, j.Attachment1
local p0, p1 = a0 and a0.Parent, a1 and a1.Parent
consider(p0 == part and p1 or p0, cur)
end
end
while qi <= #queue and #found < 40 do
local cur = queue[qi]
qi += 1
local list = cur:IsA("BasePart") and { cur } or cur:GetDescendants()
for _, part in ipairs(list) do
if part:IsA("BasePart") then
local okj, joints = pcall(function() return part:GetJoints() end)
if okj then
for _, j in ipairs(joints) do fromJoint(j, part, cur) end
end
end
end
end
if #found == 0 then
-- احتياط: بعض الألعاب تربط القلص بقيد خارج موديل السيارة، نفحص القيود في الخريطة
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("Constraint") or d:IsA("WeldConstraint") then
local pa, pb
if d:IsA("WeldConstraint") then
pa, pb = d.Part0, d.Part1
else
pa, pb = d.Attachment0 and d.Attachment0.Parent, d.Attachment1 and d.Attachment1.Parent
end
if pa and pb and pa:IsA("BasePart") and pb:IsA("BasePart") then
if pa:IsDescendantOf(obj) and not pb:IsDescendantOf(obj) then
consider(pb, obj)
elseif pb:IsDescendantOf(obj) and not pa:IsDescendantOf(obj) then
consider(pa, obj)
end
end
end
end
end
local out = {}
for _, inst in ipairs(found) do
local okp, ipv = pcall(function() return inst:GetPivot() end)
if okp then out[#out + 1] = { inst = inst, rel = pv:ToObjectSpace(ipv) } end
end
return out
end
function T.moveExtras(list, cf)
for _, ex in ipairs(list or {}) do
if ex.inst.Parent then
pcall(function()
ex.inst:PivotTo(cf * ex.rel)
local p = ex.inst:IsA("BasePart") and ex.inst or (ex.inst.PrimaryPart or ex.inst:FindFirstChildWhichIsA("BasePart", true))
if p then
p.AssemblyLinearVelocity = Vector3.zero
p.AssemblyAngularVelocity = Vector3.zero
end
end)
end
end
end
local function holdCar(obj, goal, rot, dur, extras)
holdToken += 1
local my = holdToken
task.spawn(function()
local t0 = os.clock()
while holdToken == my and os.clock() - t0 < dur do
local s2, r2 = getCar()
if not s2 then break end
local cf = CFrame.new(goal) * rot
if (obj:GetPivot().Position - goal).Magnitude > 4 then
pcall(function() obj:PivotTo(cf) end)
end
r2.AssemblyLinearVelocity = Vector3.zero
r2.AssemblyAngularVelocity = Vector3.zero
if extras and #extras > 0 then
for _, ex in ipairs(extras) do
if ex.inst.Parent then
local okp, ipv = pcall(function() return ex.inst:GetPivot() end)
if okp and (ipv.Position - (cf * ex.rel).Position).Magnitude > 4 then
T.moveExtras({ ex }, cf)
end
end
end
end
RunService.Heartbeat:Wait()
end
end)
end
-- تحميل المنطقة حول موقع بعيد (للخرائط اللي تحمّل تدريجياً) قبل الانتقال له
local function loadAround(pos, timeout)
local okS, streaming = pcall(function() return workspace.StreamingEnabled end)
if okS and streaming == true then
pcall(function() player:RequestStreamAroundAsync(pos, timeout or 4) end)
end
end
local function teleportTo(pos)
local seat, root = getCar()
local target = pos + Vector3.new(0, 6, 0)
local from = root and root.Position
if not from then
local hrp0 = getRootPart()
from = hrp0 and hrp0.Position
end
local far = from ~= nil and (from - pos).Magnitude > 1200
if far then
loadAround(pos, 4)
seat, root = getCar()
end
if seat then
local model = seat:FindFirstAncestorOfClass("Model")
local obj = model
while obj and obj.Parent and obj.Parent:IsA("Model") do obj = obj.Parent end
obj = obj or root
local pv = obj:GetPivot()
local rot = pv - pv.Position
local attached = T.attachedFor(obj, pv)
local cf = CFrame.new(target) * rot
obj:PivotTo(cf)
T.moveExtras(attached, cf)
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
holdCar(obj, target, rot, (far and 4 or 2) + (#attached > 0 and 1.5 or 0), attached)
return true
end
local hrp = getRootPart()
if hrp then
hrp.CFrame = CFrame.new(target)
hrp.AssemblyLinearVelocity = Vector3.zero
return true
end
return false
end
local function instPos(inst)
if inst:IsA("Model") then return inst:GetPivot().Position end
if inst:IsA("BasePart") then return inst.Position end
return nil
end
local function nearestOf(list, words, pred)
local myRoot = getRootPart()
if not myRoot then return nil end
local best, bd
for _, inst in ipairs(list) do
if inst.Parent and (not words or matches(inst.Name, words)) and (not pred or pred(inst)) then
local pos = instPos(inst)
if pos then
local d = (pos - myRoot.Position).Magnitude
if not bd or d < bd then best, bd = pos, d end
end
end
end
return best
end
-- موقعي الحالي (سيارتي إذا راكب، وإلا شخصيتي) بدون الإزاحة الإضافية حق الانتقال
local function currentSpot()
local seat, root = getCar()
if seat then
local model = seat:FindFirstAncestorOfClass("Model")
local obj = model
while obj and obj.Parent and obj.Parent:IsA("Model") do obj = obj.Parent end
obj = obj or root
return obj:GetPivot().Position - Vector3.new(0, 6, 0)
end
local hrp = getRootPart()
if hrp then return hrp.Position - Vector3.new(0, 6, 0) end
return nil
end
-- البحث عن مكان بعيد: يجرب القائمة الحالية، ثم يمسح الخريطة حولك بطلبات تحميل بعيدة حتى يلقاه
local locating = false
local function locate(key, getFn, scanObj, words, label, pred)
local pos = nearestOf(getFn(), words, pred)
if pos then
if key then T.places[key] = pos end
return pos
end
if key and T.places[key] then return T.places[key] end
if locating then
notify("البحث شغّال الآن، انتظر", "error")
return nil
end
locating = true
local result
pcall(function()
scanObj.t = -100
for _ = 1, 5 do
task.wait(0.4)
result = nearestOf(getFn(), words, pred)
if result then return end
end
local okS, streaming = pcall(function() return workspace.StreamingEnabled end)
if not (okS and streaming == true) then return end
notify("جاري البحث عن " .. label .. " في الأماكن البعيدة، انتظر قليلاً...")
local hrp = getRootPart()
local origin = hrp and hrp.Position or Vector3.zero
for ri, r in ipairs({ 1500, 3000, 4500, 6500, 9000, 12000 }) do
for i = 0, 11 do
local a = math.rad(i * 30 + ri * 7)
local p = origin + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
task.spawn(function()
pcall(function() player:RequestStreamAroundAsync(p, 2) end)
end)
end
task.wait(1.8)
scanObj.t = -100
for _ = 1, 4 do
task.wait(0.5)
result = nearestOf(getFn(), words, pred)
if result then return end
end
end
end)
locating = false
if result and key then T.places[key] = result end
return result
end
local function ownedByMe(inst)
if string.find(string.lower(inst.Name), string.lower(player.Name), 1, true) then return true end
for _, v in pairs(inst:GetAttributes()) do
if v == player.Name or v == player.DisplayName or v == player.UserId then return true end
end
for _, ch in ipairs(inst:GetChildren()) do
if ch:IsA("ObjectValue") and ch.Value == player then return true end
if ch:IsA("StringValue") and (ch.Value == player.Name or ch.Value == player.DisplayName) then return true end
if (ch:IsA("IntValue") or ch:IsA("NumberValue")) and ch.Value == player.UserId then return true end
end
return false
end
local function ownerOf(model)
for k, v in pairs(model:GetAttributes()) do
if matches(k, { "owner", "player", "مالك", "صاحب" }) then
if type(v) == "string" and v ~= "" then return v end
if type(v) == "number" then
local plr = Players:GetPlayerByUserId(v)
if plr then return plr.DisplayName end
end
end
end
for _, ch in ipairs(model:GetChildren()) do
if ch:IsA("ValueBase") and matches(ch.Name, { "owner", "player", "مالك", "صاحب" }) then
if ch:IsA("StringValue") and ch.Value ~= "" then return ch.Value end
if ch:IsA("ObjectValue") and ch.Value then return ch.Value.Name end
end
end
local nm = string.lower(model.Name)
local par = model.Parent and string.lower(model.Parent.Name) or ""
for _, plr in ipairs(Players:GetPlayers()) do
local pn = string.lower(plr.Name)
if string.find(nm, pn, 1, true) or par == pn then return plr.DisplayName end
end
return nil
end
section(tpPage, "سيارات اللاعبين")
-- أسماء السيارات بالعربي: الاسم الداخلي (مثل DH_رقم_LX6002__46) يتحول لاسم لاعب + اسم سيارة عربي.
-- القائمة الأولى: سيارات معروفة (الأخصّ فوق). لإضافة سيارة: { "جزء من الاسم بحروف صغيرة وبدون _ أو مسافات", "الاسم العربي" }
T.CAR_NAMES = {
{ "supersafari", "نيسان باترول سوبر سفاري" }, { "patrol", "نيسان باترول" }, { "safari", "نيسان سفاري" },
{ "armada", "نيسان أرمادا" }, { "altima", "نيسان ألتيما" }, { "maxima", "نيسان ماكسيما" }, { "sunny", "نيسان صني" },
{ "sierra", "جمس سييرا" }, { "seirra", "جمس سييرا" }, { "yukon", "جمس يوكن" }, { "terrain", "جمس تيرين" }, { "gmc", "جمس" },
{ "lx600", "لكزس إل إكس 600" }, { "lx570", "لكزس إل إكس 570" }, { "gx460", "لكزس جي إكس 460" }, { "es350", "لكزس إي إس 350" },
{ "bronco", "فورد برونكو" }, { "bronca", "فورد برونكو" }, { "f150", "فورد إف 150" }, { "f250", "فورد إف 250" },
{ "raptor", "فورد رابتر" }, { "explorer", "فورد إكسبلورر" }, { "expedition", "فورد إكسبيديشن" }, { "mustang", "فورد موستنق" },
{ "ranger", "فورد رينجر" }, { "navigator", "لينكولن نافيجيتور" },
{ "landcruiser", "تويوتا لاندكروزر" }, { "gxr", "لاندكروزر جي إكس آر" }, { "vxr", "لاندكروزر في إكس آر" },
{ "prado", "تويوتا برادو" }, { "fortuner", "تويوتا فورتشنر" }, { "sequoia", "تويوتا سيكويا" }, { "tundra", "تويوتا تندرا" },
{ "hilux", "تويوتا هايلوكس" }, { "tacoma", "تويوتا تاكوما" }, { "camry", "تويوتا كامري" }, { "corolla", "تويوتا كورولا" },
{ "yaris", "تويوتا يارس" }, { "avalon", "تويوتا أفالون" }, { "rav4", "تويوتا راف فور" }, { "supra", "تويوتا سوبرا" },
{ "tahoe", "شيفروليه تاهو" }, { "suburban", "شيفروليه سوبربان" }, { "silverado", "شيفروليه سلفرادو" },
{ "camaro", "شيفروليه كمارو" }, { "corvette", "شيفروليه كورفيت" }, { "malibu", "شيفروليه ماليبو" }, { "colorado", "شيفروليه كولورادو" },
{ "escalade", "كاديلاك إسكاليد" }, { "cadillac", "كاديلاك" },
{ "g63", "مرسيدس جي 63" }, { "gclass", "مرسيدس جي كلاس" }, { "gwagon", "مرسيدس جي كلاس" }, { "maybach", "مرسيدس مايباخ" },
{ "mercedes", "مرسيدس" }, { "bmw", "بي إم دبليو" }, { "audi", "أودي" },
{ "grandcherokee", "جيب جراند شيروكي" }, { "cherokee", "جيب شيروكي" }, { "wrangler", "جيب رانجلر" }, { "gladiator", "جيب جلادييتور" },
{ "charger", "دودج تشارجر" }, { "challenger", "دودج تشالنجر" }, { "durango", "دودج دورانجو" },
{ "rangerover", "رينج روفر" }, { "defender", "لاند روفر ديفندر" }, { "discovery", "لاند روفر ديسكفري" },
{ "pajero", "ميتسوبيشي باجيرو" }, { "montero", "ميتسوبيشي مونتيرو" }, { "jimny", "سوزوكي جمني" },
{ "hummer", "همر" }, { "cybertruck", "تسلا سايبر ترك" }, { "tesla", "تسلا" }, { "urus", "لامبورجيني أوروس" },
{ "porsche", "بورش" }, { "cayenne", "بورش كايين" }, { "bentley", "بنتلي" }, { "rolls", "رولز رويس" },
{ "hyundai", "هيونداي" }, { "kia", "كيا" }, { "honda", "هوندا" }, { "mazda", "مازدا" },
{ "ram", "دودج رام" }, { "lx", "لكزس إل إكس" },
}
-- كلمات للتحويل لما ما تطابق السيارة أي اسم فوق (تُحوَّل كلمة كلمة، وغير المعروف يُكتب بحروف عربية)
T.CAR_WORDS = {
toyota = "تويوتا", nissan = "نيسان", ford = "فورد", chevrolet = "شيفروليه", chevy = "شيفروليه", dodge = "دودج",
jeep = "جيب", lexus = "لكزس", mercedes = "مرسيدس", benz = "بنز", hyundai = "هيونداي", kia = "كيا", honda = "هوندا",
mazda = "مازدا", mitsubishi = "ميتسوبيشي", suzuki = "سوزوكي", land = "لاند", rover = "روفر", range = "رينج",
cruiser = "كروزر", super = "سوبر", sport = "سبورت", sports = "سبورت", pickup = "بيك أب", truck = "شاحنة",
suv = "إس يو في", van = "فان", classic = "كلاسيك", limited = "ليميتد", edition = "إديشن", black = "أسود",
white = "أبيض", red = "أحمر", blue = "أزرق", gold = "ذهبي", silver = "فضي", old = "قديم", new = "جديد",
car = "سيارة", desert = "صحراء", offroad = "أوف رود", turbo = "تيربو",
}
T.LETTER_NAMES = {
a = "إيه", b = "بي", c = "سي", d = "دي", e = "إي", f = "إف", g = "جي", h = "إتش", i = "آي", j = "جيه",
k = "كي", l = "إل", m = "إم", n = "إن", o = "أو", p = "بي", q = "كيو", r = "آر", s = "إس", t = "تي",
u = "يو", v = "في", w = "دبليو", x = "إكس", y = "واي", z = "زد",
}
T.DIGRAPHS = {
sh = "ش", ch = "تش", kh = "خ", th = "ث", ph = "ف", ck = "ك", ee = "ي", oo = "و", ou = "و", ai = "ي", ea = "ي",
ss = "س", ll = "ل", rr = "ر", tt = "ت", nn = "ن", mm = "م", pp = "ب", dd = "د", ff = "ف", gg = "ج",
}
T.LETTERS = {
a = "ا", b = "ب", c = "ك", d = "د", e = "ي", f = "ف", g = "ج", h = "ه", i = "ي", j = "ج", k = "ك", l = "ل", m = "م",
n = "ن", o = "و", p = "ب", q = "ق", r = "ر", s = "س", t = "ت", u = "و", v = "ف", w = "و", x = "كس", y = "ي", z = "ز",
}
-- تحويل كلمة إنجليزية لحروف عربية (آخر حل إذا الكلمة غير معروفة)
function T.translit(w)
local out, last = {}, ""
local i = 1
while i <= #w do
local piece
local two = string.sub(w, i, i + 1)
if T.DIGRAPHS[two] then
piece = T.DIGRAPHS[two]
i += 2
else
local ch = string.sub(w, i, i)
piece = T.LETTERS[ch] or ""
if ch == "c" then
local nx = string.sub(w, i + 1, i + 1)
if nx == "e" or nx == "i" or nx == "y" then piece = "س" end
end
i += 1
end
local isVowel = (piece == "ا" or piece == "ي" or piece == "و")
if not (isVowel and (last == "ا" or last == "ي" or last == "و")) and piece ~= "" then
out[#out + 1] = piece
last = piece
end
end
return table.concat(out)
end
function T.arabize(rest)
local spaced = string.gsub(rest, "(%l)(%u)", "%1 %2")
spaced = string.gsub(spaced, "(%a)(%d)", "%1 %2")
spaced = string.gsub(spaced, "(%d)(%a)", "%1 %2")
local words = {}
for tok in string.gmatch(spaced, "[%w]+") do
local low = string.lower(tok)
if string.match(tok, "^%d+$") then
words[#words + 1] = tok
elseif T.CAR_WORDS[low] then
words[#words + 1] = T.CAR_WORDS[low]
elseif #tok <= 4 and tok == string.upper(tok) then
local sp = {}
for ch in string.gmatch(low, "%a") do sp[#sp + 1] = T.LETTER_NAMES[ch] or "" end
words[#words + 1] = table.concat(sp, " ")
else
words[#words + 1] = T.translit(low)
end
end
return table.concat(words, " ")
end
function T.carInfo(inst)
local m, uid, rest = inst, nil, nil
for _ = 1, 6 do
if not m or m == workspace then break end
uid, rest = string.match(m.Name, "^DH_(%d+)_(.+)$")
if uid then break end
m = m.Parent
end
if not uid then rest = inst.Name end
rest = string.gsub(rest, "__%d+$", "")
local key = string.gsub(string.lower(rest), "[%s_%-]", "")
local title
for _, p in ipairs(T.CAR_NAMES) do
if string.find(key, p[1], 1, true) then title = p[2] break end
end
title = title or T.arabize(rest)
local owner
if uid then
local plr = Players:GetPlayerByUserId(tonumber(uid))
if plr then owner = plr.DisplayName end
end
return owner, title
end
local function carOptions()
local myRoot = getRootPart()
local arr = {}
for _, e in ipairs(collectCars()) do
local d = myRoot and (e.root.Position - myRoot.Position).Magnitude or 0
local owner, title = T.carInfo(e.inst)
owner = owner or ownerOf(e.inst)
local label = (owner and (owner .. " · ") or "") .. title
T.carLabels[e.inst] = label
arr[#arr + 1] = { key = e.inst, label = label, color = Color3.fromRGB(90, 220, 255), d = d }
end
table.sort(arr, function(a, b) return a.d < b.d end)
return arr
end
createDynDropdown(tpPage, "سيارات اللاعبين", carOptions,
function() return T.car end,
function(k) T.car = k end,
function(k)
if k and k.Parent then
return T.carLabels[k] or k.Name, Color3.fromRGB(90, 220, 255)
end
if #carGet() == 0 then return "ما فيه سيارات" end
return "اختر سيارة"
end)
local seatGet, seatScan = makeScanner(function(inst) return inst:IsA("Seat") end)
function sitOn(seat)
local hum, hrp = getHumanoid(), getRootPart()
if not hum or not hrp or not seat then return false end
if T.allowSeat then T.allowSeat(6) end
hum.Sit = false
local okD, origDisabled = pcall(function() return seat.Disabled end)
pcall(function() seat.Disabled = false end)
local sat = false
for _ = 1, 50 do
if hum.SeatPart == seat then
sat = true
break
end
if not seat.Parent then break end
hrp.CFrame = seat.CFrame * CFrame.new(0, 1, 0)
hrp.AssemblyLinearVelocity = Vector3.zero
pcall(function() seat:Sit(hum) end)
task.wait(0.06)
end
if not sat then sat = (hum.SeatPart == seat) end
if sat then
-- نسجّله كمقعد "مُدار": يُقفل تلقائياً بعد ما تنزل منه فلا يركبك مجرد اللمس أو الاقتراب،
-- ويُفتح فقط وأنت جالس عليه فعلاً أو خلال نافذة ركوب مقصودة لاحقة.
T.managedSeats[seat] = true
elseif okD and seat.Parent then
-- فشلت المحاولة: نرجّع حالة "Disabled" الأصلية كما كانت
pcall(function() seat.Disabled = origDisabled end)
end
return sat
end
-- مقعد السواق: VehicleSeat أولاً، ثم أي كرسي اسمه يدل على السواق، ثم الأمامي الأيسر (ما نختار راكب أبداً)
T.DRIVER_WORDS = { "driver", "drive", "pilot", "سواق", "سائق", "قائد", "قياده", "قيادة" }
T.PASSENGER_WORDS = { "passenger", "pass", "rear", "back", "rider", "راكب", "ركاب", "خلف" }
function T.pickDriverSeat(model)
if model:IsA("Seat") or model:IsA("VehicleSeat") then return model end
local seats = {}
for _, d in ipairs(model:GetDescendants()) do
if d:IsA("VehicleSeat") or d:IsA("Seat") then seats[#seats + 1] = d end
end
if #seats == 0 then return nil end
local okp, pv = pcall(function() return model:GetPivot() end)
local center = okp and pv.Position or seats[1].Position
local ref = seats[1]
for _, st in ipairs(seats) do
if st:IsA("VehicleSeat") then ref = st break end
end
local fwd, rgt = ref.CFrame.LookVector, ref.CFrame.RightVector
local best, bestScore
for i, st in ipairs(seats) do
local score = 0
if st:IsA("VehicleSeat") then score += 1000 end
local nm = st.Name .. " " .. (st.Parent and st.Parent.Name or "")
if matches(nm, T.DRIVER_WORDS) then score += 400 end
if matches(nm, T.PASSENGER_WORDS) then score -= 400 end
local off = st.Position - center
score += off:Dot(fwd) * 2 - off:Dot(rgt) * 0.5 - i * 0.01
if not bestScore or score > bestScore then best, bestScore = st, score end
end
return best
end
local function rideCar(model)
if not model or not model.Parent then
notify("اختر سيارة أولاً", "error")
return false
end
if not getHumanoid() or not getRootPart() then
notify("الشخصية غير متوفرة", "error")
return false
end
local seat = T.pickDriverSeat(model)
if not seat then
notify("ما لقيت مقعد السواق في السيارة", "error")
return false
end
if seat.Occupant ~= nil then
notify("مقعد السواق مشغول", "error")
return false
end
if sitOn(seat) then
notify("تم الجلوس في مقعد السواق")
return true
end
notify("ما انقبل الجلوس في مقعد السواق (السيارة مقفلة من اللعبة غالبًا)", "error")
return false
end
local function sitNear(pos, maxD)
local seat
for attempt = 1, 10 do
local best, bd
for _, st in ipairs(seatGet()) do
if st.Parent and st.Occupant == nil and not st.Disabled then
local m = st:FindFirstAncestorOfClass("Model")
if not (m and m:FindFirstChildWhichIsA("VehicleSeat", true)) then
local d = (st.Position - pos).Magnitude
if d < (maxD or 200) and (not bd or d < bd) then best, bd = st, d end
end
end
end
seat = best
if seat then break end
seatScan.t = -100
task.wait(0.5)
end
if not seat then
notify("ما لقيت كرسي قريب", "error")
return
end
if sitOn(seat) then notify("جلست على الكرسي") else notify("ما انقبل الجلوس", "error") end
end
createButton(tpPage, "قيادة السيارة المحددة (مقعد السواق)", function() rideCar(T.car) end)
section(tpPage, "الأماكن")
createButton(tpPage, "{village}التنقل إلى القرية", function()
local pos = locate("village", villageGet, villageScan, CONFIG.VillageWords, "الديرة")
if not pos then
notify("ما لقيت الديرة في الخريطة", "error")
return
end
teleportTo(pos)
notify("تم الانتقال: الديرة")
task.spawn(function()
task.wait(0.8)
sitNear(pos)
end)
end)
function T.tagLast(parent, text)
local last, lo
for _, c in ipairs(parent:GetChildren()) do
if c:IsA("GuiObject") and (not lo or c.LayoutOrder > lo) then last, lo = c, c.LayoutOrder end
end
if not last then return end
for _, c in ipairs(last:GetChildren()) do
if c:IsA("TextLabel") and c.Name ~= "TagSmall" then c.Position = UDim2.fromOffset(0, -7) end
end
make("TextLabel", {
Name = "TagSmall", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -3),
Size = UDim2.new(1, -20, 0, 13), BackgroundTransparency = 1, Text = text,
TextSize = 11, Font = FONT, TextColor3 = THEME.Text, TextTransparency = 0.25,
}, last)
end
T.tagLast(tpPage, "نقل لاعب فقط")
createButton(tpPage, "{cart}التنقل إلى شيخ النفود", function()
if T.sk.busy then
notify("جاري البحث عن شيخ النفود، انتظر", "error")
return
end
T.sk.busy = true
local okRun, errRun = pcall(function()
local function fresh()
T.sheikhScan.t = -100
T.sheikhGet()
local t0 = os.clock()
task.wait(0.15)
while T.sheikhScan.busy and os.clock() - t0 < 10 do task.wait(0.1) end
return T.collectSheikh()
end
local function nearestPos(list)
local hrp = getRootPart()
local best, bd
for _, e in ipairs(list) do
local d = hrp and (e.root.Position - hrp.Position).Magnitude or 0
if not bd or d < bd then best, bd = e.root.Position, d end
end
return best
end
local list = T.collectSheikh()
if #list == 0 then
notify("جاري البحث عن شيخ النفود...")
if T.places.sheikh then loadAround(T.places.sheikh, 5) end
list = fresh()
end
if #list == 0 and not T.places.sheikh then
local found = locate("sheikh", function()
local r = {}
for _, e in ipairs(T.collectSheikh()) do r[#r + 1] = e.inst end
return r
end, T.sheikhScan, nil, "شيخ النفود")
list = T.collectSheikh()
if #list == 0 and found then
T.places.sheikh = found
teleportTo(found)
notify("تم الانتقال: شيخ النفود")
task.spawn(function()
task.wait(0.8)
sitNear(found, 80)
end)
return
end
end
local tgt = nearestPos(list)
if not tgt then
T.sk.waiting = true
notify("شيخ النفود ما رسبن حالياً — بنبلغك أول ما يرسبن", "force", 3)
return
end
T.places.sheikh = tgt
teleportTo(tgt)
notify("تم الانتقال: شيخ النفود")
task.spawn(function()
task.wait(0.8)
sitNear(tgt, 80)
end)
end)
T.sk.busy = false
if not okRun then
warn("[skrob] sheikh: " .. tostring(errRun))
notify("تعذّر التنقل لشيخ النفود", "error")
end
end)
section(tpPage, "الأماكن المحفوظة")
local nameField = createTextField(tpPage, "اسم المكان", "اكتب اسم المكان")
createDynDropdown(tpPage, "الأماكن المحفوظة",
function()
local o = {}
for i, sp in ipairs(teleportSpots) do
o[#o + 1] = { key = i, label = sp.name .. " | " .. i }
end
return o
end,
function() return T.spot end,
function(k) T.spot = k T.navSrc = "saved" end,
function(k)
local sp = teleportSpots[k]
if sp then return sp.name .. " | " .. k end
return "لا أماكن محفوظة"
end,
function(k)
local sp = teleportSpots[k]
if not sp then return end
table.remove(teleportSpots, k)
if T.spot > k then
T.spot -= 1
end
T.spot = math.clamp(T.spot, 1, math.max(#teleportSpots, 1))
notify("تم حذف: " .. sp.name)
end)
createButton(tpPage, "حفظ مكاني", function()
local hrp = getRootPart()
if not hrp then
notify("الشخصية غير متوفرة", "error")
return
end
local name = string.gsub(nameField.Text, "^%s+", "")
name = string.gsub(name, "%s+$", "")
if name == "" then name = "مكان " .. (#teleportSpots + 1) end
local pos = hrp.Position
table.insert(teleportSpots, { name = name, x = pos.X, y = pos.Y, z = pos.Z })
T.spot = #teleportSpots
T.navSrc = "saved"
nameField.Text = ""
notify("تم حفظ: " .. name)
end)
local glideToken = 0
local function glideTo(pos, label)
local seat, root = getCar()
if not seat then return false end
glideToken += 1
local my = glideToken
local model = seat:FindFirstAncestorOfClass("Model")
local obj = model
while obj and obj.Parent and obj.Parent:IsA("Model") do obj = obj.Parent end
obj = obj or root
local pivot = obj:GetPivot()
local start = pivot.Position
local goal = pos + Vector3.new(0, 4, 0)
local dist = (goal - start).Magnitude
if dist < 8 then return teleportTo(pos) end
local dur = math.max(dist / math.max(state.glideSpeed, 50), 0.6)
local arc = math.clamp(dist * 0.04, 6, 50)
local rot = pivot - pivot.Position
local attached = T.attachedFor(obj, pivot)
task.spawn(function()
local t0 = os.clock()
while glideToken == my do
local s2, r2 = getCar()
if not s2 then break end
local a = math.clamp((os.clock() - t0) / dur, 0, 1)
local e = a * a * (3 - 2 * a)
local p = start:Lerp(goal, e) + Vector3.new(0, math.sin(math.pi * a) * arc, 0)
obj:PivotTo(CFrame.new(p) * rot)
T.moveExtras(attached, CFrame.new(p) * rot)
r2.AssemblyLinearVelocity = Vector3.zero
r2.AssemblyAngularVelocity = Vector3.zero
if a >= 1 then
notify("وصلت: " .. label)
break
end
RunService.Heartbeat:Wait()
end
end)
return true
end
-- ===== الانتقال السلس تحت الأرض (للسيارة وللاعب) =====
-- ينزل تحت الأرض، يمشي بسرعة ثابتة تحت التضاريس (بدون اصطدام)، ثم يطلع بهدوء بنفس نقطة المكان المحفوظ بالضبط
local NAV_DEPTH = 90
local navToken = 0
local function groundAt(px, pz, fromY, ignore)
local prm = RaycastParams.new()
prm.FilterType = Enum.RaycastFilterType.Exclude
prm.FilterDescendantsInstances = ignore
pcall(function() prm.RespectCanCollide = true end)
local hit = workspace:Raycast(Vector3.new(px, fromY, pz), Vector3.new(0, -5000, 0), prm)
return hit and hit.Position.Y or nil
end
-- يلقى سطح الأرض الحقيقي: يفضّل التيرين، ويقبل أرضية/طريق قريب منه، ويتجاهل الأسقف والأشجار العالية والأجزاء الشفافة
local function findSurface(px, pz, fromY, ignore)
local prm = RaycastParams.new()
prm.FilterType = Enum.RaycastFilterType.Exclude
prm.FilterDescendantsInstances = ignore
pcall(function() prm.RespectCanCollide = true end)
local hits, terrainY = {}, nil
local y = fromY
for _ = 1, 14 do
local hit = workspace:Raycast(Vector3.new(px, y, pz), Vector3.new(0, -5000, 0), prm)
if not hit then break end
local inst = hit.Instance
if inst:IsA("Terrain") then
terrainY = hit.Position.Y
break
elseif not (inst:IsA("BasePart") and inst.Transparency > 0.9) then
hits[#hits + 1] = hit.Position.Y
end
y = hit.Position.Y - 0.2
end
local base = terrainY or hits[1]
if not base then return nil end
local best = base
for _, hy in ipairs(hits) do
if hy <= base + 6 and hy > best then best = hy end
end
return best
end
local function smoothTravel(dest, label, unknownY, air, fast, lift, hunt)
if T.navBusy then
notify("التنقل السلس شغّال الآن", "error")
return false
end
local seat, root = getCar()
local char = getCharacter()
local hum = getHumanoid()
local hrp = getRootPart()
if not char or not hrp then
notify("الشخصية غير متوفرة", "error")
return false
end
local footMode = (seat == nil)
local obj
if footMode then
obj = char
else
obj = seat:FindFirstAncestorOfClass("Model")
while obj and obj.Parent and obj.Parent:IsA("Model") do obj = obj.Parent end
obj = obj or root
end
T.navBusy = true
navToken += 1
local my = navToken
holdToken += 1
glideToken += 1
local origCollide, origAnch = {}, {}
local oldPS = hum and hum.PlatformStand or false
local arrivedFlag = false
task.spawn(function()
local function cleanup()
-- 1) نرجّع التصادم وهي لسا مثبتة
for p, c in pairs(origCollide) do
if p.Parent then p.CanCollide = c end
end
-- 2) نفك التثبيت ونصفّر السرعات
for p, a in pairs(origAnch) do
if p.Parent then
p.Anchored = a
p.AssemblyLinearVelocity = Vector3.zero
p.AssemblyAngularVelocity = Vector3.zero
end
end
if footMode and hum and hum.Parent then hum.PlatformStand = oldPS end
T.navBusy = false
end
local ok, err = pcall(function()
local ignore = { obj, char }
local pv = obj:GetPivot()
local start = pv.Position
local rot = pv - pv.Position
local attached = {} -- التنقل العادي/الفارم لا يسحب الكرفان (ميزة الكرفان صارت مستقلة)
for _, ex in ipairs(attached) do ignore[#ignore + 1] = ex.inst end
local hiY = math.max(start.Y, dest.Y) + 1500
local floorY = workspace.FallenPartsDestroyHeight + 80
local g0 = groundAt(start.X, start.Z, start.Y + 5, ignore) or (start.Y - 3)
local clearance = math.clamp(start.Y - g0, 1.5, lift and 4 or 12)
-- عمق ثابت: أخفض أرض على المسار - العمق
local lowest = math.min(g0, dest.Y - 3)
local highest = math.max(g0, dest.Y)
do
local dx, dz = dest.X - start.X, dest.Z - start.Z
local len = math.sqrt(dx * dx + dz * dz)
local n = math.clamp(math.ceil(len / 120), 1, 80)
for i = 0, n do
local a = i / n
local g = groundAt(start.X + dx * a, start.Z + dz * a, hiY, ignore)
if g and g < lowest then lowest = g end
if g and g > highest then highest = g end
end
end
local cruiseY = math.max(lowest - NAV_DEPTH, floorY)
if air then cruiseY = (air <= 8) and (g0 + air) or (highest + air) end
local okS, streamVal = pcall(function() return workspace.StreamingEnabled end)
local streaming = okS and streamVal == true
local reqBusy = 0
local function req(p, t)
if not streaming or reqBusy >= 3 then return end
reqBusy += 1
task.spawn(function()
pcall(function() player:RequestStreamAroundAsync(p, t) end)
reqBusy -= 1
end)
end
local function setPivot(p)
pcall(function()
local cf = CFrame.new(p) * rot
obj:PivotTo(cf)
for _, ex in ipairs(attached) do ex.inst:PivotTo(cf * ex.rel) end
end)
end
-- تثبيت كل الأجزاء + إلغاء التصادم: السيارة تتحرك كجسم واحد بدون فيزياء
local function lockParts(inst)
local list = inst:GetDescendants()
list[#list + 1] = inst
for _, d in ipairs(list) do
if d:IsA("BasePart") and origAnch[d] == nil then
origAnch[d] = d.Anchored
origCollide[d] = d.CanCollide
d.CanCollide = false
d.Anchored = true
end
end
end
req(dest, 6)
lockParts(obj)
for _, ex in ipairs(attached) do lockParts(ex.inst) end
if obj ~= char then lockParts(char) end
if footMode and hum then hum.PlatformStand = true end
local pos = start
-- 1) نزول هادي لعمق الرحلة
local t1 = os.clock()
while navToken == my and obj.Parent and pos.Y > cruiseY + 0.4 and os.clock() - t1 < 8 do
local dt = RunService.Heartbeat:Wait()
local rate = math.clamp((pos.Y - cruiseY) * 3, 8, 60)
pos = Vector3.new(pos.X, math.max(pos.Y - rate * dt, cruiseY), pos.Z)
setPivot(pos)
end
if air then
local t1b = os.clock()
while navToken == my and obj.Parent and pos.Y < cruiseY - 0.4 and os.clock() - t1b < 6 do
local dtb = RunService.Heartbeat:Wait()
local rateb = math.clamp((cruiseY - pos.Y) * 3, 8, 120)
pos = Vector3.new(pos.X, math.min(pos.Y + rateb * dtb, cruiseY), pos.Z)
setPivot(pos)
end
end
-- 2) مشي أفقي مستقيم بنفس الارتفاع
local t2, lastReq = os.clock(), 0
while navToken == my and obj.Parent do
local dt = RunService.Heartbeat:Wait()
local h = Vector3.new(dest.X - pos.X, 0, dest.Z - pos.Z)
local rem = h.Magnitude
if rem < 1.5 then break end
local vmax = math.clamp(state.navSpeed, 20, 3000)
local ramp = fast and 0.35 or 1.2
local el = os.clock() - t2
local v = math.min(vmax * math.min(1, 0.08 + el / ramp), math.max(rem / ramp, 6))
local step = math.min(v * dt, rem)
local dirv = h.Unit
local nx, nz = pos.X + dirv.X * step, pos.Z + dirv.Z * step
local g = groundAt(nx, nz, hiY, ignore)
if air then
if g then
if air <= 8 then cruiseY = g + air
elseif g + air > cruiseY then cruiseY = g + air end
end
elseif g and g - NAV_DEPTH < cruiseY then
cruiseY = math.max(g - NAV_DEPTH, floorY)
end
local vr = (air and air <= 8) and 200 or 60
local ny = pos.Y + math.clamp(cruiseY - pos.Y, -vr * dt, vr * dt)
pos = Vector3.new(nx, ny, nz)
setPivot(pos)
if os.clock() - lastReq > 0.4 then
lastReq = os.clock()
req(rem < 2500 and dest or (pos + dirv * math.max(300, vmax * 0.5)), 1)
end
end
if not obj.Parent then return end
-- 3) طلوع عمودي بالضبط عند نقطة الوجهة
local arrived = (navToken == my)
local ax, az, ref, fallbackG = pos.X, pos.Z, hiY, g0
if arrived then
ax, az, ref, fallbackG = dest.X, dest.Z, dest.Y + 8, (unknownY and g0 or dest.Y - 3)
pos = Vector3.new(dest.X, pos.Y, dest.Z)
setPivot(pos)
end
local gy
if unknownY then
-- ارتفاع المكان مجهول: نطلع ببطء ونلقى الأرض الحقيقية، وما نفك التثبيت إلا لما تثبت
local capY = g0 + clearance + 0.3
local lastG, stable = nil, 0
local t3 = os.clock()
while os.clock() - t3 < 20 and navToken == my and obj.Parent do
local dt = RunService.Heartbeat:Wait()
local g = findSurface(ax, az, hiY, ignore)
if g then
if lastG and math.abs(g - lastG) < 0.6 then stable += 1 else stable = 1 end
lastG = g
else
stable = 0
end
if stable >= 4 then gy = g break end
req(Vector3.new(ax, pos.Y, az), 2)
pos = Vector3.new(pos.X, math.min(pos.Y + 45 * dt, math.max(capY, pos.Y)), pos.Z)
setPivot(pos)
end
gy = gy or lastG or (arrived and (dest.Y - 3)) or g0
else
local t3 = os.clock()
while os.clock() - t3 < 3 do
gy = groundAt(ax, az, ref, ignore)
if gy then break end
req(Vector3.new(ax, ref, az), 2)
setPivot(pos)
RunService.Heartbeat:Wait()
end
gy = gy or groundAt(ax, az, hiY, ignore) or fallbackG
end
local topY = gy + clearance + 0.3 + (lift or 0)
local t4 = os.clock()
while pos.Y < topY - 0.05 and os.clock() - t4 < 10 do
local dt = RunService.Heartbeat:Wait()
local rate = math.clamp((topY - pos.Y) * 2.5, 5, 70)
pos = Vector3.new(pos.X, math.min(pos.Y + rate * dt, topY), pos.Z)
setPivot(pos)
end
pos = Vector3.new(pos.X, topY, pos.Z)
setPivot(pos)
-- ما نفك التثبيت إلا لما الأرض تحتنا محمّلة فعلاً (عشان ما نغرز ولا نطيح)
local t5 = os.clock()
while navToken == my and obj.Parent and os.clock() - t5 < 8 do
local gh = groundAt(pos.X, pos.Z, pos.Y + 2, ignore)
if gh then
local want = gh + clearance + 0.3 + (lift or 0)
if math.abs(pos.Y - want) < 0.4 then break end
local dt5 = RunService.Heartbeat:Wait()
pos = Vector3.new(pos.X, pos.Y + math.clamp(want - pos.Y, -60 * dt5, 60 * dt5), pos.Z)
setPivot(pos)
else
req(Vector3.new(pos.X, pos.Y, pos.Z), 2)
RunService.Heartbeat:Wait()
setPivot(pos)
end
end
arrivedFlag = arrived
if arrived then
T.pinObj, T.pinGoal, T.pinRot, T.pinLast = obj, pos, rot, nil
T.pinExtras = attached
if hunt then
T.pinUntil, T.pinSettle, T.pinSnaps = os.clock() + 4, os.clock() + 1, 0
else
T.pinUntil, T.pinSettle, T.pinSnaps = os.clock() + 20, os.clock() + 2.5, 0
end
T.pinMinY, T.pinFalls, T.pinHunt = gy, 0, hunt == true
end
end)
cleanup()
if not ok then
warn("[skrob] smoothTravel: " .. tostring(err))
notify("تعذّر التنقل السلس", "error")
elseif arrivedFlag then
notify("وصلت: " .. tostring(label))
else
notify("تم إيقاف التنقل")
end
end)
return true
end
T.smoothTravel = smoothTravel
function T.stopNav() navToken += 1 end

-- ===== نقل الكرفان (مستقل تماماً عن التنقل العادي، سرعة ثابتة 600 حتى ما يتقلب) =====
local CARAVAN_SPEED = 600
local caravanToken = 0
function T.caravanStop() caravanToken += 1 end
function T.caravanTravel(dest, label)
if T.caravanBusy then
notify("نقل الكرفان شغّال الآن", "error")
return false
end
local seat, root = getCar()
if not seat then
notify("اركب السيارة أولاً عشان تسحب الكرفان", "error")
return false
end
local char = getCharacter()
local hum = getHumanoid()
if not char then
notify("الشخصية غير متوفرة", "error")
return false
end
local obj = seat:FindFirstAncestorOfClass("Model")
while obj and obj.Parent and obj.Parent:IsA("Model") do obj = obj.Parent end
obj = obj or root
local pv0 = obj:GetPivot()
local attached = T.attachedFor(obj, pv0)
if #attached == 0 then
notify("ما فيه كرفان/قلص مربوط بالسيارة", "error")
return false
end
T.caravanBusy = true
caravanToken += 1
local my = caravanToken
local origCollide, origAnch = {}, {}
local arrivedFlag = false
task.spawn(function()
local function cleanup()
for p, c in pairs(origCollide) do
if p.Parent then p.CanCollide = c end
end
for p, a in pairs(origAnch) do
if p.Parent then
p.Anchored = a
p.AssemblyLinearVelocity = Vector3.zero
p.AssemblyAngularVelocity = Vector3.zero
end
end
T.caravanBusy = false
end
local ok, err = pcall(function()
local ignore = { obj, char }
for _, ex in ipairs(attached) do ignore[#ignore + 1] = ex.inst end
local pv = obj:GetPivot()
local start = pv.Position
local rot = pv - pv.Position
local hiY = math.max(start.Y, dest.Y) + 1500
local floorY = workspace.FallenPartsDestroyHeight + 80
local g0 = groundAt(start.X, start.Z, start.Y + 5, ignore) or (start.Y - 3)
local clearance = math.clamp(start.Y - g0, 1.5, 12)
local lowest = math.min(g0, dest.Y - 3)
do
local dx, dz = dest.X - start.X, dest.Z - start.Z
local len = math.sqrt(dx * dx + dz * dz)
local n = math.clamp(math.ceil(len / 120), 1, 80)
for i = 0, n do
local a = i / n
local g = groundAt(start.X + dx * a, start.Z + dz * a, hiY, ignore)
if g and g < lowest then lowest = g end
end
end
local cruiseY = math.max(lowest - NAV_DEPTH, floorY)
local okS, streamVal = pcall(function() return workspace.StreamingEnabled end)
local streaming = okS and streamVal == true
local reqBusy = 0
local function req(p, t)
if not streaming or reqBusy >= 3 then return end
reqBusy += 1
task.spawn(function()
pcall(function() player:RequestStreamAroundAsync(p, t) end)
reqBusy -= 1
end)
end
local function setPivot(p)
pcall(function()
local cf = CFrame.new(p) * rot
obj:PivotTo(cf)
for _, ex in ipairs(attached) do ex.inst:PivotTo(cf * ex.rel) end
end)
end
local function lockParts(inst)
local list = inst:GetDescendants()
list[#list + 1] = inst
for _, d in ipairs(list) do
if d:IsA("BasePart") and origAnch[d] == nil then
origAnch[d] = d.Anchored
origCollide[d] = d.CanCollide
d.CanCollide = false
d.Anchored = true
end
end
end
req(dest, 6)
lockParts(obj)
for _, ex in ipairs(attached) do lockParts(ex.inst) end
local pos = start
-- نزول هادي لعمق ثابت تحت الأرض
local t1 = os.clock()
while caravanToken == my and obj.Parent and pos.Y > cruiseY + 0.4 and os.clock() - t1 < 8 do
local dt = RunService.Heartbeat:Wait()
local rate = math.clamp((pos.Y - cruiseY) * 3, 8, 60)
pos = Vector3.new(pos.X, math.max(pos.Y - rate * dt, cruiseY), pos.Z)
setPivot(pos)
end
-- مشي أفقي بسرعة ثابتة 600 (ما تتسارع ولا تتباطأ حتى ما ينقلب الكرفان)
local lastReq = os.clock()
while caravanToken == my and obj.Parent do
local dt = RunService.Heartbeat:Wait()
local h = Vector3.new(dest.X - pos.X, 0, dest.Z - pos.Z)
local rem = h.Magnitude
if rem < 1.5 then break end
local step = math.min(CARAVAN_SPEED * dt, rem)
local dirv = h.Unit
local nx, nz = pos.X + dirv.X * step, pos.Z + dirv.Z * step
local g = groundAt(nx, nz, hiY, ignore)
if g and g - NAV_DEPTH < cruiseY then
cruiseY = math.max(g - NAV_DEPTH, floorY)
end
local ny = pos.Y + math.clamp(cruiseY - pos.Y, -60 * dt, 60 * dt)
pos = Vector3.new(nx, ny, nz)
setPivot(pos)
if os.clock() - lastReq > 0.4 then
lastReq = os.clock()
req(rem < 2500 and dest or (pos + dirv * 300), 1)
end
end
if not obj.Parent then return end
local arrived = (caravanToken == my)
local ax, az, ref, fallbackG = pos.X, pos.Z, hiY, g0
if arrived then
ax, az, ref, fallbackG = dest.X, dest.Z, dest.Y + 8, dest.Y - 3
pos = Vector3.new(dest.X, pos.Y, dest.Z)
setPivot(pos)
end
local gy
local t3 = os.clock()
while os.clock() - t3 < 3 do
gy = groundAt(ax, az, ref, ignore)
if gy then break end
req(Vector3.new(ax, ref, az), 2)
setPivot(pos)
RunService.Heartbeat:Wait()
end
gy = gy or groundAt(ax, az, hiY, ignore) or fallbackG
local topY = gy + clearance + 0.3
local t4 = os.clock()
while pos.Y < topY - 0.05 and os.clock() - t4 < 10 do
local dt = RunService.Heartbeat:Wait()
local rate = math.clamp((topY - pos.Y) * 2.5, 5, 70)
pos = Vector3.new(pos.X, math.min(pos.Y + rate * dt, topY), pos.Z)
setPivot(pos)
end
pos = Vector3.new(pos.X, topY, pos.Z)
setPivot(pos)
local t5 = os.clock()
while caravanToken == my and obj.Parent and os.clock() - t5 < 8 do
local gh = groundAt(pos.X, pos.Z, pos.Y + 2, ignore)
if gh then
local want = gh + clearance + 0.3
if math.abs(pos.Y - want) < 0.4 then break end
local dt5 = RunService.Heartbeat:Wait()
pos = Vector3.new(pos.X, pos.Y + math.clamp(want - pos.Y, -60 * dt5, 60 * dt5), pos.Z)
setPivot(pos)
else
req(Vector3.new(pos.X, pos.Y, pos.Z), 2)
RunService.Heartbeat:Wait()
setPivot(pos)
end
end
arrivedFlag = arrived
if arrived then
T.pinObj, T.pinGoal, T.pinRot, T.pinLast = obj, pos, rot, nil
T.pinExtras = attached
T.pinUntil, T.pinSettle, T.pinSnaps = os.clock() + 20, os.clock() + 6, 0
T.pinMinY, T.pinFalls, T.pinHunt = gy, 0, false
end
end)
cleanup()
if not ok then
warn("[skrob] caravanTravel: " .. tostring(err))
notify("تعذّر نقل الكرفان", "error")
elseif arrivedFlag then
notify("وصل الكرفان: " .. tostring(label))
else
notify("تم إيقاف نقل الكرفان")
end
end)
return true
end
T.HUNT_SKIP = { "water", "food", "bread", "drink", "ماء", "مياه", "خبز", "طعام", "تمر", "قربة", "عصير", "حليب" }
-- ندرات الضب المستهدف للانتقال بالسيارة (فاضية = كل الندرات)، تنحفظ مع الإعدادات
T.goRarities = {}
if typeof(savedData.goRar) == "table" then
for _, k in ipairs(savedData.goRar) do
if typeof(k) == "string" and RARITIES[k] then T.goRarities[k] = true end
end
end
function T.huntPick(rarSet)
local myRoot = getRootPart()
if not myRoot then return nil end
local best, bd
local useSet = rarSet and next(rarSet) ~= nil
for _, e in ipairs(dhabRadar.collect()) do
applyDhabInfo(e)
if not e.skip and e.root.Parent and not T.isDead(e.inst) and e.evidence and passFilters(dhabRadar, e) and (not useSet or rarSet[e.rarity]) then
local d = (e.root.Position - myRoot.Position).Magnitude
if not bd or d < bd then best, bd = e, d end
end
end
return best, bd
end
function T.huntFinish()
T.huntRun = false
pcall(function() RunService:UnbindFromRenderStep("skrob_Hunt") end)
end
function T.huntKill()
T.huntToken = (T.huntToken or 0) + 1
if T.huntRun and T.navBusy then T.stopNav() end
T.huntFinish()
end
function T.huntCancel()
if not T.huntRun then
notify("ما فيه صيد شغّال", "error")
return
end
T.huntKill()
notify("تم إيقاف الصيد")
end
-- يوصل للضب: ينزل من السيارة، يمسك سلاح، ويطلق عليه لين يموت (أو يبعد فنقرّب منه)
function T.huntEngage(e, my)
local hum = getHumanoid()
if not hum then return true end
if hum.SeatPart then
hum.Sit = false
pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
local t0 = os.clock()
while hum.SeatPart and os.clock() - t0 < 2 and T.huntToken == my do
hum.Sit = false
task.wait(0.1)
end
end
if not state.huntShoot then return true end
local ch = getCharacter()
local tool = ch and ch:FindFirstChildOfClass("Tool")
if not tool then
local bp = player:FindFirstChildOfClass("Backpack")
if bp then
for _, c in ipairs(bp:GetChildren()) do
if c:IsA("Tool") and not matches(c.Name, T.HUNT_SKIP) then
tool = c
break
end
end
end
if tool then
hum:EquipTool(tool)
task.wait(0.3)
end
end
if not tool then
notify("ما لقيت سلاح بحقيبتك", "error")
return true
end
pcall(function() RunService:UnbindFromRenderStep("skrob_Hunt") end)
RunService:BindToRenderStep("skrob_Hunt", Enum.RenderPriority.Camera.Value + 2, function()
if T.huntToken ~= my or not e.root.Parent then return end
local cam = workspace.CurrentCamera
if not cam then return end
local okp, pts = pcall(aimPoints, e)
if okp and pts and pts[1] then cam.CFrame = CFrame.lookAt(cam.CFrame.Position, pts[1]) end
end)
while T.huntToken == my and e.root.Parent and not T.isDead(e.inst) do
local myRoot = getRootPart()
if not myRoot then break end
if (e.root.Position - myRoot.Position).Magnitude > 220 then break end
local ch2 = getCharacter()
local cur = ch2 and ch2:FindFirstChildOfClass("Tool")
if cur then
T.mgFire = os.clock()
pcall(function() cur:Activate() end)
end
task.wait(0.12)
end
pcall(function() RunService:UnbindFromRenderStep("skrob_Hunt") end)
return false
end
function T.huntRoutine(e, my)
local t0 = os.clock()
local trips = 0
notify("بدأ الصيد: انتقال للضب...")
while T.huntToken == my and e.root.Parent and e.inst.Parent and not T.isDead(e.inst) and os.clock() - t0 < 180 do
local myRoot = getRootPart()
if not myRoot then return end
local tp = e.root.Position
if (tp - myRoot.Position).Magnitude > 90 then
trips += 1
if trips > 6 then
notify("الضب يهرب منك، أعد المحاولة", "error")
return
end
local away = Vector3.new(myRoot.Position.X - tp.X, 0, myRoot.Position.Z - tp.Z)
away = away.Magnitude > 1 and away.Unit or Vector3.new(1, 0, 0)
if not T.smoothTravel(tp + away * 8, "الضب", true, nil, nil, nil, true) then return end
repeat task.wait(0.1) until not T.navBusy or T.huntToken ~= my
else
if T.huntEngage(e, my) then return end
end
end
if T.huntToken == my and T.isDead(e.inst) then notify("مات الضب") end
end
function T.huntStart()
if T.huntRun then
T.huntCancel()
return
end
if T.navBusy then
notify("التنقل السلس شغّال الآن", "error")
return
end
local e = T.huntPick()
if not e then
notify("ما فيه ضب محمّل قريب منك", "error")
return
end
T.huntRun = true
T.huntToken = (T.huntToken or 0) + 1
local my = T.huntToken
task.spawn(function()
local ok, err = pcall(T.huntRoutine, e, my)
if not ok then
warn("[skrob] hunt: " .. tostring(err))
notify("تعذّر الصيد", "error")
end
if T.huntToken == my then T.huntFinish() end
end)
end
-- ===== الفارم: انتقال لأقرب ضب =====
T.farmGoToken = 0
function T.farmGoStop()
T.farmGoToken = (T.farmGoToken or 0) + 1
if T.navBusy then T.stopNav() end
T.farmGoBusy = false
end
function T.farmGo()
if T.farmGoBusy then
T.farmGoStop()
notify("تم إيقاف الانتقال")
return
end
if state.farmOn then
notify("أوقف الفارم التلقائي أولاً", "error")
return
end
if T.navBusy then
notify("التنقل السلس شغّال الآن", "error")
return
end
if not getCar() then
notify("لازم تركب السيارة أولاً", "error")
return
end
local e = T.huntPick(T.goRarities)
if not e then
notify(next(T.goRarities) and "ما فيه ضب محمّل بالندرات المحددة" or "ما فيه ضب محمّل قريب منك", "error")
return
end
local hum0, hrp0 = getHumanoid(), getRootPart()
if not hum0 or not hrp0 then
notify("الشخصية غير متوفرة", "error")
return
end
T.farmGoBusy = true
T.farmGoToken = (T.farmGoToken or 0) + 1
local my = T.farmGoToken
task.spawn(function()
local ok, err = pcall(function()
local tp = e.root.Position
local mp = hrp0.Position
local away = Vector3.new(mp.X - tp.X, 0, mp.Z - tp.Z)
away = away.Magnitude > 1 and away.Unit or Vector3.new(1, 0, 0)
local seat = getCar()
notify(seat and "انتقال بالسيارة لأقرب ضب..." or "انتقال لأقرب ضب...")
-- نفس التنقل السلس المثبّت (السيارة تنزل على الأرض عند الوصول)، وارتفاع الوجهة معروف من الضب نفسه
if not T.hopTravel(Vector3.new(tp.X + away.X * 7, tp.Y, tp.Z + away.Z * 7), "الضب", 2, true, function() return T.farmGoToken == my end) then return end
if T.farmGoToken ~= my then return end
if not seat then return end
-- ينزلك من السيارة ويجري وراه فقط
local h = getHumanoid()
if h and h.SeatPart then
task.wait(0.05)
h.Sit = false
pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
local t0 = os.clock()
while h.SeatPart and os.clock() - t0 < 2 and T.farmGoToken == my do
h.Sit = false
task.wait(0.1)
end
end
notify("الركض خلف الضب — أطلق بنفسك وبيوقف عن الملاحقة")
local userFired = false
local conn = game:GetService("UserInputService").InputBegan:Connect(function(inp, processed)
local t = inp.UserInputType
if t == Enum.UserInputType.MouseButton1 or (t == Enum.UserInputType.Touch and processed) then
userFired = true
end
end)
local t1 = os.clock()
while T.farmGoToken == my and os.clock() - t1 < 60 and not userFired do
local h2, r2 = getHumanoid(), getRootPart()
if not h2 or not r2 or not e.root.Parent or T.isDead(e.inst) then break end
if (e.root.Position - r2.Position).Magnitude < 6 then break end
h2:MoveTo(e.root.Position)
task.wait(0.15)
end
pcall(function() conn:Disconnect() end)
if userFired then
local h3, r3 = getHumanoid(), getRootPart()
if h3 and r3 then h3:MoveTo(r3.Position) end
end
end)
if not ok then
warn("[skrob] farmGo: " .. tostring(err))
notify("تعذّر الانتقال للضب", "error")
end
if T.farmGoToken == my then T.farmGoBusy = false end
end)
end
createButton(tpPage, "{navigate}انتقال", function()
local sp = teleportSpots[T.spot]
if not sp then
notify("اختر مكان محفوظ أولاً", "error")
return
end
if smoothTravel(Vector3.new(sp.x, sp.y, sp.z), sp.name) then
notify("بدأ التنقل السلس إلى: " .. sp.name)
end
end)
createButton(tpPage, "{stop}إيقاف الانتقال", function()
if not T.navBusy then
notify("ما فيه تنقل شغّال", "error")
return
end
navToken += 1
end, true)
section(tpPage, "التنقل بالكرفان أو القلص")
createButton(tpPage, "{cart}التنقل بالكرفان أو القلص", function()
local sp = teleportSpots[T.spot]
if not sp then
notify("اختر مكان محفوظ أولاً", "error")
return
end
if T.caravanTravel(Vector3.new(sp.x, sp.y, sp.z), sp.name) then
notify("بدأ التنقل بالكرفان/القلص إلى: " .. sp.name)
end
end)
createButton(tpPage, "{stop}إيقاف التنقل بالكرفان أو القلص", function()
if not T.caravanBusy then
notify("ما فيه نقل كرفان شغّال", "error")
return
end
T.caravanStop()
end, true)
do
local note = createInfo(tpPage, "( اقصى سرعه 600 لـ تجنب المشاكل )", false)
note.Name = "KeepColor"
note.TextColor3 = Color3.fromRGB(255, 70, 70)
note.TextSize = 13
end
section(tpPage, "مواقع مختارة")
T.presetSpots = {
{ name = "القرية", x = -864, y = 19, z = 478 },
{ name = "نقرة الفيروز", x = -28438, y = 300, z = -5014 },
{ name = "حزم الياقوت", x = 9807, y = 300, z = -27007 },
{ name = "قارة التبر", x = 9996, y = 58, z = 27249 },
{ name = "ديار العماليق", x = -23601, y = 54, z = -11433 },
{ name = "وادي النقوش", x = 19835, y = 51, z = 11448 },
{ name = "بوابة ابو النفود", x = 30154, y = 300, z = -20304 },
{ name = "خان العقيلات", x = -2059, y = 300, z = -6105 },
{ name = "اختراق بوابة ابو النفود", x = 30130, y = -10, z = -37773 },
}
T.presetSel = 1
createDynDropdown(tpPage, "مواقع مختارة",
function()
local o = {}
for i, sp in ipairs(T.presetSpots) do
o[#o + 1] = { key = i, label = sp.name }
end
return o
end,
function() return T.presetSel end,
function(k) T.presetSel = k T.navSrc = "preset" end,
function(k)
local sp = T.presetSpots[k]
return sp and sp.name or "اختر موقع"
end)
createButton(tpPage, "{navigate}انتقال للموقع المختار", function()
local sp = T.presetSpots[T.presetSel]
if not sp then
notify("اختر موقع أولاً", "error")
return
end
T.navSrc = "preset"
if smoothTravel(Vector3.new(sp.x, sp.y, sp.z), sp.name, true) then
notify("بدأ التنقل السلس إلى: " .. sp.name)
end
end)
createSlider(tpPage, "سرعة الوصول", function() return state.navSpeed end,
function(v) state.navSpeed = v end, 20, 3000, 10, function(v) return v .. " م/ث" end)
do
local lbl = createInfo(tpPage, "", false)
table.insert(refreshers, function()
local sp = (T.navSrc == "preset") and T.presetSpots[T.presetSel] or teleportSpots[T.spot]
local hr = getRootPart()
if sp and hr then
local d = Vector3.new(sp.x - hr.Position.X, 0, sp.z - hr.Position.Z).Magnitude
local sec = d / math.max(state.navSpeed, 20) + 4
lbl.Text = string.format("المسافة للمكان المحدد: %d م  •  الوقت التقريبي: %d ثانية", math.floor(d + 0.5), math.floor(sec + 0.5))
else
lbl.Text = "اختر مكان محفوظ لعرض المسافة والوقت التقريبي"
end
end)
end
section(tpPage, "احداثيات العالم")
do
local coordLbl = createInfo(tpPage, "", false)
table.insert(refreshers, function()
local hr = getRootPart()
if hr then
local p = hr.Position
coordLbl.Text = string.format("X = %d  ·  Y = %d  ·  Z = %d", math.floor(p.X + 0.5), math.floor(p.Y + 0.5), math.floor(p.Z + 0.5))
else
coordLbl.Text = "الشخصية غير متوفرة"
end
end)
end
track(RunService.Heartbeat:Connect(function()
local obj = T.pinObj
if not obj or T.navBusy then return end
local now = os.clock()
if now > (T.pinUntil or 0) or not obj.Parent then
T.pinObj, T.pinLast, T.pinExtras = nil, nil, nil
return
end
local okp, pv = pcall(function() return obj:GetPivot() end)
if not okp then return end
local cur = pv.Position
local last = T.pinLast
T.pinLast = cur
local _, carRoot = getCar()
local rt = carRoot or getRootPart()
if T.pinMinY and cur.Y < T.pinMinY - 12 and (T.pinFalls or 0) < 6 then
-- وقعت من الأرض: نرجّعك فوقها ونثبّتك
T.pinFalls = (T.pinFalls or 0) + 1
pcall(function() obj:PivotTo(CFrame.new(T.pinGoal) * T.pinRot) end)
T.moveExtras(T.pinExtras, CFrame.new(T.pinGoal) * T.pinRot)
if rt then
rt.AssemblyLinearVelocity = Vector3.zero
rt.AssemblyAngularVelocity = Vector3.zero
end
T.pinLast = T.pinGoal
T.pinUntil = now + 4
T.pinSettle = now + 2.5
return
end
if (not T.pinHunt) and last and (cur - last).Magnitude > 40 and (T.pinSnaps or 0) < 12 then
-- الخادم رجّعك لمكانك القديم: نعيدك لمكان الوصول ونثبّته (نتجاهل هذا أثناء الصيد/الفارم عشان ما يعلّق عليك وأنت تتحرك على الضب)
T.pinSnaps = (T.pinSnaps or 0) + 1
pcall(function() obj:PivotTo(CFrame.new(T.pinGoal) * T.pinRot) end)
T.moveExtras(T.pinExtras, CFrame.new(T.pinGoal) * T.pinRot)
if rt then
rt.AssemblyLinearVelocity = Vector3.zero
rt.AssemblyAngularVelocity = Vector3.zero
end
T.pinLast = T.pinGoal
T.pinUntil = now + 10
T.pinSettle = now + 2.5
return
end
-- أول ثواني بعد الوصول: نهدّي السيارة وهي تنزل حتى ما ترتج وتنفك
if rt and now < (T.pinSettle or 0) then
local v = rt.AssemblyLinearVelocity
rt.AssemblyAngularVelocity = Vector3.zero
if v.Y < -12 then rt.AssemblyLinearVelocity = Vector3.new(v.X * 0.5, -12, v.Z * 0.5) end
end
-- القلص: لو انفصل عن السيارة (بعد حدّ معيّن) نرجّعه مكانه المربوط
if T.pinExtras and #T.pinExtras > 0 then
for _, ex in ipairs(T.pinExtras) do
if ex.inst.Parent then
local okp, ipv = pcall(function() return ex.inst:GetPivot() end)
local want = pv * ex.rel
-- القلص/الكرفان: لو ابتعد أو انقلب نرجّعه مكانه المربوط ونثبّته
local settling = now < (T.pinSettle or 0)
local posTol = settling and 0.6 or 3
local upTol = settling and 0.97 or 0.85
if okp and ((ipv.Position - want.Position).Magnitude > posTol or ipv.UpVector:Dot(want.UpVector) < upTol) then
T.moveExtras({ ex }, pv)
elseif settling then
local ep = ex.inst:IsA("BasePart") and ex.inst or (ex.inst.PrimaryPart or ex.inst:FindFirstChildWhichIsA("BasePart", true))
if ep then
ep.AssemblyAngularVelocity = Vector3.zero
local ev = ep.AssemblyLinearVelocity
if ev.Y < -12 then ep.AssemblyLinearVelocity = Vector3.new(ev.X * 0.5, -12, ev.Z * 0.5) end
end
end
end
end
end
end))
end
do
local farmPage = newPage("الفارم", "clef")
-- ===== الفارم الجوي المتواصل (متحكم طيران واحد + حلقة استهداف واحدة) =====
T.AIR = {
MIN_CLEAR = 3,        -- أقل ارتفاع عن الأرض أثناء الطيران
CRUISE = 26,          -- ارتفاع الرحلة بين الضبان
FAR = 120,            -- أبعد من هذه المسافة الأفقية = رحلة (نرتفع لارتفاع الرحلة)
NEAR = 60, ORBIT_R = 22, ORBIT_SPEED = 45, TRAVEL = 1e9,            -- أبعد من هذا = نظام الرحلة (تثبيت + نقل مثل التنقل السلس المقبول من السيرفر)
HOVER_SPEED = 40,     -- سرعة التحوم قرب الضب (قريبة من سرعة المشي عشان السيرفر ما يرجّعك)
HOVER_DIST = 30, HOVER_UP = 10,      -- المسافة الأفقية عن الضب وقت الإطلاق
ENGAGE_DIST = 3000,     -- أقصى مسافة للإطلاق
TARGET_TIMEOUT = 45,  -- مهلة كل محاولة على ضب
MAX_RETRY = 2,        -- عدد إعادات المحاولة قبل تخطي الضب
}
T.farmBlock = setmetatable({}, { __mode = "k" })
T.FARM_AUTOFIRE = false -- الإطلاق التلقائي موقوف مؤقتاً (للمعايرة اليدوية)
T.landToken = 0
-- وضع الصنم (تلقائي): الشخصية تتثبّت بلا فيزياء وتتحرك للضب بدون ارتجاج ولا رجوع
function T.statueLock(root)
if T.statueOn then return end
T.statueOn = true
local ch = getCharacter()
if ch then
for _, d in ipairs(ch:GetDescendants()) do
if d:IsA("BasePart") then
d.AssemblyLinearVelocity = Vector3.zero
d.AssemblyAngularVelocity = Vector3.zero
end
end
end
if T.airBV then T.airBV.Velocity = Vector3.zero end
T.airLock(root)
end
function T.airLock(root)
local ch = getCharacter()
T.airAnch = T.airAnch or {}
if not ch then return end
for _, d in ipairs(ch:GetDescendants()) do
if d:IsA("BasePart") and T.airAnch[d] == nil then
T.airAnch[d] = d.Anchored
d.Anchored = true
end
end
end
function T.airUnlock()
T.statueOn = false
T.hoverOn = false
do
local ch0 = getCharacter()
if ch0 then
for _, d in ipairs(ch0:GetDescendants()) do
if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 end
end
end
end
local an = T.airAnch
T.airAnch = nil
if not an then return end
for p, a in pairs(an) do
if p.Parent then
p.Anchored = a
p.AssemblyLinearVelocity = Vector3.zero
p.AssemblyAngularVelocity = Vector3.zero
end
end
end
function T.airRequestStream(p)
if T.airStreamBusy or os.clock() - (T.airStreamT or 0) < 1 then return end
T.airStreamT, T.airStreamBusy = os.clock(), true
task.spawn(function()
pcall(function() player:RequestStreamAroundAsync(p, 1) end)
T.airStreamBusy = false
end)
end
function T.airDestroyMovers()
if T.airBV then pcall(function() T.airBV:Destroy() end) end
if T.airBG then pcall(function() T.airBG:Destroy() end) end
T.airBV, T.airBG, T.airRoot = nil, nil, nil
end
-- يقطع كل اتصالات الفارم: متحكم الطيران + التصادم + الكاميرا
function T.airKill()
if T.farmHB then pcall(function() T.farmHB:Disconnect() end) T.farmHB = nil end
if T.farmStepConn then pcall(function() T.farmStepConn:Disconnect() end) T.farmStepConn = nil end
pcall(function() RunService:UnbindFromRenderStep("skrob_Farm") end)
pcall(T.airUnlock)
T.airMode = nil
T.airDestroyMovers()
end
-- نزول هادي عند الإيقاف (بحد أقصى 8 ثواني) عشان ما يطيح بقوة
function T.airLand(r)
T.landToken = (T.landToken or 0) + 1
local lt = T.landToken
if T.landBV then pcall(function() T.landBV:Destroy() end) T.landBV = nil end
local bv = Instance.new("BodyVelocity")
bv.MaxForce = Vector3.new(0, 1e8, 0)
bv.Velocity = Vector3.new(0, -30, 0)
bv.Parent = r
T.landBV = bv
task.spawn(function()
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { r.Parent }
rp.IgnoreWater = true
local t0 = os.clock()
while T.landToken == lt and r.Parent and bv.Parent and os.clock() - t0 < 8 do
if workspace:Raycast(r.Position, Vector3.new(0, -6, 0), rp) then break end
task.wait(0.05)
end
pcall(function() bv:Destroy() end)
if T.landBV == bv then T.landBV = nil end
end)
end
function T.farmRestore()
local cl = T.farmCollide
if cl then
for part, c in pairs(cl) do
if part.Parent then part.CanCollide = c end
end
end
T.farmCollide = nil
T.farmLastPos = nil
local hum = getHumanoid()
if hum then
if T.farmAR ~= nil then hum.AutoRotate = T.farmAR end
hum.PlatformStand = false
pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end)
end
T.farmAR = nil
local r = getRootPart()
if r and r.Parent then
r.AssemblyLinearVelocity = Vector3.new(0, -20, 0)
r.AssemblyAngularVelocity = Vector3.zero
T.airLand(r)
end
end
function T.farmCleanup()
T.farmTarget = nil
T.airKill()
if T.farmSavedMagic ~= nil then
state.magicOn = T.farmSavedMagic
state.magicRange = T.farmSavedRange or state.magicRange
T.farmSavedMagic, T.farmSavedRange = nil, nil
end
if T.farmWalkMode then
-- التلفيل الطائر: نفك الطيران وننزل طبيعي
pcall(function()
local h, r = getHumanoid(), getRootPart()
if h then
h.PlatformStand = false
pcall(function() h:ChangeState(Enum.HumanoidStateType.Freefall) end)
end
if r then r.AssemblyLinearVelocity = Vector3.zero end
end)
else
pcall(function() if T.farmRestore then T.farmRestore() end end)
end
-- الكلك الوهمي يحوّل اللعبة لنمط الكمبيوتر: نرجّعها لنمط الجوال بلمسة وهمية
pcall(function()
local uis = game:GetService("UserInputService")
if not uis.TouchEnabled then return end
local vim = game:GetService("VirtualInputManager")
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
local x, y = vp.X * 0.5, vp.Y * 0.1
task.spawn(function()
pcall(function() vim:SendTouchEvent(9, 0, x, y) end)
task.wait(0.05)
pcall(function() vim:SendTouchEvent(9, 2, x, y) end)
end)
end)
end
function T.farmStop()
T.farmToken = (T.farmToken or 0) + 1
local was = state.farmOn
state.farmOn = false
if was and T.navBusy then T.stopNav() end
T.farmCleanup()
if was then notify("تم إيقاف الفارم") end
end

-- ===== الإطلاق التلقائي (يقلّد ضغطة زر الإطلاق عندك) =====
function T.shootShown(o)
if not o or not o.Parent or not o:IsDescendantOf(playerGui) then return false end
if o.AbsoluteSize.X < 4 or o.AbsoluteSize.Y < 4 then return false end
local cur = o
while cur and cur ~= playerGui do
if cur:IsA("GuiObject") and not cur.Visible then return false end
if cur:IsA("ScreenGui") and not cur.Enabled then return false end
cur = cur.Parent
end
return true
end
function T.findFireBtn()
local c = T.shootObj
if c and T.shootShown(c) then return c end
if os.clock() - (T.shootSearchT or 0) < 0.5 then return nil end
T.shootSearchT = os.clock()
local best, bestScore
for _, d in ipairs(playerGui:GetDescendants()) do
if d:IsA("GuiObject") and string.lower(d.Name) == "shoot" and not d:IsDescendantOf(gui) then
local o = d
if not d:IsA("GuiButton") then
o = d:FindFirstChildWhichIsA("GuiButton", true) or d
end
if T.shootShown(o) then
local score = (o:IsA("GuiButton") and 2 or 0) + (d:IsA("GuiButton") and 1 or 0)
if not best or score > bestScore then best, bestScore = o, score end
end
end
end
T.shootObj = best
return best
end
-- مكان لمسة الإطلاق على الجوال: زر Shoot الحقيقي أو الزر اللي تعلّمته (بإحداثيات الشاشة)
function T.fireTouchPos()
if not UserInputService.TouchEnabled then return nil end
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
local btn = T.findFireBtn()
if btn then
local c = btn.AbsolutePosition + btn.AbsoluteSize / 2
local sg = btn:FindFirstAncestorOfClass("ScreenGui")
if sg and not sg.IgnoreGuiInset then
local okI, ins = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
if okI then c = c + Vector2.new(0, ins.Y) end
end
return c
end
if (state.fireX or 0) > 0 and (state.fireY or 0) > 0 then
return Vector2.new(state.fireX * vp.X, state.fireY * vp.Y)
end
return nil
end
function T.fireOnce()
local ch = getCharacter()
local tool = ch and ch:FindFirstChildOfClass("Tool")
if tool then pcall(function() tool:Activate() end) end
local okv, vim = pcall(function() return game:GetService("VirtualInputManager") end)
-- جوال: لمسة وهمية على زر الإطلاق، عشان اللعبة تبقى بنمط الجوال (الكلك الوهمي يحوّلها لنمط الكمبيوتر ويعطّل الرصاص السحري)
if okv and vim then
local okt, tp = pcall(T.fireTouchPos)
if okt and tp then
pcall(function() vim:SendTouchEvent(9, 0, tp.X, tp.Y) end)
task.wait(0.05)
pcall(function() vim:SendTouchEvent(9, 2, tp.X, tp.Y) end)
return
end
end
-- بدون جوال/زر إطلاق: الإطلاق = كلك ماوس يسار، والماوس الوهمي يتحرك لمنتصف الشاشة (وين تصوّب الكاميرا على الضب)
if okv and vim then
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
local x, y = vp.X / 2, vp.Y / 2
pcall(function() vim:SendMouseMoveEvent(x, y, game) end)
pcall(function() vim:SendMouseButtonEvent(x, y, 0, true, game, 1) end)
task.wait(0.03)
pcall(function() vim:SendMouseButtonEvent(x, y, 0, false, game, 1) end)
end
if typeof(mouse1press) == "function" and typeof(mouse1release) == "function" then
pcall(mouse1press)
task.wait(0.02)
pcall(mouse1release)
elseif not okv and typeof(mouse1click) == "function" then
pcall(mouse1click)
end
end
function T.fireShot()
if T.fireBusy then return end
T.fireBusy = true
task.spawn(function()
pcall(T.fireOnce)
T.fireBusy = false
end)
end
-- تعلّم زر الإطلاق: تضغط زر الإطلاق في لعبتك مرة وحدة وهو يحفظ مكانه
function T.learnFire()
if T.learning then return end
T.learning = true
notify("اضغط زر الإطلاق في لعبتك الحين (أغلق القائمة)", "force", 5)
local conn
local function finish()
T.learning = false
if conn then conn:Disconnect() conn = nil end
end
conn = UserInputService.InputBegan:Connect(function(input)
if not T.learning then return end
local t = input.UserInputType
if t ~= Enum.UserInputType.Touch and t ~= Enum.UserInputType.MouseButton1 then return end
local pos = input.Position
local insY = game:GetService("GuiService"):GetGuiInset().Y
local found
for _, off in ipairs({ 0, insY }) do
local okq, objs = pcall(function() return playerGui:GetGuiObjectsAtPosition(pos.X, pos.Y - off) end)
if okq then
for _, o in ipairs(objs) do
if o:IsDescendantOf(gui) then return end
if not found and o:IsA("GuiButton") then found = o end
end
end
end
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
state.fireX = math.clamp(pos.X / vp.X, 0.001, 1)
state.fireY = math.clamp(pos.Y / vp.Y, 0.001, 1)
if found then
local names, o = {}, found
while o and o ~= playerGui do
table.insert(names, 1, o.Name)
o = o.Parent
end
state.fireBtnPath = table.concat(names, "/")
notify("تم حفظ زر الإطلاق: " .. found.Name, "force", 3)
else
state.fireBtnPath = ""
notify("تم حفظ مكان الضغط كزر إطلاق", "force", 3)
end
finish()
end)
task.delay(20, function()
if T.learning then
finish()
notify("انتهى وقت تحديد زر الإطلاق", "error")
end
end)
end

-- حلقة الفارم: ينتقل لأقرب ضب (التنقل السلس المثبّت)، يطلق عليه لين يموت، ثم ينتقل للي بعده
T.FARM_LIFT = 8
function T.hopTravel(dest, label, air, fast, alive, lift)
local HOP = 1500
for _ = 1, 30 do
if not alive() then return false end
local r = getRootPart()
if not r then return false end
local cur = r.Position
local flat = Vector3.new(dest.X - cur.X, 0, dest.Z - cur.Z)
local target, last = dest, true
if flat.Magnitude > HOP * 1.3 then
local p = cur + flat.Unit * HOP
target, last = Vector3.new(p.X, dest.Y, p.Z), false
end
if not T.smoothTravel(target, last and label or "مرحلة", not last, air, fast, lift, true) then return false end
repeat task.wait(0.1) until not T.navBusy or not alive()
if not alive() then return false end
task.wait(last and 0.6 or 0.4)
local r2 = getRootPart()
if not r2 then return false end
local dd = Vector3.new(target.X - r2.Position.X, 0, target.Z - r2.Position.Z).Magnitude
if dd <= 80 and last then return true end
-- لو الخادم سحبك للخلف نعيد نفس المرحلة من مكانك الحالي
end
return false
end
-- نقطة التصويب = نفس نقطة الرصاص السحري بالضبط (الكاميرا والطلقة على نفس النقطة)
function T.farmAimPt(e)
local okp, hp = pcall(T.hitPoint, e)
if not okp or typeof(hp) ~= "Vector3" then return nil end
-- إزاحة التصويب (بالمتر): يمين/يسار بالنسبة لخط الكاميرا للضب، وفوق/تحت عمودياً
local dx = (state.farmAimR or 0) - (state.farmAimL or 0)
local dy = (state.farmAimU or 0) - (state.farmAimD or 0)
if dx ~= 0 or dy ~= 0 then
if dx ~= 0 then
local cam = workspace.CurrentCamera
if cam then
local d = hp - cam.CFrame.Position
local right = d:Cross(Vector3.yAxis)
if d.Magnitude > 1 and right.Magnitude > 0.01 then
hp = hp + right.Unit * dx
end
end
end
hp = hp + Vector3.new(0, dy, 0)
end
return hp
end
-- اختيار أقرب ضب حي (نفس فلاتر الصيد) مع استبعاد الضبان اللي أُسقطت أو فشلنا معها
function T.farmPick()
local myRoot = getRootPart()
if not myRoot then return nil end
local now = os.clock()
local best, bd
for _, e in ipairs(dhabRadar.collect()) do
applyDhabInfo(e)
local blk = T.farmBlock[e.inst]
if (not blk or blk < now) and not e.skip and e.root.Parent and e.inst.Parent and not T.isDead(e.inst) and e.evidence and passFilters(dhabRadar, e) then
local d = (e.root.Position - myRoot.Position).Magnitude
if not bd or d < bd then best, bd = e, d end
end
end
return best, bd
end
-- يبني محركات الطيران (سرعة + اتجاه) مرة وحدة، ويعيد بناءها فقط لو انحذفت أو تغيّرت الشخصية
function T.airBuild()
local root, hum = getRootPart(), getHumanoid()
if not root or not hum or hum.Health <= 0 then return false end
if T.airRoot == root and T.airBV and T.airBV.Parent == root and T.airBG and T.airBG.Parent == root then return true end
T.airDestroyMovers()
local bv = Instance.new("BodyVelocity")
bv.Name = "skrob_AirBV"
bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
bv.P = 1e4
bv.Velocity = Vector3.zero
bv.Parent = root
local bg = Instance.new("BodyGyro")
bg.Name = "skrob_AirBG"
bg.MaxTorque = Vector3.new(1e7, 1e7, 1e7)
bg.P, bg.D = 2e4, 1.5e3
bg.CFrame = root.CFrame
bg.Parent = root
T.airBV, T.airBG, T.airRoot = bv, bg, root
T.airVel = Vector3.zero
return true
end
function T.airRebuild()
T.airDestroyMovers()
T.airNudge = os.clock() + 1
end
-- متحكم الطيران الوحيد: يشتغل كل Heartbeat، وما ينزل للأرض أبداً (حتى لو ما فيه هدف)
function T.airStep(dt)
local A = T.AIR
local root, hum = getRootPart(), getHumanoid()
if not root or not hum or hum.Health <= 0 then return end
local now0 = os.clock()
do
-- تثبيت الوصول (نفس فكرة التنقل السلس): لو السيرفر رجّعك لمكانك القديم نعيدك فوراً لمكانك جنب الضب، لين يقبل السيرفر المكان
local cur0 = root.Position
local last = T.hoverLast
T.hoverLast = cur0
if T.hoverOn and not T.statueOn and last and (cur0 - last).Magnitude > 40 then
T.hoverSnaps = (T.hoverSnaps or 0) + 1
if T.hoverSnaps <= 12 then
local ch1 = getCharacter()
local rot = root.CFrame - root.CFrame.Position
if ch1 then pcall(function() ch1:PivotTo(CFrame.new(last) * rot) end) end
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
T.hoverLast = last
T.airVel = Vector3.zero
T.airSettle = os.clock() + 0.8
return
else
-- السيرفر ما قبل المكان بعد عدة محاولات: نتخطى هذا الضب
local ee = T.farmTarget
if ee then T.farmBlock[ee.inst] = os.clock() + 25 end
notify("السيرفر ما قبل القرب من هذا الضب — أنتقل للي بعده", "error")
T.hoverOn = false
end
end
end
local ef = T.farmTarget
if ef and not ef.root.Parent then ef = nil end
if T.hoverTarget ~= ef then T.hoverOn, T.hoverTarget = false, ef end
if T.hoverOn and ef and (root.Position - ef.root.Position).Magnitude > 55 then T.hoverOn = false end
if not T.statueOn and not T.hoverOn and T.airHold and not T.airAscend and T.airMode ~= "travel" then
T.statueLock(root)
end
if T.statueOn then
if ef then
local dtc = math.clamp(dt or 0.016, 0.001, 0.1)
local pos0 = root.Position
local tp = ef.root.Position
local tv = Vector3.zero
local okv, v = pcall(T.targetVel, ef.root)
if okv and typeof(v) == "Vector3" and v.Magnitude < 150 then tv = Vector3.new(v.X, 0, v.Z) end
local away = Vector3.new(pos0.X - tp.X, 0, pos0.Z - tp.Z)
if away.Magnitude > 1 then
local au = away.Unit
local sd = T.farmSide
if sd then
sd = sd:Lerp(au, 1 - math.exp(-2 * dtc))
T.farmSide = sd.Magnitude > 0.1 and sd.Unit or au
else
T.farmSide = au
end
end
local side = T.farmSide or Vector3.new(1, 0, 0)
local goal = Vector3.new(tp.X + side.X * A.HOVER_DIST + tv.X * 0.12, tp.Y + A.HOVER_UP, tp.Z + side.Z * A.HOVER_DIST + tv.Z * 0.12)
local err = goal - pos0
local d = err.Magnitude
local sp = math.clamp(state.farmSpeed, 50, 600)
local np = pos0
if d > 0.05 then np = pos0 + err.Unit * math.min(sp * dtc, d) end
local face = Vector3.new(tp.X - np.X, 0, tp.Z - np.Z)
local lk = face.Magnitude > 0.5 and face.Unit or Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
if lk.Magnitude < 0.1 then lk = Vector3.new(0, 0, -1) end
local ch = getCharacter()
if ch then pcall(function() ch:PivotTo(CFrame.lookAt(np, np + lk.Unit)) end) end
T.airHold = np
T.airD = (goal - np).Magnitude
T.airHD = Vector3.new(goal.X - np.X, 0, goal.Z - np.Z).Magnitude
if T.airHD > 300 then T.airRequestStream(goal) end
-- وصلنا للضب: نفك التجميد ونثبت بمكاننا الحقيقي عشان السيرفر يشوفك جنب الضب (وإلا الطلقة ما تنحسب)
if (goal - np).Magnitude < 3 then
T.airUnlock()
T.hoverOn = true
T.airVel = Vector3.zero
T.airSettle = now0 + 0.8
T.hoverSnaps, T.hoverLast = 0, nil
end
else
T.airD, T.airHD = 0, 0
end
return
end
if not T.airBuild() then return end
dt = math.clamp(dt or 0.016, 0.001, 0.1)
if not hum.PlatformStand then hum.PlatformStand = true end
if hum.Sit then hum.Sit = false end
local now = os.clock()
local pos = root.Position
local e = T.farmTarget
if e and not e.root.Parent then e = nil end
-- قراءة الأرض تحتنا (10 مرات بالثانية)
if now - (T.airGT or 0) > 0.1 then
T.airGT = now
local rp = T.airRP
if not rp then
rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.IgnoreWater = true
T.airRP = rp
end
local ig = { getCharacter() }
if e and e.inst then ig[#ig + 1] = e.inst end
rp.FilterDescendantsInstances = ig
local hit = workspace:Raycast(pos + Vector3.new(0, 2, 0), Vector3.new(0, -4000, 0), rp)
if hit then T.airG, T.airGSeen = hit.Position.Y, now end
end
local g = (T.airG and now - (T.airGSeen or 0) < 3) and T.airG or nil
local travelSpeed = math.clamp(state.farmSpeed, 50, 600)
local speed = A.HOVER_SPEED
local goal, tvel, face = pos, Vector3.zero, nil
if e then
local tp = e.root.Position
local okv, v = pcall(T.targetVel, e.root)
if okv and typeof(v) == "Vector3" and v.Magnitude < 150 then tvel = Vector3.new(v.X, 0, v.Z) end
local away = Vector3.new(pos.X - tp.X, 0, pos.Z - tp.Z)
if away.Magnitude > 1 then
local au = away.Unit
local sd = T.farmSide
if sd then
sd = sd:Lerp(au, 1 - math.exp(-2 * dt))
T.farmSide = sd.Magnitude > 0.1 and sd.Unit or au
else
T.farmSide = au
end
end
local side = T.farmSide or Vector3.new(1, 0, 0)
local dist = A.HOVER_DIST
local up = A.HOVER_UP
goal = Vector3.new(tp.X + side.X * dist + tvel.X * 0.12, tp.Y + up, tp.Z + side.Z * dist + tvel.Z * 0.12)
face = Vector3.new(tp.X - pos.X, 0, tp.Z - pos.Z)
end
local hd = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z).Magnitude
speed = e and (T.hoverOn and A.HOVER_SPEED or math.clamp(state.farmSpeed, 50, 600)) or 30
-- تبديل النظام: بعيد = رحلة مثبّتة (مثل التنقل السلس)، قريب = تحوّم بطيء
if e and not T.airAscend and T.airMode ~= "travel" and hd > A.TRAVEL then
T.airMode = "travel"
T.airLock(root)
elseif T.airMode == "travel" and (hd < 6 or not e) then
T.airMode = "hover"
T.airUnlock()
T.airVel = (T.airVel or Vector3.zero) * 0.1
T.airSettle = now + 0.6
end
local wantY
if not e then
-- ما فيه هدف: نثبت بالجو (ما ننزل)
wantY = math.max(pos.Y, g and (g + 18) or pos.Y)
elseif hd > A.FAR then
-- رحلة بعيدة: ارتفاع الرحلة فوق الأرض
wantY = math.max(goal.Y, g and (g + A.CRUISE) or pos.Y)
else
wantY = math.max(goal.Y, g and (g + A.MIN_CLEAR) or goal.Y)
end
if T.airAscend then
if (g and pos.Y >= g + A.CRUISE - 4) or now - (T.airAscendT or now) > 6 then
T.airAscend = false
T.airHold = pos
else
wantY = math.max(wantY, g and (g + A.CRUISE) or pos.Y + 12)
end
end
if T.airNudge and now < T.airNudge then wantY = wantY + 8 end
local err = Vector3.new(goal.X - pos.X, wantY - pos.Y, goal.Z - pos.Z)
if T.airMode == "travel" then
local dsr = Vector3.new(err.X, 0, err.Z) * 3
if dsr.Magnitude > travelSpeed then dsr = dsr.Unit * travelSpeed end
local dvy = math.clamp(err.Y * 2.5, -90, 120)
T.airVel = (T.airVel or Vector3.zero):Lerp(dsr + Vector3.new(0, dvy, 0), 1 - math.exp(-6 * dt))
local np = pos + T.airVel * dt
local lk = (face and face.Magnitude > 0.5) and face.Unit or Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
lk = lk.Magnitude > 0.1 and lk.Unit or Vector3.new(0, 0, -1)
local ch = getCharacter()
if ch then pcall(function() ch:PivotTo(CFrame.lookAt(np, np + lk)) end) end
T.airBV.Velocity = Vector3.zero
T.airHD, T.airD = hd, err.Magnitude
if hd > 300 then T.airRequestStream(Vector3.new(goal.X, wantY, goal.Z)) end
return
end
local ff = Vector3.zero
local vh = Vector3.new(err.X, 0, err.Z) * 3
if vh.Magnitude > speed then vh = vh.Unit * speed end
local vy = math.clamp(err.Y * 2.5, -90, 120)
local desired = vh + Vector3.new(0, vy, 0) + ff
if err.Magnitude < 0.6 then desired = ff end
if desired.Magnitude > speed * 1.2 then desired = desired.Unit * speed * 1.2 end
local cur = T.airVel or Vector3.zero
cur = cur:Lerp(desired, 1 - math.exp(-6 * dt))
T.airVel = cur
T.airBV.Velocity = cur
local look
if face and face.Magnitude > 0.5 then
look = face.Unit
-- نوجّه الجسم والسلاح للضب بزاوية النزول الفعلية (قبل: أفقي فقط والضب أسفلنا بـ HOVER_UP)
if T.hoverOn and e then
local okA, apt = pcall(T.farmAimPt, e)
if okA and typeof(apt) == "Vector3" then
local d3 = apt - pos
if d3.Magnitude > 1 then look = d3.Unit end
end
end
else
local lv = root.CFrame.LookVector
look = Vector3.new(lv.X, 0, lv.Z)
look = look.Magnitude > 0.1 and look.Unit or Vector3.new(0, 0, -1)
end
T.airBG.CFrame = CFrame.lookAt(pos, pos + look)
T.airHD, T.airD = hd, err.Magnitude
end
function T.farmLoop(my)
local A = T.AIR
local function live() return T.farmToken == my and state.farmOn end
local function getTool()
local ch = getCharacter()
local tool = ch and ch:FindFirstChildOfClass("Tool")
if tool then return tool end
local hum = getHumanoid()
local bp = player:FindFirstChildOfClass("Backpack")
if bp and hum then
for _, c in ipairs(bp:GetChildren()) do
if c:IsA("Tool") and not matches(c.Name, T.HUNT_SKIP) then
hum:EquipTool(c)
task.wait(0.25)
local ch2 = getCharacter()
return (ch2 and ch2:FindFirstChildOfClass("Tool")) or c
end
end
end
return nil
end
-- تجهيز الشخصية (أول مرة وبعد كل ريسبون)
local function prepareChar()
local hum = getHumanoid()
if not hum or hum.Health <= 0 then return false end
if hum.SeatPart then
hum.Sit = false
pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
local t0 = os.clock()
while hum.SeatPart and os.clock() - t0 < 2 and live() do
hum.Sit = false
task.wait(0.1)
end
end
if not getTool() then return false, "notool" end
if T.farmAR == nil then T.farmAR = hum.AutoRotate end
hum.AutoRotate = false
pcall(T.airUnlock)
T.airMode = nil
T.airHold = nil
T.airAscend, T.airAscendT = true, os.clock()
return true
end
local okPrep, why = prepareChar()
if not okPrep then
if why == "notool" then notify("ما لقيت سلاح بحقيبتك", "error") end
return
end
local charRef = getCharacter()
pcall(function() setOpen(false) end)
if T.farmSavedMagic == nil then
T.farmSavedMagic, T.farmSavedRange = state.magicOn, state.magicRange
end
state.magicRange = 3000
if not state.magicOn then
if T.installMagic() then
state.magicOn = true
else
notify("مشغّلك ما يدعم الرصاص السحري، الطلقة ممكن ما توصل للضب", "force")
end
end
-- تنظيف أي بقايا قديمة + إلغاء أي تثبيت تنقل سابق
T.airKill()
T.pinObj, T.pinLast, T.pinExtras = nil, nil, nil
T.farmCollide = setmetatable({}, { __mode = "k" })
T.farmTarget, T.farmSide, T.airVel, T.airNudge, T.airMode, T.airSettle = nil, nil, nil, nil, nil, nil
T.airHold = nil
-- متحكم الحركة الوحيد
T.farmHB = RunService.Heartbeat:Connect(function(dt)
if T.farmToken ~= my or not state.farmOn then return end
local ok, err = pcall(T.airStep, dt)
if not ok and os.clock() - (T.airErrT or 0) > 3 then
T.airErrT = os.clock()
warn("[skrob] air: " .. tostring(err))
end
end)
-- بدون تصادم عشان ما يعلق بالأرض أو بالضب
T.farmStepConn = RunService.Stepped:Connect(function()
if T.farmToken ~= my then return end
local ch, cl = getCharacter(), T.farmCollide
if not ch or not cl then return end
for _, p in ipairs(ch:GetDescendants()) do
if p:IsA("BasePart") then
if cl[p] == nil then cl[p] = p.CanCollide end
p.CanCollide = false
p.LocalTransparencyModifier = 1
end
end
end)
-- توجيه الكاميرا (والشخصية) نحو الضب
RunService:BindToRenderStep("skrob_Farm", Enum.RenderPriority.Camera.Value + 2, function(dt)
if T.farmToken ~= my or not state.farmOn then return end
local e = T.farmTarget
if not e or not e.root.Parent then return end
local cam = workspace.CurrentCamera
if not cam then return end
local ap = T.farmAimPt(e)
if ap then
local goalCF = CFrame.lookAt(cam.CFrame.Position, ap)
local a = 1 - math.exp(-60 * math.clamp(dt or 0.016, 0.001, 0.1))
cam.CFrame = cam.CFrame:Lerp(goalCF, a)
end
end)
notify("بدأ الفارم الجوي")
-- نطلع للسماء أول شي
do
local t0 = os.clock()
while live() and T.airAscend and os.clock() - t0 < 8 do task.wait(0.1) end
T.airAscend = false
local rh = getRootPart()
T.airHold = rh and rh.Position or nil
end
local idle, lastTool = 0, 0
while live() do
local hum, hrp = getHumanoid(), getRootPart()
if not hum or not hrp or hum.Health <= 0 then
T.farmTarget = nil
task.wait(0.5)
elseif getCharacter() ~= charRef then
-- ريسبون: نجهّز الشخصية الجديدة ونطلع من جديد
local ok2 = prepareChar()
if ok2 then charRef = getCharacter() else task.wait(1) end
else
local e = T.farmPick()
if not e then
T.farmTarget = nil
idle += 1
if idle % 10 == 1 then notify("الفارم: ما فيه ضب محمّل — أنتظر...") end
task.wait(0.5)
else
idle = 0
T.mg.t = -100
T.farmTarget = e
local started, tries, stuck = os.clock(), 0, 0
local lastFire, lastProg, progPos = 0, os.clock(), hrp.Position
local engagedMsg = false
local result = "timeout"
while live() do
if not e.root.Parent or not e.inst.Parent then result = "gone" break end
if T.isDead(e.inst) then
task.wait(0.25)
if not e.inst.Parent or T.isDead(e.inst) then result = "dead" break end
end
local r, h = getRootPart(), getHumanoid()
if not r or not h or h.Health <= 0 or getCharacter() ~= charRef then result = "me" break end
local now = os.clock()
-- مهلة كل محاولة + إعادة محاولة محدودة
if now - started > A.TARGET_TIMEOUT then
tries += 1
if tries > A.MAX_RETRY then result = "fail" break end
started, stuck = now, 0
T.airRebuild()
end
-- مراقب التجمّد: ما تحرك وهو بعيد عن نقطة الإطلاق
if now - lastProg > 2.5 then
if (r.Position - progPos).Magnitude < 4 and (T.airD or 0) > 15 then
stuck += 1
if stuck > 3 then result = "fail" break end
T.airRebuild()
else
stuck = 0
end
lastProg, progPos = now, r.Position
end
local td = (e.root.Position - r.Position).Magnitude
local engaged = td <= A.ENGAGE_DIST and (T.airD or 1e9) < 14 and T.airMode ~= "travel" and T.hoverOn == true and now > (T.airSettle or 0)
if engaged then
if not engagedMsg then
engagedMsg = true
notify(T.FARM_AUTOFIRE and "وصلت للضب — بدأ الإطلاق" or "وصلت للضب — أطلق أنت يدوي")
end
local aimed = true
local cam2 = workspace.CurrentCamera
local ap2 = T.farmAimPt(e)
if cam2 and ap2 then
local dv = ap2 - cam2.CFrame.Position
if dv.Magnitude > 1 then aimed = dv.Unit:Dot(cam2.CFrame.LookVector) > 0.9995 end
end
if aimed and now - lastFire > 0.1 then
lastFire = now
if now - lastTool > 1 then
lastTool = now
getTool()
end
if T.FARM_AUTOFIRE then
T.mgFire = now
T.fireShot()
end
end
end
task.wait(0.03)
end
-- نهاية الهدف: نمنع إعادة استهدافه، وننتقل للتالي مباشرة (الطيران ما يوقف)
if result == "dead" or result == "gone" then
T.farmBlock[e.inst] = os.clock() + 8
elseif result == "fail" then
T.farmBlock[e.inst] = os.clock() + 25
notify("تخطيت ضب ما انصاب — أنتقل للي بعده")
elseif result == "timeout" then
T.farmBlock[e.inst] = os.clock() + 5
end
T.farmNotified = nil
task.wait(0.05)
end
end
end
end
-- ===== التلفيل الأرضي: يجري طبيعي لأقرب ضب، يطلق عليه بدون توقف لين يموت، يذبحه، ثم ينتقل للي بعده =====
T.WF_SHOOT_DIST = 12  -- المسافة اللي يوقف عندها وهو يطلق (لين يموت الضب)
T.WF_BUTCHER_DIST = 6 -- المسافة اللي يوقف عندها للذبح
T.BUTCHER_WORDS = { "ذبح", "اذبح", "سلخ", "slaughter", "butcher", "skin" }
T.CARRY_WORDS = { "شيل", "حمل", "carry", "pick", "grab", "lift", "take" }
function T.wfWords(text, list)
text = string.lower(tostring(text or ""))
if text == "" then return false end
for _, w in ipairs(list or T.BUTCHER_WORDS) do
if string.find(text, w, 1, true) then return true end
end
return false
end
function T.wfNewCtx(ignore)
return { vel = T.wfVel or Vector3.zero, ignore = ignore }
end
-- طيران هادئ وسلس: تسارع محدود، صعود/نزول بطيء، وكشف رجوع السيرفر (يوقف ويبطّئ تلقائياً). يرجع: "moving" / "arrived" / "stuck"
T.WF_FLY_SPEED = 30  -- سرعة الطيران
T.WF_ACCEL = 18      -- أقصى تسارع (كل ما قلّ كان أنعم)
T.WF_VERT = 8        -- أقصى سرعة صعود/نزول
T.WF_CRUISE = 5      -- الارتفاع فوق الأرض
function T.wfStep(ctx, goal, stopDist, hoverUp)
local h, r = getHumanoid(), getRootPart()
if not h or not r or h.Health <= 0 then return "stuck" end
if not T.airBuild() then return "stuck" end
if not h.PlatformStand then h.PlatformStand = true end
if h.Sit then h.Sit = false end
local pos = r.Position
local now = os.clock()
local dt = math.clamp(now - (ctx.t or now), 0.03, 0.3)
ctx.t = now
-- كشف رجوع السيرفر: لو انتقلنا فجأة عن المتوقع نوقف، ونبطّئ شوي، ونكمل بهدوء
if ctx.lastPos then
local expected = ctx.lastPos + ctx.vel * dt
if (pos - expected).Magnitude > 20 then
ctx.vel = Vector3.zero
T.wfSlowUntil = now + 6
T.wfHoldUntil = now + 0.8
end
end
ctx.lastPos = pos
if T.wfHoldUntil and now < T.wfHoldUntil then
T.airBV.Velocity = Vector3.zero
T.wfVel = Vector3.zero
return "moving"
end
local to = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
local flat = to.Magnitude
local dir = flat > 0.5 and to.Unit or Vector3.zero
local rp = ctx.rp
if not rp then
rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.IgnoreWater = true
ctx.rp = rp
end
rp.FilterDescendantsInstances = { getCharacter(), ctx.ignore }
local function groundAt(p)
local hit = workspace:Raycast(Vector3.new(p.X, pos.Y + 300, p.Z), Vector3.new(0, -1200, 0), rp)
return hit and hit.Position.Y or nil
end
local gHere = groundAt(pos)
local gAhead = groundAt(pos + dir * 30)
local g = math.max(gHere or -1e9, gAhead or -1e9)
local wantY
if flat > 40 then
wantY = g > -1e8 and (g + T.WF_CRUISE) or pos.Y
else
wantY = goal.Y + (hoverUp or 4)
if gHere then wantY = math.max(wantY, gHere + 2.5) end
end
local maxSp = T.WF_FLY_SPEED
if T.wfSlowUntil and now < T.wfSlowUntil then maxSp = maxSp * 0.5 end
local hs = 0
if flat > stopDist then hs = math.min(maxSp, flat * 1.5 + 4) end
local vy = math.clamp((wantY - pos.Y) * 1.5, -T.WF_VERT, T.WF_VERT)
local desired = dir * hs + Vector3.new(0, vy, 0)
-- تسارع محدود = حركة ناعمة بدون قفزات
local delta = desired - ctx.vel
local maxd = T.WF_ACCEL * dt
if delta.Magnitude > maxd then delta = delta.Unit * maxd end
ctx.vel = ctx.vel + delta
T.wfVel = ctx.vel
T.airBV.Velocity = ctx.vel
local face = flat > 1 and dir or Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
if face.Magnitude < 0.1 then face = Vector3.new(0, 0, -1) end
T.airBG.CFrame = CFrame.lookAt(pos, pos + face.Unit)
if flat > 300 then T.airRequestStream(goal) end
if flat <= stopDist and math.abs(wantY - pos.Y) < 3 then return "arrived" end
return "moving"
end
-- يلاحق الضب: يجري عليه وهو يطلق (الإطلاق بخيط مستقل ما يوقف أبداً) لين يموت. يرجع النتيجة + آخر مكان للضب
function T.wfHunt(e, my, charRef)
local function live() return T.farmToken == my and state.farmOn end
local ctx = T.wfNewCtx(e.inst)
local started = os.clock()
local lastPos = e.root.Position
local result = "timeout"
while live() do
if not e.root.Parent or not e.inst.Parent then result = "gone" break end
lastPos = e.root.Position
if T.isDead(e.inst) then
task.wait(0.25)
if not e.inst.Parent or T.isDead(e.inst) then result = "dead" break end
end
local r, h = getRootPart(), getHumanoid()
if not r or not h or h.Health <= 0 or getCharacter() ~= charRef then result = "me" break end
if os.clock() - started > 150 then result = "timeout" break end
if h.SeatPart then
h.Sit = false
pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
end
local st = T.wfStep(ctx, e.root.Position, T.WF_SHOOT_DIST, 4)
if st == "stuck" then result = "fail" break end
task.wait(0.1)
end
return result, lastPos
end
-- يدوّر على زر ذبح (ProximityPrompt) جنب الجثة: أولوية للي نصه فيه كلمة ذبح/سلخ، وإلا أقرب واحد لها
function T.wfFindPrompt(e, pos)
local char = getCharacter()
local seen, list = {}, {}
local function add(pp, own)
if seen[pp] or not pp.Enabled then return end
if char and pp:IsDescendantOf(char) then return end
seen[pp] = true
list[#list + 1] = { pp = pp, own = own }
end
if e.inst and e.inst.Parent then
for _, d in ipairs(e.inst:GetDescendants()) do
if d:IsA("ProximityPrompt") then add(d, true) end
end
end
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.FilterDescendantsInstances = { char }
local okp, parts = pcall(function() return workspace:GetPartBoundsInRadius(pos, 20, op) end)
if okp and parts then
for _, part in ipairs(parts) do
for _, c in ipairs(part:GetChildren()) do
if c:IsA("ProximityPrompt") then
add(c, false)
elseif c:IsA("Attachment") then
for _, cc in ipairs(c:GetChildren()) do
if cc:IsA("ProximityPrompt") then add(cc, false) end
end
end
end
end
end
local best, bestScore, bestD
for _, it in ipairs(list) do
local pp = it.pp
local par = pp.Parent
local ppos
if par and par:IsA("BasePart") then ppos = par.Position
elseif par and par:IsA("Attachment") then ppos = par.WorldPosition
elseif par and par:IsA("Model") then ppos = par:GetPivot().Position end
local d = ppos and (ppos - pos).Magnitude or 99
local score = 0
local txt = pp.ActionText .. " " .. pp.ObjectText .. " " .. pp.Name
if T.wfWords(txt) then
score = 3
elseif T.wfWords(txt, T.CARRY_WORDS) then
score = 0
elseif it.own then
score = 1
elseif d < 8 then
score = 0.5
end
if score > 0 and (not best or score > bestScore or (score == bestScore and d < bestD)) then
best, bestScore, bestD = pp, score, d
end
end
return best
end
-- لو الذبح عندك زر على الشاشة (مو prompt): يدوّر على زر ظاهر فيه كلمة ذبح
function T.wfFindButton()
for _, d in ipairs(playerGui:GetDescendants()) do
if d:IsA("GuiButton") and not d:IsDescendantOf(gui) and T.shootShown(d) then
local txt = d:IsA("TextButton") and d.Text or ""
if txt == "" then
local lbl = d:FindFirstChildWhichIsA("TextLabel", true)
txt = lbl and lbl.Text or ""
end
if T.wfWords(txt) or T.wfWords(d.Name) then return d end
end
end
return nil
end
function T.wfPressButton(btn)
if typeof(firesignal) == "function" then
local ok1 = pcall(function()
firesignal(btn.MouseButton1Click)
firesignal(btn.Activated)
end)
if ok1 then return end
end
local c = btn.AbsolutePosition + btn.AbsoluteSize / 2
local okI, ins = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
if okI then c = c + Vector2.new(0, ins.Y) end
local vim = game:GetService("VirtualInputManager")
if UserInputService.TouchEnabled then
pcall(function() vim:SendTouchEvent(8, 0, c.X, c.Y) end)
task.wait(0.05)
pcall(function() vim:SendTouchEvent(8, 2, c.X, c.Y) end)
else
pcall(function() vim:SendMouseButtonEvent(c.X, c.Y, 0, true, game, 1) end)
task.wait(0.03)
pcall(function() vim:SendMouseButtonEvent(c.X, c.Y, 0, false, game, 1) end)
end
end
-- ينفّذ prompt الذبح: fireproximityprompt، ثم إمساك حقيقي، ثم ضغط زر الـ prompt
function T.wfTriggerPrompt(pp, e)
pcall(function()
pp.HoldDuration = 0
pp.RequiresLineOfSight = false
pp.MaxActivationDistance = math.max(pp.MaxActivationDistance, 30)
end)
if typeof(fireproximityprompt) == "function" then
if pcall(fireproximityprompt, pp) then
task.wait(0.15)
return true
end
end
pcall(function()
pp:InputHoldBegin()
task.wait(0.1)
pp:InputHoldEnd()
end)
task.wait(0.1)
return true
end
-- بعد موت الضب: يجري لجثته ويذبحه. يرجع true لو تم الذبح
function T.wfButcher(e, pos, my, charRef)
local function live() return T.farmToken == my and state.farmOn end
T.farmTarget = nil
local ctx = T.wfNewCtx(e.inst)
local t0 = os.clock()
local searchFrom
while live() and os.clock() - t0 < 8 do
local r, h = getRootPart(), getHumanoid()
if not r or not h or h.Health <= 0 or getCharacter() ~= charRef then return false end
if e.root.Parent then pos = e.root.Position end
local st = T.wfStep(ctx, pos, T.WF_BUTCHER_DIST, 4)
if st == "stuck" then return false end
if st == "arrived" then
searchFrom = searchFrom or os.clock()
local pp = T.wfFindPrompt(e, pos)
if pp then
pcall(function() pp.HoldDuration = 0 end)
T.wfTriggerPrompt(pp, e)
return true
end
local btn = T.wfFindButton()
if btn then
T.wfPressButton(btn)
task.wait(0.5)
return true
end
if os.clock() - searchFrom > 1.5 then return false end
end
task.wait(0.1)
end
return false
end
-- الإطلاق = كلك يسار (ماوس وهمي بمنتصف الشاشة) + تفعيل السلاح
function T.wfClick()
if T.wfClickBusy then return end
T.wfClickBusy = true
task.spawn(function()
pcall(function()
local ch = getCharacter()
local tool = ch and ch:FindFirstChildOfClass("Tool")
if tool then pcall(function() tool:Activate() end) end
local vim = game:GetService("VirtualInputManager")
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(800, 400)
local x, y = vp.X / 2, vp.Y / 2
pcall(function() vim:SendMouseMoveEvent(x, y, game) end)
pcall(function() vim:SendMouseButtonEvent(x, y, 0, true, game, 1) end)
task.wait(0.03)
pcall(function() vim:SendMouseButtonEvent(x, y, 0, false, game, 1) end)
if typeof(mouse1press) == "function" and typeof(mouse1release) == "function" then
pcall(mouse1press)
task.wait(0.02)
pcall(mouse1release)
end
end)
T.wfClickBusy = false
end)
end
-- ===== نزول سريع للأرض ووقوف بالرجلين (بعد كل ضب)، ثم الطيران يرجع تلقائياً مع الضب اللي بعده =====
function T.wfLand()
local h, r = getHumanoid(), getRootPart()
T.airDestroyMovers()
T.wfVel = nil
if not h or not r then return end
h.PlatformStand = false
pcall(function() h:ChangeState(Enum.HumanoidStateType.Freefall) end)
local t0 = os.clock()
while os.clock() - t0 < 2.5 do
if h.Health <= 0 or not r.Parent then return end
if h.FloorMaterial ~= Enum.Material.Air then break end
local v = r.AssemblyLinearVelocity
r.AssemblyLinearVelocity = Vector3.new(v.X * 0.5, math.min(v.Y, -50), v.Z * 0.5)
task.wait(0.05)
end
pcall(function() h:ChangeState(Enum.HumanoidStateType.Running) end)
task.wait(0.3)
end

function T.wfPromptPos(pp)
local par = pp.Parent
if par and par:IsA("BasePart") then return par.Position end
if par and par:IsA("Attachment") then return par.WorldPosition end
if par and par:IsA("Model") then return par:GetPivot().Position end
return nil
end
-- أقرب ProximityPrompt (بكل الخريطة المحمّلة) نصه أو اسمه أو اسم أهله يطابق الكلمات
function T.wfFindNearestPrompt(words)
local r = getRootPart()
if not r then return nil end
local char = getCharacter()
local best, bd
for _, d in ipairs(workspace:GetDescendants()) do
if d:IsA("ProximityPrompt") and d.Enabled and not (char and d:IsDescendantOf(char)) then
local pos = T.wfPromptPos(d)
if pos then
local dist = (pos - r.Position).Magnitude
if not bd or dist < bd then
local txt = d.ActionText .. " " .. d.ObjectText .. " " .. d.Name
local a = d.Parent
for _ = 1, 4 do
if not a or a == workspace then break end
txt = txt .. " " .. a.Name
a = a.Parent
end
if T.wfWords(txt, words) then best, bd = d, dist end
end
end
end
end
return best
end
function T.wfFindGuiByWords(words)
for _, d in ipairs(playerGui:GetDescendants()) do
if d:IsA("GuiButton") and not d:IsDescendantOf(gui) and T.shootShown(d) then
local txt = d:IsA("TextButton") and d.Text or ""
if txt == "" then
local lbl = d:FindFirstChildWhichIsA("TextLabel", true)
txt = lbl and lbl.Text or ""
end
if T.wfWords(txt, words) or T.wfWords(d.Name, words) then return d end
end
end
return nil
end
function T.wfFindToolByWords(words)
local ch = getCharacter()
local bp = player:FindFirstChildOfClass("Backpack")
for _, holder in ipairs({ ch, bp }) do
if holder then
for _, c in ipairs(holder:GetChildren()) do
if c:IsA("Tool") and T.wfWords(c.Name, words) then return c end
end
end
end
return nil
end
function T.wfWalkNear(pos, dist, tmo, live)
local t0 = os.clock()
local lastP, lastT = nil, os.clock()
while live() and os.clock() - t0 < tmo do
local h, r = getHumanoid(), getRootPart()
if not h or not r then return false end
local flat = Vector3.new(pos.X - r.Position.X, 0, pos.Z - r.Position.Z).Magnitude
if flat <= dist then
h:MoveTo(r.Position)
return true
end
h:MoveTo(pos)
if os.clock() - lastT > 1.2 then
if lastP and (r.Position - lastP).Magnitude < 1 then h.Jump = true end
lastP, lastT = r.Position, os.clock()
end
task.wait(0.15)
end
return false
end
-- ===== أخذ الضب للسيارة: يشيل الضب الميت، يروح لسيارتك، ينزله فيها، ثم يكمل صيد =====
-- سيارتك: الموديل اللي اسمه DH_<رقم حسابك>_... الأقرب لك، وإلا السيارة المختارة بصفحة التنقل
function T.wfMyCar()
local uid = tostring(player.UserId)
local r = getRootPart()
local best, bd
for _, seat in ipairs(carGet()) do
local m = seat
for _ = 1, 6 do
if not m or m == workspace then break end
local id = string.match(m.Name, "^DH_(%d+)_")
if id == uid then
local d = r and (seat.Position - r.Position).Magnitude or 0
if not bd or d < bd then best, bd = m, d end
break
end
m = m.Parent
end
end
if best then return best end
if T.car and T.car.Parent then return T.car end
return nil
end
-- زر الشيل على جثة الضب: الأولوية للي نصه شيل/حمل/carry
function T.wfFindCarryPrompt(e, pos)
local char = getCharacter()
local seen, best, bs, bd = {}, nil, 0, 0
local function consider(pp, own)
if seen[pp] or not pp.Enabled or (char and pp:IsDescendantOf(char)) then return end
seen[pp] = true
local txt = pp.ActionText .. " " .. pp.ObjectText .. " " .. pp.Name
local ppos = T.wfPromptPos(pp)
local d = ppos and (ppos - pos).Magnitude or 99
local score = 0
if T.wfWords(txt, T.CARRY_WORDS) then
score = 3
elseif own and not T.wfWords(txt) then
score = 1
end
if score > 0 and (score > bs or (score == bs and d < bd)) then best, bs, bd = pp, score, d end
end
if e.inst and e.inst.Parent then
for _, d in ipairs(e.inst:GetDescendants()) do
if d:IsA("ProximityPrompt") then consider(d, true) end
end
end
local op = OverlapParams.new()
op.FilterType = Enum.RaycastFilterType.Exclude
op.FilterDescendantsInstances = { char }
local okp, parts = pcall(function() return workspace:GetPartBoundsInRadius(pos, 20, op) end)
if okp and parts then
for _, part in ipairs(parts) do
for _, c in ipairs(part:GetChildren()) do
if c:IsA("ProximityPrompt") then consider(c, false) end
end
end
end
return best
end
-- مؤخرة السيارة: نقطة على الأرض وراها مباشرة (الأمام = اتجاه كرسي السواق)
function T.wfCarRear(car, rp)
local cf, size = car:GetBoundingBox()
local fwd = cf.LookVector
local seat = car:FindFirstChildWhichIsA("VehicleSeat", true)
if seat then fwd = seat.CFrame.LookVector end
fwd = Vector3.new(fwd.X, 0, fwd.Z)
fwd = fwd.Magnitude > 0.1 and fwd.Unit or Vector3.new(0, 0, -1)
local half = (math.abs(fwd:Dot(cf.RightVector)) * size.X + math.abs(fwd:Dot(cf.UpVector)) * size.Y + math.abs(fwd:Dot(cf.LookVector)) * size.Z) / 2
local p = cf.Position - fwd * (half + 3)
rp.FilterDescendantsInstances = { getCharacter(), car }
local hit = workspace:Raycast(Vector3.new(p.X, cf.Position.Y + 40, p.Z), Vector3.new(0, -200, 0), rp)
local gy = hit and hit.Position.Y or (cf.Position.Y - size.Y / 2)
return Vector3.new(p.X, gy + 3, p.Z), cf.Position
end
-- بعد ما يموت الضب: انتقال فوري لجثته (واقف على الأرض) → شيل → انتقال فوري لمؤخرة سيارتك → Q للتنزيل → رجوع فوري لمكانك
-- ===== أخذ الضبان الميتة للسيارة (ميزة مستقلة): بدون إطلاق، يروح لكل ضب ميت ويشيله بهدوء وينزله وراء السيارة =====
state.collectOn = false
state.collectBtn = true
state.padCarryX, state.padCarryY = 0.62, 0.36
T.collectDone = setmetatable({}, { __mode = "k" })
T.collectBlock = setmetatable({}, { __mode = "k" })
T.collectPts = {}
T.collectCount = 0
-- أقرب ضب ميت محمّل (ما انشال ولا نزلناه قبل)
function T.collectPickDead()
local r = getRootPart()
if not r then return nil end
local now = os.clock()
local best, bd
local okL, deadList = pcall(T.collectDhabRaw, true)
for _, e in ipairs(okL and deadList or {}) do
if e.root.Parent and e.inst.Parent and T.isDead(e.inst) and not T.collectDone[e.inst] and (T.collectBlock[e.inst] or 0) < now then
local pos = e.root.Position
local skip = false
for _, pt in ipairs(T.collectPts) do
if (pt - pos).Magnitude < 25 then skip = true break end
end
if not skip then
local d = (pos - r.Position).Magnitude
if not bd or d < bd then best, bd = e, d end
end
end
end
return best
end
-- يرجع true لو انشال ونزل بنجاح
function T.collectOne(e, my, rp)
local function live() return T.collectToken == my and state.collectOn end
local car = T.wfMyCar()
if not car then
notify("ما لقيت سيارتك", "error")
return false
end
local pos = e.root.Position
-- 1) طيران هادي وسلس للضب الميت ثم نزول بجنبه
local ctx = T.wfNewCtx(e.inst)
local t0 = os.clock()
while live() and os.clock() - t0 < 150 do
if not e.root.Parent or not e.inst.Parent then return false end
pos = e.root.Position
local st = T.wfStep(ctx, pos, 3, 3)
if st ~= "moving" then break end
task.wait(0.1)
end
if not live() then return false end
T.wfLand()
T.wfWalkNear(pos, 3.5, 8, live)
task.wait(0.4)
-- 2) نشيل الضب
local char = getCharacter()
local base = char and #char:GetDescendants() or 0
local function carrying()
local c = getCharacter()
return c ~= nil and (e.inst:IsDescendantOf(c) or #c:GetDescendants() > base)
end
local pp = T.wfFindCarryPrompt(e, pos)
if not pp then
notify("ما لقيت زر شيل الضب — أتخطاه", "error")
T.collectBlock[e.inst] = os.clock() + 120
return false
end
for _ = 1, 3 do
T.wfTriggerPrompt(pp, e)
local t1 = os.clock()
while live() and os.clock() - t1 < 2 and not carrying() and pp.Parent and pp.Enabled do task.wait(0.1) end
if carrying() or not pp.Parent or not pp.Enabled then break end
end
if not live() then return false end
task.wait(0.4)
-- 3) نمشي مشي عادي لمؤخرة السيارة
local r = getRootPart()
if not r then return false end
local rear, carPos = T.wfCarRear(car, rp)
local dist = (rear - r.Position).Magnitude
T.wfWalkNear(rear, 2.5, math.clamp(dist / 12 + 20, 30, 600), live)
if not live() then return false end
local rr = getRootPart()
if rr then rr.CFrame = CFrame.lookAt(rr.Position, Vector3.new(carPos.X, rr.Position.Y, carPos.Z)) end
task.wait(0.4)
-- 4) ننزل الضب بـ Q بشويش
local vim = game:GetService("VirtualInputManager")
for _ = 1, 5 do
pcall(function() vim:SendKeyEvent(true, Enum.KeyCode.Q, false, game) end)
task.wait(0.15)
pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.Q, false, game) end)
task.wait(0.7)
if not carrying() then break end
end
if carrying() then
notify("ما قدرت أنزل الضب بالسيارة", "error")
T.collectBlock[e.inst] = os.clock() + 120
return false
end
T.collectDone[e.inst] = true
T.collectPts[#T.collectPts + 1] = rear
T.collectCount += 1
notify("تم تنزيل ضب ميت (" .. T.collectCount .. ")")
return true
end
function T.collectLoop(my)
local function live() return T.collectToken == my and state.collectOn end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.IgnoreWater = true
T.airKill()
T.wfVel = nil
notify("بدأ أخذ الضبان الميتة للسيارة")
local idle = 0
while live() do
local hum, r = getHumanoid(), getRootPart()
if not hum or not r or hum.Health <= 0 then
task.wait(0.5)
else
if hum.SeatPart then
hum.Sit = false
pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
end
-- لو التلفيل شغّال ويطلق على ضب: ننتظر دورنا (ما نتعارض معه)
local farmBusy = state.farmOn and T.farmTarget ~= nil
local e = (not farmBusy) and T.collectPickDead() or nil
if not e then
if not farmBusy then
idle += 1
if idle % 10 == 1 then notify("ما فيه ضب ميت محمّل — أنتظر...") end
end
task.wait(0.5)
else
idle = 0
T.collectBusy = true
local ok, res = pcall(T.collectOne, e, my, rp)
T.collectBusy = false
if not ok then
warn("[skrob] collect: " .. tostring(res))
T.collectBlock[e.inst] = os.clock() + 60
end
task.wait(0.5)
end
end
end
end
function T.collectCleanup()
T.collectBusy = false
T.airKill()
pcall(function()
local h, r = getHumanoid(), getRootPart()
if h then
h.PlatformStand = false
h:MoveTo(r and r.Position or h.RootPart.Position)
end
end)
end
function T.collectStop()
T.collectToken = (T.collectToken or 0) + 1
local was = state.collectOn
state.collectOn = false
T.collectCleanup()
if was then notify("تم إيقاف أخذ الضبان الميتة") end
end
function T.collectStart()
if state.collectOn then return end
local hum, hrp = getHumanoid(), getRootPart()
if not hum or not hrp then
notify("الشخصية غير متوفرة", "error")
return
end
if T.navBusy then
notify("التنقل السلس شغّال الآن", "error")
return
end
T.airKill()
state.collectOn = true
T.collectToken = (T.collectToken or 0) + 1
local my = T.collectToken
task.spawn(function()
local ok, err = pcall(T.collectLoop, my)
if not ok then
warn("[skrob] collect: " .. tostring(err))
notify("تعذّر أخذ الضبان الميتة", "error")
end
if T.collectToken == my then
state.collectOn = false
T.collectCleanup()
end
refreshAll()
end)
end
function T.walkFarmLoop(my)
local function live() return T.farmToken == my and state.farmOn end
local function getTool()
local ch = getCharacter()
local tool = ch and ch:FindFirstChildOfClass("Tool")
if tool then return tool end
local hum = getHumanoid()
local bp = player:FindFirstChildOfClass("Backpack")
if bp and hum then
for _, c in ipairs(bp:GetChildren()) do
if c:IsA("Tool") and not matches(c.Name, T.HUNT_SKIP) then
hum:EquipTool(c)
task.wait(0.25)
local ch2 = getCharacter()
return (ch2 and ch2:FindFirstChildOfClass("Tool")) or c
end
end
end
return nil
end
if not getTool() then
notify("ما لقيت سلاح بحقيبتك", "error")
return
end
pcall(function() setOpen(false) end)
-- الرصاص السحري: يخلي كل طلقة تروح للضب المستهدف مهما بعد
if T.farmSavedMagic == nil then
T.farmSavedMagic, T.farmSavedRange = state.magicOn, state.magicRange
end
state.magicRange = 3000
if not state.magicOn then
if T.installMagic() then
state.magicOn = true
else
notify("مشغّلك ما يدعم الرصاص السحري، الطلقة ممكن ما توصل للضب", "force")
end
end
T.airKill()
T.farmWalkMode = true
T.wfVel, T.wfHoldUntil, T.wfSlowUntil = nil, nil, nil
T.farmTarget = nil
T.mg.t = -100
-- الكاميرا تتجه للضب المستهدف
RunService:BindToRenderStep("skrob_Farm", Enum.RenderPriority.Camera.Value + 2, function(dt)
if T.farmToken ~= my or not state.farmOn then return end
local e = T.farmTarget
if not e or not e.root.Parent then return end
local cam = workspace.CurrentCamera
if not cam then return end
local ap = T.farmAimPt(e)
if ap then
local goalCF = CFrame.lookAt(cam.CFrame.Position, ap)
local a = 1 - math.exp(-60 * math.clamp(dt or 0.016, 0.001, 0.1))
cam.CFrame = cam.CFrame:Lerp(goalCF, a)
end
end)
-- خيط الإطلاق المستقل: يطلق كل 0.1 ثانية طول ما فيه ضب حي مستهدف (وهو يجري أو واقف) وما يوقف إلا لما يموت
task.spawn(function()
local lastTool = 0
while live() do
local e = T.farmTarget
if e and e.root.Parent and e.inst.Parent and not T.isDead(e.inst) then
local now = os.clock()
T.mgFire = now
if now - lastTool > 1 then
lastTool = now
getTool()
end
T.wfClick()
end
task.wait(0.1)
end
end)
notify("بدأ التلفيل: يجري لأقرب ضب ويطلق عليه")
local idle = 0
local charRef = getCharacter()
while live() do
local hum, hrp = getHumanoid(), getRootPart()
if not hum or not hrp or hum.Health <= 0 then
T.farmTarget = nil
task.wait(0.5)
elseif getCharacter() ~= charRef then
-- ريسبون: نجهّز السلاح من جديد
charRef = getCharacter()
task.wait(1)
getTool()
elseif state.collectOn and T.collectBusy then
-- أخذ الضبان شغّال ويشيل ضب الحين: ننتظر دورنا
T.farmTarget = nil
task.wait(0.3)
else
local e = T.farmPick()
if not e then
T.farmTarget = nil
idle += 1
if idle % 10 == 1 then notify("الفارم: ما فيه ضب محمّل — أنتظر...") end
task.wait(0.5)
else
idle = 0
T.mg.t = -100
T.farmTarget = e
local result, lastPos = T.wfHunt(e, my, charRef)
if result == "dead" or result == "gone" then
T.farmBlock[e.inst] = os.clock() + 60
T.farmTarget = nil
T.wfLand()
elseif result == "fail" then
T.farmBlock[e.inst] = os.clock() + 25
notify("تخطيت ضب ما قدرت أوصله — أنتقل للي بعده")
elseif result == "timeout" then
T.farmBlock[e.inst] = os.clock() + 10
end
T.farmTarget = nil
task.wait(0.1)
end
end
end
end
function T.farmStart()
if state.farmOn then return end
local hum, hrp = getHumanoid(), getRootPart()
if not hum or not hrp then
notify("الشخصية غير متوفرة", "error")
return
end
if T.navBusy then
notify("التنقل السلس شغّال الآن", "error")
return
end
if T.huntRun then T.huntKill() end
T.farmGoToken = (T.farmGoToken or 0) + 1
T.farmGoBusy = false
-- نلغي أي نزول هادي قديم قبل ما نبدأ
T.landToken = (T.landToken or 0) + 1
if T.landBV then pcall(function() T.landBV:Destroy() end) T.landBV = nil end
T.airKill()
T.farmWalkMode = true
state.farmOn = true
T.farmToken = (T.farmToken or 0) + 1
local my = T.farmToken
task.spawn(function()
local ok, err = pcall(T.walkFarmLoop, my)
if not ok then
warn("[skrob] farm: " .. tostring(err))
notify("تعذّر الفارم", "error")
end
if T.farmToken == my then
state.farmOn = false
T.farmCleanup()
end
refreshAll()
end)
end

section(farmPage, "الانتقال إلى الضب بالسيارة")
do
local GO_OPTIONS = { { key = "all", label = "كل الندرات", noDot = true } }
for _, key in ipairs(RARITY_ORDER) do
table.insert(GO_OPTIONS, {
key = key, label = RARITIES[key].label, color = RARITIES[key].color, rainbow = (key == "rainbow"),
})
end
createMultiDropdown(farmPage, "ندرات الضب المستهدف", GO_OPTIONS, T.goRarities)
end
createButton(farmPage, "{navigate}الانتقال إلى الضب بالسيارة", function() T.farmGo() end)
createButton(farmPage, "{stop}إيقاف الانتقال", function()
T.farmGoStop()
notify("تم إيقاف الانتقال")
end, true)

section(farmPage, "تلفيل اللاعب")
createToggle(farmPage, "تلفيل اللاعب", function() return state.farmOn end, function(v)
if v then T.farmStart() else T.farmStop() end
refreshAll()
end)
createToggle(farmPage, "أخذ الضبان الميتة للسيارة", function() return state.collectOn end, function(v)
if v then T.collectStart() else T.collectStop() end
refreshAll()
end)
createInfo(farmPage, "زر مستقل عن التلفيل: يروح لكل ضب ميت ويشيله وينزله وراء سيارتك. لو شغّلتهم مع بعض يتناوبون (التلفيل يطلق، ولما ما فيه ضب حي ياخذ الميتة)", false)
do
local warnLbl = createInfo(farmPage, "تلفيل أرضي: يجري لأقرب ضب ويطلق عليه بدون توقف لين يموت، يذبحه، ثم ينتقل للي بعده", false)
warnLbl.RichText = true
warnLbl.Text = '<font color="#3CD2FA">تلفيل أرضي: يجري لأقرب ضب ويطلق عليه بدون توقف لين يموت، يذبحه، ثم ينتقل للي بعده</font>'
warnLbl.TextColor3 = Color3.fromRGB(60, 210, 250)
end

section(farmPage, "أزرار الشاشة")
createToggle(farmPage, "زر الفارم على الشاشة", function() return state.farmBtn end, function(v) state.farmBtn = v end)
createToggle(farmPage, "زر الانتقال على الشاشة", function() return state.goBtn end, function(v) state.goBtn = v end)
createToggle(farmPage, "زر الشيل على الشاشة", function() return state.collectBtn end, function(v) state.collectBtn = v end)
end
do
local aimPage = newPage("الايمبوت", "target")
section(aimPage, "الايمبوت")
createToggle(aimPage, "تشغيل الايمبوت", function() return state.aimOn end, function(v)
state.aimOn = v
aimTarget = nil
end)
createToggle(aimPage, "إظهار دائرة الايمبوت", function() return state.fovCircle end,
function(v) state.fovCircle = v end)
createDropdown(aimPage, "نقطة التصويب", {
{ key = "head", label = "الرأس (هيد شوت)", noDot = true },
{ key = "neck", label = "الرقبة", noDot = true },
{ key = "body", label = "الجسم", noDot = true },
}, function() return state.aimPart end, function(k)
state.aimPart = k
aimTarget = nil
end)
createSlider(aimPage, "حجم دائرة الايمبوت", function() return state.aimCircle end,
function(v) state.aimCircle = v end, 20, 1000, 10, function(v) return v .. " px" end)
createSlider(aimPage, "مدى الاستهداف", function() return state.aimRange end,
function(v) state.aimRange = v end, 50, 5000, 50, function(v) return v .. " Studs" end)
createSlider(aimPage, "سرعة التتبع", function() return state.aimSmooth end,
function(v) state.aimSmooth = v end, 5, 100, 5, function(v) return v .. "%" end)
createSlider(aimPage, "رفع التصويب فوق الرأس", function() return state.aimLift end,
function(v) state.aimLift = v end, 0, 10, 1, function(v) return v == 0 and "مطفي" or tostring(v) end)
createToggle(aimPage, "زر الايمبوت على الشاشة", function() return state.aimBtn end,
function(v) state.aimBtn = v end)
section(aimPage, "الرصاص السحري")
createToggle(aimPage, "رصاص سحري (الطلقة توصل للضب)", function() return state.magicOn end, function(v)
state.magicOn = v
if v and not T.installMagic() then
state.magicOn = false
notify("المشغّل ما يدعم الرصاص السحري (يحتاج hookmetamethod)", "force")
end
end)
createSlider(aimPage, "مدى الرصاص السحري", function() return state.magicRange end,
function(v) state.magicRange = v end, 100, 3000, 100, function(v) return v .. " م" end)
end
do
local extrasPage = newPage("الإعدادات", "settings")
local function applyScaleAll()
if isOpen then uiScale.Scale = state.userScale end
clampFrame(window)
end
local function applyBackground()
window.BackgroundTransparency = state.bgTransparency
end
-- ===== اللغة: عربي / English (يترجم نصوص القائمة فقط، أسماء الضبان والعلامات تبقى كما هي) =====
do
local EN = {
["ايم"] = "Aim",
["بحث"] = "Search",
["حفظ"] = "Save",
["الكل"] = "All",
["فارم"] = "Farm",
["إرسال"] = "Send",
["الدعم"] = "Support",
["الشات"] = "Chat",
["العرض"] = "Display",
["القفز"] = "Jump",
["تيربو"] = "Turbo",
["التنقل"] = "Travel",
["الأخبار"] = "News",
["الحالة"] = "Status",
["السرعة"] = "Speed",
["السطوع"] = "Brightness",
["الفارم"] = "Farm",
["اللاعب"] = "Player",
["انتقال"] = "Teleport",
["الأزرار"] = "Buttons",
["الأماكن"] = "Places",
["الإصدار"] = "Version",
["الرادار"] = "Radar",
["السيارة"] = "Car",
["الواجهة"] = "Interface",
["معلومات"] = "Info",
["الإعدادات"] = "Settings",
["ألوان الواجهة"] = "Interface colors",
["الايمبوت"] = "Aimbot",
["المؤثرات"] = "Effects",
["حجم الخط"] = "Font size",
["مات الضب"] = "The dhab died",
["اختر زراً"] = "Pick a button",
["الإشعارات"] = "Notifications",
["المساعدات"] = "Shocks",
["حفظ مكاني"] = "Save my spot",
["قوة القفز"] = "Jump power",
["سرعة المشي"] = "Walk speed",
["قوة القفزة"] = "Jump strength",
["كشف الديرة"] = "Village detection",
["الكشف (ESP)"] = "Detection (ESP)",
["تشغيل القفز"] = "Enable jump",
["تعذّر الصيد"] = "Hunt failed",
["حجم الواجهة"] = "UI size",
["سرعة التتبع"] = "Tracking speed",
["سرعة اللاعب"] = "Player speed",
["كشف أماكن اللاعبين"] = "Player reveal",
["كشف أماكن (أحمر + خلف الجدران)"] = "Reveal players (red, through walls)",
["سرعة الوصول"] = "Arrival speed",
["قفزة عمودية"] = "Vertical jump",
["قوة التيربو"] = "Turbo power",
["مدى الرادار"] = "Radar range",
["أزرار الشاشة"] = "On-screen buttons",
["إزالة الصخور"] = "Remove rocks",
["إزالة الضباب"] = "Remove fog",
["تحديث الحالة"] = "Refresh status",
["تشغيل السرعة"] = "Enable speed",
["تعذّر الفارم"] = "Farm failed",
["تلفيل اللاعب"] = "Player lock-on",
["رادار الضبان"] = "Dhab radar",
["سرعة الطيران"] = "Fly speed",
["قفزة السيارة"] = "Car jump",
["كشف السيارات"] = "Car detection",
["كشف اللاعبين"] = "Player detection",
["مواقع مختارة"] = "Selected locations",
["ميزات اللاعب"] = "Player features",
["أزرار السيارة"] = "Car buttons",
["إزالة الأشجار"] = "Remove trees",
["إزالة التغبيش"] = "Remove blur",
["إزالة العوائق"] = "Remove obstacles",
["الايم: لليسار"] = "Aim: left",
["الايم: لليمين"] = "Aim: right",
["الرصاص السحري"] = "Magic bullet",
["تحسين الإضاءة"] = "Improve lighting",
["تعديل السيارة"] = "Car tweaks",
["قوة المساعدات"] = "Shocks power",
["مدى الاستهداف"] = "Targeting range",
["اختراق الجدران"] = "Noclip (walls)",
["اكتب رسالتك..."] = "Type your message...",
["تشغيل الايمبوت"] = "Enable aimbot",
["تم إيقاف الصيد"] = "Hunt stopped",
["شفافية الخلفية"] = "Background transparency",
["كشف شيخ النفود"] = "Sheikh Al-Nufud detection",
["مشي بدون بنزين"] = "Drive without fuel",
["احداثيات العالم"] = "World coordinates",
["اختر موقع أولاً"] = "Pick a location first",
["الإضاءة المحيطة"] = "Ambient light",
["الايم: رفع لفوق"] = "Aim: up",
["الرؤية والإضاءة"] = "Vision & lighting",
["تم إيقاف التنقل"] = "Travel stopped",
["تم إيقاف الفارم"] = "Farm stopped",
["تمت إعادة الضبط"] = "Reset done",
["جاري التحضير..."] = "Preparing...",
["جلست على الكرسي"] = "Sat on the seat",
["سيارات اللاعبين"] = "Player cars",
["ما انقبل الجلوس"] = "Sitting was not accepted",
["اختر سيارة أولاً"] = "Pick a car first",
["اركب سيارة أولاً"] = "Get in a car first",
["الأماكن المحفوظة"] = "Saved places",
["الايم: نزول لتحت"] = "Aim: down",
["الخطوط (Tracers)"] = "Lines (Tracers)",
["الكشف حسب الندرة"] = "Detect by rarity",
["بدأ الفارم الجوي"] = "Air farm started",
["ما فيه صيد شغّال"] = "No hunt running",
["أقصى سرعة للتيربو"] = "Max turbo speed",
["تشغيل الكشف (ESP)"] = "Enable detection (ESP)",
["تعذّر نقل الكرفان"] = "Could not move caravan",
["تم إيقاف الانتقال"] = "Teleport stopped",
["فشل إرسال الرسالة"] = "Failed to send message",
["ما في سيارة سابقة"] = "No previous car",
["ما فيه تنقل شغّال"] = "No travel running",
["ما لقيت كرسي قريب"] = "No nearby seat found",
["مدى الرصاص السحري"] = "Magic bullet range",
["مقعد السواق مشغول"] = "Driver seat is taken",
["skrob  |  صيد الضبان"] = "skrob  |  Dhab hunting",
["الشخصية غير متوفرة"] = "Character unavailable",
["تعذّر التنقل السلس"] = "Smooth travel failed",
["حجم العلامات + / -"] = "Marker size + / -",
["حجم الكفرات (جديد)"] = "Wheel size (new)",
["حجم دائرة الايمبوت"] = "Aimbot circle size",
["رفع السيارة (جديد)"] = "Car lift (new)",
["علامات فوق الأهداف"] = "Markers above targets",
["وضع التعديل (جديد)"] = "Edit mode (new)",
["تعذّر الانتقال للضب"] = "Could not teleport to dhab",
["تم الانتقال: الديرة"] = "Teleported: Village",
["زر القفز على الشاشة"] = "On-screen jump button",
["سرعة الطيران (1-13)"] = "Fly speed (1-13)",
["إيقاف الانتقال"] = "Stop teleport",
["إظهار دائرة الايمبوت"] = "Show aimbot circle",
["إعادة الدخول للسيارة"] = "Re-enter the car",
["تم إرجاع شكل السيارة"] = "Car look restored",
["تم إيقاف نقل الكرفان"] = "Caravan transport stopped",
["زر الفارم على الشاشة"] = "On-screen farm button",
["طيران السيارة (VFly)"] = "Car flight (VFly)",
["ما لقيت سلاح بحقيبتك"] = "No weapon in your bag",
["مسح الأسماء المعلّمة"] = "Clear marked names",
["اختر مكان محفوظ أولاً"] = "Pick a saved place first",
["رفع التصويب فوق الرأس"] = "Raise aim above the head",
["إعادة ضبط كل الإعدادات"] = "Reset all settings",
["تشغيل الكشف حسب الندرة"] = "Enable rarity detection",
["تنبيه رسبنة شيخ الضبان"] = "Sheikh Al-Nufud spawn alert",
["زر الانتقال على الشاشة"] = "On-screen teleport button",
["زر الايمبوت على الشاشة"] = "On-screen aimbot button",
["ما فيه نقل كرفان شغّال"] = "No caravan transport running",
["نقل الكرفان شغّال الآن"] = "Caravan transport is running",
["البحث شغّال الآن، انتظر"] = "Search is running, please wait",
["التنقل السلس شغّال الآن"] = "Smooth travel is running",
["انتظر ثانية بين الرسائل"] = "Wait a second between messages",
["تعليم الصخرة اللي قدامي"] = "Mark the rock in front of me",
["تم الانتقال: شيخ النفود"] = "Teleported: Sheikh Al-Nufud",
["تم مسح الأسماء المعلّمة"] = "Marked names cleared",
["تمت إعادة أماكن الأزرار"] = "Button positions reset",
["تنبيه رسائل الشات العام"] = "Public chat alerts",
["تنبيه رسائل شات السيرفر"] = "Server chat alerts",
["لازم تركب السيارة أولاً"] = "You must get in a car first",
["التنقل بالكرفان أو القلص"] = "Travel by caravan or pickup",
["تعذّر التنقل لشيخ النفود"] = "Could not travel to Sheikh Al-Nufud",
["تم الجلوس في مقعد السواق"] = "Sat in the driver seat",
["ما فيه ضب محمّل قريب منك"] = "No loaded dhab near you",
["اللي قدامك تضاريس مو شجرة"] = "What is in front of you is terrain, not a tree",
["بدأ الصيد: انتقال للضب..."] = "Hunt started: teleporting to the dhab...",
["ما لقيت الديرة في الخريطة"] = "Village not found on the map",
["التنقل إلى القرية"] = "Travel to the village",
["أوقف الفارم التلقائي أولاً"] = "Stop the auto farm first",
["الانتقال إلى الضب بالسيارة"] = "Teleport to the dhab by car",
["انتهى وقت تحديد زر الإطلاق"] = "Fire button selection timed out",
["تشغيل طيران السيارة (VFly)"] = "Enable car flight (VFly)",
["جعل العوائق غير قابلة للمس"] = "Make obstacles untouchable",
["التنقل إلى شيخ النفود"] = "Travel to Sheikh Al-Nufud",
["ألوان ولمعان السيارة (جديد)"] = "Car colors & shine (new)",
["اضغط على زر أول عشان تعدّله"] = "Tap a button first to edit it",
["الضب يهرب منك، أعد المحاولة"] = "The dhab is running away, try again",
["تم حفظ مكان الضغط كزر إطلاق"] = "Tap position saved as fire button",
["تيربو (Shift أو زر التيربو)"] = "Turbo (Shift or turbo button)",
["جاري البحث عن شيخ النفود..."] = "Searching for Sheikh Al-Nufud...",
["السرعه الموصى بها 32 ما يعلق"] = "Recommended speed 32 (no sticking)",
["رصاص سحري (الطلقة توصل للضب)"] = "Magic bullet (the shot reaches the dhab)",
["قوة التيربو الموصى بها: 1000"] = "Recommended turbo power: 1000",
["إعادة أماكن الأزرار للافتراضي"] = "Reset button positions to default",
["المشغّل ما يدعم الرصاص السحري"] = "Your executor does not support the magic bullet",
["تم حفظ الأزرار وإغلاق التعديل"] = "Buttons saved, edit mode closed",
["ما لقيت مقعد السواق في السيارة"] = "Driver seat not found in the car",
["مشي بدون بنزين (زر للأمام فقط)"] = "Drive without fuel (forward button only)",
["انتقال للموقع المختار"] = "Teleport to the selected location",
["تقوية المساعدات (ثبات بدون نقز)"] = "Stronger shocks (stable, no bouncing)",
["جاري البحث عن شيخ النفود، انتظر"] = "Searching for Sheikh Al-Nufud, please wait",
["ما فيه كرفان/قلص مربوط بالسيارة"] = "No caravan/pickup attached to the car",
["القوة الموصى بها 70 او 65 مايعلق"] = "Recommended power 70 or 65 (no sticking)",
["( اقصى سرعه 600 لـ تجنب المشاكل )"] = "(Max speed 600 to avoid problems)",
["تحريك الأزرار (اسحب أي زر لمكانه)"] = "Move buttons (drag any button into place)",
["الفارم: ما فيه ضب محمّل — أنتظر..."] = "Farm: no loaded dhab — waiting...",
["تخطيت ضب ما انصاب — أنتقل للي بعده"] = "Skipped a dhab that wasn't hit — moving to the next",
["شيخ الضبان رسبن ويمكنك التنقل إليه"] = "Sheikh Al-Nufud has spawned, you can travel to him",
["قيادة السيارة المحددة (مقعد السواق)"] = "Drive the selected car (driver seat)",
["إيقاف التنقل بالكرفان أو القلص"] = "Stop caravan/pickup travel",
["اركب السيارة أولاً عشان تسحب الكرفان"] = "Get in the car first to tow the caravan",
["رادار الجرابيع (كل الأنواع بأسمائها)"] = "Jerboa radar (all types with names)",
["وجّه منتصف الشاشة على الشجرة ثم اضغط"] = "Aim the screen center at the tree, then tap",
["المشغّل ما يدعم إرسال الرسائل (request)"] = "Your executor does not support sending messages (request)",
["ثبات الاتجاه (ما تحوص ولا تلف مع السرعة)"] = "Direction lock (no drifting or spinning at speed)",
["أقصى سرعة للتيربو الموصى بها: 250 (ما يعلق)"] = "Recommended max turbo speed: 250 (no sticking)",
["اختر مكان محفوظ لعرض المسافة والوقت التقريبي"] = "Pick a saved place to see distance and approximate time",
["تعديل الأزرار (فعّل لتحريكها، أطفئ لتثبيتها)"] = "Edit buttons (turn on to move them, off to lock them)",
["خدمة الشات مزدحمة (حد الإرسال)، جرّب بعد شوي"] = "Chat service is busy (rate limit), try again shortly",
["اضغط زر الإطلاق في لعبتك الحين (أغلق القائمة)"] = "Press your game's fire button now (close the menu)",
["الركض خلف الضب — أطلق بنفسك وبيوقف عن الملاحقة"] = "Chasing the dhab — fire yourself and the chase will stop",
["شيخ النفود ما رسبن حالياً — بنبلغك أول ما يرسبن"] = "Sheikh Al-Nufud hasn't spawned — we'll tell you when he does",
["السيرفر ما قبل القرب من هذا الضب — أنتقل للي بعده"] = "The server refused getting close to this dhab — moving to the next",
["المشغّل ما يدعم الرصاص السحري (يحتاج hookmetamethod)"] = "Your executor does not support the magic bullet (needs hookmetamethod)",
["مشغّلك ما يدعم الرصاص السحري، الطلقة ممكن ما توصل للضب"] = "Your executor does not support the magic bullet, the shot may not reach the dhab",
["تلفيل أرضي: يجري لأقرب ضب ويطلق عليه بدون توقف لين يموت، يذبحه، ثم ينتقل للي بعده"] = "Ground lock-on: runs to the nearest dhab, keeps shooting until it dies, skins it, then moves to the next one",
["ما انقبل الجلوس في مقعد السواق (السيارة مقفلة من اللعبة غالبًا)"] = "Sitting in the driver seat was refused (the car is probably locked by the game)",
["اضغط Insert أو Ctrl الأيمن لإظهار/إخفاء القائمة  •  Z ايم  •  X فارم  •  C انتقال"] = "Press Insert or right Ctrl to show/hide the menu  •  Z Aim  •  X Farm  •  C Teleport",
["مستقل"] = "Independent",
["خرافي"] = "Mythical",
["أسطوري"] = "Legendary",
["اسطوري"] = "Legendary",
["فاخر"] = "Premium",
["نادر"] = "Rare",
["مميز"] = "Special",
["ثبات"] = "Stable",
["قفز"] = "Jump",
["وقوف"] = "Brake",
["البوصلات"] = "Compasses",
["شيخ النفود"] = "Sheikh Al-Nufud",
["الضبان"] = "Dhabs",
["اللاعبون"] = "Players",
["السيارات"] = "Cars",
["الديرة"] = "Village",
["رادار شيخ النفود"] = "Sheikh Al-Nufud radar",
["الجرابيع"] = "Jerboas",
["رادار الجرابيع"] = "Jerboa radar",
["كل الأسماء"] = "All names",
["لا أهداف"] = "No targets",
["ثبات\nشغّال"] = "Stable\nON",
["ثبات\nمطفي"] = "Stable\nOFF",
["رفع السيارة: عن طريق المساعدات"] = "Car lift: via shocks",
["رفع السيارة: بالتحليق (لو ما تحركت استخدم تيربو أو مشي بدون بنزين)"] = "Car lift: by hovering (if it doesn't move, use turbo or drive without fuel)",
["وضع التعديل: قائمة صغيرة وشفافة بالزاوية عشان أشوف السيارة"] = "Edit mode: small transparent menu in the corner so I can see the car",
["تغيير لون السيارة"] = "Change car color",
["اللون: أحمر"] = "Color: red",
["اللون: أخضر"] = "Color: green",
["اللون: أزرق"] = "Color: blue",
["ألوان جاهزة"] = "Preset colors",
["تلوين متحرك (قوس قزح)"] = "Animated coloring (rainbow)",
["وميض الألوان (شرطة)"] = "Color flash (police)",
["سرعة التلوين والوميض"] = "Coloring & flash speed",
["لمعان السيارة"] = "Car shine",
["لمعان نابض (يلمع ويخفت)"] = "Pulsing shine (glows and fades)",
["قوة اللمعان"] = "Shine strength",
["خامة السيارة"] = "Car material",
["شفافية الهيكل"] = "Body transparency",
["إضاءة تحت السيارة (بلون السيارة)"] = "Underglow (car color)",
["قوة الإضاءة"] = "Light strength",
["تلوين الكفرات مع السيارة"] = "Color the wheels with the car",
["رفع السيارة"] = "Car lift",
["مستوى الرفع (0 - 5)"] = "Lift level (0 - 5)",
["تغيير حجم الكفرات"] = "Change wheel size",
["عرض الكفر"] = "Wheel width",
["سمك الكفر (حجم الدائرة)"] = "Wheel thickness (circle size)",
["إرجاع السيارة والكفرات للأصل"] = "Restore the car and wheels to original",
["اسم المكان"] = "Place name",
["اكتب اسم المكان"] = "Type the place name",
["ما فيه ضب محمّل بالندرات المحددة"] = "No loaded dhab with the selected rarities",
["انتقال بالسيارة لأقرب ضب..."] = "Teleporting by car to the nearest dhab...",
["انتقال لأقرب ضب..."] = "Teleporting to the nearest dhab...",
["القرية"] = "Village",
["نقرة الفيروز"] = "Turquoise Hollow",
["حزم الياقوت"] = "Ruby Ridge",
["قارة التبر"] = "Gold Mesa",
["ديار العماليق"] = "Giants' Realm",
["وادي النقوش"] = "Valley of Inscriptions",
["بوابة ابو النفود"] = "Abu Al-Nufud Gate",
["خان العقيلات"] = "Khan Al-Aqeilat",
["اختراق بوابة ابو النفود"] = "Abu Al-Nufud Gate breach",
["مرحلة"] = "Stage",
["وصلت للضب — بدأ الإطلاق"] = "Reached the dhab — firing started",
["وصلت للضب — أطلق أنت يدوي"] = "Reached the dhab — fire manually",
["كل الندرات"] = "All rarities",
["الرأس (هيد شوت)"] = "Head (headshot)",
["الرقبة"] = "Neck",
["الجسم"] = "Body",
["الايم شغّال"] = "Aim ON",
["الايم مطفي"] = "Aim OFF",
["اللغة الإنجليزية (English)"] = "English language (turn off for Arabic)"
}
local SUBS = {
{ "وصلت: ", "Arrived: " },
{ "تم حذف: ", "Deleted: " },
{ "تم حفظ: ", "Saved: " },
{ "تم تعليم: ", "Marked: " },
{ "skrob خطأ: ", "skrob error: " },
{ "تعذّر تنفيذ: ", "Could not run: " },
{ "وصل الكرفان: ", "Caravan arrived: " },
{ "تم حفظ زر الإطلاق: ", "Fire button saved: " },
{ "بدأ التنقل السلس إلى: ", "Smooth travel started to: " },
{ "بدأ التنقل بالكرفان/القلص إلى: ", "Caravan/pickup travel started to: " },
{ "جاري البحث عن ", "Searching for " },
{ "اسمها عام (", "Generic name (" },
{ "داخل: ", "Inside: " },
{ "نص: ", "Text: " },
{ "النتيجة: ", "Result: " },
{ " | الحجم ", " | Size " },
{ " | دليل: ", " | Evidence: " },
{ ": متوقف", ": stopped" },
{ ": بانتظار الشخصية", ": waiting for character" },
{ ": لا أهداف بالمدى", ": no targets in range" },
{ "الأقرب", "Nearest" },
{ ") ما قدرت أعلّمها", ") couldn't mark it" },
{ "المسافة للمكان المحدد: ", "Distance to the selected place: " },
{ " م  •  الوقت التقريبي: ", " m  •  Approx. time: " },
{ " ثانية", " s" },
{ " ◄ عند الشيخ", " ◄ at the sheikh" },
{ " راح لشيخ النفود", " went to Sheikh Al-Nufud" },
{ " في الأماكن البعيدة، انتظر قليلاً...", " in far places, wait a moment..." },
{ "أزرار السيارة", "Car buttons" },
{ "إزالة الأشجار", "Remove trees" },
{ "إزالة التغبيش", "Remove blur" },
{ "إزالة العوائق", "Remove obstacles" },
{ "الايم: لليسار", "Aim: left" },
{ "الايم: لليمين", "Aim: right" },
{ "الرصاص السحري", "Magic bullet" },
{ "تحسين الإضاءة", "Improve lighting" },
{ "تعديل السيارة", "Car tweaks" },
{ "قوة المساعدات", "Shocks power" },
{ "مدى الاستهداف", "Targeting range" },
{ "اختراق الجدران", "Noclip (walls)" },
{ "اكتب رسالتك...", "Type your message..." },
{ "تشغيل الايمبوت", "Enable aimbot" },
{ "تم إيقاف الصيد", "Hunt stopped" },
{ "شفافية الخلفية", "Background transparency" },
{ "كشف شيخ النفود", "Sheikh Al-Nufud detection" },
{ "مشي بدون بنزين", "Drive without fuel" },
{ "احداثيات العالم", "World coordinates" },
{ "اختر موقع أولاً", "Pick a location first" },
{ "الإضاءة المحيطة", "Ambient light" },
{ "الايم: رفع لفوق", "Aim: up" },
{ "الرؤية والإضاءة", "Vision & lighting" },
{ "تم إيقاف التنقل", "Travel stopped" },
{ "تم إيقاف الفارم", "Farm stopped" },
{ "تمت إعادة الضبط", "Reset done" },
{ "جاري التحضير...", "Preparing..." },
{ "جلست على الكرسي", "Sat on the seat" },
{ "سيارات اللاعبين", "Player cars" },
{ "ما انقبل الجلوس", "Sitting was not accepted" },
{ "اختر سيارة أولاً", "Pick a car first" },
{ "اركب سيارة أولاً", "Get in a car first" },
{ "الأماكن المحفوظة", "Saved places" },
{ "الايم: نزول لتحت", "Aim: down" },
{ "الكشف حسب الندرة", "Detect by rarity" },
{ "بدأ الفارم الجوي", "Air farm started" },
{ "ما فيه صيد شغّال", "No hunt running" },
{ "أقصى سرعة للتيربو", "Max turbo speed" },
{ "تشغيل الكشف (ESP)", "Enable detection (ESP)" },
{ "تعذّر نقل الكرفان", "Could not move caravan" },
{ "تم إيقاف الانتقال", "Teleport stopped" },
{ "فشل إرسال الرسالة", "Failed to send message" },
{ "ما في سيارة سابقة", "No previous car" },
{ "ما فيه تنقل شغّال", "No travel running" },
{ "ما لقيت كرسي قريب", "No nearby seat found" },
{ "مدى الرصاص السحري", "Magic bullet range" },
{ "مقعد السواق مشغول", "Driver seat is taken" },
{ "skrob  |  صيد الضبان", "skrob  |  Dhab hunting" },
{ "الشخصية غير متوفرة", "Character unavailable" },
{ "تعذّر التنقل السلس", "Smooth travel failed" },
{ "حجم العلامات + / -", "Marker size + / -" },
{ "حجم الكفرات (جديد)", "Wheel size (new)" },
{ "حجم دائرة الايمبوت", "Aimbot circle size" },
{ "رفع السيارة (جديد)", "Car lift (new)" },
{ "علامات فوق الأهداف", "Markers above targets" },
{ "وضع التعديل (جديد)", "Edit mode (new)" },
{ "تعذّر الانتقال للضب", "Could not teleport to dhab" },
{ "تم الانتقال: الديرة", "Teleported: Village" },
{ "زر القفز على الشاشة", "On-screen jump button" },
{ "سرعة الطيران (1-13)", "Fly speed (1-13)" },
{ "إيقاف الانتقال", "Stop teleport" },
{ "إظهار دائرة الايمبوت", "Show aimbot circle" },
{ "إعادة الدخول للسيارة", "Re-enter the car" },
{ "تم إرجاع شكل السيارة", "Car look restored" },
{ "تم إيقاف نقل الكرفان", "Caravan transport stopped" },
{ "زر الفارم على الشاشة", "On-screen farm button" },
{ "طيران السيارة (VFly)", "Car flight (VFly)" },
{ "ما لقيت سلاح بحقيبتك", "No weapon in your bag" },
{ "مسح الأسماء المعلّمة", "Clear marked names" },
{ "اختر مكان محفوظ أولاً", "Pick a saved place first" },
{ "رفع التصويب فوق الرأس", "Raise aim above the head" },
{ "إعادة ضبط كل الإعدادات", "Reset all settings" },
{ "تشغيل الكشف حسب الندرة", "Enable rarity detection" },
{ "تنبيه رسبنة شيخ الضبان", "Sheikh Al-Nufud spawn alert" },
{ "زر الانتقال على الشاشة", "On-screen teleport button" },
{ "زر الايمبوت على الشاشة", "On-screen aimbot button" },
{ "ما فيه نقل كرفان شغّال", "No caravan transport running" },
{ "نقل الكرفان شغّال الآن", "Caravan transport is running" },
{ "البحث شغّال الآن، انتظر", "Search is running, please wait" },
{ "التنقل السلس شغّال الآن", "Smooth travel is running" },
{ "انتظر ثانية بين الرسائل", "Wait a second between messages" },
{ "تعليم الصخرة اللي قدامي", "Mark the rock in front of me" },
{ "تم الانتقال: شيخ النفود", "Teleported: Sheikh Al-Nufud" },
{ "تم مسح الأسماء المعلّمة", "Marked names cleared" },
{ "تمت إعادة أماكن الأزرار", "Button positions reset" },
{ "تنبيه رسائل الشات العام", "Public chat alerts" },
{ "تنبيه رسائل شات السيرفر", "Server chat alerts" },
{ "لازم تركب السيارة أولاً", "You must get in a car first" },
{ "التنقل بالكرفان أو القلص", "Travel by caravan or pickup" },
{ "تعذّر التنقل لشيخ النفود", "Could not travel to Sheikh Al-Nufud" },
{ "تم الجلوس في مقعد السواق", "Sat in the driver seat" },
{ "ما فيه ضب محمّل قريب منك", "No loaded dhab near you" },
{ "اللي قدامك تضاريس مو شجرة", "What is in front of you is terrain, not a tree" },
{ "بدأ الصيد: انتقال للضب...", "Hunt started: teleporting to the dhab..." },
{ "ما لقيت الديرة في الخريطة", "Village not found on the map" },
{ "التنقل إلى القرية", "Travel to the village" },
{ "أوقف الفارم التلقائي أولاً", "Stop the auto farm first" },
{ "الانتقال إلى الضب بالسيارة", "Teleport to the dhab by car" },
{ "انتهى وقت تحديد زر الإطلاق", "Fire button selection timed out" },
{ "تشغيل طيران السيارة (VFly)", "Enable car flight (VFly)" },
{ "جعل العوائق غير قابلة للمس", "Make obstacles untouchable" },
{ "التنقل إلى شيخ النفود", "Travel to Sheikh Al-Nufud" },
{ "ألوان ولمعان السيارة (جديد)", "Car colors & shine (new)" },
{ "اضغط على زر أول عشان تعدّله", "Tap a button first to edit it" },
{ "الضب يهرب منك، أعد المحاولة", "The dhab is running away, try again" },
{ "تم حفظ مكان الضغط كزر إطلاق", "Tap position saved as fire button" },
{ "تيربو (Shift أو زر التيربو)", "Turbo (Shift or turbo button)" },
{ "جاري البحث عن شيخ النفود...", "Searching for Sheikh Al-Nufud..." },
{ "السرعه الموصى بها 32 ما يعلق", "Recommended speed 32 (no sticking)" },
{ "رصاص سحري (الطلقة توصل للضب)", "Magic bullet (the shot reaches the dhab)" },
{ "قوة التيربو الموصى بها: 1000", "Recommended turbo power: 1000" },
{ "إعادة أماكن الأزرار للافتراضي", "Reset button positions to default" },
{ "المشغّل ما يدعم الرصاص السحري", "Your executor does not support the magic bullet" },
{ "تم حفظ الأزرار وإغلاق التعديل", "Buttons saved, edit mode closed" },
{ "ما لقيت مقعد السواق في السيارة", "Driver seat not found in the car" },
{ "مشي بدون بنزين (زر للأمام فقط)", "Drive without fuel (forward button only)" },
{ "انتقال للموقع المختار", "Teleport to the selected location" },
{ "تقوية المساعدات (ثبات بدون نقز)", "Stronger shocks (stable, no bouncing)" },
{ "جاري البحث عن شيخ النفود، انتظر", "Searching for Sheikh Al-Nufud, please wait" },
{ "ما فيه كرفان/قلص مربوط بالسيارة", "No caravan/pickup attached to the car" },
{ "القوة الموصى بها 70 او 65 مايعلق", "Recommended power 70 or 65 (no sticking)" },
{ "( اقصى سرعه 600 لـ تجنب المشاكل )", "(Max speed 600 to avoid problems)" },
{ "تحريك الأزرار (اسحب أي زر لمكانه)", "Move buttons (drag any button into place)" },
{ "الفارم: ما فيه ضب محمّل — أنتظر...", "Farm: no loaded dhab — waiting..." },
{ "تخطيت ضب ما انصاب — أنتقل للي بعده", "Skipped a dhab that wasn't hit — moving to the next" },
{ "شيخ الضبان رسبن ويمكنك التنقل إليه", "Sheikh Al-Nufud has spawned, you can travel to him" },
{ "قيادة السيارة المحددة (مقعد السواق)", "Drive the selected car (driver seat)" },
{ "إيقاف التنقل بالكرفان أو القلص", "Stop caravan/pickup travel" },
{ "اركب السيارة أولاً عشان تسحب الكرفان", "Get in the car first to tow the caravan" },
{ "رادار الجرابيع (كل الأنواع بأسمائها)", "Jerboa radar (all types with names)" },
{ "وجّه منتصف الشاشة على الشجرة ثم اضغط", "Aim the screen center at the tree, then tap" },
{ "المشغّل ما يدعم إرسال الرسائل (request)", "Your executor does not support sending messages (request)" },
{ "ثبات الاتجاه (ما تحوص ولا تلف مع السرعة)", "Direction lock (no drifting or spinning at speed)" },
{ "أقصى سرعة للتيربو الموصى بها: 250 (ما يعلق)", "Recommended max turbo speed: 250 (no sticking)" },
{ "اختر مكان محفوظ لعرض المسافة والوقت التقريبي", "Pick a saved place to see distance and approximate time" },
{ "تعديل الأزرار (فعّل لتحريكها، أطفئ لتثبيتها)", "Edit buttons (turn on to move them, off to lock them)" },
{ "خدمة الشات مزدحمة (حد الإرسال)، جرّب بعد شوي", "Chat service is busy (rate limit), try again shortly" },
{ "اضغط زر الإطلاق في لعبتك الحين (أغلق القائمة)", "Press your game's fire button now (close the menu)" },
{ "الركض خلف الضب — أطلق بنفسك وبيوقف عن الملاحقة", "Chasing the dhab — fire yourself and the chase will stop" },
{ "شيخ النفود ما رسبن حالياً — بنبلغك أول ما يرسبن", "Sheikh Al-Nufud hasn't spawned — we'll tell you when he does" },
{ "السيرفر ما قبل القرب من هذا الضب — أنتقل للي بعده", "The server refused getting close to this dhab — moving to the next" },
{ "المشغّل ما يدعم الرصاص السحري (يحتاج hookmetamethod)", "Your executor does not support the magic bullet (needs hookmetamethod)" },
{ "مشغّلك ما يدعم الرصاص السحري، الطلقة ممكن ما توصل للضب", "Your executor does not support the magic bullet, the shot may not reach the dhab" },
{ "تلفيل أرضي: يجري لأقرب ضب ويطلق عليه بدون توقف لين يموت، يذبحه، ثم ينتقل للي بعده", "Ground lock-on: runs to the nearest dhab, keeps shooting until it dies, skins it, then moves to the next one" },
{ "ما انقبل الجلوس في مقعد السواق (السيارة مقفلة من اللعبة غالبًا)", "Sitting in the driver seat was refused (the car is probably locked by the game)" },
{ "اضغط Insert أو Ctrl الأيمن لإظهار/إخفاء القائمة  •  Z ايم  •  X فارم  •  C انتقال", "Press Insert or right Ctrl to show/hide the menu  •  Z Aim  •  X Farm  •  C Teleport" },
{ "رادار شيخ النفود", "Sheikh Al-Nufud radar" },
{ "رادار الجرابيع", "Jerboa radar" },
{ "رفع السيارة: عن طريق المساعدات", "Car lift: via shocks" },
{ "رفع السيارة: بالتحليق (لو ما تحركت استخدم تيربو أو مشي بدون بنزين)", "Car lift: by hovering (if it doesn't move, use turbo or drive without fuel)" },
{ "وضع التعديل: قائمة صغيرة وشفافة بالزاوية عشان أشوف السيارة", "Edit mode: small transparent menu in the corner so I can see the car" },
{ "تغيير لون السيارة", "Change car color" },
{ "تلوين متحرك (قوس قزح)", "Animated coloring (rainbow)" },
{ "وميض الألوان (شرطة)", "Color flash (police)" },
{ "سرعة التلوين والوميض", "Coloring & flash speed" },
{ "لمعان السيارة", "Car shine" },
{ "لمعان نابض (يلمع ويخفت)", "Pulsing shine (glows and fades)" },
{ "شفافية الهيكل", "Body transparency" },
{ "إضاءة تحت السيارة (بلون السيارة)", "Underglow (car color)" },
{ "تلوين الكفرات مع السيارة", "Color the wheels with the car" },
{ "مستوى الرفع (0 - 5)", "Lift level (0 - 5)" },
{ "تغيير حجم الكفرات", "Change wheel size" },
{ "سمك الكفر (حجم الدائرة)", "Wheel thickness (circle size)" },
{ "إرجاع السيارة والكفرات للأصل", "Restore the car and wheels to original" },
{ "اكتب اسم المكان", "Type the place name" },
{ "ما فيه ضب محمّل بالندرات المحددة", "No loaded dhab with the selected rarities" },
{ "انتقال بالسيارة لأقرب ضب...", "Teleporting by car to the nearest dhab..." },
{ "انتقال لأقرب ضب...", "Teleporting to the nearest dhab..." },
{ "ديار العماليق", "Giants' Realm" },
{ "بوابة ابو النفود", "Abu Al-Nufud Gate" },
{ "اختراق بوابة ابو النفود", "Abu Al-Nufud Gate breach" },
{ "وصلت للضب — بدأ الإطلاق", "Reached the dhab — firing started" },
{ "وصلت للضب — أطلق أنت يدوي", "Reached the dhab — fire manually" },
{ "الرأس (هيد شوت)", "Head (headshot)" },
{ "اللغة الإنجليزية (English)", "English language (turn off for Arabic)" }
}
local RULES = {
{ "^مكان (%d+)$", "Place %1" },
{ "(%d) م/ث", "%1 m/s" },
{ "(%d) كم/س", "%1 km/h" },
{ "(%d) م$", "%1 m" },
{ "(%d) ث$", "%1 s" },
{ "(%d) سرعة$", "%1 speed" }
}
table.sort(SUBS, function(a, b) return #a[1] > #b[1] end)
local function exactTr(str)
local e = EN[str]
if e then return e end
local noTag = string.gsub(str, "^{%w+}", "")
if noTag ~= str then
e = EN[noTag]
if e then return e end
end
local t = string.match(str, "^%s*(.-)%s*$")
if t and t ~= str then
e = EN[t]
if e then return e end
end
return nil
end
function T.trEn(str)
if type(str) ~= "string" or str == "" or not string.find(str, "[\216-\219]") then return str end
local e = exactTr(str)
if e then return e end
local out = str
if string.find(out, "<", 1, true) then
out = string.gsub(out, ">([^<]+)<", function(inner) return ">" .. (exactTr(inner) or inner) .. "<" end)
end
for _, pr in ipairs(SUBS) do
local a, b = string.find(out, pr[1], 1, true)
if a then out = string.sub(out, 1, a - 1) .. pr[2] .. string.sub(out, b + 1) end
end
for _, r in ipairs(RULES) do out = string.gsub(out, r[1], r[2]) end
return out
end
local hooked = setmetatable({}, { __mode = "k" })
local function refresh(inst, prop)
local attrSet, attrAr = "skrobSet_" .. prop, "skrobAr_" .. prop
local cur = inst[prop]
if inst:GetAttribute(attrSet) == cur then return end
if state.langEn then
local tr = T.trEn(cur)
if tr ~= cur then
inst:SetAttribute(attrAr, cur)
inst:SetAttribute(attrSet, tr)
inst[prop] = tr
else
inst:SetAttribute(attrAr, nil)
inst:SetAttribute(attrSet, nil)
end
end
end
local function revert(inst, prop)
local ar = inst:GetAttribute("skrobAr_" .. prop)
if ar ~= nil then
inst:SetAttribute("skrobSet_" .. prop, nil)
inst:SetAttribute("skrobAr_" .. prop, nil)
inst[prop] = ar
end
end
local function textProp(inst)
if inst:IsA("TextBox") then return "PlaceholderText" end
if inst:IsA("TextLabel") or inst:IsA("TextButton") then return "Text" end
return nil
end
local function hook(inst)
local prop = textProp(inst)
if not prop then return end
if not hooked[inst] then
if inst:IsDescendantOf(markerFolder) then return end
hooked[inst] = true
inst:GetPropertyChangedSignal(prop):Connect(function()
if state.langEn then refresh(inst, prop) end
end)
end
if state.langEn then refresh(inst, prop) end
end
function T.applyLang()
for _, root in ipairs({ gui, toastGui }) do
for _, d in ipairs(root:GetDescendants()) do
if state.langEn then
hook(d)
else
local prop = textProp(d)
if prop then revert(d, prop) end
end
end
end
end
for _, root in ipairs({ gui, toastGui }) do
track(root.DescendantAdded:Connect(function(d) task.defer(hook, d) end))
end
task.delay(2, function() if state.langEn then T.applyLang() end end)
end
section(extrasPage, "الرؤية والإضاءة")
createToggle(extrasPage, "إزالة الضباب", function() return state.fogOn end,
function(v) state.fogOn = v; applyVision() end)
createToggle(extrasPage, "تحسين الإضاءة", function() return state.visOn end,
function(v) state.visOn = v; applyVision() end)
createSlider(extrasPage, "السطوع", function() return state.brightness end,
function(v) state.brightness = v; applyVision() end, 0, 5, 0.25, function(v) return string.format("%.2f", v) end)
createSlider(extrasPage, "الإضاءة المحيطة", function() return state.ambientBoost end,
function(v) state.ambientBoost = v; applyVision() end, 0, 100, 5, function(v) return v .. "%" end)
createToggle(extrasPage, "إزالة التغبيش", function() return state.clearBlur end,
function(v) state.clearBlur = v; applyVision() end)
section(extrasPage, "إزالة العوائق")
createToggle(extrasPage, "إزالة الأشجار", function() return state.hideTrees end,
function(v) state.hideTrees = v; applyNature() end)
createToggle(extrasPage, "إزالة الصخور", function() return state.hideRocks end,
function(v) state.hideRocks = v; applyNature() end)
createButton(extrasPage, "تعليم الصخرة اللي قدامي", function() T.natureLearnAim("rocks") end)
createButton(extrasPage, "مسح الأسماء المعلّمة", function()
T.natureLearn = { trees = {}, rocks = {} }
T.natureRecheck()
notify("تم مسح الأسماء المعلّمة")
end, true)
section(extrasPage, "الواجهة")
createToggle(extrasPage, "المؤثرات", function() return state.effects end, function(v) state.effects = v end)
createToggle(extrasPage, "الإشعارات", function() return state.notifications end, function(v) state.notifications = v end)
createToggle(extrasPage, "اللغة الإنجليزية (English)", function() return state.langEn end, function(v)
state.langEn = v
T.applyLang()
end)
createSlider(extrasPage, "حجم الواجهة", function() return state.userScale end,
function(v) state.userScale = v; applyScaleAll() end, 0.7, 1.3, 0.05,
function(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end)
createSlider(extrasPage, "شفافية الخلفية", function() return state.bgTransparency end,
function(v) state.bgTransparency = v; applyBackground() end, 0, 0.6, 0.05,
function(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end)
-- ===== ألوان الواجهة =====
T.THEMES = {
{ key = "navy", name = "كحلي غامق (الأصلي)", Bg = {8, 14, 34}, BgMid = {13, 24, 54}, Panel = {11, 19, 44}, Row = {20, 32, 66}, RowSel = {32, 54, 108}, Line = {50, 74, 128}, Accent = {66, 156, 255}, Cyan = {84, 214, 255} },
{ key = "skyish", name = "أزرق فاتح شوي", Bg = {12, 30, 64}, BgMid = {18, 46, 94}, Panel = {15, 37, 78}, Row = {26, 58, 112}, RowSel = {42, 84, 152}, Line = {72, 114, 182}, Accent = {84, 172, 255}, Cyan = {116, 228, 255} },
{ key = "lightnavy", name = "كحلي فاتح", Bg = {20, 30, 62}, BgMid = {30, 44, 86}, Panel = {25, 37, 76}, Row = {40, 56, 106}, RowSel = {56, 78, 142}, Line = {86, 108, 166}, Accent = {98, 152, 242}, Cyan = {132, 202, 255} },
{ key = "blend", name = "مدموج كحلي وأزرق", Bg = {8, 16, 46}, BgMid = {16, 46, 112}, Panel = {10, 26, 72}, Row = {18, 44, 100}, RowSel = {28, 72, 160}, Line = {50, 100, 190}, Accent = {52, 142, 255}, Cyan = {72, 202, 255} },
{ key = "teal", name = "سماوي غامق", Bg = {4, 24, 34}, BgMid = {8, 48, 62}, Panel = {6, 34, 46}, Row = {12, 52, 68}, RowSel = {18, 84, 104}, Line = {34, 112, 132}, Accent = {20, 172, 202}, Cyan = {84, 232, 242} },
{ key = "purplepink", name = "بنفسجي غامق على وردي", Bg = {26, 8, 44}, BgMid = {98, 26, 102}, Panel = {32, 12, 56}, Row = {50, 20, 84}, RowSel = {82, 34, 126}, Line = {124, 62, 164}, Accent = {192, 92, 242}, Cyan = {255, 124, 204} },
{ key = "indigo", name = "بنفسجي غامق", Bg = {18, 10, 44}, BgMid = {32, 18, 78}, Panel = {22, 14, 58}, Row = {36, 24, 88}, RowSel = {58, 40, 134}, Line = {94, 74, 172}, Accent = {132, 112, 255}, Cyan = {172, 162, 255} },
{ key = "emerald", name = "زمردي غامق", Bg = {6, 26, 22}, BgMid = {10, 50, 42}, Panel = {8, 36, 31}, Row = {14, 56, 48}, RowSel = {22, 88, 72}, Line = {40, 122, 102}, Accent = {40, 202, 152}, Cyan = {112, 242, 202} },
}
T.THEME_KEYS = { "Bg", "BgMid", "Panel", "Row", "RowSel", "Line", "Accent", "Cyan" }
function T.themeDef(key)
for _, t in ipairs(T.THEMES) do
if t.key == key then return t end
end
return T.THEMES[1]
end
function T.colKey(c)
return math.floor(c.R * 255 + 0.5) .. "," .. math.floor(c.G * 255 + 0.5) .. "," .. math.floor(c.B * 255 + 0.5)
end
-- يبدّل ألوان الثيم القديم بالجديد في كل عناصر الواجهة (بالقيمة)، ويحدّث THEME للعناصر القادمة
function T.applyTheme(key)
local def = T.themeDef(key)
local map = {}
local changed = false
for _, k in ipairs(T.THEME_KEYS) do
local n = def[k]
local new = Color3.fromRGB(n[1], n[2], n[3])
local old = THEME[k]
if T.colKey(old) ~= T.colKey(new) then
map[T.colKey(old)] = new
changed = true
end
THEME[k] = new
end
state.uiTheme = def.key
if not changed then return end
local function mp(c)
return map[T.colKey(c)]
end
local count = 0
for _, root in ipairs({ gui, toastGui }) do
for _, d in ipairs(root:GetDescendants()) do
count += 1
if count % 800 == 0 then task.wait() end
if d:GetAttribute("skrobNoTheme") == nil and not d:IsDescendantOf(markerFolder) and not (T.combatRoot and d:IsDescendantOf(T.combatRoot)) then
if d:IsA("GuiObject") then
local n = mp(d.BackgroundColor3)
if n then d.BackgroundColor3 = n end
if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
local n2 = mp(d.TextColor3)
if n2 then d.TextColor3 = n2 end
elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
local n3 = mp(d.ImageColor3)
if n3 then d.ImageColor3 = n3 end
elseif d:IsA("ScrollingFrame") then
local n4 = mp(d.ScrollBarImageColor3)
if n4 then d.ScrollBarImageColor3 = n4 end
end
elseif d:IsA("UIStroke") then
local n = mp(d.Color)
if n then d.Color = n end
elseif d:IsA("UIGradient") then
local kps, any = {}, false
for _, kp in ipairs(d.Color.Keypoints) do
local n = mp(kp.Value)
if n then any = true end
kps[#kps + 1] = ColorSequenceKeypoint.new(kp.Time, n or kp.Value)
end
if any then d.Color = ColorSequence.new(kps) end
end
end
end
end
end
section(extrasPage, "ألوان الواجهة")
do
local panel = make("Frame", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
LayoutOrder = nextOrder(), Visible = false,
}, extrasPage)
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, panel)
local checks = {}
for i, t in ipairs(T.THEMES) do
local sw = make("TextButton", {
Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = Color3.fromRGB(t.Bg[1], t.Bg[2], t.Bg[3]), Text = "",
AutoButtonColor = false, LayoutOrder = i,
}, panel)
sw:SetAttribute("skrobNoTheme", true)
addCorner(sw, 12)
local st = addStroke(sw, Color3.fromRGB(t.Accent[1], t.Accent[2], t.Accent[3]), 1.5, 0.2)
st:SetAttribute("skrobNoTheme", true)
local gr = addGradient(sw, Color3.fromRGB(t.Bg[1], t.Bg[2], t.Bg[3]), Color3.fromRGB(t.BgMid[1], t.BgMid[2], t.BgMid[3]), 0)
gr:SetAttribute("skrobNoTheme", true)
local dot = make("Frame", {
AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(18, 18),
BackgroundColor3 = Color3.fromRGB(t.Cyan[1], t.Cyan[2], t.Cyan[3]),
}, sw)
dot:SetAttribute("skrobNoTheme", true)
addCorner(dot, 9)
local dot2 = make("Frame", {
AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 34, 0.5, 0), Size = UDim2.fromOffset(18, 18),
BackgroundColor3 = Color3.fromRGB(t.Accent[1], t.Accent[2], t.Accent[3]),
}, sw)
dot2:SetAttribute("skrobNoTheme", true)
addCorner(dot2, 9)
local lb = make("TextLabel", {
Position = UDim2.fromOffset(62, 0), Size = UDim2.new(1, -110, 1, 0), BackgroundTransparency = 1, Text = t.name,
TextColor3 = Color3.new(1, 1, 1), TextSize = 17, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
}, sw)
lb:SetAttribute("skrobNoTheme", true)
local ck = T.icon("check", sw, 22, Color3.new(1, 1, 1))
ck:SetAttribute("skrobNoTheme", true)
for _, d in ipairs(ck:GetDescendants()) do d:SetAttribute("skrobNoTheme", true) end
ck.AnchorPoint = Vector2.new(1, 0.5)
ck.Position = UDim2.new(1, -12, 0.5, 0)
checks[t.key] = ck
sw.Activated:Connect(function()
safe("لون الواجهة", T.applyTheme, t.key)
refreshAll()
notify("تم تغيير لون الواجهة")
end)
end
table.insert(refreshers, function()
for k, ck in pairs(checks) do ck.Visible = (state.uiTheme == k) end
end)
local btn = createButton(extrasPage, "{widgets}ألوان الواجهة (اضغط لعرض الألوان)", function() panel.Visible = not panel.Visible end)
panel.LayoutOrder = nextOrder()
end
section(extrasPage, "الأزرار")
createToggle(extrasPage, "تعديل الأزرار (فعّل لتحريكها، أطفئ لتثبيتها)", function() return state.padEdit end,
function(v) state.padEdit = v end)
createButton(extrasPage, "إعادة أماكن الأزرار للافتراضي", function()
for k, v in pairs(DEFAULTS) do
if string.match(k, "^pad%u%a*[XY]$") or string.match(k, "^padScale") or string.match(k, "^padAlpha") then state[k] = v end
end
pcall(padsReset)
pcall(T.padApplyAll)
notify("تمت إعادة أماكن الأزرار")
end)
local function resetSettings()
for k, v in pairs(DEFAULTS) do state[k] = v end
for _, radar in ipairs(radars) do
clearRadar(radar)
resetRadarState(radar)
end
aimTarget = nil
ghostRestore(true)
carFlags.up, carFlags.down, carFlags.nitro, carFlags.fwd, carFlags.back, carFlags.drive, carFlags.brake = false, false, false, false, false, false, false
scanState.t = -100
applyMovement(); applyVision(); applyNature(); applyScaleAll(); applyBackground(); applyHudSize(); pcall(padsReset)
setRadar(dhabRadar, true)
refreshAll()
notify("تمت إعادة الضبط")
end
createButton(extrasPage, "إعادة ضبط كل الإعدادات", resetSettings, true)
end
local refreshStatus
do
local infoPage = newPage("معلومات", "info")
local statusLabel, featuresLabel
section(infoPage, "الإصدار")
createInfo(infoPage, "skrob  v" .. VERSION, true)
section(infoPage, "الحالة")
statusLabel = createInfo(infoPage, "", false)
section(infoPage, "الدعم")
featuresLabel = createInfo(infoPage, "", false)
createButton(infoPage, "تحديث الحالة", function() refreshStatus() end)
refreshStatus = function()
local hum = getHumanoid()
local dhab = #CollectionService:GetTagged(CONFIG.DhabTag) + #scanState.list
statusLabel.Text = table.concat({
"الشخصية: " .. (getCharacter() and "متوفرة" or "غير متوفرة"),
"الضبان: " .. dhab .. "  |  اللاعبون: " .. math.max(#Players:GetPlayers() - 1, 0),
"السيارة: " .. ((hum and hum.SeatPart) and "راكب" or "غير راكب"),
}, "\n")
featuresLabel.Text = table.concat({
"السرعة والقفز: " .. (hum and "مدعومة" or "بانتظار الشخصية"),
"رادار الضبان: " .. (dhab > 0 and "جاهز" or "بدون بيانات"),
}, "\n")
end
end
do
local origSpring = setmetatable({}, { __mode = "k" })
local origPhys = setmetatable({}, { __mode = "k" })
local lastCar, lastSig = nil, ""
local upLocal = setmetatable({}, { __mode = "k" })
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function restoreCar()
for c, o in pairs(origSpring) do
if c.Parent then pcall(function() c.Stiffness = o.s; c.Damping = o.d end) end
origSpring[c] = nil
end
for p, o in pairs(origPhys) do
if p.Parent then pcall(function() p.CustomPhysicalProperties = o.v end) end
origPhys[p] = nil
end
end
local function applyCar(car, root)
if not state.suspOn then return end
for _, d in ipairs(car:GetDescendants()) do
if d:IsA("SpringConstraint") then
if not origSpring[d] then origSpring[d] = { s = d.Stiffness, d = d.Damping } end
local o = origSpring[d]
local pw = state.suspPower / 100
d.Stiffness = o.s * (1 + 1.5 * pw)
d.Damping = math.max(o.d * (1 + 3 * pw), o.s * 0.15 * pw)
end
end
end
local function carTop(seat)
local m = seat:FindFirstAncestorOfClass("Model")
while m and m.Parent and m.Parent:IsA("Model") do m = m.Parent end
return m
end
track(RunService.Heartbeat:Connect(function(dt)
if T.navBusy then return end
if not (state.suspOn or state.flipOn) then
if lastCar then restoreCar(); lastCar = nil; lastSig = "" end
return
end
local seat, root = getCar()
if not seat then return end
local car = carTop(seat)
local sig = tostring(state.suspOn) .. tostring(state.flipOn) .. tostring(state.suspPower)
if car and (car ~= lastCar or sig ~= lastSig) then
restoreCar()
lastCar, lastSig = car, sig
safe("المساعدات", applyCar, car, root)
rayParams.FilterDescendantsInstances = { car, getCharacter() }
end
if state.flyOn then return end
local cf = seat.CFrame
local av = root.AssemblyAngularVelocity
local kicking = os.clock() <= (T.kickUntil or 0)
if state.flipOn and not kicking then
local hit = workspace:Raycast(root.Position, Vector3.new(0, -20, 0), rayParams)
local grounded = hit and hit.Distance < 6
if car and not upLocal[car] and grounded then
upLocal[car] = cf:VectorToObjectSpace(Vector3.yAxis)
end
local ul = car and upLocal[car]
if ul then
local normal = Vector3.yAxis
if hit then normal = (hit.Normal * 0.5 + Vector3.yAxis * 0.5).Unit end
local u = cf:VectorToWorldSpace(ul)
local dotv = math.clamp(u:Dot(normal), -1, 1)
local tilt = math.acos(dotv)
if tilt > 0.25 then
local axis = u:Cross(normal)
if axis.Magnitude < 0.2 then axis = cf.LookVector end
local strength = math.min((tilt - 0.25) * 8, 10)
root.AssemblyAngularVelocity = av + axis.Unit * strength * math.min(1, dt * 30)
end
end
if (not hit) or hit.Distance > 5 then
root:ApplyImpulse(Vector3.new(0, -1, 0) * root.AssemblyMass * 45 * dt)
end
elseif state.suspOn and not kicking then
local lav = cf:VectorToObjectSpace(av)
local k = math.clamp(1 - dt * 10 * (state.suspPower / 100), 0, 1)
local steer = 0
if seat:IsA("VehicleSeat") then steer = math.abs(seat.SteerFloat) end
local hum = getHumanoid()
if hum then steer = math.max(steer, math.abs(hum.MoveDirection:Dot(cf.RightVector))) end
local ky = steer > 0.1 and 1 or math.clamp(1 - dt * 12, 0, 1)
root.AssemblyAngularVelocity = cf:VectorToWorldSpace(Vector3.new(lav.X * k, lav.Y * ky, lav.Z * k))
end
if not kicking and not (state.nitroOn and carFlags.nitro) then
local cap = state.flipOn and 8 or 14
local v = root.AssemblyLinearVelocity
if v.Y > cap then
root.AssemblyLinearVelocity = Vector3.new(v.X, cap, v.Z)
end
end
end))
end
do
local lockYaw = nil
track(RunService.Heartbeat:Connect(function(dt)
if not state.stableOn or state.flyOn or carFlags.drive or T.navBusy then
lockYaw = nil
return
end
local seat, root = getCar()
if not seat then lockYaw = nil return end
local cf = seat.CFrame
local f = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
if f.Magnitude < 0.1 then return end
f = f.Unit
local steer = 0
if seat:IsA("VehicleSeat") then steer = math.abs(seat.SteerFloat) end
local hum = getHumanoid()
if hum then steer = math.max(steer, math.abs(hum.MoveDirection:Dot(cf.RightVector))) end
local speed = root.AssemblyLinearVelocity.Magnitude
if steer > 0.15 or speed < 4 then
lockYaw = f
return
end
if not lockYaw then lockYaw = f return end
local ang = math.atan2(f:Cross(lockYaw).Y, f:Dot(lockYaw))
local av = root.AssemblyAngularVelocity
root.AssemblyAngularVelocity = Vector3.new(av.X, math.clamp(ang * 8, -3, 3), av.Z)
end))
end
do
local aimButton = make("TextButton", {
Size = UDim2.fromOffset(62, 62), AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(state.padAimX, state.padAimY),
BackgroundColor3 = THEME.Off, AutoButtonColor = false, Active = true,
Text = "ايم", TextSize = 16, Font = FONT, TextColor3 = THEME.Text, ZIndex = 3900, Visible = false,
}, gui)
addCorner(aimButton, 31)
addStroke(aimButton, Color3.new(1, 1, 1), 1.5, 0.3)
T.regPad("Aim", aimButton)
local startPos
local aimDragging = false
makeDragger(aimButton, function()
startPos = aimButton.Position
aimDragging = state.padEdit
end, function(d)
if state.padEdit and startPos then
local sz = gui.AbsoluteSize
if sz.X > 0 and sz.Y > 0 then
aimButton.Position = UDim2.fromScale(math.clamp(startPos.X.Scale + d.X / sz.X, 0.04, 0.96),
math.clamp(startPos.Y.Scale + d.Y / sz.Y, 0.06, 0.94))
end
end
end, function(moved)
if state.padEdit then
state.padAimX = aimButton.Position.X.Scale
state.padAimY = aimButton.Position.Y.Scale
else
if not moved then
state.aimOn = not state.aimOn
aimTarget = nil
end
end
aimDragging = false
end)
track(RunService.Heartbeat:Connect(function()
aimButton.Visible = (state.aimBtn or state.padEdit) and not T.menuOpen
if not aimDragging then
aimButton.Position = UDim2.fromScale(state.padAimX, state.padAimY)
end
if state.aimBtn or state.padEdit then
aimButton.BackgroundColor3 = state.aimOn and THEME.On or THEME.Off
local t = state.aimOn and "ايم\nشغّال" or "ايم\nمطفي"
if aimButton.Text ~= t then aimButton.Text = t end
end
end))
end
do
T.hb = make("TextButton", {
Size = UDim2.fromOffset(62, 62), AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(state.padFarmX, state.padFarmY),
BackgroundColor3 = THEME.Off, AutoButtonColor = false, Active = true,
Text = "فارم", TextSize = 16, Font = FONT, TextColor3 = THEME.Text, ZIndex = 3900, Visible = false,
}, gui)
addCorner(T.hb, 31)
addStroke(T.hb, Color3.new(1, 1, 1), 1.5, 0.3)
T.regPad("Farm", T.hb)
T.hbDrag = false
local startPos
makeDragger(T.hb, function()
startPos = T.hb.Position
T.hbDrag = state.padEdit
end, function(d)
if state.padEdit and startPos then
local sz = gui.AbsoluteSize
if sz.X > 0 and sz.Y > 0 then
T.hb.Position = UDim2.fromScale(math.clamp(startPos.X.Scale + d.X / sz.X, 0.04, 0.96),
math.clamp(startPos.Y.Scale + d.Y / sz.Y, 0.06, 0.94))
end
end
end, function(moved)
if state.padEdit then
state.padFarmX = T.hb.Position.X.Scale
state.padFarmY = T.hb.Position.Y.Scale
elseif not moved then
if state.farmOn then T.farmStop() else T.farmStart() end
refreshAll()
end
T.hbDrag = false
end)
track(RunService.Heartbeat:Connect(function()
T.hb.Visible = (state.farmBtn or state.padEdit) and not T.menuOpen
if not T.hbDrag then T.hb.Position = UDim2.fromScale(state.padFarmX, state.padFarmY) end
if T.hb.Visible then
T.hb.BackgroundColor3 = state.farmOn and THEME.On or THEME.Off
local t = state.farmOn and "فارم\nشغّال" or "فارم\nمطفي"
if T.hb.Text ~= t then T.hb.Text = t end
end
end))
end
do
T.cb = make("TextButton", {
Size = UDim2.fromOffset(62, 62), AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(state.padCarryX, state.padCarryY),
BackgroundColor3 = THEME.Off, AutoButtonColor = false, Active = true,
Text = "شيل", TextSize = 16, Font = FONT, TextColor3 = THEME.Text, ZIndex = 3900, Visible = false,
}, gui)
addCorner(T.cb, 31)
addStroke(T.cb, Color3.new(1, 1, 1), 1.5, 0.3)
T.regPad("Carry", T.cb)
T.cbDrag = false
local startPos
makeDragger(T.cb, function()
startPos = T.cb.Position
T.cbDrag = state.padEdit
end, function(d)
if state.padEdit and startPos then
local sz = gui.AbsoluteSize
if sz.X > 0 and sz.Y > 0 then
T.cb.Position = UDim2.fromScale(math.clamp(startPos.X.Scale + d.X / sz.X, 0.04, 0.96),
math.clamp(startPos.Y.Scale + d.Y / sz.Y, 0.06, 0.94))
end
end
end, function(moved)
if state.padEdit then
state.padCarryX = T.cb.Position.X.Scale
state.padCarryY = T.cb.Position.Y.Scale
elseif not moved then
if state.collectOn then T.collectStop() else T.collectStart() end
refreshAll()
end
T.cbDrag = false
end)
track(RunService.Heartbeat:Connect(function()
T.cb.Visible = (state.collectBtn or state.padEdit) and not T.menuOpen
if not T.cbDrag then T.cb.Position = UDim2.fromScale(state.padCarryX, state.padCarryY) end
if T.cb.Visible then
T.cb.BackgroundColor3 = state.collectOn and THEME.On or THEME.Off
local t = state.collectOn and "شيل\nشغّال" or "شيل\nمطفي"
if T.cb.Text ~= t then T.cb.Text = t end
end
end))
end
do
T.gb = make("TextButton", {
Size = UDim2.fromOffset(62, 62), AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(state.padGoX, state.padGoY),
BackgroundColor3 = THEME.Off, AutoButtonColor = false, Active = true,
Text = "انتقال", TextSize = 16, Font = FONT, TextColor3 = THEME.Text, ZIndex = 3900, Visible = false,
}, gui)
addCorner(T.gb, 31)
addStroke(T.gb, Color3.new(1, 1, 1), 1.5, 0.3)
T.regPad("Go", T.gb)
T.gbDrag = false
local startPos
makeDragger(T.gb, function()
startPos = T.gb.Position
T.gbDrag = state.padEdit
end, function(d)
if state.padEdit and startPos then
local sz = gui.AbsoluteSize
if sz.X > 0 and sz.Y > 0 then
T.gb.Position = UDim2.fromScale(math.clamp(startPos.X.Scale + d.X / sz.X, 0.04, 0.96),
math.clamp(startPos.Y.Scale + d.Y / sz.Y, 0.06, 0.94))
end
end
end, function(moved)
if state.padEdit then
state.padGoX = T.gb.Position.X.Scale
state.padGoY = T.gb.Position.Y.Scale
elseif not moved then
T.farmGo()
end
T.gbDrag = false
end)
track(RunService.Heartbeat:Connect(function()
T.gb.Visible = (state.goBtn or state.padEdit) and not T.menuOpen
if not T.gbDrag then T.gb.Position = UDim2.fromScale(state.padGoX, state.padGoY) end
if T.gb.Visible then
T.gb.BackgroundColor3 = T.farmGoBusy and THEME.On or THEME.Off
local t = T.farmGoBusy and "انتقال\nجاري" or "انتقال\nللضب"
if T.gb.Text ~= t then T.gb.Text = t end
end
end))
end
-- ===== البوصلات: الديرة وشيخ النفود (صغيرة بأعلى الشاشة، جنب بعض بدون تداخل) =====
do
T.vcRow = make("Frame", {
Name = "Compasses", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(state.padCompassX, state.padCompassY),
Size = UDim2.fromOffset(240, 64), BackgroundTransparency = 1, ZIndex = 3600,
}, gui)
make("UIListLayout", {
FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
VerticalAlignment = Enum.VerticalAlignment.Top, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
}, T.vcRow)
local function newCompass(order, accent, name)
local c = {}
c.frame = make("Frame", {
Name = name, Size = UDim2.fromOffset(60, 64), BackgroundTransparency = 1, Visible = false,
LayoutOrder = order, ZIndex = 3600,
}, T.vcRow)
local disc = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(42, 42),
BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.2, ZIndex = 3600,
}, c.frame)
addCorner(disc, 21)
addStroke(disc, accent, 1.5, 0.15)
c.arrow = T.icon("navigate", disc, 28, THEME.Text, accent)
c.arrow.AnchorPoint = Vector2.new(0.5, 0.5)
c.arrow.Position = UDim2.fromScale(0.5, 0.5)
for _, d in ipairs(c.arrow:GetDescendants()) do
if d:IsA("GuiObject") then d.ZIndex = 3602 end
end
c.label = make("TextLabel", {
Position = UDim2.fromOffset(0, 45), Size = UDim2.fromOffset(60, 17), BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.2,
Text = name, TextColor3 = THEME.Text, TextSize = 11, Font = FONT, ZIndex = 3600,
}, c.frame)
addCorner(c.label, 6)
c.acc, c.pos = 0, nil
return c
end
-- يحدّث بوصلة: radar مفعّل، getPos يرجع أقرب موقع (أو nil)، saved موقع محفوظ احتياطي
local function stepCompass(c, dt, enabled, getPos, saved, title, hideIfMissing)
local myRoot = getRootPart()
local edit = state.padEdit and not T.menuOpen
local show = (enabled or edit) and not T.menuOpen
if show then
c.acc += dt
if c.acc >= 0.5 or c.first == nil then
c.acc, c.first = 0, true
local found = myRoot and getPos(myRoot.Position) or nil
c.found = found ~= nil
c.pos = found or (saved and saved()) or nil
end
if hideIfMissing and not c.found and not edit then show = false end
end
if c.frame.Visible ~= show then c.frame.Visible = show end
if not show then
c.first = nil
return
end
local cam = workspace.CurrentCamera
if not myRoot or not cam or not c.pos then
c.arrow.Visible = false
c.label.Text = title
return
end
c.arrow.Visible = true
local look = cam.CFrame.LookVector
local fwd = Vector3.new(look.X, 0, look.Z)
if fwd.Magnitude < 1e-3 then return end
fwd = fwd.Unit
local d = Vector3.new(c.pos.X - myRoot.Position.X, 0, c.pos.Z - myRoot.Position.Z)
if d.Magnitude > 1 then
c.arrow.Rotation = math.deg(math.atan2(d:Dot(fwd:Cross(Vector3.yAxis)), d:Dot(fwd)))
end
c.label.Text = title .. " " .. math.floor(d.Magnitude + 0.5)
end
local function nearestPos(getList)
return function(from)
local okc, list = pcall(getList)
if not okc or not list then return nil end
local best, bd
for _, e in ipairs(list) do
if e.root and e.root.Parent then
local dd = (e.root.Position - from).Magnitude
if not bd or dd < bd then best, bd = e.root.Position, dd end
end
end
return best
end
end
T.vcVillage = newCompass(1, THEME.Cyan, "الديرة")
T.vcSheikh = newCompass(2, Color3.fromRGB(255, 200, 60), "الشيخ")
T.regPad("Compass", T.vcRow)
local nearVillage = nearestPos(collectVillageOnly)
local nearSheikh = nearestPos(T.collectSheikh)
-- تحريك مكان البوصلات من «تعديل الأزرار»
local cStart
T.vcDrag = false
T.vcRow.Active = false
makeDragger(T.vcRow, function()
cStart = T.vcRow.Position
T.vcDrag = state.padEdit
end, function(d)
if state.padEdit and cStart then
local sz = gui.AbsoluteSize
if sz.X > 0 and sz.Y > 0 then
T.vcRow.Position = UDim2.fromScale(math.clamp(cStart.X.Scale + d.X / sz.X, 0.08, 0.92),
math.clamp(cStart.Y.Scale + d.Y / sz.Y, 0, 0.88))
end
end
end, function()
if state.padEdit then
state.padCompassX = T.vcRow.Position.X.Scale
state.padCompassY = T.vcRow.Position.Y.Scale
end
T.vcDrag = false
end)
track(RunService.RenderStepped:Connect(function(dt)
T.vcRow.Active = state.padEdit and not T.menuOpen
if not T.vcDrag then T.vcRow.Position = UDim2.fromScale(state.padCompassX, state.padCompassY) end
stepCompass(T.vcVillage, dt, villageRadar.enabled, function(from)
local p = nearVillage(from)
if p then T.places.villageC = p end
return p
end, function() return T.places.villageC end, "الديرة", false)
-- الشيخ: يظهر في البوصلة فقط إذا طلع (موجود فعلاً بالخريطة)
stepCompass(T.vcSheikh, dt, T.sheikhRadar.enabled, function(from)
local p = nearSheikh(from)
if p then T.places.sheikh = p end
return p
end, nil, "الشيخ", true)
end))
end
local function runSearch()
local q = string.lower(searchBox.Text)
local pageHas, firstPage = {}, nil
for _, s in ipairs(searchables) do
if s.title then
s.row.Visible = (q == "")
else
local show = (q == "") or string.find(s.text, q, 1, true) ~= nil
or (T.trEn ~= nil and s.raw ~= nil and string.find(string.lower(T.trEn(s.raw)), q, 1, true) ~= nil)
s.row.Visible = show
if show and q ~= "" then
pageHas[s.page] = true
firstPage = firstPage or s.page
end
end
end
if q ~= "" and not pageHas[currentPage] and firstPage then showPage(firstPage) end
end
track(searchBox:GetPropertyChangedSignal("Text"):Connect(runSearch))
do
local floatButton = make("TextButton", {
Size = UDim2.fromOffset(50, 50), Position = UDim2.fromOffset(10, math.max(view.Y / 2 - 25, 10)),
BackgroundColor3 = THEME.Bg, AutoButtonColor = false, Active = true,
Text = "skrob", TextColor3 = Color3.new(1, 1, 1), TextSize = 15, Font = Enum.Font.GothamBlack, ZIndex = 4000,
}, gui)
addCorner(floatButton, 25)
addStroke(floatButton, Color3.new(1, 1, 1), 1.5, 0.3)
if T.News then T.News.addBadge(floatButton, "float") end
local floatScale = make("UIScale", { Scale = 1 }, floatButton)
local floatStart
makeDragger(floatButton, function()
floatStart = floatButton.Position
TweenService:Create(floatScale, TweenInfo.new(0.1), { Scale = 0.92 }):Play()
end, function(d, moved)
if moved then
floatButton.Position = UDim2.fromOffset(floatStart.X.Offset + d.X, floatStart.Y.Offset + d.Y)
clampFrame(floatButton)
end
end, function(moved)
TweenService:Create(floatScale, TweenInfo.new(0.15), { Scale = 1 }):Play()
if not moved then setOpen(not isOpen) end
end)
end
-- ===== اختصارات الكمبيوتر =====
do
track(UserInputService.InputBegan:Connect(function(input, gp)
if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
if UserInputService:GetFocusedTextBox() then return end
local k = input.KeyCode
if k == Enum.KeyCode.Insert or k == Enum.KeyCode.RightControl then
setOpen(not isOpen)
return
end
if gp or isOpen or T.allMode then return end
if k == Enum.KeyCode.Z then
state.aimOn = not state.aimOn
notify(state.aimOn and "الايم شغّال" or "الايم مطفي")
elseif k == Enum.KeyCode.X then
if state.farmOn then T.farmStop() else T.farmStart() end
refreshAll()
elseif k == Enum.KeyCode.C then
T.farmGo()
end
end))
if T.isPC then
notify("اضغط Insert أو Ctrl الأيمن لإظهار/إخفاء القائمة  •  Z ايم  •  X فارم  •  C انتقال", nil, 7)
end
end
local function collectSettings()
local st = {}
for k, v in pairs(state) do
local t = typeof(v)
if t == "number" or t == "boolean" or t == "string" then st[k] = v end
end
local rd = {}
for _, r in ipairs(radars) do
rd[r.key] = {
enabled = r.enabled, auto = true, markers = r.markers, rarityFilter = r.rarityFilter, rarityPick = r.rarityPick, rarities = (function() local l = {} for k in pairs(r.rarities or {}) do l[#l + 1] = k end return l end)(),
pickOn = r.pickOn, pickName = r.pickName,
}
end
local ig = {}
for k in pairs(T.ignore) do ig[#ig + 1] = k end
return { goRar = (function() local l = {} for k in pairs(T.goRarities or {}) do l[#l + 1] = k end return l end)(), ver = "5.6", natureLearn = T.natureLearnPack(), places = T.placesPack(), seenUpdate = T.seenUpdate, state = st, radars = rd, patterns = CONFIG.NamePatterns.dhab, spots = teleportSpots, learned = T.learned, rbn = T.rbn, ignore = ig }
end
local lastSaved = ""
local function saveSettings(force)
if not canFile then return end
local ok, json = pcall(function() return HttpService:JSONEncode(collectSettings()) end)
if ok and (force or json ~= lastSaved) then
lastSaved = json
pcall(writefile, SETTINGS_FILE, json)
end
end
T.saveNow = function() saveSettings(true) end
-- ===== منع الركوب التلقائي في السيارة (بدون ما يطيّرك) =====
T.allowSeatUntil, T.okSeat = 0, nil
function T.allowSeat(sec) T.allowSeatUntil = math.max(T.allowSeatUntil, os.clock() + (sec or 6)) end
-- أي مقعد ركبته عن طريق زر "ركوب السيارة" بالسكربت يُسجَّل هنا، فيُقفل تلقائياً
-- فور ما تنزل منه (حتى لا يركبك مجرد اللمس/الاقتراب بعدها)، ويُفتح فقط وأنت جالس
-- عليه فعلاً أو خلال نافذة ركوب مقصودة (نفس الزر، أو زر اللعبة الرسمي).
T.managedSeats = setmetatable({}, { __mode = "k" })
do
-- أي نية ركوب مقصودة (زر E/F/Enter، تفعيل ProximityPrompt، ضغطة على زر بالواجهة) تفتح نافذة سماح قصيرة
track(UserInputService.InputBegan:Connect(function(input, gp)
local t = input.UserInputType
if t == Enum.UserInputType.Keyboard then
local k = input.KeyCode
if k == Enum.KeyCode.E or k == Enum.KeyCode.F or k == Enum.KeyCode.G or k == Enum.KeyCode.Return then T.allowSeat(3) end
end
end))
pcall(function()
local pps = game:GetService("ProximityPromptService")
track(pps.PromptTriggered:Connect(function() T.allowSeat(4) end))
track(pps.PromptButtonHoldBegan:Connect(function() T.allowSeat(5) end))
end)
local gHum, lastKick = nil, 0
track(RunService.Heartbeat:Connect(function()
local hum = getHumanoid()
if not hum then return end
do
local allowOpen = os.clock() < T.allowSeatUntil
local mySeat = hum.SeatPart
for ms in pairs(T.managedSeats) do
if ms.Parent then
local openIt = (ms == mySeat) or allowOpen
pcall(function() ms.Disabled = not openIt end)
pcall(function() ms.CanTouch = openIt end)
else
T.managedSeats[ms] = nil
end
end
end
if hum ~= gHum then
gHum = hum
T.okSeat = hum.SeatPart
end
local seat = hum.SeatPart
if not seat then
T.okSeat = nil
return
end
local block = state.noAutoSit and os.clock() >= T.allowSeatUntil
if not block then
T.okSeat = seat
return
end
if seat == T.okSeat then return end
-- ركوب غير مقصود: ننزل مرة وحدة بهدوء. لو السيارة تتحرك بسرعة ما نلمسها (عشان ما تتطاير)
local now = os.clock()
if now - lastKick < 1.5 then return end
local asm = seat.AssemblyRootPart or seat
local sp = asm.AssemblyLinearVelocity.Magnitude
if sp > 8 then
T.okSeat = seat
return
end
lastKick = now
hum.Sit = false
task.delay(0.2, function()
if hum.Parent and hum.SeatPart == seat and state.noAutoSit and os.clock() >= T.allowSeatUntil then
hum.Jump = true
end
end)
end))
end
local accRadar, accStatus, accHud, accGhost, accSave = 0, 0, 0, 0, 0
track(RunService.Heartbeat:Connect(function(dt)
accSave += dt
if accSave >= 3 then
accSave = 0
saveSettings(false)
end
accRadar += dt
accStatus += dt
accHud += dt
accGhost += dt
if state.speedOn or state.jumpOn or originals.speedTouched or originals.jumpTouched then
pcall(applyMovement)
end
safe("السيارة", carStep, dt)
-- إعادة تهيئة العلامات عند الدخول/الخروج من السيارة أو إعادة ظهور الشخصية
-- حتى لا تبقى علامات قديمة معلّقة وتعاد الفحوصات من الصفر
do
local hum0 = getHumanoid()
local seatNow = hum0 and hum0.SeatPart or nil
local charNow = getCharacter()
if seatNow ~= T.lastSeatSeen or charNow ~= T.lastCharSeen then
T.lastSeatSeen, T.lastCharSeen = seatNow, charNow
for _, radar in ipairs(radars) do clearMarkers(radar) end
scanState.dirty = true
accRadar = 1
end
end
if accGhost >= 0.3 then
accGhost = 0
safe("العوائق", ghostStep)
end
if accRadar >= (T.radarGap or CONFIG.RadarInterval) then
accRadar = 0
local rt0 = os.clock()
for _, radar in ipairs(radars) do
if radar.enabled and (radar.hasRarity or not radar.lt or rt0 - radar.lt > 0.25) then
radar.lt = rt0
safe(radar.title, updateRadar, radar)
end
end
-- فاصل تكيّفي: إذا صار التحديث ثقيلاً (قرية/زحمة) يوسّع الفاصل تلقائياً فلا يحصل تقطيع
T.radarGap = math.clamp((os.clock() - rt0) * 8, 0.1, 0.5)
end
if accHud >= 0.05 then
accHud = 0
safe("قائمة الرادار", drawHud)
end
if accStatus >= 0.5 then
accStatus = 0
if isOpen and currentPage == "معلومات" then safe("الحالة", refreshStatus) end
if isOpen then safe("القوائم", refreshAll) safe("أعلى القائمة", T.keepTop) end
end
end))
local cleaned = false
local function cleanup()
if cleaned then return end
cleaned = true
pcall(function() if T.Nav then T.Nav.stop() end end)
pcall(function() if T.huntKill then T.huntKill() end end)
pcall(function() T.farmToken = (T.farmToken or 0) + 1 T.farmGoToken = (T.farmGoToken or 0) + 1 if T.farmCleanup then T.farmCleanup() end end)
pcall(function() if T.CarFX then T.CarFX.restoreAll() T.CarFX.viewRestore() end end)
pcall(saveSettings, true)
pcall(function() local h = getHumanoid() if h then h:SetStateEnabled(Enum.HumanoidStateType.Seated, true) end end)
pcall(function() if T.skGhost then T.skGhost:Destroy() end end)
pcall(function() if T.Drone then T.Drone.stop() T.Drone.clearBeacons() T.Drone.setItems(false) end end)
pcall(function() if T.barGui then T.barGui:Destroy() end end)
pcall(function() tracerGui:Destroy() end)
pcall(function() toastGui:Destroy() end)
pcall(function() for _, g in pairs(T.ghosts) do if g.part then g.part:Destroy() end end end)
pcall(function() RunService:UnbindFromRenderStep(AIM_BIND) end)
state.magicOn = false
for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
state.speedOn, state.jumpOn, state.aimOn, state.farmOn, state.autoKill = false, false, false, false, false
state.fogOn, state.visOn, state.clearBlur = false, false, false
state.flyOn, state.nitroOn, state.modOn, state.ghostOn = false, false, false, false
state.noclip, state.pFly, state.infJump = false, false, false
pcall(applyMovement)
state.hideTrees, state.hideRocks = false, false
pcall(applyVision)
pcall(applyNature)
pcall(ghostRestore, true)
pcall(function()
for ms in pairs(T.managedSeats or {}) do
if ms.Parent then
pcall(function() ms.Disabled = false end)
pcall(function() ms.CanTouch = true end)
end
end
end)
end
gui.Destroying:Connect(cleanup)
pcall(function()
if script then
script.Destroying:Connect(function() gui:Destroy() end)
end
end)
local WHITE = Color3.new(1, 1, 1)
local function whiten(inst)
if (inst:IsA("TextLabel") or inst:IsA("TextButton")) and inst.Name ~= "KeepColor" then
inst.TextColor3 = WHITE
inst:GetPropertyChangedSignal("TextColor3"):Connect(function()
if inst.TextColor3 ~= WHITE then
inst.TextColor3 = WHITE
end
end)
end
end
for _, d in ipairs(gui:GetDescendants()) do whiten(d) end
track(gui.DescendantAdded:Connect(whiten))
pcall(function() showPage("الرادار") setOpen(true) end)
do
local sr = typeof(savedData.radars) == "table" and savedData.radars or nil
for _, radar in ipairs(radars) do
local r = sr and sr[radar.key]
if typeof(r) == "table" then
if typeof(r.markers) == "boolean" then radar.markers = r.markers end
if typeof(r.rarityFilter) == "boolean" then radar.rarityFilter = r.rarityFilter end
if typeof(r.rarityPick) == "string" and (r.rarityPick == "all" or RARITIES[r.rarityPick]) then radar.rarityPick = r.rarityPick end
if typeof(r.rarities) == "table" then
for _, k in ipairs(r.rarities) do
if typeof(k) == "string" and RARITIES[k] then radar.rarities[k] = true end
end
end
if radar.rarityPick ~= "all" and next(radar.rarities) == nil then radar.rarities[radar.rarityPick] = true end
if r.enabled == true or (radar == villageRadar and r.auto ~= true) then setRadar(radar, true) end
elseif radar == dhabRadar and not sr then
setRadar(radar, true)
elseif radar == villageRadar then
setRadar(radar, true)
end
end
end
setRadar(dhabRadar, true)
dhabRadar.markers = true
safe("تطبيق الإعدادات", function()
applyVision(); applyNature(); applyHudSize()
end)
if state.magicOn then
local okm, instm = pcall(function() return T.installMagic() end)
if not (okm and instm) then
state.magicOn = false
notify("المشغّل ما يدعم الرصاص السحري", "force")
end
end
villageGet(); carGet(); getDhabMatches(); T.startSheikhWatch()
refreshAll()

do
local okChat, errChat = pcall(function()
-- ===== الشات: عام (كل مستخدمي السكربت) + سيرفر (مستخدمو السكربت بنفس سيرفرك) =====
-- الرسائل تمر عبر خدمة ntfy.sh العامة (بدون سيرفر خاص): قناة عامة ثابتة، وقناة سيرفر باسم معرّف السيرفر (JobId)
local chatPage = newPage("الشات", "chat")
local CHAT_KEY = "skrobchat-global-a8f3k2m9x7q1"
local jobId = (tostring(game.JobId or ""):gsub("[^%w]", ""))
if jobId == "" then jobId = "studio" end
local TOPIC = {
global = CHAT_KEY,
server = ("skrobsrv" .. tostring(game.PlaceId) .. "-" .. jobId):sub(1, 64),
}
local function pickFn(...)
for _, f in ipairs({ ... }) do
if type(f) == "function" then return f end
end
return nil
end
local httpReq = pickFn(
type(request) == "function" and request or false,
type(http_request) == "function" and http_request or false,
(type(syn) == "table" and type(syn.request) == "function") and syn.request or false,
(type(http) == "table" and type(http.request) == "function") and http.request or false,
(type(fluxus) == "table" and type(fluxus.request) == "function") and fluxus.request or false
)
local wsConnect = nil
if type(WebSocket) == "table" and type(WebSocket.connect) == "function" then
wsConnect = WebSocket.connect
elseif type(syn) == "table" and type(syn.websocket) == "table" and type(syn.websocket.connect) == "function" then
wsConnect = syn.websocket.connect
end
local CH = { global = { list = {}, unread = 0 }, server = { list = {}, unread = 0 } }
local LABEL = { global = "عام", server = "سيرفر" }
local current = "global"
local alive, curWs = true, nil
local seen, lastSend = {}, 0
local joinTime = os.time()
local wsLive = false
local chatFile = "skrob_chat_global.json"
local statusLbl, log, tabBtns = nil, nil, {}
local function cesc(t)
t = tostring(t)
t = t:gsub("&", "&amp;")
t = t:gsub("<", "&lt;")
t = t:gsub(">", "&gt;")
return t
end
local function chatVisible()
return isOpen and chatPage.Visible
end
local function refreshTabs()
for key, tb in pairs(tabBtns) do
local un = CH[key].unread
tb.Text = LABEL[key] .. (un > 0 and ("  (" .. un .. ")") or "")
tb.BackgroundColor3 = (key == current) and THEME.Accent or THEME.Panel
end
end
local function addLine(m, order)
if not log then return end
make("TextLabel", {
Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
RichText = true, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = THEME.Text, TextSize = 15, Font = FONT,
LayoutOrder = order,
Text = string.format('<font color="%s"><b>%s</b></font>\u{200E}:\u{200E} %s', m.mine and "#3CD2FA" or "#FFD028", cesc(m.n), cesc(m.t)),
}, log)
end
local function scrollDown()
if not log then return end
task.defer(function()
pcall(function() log.CanvasPosition = Vector2.new(0, math.max(0, log.AbsoluteCanvasSize.Y)) end)
end)
end
local function render()
if not log then return end
for _, ch in ipairs(log:GetChildren()) do
if ch:IsA("TextLabel") then ch:Destroy() end
end
for i, m in ipairs(CH[current].list) do addLine(m, i) end
scrollDown()
end
local function setStatus(t)
if statusLbl then statusLbl.Text = t end
end
local saveGlobal
local function push(chan, m)
local c = CH[chan]
c.list[#c.list + 1] = m
if chan == "global" and saveGlobal then saveGlobal() end
c.n = (c.n or 0) + 1
if #c.list > 100 then table.remove(c.list, 1) end
if chan == current and chatVisible() then
addLine(m, c.n + 1000000)
scrollDown()
if #c.list >= 100 then render() end
elseif chan == current then
c.unread = 0
render()
end
if not m.mine and not (chan == current and chatVisible()) then
if chan ~= current then c.unread += 1 refreshTabs() end
if (chan == "global" and state.chatNotifyGlobal) or (chan == "server" and state.chatNotifyServer) then
pcall(notify, "[" .. LABEL[chan] .. "] " .. m.n .. "\u{200E}:\u{200E} " .. string.sub(m.t, 1, 60))
end
end
end
local function handleBody(chan, body, id)
if id then
if seen[id] then return end
seen[id] = true
end
local ok, d = pcall(function() return HttpService:JSONDecode(body) end)
if ok and type(d) == "table" and d.k == "skrob" and d.p then
return
end
if not ok or type(d) ~= "table" or d.k ~= "skrob" or type(d.t) ~= "string" or d.t == "" then return end
if d.m then
local key = "m" .. tostring(d.m)
if seen[key] then return end
seen[key] = true
end
local name = (type(d.n) == "string" and d.n ~= "") and string.sub(d.n, 1, 32) or "؟"
push(chan, { n = name, t = string.sub(d.t, 1, 300), mine = (d.u == player.UserId), u = d.u, mid = d.m })
end
function saveGlobal()
if type(writefile) ~= "function" or T.chatSaveQueued then return end
T.chatSaveQueued = true
task.delay(3, function()
T.chatSaveQueued = false
local arr, list = {}, CH.global.list
for i = math.max(1, #list - 99), #list do
local m = list[i]
arr[#arr + 1] = { n = m.n, t = m.t, u = m.u, mid = m.mid }
end
pcall(function() writefile(chatFile, HttpService:JSONEncode(arr)) end)
end)
end
local function loadGlobal()
if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
local okf, raw = pcall(function()
if isfile(chatFile) then return readfile(chatFile) end
end)
if not okf or type(raw) ~= "string" then return end
local ok2, arr = pcall(function() return HttpService:JSONDecode(raw) end)
if not ok2 or type(arr) ~= "table" then return end
for _, m in ipairs(arr) do
if type(m) == "table" and type(m.n) == "string" and type(m.t) == "string" then
CH.global.list[#CH.global.list + 1] = { n = m.n, t = m.t, mine = (m.u == player.UserId), u = m.u, mid = m.mid }
if m.mid then seen["m" .. tostring(m.mid)] = true end
end
end
CH.global.n = #CH.global.list
end
local sinceId = nil
local function handleRaw(raw)
local ok, ev = pcall(function() return HttpService:JSONDecode(raw) end)
if not ok or type(ev) ~= "table" or ev.event ~= "message" or type(ev.message) ~= "string" then return end
if ev.id then sinceId = ev.id end
local chan = (ev.topic == TOPIC.server) and "server" or "global"
-- شات السيرفر يبدأ نظيف عند كل دخول: نتجاهل أي رسالة أقدم من وقت دخولك
if chan == "server" and type(ev.time) == "number" and ev.time < joinTime - 2 then return end
handleBody(chan, ev.message, ev.id)
end
local started = false
local function startChat()
if started then return end
started = true
if not httpReq and not wsConnect then
setStatus("المشغّل ما يدعم الاتصال (request/WebSocket)")
return
end
setStatus("جاري الاتصال...")
local topics = TOPIC.global .. "," .. TOPIC.server
local useWS = wsConnect ~= nil
local wsFails = 0
-- شات السيرفر يبدأ نظيف: نعلّم كل رسائل قناة السيرفر القديمة كمقروءة قبل الاتصال
local function baseline()
if httpReq then
local okb, rb = pcall(httpReq, { Url = "https://ntfy.sh/" .. TOPIC.server .. "/json?poll=1&since=all", Method = "GET" })
if okb and rb and type(rb.Body) == "string" then
for line in string.gmatch(rb.Body, "[^\n]+") do
local oke, ev = pcall(function() return HttpService:JSONDecode(line) end)
if oke and type(ev) == "table" and ev.event == "message" and ev.id then seen[ev.id] = true end
end
end
end
end
task.spawn(function()
pcall(baseline)
while alive do
if useWS then
local ws
local okc = pcall(function()
ws = wsConnect("wss://ntfy.sh/" .. topics .. "/ws?since=" .. (sinceId or "12h"))
end)
if okc and ws then
wsFails = 0
curWs = ws
wsLive = true
setStatus("متصل ✔")
local closed = false
pcall(function() ws.OnMessage:Connect(function(raw) handleRaw(raw) end) end)
pcall(function() ws.OnClose:Connect(function() closed = true end) end)
while alive and not closed do task.wait(1) end
pcall(function() ws:Close() end)
curWs = nil
wsLive = false
if alive then setStatus("انقطع الاتصال، إعادة المحاولة...") end
else
wsFails += 1
if wsFails >= 3 and httpReq then useWS = false end
end
task.wait(math.min(2 + wsFails * 2, 12))
else
local url = "https://ntfy.sh/" .. topics .. "/json?poll=1&since=" .. (sinceId or "12h")
local okp, res = pcall(httpReq, { Url = url, Method = "GET" })
local code = okp and res and (res.StatusCode or res.status_code) or nil
if okp and res and type(res.Body) == "string" and (not code or code < 400) then
setStatus("متصل ✔ (تحديث كل ثواني)")
for line in string.gmatch(res.Body, "[^\n]+") do handleRaw(line) end
else
setStatus("تعذر الاتصال، إعادة المحاولة...")
end
task.wait(chatVisible() and 5 or 10)
end
end
end)
end
local function send()
local box = T.chatBox
if not box then return end
local text = box.Text:gsub("%c", " ")
text = text:gsub("^%s+", ""):gsub("%s+$", "")
if text == "" then return end
if os.clock() - lastSend < 1.2 then
notify("انتظر ثانية بين الرسائل")
return
end
if not httpReq then
notify("المشغّل ما يدعم إرسال الرسائل (request)", "error")
return
end
startChat()
lastSend = os.clock()
local chan = current
local mid = tostring(math.random(1, 2000000000)) .. tostring(os.time())
text = string.sub(text, 1, 300)
local payload = HttpService:JSONEncode({ k = "skrob", m = mid, u = player.UserId, n = player.DisplayName, t = text })
box.Text = ""
seen["m" .. mid] = true
push(chan, { n = player.DisplayName, t = text, mine = true, u = player.UserId, mid = mid })
task.spawn(function()
local sent, lastCode = false, nil
for attempt = 1, 3 do
local ok, res = pcall(httpReq, {
Url = "https://ntfy.sh/" .. TOPIC[chan], Method = "POST",
Headers = { ["Content-Type"] = "text/plain; charset=utf-8" }, Body = payload,
})
local code = ok and res and (res.StatusCode or res.status_code) or nil
lastCode = code
if ok and res and (not code or code < 400) then sent = true break end
if attempt < 3 then task.wait(code == 429 and 6 or 1.5 * attempt) end
end
if not sent then
if lastCode == 429 then
notify("خدمة الشات مزدحمة (حد الإرسال)، جرّب بعد شوي", "error")
else
notify("فشل إرسال الرسالة" .. (lastCode and (" (" .. tostring(lastCode) .. ")") or ""), "error")
end
end
end)
end
-- الواجهة
section(chatPage, "الشات")
do
local tabsRow = rowFrame(chatPage, 46)
for i, key in ipairs({ "global", "server" }) do
local b = make("TextButton", {
Size = UDim2.new(0.5, -9, 1, -10), Position = UDim2.new((i - 1) * 0.5, (i == 1) and 6 or 3, 0, 5),
BackgroundColor3 = THEME.Panel, AutoButtonColor = false, Text = LABEL[key],
TextColor3 = THEME.Text, TextSize = 17, Font = FONT,
}, tabsRow)
addCorner(b, 10)
tabBtns[key] = b
b.Activated:Connect(function()
current = key
CH[key].unread = 0
refreshTabs()
render()
startChat()
end)
end
end
statusLbl = createInfo(chatPage, "جاري التحضير...", false)
do
local logRow = rowFrame(chatPage, 250)
logRow.ClipsDescendants = true
log = make("ScrollingFrame", {
Size = UDim2.new(1, -44, 1, -12), Position = UDim2.fromOffset(6, 6), BackgroundTransparency = 1,
Active = true, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.Accent,
AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
}, logRow)
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, log)
-- شريط نحيف كحلي غامق بطرف الرسائل، فيه أسهم نزول متكررة: تلمس أي مكان فيه فينزلك آخر الشات مباشرة،
-- وهو منطقة منفصلة عن باقي صندوق الرسائل حتى لا يتعارض مع قراءتها
local scrollStrip = make("Frame", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 30, 1, 0),
BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.1, ZIndex = 8,
}, logRow)
make("UIListLayout", {
FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder,
HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
Padding = UDim.new(0, 18),
}, scrollStrip)
for i = 1, 3 do
make("TextLabel", {
Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Text = "⬇",
TextColor3 = THEME.Text, TextTransparency = 0.15, TextSize = 15, Font = FONT, LayoutOrder = i,
}, scrollStrip)
end
local stripBtn = make("TextButton", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 9,
}, scrollStrip)
stripBtn.Activated:Connect(function() safe("نزول الشات", scrollDown) end)
end
do
local inRow = rowFrame(chatPage, 54)
local box = make("TextBox", {
Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -98, 1, -16), BackgroundColor3 = THEME.Panel,
Text = "", PlaceholderText = "اكتب رسالتك...", PlaceholderColor3 = Color3.fromRGB(170, 180, 205),
TextColor3 = THEME.Text, TextSize = 16, Font = FONT, ClearTextOnFocus = false,
TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true,
}, inRow)
addCorner(box, 10)
addStroke(box, THEME.Line, 1, 0.3)
T.chatBox = box
local sendBtn = make("TextButton", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(78, 38),
BackgroundColor3 = THEME.Accent, AutoButtonColor = false, Text = "إرسال",
TextColor3 = THEME.Text, TextSize = 17, Font = FONT,
}, inRow)
addCorner(sendBtn, 10)
sendBtn.Activated:Connect(function() safe("إرسال", send) end)
box.FocusLost:Connect(function(enter)
if enter then safe("إرسال", send) end
end)
end
createToggle(chatPage, "تنبيه رسائل الشات العام", function() return state.chatNotifyGlobal end, function(v) state.chatNotifyGlobal = v end)
createToggle(chatPage, "تنبيه رسائل شات السيرفر", function() return state.chatNotifyServer end, function(v) state.chatNotifyServer = v end)
loadGlobal()
refreshTabs()
render()
local nav = navButtons["الشات"]
if nav then nav.Activated:Connect(function() startChat() end) end
startChat()
track({ Disconnect = function()
alive = false
pcall(function() if curWs then curWs:Close() end end)
end })
end)
if not okChat then warn("[skrob] chat: " .. tostring(errChat)) end
end
-- ===================================================================================
-- قسم "كل المابات" + قائمة اختيار القسم عند التشغيل (ملفوف داخل دالة حتى لا يتجاوز حد 200 متغير محلي)
-- ===================================================================================
T.buildSections = function()
local AM = {
speedOn = false, speed = 100,
jumpOn = false, jump = 100,
infJump = false,
flyOn = false, flySpeed = 100,
noclip = false, skyWalk = false, droneSpeed = 60, droneNitro = 3, dronePulse = 500,
climb = false, climbSpeed = 40,
god = false, noKnock = false, autoHit = false, hitRange = 20, hitMobs = false, noHunger = false, noThirst = false,
carBoost = false, carSpeed = 300, carFly = false, carFlySpeed = 120,
delBtn = false, delModel = false, delRange = 500,
vFog = false, vBright = false, vBrightV = 3, vAmbV = 50, vBlur = false, vClear = false, vContrast = 30, vSat = 20,
vNight = false, vDay = false, vTimeV = 14, vShadow = false, vFov = false, vFovV = 90,
cAim = false, cPart = "Head", cFov = 150, cCircle = true, cRange = 800, cStrength = 35, cTeam = false, cWall = false,
cRadar = false, cLines = false, cRadarRange = 2000, cMagic = false,
cChams = false,
}
T.AM = AM
T.allMode = false
T.noReg = true

-- ===== حفظ الأماكن (لكل ماب بشكل مستقل حسب PlaceId) =====
local PLACES_FILE = "skrob_allmaps_places.json"
local placeKey = tostring(game.PlaceId)
local places, selected, allData = {}, 1, {}
do
if typeof(readfile) == "function" and typeof(isfile) == "function" then
local okR, data = pcall(function()
if isfile(PLACES_FILE) then return HttpService:JSONDecode(readfile(PLACES_FILE)) end
return nil
end)
if okR and typeof(data) == "table" then
allData = data
local list = data[placeKey]
if typeof(list) == "table" then
for _, p in ipairs(list) do
if typeof(p) == "table" and typeof(p.name) == "string" and typeof(p.x) == "number"
and typeof(p.y) == "number" and typeof(p.z) == "number" then
places[#places + 1] = { name = p.name, x = p.x, y = p.y, z = p.z }
end
end
end
end
end
end
local function savePlaces()
if typeof(writefile) ~= "function" then return end
allData[placeKey] = places
pcall(function() writefile(PLACES_FILE, HttpService:JSONEncode(allData)) end)
end

-- ===== الحركة =====
local orig = { hum = nil, ws = nil, jp = nil, ujp = nil }
local ncOrig = setmetatable({}, { __mode = "k" })
local fly = { bv = nil, bg = nil }
local sky = { part = nil, y = nil }
local climbParams = RaycastParams.new()
climbParams.FilterType = Enum.RaycastFilterType.Exclude
local climbChar = nil

local function moveStats()
local hum = getHumanoid()
if not hum then return end
if orig.hum ~= hum then
orig.hum, orig.ws, orig.jp, orig.ujp = hum, nil, nil, nil
end
if AM.speedOn then
if orig.ws == nil then orig.ws = hum.WalkSpeed end
if hum.WalkSpeed ~= AM.speed then hum.WalkSpeed = AM.speed end
elseif orig.ws ~= nil then
hum.WalkSpeed = orig.ws
orig.ws = nil
end
if AM.jumpOn then
if orig.jp == nil then orig.jp, orig.ujp = hum.JumpPower, hum.UseJumpPower end
if not hum.UseJumpPower then hum.UseJumpPower = true end
if hum.JumpPower ~= AM.jump then hum.JumpPower = AM.jump end
elseif orig.jp ~= nil then
hum.UseJumpPower = orig.ujp
hum.JumpPower = orig.jp
orig.jp, orig.ujp = nil, nil
end
end

local function flyOff()
if fly.bv then pcall(function() fly.bv:Destroy() end) end
if fly.bg then pcall(function() fly.bg:Destroy() end) end
fly.bv, fly.bg = nil, nil
local hum = getHumanoid()
if hum then hum.PlatformStand = false end
end

local function flyStep()
local hum, root = getHumanoid(), getRootPart()
if not hum or not root or hum.Health <= 0 then return end
if not (fly.bv and fly.bv.Parent == root and fly.bg and fly.bg.Parent == root) then
flyOff()
local bv = Instance.new("BodyVelocity")
bv.Name = "skrob_AM_BV"
bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
bv.P = 1e4
bv.Velocity = Vector3.zero
bv.Parent = root
local bg = Instance.new("BodyGyro")
bg.Name = "skrob_AM_BG"
bg.MaxTorque = Vector3.new(1e7, 1e7, 1e7)
bg.P, bg.D = 2e4, 1.5e3
bg.CFrame = root.CFrame
bg.Parent = root
fly.bv, fly.bg = bv, bg
end
hum.PlatformStand = true
local cam = workspace.CurrentCamera
if not cam then return end
local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
local flatLook = Vector3.new(look.X, 0, look.Z)
local flatRight = Vector3.new(right.X, 0, right.Z)
local md = hum.MoveDirection
local f = flatLook.Magnitude > 0.01 and md:Dot(flatLook.Unit) or 0
local r = flatRight.Magnitude > 0.01 and md:Dot(flatRight.Unit) or 0
local dir = look * f + right * r
if UserInputService:IsKeyDown(Enum.KeyCode.E) then dir += Vector3.new(0, 1, 0) end
if UserInputService:IsKeyDown(Enum.KeyCode.Q) then dir -= Vector3.new(0, 1, 0) end
if dir.Magnitude > 1 then dir = dir.Unit end
fly.bv.Velocity = dir * AM.flySpeed
if flatLook.Magnitude > 0.01 then
fly.bg.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook.Unit)
end
end

local function skyOff()
if sky.part then pcall(function() sky.part:Destroy() end) end
sky.part, sky.y = nil, nil
end

local function skyStep()
local char, hum, root = getCharacter(), getHumanoid(), getRootPart()
if not char or not hum or not root or hum.Health <= 0 then return end
if not (sky.part and sky.part.Parent) then
local pt = Instance.new("Part")
pt.Name = "skrob_SkyPad"
pt.Size = Vector3.new(14, 1, 14)
pt.Anchored = true
pt.CanCollide = true
pt.CanQuery = false
pt.CanTouch = false
pt.Transparency = 1
pt.Parent = workspace
sky.part, sky.y = pt, nil
end
local okB, cf, size = pcall(function() return char:GetBoundingBox() end)
local feetY = root.Position.Y - 3
if okB and cf and size then feetY = cf.Position.Y - size.Y / 2 end
local vy = root.AssemblyLinearVelocity.Y
if sky.y == nil then
sky.y = feetY - 0.1
elseif feetY < sky.y - 1.5 then
sky.y = feetY - 0.1
elseif feetY > sky.y + 1.2 and vy < -1 then
sky.y = feetY - 0.1
end
sky.part.CFrame = CFrame.new(root.Position.X, sky.y - 0.5, root.Position.Z)
end

local function climbStep()
local char, hum, root = getCharacter(), getHumanoid(), getRootPart()
if not char or not hum or not root or hum.Health <= 0 then return end
local md = hum.MoveDirection
if md.Magnitude < 0.1 then return end
if climbChar ~= char then
climbChar = char
climbParams.FilterDescendantsInstances = { char }
end
local dir = Vector3.new(md.X, 0, md.Z)
if dir.Magnitude < 0.1 then return end
local hit = workspace:Raycast(root.Position, dir.Unit * 3, climbParams)
if hit and hit.Instance.CanCollide and math.abs(hit.Normal.Y) < 0.5 then
root.AssemblyLinearVelocity = Vector3.new(0, AM.climbSpeed, 0) - hit.Normal * 2
end
end

-- ===== الحماية: لا أموت / بدون جوع / بدون عطش =====
local godHum = nil
local function godStep()
local hum = getHumanoid()
if not hum then return end
if godHum ~= hum then
godHum = hum
pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false) end)
end
if hum.Health > 0 and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
end
local function godOff()
if godHum then
pcall(function() godHum:SetStateEnabled(Enum.HumanoidStateType.Dead, true) end)
godHum = nil
end
end

-- ===== اللاعب يتحمل الصدمات والسقوط: سقوط ناعم بدون ضرر + يرجّع الصحة بعد الاصطدام + يمنع الراغدول ويقوّمك =====
local knockHum = nil
local knockHp, knockVel, knockFallT = nil, nil, -100
local function knockOwnsPS()
return AM.flyOn or AM.climb or AM.carFly or AM.carBoost or T.navBusy or T.huntRun or T.autoRun or T.airHold ~= nil
or (T.Dragon ~= nil and T.Dragon.mounted == true) or (T.Drone ~= nil and T.Drone.on == true)
end
local function knockStep()
local hum = getHumanoid()
if not hum then return end
if knockHum ~= hum then
knockHum = hum
pcall(function()
hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
end)
end
if hum.Health <= 0 then
knockHp = nil
return
end
local nowK = os.clock()
local stK = hum:GetState()
if stK == Enum.HumanoidStateType.Freefall or stK == Enum.HumanoidStateType.Landed or stK == Enum.HumanoidStateType.FallingDown then
knockFallT = nowK
end
local rootK = getRootPart()
if rootK then
local vel = rootK.AssemblyLinearVelocity
-- سقوط طبيعي من فوق، وكل ما قربت من الأرض يبطّئ تدريجياً (سرعة مسموحة = جذر 2×التباطؤ×المسافة) فتلمس الأرض بسرعة هادئة وما تتكسر
if not hum.SeatPart and not knockOwnsPS() and stK == Enum.HumanoidStateType.Freefall and vel.Y < -12 then
local chK = getCharacter()
local rpK = RaycastParams.new()
rpK.FilterType = Enum.RaycastFilterType.Exclude
rpK.FilterDescendantsInstances = { chK }
local hitK = workspace:Raycast(rootK.Position, Vector3.new(0, -800, 0), rpK)
if hitK then
local dK = rootK.Position.Y - hitK.Position.Y - 3
local limit = math.clamp(math.sqrt(2 * 45 * math.max(dK, 0)), 9, 1000)
if -vel.Y > limit then
local newY = vel.Y + (-limit - vel.Y) * 0.5
rootK.AssemblyLinearVelocity = Vector3.new(vel.X, newY, vel.Z)
vel = rootK.AssemblyLinearVelocity
end
end
end
-- لو نقصت صحتك وقت سقوط/اصطدام قوي (تباطؤ مفاجئ بالسرعة) نرجّعها
local hp = hum.Health
if knockHp and hp < knockHp - 0.5 then
local dv = knockVel and (knockVel - vel).Magnitude or 0
if nowK - knockFallT < 1 or dv > 40 then
hum.Health = math.min(knockHp, hum.MaxHealth)
hp = hum.Health
end
end
-- صمود: ضربة لاعب تضيف دفعة مفاجئة بالسرعة (أفقية أو للأعلى) من غير ما تكون حركتك: نلغيها فتبقى واقف مكانك
local ownK = knockOwnsPS()
if not hum.SeatPart and not ownK then
if knockVel and stK ~= Enum.HumanoidStateType.Jumping and not hum.Jump then
local sp1 = Vector3.new(vel.X, 0, vel.Z)
local sp0 = Vector3.new(knockVel.X, 0, knockVel.Z)
local md = hum.MoveDirection
local own = md.Magnitude > 0.1 and sp1.Magnitude > 0.1 and (sp1.Unit:Dot(md.Unit) > 0.5)
local hSpike = (sp1.Magnitude - sp0.Magnitude) > 25 and not own
local vSpike = (vel.Y - knockVel.Y) > 45
if hSpike or vSpike then
rootK.AssemblyLinearVelocity = Vector3.new(hSpike and knockVel.X or vel.X, vSpike and knockVel.Y or vel.Y, hSpike and knockVel.Z or vel.Z)
vel = rootK.AssemblyLinearVelocity
end
end
-- قوى الدفع اللي تضيفها اللعبة على جسمك وقت الضرب (بدون قوى السكربت)
for _, ch in ipairs(rootK:GetChildren()) do
if (ch:IsA("BodyVelocity") or ch:IsA("BodyForce") or ch:IsA("BodyThrust") or ch:IsA("VectorForce") or ch:IsA("LinearVelocity"))
and string.sub(ch.Name, 1, 3) ~= "skrob" then
pcall(function() ch:Destroy() end)
end
end
-- دوران عنيف من الضرب: نصفّره، وإذا انقلبت نعدّل وقفتك
local av = rootK.AssemblyAngularVelocity
if av.Magnitude > 10 then rootK.AssemblyAngularVelocity = Vector3.zero end
if rootK.CFrame.UpVector.Y < 0.5 and stK ~= Enum.HumanoidStateType.Climbing then
local _, yaw = rootK.CFrame:ToOrientation()
rootK.CFrame = CFrame.new(rootK.Position) * CFrame.Angles(0, yaw, 0)
rootK.AssemblyAngularVelocity = Vector3.zero
end
end
knockHp, knockVel = hp, vel
end
local st = stK
if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll or (st == Enum.HumanoidStateType.Physics and not knockOwnsPS() and not hum.SeatPart) then
pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
end
-- راغدول اللعبة غالباً يشغّل PlatformStand: نطفيه إلا لو ميزة ثانية من السكربت تستخدمه (طيران/تنقل)
if hum.PlatformStand and not knockOwnsPS() then
hum.PlatformStand = false
pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
end
-- بعض الألعاب تعطّل مفاصل الجسم عند الضرب: نرجّعها
local now = os.clock()
if now - (T.knockJT or 0) < 0.25 then return end
T.knockJT = now
local ch = getCharacter()
if ch then
for _, nm in ipairs({ "Ragdoll", "Ragdolled", "IsRagdoll", "KnockedDown", "Knocked", "Stunned", "Stun", "Downed", "Fallen" }) do
if ch:GetAttribute(nm) == true then pcall(function() ch:SetAttribute(nm, false) end) end
if hum:GetAttribute(nm) == true then pcall(function() hum:SetAttribute(nm, false) end) end
end
local tool = ch:FindFirstChildOfClass("Tool")
for _, d in ipairs(ch:GetDescendants()) do
if d:IsA("Motor6D") and not d.Enabled and not (tool and d:IsDescendantOf(tool)) then
pcall(function() d.Enabled = true end)
end
end
end
end
local function knockOff()
if knockHum then
pcall(function()
knockHum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
knockHum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
end)
knockHum = nil
end
knockHp, knockVel = nil, nil
end

-- ===== الضرب التلقائي: دائرة المدى تحت اللاعب + ضرب تلقائي لكل من داخل الدائرة =====
local hitRing, hitLast = nil, 0
local HIT_WEAPON_WORDS = { "sword", "knife", "blade", "axe", "bat", "club", "spear", "melee", "weapon", "hammer", "سيف", "سكين", "فأس", "عصا", "رمح" }
local function hitNearest(root, range, myChar)
local best, bd
for _, plr in ipairs(Players:GetPlayers()) do
local ch = plr ~= player and plr.Character
if ch then
local h = ch:FindFirstChildOfClass("Humanoid")
local r = ch:FindFirstChild("HumanoidRootPart")
if h and r and h.Health > 0 then
local d = (r.Position - root.Position).Magnitude
if d <= range and (not bd or d < bd) then best, bd = { root = r, char = ch }, d end
end
end
end
if AM.hitMobs then
local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { myChar }
params.MaxParts = 300
local seenM = {}
for _, part in ipairs(workspace:GetPartBoundsInRadius(root.Position, range, params)) do
local m = part:FindFirstAncestorOfClass("Model")
if m and not seenM[m] then
seenM[m] = true
if not Players:GetPlayerFromCharacter(m) then
local h = m:FindFirstChildOfClass("Humanoid")
local r = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
if h and r and h.Health > 0 then
local d = (r.Position - root.Position).Magnitude
if d <= range and (not bd or d < bd) then best, bd = { root = r, char = m }, d end
end
end
end
end
end
return best
end
local function hitOff()
if hitRing then
pcall(function() hitRing:Destroy() end)
hitRing = nil
end
end
local function hitStep()
local root, hum, char = getRootPart(), getHumanoid(), getCharacter()
if not root or not hum or not char or hum.Health <= 0 then
if hitRing then hitRing.Transparency = 1 end
return
end
local range = math.clamp(AM.hitRange, 5, 300)
if not hitRing or not hitRing.Parent then
hitRing = Instance.new("Part")
hitRing.Name = "skrob_HitRange"
hitRing.Anchored, hitRing.CanCollide, hitRing.CanQuery, hitRing.CanTouch = true, false, false, false
hitRing.Shape = Enum.PartType.Cylinder
hitRing.Material = Enum.Material.Neon
hitRing.CastShadow = false
hitRing.Parent = workspace
end
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { char, hitRing }
local hit = workspace:Raycast(root.Position, Vector3.new(0, -80, 0), rp)
local gy = hit and (hit.Position.Y + 0.15) or (root.Position.Y - 3)
hitRing.Size = Vector3.new(0.25, range * 2, range * 2)
hitRing.CFrame = CFrame.new(root.Position.X, gy, root.Position.Z) * CFrame.Angles(0, 0, math.pi / 2)
local tgt = hitNearest(root, range, char)
hitRing.Color = tgt and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(60, 220, 120)
hitRing.Transparency = 0.7
if not tgt then return end
local now = os.clock()
if now - hitLast < 0.12 then return end
hitLast = now
-- نواجه الهدف (أفقياً فقط)
local tp = tgt.root.Position
if Vector3.new(tp.X - root.Position.X, 0, tp.Z - root.Position.Z).Magnitude > 1 then
pcall(function() root.CFrame = CFrame.lookAt(root.Position, Vector3.new(tp.X, root.Position.Y, tp.Z)) end)
end
-- نجهز السلاح: المعدّ بيدك، وإلا أول سلاح قريب من أسماء الأسلحة، وإلا أول أداة
local tool = char:FindFirstChildOfClass("Tool")
if not tool then
local bp = player:FindFirstChildOfClass("Backpack")
if bp then
local pick, any
for _, t in ipairs(bp:GetChildren()) do
if t:IsA("Tool") then
any = any or t
if not pick then
local ln = string.lower(t.Name)
for _, w in ipairs(HIT_WEAPON_WORDS) do
if string.find(ln, w, 1, true) then pick = t break end
end
end
end
end
local use = pick or any
if use then pcall(function() hum:EquipTool(use) end) end
end
tool = char:FindFirstChildOfClass("Tool")
end
if tool then
pcall(function() tool:Activate() end)
-- أسلحة اللمس الكلاسيكية: نحاكي التلامس مع الهدف حتى لو بعيد عن الشفرة
if type(firetouchinterest) == "function" then
local handle = tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true)
if handle then
pcall(function()
firetouchinterest(handle, tgt.root, 0)
firetouchinterest(handle, tgt.root, 1)
end)
end
end
end
end

local NEED_WORDS = {
hunger = { "hunger", "hungry", "food", "satiety", "جوع", "طعام", "أكل" },
thirst = { "thirst", "thirsty", "water", "hydration", "drink", "عطش", "ماء", "مياه" },
}
local NEED_SKIP = { "max", "limit", "rate", "decay", "drain", "speed", "damage", "cost", "price", "bottle", "item", "tool" }
local needList = { hunger = {}, thirst = {} }
local needScanT = -100
local needMem = setmetatable({}, { __mode = "k" })
local function nameHas(name, words)
local l = string.lower(name)
for _, w in ipairs(words) do
if string.find(l, w, 1, true) then return true end
end
return false
end
local function needKind(name)
if nameHas(name, NEED_SKIP) then return nil end
if nameHas(name, NEED_WORDS.hunger) then return "hunger" end
if nameHas(name, NEED_WORDS.thirst) then return "thirst" end
return nil
end
local function needMax(inst, name)
local parent = inst.Parent
local cands = { "Max" .. name, name .. "Max", "Max_" .. name, name .. "_Max", "MaxValue", "Max" }
for _, c in ipairs(cands) do
local v = parent and parent:FindFirstChild(c)
if v and (v:IsA("NumberValue") or v:IsA("IntValue")) then return v.Value end
local at = (inst:GetAttribute(c))
if typeof(at) == "number" then return at end
local at2 = parent and parent:GetAttribute(c)
if typeof(at2) == "number" then return at2 end
end
return nil
end
local function scanNeeds()
needScanT = os.clock()
needList = { hunger = {}, thirst = {} }
local seen = {}
local function add(kind, inst, attr, val)
seen[inst] = seen[inst] or {}
local ak = attr or true
if seen[inst][ak] then return end
seen[inst][ak] = true
local nm = attr or inst.Name
local list = needList[kind]
needMem[inst] = needMem[inst] or {}
local prev = needMem[inst][ak]
local sm = (prev and prev > val) and prev or val
needMem[inst][ak] = sm
list[#list + 1] = { inst = inst, attr = attr, name = nm, max = needMax(inst, nm), seenMax = sm, mk = ak }
end
local function visit(inst)
local kind = needKind(inst.Name)
if kind and (inst:IsA("NumberValue") or inst:IsA("IntValue")) then add(kind, inst, nil, inst.Value) end
local okA, attrs = pcall(function() return inst:GetAttributes() end)
if okA and attrs then
for k, v in pairs(attrs) do
if typeof(v) == "number" then
local ak = needKind(k)
if ak then add(ak, inst, k, v) end
end
end
end
end
local SKIP_ROOT = { PlayerGui = true, Backpack = true, PlayerScripts = true, StarterGear = true }
visit(player)
for _, c in ipairs(player:GetChildren()) do
if not SKIP_ROOT[c.Name] then
visit(c)
for _, d in ipairs(c:GetDescendants()) do visit(d) end
end
end
local ch = player.Character
if ch then
visit(ch)
for _, d in ipairs(ch:GetDescendants()) do
if not d:IsA("Tool") then visit(d) end
end
end
end
local function needRead(t)
if t.attr then
local v = t.inst:GetAttribute(t.attr)
return typeof(v) == "number" and v or nil
end
return t.inst.Value
end
local function needWrite(t, v)
if t.attr then t.inst:SetAttribute(t.attr, v) else t.inst.Value = v end
end
local function needStep()
if os.clock() - needScanT > 2 then pcall(scanNeeds) end
for kind, flag in pairs({ hunger = AM.noHunger, thirst = AM.noThirst }) do
if flag then
for _, t in ipairs(needList[kind]) do
if t.inst.Parent then
local cur = needRead(t)
if cur then
if t.seenMax == nil or cur > t.seenMax then
t.seenMax = cur
if needMem[t.inst] then needMem[t.inst][t.mk] = cur end
end
local goal = t.max or t.seenMax
if goal and cur < goal then needWrite(t, goal) end
end
end
end
end
end
end
local function needReport()
pcall(scanNeeds)
local parts = {}
for _, kind in ipairs({ "hunger", "thirst" }) do
local l = needList[kind]
local label = kind == "hunger" and "جوع" or "عطش"
if #l == 0 then
parts[#parts + 1] = label .. ": ما لقيت"
else
local names = {}
for i = 1, math.min(#l, 3) do
local cur = needRead(l[i])
names[#names + 1] = l[i].name .. "=" .. tostring(cur and math.floor(cur * 10) / 10 or "?")
end
parts[#parts + 1] = label .. ": " .. table.concat(names, " ، ")
end
end
notify(table.concat(parts, "\n"), nil, 6)
end

-- ===== المركبات + الحذف =====
local amWin -- تُعرَّف لاحقاً (نافذة كل المابات)
local vf = { up = false, down = false, fwd = false, back = false, boost = false }
local ctrlMod, ctrlTried = nil, -100
local function isPtr(input)
return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end
local function moveVec()
if not ctrlMod and os.clock() - ctrlTried > 3 then
ctrlTried = os.clock()
pcall(function()
local ps = player:FindFirstChild("PlayerScripts")
local pm = ps and ps:FindFirstChild("PlayerModule")
if pm then ctrlMod = require(pm):GetControls() end
end)
end
if ctrlMod then
local ok, v = pcall(function() return ctrlMod:GetMoveVector() end)
if ok and typeof(v) == "Vector3" then return v end
end
local x, z = 0, 0
if UserInputService:IsKeyDown(Enum.KeyCode.D) then x += 1 end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then x -= 1 end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then z += 1 end
if UserInputService:IsKeyDown(Enum.KeyCode.W) then z -= 1 end
return Vector3.new(x, 0, z)
end
local function getVeh()
local hum = getHumanoid()
local seat = hum and hum.SeatPart
if not seat then return nil, nil end
local root = seat.AssemblyRootPart or seat
if not root or root.Anchored then return nil, nil end
return seat, root
end
local function vehStep(dt)
local seat, root = getVeh()
if not seat then return end
local cam = workspace.CurrentCamera
local mv = moveVec()
local cf = seat.CFrame
local fwd = cf.LookVector
if AM.carFly then
if not cam then return end
local ccf = cam.CFrame
local up = 0
if vf.up or UserInputService:IsKeyDown(Enum.KeyCode.E) then up += 1 end
if vf.down or UserInputService:IsKeyDown(Enum.KeyCode.Q) then up -= 1 end
local dir = ccf.RightVector * mv.X + ccf.LookVector * (-mv.Z) + Vector3.new(0, up, 0)
+ fwd * ((vf.fwd and 1 or 0) - (vf.back and 1 or 0))
if dir.Magnitude > 1 then dir = dir.Unit end
root.AssemblyLinearVelocity = dir * AM.carFlySpeed
root.AssemblyAngularVelocity = Vector3.zero
local flatS = Vector3.new(fwd.X, 0, fwd.Z)
local flatC = Vector3.new(ccf.LookVector.X, 0, ccf.LookVector.Z)
if flatS.Magnitude > 0.1 and flatC.Magnitude > 0.1 then
local ang = math.atan2(flatS:Cross(flatC).Y, flatS:Dot(flatC))
local rc = root.CFrame
local relRot = (cf:Inverse() * rc).Rotation
local targetRot = CFrame.lookAt(Vector3.zero, flatS) * relRot
local nc = rc.Rotation:Lerp(targetRot, 0.35)
root.CFrame = CFrame.new(rc.Position) * CFrame.Angles(0, ang * 0.2, 0) * nc
end
return
end
if AM.carBoost then
local throttle = 0
if seat:IsA("VehicleSeat") then throttle = seat.ThrottleFloat end
local pushing = vf.boost or throttle > 0.1 or mv.Z < -0.1
local braking = throttle < -0.1 or mv.Z > 0.1
if pushing and not braking then
local flat = Vector3.new(fwd.X, 0, fwd.Z)
if flat.Magnitude > 0.05 then
flat = flat.Unit
local vel = root.AssemblyLinearVelocity
local cur = vel:Dot(flat)
local top = AM.carSpeed
if cur < top then
local s = math.min(top, math.max(cur, 0) + math.max(top * 1.5, 60) * dt)
root.AssemblyLinearVelocity = Vector3.new(flat.X * s, vel.Y, flat.Z * s)
end
end
end
end
end

-- أزرار المركبة على الشاشة
local pads = {}
do
local defs = {
{ "up", "صعود", 0.86, 0.45 }, { "down", "نزول", 0.86, 0.64 },
{ "fwd", "أمام", 0.14, 0.45 }, { "back", "خلف", 0.14, 0.64 },
{ "boost", "تسريع", 0.70, 0.80 },
}
for _, d in ipairs(defs) do
local key = d[1]
local b = make("TextButton", {
Name = "skrob_Veh_" .. key, Size = UDim2.fromOffset(62, 62), AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(d[3], d[4]), BackgroundColor3 = THEME.RowSel, BackgroundTransparency = 0.15,
Text = d[2], TextColor3 = THEME.Text, TextSize = 16, Font = FONT, AutoButtonColor = false,
ZIndex = 3501, Visible = false,
}, gui)
addCorner(b, 31)
addStroke(b, THEME.Accent, 1.5, 0.3)
b.InputBegan:Connect(function(input)
if isPtr(input) then
vf[key] = true
b.BackgroundColor3 = THEME.Accent
end
end)
b.InputEnded:Connect(function(input)
if isPtr(input) then
vf[key] = false
b.BackgroundColor3 = THEME.RowSel
end
end)
pads[key] = b
end
end

-- الحذف: يحذف اللي في منتصف الشاشة (الجدار، الشجرة، أي مجسم)
local delHist = {}
local function underChar(inst)
local m = inst
while m and m ~= workspace do
if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then return true end
m = m.Parent
end
return false
end
local function deleteAhead()
local cam = workspace.CurrentCamera
if not cam then return end
local vs = cam.ViewportSize
local ray = cam:ViewportPointToRay(vs.X / 2, vs.Y / 2)
local ignore = {}
if getCharacter() then ignore[#ignore + 1] = getCharacter() end
local seat = getVeh()
if seat then
local m = seat:FindFirstAncestorOfClass("Model")
while m and m.Parent and m.Parent:IsA("Model") do m = m.Parent end
if m then ignore[#ignore + 1] = m end
end
local prm = RaycastParams.new()
prm.FilterType = Enum.RaycastFilterType.Exclude
prm.FilterDescendantsInstances = ignore
local res = workspace:Raycast(ray.Origin, ray.Direction * AM.delRange, prm)
if not res then
notify("ما فيه شي قدامك", "error")
return
end
local inst = res.Instance
if inst:IsA("Terrain") then
local ok = pcall(function()
workspace.Terrain:FillBlock(CFrame.new(res.Position + ray.Direction * 4), Vector3.new(16, 16, 16), Enum.Material.Air)
end)
if ok then notify("تم حذف جزء من التضاريس") else notify("تعذّر حذف التضاريس", "error") end
return
end
if underChar(inst) then
notify("ما أحذف اللاعبين والحيوانات", "error")
return
end
local target = inst
if AM.delModel then
local m = inst:FindFirstAncestorOfClass("Model")
if m and m ~= workspace and not underChar(m) then target = m end
end
local par = target.Parent
local ok = pcall(function() target.Parent = nil end)
if ok then
delHist[#delHist + 1] = { inst = target, parent = par }
if #delHist > 200 then table.remove(delHist, 1) end
notify("تم حذف: " .. target.Name)
else
notify("تعذّر الحذف", "error")
end
end
local function undoDelete()
local e = table.remove(delHist)
if not e then
notify("ما فيه شي محذوف", "error")
return
end
pcall(function() e.inst.Parent = e.parent end)
notify("رجّعت: " .. e.inst.Name)
end
local function restoreAllDeleted()
local n = #delHist
while #delHist > 0 do
local e = table.remove(delHist)
pcall(function() e.inst.Parent = e.parent end)
end
notify(n > 0 and ("تم استرجاع " .. n .. " عنصر") or "ما فيه شي محذوف")
end

local delBtn = make("TextButton", {
Name = "skrob_DeleteBtn", Size = UDim2.fromOffset(74, 74), AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.88), BackgroundColor3 = THEME.Danger, BackgroundTransparency = 0.1,
Text = "حذف", TextColor3 = THEME.Text, TextSize = 20, Font = FONT, AutoButtonColor = false,
ZIndex = 3502, Visible = false,
}, gui)
addCorner(delBtn, 37)
addStroke(delBtn, Color3.fromRGB(255, 130, 140), 1.5, 0.3)
local delDot = make("Frame", {
Name = "skrob_DeleteDot", Size = UDim2.fromOffset(22, 22), AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 3502, Visible = false,
}, gui)
delDot:SetAttribute("skrobNoTheme", true)
addCorner(delDot, 11)
do
local rs = addStroke(delDot, Color3.fromRGB(255, 50, 60), 2, 0)
rs:SetAttribute("skrobNoTheme", true)
local cd = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4),
BackgroundColor3 = Color3.fromRGB(255, 50, 60), ZIndex = 3503,
}, delDot)
cd:SetAttribute("skrobNoTheme", true)
addCorner(cd, 2)
addStroke(cd, Color3.new(1, 1, 1), 1, 0.2)
end
delBtn.Activated:Connect(function() safe("حذف", deleteAhead) end)

-- إظهار/إخفاء الأزرار حسب القسم والمركبة
local function uiStep()
local inAll = T.mode == "all" and amWin ~= nil and not amWin.Visible
local seat = inAll and getVeh() or nil
local flyV = inAll and AM.carFly and seat ~= nil
pads.up.Visible, pads.down.Visible = flyV, flyV
pads.fwd.Visible, pads.back.Visible = flyV, flyV
pads.boost.Visible = inAll and AM.carBoost and not AM.carFly and seat ~= nil
local d = (T.mode == "all") and AM.delBtn
delBtn.Visible = d
delDot.Visible = d
end

local function noclipStep()
local char = getCharacter()
if AM.noclip then
if not char then return end
for _, d in ipairs(char:GetDescendants()) do
if d:IsA("BasePart") then
if ncOrig[d] == nil then ncOrig[d] = d.CanCollide end
d.CanCollide = false
end
end
elseif next(ncOrig) ~= nil then
for p, c in pairs(ncOrig) do
if p.Parent then p.CanCollide = c end
ncOrig[p] = nil
end
end
end

-- ===== الرؤية والإضاءة (قسم الإعدادات في جميع المابات) =====
do
local V = { saved = {}, eff = setmetatable({}, { __mode = "k" }), fov = nil, cc = nil, acc = 0 }
local function anyOn()
return AM.vFog or AM.vBright or AM.vBlur or AM.vClear or AM.vNight or AM.vDay or AM.vShadow or AM.vFov
end
function T.vStep(dt, force)
V.acc += dt
if not force and V.acc < 0.15 then return end
V.acc = 0
local active = anyOn()
if not active and next(V.saved) == nil and V.fov == nil and not next(V.eff) and not V.cc then return end
local want = {}
local function orig(prop)
if V.saved[prop] ~= nil then return V.saved[prop] end
return Lighting[prop]
end
if AM.vFog then want.FogEnd = 100000 end
if AM.vBright then
want.Brightness = AM.vBrightV
local t = AM.vAmbV / 100
want.Ambient = orig("Ambient"):Lerp(Color3.new(1, 1, 1), t)
want.OutdoorAmbient = orig("OutdoorAmbient"):Lerp(Color3.new(1, 1, 1), t)
end
if AM.vNight then
want.Ambient = Color3.new(0.85, 1, 0.85)
want.OutdoorAmbient = Color3.new(0.85, 1, 0.85)
want.Brightness = math.max(AM.vBright and AM.vBrightV or 0, 3)
end
if AM.vDay then want.ClockTime = AM.vTimeV end
if AM.vShadow then want.GlobalShadows = false end
for prop, val in pairs(want) do
if V.saved[prop] == nil then V.saved[prop] = Lighting[prop] end
if Lighting[prop] ~= val then Lighting[prop] = val end
end
for prop, old in pairs(V.saved) do
if want[prop] == nil then
pcall(function() Lighting[prop] = old end)
V.saved[prop] = nil
end
end
for _, child in ipairs(Lighting:GetChildren()) do
if child:IsA("Atmosphere") then
local o = V.eff[child]
if AM.vFog then
if not o then o = { Density = child.Density, Haze = child.Haze }; V.eff[child] = o end
child.Density, child.Haze = 0, 0
elseif o then
child.Density, child.Haze = o.Density, o.Haze
V.eff[child] = nil
end
elseif child:IsA("BlurEffect") or child:IsA("DepthOfFieldEffect") or child:IsA("BloomEffect") or child:IsA("SunRaysEffect") then
local o = V.eff[child]
if AM.vBlur then
if o == nil then o = { Enabled = child.Enabled }; V.eff[child] = o end
child.Enabled = false
elseif o then
child.Enabled = o.Enabled
V.eff[child] = nil
end
end
end
if AM.vClear or AM.vNight then
if not (V.cc and V.cc.Parent) then
V.cc = Instance.new("ColorCorrectionEffect")
V.cc.Name = "skrob_AM_CC"
V.cc.Parent = Lighting
end
V.cc.Contrast = AM.vClear and AM.vContrast / 100 or 0
V.cc.Saturation = AM.vClear and AM.vSat / 100 or 0
V.cc.Brightness = AM.vNight and 0.12 or 0
elseif V.cc then
pcall(function() V.cc:Destroy() end)
V.cc = nil
end
local cam = workspace.CurrentCamera
if cam then
if AM.vFov then
if V.fov == nil then V.fov = cam.FieldOfView end
if cam.FieldOfView ~= AM.vFovV then cam.FieldOfView = AM.vFovV end
elseif V.fov ~= nil then
cam.FieldOfView = V.fov
V.fov = nil
end
end
end
end

-- ===== القتال: ايم بوت + رادار اللاعبين =====
do
local Plrs = game:GetService("Players")
local cbRoot = make("Frame", {
Name = "skrob_Combat", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3400,
}, gui)
cbRoot:SetAttribute("skrobNoTheme", true)
T.combatRoot = cbRoot
local circle = make("Frame", {
Name = "FovCircle", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromOffset(300, 300), BackgroundTransparency = 1, ZIndex = 3401, Visible = false,
}, cbRoot)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, circle)
make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5, Transparency = 0.25 }, circle)
local cntLbl = make("TextLabel", {
Name = "KeepColor", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.14, 0),
Size = UDim2.fromOffset(170, 26), BackgroundColor3 = Color3.fromRGB(20, 0, 0), BackgroundTransparency = 0.45,
TextColor3 = Color3.fromRGB(255, 90, 90), TextSize = 17, Font = FONT, Text = "", Visible = false, ZIndex = 3405,
}, cbRoot)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, cntLbl)
local pool = {}
local RED, GREEN = Color3.fromRGB(255, 70, 70), Color3.fromRGB(70, 230, 120)
local function getObj(plr)
local o = pool[plr]
if o then return o end
o = {}
o.line = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = RED, BackgroundTransparency = 0.25,
BorderSizePixel = 0, ZIndex = 3401, Visible = false,
}, cbRoot)
o.mark = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1,
ZIndex = 3403, Visible = false,
}, cbRoot)
make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, o.mark)
o.stroke = make("UIStroke", { Color = RED, Thickness = 2, Transparency = 0 }, o.mark)
o.lbl = make("TextLabel", {
AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -3), Size = UDim2.fromOffset(110, 14),
Name = "KeepColor", BackgroundTransparency = 1, TextColor3 = Color3.new(1, 1, 1), TextSize = 11, Font = FONT,
TextStrokeTransparency = 0.4, ZIndex = 3404, Text = "",
}, o.mark)
pool[plr] = o
return o
end
local function hideObj(o)
o.line.Visible = false
o.mark.Visible = false
end
local function dropObj(plr)
local o = pool[plr]
if o then
pcall(function() o.line:Destroy() end)
pcall(function() o.mark:Destroy() end)
pool[plr] = nil
end
end
track(Plrs.PlayerRemoving:Connect(dropObj))
local function aimPoint(ch)
local head = ch:FindFirstChild("Head")
if AM.cPart == "Head" and head then return head.Position end
if AM.cPart == "Neck" and head then return head.Position - Vector3.new(0, head.Size.Y * 0.6, 0) end
local t = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or ch:FindFirstChild("HumanoidRootPart")
return t and t.Position or (head and head.Position)
end
local rayP = RaycastParams.new()
rayP.FilterType = Enum.RaycastFilterType.Exclude
local function visibleTo(cam, pos, ch)
local ig = { ch }
if getCharacter() then ig[2] = getCharacter() end
rayP.FilterDescendantsInstances = ig
return workspace:Raycast(cam.CFrame.Position, pos - cam.CFrame.Position, rayP) == nil
end
local function cbStep(dt)
local want = T.mode == "all" and (AM.cAim or AM.cRadar or AM.cLines or AM.cMagic)
if not want then
if circle.Visible then circle.Visible = false end
if cntLbl.Visible then cntLbl.Visible = false end
for _, o in pairs(pool) do
if o.mark.Visible or o.line.Visible then hideObj(o) end
end
return
end
if AM.cMagic and (UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonR2)) then
T.mgFire = os.clock()
end
local cam = workspace.CurrentCamera
if not cam then return end
local abs, vp = gui.AbsoluteSize, cam.ViewportSize
if vp.X <= 0 or vp.Y <= 0 then return end
local sx, sy = abs.X / vp.X, abs.Y / vp.Y
local center = abs / 2
local myRoot = getRootPart()
local from = myRoot and myRoot.Position or cam.CFrame.Position
circle.Visible = AM.cAim and AM.cCircle
circle.Size = UDim2.fromOffset(AM.cFov * 2, AM.cFov * 2)
local best, bestD, bestPos = nil, nil, nil
local seen = {}
local inRange = 0
for _, plr in ipairs(Plrs:GetPlayers()) do
if plr ~= player then
local ch = plr.Character
local hrp = ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart or ch:FindFirstChildWhichIsA("BasePart"))
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if hrp and (not hum or hum.Health > 0) then
local dist = (hrp.Position - from).Magnitude
local mate = plr.Team ~= nil and plr.Team == player.Team
if (AM.cRadar or AM.cLines) and dist <= AM.cRadarRange then
inRange += 1
local v, onS = cam:WorldToViewportPoint(hrp.Position)
local vis = onS and v.Z > 0
seen[plr] = true
local o = getObj(plr)
local p = Vector2.new(v.X * sx, v.Y * sy)
if not vis then
-- خارج الشاشة أو خلفك: الخط يتجه له من تحت والعلامة تختفي
if v.Z < 0 then p = center + (center - p) end
local off = p - center
if off.Magnitude < 1 then off = Vector2.new(0, -1) end
local m = 18
local k = math.min(1, (center.X - m) / math.max(math.abs(off.X), 1e-3), (center.Y - m) / math.max(math.abs(off.Y), 1e-3))
p = center + off * k
end
local col = mate and GREEN or RED
o.mark.Position = UDim2.fromOffset(p.X, p.Y)
o.mark.Visible = AM.cRadar and vis
o.stroke.Color = col
o.lbl.Text = plr.Name .. " " .. math.floor(dist) .. "م"
o.lbl.TextColor3 = col
if AM.cLines then
local a = Vector2.new(center.X, abs.Y)
local dv = p - a
local len = dv.Magnitude
o.line.BackgroundColor3 = col
o.line.Position = UDim2.fromOffset((a.X + p.X) / 2, (a.Y + p.Y) / 2)
o.line.Size = UDim2.fromOffset(len, 1)
o.line.Rotation = math.deg(math.atan2(dv.Y, dv.X))
o.line.Visible = true
else
o.line.Visible = false
end
end
if AM.cAim and dist <= AM.cRange and not (AM.cTeam and mate) then
local ap = aimPoint(ch)
if ap then
local v, onS = cam:WorldToViewportPoint(ap)
if onS then
local d = (Vector2.new(v.X * sx, v.Y * sy) - center).Magnitude
if d <= AM.cFov and (bestD == nil or d < bestD) and (not AM.cWall or visibleTo(cam, ap, ch)) then
best, bestD, bestPos = plr, d, ap
end
end
end
end
end
end
end
for plr, o in pairs(pool) do
if not seen[plr] then hideObj(o) end
end
local showCnt = AM.cRadar or AM.cLines
cntLbl.Visible = showCnt
if showCnt then
local t = "اللاعبين: " .. inRange
if cntLbl.Text ~= t then cntLbl.Text = t end
end
if AM.cAim and bestPos then
local a = math.clamp(AM.cStrength / 100, 0.02, 1)
a = 1 - (1 - a) ^ (math.clamp(dt, 0, 0.1) * 60)
local cf = cam.CFrame
cam.CFrame = cf:Lerp(CFrame.lookAt(cf.Position, bestPos), a)
end
end
-- الطلقة السحرية على اللاعبين (مدى 3000)
T.PMAGIC_RANGE = 3000
function T.playerMagicTarget()
local now = os.clock()
if now - (T.pmT or 0) < 0.05 then return T.pmV end
T.pmT, T.pmV = now, nil
local cam = workspace.CurrentCamera
if not cam then return nil end
local look = cam.CFrame.LookVector
local from = cam.CFrame.Position
local best, bestDot
for _, plr in ipairs(Plrs:GetPlayers()) do
if plr ~= player then
local ch = plr.Character
local hrp = ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart or ch:FindFirstChildWhichIsA("BasePart"))
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if hrp and (not hum or hum.Health > 0) and not (AM.cTeam and plr.Team ~= nil and plr.Team == player.Team) then
local off = hrp.Position - from
local d = off.Magnitude
if d > 1 and d <= T.PMAGIC_RANGE then
local dot = look:Dot(off.Unit)
if not bestDot or dot > bestDot then best, bestDot = ch, dot end
end
end
end
end
if best then
local hrp = best:FindFirstChild("HumanoidRootPart") or best.PrimaryPart or best:FindFirstChildWhichIsA("BasePart")
T.pmV = { inst = best, root = hrp, pos = aimPoint(best) or hrp.Position }
end
return T.pmV
end
function T.amMagicWrap()
local MG = (typeof(_G) == "table") and _G or nil
local M = MG and MG.skrob_Magic
if not M or not M.get or M.amWrapped == M.get then return end
local base = M.get
local w = function()
if T.mode == "all" then
if not AM.cMagic then return nil end
if os.clock() - (T.mgFire or 0) > 0.7 then return nil end
return T.playerMagicTarget()
end
return base()
end
M.get = w
M.amWrapped = w
end
pcall(function() RunService:UnbindFromRenderStep("skrob_Combat") end)
RunService:BindToRenderStep("skrob_Combat", Enum.RenderPriority.Camera.Value + 1, function(dt)
local okc, errc = pcall(cbStep, dt)
if not okc and not T.cbErr then
T.cbErr = true
warn("[skrob] combat: " .. tostring(errc))
notify("خطأ في القتال: " .. tostring(errc), "error", 8)
end
end)
track({ Disconnect = function() pcall(function() RunService:UnbindFromRenderStep("skrob_Combat") end) end })
end

-- ===== كشف أماكن اللاعبين: تغطية حمراء كاملة تظهر من خلف الجدران =====
-- ===== توقف فوري عند ترك الحركة (يشتغل تلقائيًا مع تشغيل السرعة) =====
do
local hlMap = {}
local chAcc = 0
local MAX_HL = 30 -- حد Roblox: 31 Highlight تُرسم بنفس الوقت، فنغطي الأقرب أولاً
function T.chamsClear()
for plr, hl in pairs(hlMap) do
pcall(function() hl:Destroy() end)
hlMap[plr] = nil
end
end
local function chamsStep()
if not (T.mode == "all" and AM.cChams) then
if next(hlMap) then T.chamsClear() end
return
end
local myRoot = getRootPart()
local from = myRoot and myRoot.Position
local list = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= player then
local ch = plr.Character
local hrp = ch and (ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart)
local hum = ch and ch:FindFirstChildOfClass("Humanoid")
if ch and hrp and ch.Parent and (not hum or hum.Health > 0) then
list[#list + 1] = { plr = plr, ch = ch, d = from and (hrp.Position - from).Magnitude or 0 }
end
end
end
table.sort(list, function(a, b) return a.d < b.d end)
local keep = {}
for i, it in ipairs(list) do
if i > MAX_HL then break end
keep[it.plr] = true
local hl = hlMap[it.plr]
if not hl or hl.Parent ~= it.ch then
if hl then pcall(function() hl:Destroy() end) end
hl = Instance.new("Highlight")
hl.Name = "skrob_Chams"
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.FillColor = Color3.fromRGB(255, 40, 40)
hl.FillTransparency = 0.3
hl.OutlineColor = Color3.fromRGB(120, 0, 0)
hl.OutlineTransparency = 0
hl.Adornee = it.ch
hl.Parent = it.ch
hlMap[it.plr] = hl
end
end
for plr, hl in pairs(hlMap) do
if not keep[plr] then
pcall(function() hl:Destroy() end)
hlMap[plr] = nil
end
end
end
local function snapStep()
if not AM.speedOn or T.mode ~= "all" or AM.flyOn then return end
local hum, root = getHumanoid(), getRootPart()
if not hum or not root or hum.Health <= 0 or hum.SeatPart or hum.PlatformStand then return end
local st = hum:GetState()
if st == Enum.HumanoidStateType.Climbing or st == Enum.HumanoidStateType.Swimming
or st == Enum.HumanoidStateType.Seated or st == Enum.HumanoidStateType.Dead then return end
local v = root.AssemblyLinearVelocity
if hum.MoveDirection.Magnitude <= 0.05 and hum.FloorMaterial ~= Enum.Material.Air then
root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
end
end
track(RunService.Heartbeat:Connect(function(dt)
chAcc += dt
if chAcc >= 0.25 then
chAcc = 0
pcall(chamsStep)
end
pcall(snapStep)
end))
track({ Disconnect = function() pcall(T.chamsClear) end })
end

track(RunService.Heartbeat:Connect(function(dt)
pcall(moveStats)
pcall(T.vStep, dt)
if AM.flyOn then pcall(flyStep) elseif fly.bv or fly.bg then pcall(flyOff) end
if AM.skyWalk then pcall(skyStep) elseif sky.part then pcall(skyOff) end
if AM.climb then pcall(climbStep) end
if AM.god then pcall(godStep) elseif godHum then pcall(godOff) end
if AM.noKnock then pcall(knockStep) elseif knockHum then pcall(knockOff) end
if AM.autoHit then pcall(hitStep) elseif hitRing then pcall(hitOff) end
if AM.noHunger or AM.noThirst then pcall(needStep) end
if AM.carFly or AM.carBoost then pcall(vehStep, dt) end
pcall(uiStep)
end))
track(RunService.Stepped:Connect(function() pcall(noclipStep) end))
track(UserInputService.JumpRequest:Connect(function()
if not AM.infJump then return end
local hum = getHumanoid()
if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end))
local function resetAM()
AM.speedOn, AM.jumpOn, AM.flyOn, AM.noclip, AM.skyWalk, AM.climb, AM.infJump = false, false, false, false, false, false, false
AM.god, AM.noKnock, AM.noHunger, AM.noThirst = false, false, false, false
AM.autoHit = false
pcall(function() T.Drone.stop() T.Drone.clearBeacons() T.Drone.setItems(false) end)
AM.carBoost, AM.carFly, AM.delBtn = false, false, false
AM.vFog, AM.vBright, AM.vBlur, AM.vClear, AM.vNight, AM.vDay, AM.vShadow, AM.vFov = false, false, false, false, false, false, false, false
pcall(T.vStep, 1, true)
AM.cAim, AM.cRadar, AM.cLines, AM.cMagic = false, false, false, false
AM.cChams = false
pcall(function() if T.chamsClear then T.chamsClear() end end)
for k in pairs(vf) do vf[k] = false end
pcall(godOff)
pcall(knockOff)
pcall(hitOff)
pcall(moveStats)
pcall(flyOff)
pcall(skyOff)
pcall(noclipStep)
pcall(function() if T.X then T.X.resetAll() end end)
end
T.resetAM = resetAM
local AM_KEYS = { "speedOn", "jumpOn", "infJump", "flyOn", "noclip", "skyWalk", "climb", "god", "noKnock", "autoHit", "hitMobs", "noHunger", "noThirst", "carBoost", "carFly", "delBtn", "vFog", "vBright", "vBlur", "vClear", "vNight", "vDay", "vShadow", "vFov", "cAim", "cRadar", "cLines", "cMagic", "cChams" }
function T.snapAM()
local sv = {}
for _, k in ipairs(AM_KEYS) do
if AM[k] then sv[k] = true end
end
T.amSaved = sv
end
function T.restoreAM()
local sv = T.amSaved
T.amSaved = nil
if not sv then return end
for k in pairs(sv) do AM[k] = true end
end
local DHAB_SKIP = { ["الشات"] = true, ["معلومات"] = true }
local DHAB_SET_KEEP = { ["الرؤية والإضاءة"] = true, ["إزالة العوائق"] = true }
local function dhabSkip(r)
if DHAB_SKIP[r.page] then return true end
if r.page == "الإعدادات" and not DHAB_SET_KEEP[r.sec] then return true end
return false
end
function T.snapDhab()
local sv = {}
T.quietNotify = true
for _, r in ipairs(T.toggleReg or {}) do
if not dhabSkip(r) then
local okG, on = pcall(r.get)
if okG and on == true then
sv[#sv + 1] = r
pcall(r.set, false)
end
end
end
T.quietNotify = false
T.dhabSaved = sv
end
function T.restoreDhab()
local sv = T.dhabSaved
T.dhabSaved = nil
if not sv then return end
T.quietNotify = true
for _, r in ipairs(sv) do pcall(r.set, true) end
T.quietNotify = false
end
track({ Disconnect = resetAM })

-- ===== الانتقال الفوري لمكان محفوظ =====
-- ينقل مباشرة، وإذا اللعبة رجّعتك يحوّل تلقائياً للتنقل السريع تحت الأرض (نفس سكربت الضبان)
local tpBusy = false
local function instantTp(p)
local char, root = getCharacter(), getRootPart()
if not char or not root then
notify("الشخصية غير متوفرة", "error")
return
end
if tpBusy then
notify("انتظر ينتهي الانتقال الحالي", "error")
return
end
tpBusy = true
local dest = Vector3.new(p.x, p.y, p.z)
local target = dest + Vector3.new(0, 6, 0)
task.spawn(function()
local okRun, errRun = pcall(function()
local far = (root.Position - dest).Magnitude > 1200
local okS, streaming = pcall(function() return workspace.StreamingEnabled end)
if okS and streaming == true then
if far then
pcall(function() player:RequestStreamAroundAsync(target, 4) end)
else
task.spawn(function() pcall(function() player:RequestStreamAroundAsync(target, 2) end) end)
end
end
local function current()
local hum = getHumanoid()
local seat = hum and hum.SeatPart
if seat then
local m = seat:FindFirstAncestorOfClass("Model")
while m and m.Parent and m.Parent:IsA("Model") do m = m.Parent end
local rp = seat.AssemblyRootPart or seat
if m and rp then return m, rp end
end
return getCharacter(), getRootPart()
end
local function place()
local obj, rp = current()
if not obj or not rp then return nil end
local pv = obj:GetPivot()
local cf = CFrame.new(target) * (pv - pv.Position)
pcall(function() obj:PivotTo(cf) end)
if obj == getCharacter() then pcall(function() rp.CFrame = cf end) end
pcall(function()
rp.AssemblyLinearVelocity = Vector3.zero
rp.AssemblyAngularVelocity = Vector3.zero
end)
return obj, rp
end
local obj0, rp0 = place()
if not rp0 then return end
-- نراقب نص ثانية: إذا اللعبة رجّعتك نحوّل للتنقل السريع
local t0 = os.clock()
while os.clock() - t0 < 0.6 do
RunService.Heartbeat:Wait()
local _, r2 = current()
if r2 then pcall(function() r2.AssemblyLinearVelocity = Vector3.zero end) end
end
local _, r3 = current()
local dist = r3 and (r3.Position - target).Magnitude or math.huge
if dist > 40 then
if T.smoothTravel then
local okT, started = pcall(T.smoothTravel, dest, p.name, nil, nil, true)
if okT and started then
notify("اللعبة رجّعتك، حوّلت للتنقل السريع: " .. p.name)
else
notify("تعذّر الانتقال", "error")
end
else
notify("تعذّر الانتقال", "error")
end
return
end
-- نثبّت الموقع لين تتحمل الأرض تحتك
local holdMin = far and 4 or 2.5
local t1 = os.clock()
while os.clock() - t1 < 10 do
RunService.Heartbeat:Wait()
local o2, r4 = current()
if not r4 then break end
if (r4.Position - target).Magnitude > 4 then place() end
pcall(function() r4.AssemblyLinearVelocity = Vector3.zero end)
if os.clock() - t1 >= holdMin then
local prm = RaycastParams.new()
prm.FilterType = Enum.RaycastFilterType.Exclude
local ig = {}
if getCharacter() then ig[#ig + 1] = getCharacter() end
if o2 then ig[#ig + 1] = o2 end
prm.FilterDescendantsInstances = ig
if workspace:Raycast(r4.Position, Vector3.new(0, -80, 0), prm) then break end
end
end
notify("وصلت: " .. p.name)
end)
tpBusy = false
if not okRun then
warn("[skrob] instantTp: " .. tostring(errRun))
notify("تعذّر الانتقال", "error")
end
end)
end

-- ===== النافذة الجديدة =====
local amW = W
amWin = make("Frame", {
Name = "AllMapsWindow", Size = UDim2.fromOffset(amW, H),
Position = UDim2.fromOffset(math.max((view.X - amW) / 2, 0), math.max((view.Y - H) / 2, 0)),
BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = state.bgTransparency,
ClipsDescendants = true, Visible = false, Active = true,
}, gui)
addCorner(amWin, 20)
do
local ws = addStroke(amWin, Color3.fromRGB(50, 180, 80), 1.8, 0.1)
make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(70, 200, 90), Color3.fromRGB(30, 130, 55)), Rotation = 45 }, ws)
end
addGradient(amWin, THEME.Bg, THEME.BgMid, 135)
make("UIScale", { Scale = state.userScale }, amWin)
local amHeader = make("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Active = true }, amWin)
make("TextLabel", {
Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -70, 1, 0), BackgroundTransparency = 1,
Text = "skrob  |  سكربت لجميع المابات", TextColor3 = THEME.Text, TextSize = 19, Font = FONT,
TextXAlignment = Enum.TextXAlignment.Left,
}, amHeader)
local amClose = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(34, 34),
BackgroundColor3 = THEME.Danger, BackgroundTransparency = 0.1, Text = "", AutoButtonColor = false,
}, amHeader)
addCorner(amClose, 17)
do
local ic = T.icon("close", amClose, 16, Color3.new(1, 1, 1))
ic.AnchorPoint = Vector2.new(0.5, 0.5)
ic.Position = UDim2.fromScale(0.5, 0.5)
end
amClose.Activated:Connect(function() amWin.Visible = false end)
do
local wide = amW >= 420
local sw = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0),
Size = UDim2.fromOffset(wide and 104 or 34, 30), BackgroundColor3 = THEME.RowSel, BackgroundTransparency = 0.05,
Text = wide and "تغيير القسم" or "⇄", TextColor3 = THEME.Text, TextSize = wide and 15 or 18, Font = FONT, AutoButtonColor = false,
}, amHeader)
addCorner(sw, 15)
addStroke(sw, THEME.Accent, 1, 0.4)
sw.Activated:Connect(function() safe("تغيير القسم", function() T.showLauncher() end) end)
end
do
local amStart
makeDragger(amHeader, function() amStart = amWin.Position end, function(d)
amWin.Position = UDim2.fromOffset(amStart.X.Offset + d.X, amStart.Y.Offset + d.Y)
clampFrame(amWin)
end)
end
do
local rh = make("TextButton", {
AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -4), Size = UDim2.fromOffset(26, 26),
BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.2, Text = "", AutoButtonColor = false, Active = true, ZIndex = 20,
}, amWin)
addCorner(rh, 9)
addStroke(rh, THEME.Accent, 1, 0.5)
local ric = T.icon("grip", rh, 16, THEME.Text)
ric.AnchorPoint = Vector2.new(0.5, 0.5)
ric.Position = UDim2.fromScale(0.5, 0.5)
local rs0
makeDragger(rh, function() rs0 = amWin.Size end, function(d)
local usc = amWin:FindFirstChildOfClass("UIScale")
local sc = usc and usc.Scale or 1
amWin.Size = UDim2.fromOffset(
math.clamp(rs0.X.Offset + d.X / sc, 340, 800),
math.clamp(rs0.Y.Offset + d.Y / sc, 260, 700))
clampFrame(amWin)
end)
end
local AMSB = SB
local amSide = make("ScrollingFrame", {
Position = UDim2.fromOffset(8, 54), Size = UDim2.new(0, AMSB, 1, -62), BackgroundTransparency = 1,
BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y,
CanvasSize = UDim2.new(), ElasticBehavior = Enum.ElasticBehavior.Never,
}, amWin)
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, amSide)
local amContent = make("Frame", {
Position = UDim2.fromOffset(AMSB + 16, 54), Size = UDim2.new(1, -(AMSB + 24), 1, -62), BackgroundColor3 = THEME.Panel,
}, amWin)
addCorner(amContent, 18)
addStroke(amContent, THEME.Line, 1, 0.6)
local amPages, amNav, amCur = {}, {}, nil
local function amShow(name)
amCur = name
for n, pg in pairs(amPages) do
local on = (n == name)
pg.Visible = on
local b = amNav[n]
b.BackgroundTransparency = on and 0 or 1
local ind = b:FindFirstChild("Ind")
if ind then ind.BackgroundTransparency = on and 0 or 1 end
end
end
local function amNewPage(name, icon)
local btn = make("TextButton", {
Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = THEME.RowSel, BackgroundTransparency = 1,
AutoButtonColor = false, Text = "", LayoutOrder = nextOrder(),
}, amSide)
addCorner(btn, 14)
addGradient(btn, Color3.new(1, 1, 1), Color3.fromRGB(176, 205, 250), 0)
local ind = make("Frame", {
Name = "Ind", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(3, 24),
BackgroundColor3 = THEME.Cyan, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
}, btn)
addCorner(ind, 2)
local ic = T.icon(icon, btn, 22, THEME.Text, THEME.Cyan)
ic.AnchorPoint = Vector2.new(0.5, 0.5)
ic.Position = UDim2.new(0, 22, 0.5, 0)
make("TextLabel", {
Position = UDim2.fromOffset(40, 0), Size = UDim2.new(1, -44, 1, 0), BackgroundTransparency = 1,
Text = name, TextSize = 17, Font = FONT, TextColor3 = THEME.Text, TextXAlignment = Enum.TextXAlignment.Left,
}, btn)
local pg = make("ScrollingFrame", {
Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1,
BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.Accent,
AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false,
ScrollingDirection = Enum.ScrollingDirection.Y, ElasticBehavior = Enum.ElasticBehavior.Never,
}, amContent)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, pg)
make("UIPadding", {
PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 12),
PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10),
}, pg)
amPages[name], amNav[name] = pg, btn
btn.Activated:Connect(function() amShow(name) end)
return pg
end
local page

-- زر الدخول في قسم المعلومات
local infoPageFrame = pages["معلومات"]
if infoPageFrame then
createButton(infoPageFrame, "{widgets}اطلع وغيّر القسم", function() T.showLauncher() end)
if searchables[#searchables] then searchables[#searchables].page = "معلومات" end
end

local startN = #searchables
T.parseNum = function(t)
t = tostring(t)
for i, ch in ipairs({ "٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩" }) do t = string.gsub(t, ch, tostring(i - 1)) end
t = string.gsub(t, "٫", ".")
return tonumber(t)
end
do
local okA, np = pcall(amNewPage, "الأخبار", "mail")
if okA and np and T.News then
local hb = T.News.headerBtn(amHeader, (amW >= 420 and 104 or 34) + 60, function() amShow("الأخبار") end)
if amNav["الأخبار"] then amNav["الأخبار"].Visible = false end
T.News.attach(np, hb)
T.News.addBadge(hb, "float")
end
end
page = amNewPage("اللاعب", "bolt")
section(page, "السرعة")
createToggle(page, "تشغيل السرعة", function() return AM.speedOn end, function(v) AM.speedOn = v end)
createSlider(page, "سرعة اللاعب", function() return AM.speed end, function(v) AM.speed = v end,
16, 2000, 10, function(v) return v <= 16 and "عادي" or tostring(v) end)
createInput(page, "اكتب السرعة بنفسك", "مثال 120", function(t)
local n = T.parseNum(t)
if not n then notify("اكتب رقم صحيح", "error") return end
AM.speed = math.clamp(n, 1, 10000)
AM.speedOn = true
refreshAll()
notify("السرعة: " .. AM.speed)
end)
section(page, "القفز")
createToggle(page, "تشغيل القفز", function() return AM.jumpOn end, function(v) AM.jumpOn = v end)
createSlider(page, "قوة القفز (المدى)", function() return AM.jump end, function(v) AM.jump = v end,
50, 1000, 10, function(v) return v <= 50 and "عادي" or tostring(v) end)
createInput(page, "اكتب قوة القفز بنفسك", "مثال 150", function(t)
local n = T.parseNum(t)
if not n then notify("اكتب رقم صحيح", "error") return end
AM.jump = math.clamp(n, 1, 10000)
AM.jumpOn = true
refreshAll()
notify("قوة القفز: " .. AM.jump)
end)
createToggle(page, "قفز لا نهائي", function() return AM.infJump end, function(v) AM.infJump = v end)
section(page, "الحركة")
createToggle(page, "طيران اللاعب", function() return AM.flyOn end, function(v) AM.flyOn = v end)
createSlider(page, "سرعة الطيران", function() return AM.flySpeed end, function(v) AM.flySpeed = v end,
10, 500, 10, function(v) return tostring(v) end)
createToggle(page, "اختراق الجدران", function() return AM.noclip end, function(v) AM.noclip = v end)
createToggle(page, "المشي في السماء (ما يطيح اللاعب)", function() return AM.skyWalk end, function(v) AM.skyWalk = v end)
createToggle(page, "تسلق الجدران", function() return AM.climb end, function(v) AM.climb = v end)
createSlider(page, "سرعة التسلق", function() return AM.climbSpeed end, function(v) AM.climbSpeed = v end,
10, 150, 5, function(v) return tostring(v) end)
-- ملاحظة: T.X يتجهّز بعد بناء هذي الصفحة، فالخيار يقرأ T.X وقت الاستخدام بدل وقت البناء (كان السبب إنه ما يظهر)
createToggle(page, "انتقال اللاعب عبر اللمس (المس أي مكان فتنتقل له)", function() return T.X ~= nil and T.X.opt.tpTouch == true end, function(v)
if T.X then
T.X.opt.tpTouch = v
else
notify("الميزة لسا ما جهزت، جرّب بعد ثواني", "error")
end
end)
section(page, "الحماية")
createToggle(page, "اللاعب ما يموت", function() return AM.god end, function(v) AM.god = v end)
createToggle(page, "تحمل الصدمات", function() return AM.noKnock end, function(v) AM.noKnock = v end)
createToggle(page, "الضرب التلقائي (دائرة المدى تحتك)", function() return AM.autoHit end, function(v) AM.autoHit = v end)
createSlider(page, "مدى الضرب التلقائي (حجم الدائرة)", function() return AM.hitRange end, function(v) AM.hitRange = v end,
5, 300, 5, function(v) return v .. " م" end)
createToggle(page, "الضرب التلقائي يشمل الكائنات الحية (غير اللاعبين)", function() return AM.hitMobs end, function(v) AM.hitMobs = v end)
createToggle(page, "بدون جوع", function() return AM.noHunger end, function(v) AM.noHunger = v end)
createToggle(page, "بدون عطش", function() return AM.noThirst end, function(v) AM.noThirst = v end)
createButton(page, "فحص قيم الجوع والعطش", function() needReport() end)
page = amNewPage("المركبة", "car")
section(page, "مزايا المركبة")
createToggle(page, "تسريع المركبة", function() return AM.carBoost end, function(v)
AM.carBoost = v
if v then AM.carFly = false end
end)
createSlider(page, "سرعة المركبة (حتى 1000)", function() return AM.carSpeed end, function(v) AM.carSpeed = v end,
50, 1000, 10, function(v) return tostring(v) end)
createToggle(page, "طيران المركبة", function() return AM.carFly end, function(v)
AM.carFly = v
if v then AM.carBoost = false end
end)
createSlider(page, "سرعة طيران المركبة", function() return AM.carFlySpeed end, function(v) AM.carFlySpeed = v end,
20, 1000, 10, function(v) return tostring(v) end)
page = amNewPage("الحذف", "trash")
section(page, "ميزة الحذف")
createToggle(page, "زر الحذف على الشاشة", function() return AM.delBtn end, function(v) AM.delBtn = v end)
createButton(page, "حذف ما أمامي", function() deleteAhead() end)
createButton(page, "تراجع عن آخر حذف", function() undoDelete() end)
createButton(page, "استرجاع كل المحذوف", function() restoreAllDeleted() end)
createToggle(page, "حذف المجسم كامل (بدل الجزء)", function() return AM.delModel end, function(v) AM.delModel = v end)
createSlider(page, "مدى الحذف", function() return AM.delRange end, function(v) AM.delRange = v end,
50, 2000, 50, function(v) return tostring(v) end)
page = amNewPage("التنقل", "navigate")
section(page, "التنقل وحفظ الأماكن")
local nameBox = createTextField(page, "اسم المكان", "اكتب اسم المكان")
createButton(page, "حفظ مكاني", function()
local root = getRootPart()
if not root then
notify("الشخصية غير متوفرة", "error")
return
end
local name = string.gsub(nameBox.Text, "^%s+", "")
name = string.gsub(name, "%s+$", "")
if name == "" then name = "مكان " .. (#places + 1) end
local pos = root.Position
places[#places + 1] = { name = name, x = pos.X, y = pos.Y, z = pos.Z }
selected = #places
nameBox.Text = ""
savePlaces()
notify("تم حفظ: " .. name)
end)
local function deletePlace(k)
local p = places[k]
if not p then return false end
table.remove(places, k)
if selected > k then selected -= 1 end
selected = math.clamp(selected, 1, math.max(#places, 1))
savePlaces()
notify("تم حذف: " .. p.name)
return true
end
createDynDropdown(page, "الأماكن المحفوظة",
function()
local o = {}
for i, p in ipairs(places) do o[#o + 1] = { key = i, label = p.name .. " | " .. i } end
return o
end,
function() return selected end,
function(k) selected = k end,
function(k)
local p = places[k]
if p then return p.name .. " | " .. k end
return "لا أماكن محفوظة"
end,
deletePlace)
createButton(page, "{navigate}انتقال فوري", function()
local p = places[selected]
if not p then
notify("اختر مكان محفوظ أولاً", "error")
return
end
instantTp(p)
end)
section(page, "الأقسام")
createButton(page, "{village}الدخول لقسم صيد الضبان", function() T.allBack() end)
createButton(page, "{widgets}اطلع وغيّر القسم", function() T.showLauncher() end)
-- ===== المسيرة: كاميرا كشف طيران بشاحن (محلية: تظهر عندك أنت فقط) =====
do
local DR = { held = {}, on = false, conns = {} }
T.Drone = DR
local UIS = UserInputService
local RED = Color3.fromRGB(255, 70, 70)

local function mkBtn(parent, text, anchor, pos, w, h, color, key, onClick)
local b = make("TextButton", {
AnchorPoint = anchor, Position = pos, Size = UDim2.fromOffset(w, h), BackgroundColor3 = color or THEME.Row,
BackgroundTransparency = 0.15, Text = text, TextColor3 = THEME.Text, TextSize = 17, Font = FONT,
AutoButtonColor = false, ZIndex = 3720,
}, parent)
addCorner(b, 14)
addStroke(b, color == THEME.Danger and Color3.fromRGB(255, 130, 140) or THEME.Accent, 1.5, 0.35)
if key then
b.InputBegan:Connect(function(input)
local t = input.UserInputType
if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
DR.held[key] = true
b.BackgroundTransparency = 0
input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
DR.held[key] = false
b.BackgroundTransparency = 0.15
end
end)
end
end)
end
if onClick then b.Activated:Connect(function() safe(text, onClick) end) end
return b
end

local ORANGE = Color3.fromRGB(255, 140, 0)

function DR.setNight(on)
DR.night = on
if on then
if not DR.lsave then
DR.lsave = { b = Lighting.Brightness, a = Lighting.Ambient, o = Lighting.OutdoorAmbient, e = Lighting.ExposureCompensation }
end
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(70, 190, 90)
Lighting.OutdoorAmbient = Color3.fromRGB(70, 190, 90)
Lighting.ExposureCompensation = 0.8
if not DR.cc then
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "skrob_NightVision"
cc.TintColor = Color3.fromRGB(150, 255, 150)
cc.Saturation = -0.5
cc.Contrast = 0.15
cc.Brightness = 0.1
cc.Parent = Lighting
DR.cc = cc
end
else
local ls = DR.lsave
if ls then
Lighting.Brightness, Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ExposureCompensation = ls.b, ls.a, ls.o, ls.e
DR.lsave = nil
end
if DR.cc then pcall(function() DR.cc:Destroy() end) DR.cc = nil end
for _, h in pairs(DR.hl or {}) do pcall(function() h:Destroy() end) end
DR.hl = {}
end
if DR.nvOverlay then DR.nvOverlay.Visible = on end
if DR.nvBtn then
DR.nvBtn.Text = on and "رؤية ليلية: شغّال" or "رؤية ليلية"
DR.nvBtn.BackgroundColor3 = on and THEME.On or THEME.RowSel
end
end

function DR.setRadar(on)
DR.radar = on
if DR.radarBtn then
DR.radarBtn.Text = on and "الرادار: شغّال" or "الرادار: مطفي"
DR.radarBtn.BackgroundColor3 = on and THEME.On or THEME.RowSel
end
end

function DR.newMark(plr)
local RC = Color3.fromRGB(255, 40, 40)
local bb = make("BillboardGui", {
Name = "skrob_RadarName", Size = UDim2.fromOffset(150, 12), StudsOffset = Vector3.new(0, 3.2, 0), AlwaysOnTop = true,
LightInfluence = 0, ResetOnSpawn = false,
}, DR.sg)
local lbl = make("TextLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = plr.DisplayName, TextColor3 = Color3.new(1, 1, 1),
TextSize = 9, Font = FONT,
}, bb)
lbl.TextStrokeColor3 = Color3.fromRGB(150, 0, 0)
lbl.TextStrokeTransparency = 0.35
local line = Instance.new("BoxHandleAdornment")
line.Name = "skrob_RadarLine"
line.Color3 = RC
line.Transparency = 0.1
line.AlwaysOnTop = true
line.ZIndex = 1
line.Size = Vector3.new(0.01, 0.01, 1)
line.Visible = false
line.Adornee = DR.anchor
line.Parent = DR.anchor
return { bb = bb, lbl = lbl, line = line }
end

-- رادار اللاعبين: اللاعب أحمر فاقع بالكامل ومن خلف الجدران + اسمه ومسافته فوق رأسه + خط يوصلك فيه
-- (الاسم والخط مثبّتين على اللاعب نفسه في العالم، فيطابقون مكانه بدقة)
-- (بدون الرادار: الرؤية الليلية تلوّنهم برتقالي حراري)
function DR.updateMarks(cam)
if not DR.ui then return end
local want = DR.radar or DR.night
local nowT = os.clock()
local seen = {}
if not DR.anchor or not DR.anchor.Parent then
local a = Instance.new("Part")
a.Name = "skrob_RadarAnchor"
a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch = true, false, false, false
a.Transparency = 1
a.Size = Vector3.one
a.Parent = workspace
DR.anchor = a
for _, m in pairs(DR.marks) do pcall(function() m.line:Destroy() end) end
DR.marks = {}
end
DR.anchor.CFrame = CFrame.new(DR.pos)
local cf = cam.CFrame
local startRel = cf.Position - DR.pos + cf.LookVector * 4 - cf.UpVector * 1.8
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= player then
local ch = plr.Character
local root = ch and ch:FindFirstChild("HumanoidRootPart")
if root then
seen[plr] = true
local pinged = DR.ping and DR.ping[plr] and DR.ping[plr] > nowT
local hl = DR.hl[plr]
if want or pinged then
if not hl or hl.Parent ~= ch then
if hl then pcall(function() hl:Destroy() end) end
hl = Instance.new("Highlight")
hl.Name = "skrob_Radar"
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.Adornee = ch
hl.Parent = ch
DR.hl[plr] = hl
end
if DR.radar then
hl.FillColor = Color3.fromRGB(255, 0, 0)
hl.FillTransparency = 0
hl.OutlineColor = Color3.fromRGB(255, 60, 60)
hl.OutlineTransparency = 0
elseif pinged then
local fl = math.floor(nowT * 8) % 2 == 0
hl.FillColor = fl and Color3.fromRGB(255, 230, 60) or Color3.fromRGB(255, 80, 0)
hl.FillTransparency = 0.1
hl.OutlineColor = Color3.new(1, 1, 1)
hl.OutlineTransparency = 0
else
hl.FillColor = ORANGE
hl.FillTransparency = 0.25
hl.OutlineColor = Color3.fromRGB(255, 210, 80)
hl.OutlineTransparency = 0
end
elseif hl then
pcall(function() hl:Destroy() end)
DR.hl[plr] = nil
end
-- الاسم والخط
local m = DR.marks[plr]
if DR.radar or pinged then
if not m then
m = DR.newMark(plr)
DR.marks[plr] = m
end
local head = ch:FindFirstChild("Head")
local ref = head or root
if m.bb.Adornee ~= ref then m.bb.Adornee = ref end
m.bb.StudsOffset = Vector3.new(0, head and 1.8 or 3.2, 0)
m.bb.Enabled = true
local dist = (root.Position - DR.pos).Magnitude
m.lbl.Text = plr.DisplayName .. "  " .. math.floor(dist) .. "م"
local targetRel = root.Position - DR.pos
local len = (targetRel - startRel).Magnitude
if not DR.radar then
m.line.Visible = false
elseif len > 0.5 then
local th = math.clamp(dist * 0.0006, 0.008, 0.04)
m.line.Size = Vector3.new(th, th, len)
m.line.CFrame = CFrame.lookAt((startRel + targetRel) / 2, targetRel)
m.line.Visible = true
end
elseif m then
m.bb.Enabled = false
m.line.Visible = false
end
end
end
end
for plr, hl in pairs(DR.hl) do
if not seen[plr] then
pcall(function() hl:Destroy() end)
DR.hl[plr] = nil
end
end
for plr, m in pairs(DR.marks) do
if not seen[plr] then
pcall(function() m.bb:Destroy() m.line:Destroy() end)
DR.marks[plr] = nil
end
end
end

-- ===== اكتشاف أغراض اللاعبين: تظهر فوق اللاعب نفسه برسم الغرض الحقيقي (مجسم ثلاثي الأبعاد) =====
DR.itemTags = {}

function DR.isInvName(nm)
local l = string.lower(nm)
for _, w in ipairs({ "inv", "item", "bag", "backpack", "storage", "hotbar", "حقيب", "غرض", "اغراض", "أغراض" }) do
if string.find(l, w, 1, true) then return true end
end
return false
end

-- كل الأدوات اللي تسمح اللعبة للعميل يشوفها: بيد اللاعب + الحقيبة (إن انرسلت) + مخازن الأغراض
function DR.getItemTools(plr)
local list, seen = {}, {}
local function add(tool, equipped)
if not tool:IsA("Tool") then return end
local e = seen[tool.Name]
if e then
e.n += 1
if equipped then e.eq = true end
return
end
e = { tool = tool, name = tool.Name, n = 1, eq = equipped }
seen[tool.Name] = e
list[#list + 1] = e
end
local ch = plr.Character
if ch then
for _, c in ipairs(ch:GetChildren()) do add(c, true) end
end
local bp = plr:FindFirstChildOfClass("Backpack")
if bp then
for _, c in ipairs(bp:GetChildren()) do add(c, false) end
end
for _, holder in ipairs({ plr, ch }) do
if holder then
for _, c in ipairs(holder:GetChildren()) do
if not c:IsA("Backpack") and not c:IsA("Tool") and DR.isInvName(c.Name) then
for _, d in ipairs(c:GetDescendants()) do add(d, false) end
end
end
end
end
table.sort(list, function(x, y)
if x.eq ~= y.eq then return x.eq end
return x.name < y.name
end)
return list
end

-- يرسم أيقونة الغرض: مجسم حقيقي (ViewportFrame) وإلا صورة الأداة وإلا اسمه
function DR.makeIcon(parent, e, order)
local slot = make("Frame", { Size = UDim2.fromOffset(24, 32), BackgroundTransparency = 1, LayoutOrder = order, ZIndex = 3735 }, parent)
local box = make("TextButton", {
Size = UDim2.fromOffset(24, 24), BackgroundColor3 = Color3.fromRGB(20, 20, 28), BackgroundTransparency = 0.25,
BorderSizePixel = 0, ZIndex = 3735, Text = "", AutoButtonColor = false, Active = true,
}, slot)
box.Activated:Connect(function() DR.takeItem(e.tool) end)
addCorner(box, 8)
addStroke(box, e.eq and Color3.fromRGB(255, 140, 0) or Color3.fromRGB(120, 120, 140), e.eq and 2 or 1, 0)
local drawn = false
pcall(function()
local m = Instance.new("Model")
for _, d in ipairs(e.tool:GetDescendants()) do
if d:IsA("BasePart") then
local c = d:Clone()
if c then
for _, x in ipairs(c:GetDescendants()) do
if x:IsA("BaseScript") or x:IsA("JointInstance") or x:IsA("WeldConstraint") or x:IsA("Constraint") then x:Destroy() end
end
c.Anchored = true
c.Parent = m
end
end
end
if #m:GetChildren() == 0 then
m:Destroy()
return
end
local vp = make("ViewportFrame", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Ambient = Color3.fromRGB(190, 190, 190),
LightColor = Color3.new(1, 1, 1), ZIndex = 3736,
}, box)
local cam = Instance.new("Camera")
cam.FieldOfView = 40
cam.Parent = vp
vp.CurrentCamera = cam
m.Parent = vp
local cf, size = m:GetBoundingBox()
local radius = math.max(size.Magnitude * 0.5, 0.5)
local dist = radius / math.tan(math.rad(cam.FieldOfView / 2)) * 1.1
cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(1, 0.6, 1).Unit * dist, cf.Position)
drawn = true
end)
if not drawn then
local tex = e.tool.TextureId
if tex ~= "" then
make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = tex, ZIndex = 3736 }, box)
else
make("TextLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = string.sub(e.name, 1, 2), TextColor3 = THEME.Text,
TextSize = 10, Font = FONT, ZIndex = 3736,
}, box)
end
end
make("TextLabel", {
Position = UDim2.fromOffset(-4, 25), Size = UDim2.fromOffset(32, 7), BackgroundTransparency = 1, Text = e.name,
TextColor3 = Color3.new(1, 1, 1), TextSize = 6, Font = FONT, TextTruncate = Enum.TextTruncate.AtEnd,
TextStrokeTransparency = 0.3, ZIndex = 3737,
}, slot)
if e.n > 1 then
make("TextLabel", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(24, 0), Size = UDim2.fromOffset(14, 8), BackgroundTransparency = 1,
Text = "×" .. e.n, TextColor3 = Color3.fromRGB(255, 200, 60), TextSize = 7, Font = FONT, TextStrokeTransparency = 0.2,
ZIndex = 3738,
}, box)
end
end

-- يجيب لك نسخة من الغرض بحقيبتك (نسخة محلية عندك أنت: السيرفر ما يعرفها، والأصل يبقى عند صاحبه)
function DR.takeItem(tool)
if not tool or not tool.Parent then
notify("الغرض ما عاد موجود", "error")
return
end
local bp = player:FindFirstChildOfClass("Backpack")
if not bp then
notify("حقيبتك غير متوفرة", "error")
return
end
local ok, c = pcall(function() return tool:Clone() end)
if not ok or not c then
notify("ما قدرت أنسخ الغرض (محمي من اللعبة)", "error")
return
end
c.Parent = bp
notify("🎒 وصلك: " .. tool.Name .. " (نسخة عندك)")
end

function DR.clearItemTags()
for plr, t in pairs(DR.itemTags) do
pcall(function() t.bb:Destroy() end)
DR.itemTags[plr] = nil
end
end

-- يحدّث الأيقونات فوق اللاعبين (تتغير فقط إذا تغيرت أغراضهم)، ويرجع عدد اللاعبين اللي ظهرت أغراضهم
function DR.refreshItems()
if not DR.itemSg then return 0 end
local cam0 = workspace.CurrentCamera
if not cam0 then return 0 end
local origin = cam0.CFrame.Position
local count = 0
local alive = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= player then
local ch = plr.Character
local root = ch and ch:FindFirstChild("HumanoidRootPart")
if root and (root.Position - origin).Magnitude <= 1500 then
local items = DR.getItemTools(plr)
if #items > 0 then
count += 1
alive[plr] = true
local head = ch:FindFirstChild("Head")
local ref = head or root
local parts = {}
for i, e in ipairs(items) do
if i > 8 then break end
parts[#parts + 1] = e.name .. (e.eq and "*" or "") .. e.n
end
local sig = table.concat(parts, "|")
local t = DR.itemTags[plr]
if not t or t.sig ~= sig or t.ref ~= ref or not t.bb.Parent then
if t then pcall(function() t.bb:Destroy() end) end
local n = math.min(#items, 8)
local bb = make("BillboardGui", {
Name = "skrob_ItemsTag", Size = UDim2.fromOffset(n * 26, 60), StudsOffset = Vector3.new(0, head and 1.8 or 3.2, 0),
AlwaysOnTop = true, LightInfluence = 0, ResetOnSpawn = false, Adornee = ref, Active = true,
}, playerGui)
local row = make("Frame", { Size = UDim2.fromOffset(n * 26, 32), BackgroundTransparency = 1 }, bb)
make("UIListLayout", {
FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder,
}, row)
for i = 1, n do DR.makeIcon(row, items[i], i) end
DR.itemTags[plr] = { bb = bb, sig = sig, ref = ref }
end
end
end
end
end
for plr, t in pairs(DR.itemTags) do
if not alive[plr] then
pcall(function() t.bb:Destroy() end)
DR.itemTags[plr] = nil
end
end
return count
end

function DR.setItems(on)
on = on and true or false
if DR.itemsOn == on then return end
DR.itemsOn = on
if DR.itemsBtn then pcall(function() DR.itemsBtn.BackgroundColor3 = on and THEME.On or THEME.RowSel end) end
if on then
DR.itemSg = make("ScreenGui", {
Name = "skrob_ItemsGui", ResetOnSpawn = false, IgnoreGuiInset = true, ScreenInsets = Enum.ScreenInsets.None,
DisplayOrder = 2147483000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)
local n = DR.refreshItems()
if n > 0 then
notify("🎒 ظهرت أغراض " .. n .. " لاعب فوقهم")
else
notify("ما ظهر لي أغراض (ما فيه لاعبين قريبين، أو اللعبة تخفي الأغراض عن العملاء)", "error")
end
local lastT = os.clock()
DR.itemsConn = RunService.Heartbeat:Connect(function()
if os.clock() - lastT < 1 then return end
lastT = os.clock()
pcall(DR.refreshItems)
end)
else
if DR.itemsConn then
pcall(function() DR.itemsConn:Disconnect() end)
DR.itemsConn = nil
end
DR.clearItemTags()
if DR.itemSg then
pcall(function() DR.itemSg:Destroy() end)
DR.itemSg = nil
end
end
end

DR.beacons = {}
DR.beaconN = 0

function DR.setZoom(z)
DR.zoom = math.clamp(z, 1, 10)
end

-- نبضة مسح ناريّة: موجة تكشف كل اللاعبين بمدى معيّن وتخليهم يومضون
function DR.pulse()
if not DR.on then return end
local now = os.clock()
if now < (DR.pulseCd or 0) then
notify("النبضة تحتاج تبريد ثواني", "error")
return
end
DR.pulseCd = now + 4
DR.pulseT = now
DR.shake = 0.6
if DR.flash then
DR.flash.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
DR.flash.BackgroundTransparency = 0.5
TweenService:Create(DR.flash, TweenInfo.new(0.7), { BackgroundTransparency = 1 }):Play()
end
local R = 2000
DR.ping = DR.ping or {}
local n, nearest, nd = 0, nil, nil
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= player then
local r = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
if r then
local d = (r.Position - DR.pos).Magnitude
if d <= R then
DR.ping[plr] = now + 8
n += 1
if not nd or d < nd then nearest, nd = plr, d end
end
end
end
end
if n > 0 then
notify("💥 النبضة رصدت " .. n .. " لاعب — الأقرب " .. nearest.DisplayName .. " " .. math.floor(nd) .. "م")
else
notify("💥 النبضة: ما فيه لاعبين بمدى " .. math.floor(R) .. "م")
end
end

-- علامات نارية: عمود لهب وعنوان بمسافته على المكان اللي تشوفه بالكاميرا (تبقى بعد الخروج من الدرون)
function DR.addBeacon()
local cam = workspace.CurrentCamera
if not cam then return end
local rp = DR.rp or RaycastParams.new()
local res = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 3000, rp)
local pos = res and res.Position or (cam.CFrame.Position + cam.CFrame.LookVector * 150)
DR.beaconN += 1
local idx = DR.beaconN
local pillar = Instance.new("Part")
pillar.Name = "skrob_Beacon"
pillar.Anchored, pillar.CanCollide, pillar.CanQuery, pillar.CanTouch = true, false, false, false
pillar.Material = Enum.Material.Neon
pillar.Color = Color3.fromRGB(255, 110, 0)
pillar.Transparency = 0.25
pillar.Size = Vector3.new(0.7, 80, 0.7)
pillar.CFrame = CFrame.new(pos + Vector3.new(0, 40, 0))
pillar.Parent = workspace
local base = Instance.new("Part")
base.Name = "skrob_BeaconBase"
base.Anchored, base.CanCollide, base.CanQuery, base.CanTouch = true, false, false, false
base.Transparency = 1
base.Size = Vector3.new(2, 2, 2)
base.CFrame = CFrame.new(pos + Vector3.new(0, 1, 0))
base.Parent = workspace
local fire = Instance.new("Fire")
fire.Size = 14
fire.Heat = 10
fire.Color = Color3.fromRGB(255, 140, 0)
fire.SecondaryColor = Color3.fromRGB(255, 40, 0)
fire.Parent = base
local bb = make("BillboardGui", {
Size = UDim2.fromOffset(130, 16), StudsOffset = Vector3.new(0, 44, 0), AlwaysOnTop = true,
LightInfluence = 0, ResetOnSpawn = false, Adornee = pillar,
}, pillar)
local lbl = make("TextLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "🚩 " .. idx, TextColor3 = Color3.fromRGB(255, 200, 60),
TextSize = 12, Font = FONT, TextStrokeTransparency = 0.3,
}, bb)
DR.beacons[#DR.beacons + 1] = { parts = { pillar, base }, lbl = lbl, pos = pos, n = idx }
while #DR.beacons > 5 do
local old = table.remove(DR.beacons, 1)
for _, pt in ipairs(old.parts) do pcall(function() pt:Destroy() end) end
end
if not DR.bconn then
DR.bconn = RunService.Heartbeat:Connect(function()
local c = workspace.CurrentCamera
if not c then return end
for _, b in ipairs(DR.beacons) do
b.lbl.Text = "🚩 " .. b.n .. "  " .. math.floor((b.pos - c.CFrame.Position).Magnitude) .. "م"
end
end)
end
notify("🚩 تم وضع علامة " .. idx)
end

function DR.clearBeacons()
for _, b in ipairs(DR.beacons) do
for _, pt in ipairs(b.parts) do pcall(function() pt:Destroy() end) end
end
DR.beacons = {}
if DR.bconn then
pcall(function() DR.bconn:Disconnect() end)
DR.bconn = nil
end
end

function DR.buildUi()
-- شاشة مستقلة بدون هوامش حتى تنطبق إحداثيات الرادار تماماً على اللاعبين
DR.sg = make("ScreenGui", {
Name = "skrob_DroneGui", ResetOnSpawn = false, IgnoreGuiInset = true, ScreenInsets = Enum.ScreenInsets.None,
DisplayOrder = 2147483647, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)
local ui = make("Frame", {
Name = "skrob_DroneUI", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3700,
}, DR.sg)
-- منطقة السحب: تحريك الكاميرا (يمين/يسار/فوق/تحت)
local pad = make("TextButton", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Active = true, ZIndex = 3701,
}, ui)
pad.InputBegan:Connect(function(input)
local t = input.UserInputType
if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then DR.look = input end
end)
DR.conns[#DR.conns + 1] = UIS.InputChanged:Connect(function(input)
local lk = DR.look
if not lk or DR.exploding then return end
if input == lk or (input.UserInputType == Enum.UserInputType.MouseMovement and lk.UserInputType == Enum.UserInputType.MouseButton1) then
local zs = 0.004 / (DR.zoom or 1)
DR.yaw -= input.Delta.X * zs
DR.pitch = math.clamp(DR.pitch - input.Delta.Y * zs, -1.4, 1.4)
end
end)
DR.conns[#DR.conns + 1] = UIS.InputEnded:Connect(function(input)
local lk = DR.look
if lk and (input == lk or (lk.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then DR.look = nil end
end)
-- طبقة الرؤية الليلية (ضو أخضر) وطبقة علامات اللاعبين
DR.nvOverlay = make("Frame", {
Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(60, 255, 90), BackgroundTransparency = 0.86,
BorderSizePixel = 0, Visible = false, ZIndex = 3705,
}, ui)
DR.markLayer = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3706 }, ui)
DR.conns[#DR.conns + 1] = UIS.InputBegan:Connect(function(input, gp)
if gp or UIS:GetFocusedTextBox() then return end
if input.KeyCode == Enum.KeyCode.N then DR.setNight(not DR.night) end
if input.KeyCode == Enum.KeyCode.X then DR.pulse() end
if input.KeyCode == Enum.KeyCode.C then DR.addBeacon() end
end)
-- أقواس الكاميرا
for _, c in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
local ax, ay = c[1], c[2]
local sx, sy = ax == 0 and 18 or -18, ay == 0 and 18 or -18
for _, sz in ipairs({ UDim2.fromOffset(44, 3), UDim2.fromOffset(3, 44) }) do
make("Frame", {
AnchorPoint = Vector2.new(ax, ay), Position = UDim2.new(ax, sx, ay, sy), Size = sz, BackgroundColor3 = THEME.Cyan,
BackgroundTransparency = 0.15, BorderSizePixel = 0, ZIndex = 3710,
}, ui)
end
end
-- مؤشر المنتصف
for _, sz in ipairs({ UDim2.fromOffset(22, 2), UDim2.fromOffset(2, 22) }) do
make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = sz, BackgroundColor3 = Color3.new(1, 1, 1),
BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 3710,
}, ui)
end
-- REC
local recDot = make("Frame", {
Position = UDim2.fromOffset(30, 30), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = RED, ZIndex = 3710,
}, ui)
addCorner(recDot, 6)
DR.recDot = recDot
DR.recTxt = make("TextLabel", {
Position = UDim2.fromOffset(48, 22), Size = UDim2.fromOffset(120, 28), BackgroundTransparency = 1, Text = "REC 00:00",
TextColor3 = THEME.Text, TextSize = 17, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3710,
}, ui)
DR.infoTxt = make("TextLabel", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -30, 0, 22), Size = UDim2.fromOffset(190, 28), BackgroundTransparency = 1,
Text = "", TextColor3 = THEME.Cyan, TextSize = 15, Font = FONT, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3710,
}, ui)
mkBtn(ui, "خروج", Vector2.new(1, 0), UDim2.new(1, -30, 0, 56), 92, 34, THEME.RowSel, nil, function() DR.stop() end)
DR.nvBtn = mkBtn(ui, "رؤية ليلية", Vector2.new(1, 0), UDim2.new(1, -30, 0, 96), 150, 34, THEME.RowSel, nil, function() DR.setNight(not DR.night) end)
DR.radarBtn = mkBtn(ui, "الرادار", Vector2.new(1, 0), UDim2.new(1, -30, 0, 136), 150, 34, THEME.RowSel, nil, function() DR.setRadar(not DR.radar) end)
DR.setRadar(DR.radar)
DR.ncBtn = mkBtn(ui, "اختراق الجدران", Vector2.new(1, 0), UDim2.new(1, -30, 0, 176), 150, 34, THEME.RowSel, nil, function()
DR.noclip = not DR.noclip
DR.ncBtn.Text = DR.noclip and "اختراق الجدران: شغّال" or "اختراق الجدران"
DR.ncBtn.BackgroundColor3 = DR.noclip and THEME.On or THEME.RowSel
end)
-- ===== «أخرى»: زر دائري صغير فوق جهة اليمين =====
DR.panel = make("Frame", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -232, 0, 66), Size = UDim2.fromOffset(302, 178),
BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.3, BorderSizePixel = 0, Visible = false, ZIndex = 3715,
}, ui)
addCorner(DR.panel, 14)
addStroke(DR.panel, THEME.Accent, 1.5, 0.35)
make("UIPadding", {
PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
}, DR.panel)
make("UIGridLayout", {
CellSize = UDim2.fromOffset(140, 34), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder,
FillDirection = Enum.FillDirection.Horizontal,
}, DR.panel)
local po = 0
local function pbtn(text, color, key, fn)
po += 1
local pb = mkBtn(DR.panel, text, Vector2.zero, UDim2.fromOffset(0, 0), 140, 34, color or THEME.RowSel, key, fn)
pb.LayoutOrder = po
pb.TextTruncate = Enum.TextTruncate.AtEnd
return pb
end
DR.itemsBtn = pbtn("🎒 أغراض اللاعبين", nil, nil, function() DR.setItems(not DR.itemsOn) end)
DR.itemsBtn.BackgroundColor3 = DR.itemsOn and THEME.On or THEME.RowSel
DR.nitroBtn = pbtn("🔥 تيربو", Color3.fromRGB(200, 60, 0), "nitro")
pbtn("🔍 زوم +", nil, nil, function() DR.setZoom((DR.zoom or 1) * 1.6) end)
pbtn("🔍 زوم −", nil, nil, function() DR.setZoom((DR.zoom or 1) / 1.6) end)
pbtn("💥 نبضة", nil, nil, function() DR.pulse() end)
pbtn("🚩 علامة", nil, nil, function() DR.addBeacon() end)
pbtn("مسح العلامات", nil, nil, function() DR.clearBeacons() end)
local otherCircle = make("TextButton", {
AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -232, 0, 14), Size = UDim2.fromOffset(46, 46),
BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.15, Text = "أخرى", TextColor3 = THEME.Text, TextSize = 13,
Font = FONT, AutoButtonColor = false, ZIndex = 3720,
}, ui)
addCorner(otherCircle, 23)
addStroke(otherCircle, THEME.Accent, 1.5, 0.35)
otherCircle.Activated:Connect(function()
DR.panel.Visible = not DR.panel.Visible
otherCircle.BackgroundColor3 = DR.panel.Visible and THEME.On or THEME.Row
end)
-- توهج ناري على حواف الشاشة عند التيربو
DR.fireEdges = {}
local function fireEdge(anchor, pos, size, rot)
local f = make("Frame", {
AnchorPoint = anchor, Position = pos, Size = size, BackgroundColor3 = Color3.fromRGB(255, 110, 0),
BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3706,
}, ui)
make("UIGradient", {
Rotation = rot,
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
}, f)
DR.fireEdges[#DR.fireEdges + 1] = f
end
fireEdge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(0.14, 1), 0)
fireEdge(Vector2.new(1, 0), UDim2.fromScale(1, 0), UDim2.fromScale(0.14, 1), 180)
fireEdge(Vector2.new(0, 1), UDim2.fromScale(0, 1), UDim2.fromScale(1, 0.22), -90)
fireEdge(Vector2.new(0, 0), UDim2.fromScale(0, 0), UDim2.fromScale(1, 0.12), 90)
-- حلقة النبضة
DR.ring = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(0, 0),
BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 3708,
}, ui)
addCorner(DR.ring, 2000)
DR.ringStroke = addStroke(DR.ring, Color3.fromRGB(255, 140, 0), 8, 0)
DR.conns[#DR.conns + 1] = UIS.InputChanged:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseWheel then
DR.setZoom((DR.zoom or 1) * (input.Position.Z > 0 and 1.25 or 0.8))
end
end)
-- أزرار التحكم: يسار (أمام/خلف/دوران) — يمين (صعود/نزول)
local bw, bh, gp = 72, 52, 6
local cx = 24 + bw + gp
-- عصا التحكم (دائرة): اسحب لجهة الحركة أمام/خلف/يمين/يسار
do
local JR = 50
local base = make("TextButton", {
AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 90, 1, -62), Size = UDim2.fromOffset(JR * 2, JR * 2),
BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.35, Text = "", AutoButtonColor = false, Active = true, ZIndex = 3720,
}, ui)
addCorner(base, JR)
addStroke(base, THEME.Accent, 2, 0.3)
local knob = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(52, 52),
BackgroundColor3 = THEME.Accent, BackgroundTransparency = 0.1, BorderSizePixel = 0, ZIndex = 3722,
}, base)
addCorner(knob, 26)
addStroke(knob, THEME.Cyan, 1.5, 0.3)
local function upd(pos)
local c = base.AbsolutePosition + base.AbsoluteSize / 2
local v = (Vector2.new(pos.X, pos.Y) - c) / (JR - 14)
if v.Magnitude > 1 then v = v.Unit end
DR.joyVec = (v.Magnitude < 0.1) and Vector2.zero or v
knob.Position = UDim2.new(0.5, v.X * (JR - 14), 0.5, v.Y * (JR - 14))
end
local function reset()
DR.joy, DR.joyVec = nil, Vector2.zero
knob.Position = UDim2.fromScale(0.5, 0.5)
end
base.InputBegan:Connect(function(input)
local t = input.UserInputType
if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
DR.joy = input
upd(input.Position)
end
end)
DR.conns[#DR.conns + 1] = UIS.InputChanged:Connect(function(input)
local jy = DR.joy
if not jy then return end
if input == jy or (input.UserInputType == Enum.UserInputType.MouseMovement and jy.UserInputType == Enum.UserInputType.MouseButton1) then
upd(input.Position)
end
end)
DR.conns[#DR.conns + 1] = UIS.InputEnded:Connect(function(input)
local jy = DR.joy
if jy and (input == jy or (jy.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)) then reset() end
end)
end
mkBtn(ui, "صعود", Vector2.new(1, 1), UDim2.new(1, -40, 1, -(70 + bh + gp)), bw, bh, THEME.Accent, "up")
mkBtn(ui, "نزول", Vector2.new(1, 1), UDim2.new(1, -40, 1, -70), bw, bh, THEME.Accent, "down")
DR.flash = make("Frame", {
Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3730,
}, ui)
return ui
end

function DR.start()
if DR.on then return end
local char, hum = getCharacter(), getHumanoid()
local root = char and char:FindFirstChild("HumanoidRootPart")
local cam = workspace.CurrentCamera
if not (root and hum and cam) then
notify("ما قدرت أشغّل درون الكشف", "error")
return
end
DR.on, DR.exploding = true, false
DR.root, DR.hum, DR.char = root, hum, char
DR.pos = root.Position + Vector3.new(0, 6, 0)
local lv = cam.CFrame.LookVector
DR.yaw, DR.pitch = math.atan2(-lv.X, -lv.Z), 0
DR.t0, DR.held, DR.look = os.clock(), {}, nil
DR.night, DR.marks, DR.hl, DR.radar, DR.noclip = false, {}, {}, false, false
DR.ping, DR.zoom, DR.shake, DR.pulseT = {}, 1, 0, nil
DR.fov0 = cam.FieldOfView
DR.fovNow = cam.FieldOfView
DR.joy, DR.joyVec = nil, Vector2.zero
DR.vel, DR.yawVel, DR.tiltP, DR.tiltR = Vector3.zero, 0, 0, 0
DR.rp = RaycastParams.new()
DR.rp.FilterType = Enum.RaycastFilterType.Exclude
DR.rp.FilterDescendantsInstances = { char }
DR.camType = cam.CameraType
root.Anchored = true
cam.CameraType = Enum.CameraType.Scriptable
DR.conns = {}
DR.ui = DR.buildUi()
DR.conns[#DR.conns + 1] = RunService.RenderStepped:Connect(function(dt)
local ok, err = pcall(DR.step, dt)
if not ok then
warn("[skrob] drone: " .. tostring(err))
DR.stop()
end
end)
DR.conns[#DR.conns + 1] = hum.Died:Connect(function() DR.stop() end)
if amWin then amWin.Visible = false end
notify("درون الكشف شغّال: اسحب الشاشة للتدوير، WASD / الأزرار للحركة")
end

function DR.step(dt)
if not DR.on then return end
local cam = workspace.CurrentCamera
if not cam then return end
if DR.exploding then
cam.CFrame = CFrame.new(DR.pos) * CFrame.Angles(0, DR.yaw, 0) * CFrame.Angles(DR.pitch, 0, 0)
return
end
local H = DR.held
local typing = UIS:GetFocusedTextBox() ~= nil
local function key(k) return (not typing) and UIS:IsKeyDown(k) end
local f = ((H.fwd or key(Enum.KeyCode.W)) and 1 or 0) - ((H.back or key(Enum.KeyCode.S)) and 1 or 0)
local r = (key(Enum.KeyCode.D) and 1 or 0) - (key(Enum.KeyCode.A) and 1 or 0)
local u = ((H.up or key(Enum.KeyCode.E) or key(Enum.KeyCode.Space)) and 1 or 0) - ((H.down or key(Enum.KeyCode.Q) or key(Enum.KeyCode.LeftShift)) and 1 or 0)
local jv = DR.joyVec or Vector2.zero
f = math.clamp(f - jv.Y, -1, 1)
r = math.clamp(r + jv.X, -1, 1)
local turn = ((H.tr or key(Enum.KeyCode.Right)) and 1 or 0) - ((H.tl or key(Enum.KeyCode.Left)) and 1 or 0)
local nitro = (H.nitro or key(Enum.KeyCode.LeftControl)) and true or false
if nitro and f == 0 and r == 0 then f = 1 end
local sp = (AM.droneSpeed or 60) * (nitro and 8 or 1)
-- دوران سلس (يتسارع ويتباطأ)
DR.yawVel = (DR.yawVel or 0) + (turn * 1.5 - (DR.yawVel or 0)) * (1 - math.exp(-dt * 4))
DR.yaw -= DR.yawVel * dt
local rot = CFrame.Angles(0, DR.yaw, 0)
local dir = rot.LookVector * f + rot.RightVector * r
local target = Vector3.new(0, u * sp * 0.6, 0)
if dir.Magnitude > 0 then target += dir.Unit * sp * math.min(dir.Magnitude, 1) end
-- تسارع تدريجي + انزلاق (زخم) عند ترك الأزرار مثل الدرون الحقيقي
local hasInput = target.Magnitude > 0
local rate = hasInput and 2.6 or 1.3
DR.vel = (DR.vel or Vector3.zero):Lerp(target, 1 - math.exp(-dt * rate))
local move = DR.vel * dt
if move.Magnitude > 1e-4 and not DR.noclip then
local hit = workspace:Raycast(DR.pos, move.Unit * (move.Magnitude + 1.5), DR.rp)
if hit then
-- اصطدام: يوقف الحركة باتجاه الجدار ويرتد قليلاً
DR.vel = DR.vel - hit.Normal * DR.vel:Dot(hit.Normal) * 1.2
move = Vector3.zero
end
end
DR.pos += move
local speedNow = DR.vel.Magnitude
local moving = speedNow > 1
-- ميلان الدرون: يميل للأمام عند التقدم وللجانب عند الانعطاف والحركة الجانبية
local fs, rs = DR.vel:Dot(rot.LookVector) / sp, DR.vel:Dot(rot.RightVector) / sp
local tp = -math.clamp(fs, -1, 1) * 0.18
local tr = -math.clamp(rs, -1, 1) * 0.16 - DR.yawVel * 0.07
local k = 1 - math.exp(-dt * 5)
DR.tiltP = (DR.tiltP or 0) + (tp - (DR.tiltP or 0)) * k
DR.tiltR = (DR.tiltR or 0) + (tr - (DR.tiltR or 0)) * k
-- اهتزاز التحليق الخفيف
local tt = os.clock()
local bob = Vector3.new(math.sin(tt * 1.7) * 0.05, math.sin(tt * 2.3) * 0.12, math.cos(tt * 1.3) * 0.05)
local shk = (nitro and 0.25 or 0) + (DR.shake or 0)
DR.shake = math.max(0, (DR.shake or 0) - dt * 1.5)
local shv = shk > 0 and Vector3.new((math.random() - 0.5) * shk, (math.random() - 0.5) * shk, 0) or Vector3.zero
cam.CFrame = CFrame.new(DR.pos + bob) * rot * CFrame.Angles(DR.pitch + DR.tiltP, 0, DR.tiltR) * CFrame.new(shv)
-- زوم + اتساع الرؤية عند التيربو
local goalFov = math.clamp((DR.fov0 or 70) / (DR.zoom or 1), 6, 120) + (nitro and 22 or 0)
DR.fovNow = (DR.fovNow or goalFov) + (goalFov - (DR.fovNow or goalFov)) * (1 - math.exp(-dt * 8))
cam.FieldOfView = DR.fovNow
for _, fe in ipairs(DR.fireEdges or {}) do
fe.BackgroundTransparency = nitro and (0.2 + math.random() * 0.3) or 1
end
if DR.pulseT and DR.ring then
local pa = (os.clock() - DR.pulseT) / 1.6
if pa >= 1 then
DR.pulseT = nil
DR.ring.Visible = false
else
local sz = pa * 2000
DR.ring.Size = UDim2.fromOffset(sz, sz)
DR.ring.Visible = true
DR.ringStroke.Transparency = pa
DR.ringStroke.Thickness = 10 * (1 - pa) + 2
end
end
DR.updateMarks(cam)
-- الواجهة
if DR.recTxt then
local el = os.clock() - DR.t0
DR.recTxt.Text = string.format("REC %02d:%02d", math.floor(el / 60), math.floor(el % 60))
DR.recDot.BackgroundTransparency = (math.floor(el * 2) % 2 == 0) and 0 or 0.8
local dist = DR.root and (DR.pos - DR.root.Position).Magnitude or 0
DR.infoTxt.Text = (nitro and "🔥 " or "") .. "ارتفاع " .. math.floor(DR.pos.Y) .. "  |  بعد " .. math.floor(dist)
.. string.format("  |  x%.1f", DR.zoom or 1)
end
end

function DR.stop()
if not DR.on then return end
DR.on, DR.exploding, DR.look = false, false, nil
for _, c in ipairs(DR.conns) do pcall(function() c:Disconnect() end) end
DR.conns = {}
pcall(DR.setNight, false)
DR.marks = {}
if DR.ui then pcall(function() DR.ui:Destroy() end) DR.ui = nil end
if DR.sg then pcall(function() DR.sg:Destroy() end) DR.sg = nil end
if DR.anchor then pcall(function() DR.anchor:Destroy() end) DR.anchor = nil end
pcall(function() if DR.root and DR.root.Parent then DR.root.Anchored = false end end)
pcall(function()
local cam = workspace.CurrentCamera
cam.CameraType = (DR.camType and DR.camType ~= Enum.CameraType.Scriptable) and DR.camType or Enum.CameraType.Custom
if DR.hum then cam.CameraSubject = DR.hum end
if DR.fov0 then cam.FieldOfView = DR.fov0 end
end)
DR.pulseT = nil
if amWin then amWin.Visible = true end
end
end
page = amNewPage("القتال", "target")
section(page, "درون كشف")
createButton(page, "{target}تشغيل درون كشف", function() T.Drone.start() end)
createSlider(page, "سرعة درون الكشف", function() return AM.droneSpeed end, function(v) AM.droneSpeed = v end,
20, 200, 5, function(v) return tostring(v) end)
section(page, "كشف أماكن اللاعبين")
createToggle(page, "كشف أماكن (أحمر + خلف الجدران)", function() return AM.cChams end, function(v)
AM.cChams = v
if not v and T.chamsClear then T.chamsClear() end
end)
section(page, "الايم بوت على اللاعبين")
createToggle(page, "تفعيل الايم بوت", function() return AM.cAim end, function(v) AM.cAim = v end)
section(page, "نقطة التصويب")
createToggle(page, "هيد شوت (الرأس)", function() return AM.cPart == "Head" end, function(v) if v then AM.cPart = "Head" end end)
createToggle(page, "الرقبة", function() return AM.cPart == "Neck" end, function(v) if v then AM.cPart = "Neck" end end)
createToggle(page, "الجسم", function() return AM.cPart == "Body" end, function(v) if v then AM.cPart = "Body" end end)
section(page, "الدائرة والمدى والقوة")
createToggle(page, "إظهار الدائرة", function() return AM.cCircle end, function(v) AM.cCircle = v end)
createSlider(page, "حجم الدائرة", function() return AM.cFov end, function(v) AM.cFov = v end,
30, 400, 10, function(v) return tostring(v) end)
createSlider(page, "المدى", function() return AM.cRange end, function(v) AM.cRange = v end,
50, 3000, 50, function(v) return tostring(v) end)
createSlider(page, "قوة تتبع الايم بوت", function() return AM.cStrength end, function(v) AM.cStrength = v end,
1, 100, 1, function(v) return tostring(v) end)
createToggle(page, "تجاهل أفراد الفريق", function() return AM.cTeam end, function(v) AM.cTeam = v end)
createToggle(page, "فحص الجدران (ما يصوب خلف جدار)", function() return AM.cWall end, function(v) AM.cWall = v end)
section(page, "الطلقة السحرية")
createToggle(page, "طلقة سحرية على اللاعبين (مدى 3000)", function() return AM.cMagic end, function(v)
AM.cMagic = v
if v then
local okI = T.installMagic()
if not okI then
AM.cMagic = false
notify("المشغّل ما يدعم الطلقة السحرية (يحتاج hookmetamethod)", "error")
return
end
T.amMagicWrap()
end
end)
section(page, "رادار اللاعبين")
createToggle(page, "علامة على اللاعبين", function() return AM.cRadar end, function(v) AM.cRadar = v end)
createToggle(page, "خطوط على اللاعبين", function() return AM.cLines end, function(v) AM.cLines = v end)
createSlider(page, "مدى الرادار", function() return AM.cRadarRange end, function(v) AM.cRadarRange = v end,
100, 5000, 100, function(v) return tostring(v) end)
-- ===== السكنات: لبس أي سكن أو إكسسوار بالـ ID (يظهر عندك أنت) =====
-- ملاحظة: ما نستخدم ApplyDescription لأنه من جهة العميل ما يغيّر شي أو يخرّب الشخصية. كل شي يتركّب يدوياً على الشخصية.
do
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local AssetService = game:GetService("AssetService")
local K = { list = {}, worn = {}, rows = {}, isOpen = false, W = 320, H = 470, busy = false }
T.Skins = K
local FILE = "skrob_Skins.json"
local ACC = { [8] = true, [41] = true, [42] = true, [43] = true, [44] = true, [45] = true, [46] = true, [47] = true }
local LAYER = { [64] = true, [65] = true, [66] = true, [67] = true, [68] = true, [69] = true, [70] = true, [71] = true, [72] = true }
local CLASSIC = { [2] = "ShirtGraphic", [11] = "Shirt", [12] = "Pants" }
local BODYT = { [17] = true, [27] = true, [28] = true, [29] = true, [30] = true, [31] = true }
local BODYN = {
Head = true, Torso = true, UpperTorso = true, LowerTorso = true, ["Left Arm"] = true, ["Right Arm"] = true,
["Left Leg"] = true, ["Right Leg"] = true, LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
RightUpperArm = true, RightLowerArm = true, RightHand = true, LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
}

function K.save()
if not canFile then return end
local out = {}
for _, e in ipairs(K.list) do out[#out + 1] = { id = e.id, name = e.name, on = K.worn[e.id] ~= nil } end
pcall(writefile, FILE, HttpService:JSONEncode(out))
end
function K.load()
if not canFile then return end
local ok, d = pcall(function()
if typeof(isfile) == "function" and not isfile(FILE) then return nil end
return HttpService:JSONDecode(readfile(FILE))
end)
if ok and typeof(d) == "table" then
for _, e in ipairs(d) do
if typeof(e) == "table" and typeof(e.id) == "number" then
K.list[#K.list + 1] = { id = e.id, name = typeof(e.name) == "string" and e.name or tostring(e.id), on = e.on == true }
end
end
end
end
function K.parseId(t)
t = tostring(t or "")
local n = string.match(t, "catalog/(%d+)") or string.match(t, "bundles/(%d+)") or string.match(t, "(%d+)")
return n and tonumber(n) or nil
end
function K.assetInfo(id)
local ok, info = pcall(function() return MarketplaceService:GetProductInfo(id, Enum.InfoType.Asset) end)
if ok and typeof(info) == "table" and info.AssetTypeId then
return { kind = "asset", type = info.AssetTypeId, name = info.Name or tostring(id) }
end
return nil
end
function K.info(id)
local a = K.assetInfo(id)
if a then return a end
local okB, b = pcall(function() return MarketplaceService:GetProductInfo(id, Enum.InfoType.Bundle) end)
if okB and typeof(b) == "table" and b.Name then return { kind = "bundle", name = b.Name } end
return nil
end
local function getObjs(id)
local ok, o = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
if ok and typeof(o) == "table" and #o > 0 then return o end
return nil
end

-- لو الشخصية ما فيها نقاط الإكسسوار المعروفة: نلحم القطعة يدوياً على الرأس أو الجذع
local function weldFallback(acc, ch)
local handle = acc:FindFirstChild("Handle")
if not handle or not handle:IsA("BasePart") then return end
for _, j in ipairs(handle:GetChildren()) do
if j:IsA("Weld") or j:IsA("WeldConstraint") or j:IsA("Motor6D") or j:IsA("ManualWeld") then return end
end
local head = ch:FindFirstChild("Head")
local torso = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or ch:FindFirstChild("HumanoidRootPart")
local att = handle:FindFirstChildOfClass("Attachment")
local base = torso
if att and (string.find(att.Name, "Hat") or string.find(att.Name, "Hair") or string.find(att.Name, "Face")) then base = head or torso end
if not base then return end
local w = Instance.new("Weld")
w.Part0, w.Part1 = base, handle
w.C0 = (base == head) and CFrame.new(0, base.Size.Y / 2, 0) or CFrame.new()
w.Parent = handle
end

local function wearAsset(id, typeId, rec)
local ch, hum = getCharacter(), getHumanoid()
if not ch or not hum then return false, "الشخصية غير متوفرة" end
local objs = getObjs(id)
if not objs then return false, "المنفّذ ما قدر يحمّل الأصل (GetObjects)" end
if ACC[typeId] or LAYER[typeId] then
local n = 0
for _, o in ipairs(objs) do
if o:IsA("Accessory") then
pcall(function() hum:AddAccessory(o) end)
if o.Parent == ch then
pcall(weldFallback, o, ch)
rec.insts[#rec.insts + 1] = o
n += 1
end
end
end
if n > 0 then
rec.n += n
return true
end
return false, "ما ركّب الإكسسوار على الشخصية"
elseif CLASSIC[typeId] then
local o = objs[1]
if o and o:IsA(CLASSIC[typeId]) then
for _, c in ipairs(ch:GetChildren()) do
if c:IsA(CLASSIC[typeId]) then
c.Parent = nil
rec.hidden[#rec.hidden + 1] = c
end
end
o.Parent = ch
rec.insts[#rec.insts + 1] = o
rec.n += 1
return true
end
elseif typeId == 18 then
local o = objs[1]
local head = ch:FindFirstChild("Head")
if o and head and o:IsA("Decal") then
for _, c in ipairs(head:GetChildren()) do
if c:IsA("Decal") then
c.Parent = nil
rec.hidden[#rec.hidden + 1] = c
end
end
o.Name = "face"
o.Parent = head
rec.insts[#rec.insts + 1] = o
rec.n += 1
return true
end
elseif BODYT[typeId] then
-- أجزاء الجسم: ننسخ شكل المجسم (Mesh) والتكستشر على نفس الجزء عندك
local n = 0
for _, o in ipairs(objs) do
local list = o:GetDescendants()
list[#list + 1] = o
for _, d in ipairs(list) do
if d:IsA("MeshPart") and BODYN[d.Name] then
local tgt = ch:FindFirstChild(d.Name)
if tgt and tgt:IsA("MeshPart") then
local oM, oT = tgt.MeshId, tgt.TextureID
local ok = pcall(function()
tgt.MeshId = d.MeshId
tgt.TextureID = d.TextureID
end)
if ok and tgt.MeshId == d.MeshId then
rec.restore[#rec.restore + 1] = function() pcall(function() tgt.MeshId = oM tgt.TextureID = oT end) end
n += 1
end
end
elseif d:IsA("SpecialMesh") and d.Parent and d.Parent.Name == "Head" then
local head = ch:FindFirstChild("Head")
local sm = head and head:FindFirstChildOfClass("SpecialMesh")
if sm then
local oM, oT, oS = sm.MeshId, sm.TextureId, sm.Scale
local ok = pcall(function()
sm.MeshId = d.MeshId
sm.TextureId = d.TextureId
sm.Scale = d.Scale
end)
if ok then
rec.restore[#rec.restore + 1] = function() pcall(function() sm.MeshId = oM sm.TextureId = oT sm.Scale = oS end) end
n += 1
end
end
end
end
end
if n > 0 then
rec.n += n
return true
end
return false, "ما قدرت أغيّر هذا الجزء من الجسم على شخصيتك"
end
return false, "نوع غير مدعوم"
end

-- إطلالة كاملة من وصف (باقة / Outfit): نركّب كل قطعة بنفسنا
local function wearDescription(desc, rec)
local ch = getCharacter()
if not ch then return false end
local any = false
local function w(id)
if typeof(id) == "number" and id > 0 then
local info = K.assetInfo(id)
if info and wearAsset(id, info.type, rec) then any = true end
end
end
local okA, accs = pcall(function() return desc:GetAccessories(true) end)
if okA and typeof(accs) == "table" then
for _, a in ipairs(accs) do w(a.AssetId) end
end
for _, f in ipairs({ "Shirt", "Pants", "GraphicTShirt", "Face", "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg" }) do
local okF, v = pcall(function() return desc[f] end)
if okF then w(v) end
end
local bc = ch:FindFirstChildOfClass("BodyColors")
if bc and any then
local o = { bc.HeadColor3, bc.TorsoColor3, bc.LeftArmColor3, bc.RightArmColor3, bc.LeftLegColor3, bc.RightLegColor3 }
local okC = pcall(function()
bc.HeadColor3, bc.TorsoColor3 = desc.HeadColor, desc.TorsoColor
bc.LeftArmColor3, bc.RightArmColor3 = desc.LeftArmColor, desc.RightArmColor
bc.LeftLegColor3, bc.RightLegColor3 = desc.LeftLegColor, desc.RightLegColor
end)
if okC then
rec.restore[#rec.restore + 1] = function()
pcall(function()
bc.HeadColor3, bc.TorsoColor3, bc.LeftArmColor3 = o[1], o[2], o[3]
bc.RightArmColor3, bc.LeftLegColor3, bc.RightLegColor3 = o[4], o[5], o[6]
end)
end
end
end
return any
end
local function wearBundle(id, rec)
local ok, d = pcall(function() return AssetService:GetBundleDetailsAsync(id) end)
if not ok or typeof(d) ~= "table" or typeof(d.Items) ~= "table" then return false, "ما قدرت أقرأ الباقة" end
local any = false
for _, it in ipairs(d.Items) do
if it.Type == "Asset" then
local info = K.assetInfo(it.Id)
if info and wearAsset(it.Id, info.type, rec) then any = true end
end
end
if any then return true end
for _, it in ipairs(d.Items) do
if it.Type == "UserOutfit" then
local okO, desc = pcall(function() return Players:GetHumanoidDescriptionFromOutfitId(it.Id) end)
if okO and desc and wearDescription(desc, rec) then return true end
end
end
return false, "ما قدرت ألبس الباقة"
end

local function charHidden()
local ch = getCharacter()
if not ch then return false end
local seen, hid = 0, 0
for _, d in ipairs(ch:GetDescendants()) do
if d:IsA("BasePart") and BODYN[d.Name] then
seen += 1
if d.Transparency >= 0.99 or d.LocalTransparencyModifier >= 0.99 then hid += 1 end
end
end
return seen > 0 and hid == seen
end
-- يرجّع ظهور الشخصية والسكنات لو صارت مخفية (شفافية كاملة)
function K.fixVisible()
local ch = getCharacter()
if not ch then return 0 end
local fixed = 0
for _, d in ipairs(ch:GetDescendants()) do
if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
if d.LocalTransparencyModifier >= 0.99 then
d.LocalTransparencyModifier = 0
fixed += 1
end
if BODYN[d.Name] and d.Transparency >= 0.99 then
d.Transparency = 0
fixed += 1
end
end
end
for _, rec in pairs(K.worn) do
for _, o in ipairs(rec.insts) do
if o.Parent and o:IsA("Accessory") then
local parts, allHidden = {}, true
for _, d in ipairs(o:GetDescendants()) do
if d:IsA("BasePart") then
parts[#parts + 1] = d
if d.Transparency < 0.99 then allHidden = false end
end
end
if #parts > 0 and allHidden then
for _, d in ipairs(parts) do d.Transparency = 0 end
fixed += 1
end
end
end
end
return fixed
end

function K.doWear(id)
if K.worn[id] then
notify("هذا السكن ملبوس")
return true
end
local info = K.info(id)
if not info then
notify("ما لقيت سكن بهذا الرقم", "error")
return false
end
local rec = { insts = {}, hidden = {}, restore = {}, n = 0, name = info.name }
local good, why
if info.kind == "bundle" then good, why = wearBundle(id, rec) else good, why = wearAsset(id, info.type, rec) end
if good then
K.worn[id] = rec
pcall(K.fixVisible)
task.delay(0.7, function() pcall(K.fixVisible) end)
notify("تم لبس: " .. info.name .. " (" .. rec.n .. " قطعة)")
else
for _, o in ipairs(rec.insts) do pcall(function() o:Destroy() end) end
notify(why or "ما قدرت ألبسه", "error")
end
return good
end
function K.wear(id)
if K.busy then
notify("انتظر، جاري اللبس...", "error")
return
end
K.busy = true
task.spawn(function()
local ok, err = pcall(K.doWear, id)
K.busy = false
if not ok then
warn("[skrob] skins: " .. tostring(err))
notify("تعذّر اللبس", "error")
end
K.save()
K.refresh()
end)
end
function K.unwear(id)
local rec = K.worn[id]
if not rec then return end
for _, o in ipairs(rec.insts) do pcall(function() o:Destroy() end) end
local ch = getCharacter()
if ch then
for _, h in ipairs(rec.hidden) do
if h.Parent == nil then pcall(function() h.Parent = ch end) end
end
end
for _, fn in ipairs(rec.restore) do fn() end
K.worn[id] = nil
K.save()
K.refresh()
end
function K.unwearAll()
local ids = {}
for id in pairs(K.worn) do ids[#ids + 1] = id end
for _, id in ipairs(ids) do K.unwear(id) end
if #ids > 0 then notify("تم نزع كل السكنات") else notify("ما عندك سكنات ملبوسة") end
end
function K.saveId(id)
for _, e in ipairs(K.list) do
if e.id == id then
notify("هذا السكن محفوظ من قبل")
return
end
end
task.spawn(function()
local info = K.info(id)
if not info then
notify("ما لقيت سكن بهذا الرقم", "error")
return
end
K.list[#K.list + 1] = { id = id, name = info.name }
K.save()
K.refresh()
notify("تم حفظ: " .. info.name)
end)
end
function K.remove(id)
if K.worn[id] then K.unwear(id) end
for i, e in ipairs(K.list) do
if e.id == id then
table.remove(K.list, i)
break
end
end
K.save()
K.refresh()
end

-- ستايل موحّد مع باقي القائمة (نفس ألوان الصفوف والحواف والتدرّج)
function K.styleRow(row, strokeColor, strokeTrans)
addCorner(row, 14)
addStroke(row, strokeColor or THEME.Line, 1, strokeTrans or 0.62)
addGradient(row, Color3.new(1, 1, 1), Color3.fromRGB(192, 208, 236), 90)
end

function K.refresh()
if not K.scroll then return end
for _, r in ipairs(K.rows) do pcall(function() r:Destroy() end) end
K.rows = {}
if #K.list == 0 then
local l = make("TextLabel", {
Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, Text = "ما فيه سكنات محفوظة\nاكتب الرقم واضغط «حفظ»",
TextColor3 = Color3.fromRGB(165, 192, 238), TextSize = 15, Font = FONT, LayoutOrder = 1,
}, K.scroll)
K.rows[#K.rows + 1] = l
return
end
for i, e in ipairs(K.list) do
local worn = K.worn[e.id] ~= nil
local row = make("Frame", {
Size = UDim2.new(1, -6, 0, 52), BackgroundColor3 = worn and THEME.RowSel or THEME.Row, LayoutOrder = i,
}, K.scroll)
K.styleRow(row, worn and THEME.On or THEME.Line, worn and 0.35 or 0.62)
make("TextLabel", {
Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -130, 0, 22), BackgroundTransparency = 1, Text = e.name,
TextColor3 = THEME.Text, TextSize = 16, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
}, row)
make("TextLabel", {
Position = UDim2.fromOffset(14, 28), Size = UDim2.new(1, -130, 0, 16), BackgroundTransparency = 1, Text = "#" .. e.id .. (worn and "  ✓ ملبوس" or ""),
TextColor3 = worn and THEME.On or Color3.fromRGB(165, 192, 238), TextSize = 12, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
}, row)
local tb = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.fromOffset(64, 32),
BackgroundColor3 = worn and THEME.Off or THEME.Accent, Text = worn and "نزع" or "ألبس", TextColor3 = THEME.Text,
TextSize = 15, Font = FONT, AutoButtonColor = false,
}, row)
addCorner(tb, 12)
addStroke(tb, worn and THEME.Line or THEME.Cyan, 1, 0.5)
tb.Activated:Connect(function()
safe("سكن", function()
if K.worn[e.id] then K.unwear(e.id) else K.wear(e.id) end
end)
end)
local xb = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(30, 30),
BackgroundColor3 = THEME.Danger, BackgroundTransparency = 0.1, Text = "", AutoButtonColor = false,
}, row)
addCorner(xb, 15)
addStroke(xb, Color3.fromRGB(255, 130, 140), 1, 0.5)
do
local ic = T.icon("close", xb, 14, Color3.new(1, 1, 1))
ic.AnchorPoint = Vector2.new(0.5, 0.5)
ic.Position = UDim2.fromScale(0.5, 0.5)
end
xb.Activated:Connect(function() safe("إزالة سكن", function() K.remove(e.id) end) end)
K.rows[#K.rows + 1] = row
end
end

function K.build()
if K.win then return end
local W, H = K.W, K.H
local gs = gui.AbsoluteSize
if gs.X <= 0 then
local cam = workspace.CurrentCamera
gs = cam and cam.ViewportSize or Vector2.new(800, 400)
end
local sc = math.min(state.userScale, 0.9, (gs.X - 16) / W, (gs.Y - 16) / H)
-- الدائرة: تفتح وتسكر القائمة (وتنسحب) وتبقى ظاهرة حتى لو سكرت القائمة
K.bubble = make("TextButton", {
Name = "skrob_SkinsBubble", Size = UDim2.fromOffset(52, 52), Position = UDim2.fromOffset(10, math.max(gs.Y / 2 + 40, 10)),
BackgroundColor3 = THEME.Bg, AutoButtonColor = false, Active = true, Visible = false,
Text = "", ZIndex = 4590,
}, gui)
addCorner(K.bubble, 26)
do
local fill = make("Frame", {
Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 4591,
}, K.bubble)
addCorner(fill, 26)
make("UIGradient", { Color = ColorSequence.new(THEME.Accent, THEME.Cyan), Rotation = 45 }, fill)
local tl = make("TextLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "سكن", TextColor3 = Color3.new(1, 1, 1),
TextSize = 17, Font = FONT, ZIndex = 4592,
}, K.bubble)
tl.TextStrokeColor3 = Color3.fromRGB(8, 14, 34)
tl.TextStrokeTransparency = 0.5
end
do
local bs = addStroke(K.bubble, THEME.Accent, 2, 0.15)
make("UIGradient", { Color = ColorSequence.new(THEME.Accent, THEME.Cyan), Rotation = 45 }, bs)
local bsc = make("UIScale", { Scale = 1 }, K.bubble)
local bst
makeDragger(K.bubble, function()
bst = K.bubble.Position
TweenService:Create(bsc, TweenInfo.new(0.1), { Scale = 0.92 }):Play()
end, function(d, moved)
if moved then
K.bubble.Position = UDim2.fromOffset(bst.X.Offset + d.X, bst.Y.Offset + d.Y)
clampFrame(K.bubble)
end
end, function(moved)
TweenService:Create(bsc, TweenInfo.new(0.15), { Scale = 1 }):Play()
if not moved then K.setOpen(not K.isOpen) end
end)
end
K.win = make("Frame", {
Name = "skrob_Skins", Size = UDim2.fromOffset(W, H),
Position = UDim2.fromOffset(math.max((gs.X - W * sc) / 2, 0), math.max((gs.Y - H * sc) / 2, 0)),
BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, Active = true, Visible = false, ZIndex = 4600,
}, gui)
addCorner(K.win, 20)
do
local ws = addStroke(K.win, THEME.Accent, 1.5, 0.35)
make("UIGradient", { Color = ColorSequence.new(THEME.Accent, THEME.Cyan), Rotation = 45 }, ws)
end
addGradient(K.win, THEME.Bg, THEME.BgMid, 135)
make("UIScale", { Scale = sc }, K.win)

-- الهيدر: نفس هيدر القائمة الرئيسية (شعار + عنوان + خط فاصل + زر إغلاق)
local hd = make("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Active = true }, K.win)
do
local logo = make("Frame", {
Position = UDim2.fromOffset(10, 6), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = Color3.new(1, 1, 1),
}, hd)
addCorner(logo, 18)
addGradient(logo, THEME.Accent, THEME.Cyan, 45)
addStroke(logo, Color3.new(1, 1, 1), 1.5, 0.65)
make("TextLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "skrob",
TextColor3 = THEME.Text, TextSize = 12, Font = Enum.Font.GothamBlack,
}, logo)
local div = make("Frame", {
AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(1, -28, 0, 1),
BackgroundColor3 = THEME.Accent, BorderSizePixel = 0,
}, hd)
make("UIGradient", {
Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }),
}, div)
end
make("TextLabel", {
Position = UDim2.fromOffset(54, 0), Size = UDim2.new(1, -190, 1, 0), BackgroundTransparency = 1,
Text = "skrob  |  السكنات", TextColor3 = THEME.Text, TextSize = 19, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
}, hd)
local cl = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(34, 34),
BackgroundColor3 = THEME.Danger, BackgroundTransparency = 0.1, Text = "", AutoButtonColor = false,
}, hd)
addCorner(cl, 17)
addStroke(cl, Color3.fromRGB(255, 130, 140), 1, 0.5)
do
local ic = T.icon("close", cl, 16, Color3.new(1, 1, 1))
ic.AnchorPoint = Vector2.new(0.5, 0.5)
ic.Position = UDim2.fromScale(0.5, 0.5)
end
cl.Activated:Connect(function() K.setOpen(false) end)
do
local fb = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0), Size = UDim2.fromOffset(78, 28),
BackgroundColor3 = THEME.Danger, BackgroundTransparency = 0.35, Text = "إغلاق نهائي",
TextColor3 = THEME.Text, TextSize = 13, Font = FONT, AutoButtonColor = false,
}, hd)
addCorner(fb, 14)
addStroke(fb, Color3.fromRGB(255, 130, 140), 1, 0.6)
fb.Activated:Connect(function() K.closeForever() end)
end
do
local st
makeDragger(hd, function() st = K.win.Position end, function(d)
K.win.Position = UDim2.fromOffset(st.X.Offset + d.X, st.Y.Offset + d.Y)
clampFrame(K.win)
end)
end

-- اللوحة الداخلية (نفس لوحة المحتوى في القائمة الرئيسية)
local IW = W - 36
local body = make("Frame", {
Position = UDim2.fromOffset(8, 54), Size = UDim2.new(1, -16, 1, -62), BackgroundColor3 = THEME.Panel,
}, K.win)
addCorner(body, 18)
addStroke(body, THEME.Line, 1, 0.6)

-- الملاحظة الحمراء
local note = make("TextLabel", {
Name = "KeepColor", Position = UDim2.fromOffset(10, 8), Size = UDim2.fromOffset(IW, 32), BackgroundTransparency = 1,
Text = "ملاحظة السكن لا يظهر للاعبين يظهر لك فقط", TextColor3 = Color3.fromRGB(255, 70, 70), TextSize = 12,
Font = FONT, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
}, body)

local idf = make("Frame", {
Position = UDim2.fromOffset(10, 46), Size = UDim2.fromOffset(IW, 40), BackgroundColor3 = THEME.Row,
}, body)
addCorner(idf, 20)
local idStroke = addStroke(idf, THEME.Line, 1, 0.4)
K.box = make("TextBox", {
Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -32, 1, 0), BackgroundTransparency = 1, Text = "",
PlaceholderText = "اكتب رقم السكن (ID) أو الصق الرابط", PlaceholderColor3 = Color3.fromRGB(170, 180, 205),
TextColor3 = THEME.Text, TextSize = 15, Font = FONT, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
}, idf)
K.box.Focused:Connect(function()
TweenService:Create(idStroke, TweenInfo.new(0.15), { Color = THEME.Accent, Transparency = 0 }):Play()
end)
K.box.FocusLost:Connect(function()
TweenService:Create(idStroke, TweenInfo.new(0.15), { Color = THEME.Line, Transparency = 0.4 }):Play()
end)

local bw = (IW - 8) / 2
local function btn(text, x, y, color, cb)
local b = make("TextButton", {
Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(bw, 42), BackgroundColor3 = color or THEME.RowSel,
Text = text, TextColor3 = THEME.Text, TextSize = 16, Font = FONT, AutoButtonColor = false,
}, body)
addCorner(b, 14)
addStroke(b, color == THEME.Danger and THEME.Danger or THEME.Accent, 1, 0.4)
addGradient(b, Color3.new(1, 1, 1), Color3.fromRGB(192, 208, 236), 90)
b.Activated:Connect(function() safe(text, cb) end)
return b
end
local function curId()
local id = K.parseId(K.box.Text)
if not id then notify("اكتب رقم السكن أولاً", "error") end
return id
end
btn("ألبس", 10, 94, THEME.Accent, function()
local id = curId()
if id then K.wear(id) end
end)
btn("حفظ", 10 + bw + 8, 94, THEME.On, function()
local id = curId()
if id then K.saveId(id) end
end)
btn("نزع الكل", 10, 144, THEME.Danger, function() K.unwearAll() end)
btn("إصلاح الظهور", 10 + bw + 8, 144, THEME.RowSel, function()
local n = K.fixVisible()
notify(n and n > 0 and "تم إصلاح ظهور الشخصية" or "الشخصية ظاهرة ما فيها شي يتصلّح")
end)

-- عنوان القسم (نفس شكل عناوين الأقسام)
local sec = make("TextLabel", {
Position = UDim2.fromOffset(10, 196), Size = UDim2.fromOffset(IW, 26), BackgroundTransparency = 1, Text = "السكنات المحفوظة",
TextColor3 = Color3.fromRGB(165, 192, 238), TextSize = 15, Font = FONT, TextXAlignment = Enum.TextXAlignment.Left,
}, body)
make("UIPadding", { PaddingLeft = UDim.new(0, 14) }, sec)
do
local bar = make("Frame", {
AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -10, 0.5, 0), Size = UDim2.fromOffset(4, 14),
BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
}, sec)
addCorner(bar, 2)
addGradient(bar, THEME.Accent, THEME.Cyan, 90)
end

K.scroll = make("ScrollingFrame", {
Position = UDim2.fromOffset(10, 226), Size = UDim2.new(0, IW, 1, -234), BackgroundTransparency = 1, BorderSizePixel = 0,
ScrollBarThickness = 3, ScrollBarImageColor3 = THEME.Accent, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
ElasticBehavior = Enum.ElasticBehavior.Never,
}, body)
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, K.scroll)
K.refresh()
end
function K.setOpen(v)
K.build()
if not K.win then return end
K.closed = false
K.isOpen = v
K.win.Visible = v
if K.bubble then K.bubble.Visible = true end
if v then K.refresh() end
end
function K.closeForever()
K.isOpen = false
K.closed = true
if K.win then K.win.Visible = false end
if K.bubble then K.bubble.Visible = false end
end
function K.toggle() K.setOpen(not K.isOpen) end

K.load()
-- إعادة لبس السكنات بعد الرسبنة
player.CharacterAdded:Connect(function()
local ids = {}
for id in pairs(K.worn) do ids[#ids + 1] = id end
K.worn = {}
if #ids == 0 then return end
task.spawn(function()
task.wait(2)
for _, id in ipairs(ids) do pcall(K.doWear, id) end
K.save()
K.refresh()
end)
end)
-- لبس السكنات اللي كانت ملبوسة آخر مرة
task.delay(4, function()
for _, e in ipairs(K.list) do
if e.on and not K.worn[e.id] then pcall(K.doWear, e.id) end
end
K.save()
K.refresh()
end)
end
page = amNewPage("أخرى", "compass")
section(page, "الرقصات")
do
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local D = {
list = {}, byKey = {}, view = {}, shown = {}, rows = {}, labels = {}, thumbs = {}, hearts = {},
page = 1, perPage = 10, W = 300, H = 322, query = "", tab = "all", dirty = true, sizeIdx = 2, thumbBad = {}, thumbOk = {},
speed = 1, loop = false, walkDance = false, autoReplay = false, arabic = true, sortAz = false,
fav = {}, recent = {}, bad = {}, animOf = {}, arCache = {}, arPart = {},
track = nil, nowKey = nil, token = 0, last = nil,
isOpen = false, closed = false, acc = 0, customN = 0, booted = false, loading = false,
FILE = "skrob_Dances.json", CACHE = "skrob_EmoteCache.json", OLD_FAV = "skrob_FavDances.json",
SRC = "https://raw.githubusercontent.com/7yd7/sniper-Emote/refs/heads/test/EmoteSniper.json",
}
T.Dance = D

-- أحجام القائمة: zoom = تكبير/تصغير، W = العرض، cols = أعمدة، rows = صفوف
D.SIZES = {
{ name = "صغيرة", zoom = 0.8, W = 300, cols = 2, rows = 5 },
{ name = "متوسطة", zoom = 1, W = 300, cols = 2, rows = 5 },
{ name = "كبيرة", zoom = 1.25, W = 300, cols = 2, rows = 5 },
{ name = "عريضة", zoom = 1, W = 440, cols = 3, rows = 5 },
{ name = "عريضة جداً", zoom = 1, W = 580, cols = 4, rows = 5 },
{ name = "مستطيلة طويلة", zoom = 1, W = 300, cols = 2, rows = 8 },
}
D.MAXROWS = 24
D.THF = "skrob_DanceThumbs.tsv"
D.THF_OLD = "skrob_DanceThumbs.json"
D.LISTF = "skrob_DanceList.tsv"
D.FETCHF = "skrob_DanceFetch.txt"

-- يوزّع الشغل الثقيل على إطارات كثيرة (كل إطار ١ ملي ثانية كحد أقصى) عشان ما يصير لاق
function D.slicer()
local t0 = os.clock()
return function()
if os.clock() - t0 > 0.0012 then
task.wait()
t0 = os.clock()
end
end
end

-- مفتاح ثابت للـ ID (tostring يحوّل الأرقام الطويلة لصيغة علمية فيخرب الرقم)
function D.key(id)
if type(id) == "number" then return string.format("%.0f", id) end
return tostring(id)
end

-- ===== التعريب: معاني عربية (قاموس عبارات + كلمات) + ترجمة تلقائية للباقي من الإنترنت =====
function D.an(s)
local out = string.gsub(tostring(s), "%d", function(d) return utf8.char(0x660 + tonumber(d)) end)
out = string.gsub(out, "%.", "٫")
return out
end

-- أسماء كاملة معروفة (تُطابَق أولاً)
D.PHRASE = {
["floss"] = "رقصة الخيط", ["dolphin"] = "الدلفين", ["dolphin dance"] = "رقصة الدلفين", ["robot"] = "الروبوت",
["zombie"] = "الزومبي", ["chicken dance"] = "رقصة الدجاجة", ["break dance"] = "رقص البريك دانس", ["breakdance"] = "رقص البريك دانس",
["belly dance"] = "الرقص الشرقي", ["hip hop dance"] = "رقصة الهيب هوب", ["hiphop dance"] = "رقصة الهيب هوب",
["top rock"] = "توب روك", ["cha cha"] = "تشا تشا", ["samba"] = "سامبا", ["samba 1"] = "سامبا ١", ["rumba dance"] = "رقصة الرومبا",
["tango"] = "تانغو", ["salsa"] = "سالسا", ["waltz"] = "فالس", ["ballet"] = "باليه", ["moonwalk"] = "المشي القمري",
["worm"] = "الدودة", ["macarena"] = "ماكارينا", ["gangnam style"] = "جانغنام ستايل", ["old town"] = "البلدة القديمة",
["rock out"] = "اهتزاز الروك", ["heart skip"] = "خفقة قلب", ["heart shuffle"] = "تمايل القلب", ["head banger"] = "هزّ الرأس",
["head bop"] = "إيماءة الرأس", ["fast hands"] = "الأيدي السريعة", ["fancy feet"] = "الأقدام الأنيقة", ["hips poppin"] = "اهتزاز الأوراك",
["hip sway"] = "تمايل الأوراك", ["show dem wrists"] = "أرِ الجميع معصمك", ["side to side"] = "من جانب لجانب",
["piano hands"] = "أصابع البيانو", ["secret handshake dance"] = "رقصة المصافحة السرية", ["dance all night"] = "ارقص طوال الليل",
["still standing"] = "ما زلت واقفاً", ["frosty flair"] = "لمسة صقيع", ["floor rock freeze"] = "تجمّد على الأرض",
["around town"] = "جولة في المدينة", ["baby dance"] = "رقصة الطفل", ["dorky dance"] = "رقصة الأخرق", ["boogie down"] = "ارقص بحماس",
["groove"] = "إيقاع", ["rollie"] = "رولي", ["dougie"] = "دوغي", ["griddy"] = "غريدي", ["idol"] = "النجم",
["popular"] = "المشهور", ["rambunctious"] = "الجامح", ["mesmerizer"] = "الساحر", ["panini dance"] = "رقصة بانيني",
["festive dance"] = "رقصة الاحتفال", ["holiday dance"] = "رقصة العطلة", ["summer dance"] = "رقصة الصيف", ["cute dancing"] = "رقص لطيف",
["mingle game dance"] = "رقصة لعبة الاختلاط", ["clean groove dance"] = "رقصة الإيقاع النظيف", ["helicopter dance"] = "رقصة المروحية",
["koi dance"] = "رقصة سمك الكوي", ["rat dance"] = "رقصة الجرذ", ["sponge dance"] = "رقصة الإسفنجة", ["rodeo dance"] = "رقصة الروديو",
["mean girl dance"] = "رقصة الفتاة الشريرة", ["jump! jump!! jump!!!"] = "اقفز! اقفز!! اقفز!!!", ["chinese military dance pose"] = "وقفة الرقص العسكري الصيني",
["cute shake"] = "هزّة لطيفة", ["fry dance"] = "رقصة القلي", ["cluck struck dance"] = "رقصة الدجاجة المصعوقة",
}

D.WORDS = {
dance = "رقصة", dances = "رقصات", dancing = "رقص", move = "حركة", moves = "حركات", style = "أسلوب", pose = "وقفة",
jump = "قفزة", spin = "دوران", twist = "التواء", shake = "هزّة", wiggle = "تمايل", bounce = "ارتداد", swing = "تأرجح",
slide = "انزلاق", step = "خطوة", steps = "خطوات", walk = "مشية", strut = "مشية الاختيال", run = "ركض", fly = "طيران",
flip = "قلبة", backflip = "قلبة خلفية", frontflip = "قلبة أمامية", kick = "ركلة", sidekicks = "ركلات جانبية", punch = "لكمة",
clap = "تصفيق", applaud = "تصفيق", wave = "تلويح", point = "إشارة", salute = "تحية", bow = "انحناءة", hello = "مرحباً",
hi = "أهلاً", bye = "وداعاً", goodbye = "وداعاً", cheer = "تشجيع", laugh = "ضحك", laughing = "ضحك", cry = "بكاء", crying = "بكاء",
sad = "حزين", happy = "سعيد", angry = "غاضب", shy = "خجول", cute = "لطيف", funny = "مضحك", crazy = "مجنون", silly = "سخيف",
cool = "رائع", fancy = "أنيق", fashionable = "أنيق", sneaky = "متسلل", tilt = "ميلان", shrug = "هزّ الكتفين", stadium = "الملعب",
dolphin = "الدلفين", chicken = "الدجاجة", duck = "البطة", monkey = "القرد", frog = "الضفدع", rat = "الجرذ", cat = "القطة",
dog = "الكلب", bear = "الدب", bunny = "الأرنب", rabbit = "الأرنب", penguin = "البطريق", snake = "الأفعى", fish = "السمكة",
bird = "الطائر", bee = "النحلة", butterfly = "الفراشة", dragon = "التنين", ghost = "الشبح", zombie = "الزومبي", robot = "الروبوت",
alien = "الفضائي", ninja = "النينجا", pirate = "القرصان", king = "الملك", queen = "الملكة", prince = "الأمير", princess = "الأميرة",
hero = "البطل", super = "الخارق", boss = "الزعيم", baby = "الطفل", girl = "الفتاة", girls = "الفتيات", boy = "الفتى", man = "الرجل",
woman = "المرأة", mean = "الشريرة", hip = "الورك", hips = "الأوراك", head = "الرأس", hand = "اليد", hands = "الأيدي", arm = "الذراع",
arms = "الأذرع", feet = "الأقدام", foot = "القدم", leg = "الساق", legs = "الساقان", body = "الجسم", belly = "البطن", heart = "القلب",
love = "الحب", fire = "النار", ice = "الجليد", frosty = "الصقيع", snow = "الثلج", star = "النجمة", stars = "النجوم", moon = "القمر",
sun = "الشمس", rain = "المطر", thunder = "الرعد", lightning = "البرق", rainbow = "قوس قزح", summer = "الصيف", winter = "الشتاء",
holiday = "العطلة", festive = "الاحتفال", party = "الحفلة", club = "النادي", disco = "ديسكو", night = "الليل", fast = "سريع",
slow = "بطيء", big = "كبير", little = "صغير", mini = "مصغّر", mega = "ضخم", epic = "ملحمي", legendary = "أسطوري", new = "جديد",
old = "قديم", victory = "النصر", win = "الفوز", winner = "الفائز", champion = "البطل", gold = "الذهبية", golden = "الذهبية",
silver = "الفضية", red = "الأحمر", blue = "الأزرق", green = "الأخضر", pink = "الوردي", black = "الأسود", white = "الأبيض",
yellow = "الأصفر", show = "عرض", pop = "بوب", popping = "بوبينغ", popular = "المشهور", idol = "النجم", confess = "اعتراف",
distraction = "تشتيت", secret = "السري", handshake = "المصافحة", switchin = "التبديل", lanes = "المسارات", wrists = "المعاصم",
town = "المدينة", around = "حول", rock = "روك", out = "للخارج", freeze = "تجمّد", floor = "الأرض", groove = "إيقاع",
swag = "الأناقة", swagger = "الثقة بالنفس", chill = "استرخاء", chillin = "استرخاء", bop = "اهتزاز", boom = "بوم", drop = "إسقاط",
down = "للأسفل", up = "للأعلى", side = "الجانب", front = "الأمام", back = "الخلف", left = "اليسار", right = "اليمين",
hug = "عناق", kiss = "قبلة", sit = "جلوس", sleep = "نوم", stand = "وقوف", standing = "واقف", clean = "نظيف",
hype = "حماس", twirl = "دوران", spinning = "دوّار", wobble = "ترنّح", stomp = "دوس", march = "مسيرة", military = "عسكري",
chinese = "الصيني", korean = "الكوري", japanese = "الياباني", brazil = "البرازيل", dahood = "الحي", the = "", of = "", a = "", an = "",
["and"] = "و", ["in"] = "في", ["with"] = "مع", ["to"] = "إلى", ["on"] = "على", ["for"] = "لـ", ["at"] = "عند", ["my"] = "", ["your"] = "",
}
-- كلمات إذا جاءت آخر الاسم تتقدّم في العربية: Hip Hop Dance → رقصة هيب هوب
D.HEAD = { dance = "رقصة", dancing = "رقص", move = "حركة", moves = "حركات", pose = "وقفة", style = "أسلوب", walk = "مشية", strut = "مشية" }

-- يرجّع: النص العربي، وهل بقيت كلمات غير مترجمة (تُترجم من الإنترنت لاحقاً)
function D.ar(name)
local c = D.arCache[name]
if c then return c, D.arPart[name] == true end
local low = string.lower(string.gsub(name, "^%s+", ""))
low = string.gsub(low, "%s+$", "")
local ph = D.PHRASE[low]
if ph then
D.arCache[name] = ph
return ph, false
end
local words = {}
for w in string.gmatch(low, "[^%s_%-%.:;,!%?%(%)]+") do words[#words + 1] = w end
local head
if #words >= 2 and D.HEAD[words[#words]] then
head = D.HEAD[words[#words]]
words[#words] = nil
end
local parts, partial = {}, false
if head then parts[1] = head end
for _, w in ipairs(words) do
local t = D.WORDS[w]
if t == nil then
if string.find(w, "^%d+$") then
t = D.an(w)
else
t = w
partial = true
end
end
if t ~= "" then parts[#parts + 1] = t end
end
local res = table.concat(parts, " ")
if res == "" then res = name end
D.arCache[name] = res
D.arPart[name] = partial
return res, partial
end

D.BASE = {
{ "رقصة ١", 507771019, 182435998 }, { "رقصة ٢", 507776043, 182491037 }, { "رقصة ٣", 507777268, 182491065 },
{ "تلويح", 507770239, 128777973 }, { "إشارة", 507770453, 128853357 }, { "تشجيع", 507770677, 129423030 },
{ "ضحك", 507770818, 129423131 }, { "تحية", 3360689775 }, { "ملعب", 3360686498 }, { "ميلان", 3360692915 },
{ "هز الكتفين", 3576968026 }, { "مرحبا", 3576686446 }, { "هايب", 3695333486 }, { "دلفين", 5918726674 },
{ "فلوس", 5917459365 }, { "تصفيق", 5915779043 }, { "أنيق", 3333499508 }, { "روبوت", 3338025566 },
{ "توب روك", 3695322025 }, { "تسلل", 3334392772 }, { "رقصة سخيفة", 4212455378 },
}

-- ===== البيانات =====
function D.add(e)
e.kind = e.kind or "anim"
D.list[#D.list + 1] = e
D.byKey[D.key(e.id)] = e
e.sk = string.lower(e.en or e.ar or "")
end
for _, b in ipairs(D.BASE) do
D.add({ ar = b[1], id = b[2], r6 = b[3], base = true, kind = "anim" })
end

function D.ensureAr(e)
if e.ar or not e.en then return e.ar end
local c = D.trCache[e.en]
if c then
e.ar = c
else
e.ar, e.arPartial = D.ar(e.en)
end
return e.ar
end

function D.nameOf(e)
if D.arabic then
if e.ar then return e.ar end
if e.en then return D.ensureAr(e) end
return "رقصة"
end
return e.en or e.ar or "Emote"
end

-- ===== الحفظ والتحميل =====
function D.save()
if type(writefile) ~= "function" or D.saveQ then return end
D.saveQ = true
task.delay(1, function()
D.saveQ = false
pcall(function()
local favs = {}
for k in pairs(D.fav) do favs[#favs + 1] = k end
writefile(D.FILE, HttpService:JSONEncode({
fav = favs, speed = D.speed, loop = D.loop, walk = D.walkDance, auto = D.autoReplay,
arabic = D.arabic, sort = D.sortAz, recent = D.recent, size = D.sizeIdx,
}))
end)
end)
end
pcall(function()
if type(isfile) == "function" and type(readfile) == "function" then
if isfile(D.FILE) then
local d = HttpService:JSONDecode(readfile(D.FILE))
if type(d) == "table" then
for _, k in ipairs(d.fav or {}) do D.fav[tostring(k)] = true end
D.speed = math.clamp(tonumber(d.speed) or 1, 0.25, 3)
D.loop = d.loop == true
D.walkDance = d.walk == true
D.autoReplay = d.auto == true
if d.arabic ~= nil then D.arabic = d.arabic == true end
D.sortAz = false
D.sizeIdx = math.clamp(math.floor(tonumber(d.size) or 2), 1, #D.SIZES)
for _, k in ipairs(d.recent or {}) do D.recent[#D.recent + 1] = tostring(k) end
end
elseif isfile(D.OLD_FAV) then
for _, id in ipairs(HttpService:JSONDecode(readfile(D.OLD_FAV))) do
D.fav[D.key(id)] = true
end
end
end
end)

-- ===== الفلترة والترتيب =====
function D.noImg(e)
return e.kind ~= "custom" and D.thumbBad[D.key(e.id)] == true
end

function D.rebuild()
D.dirty = false
local q = string.lower(D.query)
local digits = string.match(q, "^%d+$")
local arabicQ = string.find(q, "[\128-\255]") ~= nil
local function match(e)
if q == "" then return true end
if digits then return D.key(e.id) == digits end
if e.en and string.find(e.sk, q, 1, true) then return true end
if arabicQ then
D.ensureAr(e)
return e.ar ~= nil and string.find(e.ar, q, 1, true) ~= nil
end
return e.ar ~= nil and string.find(e.ar, q, 1, true) ~= nil
end
local out = {}
if D.tab == "recent" then
for _, k in ipairs(D.recent) do
local e = D.byKey[k]
if e and not D.noImg(e) and match(e) then out[#out + 1] = e end
end
else
for _, e in ipairs(D.list) do
local ok = true
if D.tab == "fav" then ok = D.fav[D.key(e.id)] == true
elseif D.tab == "base" then ok = e.base == true end
if ok and not D.noImg(e) and match(e) then out[#out + 1] = e end
end
if D.sortAz then
table.sort(out, function(a, b) return a.sk < b.sk end)
end
end
D.view = out
end

function D.pushRecent(e)
local k = D.key(e.id)
for i = #D.recent, 1, -1 do
if D.recent[i] == k then table.remove(D.recent, i) end
end
table.insert(D.recent, 1, k)
while #D.recent > 24 do table.remove(D.recent) end
if D.tab == "recent" then D.dirty = true end
D.save()
end

-- ===== تحميل قائمة الرقصات من الإنترنت (بيانات فقط) =====
function D.httpGet(url, noBlock)
-- request أولاً لأنه ما يجمّد اللعبة أثناء التحميل (HttpGet يحجب الإطار)
local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request)
or (type(syn) == "table" and type(syn.request) == "function" and syn.request) or nil
if req then
local ok2, res = pcall(req, { Url = url, Method = "GET" })
if ok2 and type(res) == "table" and type(res.Body) == "string" and #res.Body > 20 then return res.Body end
end
-- طلبات الخلفية (ترجمة / فحص الصور) ما تستخدم HttpGet أبداً لأنه يجمّد اللعبة وقت المشي
if noBlock then return nil end
local ok, body = pcall(function() return game:HttpGet(url) end)
if ok and type(body) == "string" and #body > 20 then return body end
return nil
end

function D.ingest(raw)
local a = string.find(raw, "[", 1, true)
if not a then return 0 end
local n = 0
local step = D.slicer()
local lines = {}
local function take(it)
if type(it) == "table" and it.id and type(it.name) == "string" then
local k = D.key(tonumber(it.id) or it.id)
lines[#lines + 1] = k .. "\t" .. string.gsub(it.name, "[\t\r\n]", " ")
if not D.byKey[k] then
D.add({ en = it.name, id = tonumber(it.id) or it.id, kind = "emote" })
n += 1
end
end
end
-- نفك كل عنصر لحاله وعلى دفعات (فك الملف كله مرة وحدة كان يجمّد اللعبة)
for obj in string.gmatch(string.sub(raw, a), "%b{}") do
local ok, it = pcall(function() return HttpService:JSONDecode(obj) end)
if ok then take(it) end
step()
end
if #lines == 0 then
local ok, d = pcall(function() return HttpService:JSONDecode(raw) end)
if ok and type(d) == "table" then
for _, it in ipairs(d.data or d) do
take(it)
step()
end
end
end
D.lastTsv = table.concat(lines, "\n")
return n
end

-- قراءة القائمة المحفوظة (نص بسيط، بدون JSON ثقيل)
function D.ingestTsv(raw)
local step = D.slicer()
local n = 0
for id, name in string.gmatch(raw, "(%d+)\t([^\n]*)") do
if not D.byKey[id] then
D.add({ en = name, id = tonumber(id) or id, kind = "emote" })
n += 1
end
step()
end
return n
end

-- ===== فحص الصور: أي رقصة ما لها صورة تنخفي من القائمة (النتيجة تنحفظ بملف) =====
function D.thumbSave()
if type(writefile) ~= "function" then return end
pcall(function()
local lines = {}
for k in pairs(D.thumbOk) do lines[#lines + 1] = k .. "\t1" end
for k in pairs(D.thumbBad) do lines[#lines + 1] = k .. "\t0" end
writefile(D.THF, table.concat(lines, "\n"))
end)
end

-- الشغل الخلفي ينتظر لين تقف (ما نشتغل وانت تمشي)
function D.waitIdle()
while not D.closed do
local hum = getHumanoid()
if not (hum and hum.MoveDirection.Magnitude > 0.1) then return end
task.wait(0.5)
end
end

-- فحص الصور محلياً (بدون أي طلب إنترنت): بعد ما تظهر الصفحة بثواني نسأل المحرّك هل صورة الرقصة فشل تحميلها،
-- وإذا فشلت مرتين متتاليتين تنخفي الرقصة وتنحفظ النتيجة. يشتغل فقط على الرقصات الظاهرة وأنت واقف.
D.thumbFail = {}
function D.checkShown()
D.chkTick = (D.chkTick or 0) + 1
local my = D.chkTick
task.delay(4, function()
if my ~= D.chkTick or D.closed or not D.isOpen then return end
pcall(function()
local hum = getHumanoid()
if hum and hum.MoveDirection.Magnitude > 0.1 then return end
local CP = game:GetService("ContentProvider")
local FAIL, OK = Enum.AssetFetchStatus.Failure, Enum.AssetFetchStatus.Success
local suspects = {}
for i = 1, D.perPage do
local e, img = D.shown[i], D.thumbs[i]
if e and e.kind ~= "custom" and img and img.Image ~= "" then
local k = D.key(e.id)
if not D.thumbOk[k] and not D.thumbBad[k] then
local ok, st = pcall(function() return CP:GetAssetFetchStatus(img.Image) end)
if ok and st == OK then
D.thumbOk[k] = true
elseif ok and st == FAIL then
suspects[#suspects + 1] = { k = k, img = img }
end
end
end
end
if #suspects == 0 then return end
task.delay(4, function()
if D.closed then return end
local found = false
pcall(function()
for _, sp in ipairs(suspects) do
local ok, st = pcall(function() return CP:GetAssetFetchStatus(sp.img.Image) end)
if ok and st == FAIL and not D.thumbOk[sp.k] then
D.thumbBad[sp.k] = true
found = true
end
end
end)
if found then
D.thumbSave()
D.dirty = true
D.refresh()
end
end)
end)
end)
end

function D.arAll()
if D.arBusy then return end
D.arBusy = true
task.spawn(function()
local step = D.slicer()
for i, e in ipairs(D.list) do
if e.en and not e.ar then
local cached = D.trCache[e.en]
if cached then
e.ar = cached
else
local r, partial = D.ar(e.en)
e.ar, e.arPartial = r, partial
end
end
step()
end
D.arBusy = false
D.dirty = true
D.refresh()
D.trWorker()
end)
end

function D.fetchOnline(silent)
if D.loading then return end
D.loading = true
D.refresh()
task.spawn(function()
local body = D.httpGet(D.SRC)
local n = 0
if body then
n = D.ingest(body)
if type(writefile) == "function" and D.lastTsv and #D.lastTsv > 20 then
pcall(writefile, D.LISTF, D.lastTsv)
pcall(writefile, D.FETCHF, tostring(os.time()))
end
D.lastTsv = nil
end
D.loading = false
D.dirty = true
D.refresh()
if not body then
if not silent or #D.list <= #D.BASE then notify("تعذّر تحميل قائمة الرقصات من الإنترنت", "error") end
elseif not silent then
notify(n > 0 and ("تمت إضافة " .. D.an(n) .. " رقصة جديدة") or "القائمة محدّثة")
end
end)
end

function D.boot()
if D.booted then return end
D.booted = true
task.spawn(function()
task.wait(1.0) -- نخلي الواجهة تظهر أول، وبعدين نحمّل البيانات بالخلفية
D.loadCaches()
pcall(function()
if type(isfile) == "function" and type(readfile) == "function" then
if isfile(D.LISTF) then
D.ingestTsv(readfile(D.LISTF))
elseif isfile(D.CACHE) then
D.ingest(readfile(D.CACHE))
end
end
end)
D.dirty = true
D.refresh()
local fresh = false
pcall(function()
if type(isfile) == "function" and isfile(D.FETCHF) then
local t = tonumber(readfile(D.FETCHF))
fresh = t ~= nil and os.time() - t < 43200
end
end)
if not (fresh and #D.list > #D.BASE) then
D.fetchOnline(true)
end
end)
end

-- ===== ترجمة تلقائية بدفعات للأسماء اللي بقي فيها كلمات غير معروفة (بالخلفية، بدون تعليق) =====
D.TRF, D.MAPF = "skrob_DanceAr.tsv", "skrob_DanceAnim.tsv"
D.trCache, D.trFail = {}, {}

-- تحميل الملفات المحفوظة (ترجمة + أرقام الأنيميشن + الصور) مرة وحدة، بالخلفية وبدون تجميد
function D.loadCaches()
if D.cachesLoaded then return end
D.cachesLoaded = true
if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
local step = D.slicer()
local function readTsv(file, fn)
if not isfile(file) then return false end
local okR, raw = pcall(readfile, file)
if not okR or type(raw) ~= "string" then return false end
for a, b in string.gmatch(raw, "([^\t\n]+)\t([^\n]*)") do
fn(a, b)
step()
end
return true
end
pcall(function()
if not readTsv(D.TRF, function(a, b) D.trCache[a] = b end) and isfile("skrob_DanceAr.json") then
local d = HttpService:JSONDecode(readfile("skrob_DanceAr.json"))
if type(d) == "table" then
for k, v in pairs(d) do D.trCache[k] = v end
D.mapDirty = true
end
end
end)
pcall(function()
if not readTsv(D.MAPF, function(a, b) D.animOf[a] = tonumber(b) end) and isfile("skrob_DanceAnim.json") then
local d = HttpService:JSONDecode(readfile("skrob_DanceAnim.json"))
if type(d) == "table" then
for k, v in pairs(d) do D.animOf[k] = tonumber(v) end
D.mapDirty = true
end
end
end)
pcall(function()
if not readTsv(D.THF, function(a, b)
if b == "1" then D.thumbOk[a] = true elseif b == "0" then D.thumbBad[a] = true end
end) and isfile(D.THF_OLD) then
local d = HttpService:JSONDecode(readfile(D.THF_OLD))
if type(d) == "table" then
for _, k in ipairs(d.ok or {}) do D.thumbOk[tostring(k)] = true end
for _, k in ipairs(d.bad or {}) do D.thumbBad[tostring(k)] = true end
end
end
end)
end

-- الحفظ: كل ١٥ ثانية مرة وحدة بس لو تغيّر شي (قبل كان كل ٣ ثواني ويكتب كل الترجمة)
function D.saveMaps()
D.mapDirty = true
if type(writefile) ~= "function" or D.mapQ then return end
D.mapQ = true
task.delay(15, function()
D.mapQ = false
if not D.mapDirty then return end
D.mapDirty = false
pcall(function()
local a = {}
for k, v in pairs(D.trCache) do
a[#a + 1] = string.gsub(k, "[\t\r\n]", " ") .. "\t" .. string.gsub(tostring(v), "[\t\r\n]", " ")
end
writefile(D.TRF, table.concat(a, "\n"))
local m = {}
for k, v in pairs(D.animOf) do m[#m + 1] = k .. "\t" .. string.format("%.0f", v) end
writefile(D.MAPF, table.concat(m, "\n"))
end)
end)
end

function D.needsTr(e)
return e.en and e.arPartial == true and not D.trCache[e.en] and not D.trFail[e.en]
end

function D.trBatch(list)
if #list == 0 then return true end
local names = {}
for i, e in ipairs(list) do names[i] = e.en end
local url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=ar&dt=t&q="
.. HttpService:UrlEncode(table.concat(names, "\n"))
local body = D.httpGet(url, true)
if not body then return false end
local ok, d = pcall(function() return HttpService:JSONDecode(body) end)
local seg = ok and type(d) == "table" and d[1]
local lines = {}
if type(seg) == "table" then
local parts = {}
for _, s in ipairs(seg) do
if type(s) == "table" and type(s[1]) == "string" then parts[#parts + 1] = s[1] end
end
for line in string.gmatch(table.concat(parts) .. "\n", "(.-)\n") do lines[#lines + 1] = line end
while #lines > #list and lines[#lines] == "" do lines[#lines] = nil end
end
if #lines == #list then
for i, e in ipairs(list) do
local t = lines[i]
if t and t ~= "" then
D.trCache[e.en] = t
e.ar, e.arPartial = t, nil
else
D.trFail[e.en] = true
end
end
return true
end
if #list == 1 then
D.trFail[list[1].en] = true
return true
end
local mid = math.floor(#list / 2)
local a, b = {}, {}
for i, e in ipairs(list) do
if i <= mid then a[#a + 1] = e else b[#b + 1] = e end
end
local r1 = D.trBatch(a)
task.wait(0.4)
local r2 = D.trBatch(b)
return r1 and r2
end

D.ONLINE_TR = false -- الترجمة من الإنترنت متوقفة (كانت تسبب تعليق عند التنقل)؛ الترجمات المحفوظة تبقى شغالة
function D.trWorker()
if not D.ONLINE_TR or D.trRun or not D.arabic then return end
D.trRun = true
task.spawn(function()
local idle, fails = 0, 0
while not D.closed and idle < 2 and fails < 3 do
local batch, inB = {}, {}
if D.isOpen then
for _, e in ipairs(D.shown) do
if e and D.needsTr(e) and not inB[e] and #batch < 30 then batch[#batch + 1] = e inB[e] = true end
end
end
if #batch == 0 then
idle += 1
task.wait(4)
else
idle = 0
D.waitIdle()
if D.trBatch(batch) then fails = 0 else fails += 1 end
D.saveMaps()
if D.win and D.isOpen then D.refresh() end
task.wait(1.5)
end
end
D.trRun = false
end)
end

-- ===== التشغيل =====
function D.stop()
D.token += 1
if D.track then
local tr = D.track
D.track, D.nowKey = nil, nil
pcall(function() tr:Stop(0.2) end)
task.delay(0.4, function() pcall(function() tr:Destroy() end) end)
end
end

-- يحوّل رقم رقصة الكتالوج إلى رقم الأنيميشن الفعلي
function D.resolve(e)
if e.kind == "anim" then return e.id end
local k = D.key(e.id)
if D.animOf[k] then return D.animOf[k] end
local aid
local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. k) end)
if ok and type(objs) == "table" then
for _, o in ipairs(objs) do
local a = o:IsA("Animation") and o or o:FindFirstChildWhichIsA("Animation", true)
if a then
aid = tonumber(string.match(a.AnimationId, "%d+"))
break
end
end
for _, o in ipairs(objs) do pcall(function() o:Destroy() end) end
end
if aid then D.animOf[k] = aid end
return aid
end

function D.load(animator, id, my)
local anim = Instance.new("Animation")
anim.AnimationId = "rbxassetid://" .. D.key(id)
local ok, tr = pcall(function() return animator:LoadAnimation(anim) end)
if not ok or not tr then return nil end
local t0 = os.clock()
while tr.Length == 0 and os.clock() - t0 < 2.5 and D.token == my do task.wait(0.05) end
if D.token ~= my then
pcall(function() tr:Destroy() end)
return nil, true
end
if tr.Length == 0 then
pcall(function() tr:Destroy() end)
return nil
end
return tr
end

function D.play(e)
D.loadCaches()
local hum = getHumanoid()
if not hum or hum.Health <= 0 then
notify("الشخصية غير متوفرة", "error")
return
end
local r6 = hum.RigType == Enum.HumanoidRigType.R6
if r6 and not e.r6 then
notify("هذي الرقصة لشخصيات R15 فقط", "error")
return
end
D.stop()
local my = D.token
D.busy = true
D.refresh()
local animator = hum:FindFirstChildOfClass("Animator")
if not animator then
animator = Instance.new("Animator")
animator.Parent = hum
end
task.spawn(function()
local tr, cancelled
local k = D.key(e.id)
local function try(id)
if not id or D.bad[id] or tr or cancelled then return end
local t, c = D.load(animator, id, my)
if c then cancelled = true return end
if t then tr = t else D.bad[id] = true end
end
-- التشغيل عن طريق محرّك اللعبة (يحمّل بالخلفية بدون تجميد) وبعدها نحفظ رقم الأنيميشن للمرات الجاية
local function engine()
if tr or cancelled then return end
local okE, succ, t2 = pcall(function() return hum:PlayEmoteAndGetAnimTrackById(tonumber(e.id)) end)
if D.token ~= my then
if okE and succ and t2 then pcall(function() t2:Stop(0) end) end
cancelled = true
return
end
if okE and succ and t2 then
tr = t2
pcall(function()
local an = t2.Animation
local n = an and tonumber(string.match(an.AnimationId, "%d+"))
if n then
D.animOf[k] = n
D.saveMaps()
end
end)
end
end
if r6 and e.r6 then
try(e.r6)
elseif e.kind == "emote" then
if D.animOf[k] then try(D.animOf[k]) end
engine()
if not tr and not cancelled then try(D.resolve(e)) end
elseif e.kind == "custom" then
try(e.id)
if not tr and not cancelled then engine() end
if not tr and not cancelled then try(D.resolve(e)) end
else
try(e.id)
end
D.busy = false
if cancelled or D.token ~= my then
if tr then pcall(function() tr:Stop(0) end) end
return
end
if not tr then
notify("هذي الرقصة ما تشتغل على شخصيتك", "error")
D.refresh()
return
end
tr.Priority = Enum.AnimationPriority.Action4
tr.Looped = D.loop
if not tr.IsPlaying then tr:Play(0.2) end
tr:AdjustSpeed(D.speed)
D.track, D.nowKey, D.last = tr, k, e
D.pushRecent(e)
D.refresh()
end)
end

function D.random()
local pool = D.view
if #pool == 0 or D.tab == "recent" then pool = D.list end
if #pool == 0 then return end
D.play(pool[math.random(1, #pool)])
end

local Players = game:GetService("Players")
track(RunService.Heartbeat:Connect(function(dt)
D.acc += dt
if D.acc < 0.12 or not D.track then return end
D.acc = 0
local hum = getHumanoid()
if not hum or hum.Health <= 0 or not D.track.IsPlaying then
D.stop()
D.refresh()
elseif not D.walkDance and (hum.MoveDirection.Magnitude > 0.2 or hum.Jump) then
D.stop()
D.refresh()
end
end))
-- بعد الرسبنة: يوقف الرقصة القديمة، وإذا «إعادة الرقصة بعد الرسبنة» شغّال يعيد آخر رقصة
track(Players.LocalPlayer.CharacterAdded:Connect(function()
D.stop()
D.refresh()
if D.autoReplay and D.last then
local e = D.last
task.delay(2, function()
if not D.track and not D.closed then D.play(e) end
end)
end
end))

-- ===== إضافة رقصة بالـ ID =====
function D.addId(text)
local first, count = nil, 0
for digits in string.gmatch(tostring(text or ""), "%d+") do
local id = tonumber(digits)
if id and #digits >= 5 and #digits <= 15 and not D.byKey[D.key(id)] then
D.customN += 1
local e = { ar = "رقصة مخصصة " .. D.an(D.customN), en = "Custom " .. D.customN, id = id, kind = "custom" }
D.add(e)
table.insert(D.recent, 1, D.key(id))
first = first or e
count += 1
end
end
if count == 0 then
notify("اكتب رقم رقصة صحيح (أو موجود مسبقاً)", "error")
return
end
D.query, D.page, D.tab, D.dirty = "", 1, "recent", true
if D.search then D.search.Text = "" end
D.set.Visible = false
D.refresh()
if count == 1 then D.play(first) else notify("تمت إضافة " .. D.an(count) .. " رقصة") end
end

-- ===== الواجهة: تُبنى عند أول فتح فقط =====
function D.btn(parent, text, x, y, w, h, color, cb)
local b = make("TextButton", {
Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color or THEME.RowSel,
BackgroundTransparency = 0.08, AutoButtonColor = false, Text = text, TextColor3 = THEME.Text,
TextSize = (h <= 28) and 12 or ((h <= 32) and 14 or 16), Font = FONT,
}, parent)
addCorner(b, 12)
addStroke(b, THEME.Line, 1, 0.5)
b.Activated:Connect(function() safe(text, cb) end)
return b
end

D.TABS = { { "all", "الكل" }, { "fav", "♥ المفضلة" }, { "recent", "الأخيرة" } }

function D.refreshSet()
if not D.set then return end
local function paint(b, label, on)
b.Text = (on and "✓  " or "X  ") .. label
b.BackgroundColor3 = on and THEME.On or THEME.Off
end
paint(D.tLoop, "تكرار الرقصة", D.loop)
paint(D.tWalk, "مشي بالرقص", D.walkDance)
paint(D.tAuto, "إعادة الرقصة بعد الرسبنة", D.autoReplay)
if D.tSize then D.tSize.Text = "حجم القائمة:  " .. (D.SIZES[D.sizeIdx] or D.SIZES[2]).name end
D.tLang.Text = "لغة الأسماء:  " .. (D.arabic and "عربي" or "English")
end

function D.fit()
if not D.win or not D.ui then return end
local z = D.SIZES[D.sizeIdx] or D.SIZES[2]
local gs = gui.AbsoluteSize
if gs.X <= 0 then
local cam = workspace.CurrentCamera
gs = cam and cam.ViewportSize or Vector2.new(800, 400)
end
D.ui.Scale = math.max(0.3, math.min(math.min(state.userScale, 0.9) * z.zoom, (gs.X - 16) / D.W, (gs.Y - 16) / D.H))
end

function D.layout()
local z = D.SIZES[D.sizeIdx] or D.SIZES[2]
local W, cols, rows = z.W, z.cols, z.rows
local gridW = W - 20
local cellW = math.floor((gridW - (cols - 1) * 8) / cols)
local gridH = rows * 32 - 4
local navY = 102 + gridH + 4
local barY = navY + 28
D.W, D.H, D.perPage = W, barY + 26 + 6, cols * rows
if not D.win then return end
D.win.Size = UDim2.fromOffset(D.W, D.H)
D.sr.Size = UDim2.fromOffset(gridW, 26)
local n = #D.TABS
local tw = math.floor((gridW - (n - 1) * 4) / n)
for i, tb in ipairs(D.TABS) do
local b = D.tabBtns[tb[1]]
b.Position = UDim2.fromOffset(10 + (i - 1) * (tw + 4), 72)
b.Size = UDim2.fromOffset(tw, 24)
end
D.grid.Size = UDim2.fromOffset(gridW, gridH)
D.gridLayout.CellSize = UDim2.fromOffset(cellW, 28)
for i = #D.rows + 1, D.perPage do D.makeRow(i) end
D.prevBtn.Position = UDim2.fromOffset(10, navY)
D.nextBtn.Position = UDim2.fromOffset(W - 80, navY)
D.pageLbl.Position = UDim2.fromOffset(84, navY)
D.pageLbl.Size = UDim2.fromOffset(W - 168, 24)
D.stopBtn.Position = UDim2.fromOffset(10, barY)
D.minusBtn.Position = UDim2.fromOffset(76, barY)
D.speedLbl.Position = UDim2.fromOffset(104, barY)
D.plusBtn.Position = UDim2.fromOffset(150, barY)
D.randBtn.Position = UDim2.fromOffset(W - 10 - 54 - 4 - 52, barY)
D.setBtn.Position = UDim2.fromOffset(W - 10 - 54, barY)
-- الإعدادات
local bw = gridW - 20
D.set.Size = UDim2.fromOffset(gridW, 222)
D.setTitle.Size = UDim2.fromOffset(gridW, 20)
for _, b in ipairs({ D.tLoop, D.tWalk, D.tAuto, D.tLang, D.backBtn }) do
b.Size = UDim2.fromOffset(bw, 24)
end
D.sizeMinus.Position = UDim2.fromOffset(10, 136)
D.tSize.Position = UDim2.fromOffset(54, 136)
D.tSize.Size = UDim2.fromOffset(bw - 88, 24)
D.sizePlus.Position = UDim2.fromOffset(gridW - 10 - 40, 136)
D.idRow.Size = UDim2.fromOffset(gridW - 130, 26 - 2)
D.addIdBtn.Position = UDim2.fromOffset(gridW - 114, 164)
D.fit()
pcall(clampFrame, D.win)
if D.built then D.refresh() end
end

function D.setSize(i)
D.sizeIdx = ((i - 1) % #D.SIZES) + 1
D.page = 1
D.save()
D.layout()
end

function D.refresh()
if not D.win or not D.isOpen then return end
if D.dirty then D.rebuild() end
local n = #D.view
local pages = math.max(1, math.ceil(n / D.perPage))
D.page = math.clamp(D.page, 1, pages)
for i = 1, #D.rows do
local e = (i <= D.perPage) and D.view[(D.page - 1) * D.perPage + i] or nil
D.shown[i] = e
local b = D.rows[i]
if e then
local on = D.nowKey ~= nil and D.nowKey == D.key(e.id)
if not b.Visible then b.Visible = true end
local col = on and THEME.Accent or THEME.Row
if b.BackgroundColor3 ~= col then b.BackgroundColor3 = col end
local txt = (on and "▶ " or "") .. D.nameOf(e)
if D.labels[i].Text ~= txt then D.labels[i].Text = txt end
local isFav = D.fav[D.key(e.id)] == true
local heart = isFav and "♥" or "♡"
if D.hearts[i].Text ~= heart then D.hearts[i].Text = heart end
local url = "rbxthumb://type=Asset&id=" .. D.key(e.id) .. "&w=150&h=150"
if D.thumbs[i].Image ~= url then D.thumbs[i].Image = url end
else
if b.Visible then b.Visible = false end
end
end
if D.loading and #D.list <= #D.BASE then
D.pageLbl.Text = "جاري تحميل الرقصات..."
else
D.pageLbl.Text = D.an(D.page) .. " / " .. D.an(pages) .. "  •  " .. D.an(n) .. " رقصة" .. (D.loading and "  ⟳" or "")
end
for key, b in pairs(D.tabBtns) do
b.BackgroundColor3 = (D.tab == key) and THEME.Accent or THEME.Row
end
D.speedLbl.Text = D.an(string.format("%.2f", D.speed)) .. "×"
D.stopBtn.BackgroundTransparency = D.track and 0.05 or 0.55
if D.set and D.set.Visible then D.refreshSet() end
D.trWorker()
D.checkShown()
end

function D.build()
if D.win or D.closed then return end
D.layout()
local W, H = D.W, D.H
local gs = gui.AbsoluteSize
if gs.X <= 0 then
local cam = workspace.CurrentCamera
gs = cam and cam.ViewportSize or Vector2.new(800, 400)
end
local sc = math.min(state.userScale, 0.9, (gs.X - 16) / W, (gs.Y - 16) / H)

-- الدائرة: تفتح وتسكر القائمة (وتنسحب)
D.bubble = make("TextButton", {
Name = "skrob_DanceBubble", Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(10, math.max(gs.Y / 2 - 23, 10)),
BackgroundColor3 = THEME.Bg, AutoButtonColor = false, Active = true, Visible = false,
Text = "رقص", TextColor3 = Color3.new(1, 1, 1), TextSize = 14, Font = FONT, ZIndex = 4590,
}, gui)
addCorner(D.bubble, 23)
do
local bs = addStroke(D.bubble, THEME.Accent, 2, 0.15)
make("UIGradient", { Color = ColorSequence.new(THEME.Accent, THEME.Cyan), Rotation = 45 }, bs)
local bsc = make("UIScale", { Scale = 1 }, D.bubble)
local bst
makeDragger(D.bubble, function()
bst = D.bubble.Position
TweenService:Create(bsc, TweenInfo.new(0.1), { Scale = 0.92 }):Play()
end, function(d, moved)
if moved then
D.bubble.Position = UDim2.fromOffset(bst.X.Offset + d.X, bst.Y.Offset + d.Y)
clampFrame(D.bubble)
end
end, function(moved)
TweenService:Create(bsc, TweenInfo.new(0.15), { Scale = 1 }):Play()
if not moved then D.setOpen(not D.isOpen) end
end)
end

D.win = make("Frame", {
Name = "skrob_Dances", Size = UDim2.fromOffset(W, H),
Position = UDim2.fromOffset(math.max((gs.X - W * sc) / 2, 0), math.max((gs.Y - H * sc) / 2, 0)),
BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0,
ClipsDescendants = true, Active = true, Visible = false, ZIndex = 4600,
}, gui)
D.winCorner = addCorner(D.win, 18)
do
local ws = addStroke(D.win, THEME.Accent, 1.5, 0.3)
make("UIGradient", { Color = ColorSequence.new(THEME.Accent, THEME.Cyan), Rotation = 45 }, ws)
end
addGradient(D.win, Color3.fromRGB(5, 10, 28), Color3.fromRGB(9, 18, 46), 135)
D.ui = make("UIScale", { Scale = sc }, D.win)
gui.Destroying:Connect(function() pcall(D.stop) end)

-- الترويسة
local hd = make("Frame", { Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, Active = true }, D.win)
local lg = make("Frame", { Position = UDim2.fromOffset(8, 5), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1 }, hd)
addCorner(lg, 14)
addStroke(lg, Color3.new(1, 1, 1), 2, 0.2)
make("TextLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "skrob", TextColor3 = THEME.Text,
TextSize = 10, Font = Enum.Font.GothamBlack,
}, lg)
make("TextLabel", {
Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -150, 1, 0), BackgroundTransparency = 1,
Text = "skrob  |  الرقصات", TextColor3 = THEME.Text, TextSize = 15, Font = FONT,
TextXAlignment = Enum.TextXAlignment.Left,
}, hd)
local cl = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(26, 26),
BackgroundColor3 = THEME.Danger, BackgroundTransparency = 0.1, Text = "", AutoButtonColor = false,
}, hd)
addCorner(cl, 13)
do
local ic = T.icon("close", cl, 14, Color3.new(1, 1, 1))
ic.AnchorPoint = Vector2.new(0.5, 0.5)
ic.Position = UDim2.fromScale(0.5, 0.5)
end
cl.Activated:Connect(function() D.setOpen(false) end)
do
local fb = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -40, 0.5, 0), Size = UDim2.fromOffset(62, 24),
BackgroundColor3 = Color3.fromRGB(120, 24, 40), BackgroundTransparency = 0.1, Text = "إغلاق نهائي",
TextColor3 = THEME.Text, TextSize = 11, Font = FONT, AutoButtonColor = false,
}, hd)
addCorner(fb, 12)
fb.Activated:Connect(function() safe("إغلاق نهائي", D.closeForever) end)
end
do
local st
makeDragger(hd, function() st = D.win.Position end, function(d)
D.win.Position = UDim2.fromOffset(st.X.Offset + d.X, st.Y.Offset + d.Y)
clampFrame(D.win)
end)
end

-- البحث (اسم أو رقم ID)
local sr = make("Frame", {
Position = UDim2.fromOffset(10, 42), Size = UDim2.fromOffset(280, 26), BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.1,
}, D.win)
D.sr = sr
addCorner(sr, 10)
addStroke(sr, THEME.Line, 1, 0.45)
do
local ic = T.icon("search", sr, 14, THEME.Text, THEME.Cyan)
ic.AnchorPoint = Vector2.new(0, 0.5)
ic.Position = UDim2.new(0, 8, 0.5, 0)
end
D.search = make("TextBox", {
Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -36, 1, 0), BackgroundTransparency = 1, Text = "",
PlaceholderText = "ابحث بالاسم أو الرقم (ID)...", PlaceholderColor3 = Color3.fromRGB(170, 180, 205), TextColor3 = THEME.Text,
TextSize = 13, Font = FONT, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
}, sr)
D.search:GetPropertyChangedSignal("Text"):Connect(function()
D.searchTick = (D.searchTick or 0) + 1
local my = D.searchTick
task.delay(0.25, function()
if my ~= D.searchTick then return end
D.query = D.search.Text
D.page, D.dirty = 1, true
D.refresh()
end)
end)

-- التبويبات
D.tabBtns = {}
for i, tb in ipairs(D.TABS) do
local b = D.btn(D.win, tb[2], 10 + (i - 1) * 71, 72, 67, 24, THEME.Row, function()
D.tab, D.page, D.dirty = tb[1], 1, true
D.refresh()
if tb[1] == "fav" and next(D.fav) == nil then notify("ما عندك مفضلات، اضغط ♥ على أي رقصة") end
end)
D.tabBtns[tb[1]] = b
end

-- شبكة الرقصات (الأعمدة والصفوف حسب حجم القائمة)
D.grid = make("Frame", { Position = UDim2.fromOffset(10, 102), Size = UDim2.fromOffset(280, 156), BackgroundTransparency = 1 }, D.win)
D.gridLayout = make("UIGridLayout", {
CellSize = UDim2.fromOffset(136, 28), CellPadding = UDim2.fromOffset(8, 4), SortOrder = Enum.SortOrder.LayoutOrder,
}, D.grid)
function D.makeRow(i)
local b = make("TextButton", {
BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.1, AutoButtonColor = false, Text = "",
LayoutOrder = i, Visible = false,
}, D.grid)
addCorner(b, 9)
D.thumbs[i] = make("ImageLabel", {
Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = THEME.Bg,
BackgroundTransparency = 0.3, Image = "", ScaleType = Enum.ScaleType.Crop,
}, b)
addCorner(D.thumbs[i], 5)
D.labels[i] = make("TextLabel", {
Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -56, 1, 0), BackgroundTransparency = 1, Text = "",
TextColor3 = THEME.Text, TextSize = 12, Font = FONT, TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = Enum.TextXAlignment.Left,
}, b)
D.hearts[i] = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -2, 0.5, 0), Size = UDim2.fromOffset(24, 24),
BackgroundTransparency = 1, AutoButtonColor = false, Text = "♡", TextColor3 = Color3.fromRGB(225, 232, 255),
TextSize = 19, Font = FONT,
}, b)
D.hearts[i].Activated:Connect(function()
local e = D.shown[i]
if not e then return end
local k = D.key(e.id)
if D.fav[k] then D.fav[k] = nil else D.fav[k] = true end
D.save()
if D.tab == "fav" then D.dirty = true end
D.refresh()
end)
b.Activated:Connect(function()
local e = D.shown[i]
if e then safe("الرقصة", D.play, e) end
end)
D.rows[i] = b
end
for i = 1, D.perPage do D.makeRow(i) end

-- التنقل بين الصفحات
D.prevBtn = D.btn(D.win, "◀ السابق", 10, 262, 70, 24, nil, function()
D.page -= 1
D.refresh()
end)
D.pageLbl = make("TextLabel", {
Position = UDim2.fromOffset(84, 262), Size = UDim2.fromOffset(132, 24), BackgroundTransparency = 1, Text = "",
TextColor3 = THEME.Text, TextSize = 11, Font = FONT,
}, D.win)
D.nextBtn = D.btn(D.win, "التالي ▶", 220, 262, 70, 24, nil, function()
D.page += 1
D.refresh()
end)

-- الشريط السفلي: إيقاف + السرعة + عشوائي + الإعدادات
D.stopBtn = D.btn(D.win, "إيقاف", 10, 290, 62, 26, THEME.Danger, function()
D.stop()
D.refresh()
end)
D.minusBtn = D.btn(D.win, "−", 76, 290, 26, 26, nil, function()
D.speed = math.clamp(D.speed - 0.25, 0.25, 3)
if D.track then D.track:AdjustSpeed(D.speed) end
D.save()
D.refresh()
end)
D.speedLbl = make("TextLabel", {
Position = UDim2.fromOffset(104, 290), Size = UDim2.fromOffset(44, 26), BackgroundTransparency = 1, Text = "",
TextColor3 = THEME.Text, TextSize = 11, Font = FONT,
}, D.win)
D.plusBtn = D.btn(D.win, "+", 150, 290, 26, 26, nil, function()
D.speed = math.clamp(D.speed + 0.25, 0.25, 3)
if D.track then D.track:AdjustSpeed(D.speed) end
D.save()
D.refresh()
end)
D.randBtn = D.btn(D.win, "عشوائي", 180, 290, 52, 26, THEME.Accent, function() D.random() end)
D.setBtn = D.btn(D.win, "إعدادات", 236, 290, 54, 26, nil, function()
D.refreshSet()
D.set.Visible = true
end)

-- نافذة الإعدادات
D.set = make("Frame", {
Position = UDim2.fromOffset(10, 42), Size = UDim2.fromOffset(280, 272), BackgroundColor3 = THEME.Panel,
BackgroundTransparency = 0.04, Visible = false, ZIndex = 20,
}, D.win)
addCorner(D.set, 14)
addStroke(D.set, THEME.Line, 1, 0.4)
D.setTitle = make("TextLabel", {
Position = UDim2.fromOffset(0, 2), Size = UDim2.fromOffset(280, 20), BackgroundTransparency = 1, Text = "الإعدادات",
TextColor3 = THEME.Text, TextSize = 15, Font = FONT,
}, D.set)
D.tLoop = D.btn(D.set, "", 10, 24, 260, 24, THEME.On, function()
D.loop = not D.loop
if D.track then D.track.Looped = D.loop end
D.save()
D.refresh()
end)
D.tWalk = D.btn(D.set, "", 10, 52, 260, 24, THEME.Off, function()
D.walkDance = not D.walkDance
D.save()
D.refresh()
end)
D.tAuto = D.btn(D.set, "", 10, 80, 260, 24, THEME.Off, function()
D.autoReplay = not D.autoReplay
D.save()
D.refresh()
end)
D.tLang = D.btn(D.set, "", 10, 108, 260, 24, nil, function()
D.arabic = not D.arabic
D.save()
D.refresh()
end)
D.sizeMinus = D.btn(D.set, "◀", 10, 136, 40, 24, nil, function() D.setSize(D.sizeIdx - 1) end)
D.tSize = D.btn(D.set, "", 54, 136, 172, 24, THEME.RowSel, function() D.setSize(D.sizeIdx + 1) end)
D.sizePlus = D.btn(D.set, "▶", 230, 136, 40, 24, nil, function() D.setSize(D.sizeIdx + 1) end)
do
local idRow = make("Frame", {
Position = UDim2.fromOffset(10, 164), Size = UDim2.fromOffset(150, 26), BackgroundColor3 = THEME.Row, BackgroundTransparency = 0.1,
}, D.set)
D.idRow = idRow
addCorner(idRow, 10)
addStroke(idRow, THEME.Line, 1, 0.45)
D.idBox = make("TextBox", {
Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), BackgroundTransparency = 1, Text = "",
PlaceholderText = "رقم أو عدة أرقام (ID)", PlaceholderColor3 = Color3.fromRGB(170, 180, 205), TextColor3 = THEME.Text,
TextSize = 13, Font = FONT, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
}, idRow)
end
D.addIdBtn = D.btn(D.set, "إضافة بالـ ID", 166, 164, 104, 26, THEME.Accent, function()
local t = D.idBox.Text
D.idBox.Text = ""
D.addId(t)
end)
D.backBtn = D.btn(D.set, "رجوع", 10, 194, 260, 24, nil, function() D.set.Visible = false end)
D.layout()
D.built = true
end

function D.setOpen(v)
if not D.win then return end
D.isOpen = v
D.win.Visible = v
if v then
D.set.Visible = false
D.refresh()
end
end

function D.closeForever()
D.stop()
D.isOpen = false
if D.win then D.win.Visible = false end
if D.bubble then D.bubble.Visible = false end
notify("تم إغلاق قائمة الرقصات، ترجعها من زر «فتح قائمة الرقصات»")
end

function D.toggle()
if D.closed then
notify("قائمة الرقصات مغلقة نهائيًا، أعد تشغيل السكربت لفتحها", "error")
return
end
D.build()
if not D.win then return end
if not D.bubble.Visible then
D.bubble.Visible = true
D.setOpen(true)
else
D.setOpen(not D.isOpen)
end
D.boot()
end

-- اختصارات الكيبورد: «.» تفتح/تسكر القائمة، و Q / E تنقّل بين الصفحات (والقائمة مفتوحة)
track(UIS.InputBegan:Connect(function(input, gp)
if gp or D.closed or UIS:GetFocusedTextBox() then return end
local k = input.KeyCode
if k == Enum.KeyCode.Period then
safe("الرقصات", D.toggle)
elseif D.isOpen and D.win and (k == Enum.KeyCode.E or k == Enum.KeyCode.Q) then
D.page += (k == Enum.KeyCode.E) and 1 or -1
D.refresh()
end
end))

createButton(page, "{widgets}فتح قائمة الرقصات", function() D.toggle() end)
do
-- زر السكنات: الملاحظة الحمراء الصغيرة داخل الزر نفسه تحت الاسم
local sb = createButton(page, "{widgets}إضافة سكنات", function() T.Skins.toggle() end)
sb.Size = UDim2.new(1, 0, 0, 64)
for _, ch in ipairs(sb:GetChildren()) do
if ch:IsA("TextLabel") then
ch.Size = UDim2.new(1, 0, 0, 42)
elseif ch:IsA("GuiObject") and ch.AnchorPoint == Vector2.new(0, 0.5) then
ch.Position = UDim2.new(0, 14, 0, 21)
end
end
make("TextLabel", {
Name = "KeepColor", Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
Text = "ملاحظة السكن لا يظهر للاعبين يظهر لك فقط", TextColor3 = Color3.fromRGB(255, 70, 70), TextSize = 12, Font = FONT,
}, sb)
end
createToggle(page, "تكرار الرقصة", function() return D.loop end, function(v)
D.loop = v
if D.track then D.track.Looped = v end
D.save()
D.refresh()
end)
createToggle(page, "مشي بالرقص", function() return D.walkDance end, function(v)
D.walkDance = v
D.save()
D.refresh()
end)
createToggle(page, "إعادة الرقصة بعد الرسبنة", function() return D.autoReplay end, function(v)
D.autoReplay = v
D.save()
D.refresh()
end)
end
-- ===== تعريف التنين (دالة مستقلة عشان ما نزيد متغيرات القائمة الرئيسية) =====
-- ===== التنين الأزرق: رسبنة + ركوب + طيران + نار من الفم (محلي: يظهر عندك أنت فقط) =====
T.DragonInit = function()
local DG = { model = nil, parts = nil, wings = nil, mounted = false, vel = Vector3.zero, phase = 0,
held = {}, fireT = 0.28, firing = false, balls = {}, conns = {}, roll = 0 }
T.Dragon = DG
DG.opt = { scale = 1.2, speed = 150, autoMount = true, safeLand = true } -- الركوب التلقائي والنزول الآمن ثابتين (تلقائي دائماً)

local WS = game:GetService("Workspace")
local BLUE = Color3.fromRGB(20, 110, 255)
local BLUE_D = Color3.fromRGB(0, 60, 200)
local CYAN = Color3.fromRGB(90, 220, 255)
local ICE = Color3.fromRGB(190, 240, 255)
local FLAMES = ColorSequence.new({
ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 250, 255)),
ColorSequenceKeypoint.new(0.35, Color3.fromRGB(80, 200, 255)),
ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 70, 255)),
})
local NEON = Enum.Material.Neon

-- ---------- بناء الأجزاء ----------
local function newPart(parent, shape, size, color, mat, trans)
local p
if shape == "wedge" then
p = Instance.new("WedgePart")
else
p = Instance.new("Part")
if shape == "cyl" then p.Shape = Enum.PartType.Cylinder end
end
p.Size = size
p.Color = color
p.Material = mat or NEON
p.Transparency = trans or 0
p.Anchored = true
p.CanCollide = false
p.CanTouch = false
p.CanQuery = false
p.CastShadow = false
p.TopSurface = Enum.SurfaceType.Smooth
p.BottomSurface = Enum.SurfaceType.Smooth
if shape == "ball" then
local m = Instance.new("SpecialMesh")
m.MeshType = Enum.MeshType.Sphere
m.Parent = p
end
p.Parent = parent
return p
end

local function add(list, parent, shape, size, offset, color, extra)
local p = newPart(parent, shape, size, color, NEON, 0)
local e = { part = p, off = offset, kind = "body" }
if extra then for k, v in pairs(extra) do e[k] = v end end
list[#list + 1] = e
return e
end

function DG.build(cf)
DG.destroyModel()
local s = DG.opt.scale
local model = Instance.new("Model")
model.Name = "skrob_Dragon"
model.Parent = WS
local L = {}
local function V(x, y, z) return Vector3.new(x * s, y * s, z * s) end
local function O(x, y, z) return CFrame.new(x * s, y * s, z * s) end
local FLIP = CFrame.Angles(0, math.rad(180), 0)

-- الجسم (الأمام = -Z)
add(L, model, "ball", V(10, 9, 20), O(0, 0, 0), BLUE)
add(L, model, "ball", V(7.5, 5, 16), O(0, -2.2, -0.5), CYAN)
add(L, model, "ball", V(8.5, 8, 9), O(0, 0.6, -8), BLUE)
-- الرقبة (3 قطع)
add(L, model, "ball", V(5.6, 5.6, 8), O(0, 3.2, -12.2), BLUE, { kind = "neck", idx = 1 })
add(L, model, "ball", V(4.8, 4.8, 7), O(0, 6.4, -15.6), BLUE, { kind = "neck", idx = 2 })
add(L, model, "ball", V(4.2, 4.2, 6.2), O(0, 9.4, -18.2), BLUE, { kind = "neck", idx = 3 })
-- الرأس
add(L, model, "ball", V(5.4, 4.6, 8.4), O(0, 11.4, -22), BLUE, { kind = "head" })
local snout = add(L, model, "ball", V(3.6, 2.8, 6.4), O(0, 10.7, -26.6), BLUE_D, { kind = "head" })
add(L, model, "ball", V(3.4, 1.3, 6.2), O(0, 8.9, -26), CYAN, { kind = "jaw" })
for _, sd in ipairs({ -1, 1 }) do
add(L, model, "ball", V(1.1, 1.3, 1.6), O(sd * 2.3, 12.4, -23.2), ICE, { kind = "head" })
add(L, model, "cyl", V(5, 0.9, 0.9), O(sd * 2.4, 14.6, -18.6), ICE,
{ kind = "head", rot = CFrame.Angles(math.rad(-35), sd * math.rad(20), 0) * CFrame.Angles(0, math.rad(-90), 0) })
add(L, model, "cyl", V(3.2, 0.6, 0.6), O(sd * 3.96, 11.5, -19.7), CYAN,
{ kind = "head", rot = CFrame.Angles(0, sd * math.rad(45), 0) * CFrame.Angles(0, math.rad(-90), 0) })
end
-- زعانف الظهر
for i = 0, 8 do
local h = 3.2 - math.abs(i - 3) * 0.28
add(L, model, "wedge", V(0.7, h, 2.4), O(0, 4.3 - i * 0.12, -9 + i * 2.6), ICE, { rot = FLIP })
end
-- الذيل
for i = 1, 8 do
local k = i / 8
local d = 9 + i * 3.6
add(L, model, "ball", V(7 * (1 - k * 0.8) + 1, 6 * (1 - k * 0.8) + 1, 6.4), O(0, 0.3 + k * 0.5, d), BLUE,
{ kind = "tail", idx = i })
if i < 7 then
add(L, model, "wedge", V(0.5, 2.4 * (1 - k * 0.6), 2), O(0, 3 * (1 - k * 0.8) + 0.8, d), ICE,
{ kind = "tail", idx = i, rot = FLIP })
end
end
add(L, model, "wedge", V(0.6, 5, 6), O(0, 0.8, 40.6), CYAN, { kind = "tail", idx = 9, rot = FLIP })
-- الأرجل
for _, sd in ipairs({ -1, 1 }) do
for _, z in ipairs({ -5, 6.5 }) do
add(L, model, "ball", V(3.4, 6.5, 3.8), O(sd * 4.4, -4.6, z), BLUE_D)
add(L, model, "ball", V(3, 1.6, 4.4), O(sd * 4.5, -7.6, z - 0.8), CYAN)
end
end

-- الأجنحة
local wings = {}
for _, sd in ipairs({ -1, 1 }) do
local W = { side = sd, pieces = {} }
-- القطعة الأولى: عظم + 3 أشرطة غشاء
W.pieces[#W.pieces + 1] = { part = newPart(model, "cyl", Vector3.new(16 * s, 1.5 * s, 1.5 * s), BLUE_D, NEON, 0),
seg = 1, lcf = CFrame.new(sd * 8 * s, 0, 0) }
for k = 1, 3 do
local kk = k / 3
local ang = math.rad(18 + kk * 62)
local dir = Vector3.new(sd * math.cos(ang) * (1 - 0.25 * kk), 0, math.sin(ang)).Unit
local len = (13 - kk * 4) * s
local origin = Vector3.new(sd * 16 * s * (1 - kk * 0.55), 0, 0)
local center = origin + dir * (len / 2)
W.pieces[#W.pieces + 1] = { part = newPart(model, "block", Vector3.new(len * 0.28, 0.18 * s, len), CYAN, NEON, 0.35),
seg = 1, lcf = CFrame.lookAt(center, center + dir) }
end
-- القطعة الثانية: عظم + 5 أشرطة
W.pieces[#W.pieces + 1] = { part = newPart(model, "cyl", Vector3.new(20 * s, 1.1 * s, 1.1 * s), BLUE_D, NEON, 0),
seg = 2, lcf = CFrame.new(sd * 10 * s, 0, 0) }
for k = 1, 5 do
local kk = (k - 1) / 4
local ang = math.rad(-25 + kk * 70)
local dir = Vector3.new(sd * math.cos(ang), 0, math.sin(ang)).Unit
local len = (20 - kk * 8) * s
local center = dir * (len / 2)
W.pieces[#W.pieces + 1] = { part = newPart(model, "block", Vector3.new(len * 0.3, 0.16 * s, len), CYAN, NEON, 0.3),
seg = 2, lcf = CFrame.lookAt(center, center + dir) }
end
wings[#wings + 1] = W
end

-- أضواء + هالة
local pl = Instance.new("PointLight")
pl.Color = Color3.fromRGB(60, 160, 255)
pl.Brightness = 4
pl.Range = 60
pl.Parent = L[1].part
local hi = Instance.new("Highlight")
hi.FillColor = Color3.fromRGB(30, 120, 255)
hi.OutlineColor = Color3.fromRGB(150, 230, 255)
hi.FillTransparency = 0.82
hi.OutlineTransparency = 0.25
hi.Parent = model

-- الفم: مؤثر النار + الشرر + وهج
local mouth = Instance.new("Attachment")
mouth.Position = Vector3.new(0, -0.3 * s, -3.4 * s)
mouth.Parent = snout.part
local fire = Instance.new("ParticleEmitter")
fire.Texture = "rbxasset://textures/particles/fire_main.dds"
fire.Color = FLAMES
fire.LightEmission = 1
fire.LightInfluence = 0
fire.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 2.5 * s), NumberSequenceKeypoint.new(0.5, 6 * s), NumberSequenceKeypoint.new(1, 1 * s) })
fire.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.4), NumberSequenceKeypoint.new(1, 1) })
fire.Lifetime = NumberRange.new(0.6, 1.1)
fire.Speed = NumberRange.new(70, 110)
fire.SpreadAngle = Vector2.new(9, 9)
fire.Rate = 0
fire.Rotation = NumberRange.new(0, 360)
fire.RotSpeed = NumberRange.new(-90, 90)
fire.EmissionDirection = Enum.NormalId.Front
fire.Parent = mouth
local spark = Instance.new("ParticleEmitter")
spark.Texture = "rbxasset://textures/particles/sparkles_main.dds"
spark.Color = ColorSequence.new(CYAN)
spark.LightEmission = 1
spark.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.2 * s), NumberSequenceKeypoint.new(1, 0) })
spark.Lifetime = NumberRange.new(0.5, 1)
spark.Speed = NumberRange.new(40, 90)
spark.SpreadAngle = Vector2.new(18, 18)
spark.Rate = 0
spark.EmissionDirection = Enum.NormalId.Front
spark.Parent = mouth
local ml = Instance.new("PointLight")
ml.Color = Color3.fromRGB(90, 190, 255)
ml.Brightness = 0
ml.Range = 40
ml.Parent = snout.part
-- شرر ناعم حول الجسم
local trailEm = Instance.new("ParticleEmitter")
trailEm.Texture = "rbxasset://textures/particles/sparkles_main.dds"
trailEm.Color = ColorSequence.new(CYAN)
trailEm.LightEmission = 1
trailEm.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4 * s), NumberSequenceKeypoint.new(1, 0) })
trailEm.Lifetime = NumberRange.new(0.8, 1.6)
trailEm.Speed = NumberRange.new(1, 4)
trailEm.SpreadAngle = Vector2.new(180, 180)
trailEm.Rate = 18
trailEm.Parent = L[1].part

DG.model, DG.parts, DG.wings = model, L, wings
DG.snout, DG.fire, DG.spark, DG.mouthLight = snout.part, fire, spark, ml
DG.baseCF = cf
DG.cf = cf
DG.shownBase = cf
DG.vel = Vector3.zero
DG.phase = 0
end

-- ---------- تحريك كل إطار ----------
function DG.animate(dt)
local m = DG.model
if not m or not m.Parent then return end
local s = DG.opt.scale
local boost = math.clamp(DG.vel.Magnitude / math.max(DG.opt.speed, 1), 0, 1.6)
local freq = (DG.mounted and 2.2 or 1.4) + boost * 3.2
DG.phase = DG.phase + dt * freq * math.pi * 2
local flapAng = 0.18 + math.sin(DG.phase) * (0.75 - boost * 0.25)
local elbowAng = -0.15 + math.sin(DG.phase - 0.9) * (0.55 - boost * 0.2)
local base = DG.cf * CFrame.new(0, math.sin(DG.phase * 0.5) * 0.6 * s, 0)
local parts, cfs, n = {}, {}, 0
local function put(p, c) n = n + 1; parts[n] = p; cfs[n] = c end
local jawPivot = CFrame.new(0, 10 * s, -23 * s)
local jawOpen = DG.firing and (0.5 + math.sin(os.clock() * 20) * 0.1) or 0.04
for _, e in ipairs(DG.parts) do
local c
if e.kind == "tail" then
local k = (e.idx or 1) / 9
c = base * CFrame.new(math.sin(DG.phase * 0.6 - k * 2.2) * k * 6 * s, -k * k * 2 * s, 0) * e.off
elseif e.kind == "neck" then
c = base * CFrame.new(math.sin(DG.phase * 0.4 + (e.idx or 1)) * 0.35 * s, 0, 0) * e.off
elseif e.kind == "jaw" then
c = base * jawPivot * CFrame.Angles(-jawOpen, 0, 0) * (jawPivot:Inverse() * e.off)
else
c = base * e.off
end
if e.rot then c = c * e.rot end
put(e.part, c)
end
for _, W in ipairs(DG.wings) do
local sd = W.side
local sh = base * CFrame.new(sd * 4.2 * s, 4.4 * s, -3 * s) * CFrame.Angles(0, 0, sd * flapAng)
local el = sh * CFrame.new(sd * 16 * s, 0, 0) * CFrame.Angles(0, -sd * 0.35, 0) * CFrame.Angles(0, 0, sd * elbowAng)
for _, pc in ipairs(W.pieces) do
put(pc.part, (pc.seg == 1 and sh or el) * pc.lcf)
end
end
WS:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
DG.shownBase = base
end

-- ---------- النار والكرات ----------
function DG.mouthPos()
local sp = DG.snout
if not sp then return DG.cf.Position end
return (sp.CFrame * CFrame.new(0, 0, -3.4 * DG.opt.scale)).Position
end

local function rayParams()
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local ex = {}
if DG.model then ex[#ex + 1] = DG.model end
if player.Character then ex[#ex + 1] = player.Character end
rp.FilterDescendantsInstances = ex
return rp
end

function DG.aimDir(origin)
local cam = WS.CurrentCamera
if not cam then return DG.cf.LookVector end
local res = WS:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 3000, rayParams())
local target = res and res.Position or (cam.CFrame.Position + cam.CFrame.LookVector * 1500)
local d = target - origin
if d.Magnitude < 8 then return cam.CFrame.LookVector end
return d.Unit
end

function DG.shoot()
if not DG.model then return end
local s = DG.opt.scale
local origin = DG.mouthPos()
local dir = DG.aimDir(origin)
local ball = newPart(WS, "ball", Vector3.new(5, 5, 5) * s, Color3.fromRGB(70, 190, 255), NEON, 0)
ball.Name = "skrob_DragonBall"
ball.CFrame = CFrame.new(origin)
local core = newPart(WS, "ball", Vector3.new(3, 3, 3) * s, ICE, NEON, 0)
core.Name = "skrob_DragonBallCore"
core.CFrame = ball.CFrame
local light = Instance.new("PointLight")
light.Color = Color3.fromRGB(70, 170, 255)
light.Brightness = 6
light.Range = 45
light.Parent = ball
local em = Instance.new("ParticleEmitter")
em.Texture = "rbxasset://textures/particles/fire_main.dds"
em.Color = FLAMES
em.LightEmission = 1
em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 6 * s), NumberSequenceKeypoint.new(1, 0.5) })
em.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
em.Lifetime = NumberRange.new(0.35, 0.6)
em.Speed = NumberRange.new(0, 3)
em.SpreadAngle = Vector2.new(180, 180)
em.Rate = 90
em.Parent = ball
DG.balls[#DG.balls + 1] = { part = ball, core = core, dir = dir, born = os.clock(), pos = origin }
end

function DG.explode(pos)
local s = DG.opt.scale
local b = newPart(WS, "ball", Vector3.new(4, 4, 4) * s, Color3.fromRGB(80, 200, 255), NEON, 0.2)
b.Name = "skrob_DragonBoom"
b.CFrame = CFrame.new(pos)
local lt = Instance.new("PointLight")
lt.Color = Color3.fromRGB(90, 190, 255)
lt.Brightness = 10
lt.Range = 70
lt.Parent = b
local em = Instance.new("ParticleEmitter")
em.Texture = "rbxasset://textures/particles/fire_main.dds"
em.Color = FLAMES
em.LightEmission = 1
em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 8 * s), NumberSequenceKeypoint.new(1, 1) })
em.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
em.Lifetime = NumberRange.new(0.5, 1.1)
em.Speed = NumberRange.new(30, 80)
em.SpreadAngle = Vector2.new(180, 180)
em.Rate = 0
em.Parent = b
em:Emit(40)
local t0 = os.clock()
task.spawn(function()
while b.Parent do
local k = (os.clock() - t0) / 0.5
if k >= 1 then break end
local sz = (4 + k * 22) * s
b.Size = Vector3.new(sz, sz, sz)
b.Transparency = 0.2 + k * 0.8
lt.Brightness = 10 * (1 - k)
task.wait()
end
b:Destroy()
end)
end

function DG.updateBalls(dt)
local rp = rayParams()
for i = #DG.balls, 1, -1 do
local b = DG.balls[i]
local step = b.dir * 260 * dt
local hit = WS:Raycast(b.pos, step, rp)
local dead = false
if hit then
DG.explode(hit.Position)
dead = true
else
b.pos = b.pos + step
b.part.CFrame = CFrame.new(b.pos)
b.core.CFrame = b.part.CFrame
if os.clock() - b.born > 4 then dead = true end
end
if dead then
b.part:Destroy()
b.core:Destroy()
table.remove(DG.balls, i)
end
end
end

-- ---------- الركوب ----------
function DG.mount()
if DG.mounted or not DG.model then return end
local root, hum = getRootPart(), getHumanoid()
if not root or not hum then notify("الشخصية غير متوفرة", "error") return end
DG.saved = { auto = hum.AutoRotate, minZ = player.CameraMinZoomDistance, maxZ = player.CameraMaxZoomDistance }
DG.mounted = true
hum.AutoRotate = false
player.CameraMaxZoomDistance = math.max(player.CameraMaxZoomDistance, 500)
player.CameraMinZoomDistance = math.clamp(40 * DG.opt.scale, 30, 400)
DG.gui.Enabled = true
notify("🐉 ركبت التنين: حرّك + الكاميرا للاتجاه، Space صعود، Ctrl هبوط، F نار")
end

function DG.dismount()
if not DG.mounted then return end
DG.mounted = false
DG.firing = false
if DG.gui then DG.gui.Enabled = false end
local root, hum = getRootPart(), getHumanoid()
local sv = DG.saved
DG.saved = nil
if sv then
pcall(function()
player.CameraMinZoomDistance = sv.minZ
player.CameraMaxZoomDistance = sv.maxZ
end)
end
if hum then
pcall(function()
hum.AutoRotate = (sv == nil) or sv.auto ~= false
hum.Sit = false
hum:ChangeState(Enum.HumanoidStateType.GettingUp)
end)
end
if root then
local pos = root.Position
if DG.opt.safeLand then
local res = WS:Raycast(pos, Vector3.new(0, -4000, 0), rayParams())
if res then pos = res.Position + Vector3.new(0, 4, 0) end
end
local _, yaw = root.CFrame:ToOrientation()
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)
end
if DG.fire then
DG.fire.Rate = 0
DG.spark.Rate = 0
DG.mouthLight.Brightness = 0
end
end

function DG.toggleRide()
if not DG.model then
DG.spawn()
return
end
if DG.mounted then DG.dismount() else DG.mount() end
end

function DG.destroyModel()
if DG.mounted and not DG.rebuilding then DG.dismount() end
for _, b in ipairs(DG.balls) do
pcall(function() b.part:Destroy() end)
pcall(function() b.core:Destroy() end)
end
DG.balls = {}
if DG.model then pcall(function() DG.model:Destroy() end) end
DG.model, DG.parts, DG.wings = nil, nil, nil
end

function DG.spawn()
local root = getRootPart()
if not root then notify("الشخصية غير متوفرة", "error") return end
local s = DG.opt.scale
local flat = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0, 0, -1)
local pos = root.Position + flat * (30 * s) + Vector3.new(0, 10 * s, 0)
DG.build(CFrame.lookAt(pos, pos + flat))
notify("🐉 تم رسبنة التنين الأزرق")
if DG.opt.autoMount then DG.mount() end
end

function DG.remove()
if not DG.model then notify("ما فيه تنين", "error") return end
DG.destroyModel()
notify("تمت إزالة التنين")
end

function DG.rebuildKeep()
if not DG.model then return end
DG.rebuilding = true
local ok = pcall(function() DG.build(DG.baseCF) end)
DG.rebuilding = false
if not ok then DG.destroyModel() end
end

-- ---------- أزرار الشاشة (جوال + كمبيوتر) ----------
local gui = Instance.new("ScreenGui")
gui.Name = "skrob_DragonUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Enabled = false
gui.Parent = playerGui
DG.gui = gui
local function hold(text, pos, color, key, w)
local b = Instance.new("TextButton")
b.AnchorPoint = Vector2.new(1, 1)
b.Position = pos
b.Size = UDim2.fromOffset(w or 64, w or 64)
b.BackgroundColor3 = color
b.BackgroundTransparency = 0.25
b.Text = text
b.TextColor3 = Color3.new(1, 1, 1)
b.TextSize = 26
b.Font = Enum.Font.SourceSansBold
b.AutoButtonColor = false
b.Parent = gui
local c = Instance.new("UICorner")
c.CornerRadius = UDim.new(1, 0)
c.Parent = b
local st = Instance.new("UIStroke")
st.Color = Color3.fromRGB(150, 230, 255)
st.Thickness = 2
st.Transparency = 0.2
st.Parent = b
b.InputBegan:Connect(function(input)
local t = input.UserInputType
if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
DG.held[key] = true
b.BackgroundTransparency = 0
input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
DG.held[key] = false
b.BackgroundTransparency = 0.25
end
end)
end
end)
return b
end
hold("🔥", UDim2.new(1, -120, 1, -70), Color3.fromRGB(20, 100, 255), "fire", 84)
hold("▲", UDim2.new(1, -30, 1, -300), Color3.fromRGB(30, 80, 200), "up")
hold("▼", UDim2.new(1, -30, 1, -220), Color3.fromRGB(30, 80, 200), "down")
local dm = hold("نزول", UDim2.new(1, -226, 1, -70), Color3.fromRGB(200, 50, 70), "x", 64)
dm.TextSize = 18
dm.Activated:Connect(function() DG.dismount() end)

-- ---------- المدخلات والحلقة الرئيسية ----------
DG.conns[#DG.conns + 1] = UserInputService.InputBegan:Connect(function(input, gp)
if gp or not DG.mounted then return end
if input.KeyCode == Enum.KeyCode.F or input.UserInputType == Enum.UserInputType.MouseButton1 then
DG.held.fireKey = true
elseif input.KeyCode == Enum.KeyCode.X then
DG.dismount()
end
end)
DG.conns[#DG.conns + 1] = UserInputService.InputEnded:Connect(function(input)
if input.KeyCode == Enum.KeyCode.F or input.UserInputType == Enum.UserInputType.MouseButton1 then
DG.held.fireKey = false
end
end)

DG.conns[#DG.conns + 1] = RunService.Heartbeat:Connect(function(dt)
dt = math.min(dt, 0.1)
if DG.pendingRebuild and os.clock() >= DG.pendingRebuild then
DG.pendingRebuild = nil
DG.rebuildKeep()
end
if not DG.model then return end
local root, hum = getRootPart(), getHumanoid()
local cam = WS.CurrentCamera
if DG.mounted and (not root or not hum or hum.Health <= 0 or not cam) then
DG.dismount()
end
if DG.mounted then
local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
local flatLook = Vector3.new(look.X, 0, look.Z)
flatLook = flatLook.Magnitude > 0.01 and flatLook.Unit or Vector3.new(0, 0, -1)
local md = hum.MoveDirection
local f, r = md:Dot(flatLook), md:Dot(right)
if md.Magnitude < 0.01 and not UserInputService:GetFocusedTextBox() then
local K = Enum.KeyCode
f = (UserInputService:IsKeyDown(K.W) and 1 or 0) - (UserInputService:IsKeyDown(K.S) and 1 or 0)
r = (UserInputService:IsKeyDown(K.D) and 1 or 0) - (UserInputService:IsKeyDown(K.A) and 1 or 0)
end
local dirv = look * f + right * r
if dirv.Magnitude > 1 then dirv = dirv.Unit end
local up = 0
if DG.held.up or UserInputService:IsKeyDown(Enum.KeyCode.Space) then up = up + 1 end
if DG.held.down or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.C) then up = up - 1 end
local mulK = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 1.8 or 1
local want = (dirv + Vector3.new(0, up * 0.8, 0)) * DG.opt.speed * mulK
DG.vel = DG.vel:Lerp(want, 1 - math.exp(-3.2 * dt))
DG.firing = (DG.held.fire or DG.held.fireKey) and true or false
-- الحركة والاتجاه
local pos = DG.baseCF.Position + DG.vel * dt
local oldLook = DG.baseCF.LookVector
local faceH = Vector3.new(DG.vel.X, 0, DG.vel.Z)
if faceH.Magnitude < 4 then faceH = Vector3.new(oldLook.X, 0, oldLook.Z).Unit * 4 end
local face = Vector3.new(faceH.X, DG.vel.Y * 0.5, faceH.Z).Unit
local turn = oldLook:Cross(face).Y / math.max(dt, 1e-3)
local target = CFrame.lookAt(pos, pos + face)
local cur = CFrame.new(pos) * (DG.baseCF - DG.baseCF.Position)
DG.baseCF = cur:Lerp(target, 1 - math.exp(-3.5 * dt))
DG.roll = DG.roll + (math.clamp(turn * 0.25, -0.6, 0.6) - DG.roll) * (1 - math.exp(-4 * dt))
DG.cf = DG.baseCF * CFrame.Angles(0, 0, DG.roll)
else
DG.vel = DG.vel * (1 - math.min(dt * 3, 1))
DG.firing = false
DG.cf = DG.baseCF
end
-- النار
if DG.firing then
DG.fire.Rate = 220
DG.spark.Rate = 80
DG.mouthLight.Brightness = 8
DG.fireT = DG.fireT + dt
if DG.fireT >= 0.28 then
DG.fireT = 0
DG.shoot()
end
else
DG.fire.Rate = 0
DG.spark.Rate = 0
DG.mouthLight.Brightness = DG.mouthLight.Brightness * 0.85
DG.fireT = 0.28
end
DG.animate(dt)
DG.updateBalls(dt)
-- الراكب (بعد التحريك عشان يتبع حركة الجسم)
if DG.mounted and root and hum then
local s = DG.opt.scale
hum.Sit = true
root.CFrame = DG.shownBase * CFrame.new(0, 4.2 * s + 1.9, -2.2 * s)
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero
end
end)

track({ Disconnect = function()
for _, c in ipairs(DG.conns) do pcall(function() c:Disconnect() end) end
DG.conns = {}
pcall(function() DG.dismount() end)
pcall(function() DG.destroyModel() end)
pcall(function() gui:Destroy() end)
end })
end

if not pcall(T.DragonInit) then warn("[skrob] تعذّر تجهيز التنين") end
-- ===== ميزات إضافية (دالة مستقلة عشان ما نزيد متغيرات القائمة الرئيسية) =====
T.XInit = function()
local X = { opt = {}, conns = {}, orig = {} }
T.X = X
local WS = game:GetService("Workspace")
local RepStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local HttpSvc = game:GetService("HttpService")
local FILE_SET = "skrob_X_settings.json"
local FILE_SRV = "skrob_X_server.json"
local fileOk = (typeof(readfile) == "function" and typeof(writefile) == "function")

-- إعدادات قابلة للحفظ
X.opt = {
tpTouch = false, zeroG = false, gravPct = 0,
followDist = 8, lagOn = false, lagLevel = 2, adaptive = false, adaptiveFps = 30,
clickCps = 10, clickFx = 0.5, clickFy = 0.5, freeSpeed = 60,
}
X.target = nil
X.clickOn = false
X.carrying = false
X.hugging = false
X.sittingOnHead = false
X.cinematic = false
X.cinHidden = {}

local function say(t, k, d) notify(t, k, d) end
local function rootOf(plr)
local ch = plr and plr.Character
return ch and ch:FindFirstChild("HumanoidRootPart"), ch and ch:FindFirstChildOfClass("Humanoid")
end

-- ---------- حفظ / تحميل ----------
local SAVE_AM = { "speed", "jump", "flySpeed", "climbSpeed", "carSpeed", "carFlySpeed", "vBrightV", "vAmbV", "vContrast", "vSat", "vTimeV", "vFovV", "droneSpeed" }
function X.save(silent)
if not fileOk then if not silent then say("الحفظ غير مدعوم في هذا المنفّذ", "error") end return end
local data = { opt = {}, am = {} }
for k, v in pairs(X.opt) do data.opt[k] = v end
for _, k in ipairs(SAVE_AM) do data.am[k] = T.AM[k] end
local ok = pcall(function() writefile(FILE_SET, HttpSvc:JSONEncode(data)) end)
if not silent then say(ok and "تم حفظ الإعدادات" or "تعذّر حفظ الإعدادات", ok and nil or "error") end
end
function X.load(silent)
if not fileOk then return end
local ok, d = pcall(function()
if typeof(isfile) == "function" and not isfile(FILE_SET) then return nil end
return HttpSvc:JSONDecode(readfile(FILE_SET))
end)
if not ok or type(d) ~= "table" then return end
for k, v in pairs(d.opt or {}) do
if X.opt[k] ~= nil and typeof(v) == typeof(X.opt[k]) then X.opt[k] = v end
end
for k, v in pairs(d.am or {}) do
if typeof(v) == "number" and typeof(T.AM[k]) == "number" then T.AM[k] = v end
end
-- ميزات الأفعال ما تشتغل تلقائياً عند التحميل
X.opt.tpTouch, X.opt.zeroG = false, false
X.opt.lagLevel = 2
if not silent then say("تم تحميل الإعدادات") end
end

-- ---------- انتقال عبر اللمس ----------
local taps = {}
local function rayFromScreen(pos)
local cam = WS.CurrentCamera
if not cam then return nil end
local r = cam:ScreenPointToRay(pos.X, pos.Y)
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
local ex = {}
if player.Character then ex[#ex + 1] = player.Character end
rp.FilterDescendantsInstances = ex
return WS:Raycast(r.Origin, r.Direction * 5000, rp)
end
X.conns[#X.conns + 1] = UserInputService.InputBegan:Connect(function(input, gp)
if gp then return end
local t = input.UserInputType
if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then
taps[input] = { p = input.Position, t = os.clock() }
end
end)
X.conns[#X.conns + 1] = UserInputService.InputEnded:Connect(function(input)
local tp = taps[input]
taps[input] = nil
if not tp then return end
local pos = input.Position
local isTap = (Vector2.new(pos.X, pos.Y) - Vector2.new(tp.p.X, tp.p.Y)).Magnitude < 14 and os.clock() - tp.t < 0.4
if not isTap then return end
if X.opt.tpTouch and not X.freeOn then
local hit = rayFromScreen(pos)
local root = rootOf(player)
if hit and root then
local _, yaw = root.CFrame:ToOrientation()
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3.5, 0)) * CFrame.Angles(0, yaw, 0)
end
end
end)

-- ---------- انعدام الجاذبية ----------
function X.applyGravity()
if X.opt.zeroG then
if X.origGrav == nil then X.origGrav = WS.Gravity end
WS.Gravity = X.origGrav * (X.opt.gravPct / 100)
elseif X.origGrav ~= nil then
WS.Gravity = X.origGrav
X.origGrav = nil
end
end

-- ---------- المراقبة / التتبع / التنقل / المعلومات ----------
X.spectating, X.following = false, false
function X.setSpectate(on)
X.spectating = on
if not on then
local cam = WS.CurrentCamera
local _, hum = rootOf(player)
if cam and hum then cam.CameraSubject = hum end
end
end
-- يبقي الهدف محمّل مهما كان بعيد (StreamingEnabled): نذكر آخر مكان انشاف فيه ونطلب تحميل المنطقة حوله (بدون حد للمسافة)
function X.keepTargetLoaded()
local plr = X.target
if not plr then return end
local tr = rootOf(plr)
if tr then X.lastTargetPos = tr.Position return end
local okS, streaming = pcall(function() return workspace.StreamingEnabled end)
if not (okS and streaming == true) then return end
local pos = X.lastTargetPos
if not pos then
if os.clock() - (X.noPosWarn or -100) > 15 then
X.noPosWarn = os.clock()
say("الهدف بعيد وما انحفظ له مكان، اقترب منه مرة وحدة عشان أتتبعه", "error")
end
return
end
if X.targetStreaming then return end
X.targetStreaming = true
task.spawn(function()
pcall(function() player:RequestStreamAroundAsync(pos, 1) end)
X.targetStreaming = false
end)
end
function X.tpToTarget()
local tr = rootOf(X.target)
local root = rootOf(player)
if not tr and root and X.lastTargetPos then
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = CFrame.new(X.lastTargetPos + Vector3.new(0, 5, 5))
say("تم الانتقال لآخر مكان للهدف")
return
end
if not tr or not root then say("اختر لاعب موجود أولاً", "error") return end
root.AssemblyLinearVelocity = Vector3.zero
root.CFrame = tr.CFrame * CFrame.new(0, 2, 5)
say("تم الانتقال للهدف")
end
function X.info()
local plr = X.target
if not plr or not plr.Parent then return "اختر لاعب أولاً" end
local tr, th = rootOf(plr)
local mr = rootOf(player)
local L = {}
L[#L + 1] = "الاسم: " .. plr.DisplayName .. " (@" .. plr.Name .. ")"
L[#L + 1] = "المعرّف: " .. plr.UserId .. " | عمر الحساب: " .. plr.AccountAge .. " يوم"
L[#L + 1] = "الفريق: " .. (plr.Team and plr.Team.Name or "بدون")
if th then
L[#L + 1] = "الصحة: " .. math.floor(th.Health) .. "/" .. math.floor(th.MaxHealth) .. " | السرعة: " .. math.floor(th.WalkSpeed)
L[#L + 1] = th.SeatPart and ("جالس على: " .. th.SeatPart.Name) or "غير جالس"
end
if tr and mr then
local p = tr.Position
L[#L + 1] = "المسافة: " .. math.floor((tr.Position - mr.Position).Magnitude) .. " متر"
L[#L + 1] = string.format("الموقع: %d, %d, %d", p.X, p.Y, p.Z)
end
local names = {}
local ch = plr.Character
if ch then for _, c in ipairs(ch:GetChildren()) do if c:IsA("Tool") then names[#names + 1] = c.Name end end end
local bp = plr:FindFirstChildOfClass("Backpack")
if bp then for _, c in ipairs(bp:GetChildren()) do if c:IsA("Tool") then names[#names + 1] = c.Name end end end
L[#L + 1] = "الأغراض: " .. (#names > 0 and table.concat(names, "، ") or "لا شيء ظاهر")
return table.concat(L, "\n")
end

-- ---------- تقليل اللاق + المضاد التكيفي ----------
X.lagSaved = setmetatable({}, { __mode = "k" })
X.lightSaved = nil
X.lagApplied = 0
local function lagObj(d, level)
if level >= 1 and (d:IsA("PostEffect") or d:IsA("Atmosphere")) then
if X.lagSaved[d] == nil then X.lagSaved[d] = d:IsA("PostEffect") and d.Enabled or d.Density end
if d:IsA("PostEffect") then d.Enabled = false else d.Density = 0 end
end
if level >= 2 and (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles")) then
if X.lagSaved[d] == nil then X.lagSaved[d] = d.Enabled end
d.Enabled = false
end
if level >= 3 then
if d:IsA("Decal") or d:IsA("Texture") then
if X.lagSaved[d] == nil then X.lagSaved[d] = d.Transparency end
d.Transparency = 1
elseif d:IsA("BasePart") and not d:IsA("Terrain") then
if X.lagSaved[d] == nil then X.lagSaved[d] = d.Material end
d.Material = Enum.Material.SmoothPlastic
end
end
end
local function lagRestore(d)
local v = X.lagSaved[d]
if v == nil then return end
pcall(function()
if d:IsA("PostEffect") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then d.Enabled = v
elseif d:IsA("Atmosphere") then d.Density = v
elseif d:IsA("Decal") or d:IsA("Texture") then d.Transparency = v
elseif d:IsA("BasePart") then d.Material = v end
end)
X.lagSaved[d] = nil
end
function X.applyLag(level)
X.lagToken = (X.lagToken or 0) + 1
local token = X.lagToken
X.lagApplied = level
if level <= 0 then
if X.lightSaved then
pcall(function()
Lighting.GlobalShadows = X.lightSaved.shadows
settings().Rendering.QualityLevel = X.lightSaved.quality
end)
X.lightSaved = nil
end
task.spawn(function()
local n = 0
for _, d in ipairs(game:GetDescendants()) do
if X.lagToken ~= token then return end
lagRestore(d)
n += 1
if n % 400 == 0 then task.wait() end
end
end)
return
end
if not X.lightSaved then
X.lightSaved = { shadows = Lighting.GlobalShadows, quality = settings().Rendering.QualityLevel }
end
pcall(function()
Lighting.GlobalShadows = false
settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
end)
task.spawn(function()
local n = 0
for _, d in ipairs(game:GetDescendants()) do
if X.lagToken ~= token then return end
pcall(lagObj, d, level)
n += 1
if n % 400 == 0 then task.wait() end
end
end)
end
X.conns[#X.conns + 1] = WS.DescendantAdded:Connect(function(d)
if X.lagApplied > 0 then pcall(lagObj, d, X.lagApplied) end
end)
function X.setLag(on)
X.opt.lagOn = on
if on then X.applyLag(X.opt.lagLevel) elseif not X.opt.adaptive then X.applyLag(0) end
end

-- ---------- تبديل السيرفر ----------
local function saveServer()
X.prevJob = game.JobId
if fileOk then pcall(writefile, FILE_SRV, HttpSvc:JSONEncode({ place = game.PlaceId, job = game.JobId })) end
end
local function loadServer()
if X.prevJob and X.prevJob ~= game.JobId then return X.prevJob end
if fileOk then
local ok, d = pcall(function()
if typeof(isfile) == "function" and not isfile(FILE_SRV) then return nil end
return HttpSvc:JSONDecode(readfile(FILE_SRV))
end)
if ok and type(d) == "table" and d.place == game.PlaceId and d.job ~= game.JobId then return d.job end
end
return nil
end
local function httpGet(url)
local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request)
or (type(syn) == "table" and type(syn.request) == "function" and syn.request) or nil
if req then
local ok, res = pcall(req, { Url = url, Method = "GET" })
if ok and res and res.Body then return res.Body end
end
local ok, body = pcall(function() return game:HttpGet(url) end)
return ok and body or nil
end
function X.hop()
say("جاري البحث عن سيرفر آخر...")
task.spawn(function()
saveServer()
local body = httpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
local pick
if body then
local ok, d = pcall(function() return HttpSvc:JSONDecode(body) end)
if ok and d and d.data then
local list = {}
for _, sv in ipairs(d.data) do
if sv.id ~= game.JobId and sv.playing and sv.maxPlayers and sv.playing < sv.maxPlayers then list[#list + 1] = sv.id end
end
if #list > 0 then pick = list[math.random(1, math.min(#list, 10))] end
end
end
local ok2
if pick then
ok2 = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, pick, player) end)
else
ok2 = pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
end
if not ok2 then say("فشل تبديل السيرفر", "error") end
end)
end
function X.back()
local job = loadServer()
if not job then say("ما فيه سيرفر سابق محفوظ", "error") return end
say("الرجوع للسيرفر السابق...")
local ok = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, job, player) end)
if not ok then say("فشل الرجوع", "error") end
end
function X.rejoin()
saveServer()
say("إعادة الانضمام...")
local ok
if #Players:GetPlayers() <= 1 then
ok = pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
else
ok = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player) end)
end
if not ok then say("فشلت إعادة الانضمام", "error") end
end

-- ---------- الواجهة الصغيرة (الكلكر) ----------
local gui = make("ScreenGui", { Name = "skrob_XUI", ResetOnSpawn = false, DisplayOrder = 2147483000, IgnoreGuiInset = true }, playerGui)
X.gui = gui
local vim
pcall(function() vim = game:GetService("VirtualInputManager") end)
X.clickAcc = 0
-- لوحة الكلكر (السرعة + زر التشغيل) والدائرة
X.clickShow = false
X.useMouse = not (UserInputService.TouchEnabled and not UserInputService.MouseEnabled)
local panel = make("Frame", {
Position = UDim2.new(0, 10, 0.35, 0), Size = UDim2.fromOffset(176, 98), BackgroundColor3 = Color3.fromRGB(12, 22, 50),
BackgroundTransparency = 0.08, Visible = false, Active = true, ZIndex = 20,
}, gui)
addCorner(panel, 12)
addStroke(panel, Color3.fromRGB(255, 200, 60), 1.5, 0.2)
local speedBox = make("TextBox", {
Position = UDim2.fromOffset(50, 8), Size = UDim2.new(1, -100, 0, 30), BackgroundColor3 = Color3.fromRGB(24, 38, 80),
Text = tostring(X.opt.clickCps), PlaceholderText = "السرعة", TextColor3 = Color3.new(1, 1, 1), TextSize = 17,
Font = Enum.Font.SourceSansBold, ClearTextOnFocus = false, ZIndex = 21,
}, panel)
addCorner(speedBox, 8)
local function mkStep(txt, x)
local b = make("TextButton", {
Position = UDim2.fromOffset(x, 8), Size = UDim2.fromOffset(34, 30), BackgroundColor3 = Color3.fromRGB(60, 150, 245),
Text = txt, TextColor3 = Color3.new(1, 1, 1), TextSize = 24, Font = Enum.Font.SourceSansBold, AutoButtonColor = false, ZIndex = 21,
}, panel)
addCorner(b, 8)
return b
end
local minusBtn = mkStep("-", 10)
local plusBtn = mkStep("+", 132)
local function bumpCps(delta)
X.opt.clickCps = math.clamp((tonumber(X.opt.clickCps) or 10) + delta, 1, 100)
speedBox.Text = tostring(X.opt.clickCps)
end
-- ضغطة وحدة تغيّر 1، والضغط المستمر يكرر بسرعة
local function hookStep(btn, delta)
btn.InputBegan:Connect(function(input)
local t = input.UserInputType
if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
bumpCps(delta)
local held = true
local c
c = input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
held = false
c:Disconnect()
end
end)
task.spawn(function()
task.wait(0.4)
while held do
bumpCps(delta)
task.wait(0.07)
end
end)
end)
end
hookStep(minusBtn, -1)
hookStep(plusBtn, 1)
make("TextLabel", {
Position = UDim2.fromOffset(10, 39), Size = UDim2.new(1, -20, 0, 14), BackgroundTransparency = 1, Text = "نقرة / ثانية",
TextColor3 = Color3.fromRGB(170, 180, 205), TextSize = 12, Font = Enum.Font.SourceSansBold, ZIndex = 21,
}, panel)
local runBtn = make("TextButton", {
Position = UDim2.fromOffset(10, 58), Size = UDim2.new(1, -20, 0, 32), BackgroundColor3 = Color3.fromRGB(40, 150, 90),
Text = "تشغيل", TextColor3 = Color3.new(1, 1, 1), TextSize = 17, Font = Enum.Font.SourceSansBold, AutoButtonColor = false, ZIndex = 21,
}, panel)
addCorner(runBtn, 8)
speedBox.FocusLost:Connect(function()
local t = speedBox.Text
for i, ch in ipairs({ "٠", "١", "٢", "٣", "٤", "٥", "٦", "٧", "٨", "٩" }) do t = string.gsub(t, ch, tostring(i - 1)) end
local n = tonumber(t)
if n then X.opt.clickCps = math.clamp(n, 1, 100) end
speedBox.Text = tostring(X.opt.clickCps)
end)
-- الدائرة (تتحرك بالسحب، والضغط يروح لمركزها)
local marker = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = Color3.fromRGB(255, 60, 60),
BackgroundTransparency = 1, Visible = false, Active = false, ZIndex = 10,
}, gui)
addCorner(marker, 17)
addStroke(marker, Color3.fromRGB(255, 60, 60), 2, 0)
local dot = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4),
BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, Active = false, ZIndex = 11,
}, marker)
addCorner(dot, 2)
-- سهم المؤشر: مرسوم بأشكال داخل الواجهة، رأسه بالضبط على مركز الدائرة (مكان الضغط)، يظهر ويتحرك مع الدائرة دائماً
local arrow = make("Frame", {
Name = "skrobArrow", AnchorPoint = Vector2.new(0, 0), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1,
Visible = false, Active = false, ZIndex = 30,
}, gui)
local arrowScale = make("UIScale", { Scale = 1 }, arrow)
do
local pts = { { 0, 0 }, { 0, 0.86 }, { 0.2, 0.68 }, { 0.34, 1.0 }, { 0.5, 0.93 }, { 0.37, 0.62 }, { 0.64, 0.62 } }
local function fillPoly(col, dx, dy, z)
local step = 0.034
local y = 0.004
while y < 1.02 do
local xs = {}
for i = 1, #pts do
local a, b = pts[i], pts[i % #pts + 1]
if (a[2] <= y and b[2] > y) or (b[2] <= y and a[2] > y) then
xs[#xs + 1] = a[1] + (y - a[2]) / (b[2] - a[2]) * (b[1] - a[1])
end
end
table.sort(xs)
for k = 1, #xs - 1, 2 do
make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((xs[k] + xs[k + 1]) / 2 + dx, y + dy),
Size = UDim2.fromScale(xs[k + 1] - xs[k], step + 0.014), BackgroundColor3 = col, BorderSizePixel = 0,
Active = false, ZIndex = z,
}, arrow)
end
y += step
end
end
for _, o in ipairs({ { -0.05, 0 }, { 0.05, 0 }, { 0, -0.05 }, { 0, 0.05 }, { 0.04, 0.04 }, { -0.04, -0.04 } }) do
fillPoly(Color3.new(0, 0, 0), o[1], o[2], 30)
end
fillPoly(Color3.new(1, 1, 1), 0, 0, 31)
end
function X.pulseArrow()
arrowScale.Scale = 0.7
pcall(function()
TweenService:Create(arrowScale, TweenInfo.new(0.12), { Scale = 1 }):Play()
end)
end
X.conns[#X.conns + 1] = RunService.RenderStepped:Connect(function()
if arrow.Visible then arrow.Position = marker.Position end
end)
local function viewport()
if gui.AbsoluteSize.X > 0 and gui.AbsoluteSize.Y > 0 then return gui.AbsoluteSize end
local cam = WS.CurrentCamera
return cam and cam.ViewportSize or Vector2.new(800, 600)
end
function X.markerCenter()
return marker.AbsolutePosition + marker.AbsoluteSize * 0.5
end
function X.placeMarker()
local vs = viewport()
marker.Position = UDim2.fromOffset(X.opt.clickFx * vs.X, X.opt.clickFy * vs.Y)
end
function X.refreshClickBtn()
panel.Visible = X.clickShow
runBtn.Text = X.clickOn and "إيقاف" or "تشغيل"
runBtn.BackgroundColor3 = X.clickOn and Color3.fromRGB(190, 55, 65) or Color3.fromRGB(40, 150, 90)
marker.Visible = X.clickShow
arrow.Visible = X.clickShow
if X.clickShow then
if X.prevIcon == nil then X.prevIcon = UserInputService.MouseIconEnabled end
pcall(function() UserInputService.MouseIconEnabled = true end)
elseif X.prevIcon ~= nil then
pcall(function() UserInputService.MouseIconEnabled = X.prevIcon end)
X.prevIcon = nil
end
marker.Active = X.clickShow and not X.clickOn
marker.BackgroundTransparency = marker.Active and 0.7 or 1
end
function X.setShow(on)
X.clickShow = on
if not on then X.clickOn = false end
if on then speedBox.Text = tostring(X.opt.clickCps) X.placeMarker() end
X.refreshClickBtn()
end
function X.setClick(on)
X.clickOn = on and X.clickShow
X.clickAcc = 0
X.calTarget = nil
X.refreshClickBtn()
end
runBtn.Activated:Connect(function() X.setClick(not X.clickOn) end)
X.placeMarker()
local drag
marker.InputBegan:Connect(function(input)
if not marker.Active then return end
local t = input.UserInputType
if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
drag = { input = input, start = Vector2.new(input.Position.X, input.Position.Y), base = X.markerCenter() }
input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
drag = nil
local c, vs = X.markerCenter(), viewport()
X.opt.clickFx, X.opt.clickFy = c.X / vs.X, c.Y / vs.Y
end
end)
end
end)
X.conns[#X.conns + 1] = UserInputService.InputChanged:Connect(function(input)
if not drag then return end
if input == drag.input or (drag.input.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement) then
local p = drag.base + (Vector2.new(input.Position.X, input.Position.Y) - drag.start)
local vs = viewport()
marker.Position = UDim2.fromOffset(math.clamp(p.X, 0, vs.X), math.clamp(p.Y, 0, vs.Y))
end
end)
-- معايرة الدقة: نحرّك المؤشر ونقرأ مكانه الحقيقي ونصحّح الفرق لين يطابق مركز الدائرة
X.off = Vector2.zero
function X.calibrate()
if X.calibrating then return end
X.calibrating = true
local c = X.markerCenter()
if X.useMouse and vim then
local sp = c + X.off
local prev = UserInputService:GetMouseLocation()
local moved = false
for i = 1, 8 do
pcall(function() vim:SendMouseMoveEvent(sp.X, sp.Y, game) end)
RunService.RenderStepped:Wait()
RunService.RenderStepped:Wait()
local m = UserInputService:GetMouseLocation()
if (m - prev).Magnitude > 0.01 then moved = true end
local err = c - m
if err.Magnitude < 0.5 then break end
if not moved then break end
sp = sp + err
prev = m
end
X.off = moved and (sp - c) or Vector2.zero
end
X.calTarget = c
X.calibrating = false
end
-- ===== الضغط المباشر على أزرار الواجهة (تشتغل حتى لو الزر من اللعبة نفسها ولا يستجيب للماوس الافتراضي) =====
-- نلقى كل الأزرار تحت مركز الدائرة (واجهة اللعبة + CoreGui) ونطلق إشاراتها: Down ثم Up ثم Click ثم Activated
function X.guiQueryPoint(c)
local inset = Vector2.zero
pcall(function() inset = GuiService:GetGuiInset() end)
if X.gopMode == nil then
local function has(p)
local ok, l = pcall(function() return playerGui:GetGuiObjectsAtPosition(p.X, p.Y) end)
return ok and l ~= nil and table.find(l, marker) ~= nil
end
local mc = X.markerCenter()
local a, b = has(mc), has(mc - Vector2.new(0, inset.Y))
if a and not b then X.gopMode = 0
elseif b and not a then X.gopMode = 1 end
end
if X.gopMode == 0 then return c end
return c - Vector2.new(0, inset.Y)
end
function X.findButtonAt(c)
local qp = X.guiQueryPoint(c)
local roots = { playerGui }
pcall(function() roots[#roots + 1] = game:GetService("CoreGui") end)
for _, root in ipairs(roots) do
local ok, list = pcall(function() return root:GetGuiObjectsAtPosition(qp.X, qp.Y) end)
if ok and list then
for _, o in ipairs(list) do
local sg = o:FindFirstAncestorWhichIsA("ScreenGui")
if not (sg and string.sub(sg.Name, 1, 3) == "skrob") then
local b = o
while b and not b:IsA("GuiButton") do b = b.Parent end
if b and b:IsA("GuiButton") then
local inter = true
pcall(function() inter = b.Interactable ~= false end)
if inter and b.Visible then return b end
end
end
end
end
end
return nil
end
function X.fireSig(sig, ...)
local args = { ... }
local okFs = false
if type(firesignal) == "function" then
okFs = pcall(function() firesignal(sig, table.unpack(args)) end)
if okFs then return true end
end
if type(getconnections) == "function" then
local ok, conns = pcall(getconnections, sig)
if ok and conns and #conns > 0 then
for _, cn in ipairs(conns) do
pcall(function() cn:Fire(table.unpack(args)) end)
end
return true
end
end
return false
end
function X.directClick(c)
if type(firesignal) ~= "function" and type(getconnections) ~= "function" then return false end
local b = X.findButtonAt(c)
if not b then return false end
-- لو الزر ما له أي اتصال بهذي الإشارات (يعتمد على إدخال الماوس الخام) نخلي الضغط الافتراضي يتولاه
if type(getconnections) == "function" then
local n = 0
for _, nm in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down", "MouseButton1Up" }) do
local ok, conns = pcall(getconnections, b[nm])
if ok and conns then n += #conns end
end
if n == 0 then return false end
end
local x, y = c.X, c.Y
local fired = false
fired = X.fireSig(b.MouseButton1Down, x, y) or fired
fired = X.fireSig(b.MouseButton1Up, x, y) or fired
fired = X.fireSig(b.MouseButton1Click) or fired
fired = X.fireSig(b.Activated) or fired
return fired
end
function X.doClick()
local c = X.markerCenter()
if X.directClick(c) then
pcall(X.pulseArrow)
return
end
if not vim or X.calibrating then return end
if not X.calTarget or (c - X.calTarget).Magnitude > 0.5 then
task.spawn(X.calibrate)
return
end
local p = c + X.off
local x, y = p.X, p.Y
pcall(X.pulseArrow)
pcall(function()
if X.useMouse then
vim:SendMouseMoveEvent(x, y, game)
vim:SendMouseButtonEvent(x, y, 0, true, game, 0)
vim:SendMouseButtonEvent(x, y, 0, false, game, 0)
else
vim:SendTouchEvent(31, 0, x, y)
vim:SendTouchEvent(31, 2, x, y)
end
end)
end

-- ---------- الكاميرا الحرة (تتحرك بدائرة الحركة حق اللعبة نفسها) ----------
X.freeOn = false
local fc = { pos = Vector3.zero, yaw = 0, pitch = 0 }
function X.setFree(on)
local cam = WS.CurrentCamera
if not cam then return end
if on then
local rx, ry = cam.CFrame:ToOrientation()
fc.pos, fc.pitch, fc.yaw = cam.CFrame.Position, rx, ry
X.freeOn = true
X.savedType = cam.CameraType
cam.CameraType = Enum.CameraType.Scriptable
local root = rootOf(player)
if root then X.fcAnch = root.Anchored root.Anchored = true end
else
X.freeOn = false
cam.CameraType = X.savedType or Enum.CameraType.Custom
local root, hum = rootOf(player)
if root then root.Anchored = X.fcAnch or false end
X.fcAnch = nil
if hum then cam.CameraSubject = hum end
end
end
X.conns[#X.conns + 1] = UserInputService.InputChanged:Connect(function(input, gp)
if not X.freeOn then return end
if input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
fc.yaw = fc.yaw - input.Delta.X * 0.005
fc.pitch = math.clamp(fc.pitch - input.Delta.Y * 0.005, -1.5, 1.5)
elseif input.UserInputType == Enum.UserInputType.Touch and not gp then
fc.yaw = fc.yaw - input.Delta.X * 0.006
fc.pitch = math.clamp(fc.pitch - input.Delta.Y * 0.006, -1.5, 1.5)
end
end)

-- ---------- الحلقة الرئيسية ----------
local fpsAcc, fpsN, fpsLow, fpsHigh = 0, 0, 0, 0
X.conns[#X.conns + 1] = RunService.Heartbeat:Connect(function(dt)
dt = math.min(dt, 0.2)
local cam = WS.CurrentCamera
-- جاذبية
if X.opt.zeroG then WS.Gravity = (X.origGrav or WS.Gravity) * (X.opt.gravPct / 100) end
if (X.spectating or X.following) and X.target then X.keepTargetLoaded() end
-- مراقبة
if X.spectating then
local tr, th = rootOf(X.target)
if th and cam then cam.CameraSubject = th
elseif not X.target or not X.target.Parent then X.setSpectate(false) end
end
-- تتبع
if X.following then
local tr = rootOf(X.target)
local root, hum = rootOf(player)
if tr and root and hum then
local d = (tr.Position - root.Position).Magnitude
if d > 300 then
root.CFrame = tr.CFrame * CFrame.new(0, 2, X.opt.followDist)
elseif d > X.opt.followDist + 2 then
hum:MoveTo(tr.Position)
end
end
end
-- كلكر
if X.clickOn then
X.clickAcc += dt
local step = 1 / math.max(1, X.opt.clickCps)
if X.clickAcc >= step then
X.clickAcc = X.clickAcc - step
if X.clickAcc > step then X.clickAcc = 0 end
X.doClick()
end
end
-- كاميرا حرة (حركة دائرة اللعبة + E/Q)
if X.freeOn and cam then
local K = Enum.KeyCode
local _, fh = rootOf(player)
local md = fh and fh.MoveDirection or Vector3.zero
local rot = CFrame.fromOrientation(fc.pitch, fc.yaw, 0)
local flat = Vector3.new(rot.LookVector.X, 0, rot.LookVector.Z)
flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0, 0, -1)
local rgt = Vector3.new(rot.RightVector.X, 0, rot.RightVector.Z)
rgt = rgt.Magnitude > 0.01 and rgt.Unit or Vector3.new(1, 0, 0)
local f, r = md:Dot(flat), md:Dot(rgt)
local typing = UserInputService:GetFocusedTextBox()
local u = ((not typing and UserInputService:IsKeyDown(K.E)) and 1 or 0) - ((not typing and UserInputService:IsKeyDown(K.Q)) and 1 or 0)
local mul = (not typing and UserInputService:IsKeyDown(K.LeftShift)) and 3 or 1
fc.pos = fc.pos + (rot.LookVector * f + rot.RightVector * r + Vector3.new(0, u, 0)) * X.opt.freeSpeed * mul * dt
cam.CFrame = CFrame.new(fc.pos) * rot
end
-- مضاد اللاق التكيفي
if X.opt.adaptive then
fpsAcc += dt
fpsN += 1
if fpsAcc >= 2 then
local fps = fpsN / fpsAcc
fpsAcc, fpsN = 0, 0
if fps < X.opt.adaptiveFps then
fpsLow += 1
fpsHigh = 0
if fpsLow >= 2 and X.lagApplied < 3 then
fpsLow = 0
X.applyLag(X.lagApplied + 1)
say("مضاد اللاق: رفعت التخفيف للمستوى " .. X.lagApplied .. " (FPS " .. math.floor(fps) .. ")")
end
elseif fps > X.opt.adaptiveFps + 25 then
fpsHigh += 1
fpsLow = 0
if fpsHigh >= 4 and X.lagApplied > (X.opt.lagOn and X.opt.lagLevel or 0) then
fpsHigh = 0
X.applyLag(X.lagApplied - 1)
end
else
fpsLow, fpsHigh = 0, 0
end
end
end
end)

-- إعادة تطبيق الإخفاء بعد الرسبنة
X.conns[#X.conns + 1] = player.CharacterAdded:Connect(function()
task.wait(1)
if X.freeOn then local r0 = rootOf(player) if r0 then X.fcAnch = false r0.Anchored = true end end
end)

function X.resetAll()
X.opt.tpTouch = false
if X.opt.zeroG then X.opt.zeroG = false X.applyGravity() end
X.setSpectate(false)
X.following = false
if X.freeOn then X.setFree(false) end
X.setShow(false)
end

-- ---------- بناء القوائم ----------
function X.buildPlayer(page)
createToggle(page, "انتقال اللاعب عبر اللمس", function() return X.opt.tpTouch end, function(v) X.opt.tpTouch = v end)
end

function X.buildOther(page)
section(page, "الجاذبية")
createToggle(page, "انعدام الجاذبية", function() return X.opt.zeroG end, function(v) X.opt.zeroG = v X.applyGravity() end)
createSlider(page, "نسبة الجاذبية", function() return X.opt.gravPct end, function(v) X.opt.gravPct = v end,
0, 100, 5, function(v) return v .. "%" end)
section(page, "الهدف")
createDynDropdown(page, "اختر الهدف",
function()
local arr = {}
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= player then arr[#arr + 1] = { key = plr, label = plr.DisplayName .. " (@" .. plr.Name .. ")" } end
end
return arr
end,
function() return X.target end,
function(k)
X.target = k
X.lastTargetPos = nil
local r0 = k and rootOf(k)
if r0 then X.lastTargetPos = r0.Position end
end,
function(k) if k and k.Parent then return k.DisplayName end return "اختر لاعب" end)
createToggle(page, "مراقبة الهدف", function() return X.spectating end, function(v)
if v and not X.target then say("اختر الهدف أولاً", "error") return end
X.setSpectate(v)
end)
createToggle(page, "تتبع الهدف", function() return X.following end, function(v)
if v and not X.target then say("اختر الهدف أولاً", "error") return end
X.following = v
end)
createSlider(page, "مسافة التتبع", function() return X.opt.followDist end, function(v) X.opt.followDist = v end,
3, 40, 1, function(v) return tostring(v) end)
createButton(page, "التنقل للهدف", function() X.tpToTarget() end)
local infoLabel = createInfo(page, "—", false)
createButton(page, "كشف معلومات الهدف", function() infoLabel.Text = X.info() end)
section(page, "الكلكر التلقائي")
createToggle(page, "إظهار الكلكر على الشاشة", function() return X.clickShow end, function(v) X.setShow(v) end)
section(page, "الكاميرا")
createToggle(page, "كاميرا حرة", function() return X.freeOn end, function(v) X.setFree(v) end)
createSlider(page, "سرعة الكاميرا الحرة", function() return X.opt.freeSpeed end, function(v) X.opt.freeSpeed = v end,
10, 300, 10, function(v) return tostring(v) end)
createToggle(page, "تصوير سينمائي (يخفي الواجهة)", function() return X.cinematic end, function(v)
X.cinematic = v
local cam = workspace.CurrentCamera
if cam then cam.CameraType = v and Enum.CameraType.Scriptable or Enum.CameraType.Custom end
local pg = game:GetService("Players").LocalPlayer.PlayerGui
for _, g in ipairs(pg:GetChildren()) do
if g:IsA("ScreenGui") and g.Name ~= "skrob_UI" and g.Name ~= "skrob_Tracers" then
if v then
X.cinHidden = X.cinHidden or {}
X.cinHidden[g] = g.Enabled
g.Enabled = false
elseif X.cinHidden and X.cinHidden[g] ~= nil then
g.Enabled = X.cinHidden[g]
end
end
end
if not v then X.cinHidden = {} end
end)
section(page, "التحكم في اللاعبين")
createToggle(page, "الجلوس فوق رأس اللاعب المحدد", function() return X.sittingOnHead end, function(v)
local tgt = X.target
if v and (not tgt or not tgt.Character) then say("اختر الهدف أولاً", "error") return end
X.sittingOnHead = v
if v then
local RS = game:GetService("RunService")
X.headConn = RS.Heartbeat:Connect(function()
if not X.sittingOnHead or not tgt or not tgt.Character then
if X.headConn then X.headConn:Disconnect() X.headConn = nil end
X.sittingOnHead = false return
end
local myChar = player.Character
local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
local tgtHead = tgt.Character:FindFirstChild("Head")
if not myHrp or not tgtHead then return end
pcall(function()
-- أجلس فوق رأسه بارتفاع 2 وحدة أعلى الرأس
local headCF = tgtHead.CFrame
local goal = headCF * CFrame.new(0, 2.6, 0)
myHrp.CFrame = CFrame.new(goal.Position, goal.Position + headCF.LookVector)
myHrp.AssemblyLinearVelocity = tgtHead.AssemblyLinearVelocity
myHrp.AssemblyAngularVelocity = Vector3.zero
local myHum = myChar:FindFirstChildOfClass("Humanoid")
if myHum then myHum.Sit = true end
end)
end)
else
if X.headConn then X.headConn:Disconnect() X.headConn = nil end
local myChar = player.Character
local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
if myHum then myHum.Sit = false end
end
end)
section(page, "نسخ اللاعب")
createButton(page, "نسخ مشية اللاعب المحدد", function()
local tgt = X.target
if not tgt or not tgt.Character then say("اختر الهدف أولاً", "error") return end
local myChar = player.Character
if not myChar then say("الشخصية غير متوفرة", "error") return end
local tgtHum = tgt.Character:FindFirstChildOfClass("Humanoid")
local tgtDesc = tgtHum and tgtHum:FindFirstChildOfClass("HumanoidDescription")
local myHum = myChar:FindFirstChildOfClass("Humanoid")
local myDesc = myHum and myHum:FindFirstChildOfClass("HumanoidDescription")
if not tgtDesc or not myDesc then say("ما لقيت بيانات المشية", "error") return end
pcall(function()
local newDesc = myDesc:Clone()
newDesc.WalkAnimation = tgtDesc.WalkAnimation
newDesc.RunAnimation = tgtDesc.RunAnimation
myHum:ApplyDescription(newDesc)
end)
say("تم نسخ مشية " .. tgt.DisplayName)
end)
createButton(page, "نسخ وقفة اللاعب المحدد", function()
local tgt = X.target
if not tgt or not tgt.Character then say("اختر الهدف أولاً", "error") return end
local myChar = player.Character
if not myChar then say("الشخصية غير متوفرة", "error") return end
local tgtHum = tgt.Character:FindFirstChildOfClass("Humanoid")
local tgtDesc = tgtHum and tgtHum:FindFirstChildOfClass("HumanoidDescription")
local myHum = myChar:FindFirstChildOfClass("Humanoid")
local myDesc = myHum and myHum:FindFirstChildOfClass("HumanoidDescription")
if not tgtDesc or not myDesc then say("ما لقيت بيانات الوقفة", "error") return end
pcall(function()
local newDesc = myDesc:Clone()
newDesc.IdleAnimation = tgtDesc.IdleAnimation
newDesc.StandAnimation = tgtDesc.StandAnimation
myHum:ApplyDescription(newDesc)
end)
say("تم نسخ وقفة " .. tgt.DisplayName)
end)
section(page, "السيرفر")
createButton(page, "تبديل سيرفر", function() X.hop() end)
createButton(page, "رجوع للسيرفر السابق", function() X.back() end)
createButton(page, "إعادة انضمام للسيرفر", function() X.rejoin() end)
end

function X.buildSettings(page)
section(page, "حفظ الإعدادات")
createButton(page, "حفظ الإعدادات", function() X.save() end)
section(page, "اللاق")
createToggle(page, "تقليل اللاق", function() return X.opt.lagOn end, function(v) X.setLag(v) end)
createToggle(page, "مضاد للاق تكيفي", function() return X.opt.adaptive end, function(v)
X.opt.adaptive = v
if not v and not X.opt.lagOn then X.applyLag(0) end
end)
createSlider(page, "حد الـ FPS للمضاد التكيفي", function() return X.opt.adaptiveFps end, function(v) X.opt.adaptiveFps = v end,
15, 60, 5, function(v) return tostring(v) end)
end

pcall(X.load, true)

track({ Disconnect = function()
for _, c in ipairs(X.conns) do pcall(function() c:Disconnect() end) end
X.conns = {}
pcall(X.resetAll)
pcall(X.applyLag, 0)
pcall(function() gui:Destroy() end)
end })
end
if not pcall(T.XInit) then warn("[skrob] تعذّر تجهيز الميزات الإضافية") end
section(page, "كشف الأغراض")
T.itemPick = nil
createDynDropdown(page, "غرض من لاعب",
function()
local arr = {}
if T.Drone then
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= player then
for _, e in ipairs(T.Drone.getItemTools(plr)) do
arr[#arr + 1] = { key = e.tool, label = plr.DisplayName .. " · " .. e.name }
end
end
end
end
return arr
end,
function() return T.itemPick end,
function(k) T.itemPick = k end,
function(k)
if k and k.Parent then return k.Name end
return "اختر غرض"
end)
createButton(page, "خذ الغرض المحدد (نسخة عندك)", function()
if T.Drone then T.Drone.takeItem(T.itemPick) end
end)
createToggle(page, "كشف أغراض اللاعبين (تظهر فوقهم)", function() return T.Drone and T.Drone.itemsOn or false end,
function(v) if T.Drone then T.Drone.setItems(v) end end)
section(page, "التنين الأزرق")
createButton(page, "{flame}رسبن تنين أزرق", function() T.Dragon.spawn() end)
createButton(page, "اركب / انزل من التنين", function() T.Dragon.toggleRide() end)
createButton(page, "إزالة التنين", function() T.Dragon.remove() end, true)
createSlider(page, "سرعة التنين", function() return T.Dragon and T.Dragon.opt.speed or 150 end,
function(v) T.Dragon.opt.speed = v end, 40, 500, 10, function(v) return tostring(v) end)
createSlider(page, "حجم التنين", function() return T.Dragon and T.Dragon.opt.scale or 1.2 end,
function(v) T.Dragon.opt.scale = v; T.Dragon.pendingRebuild = os.clock() + 0.4 end,
0.5, 3, 0.1, function(v) return string.format("%.1f", v) end)
if T.X then T.X.buildOther(page) end
page = amNewPage("الإعدادات", "settings")
section(page, "الضباب والتغبيش")
createToggle(page, "إزالة الضباب", function() return AM.vFog end, function(v) AM.vFog = v end)
createToggle(page, "إزالة التغبيش والوهج", function() return AM.vBlur end, function(v) AM.vBlur = v end)
section(page, "السطوع والإضاءة")
createToggle(page, "سطوع الجو", function() return AM.vBright end, function(v) AM.vBright = v end)
createSlider(page, "قوة السطوع", function() return AM.vBrightV end, function(v) AM.vBrightV = v end,
0, 10, 0.25, function(v) return string.format("%.2f", v) end)
createSlider(page, "الإضاءة المحيطة", function() return AM.vAmbV end, function(v) AM.vAmbV = v end,
0, 100, 5, function(v) return v .. "%" end)
createToggle(page, "رؤية ليلية", function() return AM.vNight end, function(v) AM.vNight = v end)
section(page, "الوضوح والألوان")
createToggle(page, "وضوح الصورة", function() return AM.vClear end, function(v) AM.vClear = v end)
createSlider(page, "التباين", function() return AM.vContrast end, function(v) AM.vContrast = v end,
0, 100, 5, function(v) return v .. "%" end)
createSlider(page, "تشبّع الألوان", function() return AM.vSat end, function(v) AM.vSat = v end,
-100, 100, 5, function(v) return v .. "%" end)
section(page, "الوقت والظلال")
createToggle(page, "تثبيت الوقت", function() return AM.vDay end, function(v) AM.vDay = v end)
createSlider(page, "الساعة", function() return AM.vTimeV end, function(v) AM.vTimeV = v end,
0, 24, 0.5, function(v) return string.format("%.1f", v) end)
createToggle(page, "إزالة الظلال", function() return AM.vShadow end, function(v) AM.vShadow = v end)
section(page, "الكاميرا")
createToggle(page, "تغيير مجال الرؤية", function() return AM.vFov end, function(v) AM.vFov = v end)
createSlider(page, "مجال الرؤية", function() return AM.vFovV end, function(v) AM.vFovV = v end,
40, 120, 5, function(v) return tostring(v) end)
if T.X then T.X.buildSettings(page) end
amShow("اللاعب")
-- صفوف هذي القائمة ما تدخل في بحث القائمة الرئيسية
for i = #searchables, startN + 1, -1 do table.remove(searchables, i) end


-- زر تغيير القسم في ترويسة صيد الضبان
do
local wide = W >= 480
local sw = make("TextButton", {
AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0),
Size = UDim2.fromOffset(wide and 104 or 34, 30), BackgroundColor3 = THEME.RowSel, BackgroundTransparency = 0.05,
Text = wide and "تغيير القسم" or "⇄", TextColor3 = THEME.Text, TextSize = wide and 15 or 18, Font = FONT, AutoButtonColor = false,
}, header)
addCorner(sw, 15)
addStroke(sw, THEME.Accent, 1, 0.4)
sw.Activated:Connect(function() safe("تغيير القسم", function() T.showLauncher() end) end)
end

-- ===== قائمة البداية (اختيار القسم) =====
T.mode = "dhab"
T.allMode = false
local launcher
do
local lW = math.min(264, view.X - 24)
local lH = 264
launcher = make("Frame", {
Name = "skrob_Launcher", Size = UDim2.fromOffset(lW, lH),
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = state.bgTransparency,
ClipsDescendants = true, Visible = false, Active = true,
}, gui)
addCorner(launcher, 20)
do
local ls = addStroke(launcher, THEME.Accent, 1.5, 0.35)
make("UIGradient", { Color = ColorSequence.new(THEME.Accent, THEME.Cyan), Rotation = 45 }, ls)
end
addGradient(launcher, THEME.Bg, THEME.BgMid, 135)
make("UIScale", { Scale = state.userScale * 0.92 }, launcher)
local lHeader = make("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, Active = true }, launcher)
make("TextLabel", {
Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 4), BackgroundTransparency = 1,
Text = "skrob", TextColor3 = THEME.Text, TextSize = 19, Font = Enum.Font.GothamBlack,
}, lHeader)
make("TextLabel", {
Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 27), BackgroundTransparency = 1,
Text = "اختر القسم", TextColor3 = Color3.fromRGB(170, 180, 205), TextSize = 12, Font = FONT,
}, lHeader)
local function menuBtn(y, iconName, title, sub, cb)
local b = make("TextButton", {
Position = UDim2.fromOffset(12, y), Size = UDim2.new(1, -24, 0, 56), BackgroundColor3 = THEME.RowSel,
AutoButtonColor = false, Text = "",
}, launcher)
addCorner(b, 14)
addStroke(b, THEME.Accent, 1, 0.4)
addGradient(b, Color3.new(1, 1, 1), Color3.fromRGB(176, 205, 250), 0)
make("TextLabel", {
Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
Text = title, TextColor3 = THEME.Text, TextSize = 19, Font = FONT,
}, b)
b.Activated:Connect(function() safe(title, cb) end)
end
menuBtn(52, "target", "صيد الضبان", "", function() T.allBack() end)
menuBtn(120, "navigate", "جميع المابات", "", function() T.openAllMaps() end)
end

-- ===== التبديل بين الأقسام =====
local origSetOpen = setOpen
setOpen = function(open)
if T.mode == "menu" then
launcher.Visible = not launcher.Visible
return
end
if T.mode == "all" then
amWin.Visible = not amWin.Visible
return
end
origSetOpen(open)
end
local origUpdateRadar = updateRadar
updateRadar = function(radar)
if T.allMode then return end
return origUpdateRadar(radar)
end
local origAimStep = aimStep
aimStep = function(dt)
if T.allMode then
aimTarget = nil
T.lastLocked = nil
return
end
return origAimStep(dt)
end
local origMagicTarget = T.magicTarget
T.magicTarget = function()
if T.allMode then return nil end
return origMagicTarget()
end

-- إيقاف ميزات صيد الضبان (رادار/ايم/رصاص سحري) عند الخروج من قسمها
local function suspendDhab()
if T.allMode then return end
T.allMode = true
pcall(T.snapDhab)
T.amAimWas = state.aimOn
state.aimOn = false
aimTarget = nil
for _, r in ipairs(radars) do
pcall(clearMarkers, r)
r.shown = {}
r.visible = {}
end
origSetOpen(false)
window.Visible = false
T.menuOpen = true
end

-- القائمة الرئيسية (تُستخدم عند التشغيل وعند "اطلع وغيّر القسم")
function T.showLauncher()
if T.goldSkin then T.goldSkin(false) end
do
local gp = launcher:FindFirstChild("skrobGoldPrompt")
if gp then gp.Visible = false end
end
suspendDhab()
if T.mode == "all" then pcall(T.snapAM) end
resetAM()
T.mode = "menu"
amWin.Visible = false
launcher.AnchorPoint = Vector2.new(0.5, 0.5)
launcher.Position = UDim2.fromScale(0.5, 0.5)
launcher.Visible = true
pcall(refreshAll)
end

-- الدخول لقسم كل المابات
function T.openAllMaps(keepGold)
if not keepGold and T.goldSkin then T.goldSkin(false) end
suspendDhab()
if T.mode == "all" then pcall(T.snapAM) end
resetAM()
T.restoreAM()
T.mode = "all"
launcher.Visible = false
amWin.Position = UDim2.fromOffset(window.Position.X.Offset, window.Position.Y.Offset)
pcall(clampFrame, amWin)
amWin.Visible = true
pcall(refreshAll)
notify("قسم جميع المابات")
end

-- الدخول لقسم صيد الضبان
function T.allBack()
if T.goldSkin then T.goldSkin(false) end
local wasAll = T.allMode
if T.mode == "all" then pcall(T.snapAM) end
resetAM()
T.mode = "dhab"
T.allMode = false
launcher.Visible = false
amWin.Visible = false
if T.amAimWas ~= nil then
state.aimOn = T.amAimWas
T.amAimWas = nil
end
scanState.dirty = true
if wasAll then
T.menuOpen = false
pcall(T.restoreDhab)
end
origSetOpen(true)
window.Visible = true
pcall(refreshAll)
notify("قسم صيد الضبان")
end
T.openDhab = T.allBack

-- ===================================================================================
-- ===== الأقوى 🔥: تجميع أقوى خيارات اللاعب والمركبة في صفحة وحدة =====
-- ===================================================================================
page = amNewPage("الأقوى", "flame")
section(page, "اللاعب")
createToggle(page, "اللاعب ما يموت", function() return AM.god end, function(v) AM.god = v end)
createToggle(page, "قفز لا نهائي", function() return AM.infJump end, function(v) AM.infJump = v end)
createToggle(page, "اختراق الجدران", function() return AM.noclip end, function(v) AM.noclip = v end)
createToggle(page, "تشغيل السرعة", function() return AM.speedOn end, function(v) AM.speedOn = v end)
createSlider(page, "سرعة اللاعب", function() return AM.speed end, function(v) AM.speed = v end,
16, 2000, 10, function(v) return v <= 16 and "عادي" or tostring(v) end)
createToggle(page, "طيران اللاعب", function() return AM.flyOn end, function(v) AM.flyOn = v end)
createSlider(page, "سرعة الطيران", function() return AM.flySpeed end, function(v) AM.flySpeed = v end,
10, 2000, 10, function(v) return tostring(v) end)
section(page, "المركبة")
createToggle(page, "تسريع المركبة", function() return AM.carBoost end, function(v)
AM.carBoost = v
if v then AM.carFly = false end
end)
createSlider(page, "سرعة المركبة (حتى 1000)", function() return AM.carSpeed end, function(v) AM.carSpeed = v end,
50, 1000, 10, function(v) return tostring(v) end)
createToggle(page, "طيران المركبة", function() return AM.carFly end, function(v)
AM.carFly = v
if v then AM.carBoost = false end
end)

-- ===================================================================================
-- ===== النسخه الذهبية 👑: زر في القائمة + كود تفعيل لمرة واحدة + قائمة ذهبية =====
-- ===================================================================================
T.initGold = function()
	-- رابط قاعدة Firebase Realtime Database (بدون / بالنهاية). مثال: "https://اسم-مشروعك-default-rtdb.firebaseio.com"
	-- لازم تعبّيه عشان الكود يتحرق فعلياً عند أول شخص يفعّله (على كل الأجهزة). شوف ملف الشرح.
	local GOLD_DB_URL = ""
	-- أقسام القائمة الذهبية (تقدر تغيّر الأسماء من هنا)
	local GOLD_PAGES = { ["الأقوى"] = true }
	local SALT_V, SALT_C, SALT_T = "skrobg.v1.", "skrobg.c1.", "skrobg.t1."
	local TOKEN_FILE = "SKROB_gold.dat"
	local VALID = {
		["ce431fa318943b74c55397b0326e4bcf30d34385b186b9ae3b701f4abed80948"] = true,
	}

	-- ===== SHA-256 (للتحقق من الأكواد بدون ما تنكشف داخل السكربت) =====
	local K256 = { 0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2 }
	local function sha256(msg)
		local band, bxor, bnot, rrot, rsh, lsh, bor = bit32.band, bit32.bxor, bit32.bnot, bit32.rrotate, bit32.rshift, bit32.lshift, bit32.bor
		local h0, h1, h2, h3, h4, h5, h6, h7 = 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19
		local len = #msg
		local bits = len * 8
		msg = msg .. "\128" .. string.rep("\0", (55 - len) % 64)
			.. string.char(0, 0, 0, 0, band(rsh(bits, 24), 255), band(rsh(bits, 16), 255), band(rsh(bits, 8), 255), band(bits, 255))
		local w = {}
		for chunk = 1, #msg, 64 do
			for i = 1, 16 do
				local p = chunk + (i - 1) * 4
				local a, b, c, d = string.byte(msg, p, p + 3)
				w[i] = bor(lsh(a, 24), lsh(b, 16), lsh(c, 8), d)
			end
			for i = 17, 64 do
				local x, y = w[i - 15], w[i - 2]
				local s0 = bxor(rrot(x, 7), rrot(x, 18), rsh(x, 3))
				local s1 = bxor(rrot(y, 17), rrot(y, 19), rsh(y, 10))
				w[i] = (w[i - 16] + s0 + w[i - 7] + s1) % 4294967296
			end
			local a, b, c, d, e, f, g, h = h0, h1, h2, h3, h4, h5, h6, h7
			for i = 1, 64 do
				local S1 = bxor(rrot(e, 6), rrot(e, 11), rrot(e, 25))
				local ch = bxor(band(e, f), band(bnot(e), g))
				local t1 = (h + S1 + ch + K256[i] + w[i]) % 4294967296
				local S0 = bxor(rrot(a, 2), rrot(a, 13), rrot(a, 22))
				local maj = bxor(band(a, b), band(a, c), band(b, c))
				local t2 = (S0 + maj) % 4294967296
				h = g; g = f; f = e
				e = (d + t1) % 4294967296
				d = c; c = b; b = a
				a = (t1 + t2) % 4294967296
			end
			h0 = (h0 + a) % 4294967296; h1 = (h1 + b) % 4294967296
			h2 = (h2 + c) % 4294967296; h3 = (h3 + d) % 4294967296
			h4 = (h4 + e) % 4294967296; h5 = (h5 + f) % 4294967296
			h6 = (h6 + g) % 4294967296; h7 = (h7 + h) % 4294967296
		end
		return string.format("%08x%08x%08x%08x%08x%08x%08x%08x", h0, h1, h2, h3, h4, h5, h6, h7)
	end
	T.sha256 = sha256

	-- ===== حالة التفعيل (ثابتة: بعد ما تفتحه بالكود ما يطلب كود ثاني) =====
	local uid = player.UserId
	local shared = (typeof(_G) == "table") and _G or {}
	local expectedToken = tostring(uid) .. ":" .. sha256(SALT_T .. tostring(uid))
	local function loadUnlocked()
		if shared.SKROB_GoldOK == uid then return true end
		if typeof(isfile) == "function" and typeof(readfile) == "function" then
			local ok, data = pcall(function()
				if isfile(TOKEN_FILE) then return readfile(TOKEN_FILE) end
				return nil
			end)
			if ok and data == expectedToken then return true end
		end
		return false
	end
	local function saveUnlocked()
		shared.SKROB_GoldOK = uid
		if typeof(writefile) == "function" then pcall(writefile, TOKEN_FILE, expectedToken) end
	end
	T.goldUnlocked = loadUnlocked()

	local function noTheme(inst)
		inst:SetAttribute("skrobNoTheme", true)
		for _, d in ipairs(inst:GetDescendants()) do d:SetAttribute("skrobNoTheme", true) end
	end

	-- ===== الثيم الذهبي للنافذة =====
	local GOLD = {
		Bg = Color3.fromRGB(22, 15, 4), BgMid = Color3.fromRGB(54, 38, 9), Panel = Color3.fromRGB(34, 24, 6),
		Row = Color3.fromRGB(68, 50, 13), RowSel = Color3.fromRGB(116, 85, 20), Line = Color3.fromRGB(178, 136, 46),
		Accent = Color3.fromRGB(255, 196, 64), Cyan = Color3.fromRGB(255, 230, 150), Text = Color3.fromRGB(255, 247, 226),
		On = Color3.fromRGB(255, 202, 58), Off = Color3.fromRGB(80, 63, 31),
	}
	local GOLD_KEYS = { "Bg", "BgMid", "Panel", "Row", "RowSel", "Line", "Accent", "Cyan", "Text", "On", "Off" }
	-- ألوان ثابتة داخل النافذة الأصلية (نصوص العناوين، تدرجات الصفوف، إطار النافذة الأخضر)
	local GOLD_EXTRA = {
		{ Color3.fromRGB(165, 192, 238), Color3.fromRGB(255, 216, 120) },
		{ Color3.fromRGB(192, 208, 236), Color3.fromRGB(238, 214, 168) },
		{ Color3.fromRGB(176, 205, 250), Color3.fromRGB(242, 218, 152) },
		{ Color3.fromRGB(170, 180, 205), Color3.fromRGB(205, 178, 118) },
		{ Color3.fromRGB(50, 180, 80), Color3.fromRGB(214, 162, 42) },
	}
	local function keyOf(c)
		return math.floor(c.R * 255 + 0.5) .. "," .. math.floor(c.G * 255 + 0.5) .. "," .. math.floor(c.B * 255 + 0.5)
	end
	local function recolor(map)
		local function conv(c) return map[keyOf(c)] end
		for _, d in ipairs(amWin:GetDescendants()) do
			if d:GetAttribute("skrobNoTheme") == nil then
				if d:IsA("GuiObject") then
					local n = conv(d.BackgroundColor3)
					if n then d.BackgroundColor3 = n end
					if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
						local n2 = conv(d.TextColor3)
						if n2 then d.TextColor3 = n2 end
						if d:IsA("TextBox") then
							local n3 = conv(d.PlaceholderColor3)
							if n3 then d.PlaceholderColor3 = n3 end
						end
					elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
						local n4 = conv(d.ImageColor3)
						if n4 then d.ImageColor3 = n4 end
					elseif d:IsA("ScrollingFrame") then
						local n5 = conv(d.ScrollBarImageColor3)
						if n5 then d.ScrollBarImageColor3 = n5 end
					end
				elseif d:IsA("UIStroke") then
					local n = conv(d.Color)
					if n then d.Color = n end
				elseif d:IsA("UIGradient") then
					local kps, any = {}, false
					for _, kp in ipairs(d.Color.Keypoints) do
						local n = conv(kp.Value)
						if n then any = true end
						kps[#kps + 1] = ColorSequenceKeypoint.new(kp.Time, n or kp.Value)
					end
					if any then d.Color = ColorSequence.new(kps) end
				end
			end
		end
	end

	local function findTitle()
		if T.goldTitle and T.goldTitle.Parent then return T.goldTitle end
		for _, ch in ipairs(amWin:GetChildren()) do
			if ch:IsA("Frame") then
				local lb = ch:FindFirstChildOfClass("TextLabel")
				if lb and string.find(lb.Text, "skrob", 1, true) then
					T.goldTitle = lb
					return lb
				end
			end
		end
		return nil
	end

	-- تشغيل/إيقاف المظهر الذهبي لنافذة جميع المابات (بدون ما يتغير شي بباقي الأقسام)
	T.goldSkin = function(on)
		on = on == true
		if on == (T.goldOn == true) then return end
		if on then
			local saved, map = {}, {}
			for _, k in ipairs(GOLD_KEYS) do
				saved[k] = THEME[k]
				map[keyOf(THEME[k])] = GOLD[k]
			end
			for _, p in ipairs(GOLD_EXTRA) do map[keyOf(p[1])] = p[2] end
			T.goldSaved = saved
			-- تجهيز تدرج الإطار قبل التلوين (نخليه خارج الثيم عشان نتحكم فيه بنفسنا)
			local st = amWin:FindFirstChildOfClass("UIStroke")
			local sg = st and st:FindFirstChildOfClass("UIGradient")
			if sg then
				T.goldStrokeOld = { g = sg, c = sg.Color, r = sg.Rotation, th = st.Thickness, st = st }
				sg:SetAttribute("skrobNoTheme", true)
			end
			for _, k in ipairs(GOLD_KEYS) do THEME[k] = GOLD[k] end
			recolor(map)
			if sg then
				sg.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 170)),
					ColorSequenceKeypoint.new(0.35, Color3.fromRGB(226, 165, 32)),
					ColorSequenceKeypoint.new(0.65, Color3.fromRGB(255, 232, 140)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 100, 8)),
				})
				st.Thickness = 2.4
				st.Transparency = 0
				pcall(function()
					T.goldTween = TweenService:Create(sg, TweenInfo.new(5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = sg.Rotation + 360 })
					T.goldTween:Play()
				end)
			end
			-- خط لامع تحت العنوان
			local line = make("Frame", {
				Name = "skrobGoldDeco", Position = UDim2.new(0, 14, 0, 47), Size = UDim2.new(1, -28, 0, 2),
				BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 5,
			}, amWin)
			make("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 214, 90)),
					ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 246, 200)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 214, 90)),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
				}),
			}, line)
			noTheme(line)
			-- العنوان
			local tl = findTitle()
			if tl then
				T.goldTitleOld = tl.Text
				tl.Text = "skrob  |  النسخه الذهبية 👑"
			end
			-- إظهار الأقسام الذهبية فقط
			T.goldNavOld = {}
			for n, b in pairs(amNav) do
				T.goldNavOld[n] = b.Visible
				b.Visible = GOLD_PAGES[n] == true
			end
			-- زر الريستارت: يطلعك من النسخه ويرجّع طلب الكود
			local rb = make("TextButton", {
				Name = "skrobGoldReset", Size = UDim2.new(1, 0, 0, 44), LayoutOrder = 9999,
				BackgroundColor3 = Color3.fromRGB(96, 30, 24), AutoButtonColor = false, Text = "",
			}, amSide)
			addCorner(rb, 14)
			addStroke(rb, Color3.fromRGB(255, 196, 64), 1.2, 0.3)
			make("TextLabel", {
				Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "🔄 ريستارت",
				TextColor3 = Color3.fromRGB(255, 252, 238), TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0,
				TextSize = 17, Font = FONT,
			}, rb)
			noTheme(rb)
			rb.Activated:Connect(function() safe("ريستارت النسخه الذهبية", T.goldReset) end)
			T.goldOn = true
			pcall(amShow, "اللاعب")
		else
			local saved = T.goldSaved
			if saved then
				local inv = {}
				for _, k in ipairs(GOLD_KEYS) do inv[keyOf(GOLD[k])] = saved[k] end
				for _, p in ipairs(GOLD_EXTRA) do inv[keyOf(p[2])] = p[1] end
				for _, k in ipairs(GOLD_KEYS) do THEME[k] = saved[k] end
				recolor(inv)
			end
			T.goldSaved = nil
			if T.goldTween then pcall(function() T.goldTween:Cancel() end) T.goldTween = nil end
			local so = T.goldStrokeOld
			if so then
				pcall(function()
					so.g.Color = so.c
					so.g.Rotation = so.r
					so.st.Thickness = so.th
					so.g:SetAttribute("skrobNoTheme", nil)
				end)
				T.goldStrokeOld = nil
			end
			local deco = amWin:FindFirstChild("skrobGoldDeco")
			if deco then deco:Destroy() end
			local rbOld = amSide:FindFirstChild("skrobGoldReset")
			if rbOld then rbOld:Destroy() end
			local tl = findTitle()
			if tl and T.goldTitleOld then tl.Text = T.goldTitleOld end
			T.goldTitleOld = nil
			for n, b in pairs(amNav) do
				local v = T.goldNavOld and T.goldNavOld[n]
				if v == nil then v = true end
				b.Visible = v
			end
			T.goldNavOld = nil
			T.goldOn = false
			pcall(amShow, "اللاعب")
		end
	end

	-- الدخول للقائمة الذهبية (تنفتح فقط إذا كانت مفعّلة)
	T.openGold = function()
		if not T.goldUnlocked then return false end
		T.goldSkin(true)
		T.openAllMaps(true)
		notify("👑 أهلاً بك في النسخه الذهبية")
		return true
	end

	-- ===== زر النسخه الذهبية في القائمة =====
	local GOLD_LIGHT, GOLD_MID, GOLD_DARK = Color3.fromRGB(255, 238, 160), Color3.fromRGB(238, 180, 44), Color3.fromRGB(168, 112, 10)
	local btn = make("TextButton", {
		Name = "skrobGoldBtn", Position = UDim2.fromOffset(12, 188), Size = UDim2.new(1, -24, 0, 56),
		BackgroundColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Text = "", ClipsDescendants = true,
	}, launcher)
	addCorner(btn, 14)
	make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, GOLD_LIGHT), ColorSequenceKeypoint.new(0.5, GOLD_MID), ColorSequenceKeypoint.new(1, GOLD_DARK),
		}),
		Rotation = 90,
	}, btn)
	local bst = make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
	local bsg = make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 244, 190)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(190, 128, 14)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 244, 190)),
		}),
	}, bst)
	local lbl = make("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "النسخه الذهبية 👑",
		TextColor3 = Color3.fromRGB(255, 252, 238), TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0, TextSize = 22, Font = FONT, ZIndex = 3,
	}, btn)
	local tag = make("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(28, 28),
		BackgroundTransparency = 1, Text = T.goldUnlocked and "✓" or "🔒", TextColor3 = Color3.fromRGB(56, 33, 0),
		TextSize = 20, Font = FONT, ZIndex = 3,
	}, btn)
	local shine = make("Frame", {
		Position = UDim2.fromScale(-0.5, 0), Size = UDim2.fromScale(0.35, 1), BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0, Rotation = 0, ZIndex = 2,
	}, btn)
	make("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.55), NumberSequenceKeypoint.new(1, 1),
		}),
	}, shine)
	pcall(function()
		TweenService:Create(bsg, TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 }):Play()
		TweenService:Create(shine, TweenInfo.new(1.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 1.1),
			{ Position = UDim2.fromScale(1.2, 0) }):Play()
	end)
	noTheme(btn)

	-- ريستارت: يقفل النسخه على هذا الجهاز ويرجّعك للقائمة، وتدخل الكود من جديد
	T.goldReset = function()
		T.goldUnlocked = false
		shared.SKROB_GoldOK = nil
		if typeof(delfile) == "function" then pcall(delfile, TOKEN_FILE) end
		if typeof(writefile) == "function" then pcall(writefile, TOKEN_FILE, "") end
		tag.Text = "🔒"
		T.showLauncher()
		notify("تم الخروج من النسخه الذهبية 🔒 أدخل الكود من جديد")
	end

	-- ===== نافذة إدخال الكود =====
	local prompt = make("Frame", {
		Name = "skrobGoldPrompt", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
		Visible = false, Active = true, ZIndex = 50,
	}, launcher)
	addCorner(prompt, 20)
	make("UIGradient", {
		Color = ColorSequence.new(Color3.fromRGB(92, 66, 16), Color3.fromRGB(30, 21, 5)), Rotation = 90,
	}, prompt)
	make("TextLabel", {
		Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1,
		Text = "👑 النسخه الذهبية", TextColor3 = Color3.fromRGB(255, 214, 90), TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0, TextSize = 21, Font = FONT,
	}, prompt)
	make("TextLabel", {
		Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
		Text = "أدخل كود التفعيل", TextColor3 = Color3.fromRGB(245, 226, 175), TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0, TextSize = 14, Font = FONT,
	}, prompt)
	local box = make("TextBox", {
		Position = UDim2.fromOffset(14, 62), Size = UDim2.new(1, -28, 0, 40), BackgroundColor3 = Color3.fromRGB(44, 31, 8),
		Text = "", PlaceholderText = "SKROB-1234567890", PlaceholderColor3 = Color3.fromRGB(150, 124, 70),
		TextColor3 = Color3.fromRGB(255, 240, 190), TextSize = 17, Font = Enum.Font.GothamBold, ClearTextOnFocus = false,
	}, prompt)
	addCorner(box, 10)
	addStroke(box, Color3.fromRGB(230, 176, 50), 1.5, 0.15)
	make("TextLabel", {
		Position = UDim2.fromOffset(14, 105), Size = UDim2.new(1, -28, 0, 20), BackgroundTransparency = 1,
		Text = "النسخه تطلب اشتراك", TextColor3 = Color3.fromRGB(255, 214, 90), TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0, TextSize = 16, Font = FONT,
	}, prompt)
	local status = make("TextLabel", {
		Position = UDim2.fromOffset(14, 124), Size = UDim2.new(1, -28, 0, 22), BackgroundTransparency = 1, Text = "",
		TextColor3 = Color3.fromRGB(255, 130, 115), TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0, TextSize = 13, Font = FONT, TextWrapped = true,
	}, prompt)
	local act = make("TextButton", {
		Position = UDim2.fromOffset(14, 148), Size = UDim2.new(1, -28, 0, 44), BackgroundColor3 = Color3.new(1, 1, 1),
		AutoButtonColor = false, Text = "",
	}, prompt)
	addCorner(act, 12)
	make("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "تفعيل", TextColor3 = Color3.fromRGB(255, 252, 238),
		TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0, TextSize = 21, Font = FONT, ZIndex = 3,
	}, act)
	make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, GOLD_LIGHT), ColorSequenceKeypoint.new(0.5, GOLD_MID), ColorSequenceKeypoint.new(1, GOLD_DARK),
		}),
		Rotation = 90,
	}, act)
	local back = make("TextButton", {
		Position = UDim2.fromOffset(14, 200), Size = UDim2.new(1, -28, 0, 40), BackgroundColor3 = Color3.fromRGB(44, 31, 8),
		AutoButtonColor = false, Text = "رجوع", TextColor3 = Color3.fromRGB(255, 226, 150), TextSize = 17, Font = FONT,
	}, prompt)
	addCorner(back, 12)
	addStroke(back, Color3.fromRGB(230, 176, 50), 1.2, 0.35)
	noTheme(prompt)

	local function setStatus(txt, good)
		status.Text = txt or ""
		status.TextColor3 = good and Color3.fromRGB(255, 226, 120) or Color3.fromRGB(255, 130, 115)
	end
	local function showPrompt(v)
		prompt.Visible = v
		if v then
			box.Text = ""
			setStatus("")
		end
	end
	back.Activated:Connect(function() showPrompt(false) end)

	-- مسح الرموز وتحويل الأحرف لكبيرة (يقبل الكود مع الشرطات أو بدونها)
	local function normalize(s)
		local c = string.gsub(string.upper(s), "[^%w]", "")
		if #c == 10 and string.match(c, "^%d+$") then c = "SKROB" .. c end
		return c
	end

	local function getReq()
		return (syn and syn.request) or (http and http.request) or http_request or request
			or (typeof(fluxus) == "table" and fluxus.request) or nil
	end

	-- يحجز الكود لهذا الحساب. يرجّع: "ok" | "used" | "net" | "local"
	local function claim(code)
		if GOLD_DB_URL == "" then return "local" end
		local req = getReq()
		if not req then return "net" end
		local key = sha256(SALT_C .. code)
		local url = string.gsub(GOLD_DB_URL, "/+$", "") .. "/claims/" .. key .. ".json"
		local okP, res = pcall(req, {
			Url = url, Method = "PUT", Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode({ u = uid, n = player.Name, t = os.time() }),
		})
		if not okP or not res then return "net" end
		local sc = res.StatusCode or res.status_code
		if sc == 200 then return "ok" end
		if sc == 401 or sc == 403 then
			-- الكود محجوز مسبقاً: إذا كان محجوز لنفس حسابك نسمح (إعادة تفعيل)، غير كذا مستخدم
			local okG, r2 = pcall(req, { Url = url, Method = "GET" })
			if okG and r2 and (r2.StatusCode or r2.status_code) == 200 then
				local okD, d = pcall(function() return HttpService:JSONDecode(r2.Body) end)
				if okD and type(d) == "table" and d.u == uid then return "ok" end
				return "used"
			end
			return "net"
		end
		return "net"
	end

	local busy, fails, lockUntil = false, 0, 0
	local function activate()
		if busy then return end
		local now = os.clock()
		if now < lockUntil then
			setStatus("محاولات كثيرة، انتظر " .. math.ceil(lockUntil - now) .. " ثانية")
			return
		end
		local code = normalize(box.Text)
		if #code ~= 15 or not string.match(code, "^SKROB%d%d%d%d%d%d%d%d%d%d$") then
			setStatus("اكتب الكود كاملاً")
			return
		end
		if not VALID[sha256(SALT_V .. code)] then
			fails = fails + 1
			if fails >= 5 then
				fails = 0
				lockUntil = now + 60
				setStatus("❌ كود غير صحيح — انتظر دقيقة")
			else
				setStatus("❌ كود غير صحيح")
			end
			return
		end
		busy = true
		setStatus("⏳ جاري التحقق من الكود...", true)
		task.spawn(function()
			local okC, result = pcall(claim, code)
			busy = false
			if not okC then result = "net" end
			if result == "used" then
				setStatus("❌ هذا الكود مستخدم من شخص ثاني")
			elseif result == "net" then
				setStatus("⚠️ تعذّر الاتصال بالخادم، جرّب مرة ثانية")
			else
				if result == "local" then
					warn("[skrob] GOLD_DB_URL فاضي: الكود ما يتحرق على كل الأجهزة (اربطه بقاعدة Firebase).")
				end
				T.goldUnlocked = true
				saveUnlocked()
				tag.Text = "✓"
				showPrompt(false)
				notify("تم تفعيل النسخه الذهبية 👑 وصارت ثابتة")
				T.openGold()
			end
		end)
	end
	act.Activated:Connect(function() safe("تفعيل الكود", activate) end)
	box.FocusLost:Connect(function(enter)
		if enter then safe("تفعيل الكود", activate) end
	end)

	btn.Activated:Connect(function()
		if T.goldUnlocked then
			safe("النسخه الذهبية", T.openGold)
		else
			showPrompt(true)
		end
	end)
end
T.initGold()


end
T.buildSections()
T.navOrder = { "الأخبار", "الرادار", "اللاعب", "الايمبوت", "السيارة", "التنقل", "الفارم", "الإعدادات", "الشات", "معلومات" }
function T.fitNav()
for i, nm in ipairs(T.navOrder) do
local b = navButtons[nm]
if b then b.LayoutOrder = i end
end
local n = 0
for _, b0 in pairs(navButtons) do
if b0.Visible then n = n + 1 end
end
if n == 0 then return end
local wh = window.Size.Y.Offset
if wh < 150 then return end
local avail = wh - 62 - 46
local h = math.clamp(math.floor((avail - (n - 1) * 4) / n), 26, 44)
for _, b in pairs(navButtons) do b.Size = UDim2.new(1, 0, 0, h) end
navList.ScrollingEnabled = (n * h + (n - 1) * 4) > avail + 1
if not navList.ScrollingEnabled then navList.CanvasPosition = Vector2.zero end
end
track(window:GetPropertyChangedSignal("Size"):Connect(T.fitNav))
T.fitNav()
showPage("الرادار")
refreshStatus()
if state.uiTheme and state.uiTheme ~= "navy" then task.spawn(safe, "لون الواجهة", T.applyTheme, state.uiTheme) end
task.spawn(function()
local REMINDERS = {
"لا تنسى الصلاة على النبي ﷺ.",
"سبحان الله وبحمده، سبحان الله العظيم.",
"أستغفر الله، لعلها تكون ساعة استجابة.",
"ابتسم، فالحمد لله على كل حال.",
"لا تنسَ ذكر الله، فبذكره تطمئن القلوب. ❤",
"لا إله إلا الله وحده لا شريك له.",
"اجعل لسانك رطباً بذكر الله.",
"لا تنسَ أذكار الصباح والمساء.",
"اللهم ارزقنا راحة البال وطمأنينة القلب.",
}
local lastIdx = 0
while gui.Parent do
task.wait(600)
local idx = math.random(1, #REMINDERS)
if idx == lastIdx then idx = (idx % #REMINDERS) + 1 end
lastIdx = idx
notify(REMINDERS[idx], "remind", 6)
end
end)
T.showLauncher()
do
local UPD = "upd-2"
local gsh = (typeof(_G) == "table") and _G or {}
if T.seenUpdate ~= UPD and gsh.skrob_UpdShown ~= UPD then
local txt = "تحديثات جديدة ⚠️\n\n" ..
"•إختراق جدران للاعب\n" ..
"•تحديد وجهة الايم بوت هيد شوت\n" ..
"•التنقل لاقرب ضب بالسيارة\n" ..
"•التنقل بـ القلص او الكرفان\n" ..
"•حل مشكلة الطلقه السحرية\n" ..
"•رادار لشيخ النفود\n" ..
"•التنقل لشيخ النفود اذا كان مرسبن\n" ..
"•فارم تلفيل لاعب\n" ..
"•اضافه بوصله تدلك على القرية\n" ..
"شغل خيار كشف القريه وتظهر لك"
local pop = make("Frame", {
AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
Size = UDim2.fromOffset(290, 0), AutomaticSize = Enum.AutomaticSize.Y,
BackgroundColor3 = THEME.RowSel, BackgroundTransparency = 0.03, ZIndex = 6000,
}, toastGui)
addCorner(pop, 12)
addStroke(pop, Color3.fromRGB(255, 40, 40), 2.5, 0)
make("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, pop)
make("TextLabel", {
Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
Text = txt, TextWrapped = true, TextColor3 = Color3.new(1, 1, 1), TextSize = 15, Font = FONT,
TextXAlignment = Enum.TextXAlignment.Right, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 6001,
}, pop)
task.delay(13, function() pcall(function() pop:Destroy() end) end)
end
T.seenUpdate = UPD
gsh.skrob_UpdShown = UPD
pcall(saveSettings, true)
end
end
local ok, err = pcall(main)
if not ok then
warn("[skrob] " .. tostring(err))
pcall(function()
local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local g = Instance.new("ScreenGui")
g.Name = "skrob_Error"; g.ResetOnSpawn = false; g.DisplayOrder = 1000; g.Parent = pg
local l = Instance.new("TextLabel")
l.Size = UDim2.new(0.9, 0, 0, 120); l.Position = UDim2.new(0.05, 0, 0, 10)
l.BackgroundColor3 = Color3.fromRGB(120, 20, 20); l.TextColor3 = Color3.new(1, 1, 1)
l.TextWrapped = true; l.TextSize = 16; l.Text = "skrob خطأ: " .. tostring(err); l.Parent = g
end)
end


