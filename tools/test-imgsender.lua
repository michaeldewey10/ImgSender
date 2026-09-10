-- Offline ImgSender harness.
--
-- This is intentionally a strict, small WoW API mock. It executes ImgSender.lua
-- in Lua 5.1 (normally through lupa.lua51), captures addon sends instead of
-- sending them, and reports a geometry snapshot for visual review.
--
-- Source selection:
--   IMGSENDER_SOURCE=ImgSender.lua
--   IMGSENDER_SOURCE=C:\\...\\ImgSender.lua
--
-- Limitations: this does not render pixels, run a WoW event loop, resolve real
-- client icon IDs, load optional addon libraries, or exercise Blizzard's real
-- dropdown/color-picker implementation. C_Timer.NewTicker is retained but does
-- not run automatically; tests advance the catalog only when needed.

local nativeSetfenv = setfenv
local sourcePath = os.getenv("IMGSENDER_SOURCE") or "ImgSender.lua"
local iconCatalogPath = os.getenv("IMGSENDER_ICON_CATALOG") or "IconCatalog.lua"
local passCount, failCount = 0, 0
local failures = {}
local sentMessages = {}
local registeredPrefixes = {}
local registeredEvents = {}
local mockClock = 1000
local cursorX, cursorY = 0, 0
local mouseDown = false
local controlDown, shiftDown = false, false
local addonEnv
local lastDropdownInfo
local textureWrites = 0

local function printf(formatString, ...)
    io.write(string.format(formatString, ...), "\n")
end

local function check(label, condition, detail)
    if condition then
        passCount = passCount + 1
        printf("[PASS] %s", label)
    else
        failCount = failCount + 1
        failures[#failures + 1] = label .. (detail and (": " .. tostring(detail)) or "")
        printf("[FAIL] %s%s", label, detail and (": " .. tostring(detail)) or "")
    end
end

local function checkCall(label, fn)
    local ok, result, detail = pcall(fn)
    check(label, ok and result ~= false, ok and detail or result)
    return ok, result, detail
end

local function eq(label, actual, expected)
    check(label, actual == expected, "got " .. tostring(actual) .. ", expected " .. tostring(expected))
end

local function contains(label, text, needle)
    check(label, type(text) == "string" and text:find(needle, 1, true) ~= nil,
        "missing " .. tostring(needle) .. " in " .. tostring(text))
end

local function strtrim(value)
    return tostring(value or ""):match("^%s*(.-)%s*$")
end

-- Geometry and UI objects ---------------------------------------------------

local objectMethods = {}
local reflow

local function anchorPoint(object, point)
    if reflow then reflow(object) end
    local left, bottom = object._left or 0, object._bottom or 0
    local width, height = object._width or 0, object._height or 0
    if point == "TOPLEFT" then return left, bottom + height end
    if point == "TOP" then return left + width / 2, bottom + height end
    if point == "TOPRIGHT" then return left + width, bottom + height end
    if point == "LEFT" then return left, bottom + height / 2 end
    if point == "CENTER" then return left + width / 2, bottom + height / 2 end
    if point == "RIGHT" then return left + width, bottom + height / 2 end
    if point == "BOTTOMLEFT" then return left, bottom end
    if point == "BOTTOM" then return left + width / 2, bottom end
    if point == "BOTTOMRIGHT" then return left + width, bottom end
    return left, bottom
end

local function setAnchorFromPoint(object, point, x, y, anchor)
    local relative = anchor or object._points[1]
    local relativeObject = relative.relative or UIParent
    local relativePoint = relative.relativePoint or point
    local baseX, baseY = anchorPoint(relativeObject, relativePoint)
    local width, height = object._width or 0, object._height or 0
    x, y = x or 0, y or 0
    if point == "TOPLEFT" then
        object._left, object._bottom = baseX + x, baseY + y - height
    elseif point == "TOP" then
        object._left, object._bottom = baseX - width / 2 + x, baseY + y - height
    elseif point == "TOPRIGHT" then
        object._left, object._bottom = baseX - width + x, baseY + y - height
    elseif point == "LEFT" then
        object._left, object._bottom = baseX + x, baseY + y - height / 2
    elseif point == "CENTER" then
        object._left, object._bottom = baseX - width / 2 + x, baseY - height / 2 + y
    elseif point == "RIGHT" then
        object._left, object._bottom = baseX - width + x, baseY + y - height / 2
    elseif point == "BOTTOMLEFT" then
        object._left, object._bottom = baseX + x, baseY + y
    elseif point == "BOTTOM" then
        object._left, object._bottom = baseX - width / 2 + x, baseY + y
    elseif point == "BOTTOMRIGHT" then
        object._left, object._bottom = baseX - width + x, baseY + y
    end
end

reflow = function(object)
    if object._reflowing then return end
    object._reflowing = true
    local first = object._points[1]
    if first then
        setAnchorFromPoint(object, first.point, first.x, first.y, first)
    end
    local second = object._points[2]
    if second then
        local relativeObject = second.relative or UIParent
        local relativePoint = second.relativePoint or second.point
        local baseX, baseY = anchorPoint(relativeObject, relativePoint)
        if second.point == "RIGHT" or second.point == "TOPRIGHT" or second.point == "BOTTOMRIGHT" then
            object._width = math.max(0, baseX + (second.x or 0) - object._left)
        elseif second.point == "LEFT" or second.point == "TOPLEFT" or second.point == "BOTTOMLEFT" then
            local right = object._left + object._width
            object._left = baseX + (second.x or 0)
            object._width = math.max(0, right - object._left)
        end
        if second.point == "TOPRIGHT" or second.point == "TOPLEFT" or second.point == "TOP" then
            object._height = math.max(0, baseY + (second.y or 0) - object._bottom)
        elseif second.point == "BOTTOMRIGHT" or second.point == "BOTTOMLEFT" or second.point == "BOTTOM" then
            local top = object._bottom + object._height
            object._bottom = baseY + (second.y or 0)
            object._height = math.max(0, top - object._bottom)
        end
    end
    object._reflowing = false
end

local function newObject(kind, name, parent)
    local object = {
        _kind = kind,
        _name = name,
        _parent = parent,
        _children = {},
        _scripts = {},
        _events = {},
        _points = {},
        _width = 0,
        _height = 0,
        _left = 0,
        _bottom = 0,
        _shown = true,
        _enabled = true,
        _alpha = 1,
        _text = "",
        _focused = false,
        _texture = nil,
        _texCoord = { 0, 1, 0, 1 },
        _frameLevel = 0,
        _effectiveScale = 1,
    }
    setmetatable(object, { __index = objectMethods })
    if parent then
        parent._children[#parent._children + 1] = object
    end
    return object
end

function objectMethods:GetName() return self._name end
function objectMethods:GetParent() return self._parent end
function objectMethods:SetParent(parent) self._parent = parent end
function objectMethods:CreateTexture(name, layer, template, sublevel)
    assert(not sublevel or (sublevel >= -8 and sublevel <= 7), 'invalid texture sublevel')
    return newObject("Texture", name, self)
end
function objectMethods:CreateFontString(name, layer, template)
    return newObject("FontString", name, self)
end
function objectMethods:SetSize(width, height)
    self._width, self._height = tonumber(width) or 0, tonumber(height) or 0
    reflow(self)
end
function objectMethods:SetWidth(width) self._width = tonumber(width) or 0; reflow(self) end
function objectMethods:SetHeight(height) self._height = tonumber(height) or 0; reflow(self) end
function objectMethods:GetWidth() reflow(self); return self._width end
function objectMethods:GetHeight() reflow(self); return self._height end
function objectMethods:SetPoint(point, relative, relativePoint, x, y)
    if type(relative) == "number" then
        x, y, relative, relativePoint = relative, relativePoint, nil, point
    end
    if type(relative) == "string" then
        relative, relativePoint = nil, relative
    end
    self._points[#self._points + 1] = {
        point = point,
        relative = relative or self._parent or UIParent,
        relativePoint = relativePoint or point,
        x = x or 0,
        y = y or 0,
    }
    reflow(self)
end
function objectMethods:ClearAllPoints() self._points = {} end
function objectMethods:SetAllPoints(relative)
    relative = relative or self._parent or UIParent
    self:ClearAllPoints()
    self:SetPoint("TOPLEFT", relative, "TOPLEFT", 0, 0)
    self:SetPoint("BOTTOMRIGHT", relative, "BOTTOMRIGHT", 0, 0)
end
function objectMethods:GetLeft() reflow(self); return self._left end
function objectMethods:GetBottom() reflow(self); return self._bottom end
function objectMethods:GetRight() reflow(self); return self._left + self._width end
function objectMethods:GetTop() reflow(self); return self._bottom + self._height end
function objectMethods:GetCenter() reflow(self); return self._left + self._width / 2, self._bottom + self._height / 2 end
function objectMethods:GetEffectiveScale() return (self._scale or 1) * (self._parent and self._parent:GetEffectiveScale() or 1) end
function objectMethods:SetScale(scale) self._scale = tonumber(scale) or 1 end
function objectMethods:SetFrameLevel(level) self._frameLevel = level end
function objectMethods:GetFrameLevel() return self._frameLevel end
function objectMethods:SetFrameStrata(strata) self._frameStrata = strata end
function objectMethods:SetMovable(value) self._movable = value end
function objectMethods:SetResizable(value) self._resizable = value end
function objectMethods:SetResizeBounds(minWidth, minHeight, maxWidth, maxHeight)
    self._minWidth, self._minHeight = minWidth, minHeight
    self._maxWidth, self._maxHeight = maxWidth, maxHeight
end
function objectMethods:SetMinResize(width, height) self._minWidth, self._minHeight = width, height end
function objectMethods:SetMaxResize(width, height) self._maxWidth, self._maxHeight = width, height end
function objectMethods:EnableMouse(value) self._mouseEnabled = value end
function objectMethods:EnableKeyboard(value) self._keyboardEnabled = value end
function objectMethods:SetPropagateKeyboardInput(value) self._propagateKeyboardInput = value end
function objectMethods:RegisterForDrag(...) self._dragButtons = { ... } end
function objectMethods:RegisterForClicks(...) self._clickButtons = { ... } end
function objectMethods:EnableMouseWheel(value) self._mouseWheel = value end
function objectMethods:SetScript(scriptName, callback) self._scripts[scriptName] = callback end
function objectMethods:HookScript(scriptName, callback)
    local previous = self._scripts[scriptName]
    if previous then
        self._scripts[scriptName] = function(...)
            previous(...)
            callback(...)
        end
    else
        self._scripts[scriptName] = callback
    end
end
function objectMethods:RegisterEvent(eventName)
    registeredEvents[eventName] = (registeredEvents[eventName] or 0) + 1
    self._events[eventName] = true
end
function objectMethods:Trigger(scriptName, ...)
    local callback = self._scripts[scriptName]
    if callback then return callback(self, ...) end
end
function objectMethods:Show() self._shown = true end
function objectMethods:Hide() self._shown = false end
function objectMethods:IsShown() return self._shown end
function objectMethods:SetShown(value) self._shown = value end
function objectMethods:SetAlpha(value) self._alpha = value end
function objectMethods:GetAlpha() return self._alpha end
function objectMethods:SetEnabled(value) self._enabled = value end
function objectMethods:Enable() self._enabled = true end
function objectMethods:Disable() self._enabled = false end
function objectMethods:IsEnabled() return self._enabled end
function objectMethods:SetMovable(value) self._movable = value end
function objectMethods:StartMoving() self._moving = true end
function objectMethods:StopMovingOrSizing() self._moving, self._sizing = false, false end
function objectMethods:StartSizing(anchor) self._sizing = anchor end
function objectMethods:SetBackdrop(value) self._backdrop = value end
function objectMethods:SetBackdropColor(...) self._backdropColor = { ... } end
function objectMethods:SetBackdropBorderColor(...) self._backdropBorderColor = { ... } end
function objectMethods:SetAutoFocus(value) self._autoFocus = value end
function objectMethods:SetNumeric(value) self._numeric = value end
function objectMethods:SetMaxLetters(value) self._maxLetters = value end
function objectMethods:SetTextInsets(...) self._textInsets = { ... } end
function objectMethods:SetFontObject(value) self._fontObject = value end
function objectMethods:SetJustifyH(value) self._justifyH = value end
function objectMethods:SetJustifyV(value) self._justifyV = value end
function objectMethods:SetWordWrap(value) self._wordWrap = value end
function objectMethods:SetShadowColor(...) self._shadowColor = { ... } end
function objectMethods:SetShadowOffset(...) self._shadowOffset = { ... } end
function objectMethods:SetDrawLayer(...) self._drawLayer = { ... } end
function objectMethods:SetText(value)
    self._text = tostring(value or "")
    local callback = self._scripts.OnTextChanged
    if callback then callback(self) end
end
function objectMethods:GetText() return self._text end
function objectMethods:GetStringWidth()
    return #self._text * 7
end
function objectMethods:SetTextColor(...) self._textColor = { ... } end
function objectMethods:ClearFocus() self._focused = false end
function objectMethods:SetFocus() self._focused = true end
function objectMethods:HasFocus() return self._focused end
function objectMethods:HighlightText(...) self._highlighted = true end
function objectMethods:SetCursorPosition(position) self._cursorPosition = position end
function objectMethods:SetTexture(texture)
    assert(texture == nil or type(texture) == 'number' or type(texture) == 'string', 'invalid texture value')
    textureWrites = textureWrites + 1
    self._texture = texture
end
function objectMethods:GetTexture() return self._texture end
function objectMethods:SetColorTexture(...) self._colorTexture = { ... } end
function objectMethods:SetVertexColor(...) self._vertexColor = { ... } end
function objectMethods:SetTexCoord(...) self._texCoord = { ... } end
function objectMethods:GetTexCoord() return unpack(self._texCoord) end
function objectMethods:SetAlpha(value) self._alpha = value end
function objectMethods:GetColorRGB() return self._color and unpack(self._color) or 1, 1, 1 end
function objectMethods:SetColorRGB(red, green, blue) self._color = { red, green, blue } end
function objectMethods:SetOwner(owner, anchor) self._owner, self._anchor = owner, anchor end
function objectMethods:AddLine(...) self._lines = self._lines or {}; self._lines[#self._lines + 1] = { ... } end
function objectMethods:Cancel() self._cancelled = true end
function objectMethods:SetAttribute(key, value) self[key] = value end

UIParent = newObject("Frame", "UIParent", nil)
UIParent:SetSize(2560, 1600)
UIParent._left, UIParent._bottom = 0, 0

local function createFrame(frameType, name, parent, template)
    local frame = newObject(frameType or "Frame", name, parent or UIParent)
    if template == "UIDropDownMenuTemplate" then
        frame.menu = frame
    end
    return frame
end

function CreateFrame(frameType, name, parent, template)
    return createFrame(frameType, name, parent, template)
end

-- Blizzard-style globals used by the addon ---------------------------------

DEFAULT_CHAT_FRAME = createFrame("ChatFrame", "DEFAULT_CHAT_FRAME", nil)
GameTooltip = createFrame("GameTooltip", "GameTooltip", nil)
StaticPopupDialogs = {}
SlashCmdList = {}
Enum = { SendAddonMessageResult = { Success = 0 } }
UIParent._effectiveScale = 1

C_ChatInfo = {
    RegisterAddonMessagePrefix = function(prefix)
        registeredPrefixes[prefix] = true
        return true
    end,
    SendAddonMessage = function(prefix, payload, channel, target)
        sentMessages[#sentMessages + 1] = {
            prefix = prefix,
            payload = tostring(payload or ""),
            channel = channel,
            target = target,
        }
        return 0
    end,
}

C_Timer = {
    After = function(delay, callback)
        callback()
    end,
    NewTicker = function(interval, callback)
        return {
            Cancel = function(self) self.cancelled = true end,
            callback = callback,
            cancelled = false,
        }
    end,
}

ColorPickerFrame = createFrame("Frame", "ColorPickerFrame", nil)
function ColorPickerFrame:SetupColorPickerAndShow(info)
    self._colorPickerInfo = info
    self:SetColorRGB(info.r, info.g, info.b)
    self:Show()
end

function UIDropDownMenu_SetWidth(menu, width) menu._dropdownWidth = width end
function UIDropDownMenu_Initialize(menu, callback) menu._dropdownInit = callback end
function UIDropDownMenu_CreateInfo() return {} end
function UIDropDownMenu_AddButton(info, level) lastDropdownInfo = info end
function UIDropDownMenu_SetSelectedValue(menu, value) menu._selectedValue = value end
function ToggleDropDownMenu(_, _, menu) if menu and menu._dropdownInit then menu._dropdownInit(menu, 1) end end

_G.strtrim = strtrim
function date(formatString) return "09/09 20:29" end
function time() return 1725910140 end
function GetTime() return mockClock end
function GetCursorPosition() return cursorX, cursorY end
function IsMouseButtonDown(button) return button == "LeftButton" and mouseDown end
function IsControlKeyDown() return controlDown end
function IsShiftKeyDown() return shiftDown end
function GetCurrentKeyBoardFocus() return nil end
function UnitName(unit) if unit == "player" then return "TestPlayer", "TestRealm" end; return nil end
function UnitFullName(unit) if unit == "player" then return "TestPlayer", "TestRealm" end; return nil end
function GetNormalizedRealmName() return "TestRealm" end
function Ambiguate(name) return tostring(name or ""):gsub("-.*$", "") end
function UnitExists(unit) return false end
function IsAddOnLoaded(name) return false end
function LoadAddOn(name) return true end

local function loadCatalog(path)
    local chunk, err = loadfile(path)
    if not chunk then error("IconCatalog load failed: " .. tostring(err)) end
    chunk()
end

-- Capture the private setfenv table created by ImgSender.lua. The addon keeps
-- its functions and UI locals private to that table, so this is the least
-- invasive way to call real functions without changing addon source.
_G.setfenv = function(level, env)
    addonEnv = env
    local caller = debug.getinfo(2, "f").func
    return nativeSetfenv(caller, env)
end

loadCatalog(iconCatalogPath)
local sourceChunk, sourceError = loadfile(sourcePath)
if not sourceChunk then error("ImgSender load failed: " .. tostring(sourceError)) end
sourceChunk("ImgSender")
_G.setfenv = nativeSetfenv

if not addonEnv then error("ImgSender did not call setfenv; addon environment was not captured") end
if type(addonEnv.EnsureDB) ~= "function" then error("Captured addon environment has no EnsureDB") end

local function upvalue(functionValue, wantedName)
    if type(functionValue) ~= "function" then return nil end
    for index = 1, 80 do
        local name, value = debug.getupvalue(functionValue, index)
        if not name then break end
        if name == wantedName then return value end
    end
    return nil
end

local function setUpvalue(functionValue, wantedName, value)
    if type(functionValue) ~= "function" then return false end
    for index = 1, 80 do
        local name = debug.getupvalue(functionValue, index)
        if not name then break end
        if name == wantedName then
            debug.setupvalue(functionValue, index, value)
            return true
        end
    end
    return false
end

local function snapshotObject(name, object)
    if not object then return end
    local label = object.GetText and object:GetText() or ""
    printf("[snapshot] %s rect=%.1f,%.1f %.1fx%.1f shown=%s text=%q",
        name, object:GetLeft() or 0, object:GetBottom() or 0,
        object:GetWidth() or 0, object:GetHeight() or 0,
        tostring(object:IsShown()), tostring(label))
end

local function emitSnapshot(R)
    printf("[snapshot] begin")
    local names = {
        "frame", "deliverySection", "imageSection", "messageSection", "pickerSection",
        "channelDropdown", "pocTypeDropdown", "targetBox", "iconBox", "widthBox",
        "heightBox", "offsetXBox", "offsetYBox", "zoomBox", "previewFrame",
        "previewText", "sendButton", "statusText", "assetCountText", "slotHintText",
        "iconSearchBox", "saveIconButton", "removeIconButton", "nextPageButton",
        "previousPageButton",
    }
    for _, name in ipairs(names) do snapshotObject(name, R[name]) end
    if R.assetSlots then
        for index, button in ipairs(R.assetSlots) do snapshotObject("assetSlot" .. index, button) end
    end
    printf("[snapshot] end")
end

-- Baseline smoke is deliberately reported before functional assertions. A
-- missing mock API is a harness problem; a source failure remains visible and
-- the rest of the direct function checks still run where possible.
printf("[harness] Lua %s", _VERSION)
printf("[harness] source=%s", sourcePath)
local baselineOk, baselineError = pcall(function()
    addonEnv.EnsureDB()
    addonEnv.CreateUI()
end)
if baselineOk then
    printf("[baseline-create-ui] PASS")
else
    printf("[baseline-create-ui] FAIL: %s", tostring(baselineError))
    failures[#failures + 1] = "baseline CreateUI: " .. tostring(baselineError)
    failCount = failCount + 1
end

local R = upvalue(addonEnv.CreateUI, "R")
local assetButtons = upvalue(addonEnv.UpdateAssetButtons, "assetButtons")
local pickerModeButtons = upvalue(addonEnv.SetPickerMode, "pickerModeButtons")
local resultButtons = upvalue(addonEnv.UpdateSearchResults, "resultButtons")
local searchResults = upvalue(addonEnv.UpdateSearchResults, "searchResults")
check("captured addon UI state", type(R) == "table" and type(assetButtons) == "table")

checkCall("database defaults", function()
    addonEnv.EnsureDB()
    return ImgSenderDB.iconWidth == 64 and ImgSenderDB.iconHeight == 64 and ImgSenderDB.iconZoom == 100
end)

-- UI, slots, and saved state ------------------------------------------------

checkCall("CreateUI is idempotent", function()
    addonEnv.CreateUI()
    addonEnv.CreateUI()
    return R and R.frame and R.frame:GetWidth() >= 1240 and R.frame:GetHeight() >= 720
end)

checkCall("slot add", function()
    addonEnv.ClearMessageAssets()
    return addonEnv.AddMessageAsset() and #ImgSenderDB.assets == 1
end)

checkCall("slot duplicate", function()
    addonEnv.DuplicateSelectedAsset()
    return #ImgSenderDB.assets == 2
end)

checkCall("slot selection and visible number labels", function()
    assetButtons[1]:Trigger("OnClick", "LeftButton")
    addonEnv.UpdateAssetButtons()
    return upvalue(addonEnv.LoadAssetIntoEditor, "selectedAssetIndex") == 1
        and assetButtons[1].label:GetText() == "1"
        and assetButtons[2].label:GetText() == "2"
        and assetButtons[3].label:GetText() == "3"
        and assetButtons[1].labelFrame:IsShown()
        and assetButtons[1].label:GetAlpha() > 0
        and assetButtons[2].label:GetAlpha() > 0
        and assetButtons[3].label:GetAlpha() > 0
        and assetButtons[1].label:GetParent():GetFrameLevel() > assetButtons[1].texture:GetFrameLevel()
        and assetButtons[1].selectionTop:IsShown()
end)

checkCall("slot edit commits to selected asset", function()
    R.iconBox:SetText("Interface\\Icons\\Spell_Nature_Lightning")
    return addonEnv.ApplyMessageAsset() and ImgSenderDB.assets[1].icon == "Interface\\Icons\\Spell_Nature_Lightning"
end)

checkCall("slot remove", function()
    addonEnv.DeleteSelectedAsset()
    return #ImgSenderDB.assets == 1 and upvalue(addonEnv.DeleteSelectedAsset, "selectedAssetIndex") == 1
end)

checkCall("maximum of three image slots", function()
    addonEnv.ClearMessageAssets()
    addonEnv.AddMessageAsset()
    addonEnv.AddMessageAsset()
    addonEnv.AddMessageAsset()
    addonEnv.AddMessageAsset()
    return #ImgSenderDB.assets == 3
end)

checkCall("empty slot stays empty through repaint", function()
    addonEnv.ClearMessageAssets()
    addonEnv.AddMessageAsset()
    local selected = setUpvalue(addonEnv.UpdateAssetButtons, "selectedAssetIndex", 2)
    addonEnv.UpdateAssetButtons()
    addonEnv.RefreshPreview()
    return selected and #ImgSenderDB.assets == 1 and ImgSenderDB.assets[2] == nil
end)

checkCall("nested UI updates preserve per-slot state", function()
    addonEnv.ClearMessageAssets()
    R.iconBox:SetText("Interface\\Icons\\Spell_Holy_PowerInfusion")
    addonEnv.AddMessageAsset()
    R.iconBox:SetText("Interface\\Icons\\Spell_Nature_Lightning")
    addonEnv.AddMessageAsset()
    return #ImgSenderDB.assets == 2
        and ImgSenderDB.assets[1].icon ~= ImgSenderDB.assets[2].icon
        and upvalue(addonEnv.AddMessageAsset, "selectedAssetIndex") == 2
end)

checkCall("all curated picker tabs remain available", function()
    return pickerModeButtons and pickerModeButtons.all and pickerModeButtons.classes
        and pickerModeButtons.markers and pickerModeButtons.animals
end)

checkCall("icon catalog is explicitly ticked to ready", function()
    addonEnv.SetPickerMode("all")
    local ticks = 0
    while addonEnv.GetIconCatalogProgress() < 1 and ticks < 500 do
        addonEnv.StepIconCatalogBuild()
        ticks = ticks + 1
    end
    addonEnv.SetPickerQuery("Skull")
    addonEnv.UpdateSearchResults()
    return addonEnv.GetIconCatalogProgress() == 1 and #searchResults > 0
end)

checkCall("pooled picker tile restores texture after hide/show", function()
    if #resultButtons == 0 or not resultButtons[1] then return false, "no pooled tile" end
    addonEnv.SetPickerQuery("Skull")
    addonEnv.UpdateSearchResults()
    local button = resultButtons[1]
    local firstTexture = button.texture:GetTexture()
    local sameButton = button
    addonEnv.SetPickerQuery("harness-no-match-zzzz")
    addonEnv.UpdateSearchResults()
    local hiddenAndCleared = not button:IsShown() and button.texture:GetTexture() == nil
    addonEnv.SetPickerQuery("Skull")
    addonEnv.UpdateSearchResults()
    return hiddenAndCleared and resultButtons[1] == sameButton
        and button:IsShown() and button.texture:GetTexture() ~= nil
        and button.texture:GetTexture() == firstTexture
end)

checkCall("switching and removing slots refreshes picker borders", function()
    addonEnv.SetPickerQuery("")
    addonEnv.SetPickerMode("markers")
    local first, second = resultButtons[1], resultButtons[2]
    local firstIcon, secondIcon = first.icon.path, second.icon.path
    addonEnv.ClearMessageAssets()
    addonEnv.SaveIcon(firstIcon)
    addonEnv.AddMessageAsset()
    addonEnv.AddMessageAsset()
    addonEnv.SaveIcon(secondIcon)
    local secondSelected = second.restBorder.a == 1 and first.restBorder.a ~= 1
    addonEnv.LoadAssetIntoEditor(1)
    local firstSelected = first.restBorder.a == 1 and second.restBorder.a ~= 1
    addonEnv.DeleteSelectedAsset()
    local remainingSelected = second.restBorder.a == 1 and first.restBorder.a ~= 1
    addonEnv.SetPickerMode("all")
    return secondSelected and firstSelected and remainingSelected
end)

checkCall("legacy locks cannot disable image editing", function()
    local asset = addonEnv.NormalizeAsset({ icon = "135939", locked = true })
    return asset.locked == false
end)

checkCall("reused empty slot restores tint and crop", function()
    local asset = addonEnv.NormalizeAsset({ icon = "135939", red = 128, green = 64, blue = 32, zoom = 200 })
    ImgSenderDB.assets[3] = asset
    addonEnv.UpdateAssetButtons()
    ImgSenderDB.assets[3] = nil
    addonEnv.UpdateAssetButtons()
    local texture = assetButtons[3].texture
    texture:SetVertexColor(1, 1, 1, 1)
    texture:SetTexCoord(0, 1, 0, 1)
    ImgSenderDB.assets[3] = asset
    addonEnv.UpdateAssetButtons()
    local restored = texture._vertexColor[1] == 128 / 255
        and texture._vertexColor[2] == 64 / 255 and texture._texCoord[1] == 0.25
    ImgSenderDB.assets[3] = nil
    addonEnv.UpdateAssetButtons()
    return restored
end)

checkCall("saved message serialize/deserialize roundtrip", function()
    local saved = addonEnv.CaptureSavedMessage("Harness roundtrip")
    local encoded = addonEnv.SerializeSavedMessage(saved)
    local decoded = addonEnv.DeserializeSavedMessage(encoded)
    return decoded and decoded.name == saved.name and #decoded.assets == #saved.assets
        and decoded.assets[1].icon == saved.assets[1].icon
end)

checkCall("corrupt saved message rejected", function()
    return addonEnv.DeserializeSavedMessage("IMGSENDER_SAVE_V1|asset=broken") == nil
        and addonEnv.DeserializeSavedMessage("garbage") == nil
end)

checkCall("saved export/import UI roundtrip", function()
    ImgSenderDB.savedMessages = {}
    addonEnv.SaveCurrentMessage()
    R.savedManagerIndex = 1
    addonEnv.ExportSavedMessage()
    local exported = R.savedShareBox:GetText()
    local before = #ImgSenderDB.savedMessages
    addonEnv.ImportSavedMessage()
    return exported ~= "" and #ImgSenderDB.savedMessages == before + 1
end)

checkCall("saved import rejects corruption", function()
    R.savedShareBox:SetText("not an ImgSender save")
    local before = #ImgSenderDB.savedMessages
    addonEnv.ImportSavedMessage()
    return #ImgSenderDB.savedMessages == before
end)

-- Picker selection after saved load is a compatibility regression guard. The
-- private picker state is read through the real function's upvalue.
checkCall("saved load deselects picker", function()
    addonEnv.LoadSavedMessage(1)
    local suppressed = upvalue(addonEnv.LoadSavedMessage, "pickerSelectionSuppressed")
    return suppressed == true and addonEnv.IsCurrentPickerIcon(ImgSenderDB.icon) == false
end)

-- Sender expansion and mocked dispatch -------------------------------------

checkCall("literal sender expansion", function()
    local expanded = addonEnv.ExpandSenderTemplate("before {{image}} after {{player}}", "|Tfoo:64|t")
    return expanded == "before |Tfoo:64|t after TestPlayer-TestRealm"
end)

checkCall("literal percent replacement values", function()
    return addonEnv.ExpandSenderTemplate("x={{image}};y={{player}}", "%1/%") == "x=%1/%;y=TestPlayer-TestRealm"
end)

checkCall("custom PARTY sender permits blank target", function()
    sentMessages = {}
    ImgSenderDB.channel = "PARTY"
    ImgSenderDB.customSenders = {
        { key = "custom_harness", label = "Harness PARTY", prefix = "HARNESS_PARTY", template = "{{image}}", transport = "template" },
    }
    ImgSenderDB.pocType = "custom_harness"
    R.targetBox:SetText("")
    local _, _, _, canSend = addonEnv.GetSendReadiness()
    local ok = addonEnv.SendTemplateAddonMessage({
        label = "Harness PARTY",
        prefix = "HARNESS_PARTY",
        template = "{{image}}",
    }, "payload", "")
    return canSend == true and ok == true and #sentMessages == 1 and sentMessages[1].channel == "PARTY"
end)

checkCall("mocked template sender dispatch", function()
    sentMessages = {}
    ImgSenderDB.channel = "PARTY"
    ImgSenderDB.pocType = "mrt"
    ImgSenderDB.target = ""
    addonEnv.SendMessage()
    return #sentMessages >= 1 and sentMessages[#sentMessages].prefix == "EXRTADD"
        and sentMessages[#sentMessages].channel == "PARTY"
end)

if type(addonEnv.SendImgSenderListenerPayload) == "function" then
    checkCall("mocked private listener dispatch", function()
        sentMessages = {}
        local ok = addonEnv.SendPocMessage("imgsender", "payload", "ignored")
        return ok == true and #sentMessages == 1
            and sentMessages[1].prefix == "IMGSENDER"
            and sentMessages[1].channel == "WHISPER"
            and sentMessages[1].target == "TestPlayer-TestRealm"
    end)

    checkCall("private listener permits blank explicit target", function()
        sentMessages = {}
        ImgSenderDB.channel = "PARTY"
        ImgSenderDB.pocType = "imgsender"
        R.targetBox:SetText("")
        local _, _, _, canSend = addonEnv.GetSendReadiness()
        local ok = addonEnv.SendPocMessage("imgsender", "payload", "")
        return canSend == true and ok == true and #sentMessages == 1 and sentMessages[1].target == "TestPlayer-TestRealm"
    end)
end

checkCall("nonnumeric CHANNEL target is rejected", function()
    ImgSenderDB.channel = "CHANNEL"
    ImgSenderDB.pocType = "mrt"
    R.targetBox:SetText("not-a-number")
    local _, _, _, canSend = addonEnv.GetSendReadiness()
    return canSend == false
end)

checkCall("preview text uses the glyph-region anchors", function()
    local points = R.previewText and R.previewText._points or {}
    local first, second = points[1], points[2]
    return first and second and first.point == "TOPLEFT" and first.x == 16 and first.y == -10
        and second.point == "BOTTOMRIGHT" and second.x == -16 and second.y == 10
end)

checkCall("adjacent invalid saved entries are removed", function()
    local valid = addonEnv.CaptureSavedMessage("valid")
    ImgSenderDB.savedMessages = {
        false,
        123,
        "broken",
        valid,
    }
    addonEnv.NormalizeSavedMessages()
    return #ImgSenderDB.savedMessages == 1 and ImgSenderDB.savedMessages[1].name == "valid"
end)

checkCall("adjacent invalid custom senders are removed", function()
    ImgSenderDB.customSenders = {
        false,
        123,
        { key = "custom_one", label = "One", prefix = "ONE", template = "{{image}}" },
        "broken",
        { key = "custom_two", label = "Two", prefix = "TWO", template = "{{image}}" },
    }
    addonEnv.EnsureDB()
    return #ImgSenderDB.customSenders == 2
        and type(ImgSenderDB.customSenders[1]) == "table"
        and type(ImgSenderDB.customSenders[2]) == "table"
end)

-- Preview selection, zoom, and drag state ----------------------------------

checkCall("preview selection", function()
    addonEnv.ClearMessageAssets()
    addonEnv.AddMessageAsset()
    addonEnv.AddMessageAsset()
    cursorX = (R.previewFrame:GetLeft() or 0) + 36
    cursorY = (R.previewFrame:GetBottom() or 0) + (R.previewFrame:GetHeight() or 72) / 2
    local selected = addonEnv.SelectPreviewAssetAtCursor(true)
    return selected == 1
end)

checkCall("preview mouse-wheel zoom", function()
    local before = ImgSenderDB.iconZoom
    addonEnv.HandlePreviewMouseWheel(nil, 1)
    return ImgSenderDB.iconZoom == before + 25
end)

checkCall("size preset updates both fields while width is focused", function()
    R.widthBox:SetFocus()
    addonEnv.SetSizePreset(96, 128)
    R.widthBox:ClearFocus()
    return R.widthBox:GetText() == "96" and R.heightBox:GetText() == "128"
end)

checkCall("preview drag updates offset", function()
    cursorX = (R.previewFrame:GetLeft() or 0) + 36
    cursorY = (R.previewFrame:GetBottom() or 0) + (R.previewFrame:GetHeight() or 72) / 2
    mouseDown = true
    addonEnv.StartPreviewDrag()
    cursorX = cursorX + 12
    cursorY = cursorY + 8
    local update = R.previewFrame._scripts.OnUpdate
    if update then update(R.previewFrame) end
    mouseDown = false
    addonEnv.EndCanvasDrag()
    return ImgSenderDB.iconOffsetX ~= 0 or ImgSenderDB.iconOffsetY ~= 0
end)

checkCall("Ctrl drag preserves a non-square aspect ratio", function()
    addonEnv.SetSizePreset(128, 64)
    cursorX, cursorY = 100, 100
    mouseDown = true
    controlDown, shiftDown = true, false
    addonEnv.StartCanvasDrag(R.canvasFrame, "Harness scale", 1)
    cursorX, cursorY = 132, 110
    R.canvasFrame._scripts.OnUpdate(R.canvasFrame)
    mouseDown = false
    addonEnv.EndCanvasDrag()
    controlDown = false
    return ImgSenderDB.iconWidth == 160 and ImgSenderDB.iconHeight == 80
end)

checkCall("Shift edge drag changes only the dragged edge", function()
    addonEnv.SetSizePreset(64, 80)
    cursorX, cursorY = 200, 200
    mouseDown = true
    controlDown, shiftDown = false, true
    addonEnv.StartCanvasDrag(R.canvasFrame, "Harness width", 1)
    cursorX, cursorY = 212, 202
    R.canvasFrame._scripts.OnUpdate(R.canvasFrame)
    mouseDown = false
    addonEnv.EndCanvasDrag()
    shiftDown = false
    return ImgSenderDB.iconWidth == 76 and ImgSenderDB.iconHeight == 80
end)

-- Layout constraints and snapshot ------------------------------------------

checkCall("modifier handles attach to the actual preview", function()
    R.frame:Show()
    addonEnv.LoadAssetIntoEditor(1)
    shiftDown = true
    addonEnv.eventFrame:Trigger("OnEvent", "MODIFIER_STATE_CHANGED", "LSHIFT", 1)
    local visible = R.previewSelectionFrame:IsShown() and R.previewSelectionFrame:GetParent() == R.previewFrame
        and #R.previewSelectionDots == 4 and R.previewSelectionFrame._mouseEnabled == false
    shiftDown = false
    addonEnv.eventFrame:Trigger("OnEvent", "MODIFIER_STATE_CHANGED", "LSHIFT", 0)
    return visible and not R.previewSelectionFrame:IsShown()
end)

checkCall("Shift left-edge resize preserves the opposite edge", function()
    addonEnv.SetSizePreset(64, 64)
    addonEnv.SetOffsetValues(0, 0)
    local left, bottom, width, height = addonEnv.GetPreviewAssetBounds(1)
    cursorX = R.previewFrame:GetLeft() + left + 1
    cursorY = R.previewFrame:GetBottom() + bottom + height / 2
    mouseDown, shiftDown = true, true
    addonEnv.StartCanvasDrag(R.previewFrame, "Left edge", 1)
    cursorX = cursorX - 20
    R.previewFrame:Trigger("OnUpdate")
    mouseDown = false
    addonEnv.EndCanvasDrag()
    shiftDown = false
    return ImgSenderDB.iconWidth == 84 and ImgSenderDB.iconOffsetX == -20
        and ImgSenderDB.iconOffsetX + ImgSenderDB.iconWidth == 64
end)

checkCall("Ctrl scaling preserves ratio at the size limit", function()
    addonEnv.SetSizePreset(128, 64)
    cursorX, cursorY = 100, 100
    mouseDown, controlDown = true, true
    addonEnv.StartCanvasDrag(R.previewFrame, "Capped scale", 1)
    cursorX = cursorX + 1000
    R.previewFrame:Trigger("OnUpdate")
    mouseDown = false
    addonEnv.EndCanvasDrag()
    controlDown = false
    return ImgSenderDB.iconWidth == 512 and ImgSenderDB.iconHeight == 256
end)

checkCall("drag uses effective frame scale", function()
    addonEnv.SetOffsetValues(0, 0)
    R.frame:SetScale(0.5)
    cursorX, cursorY = 100, 100
    mouseDown = true
    addonEnv.StartCanvasDrag(R.previewFrame, "Scaled drag", 1)
    cursorX = cursorX + 10
    R.previewFrame:Trigger("OnUpdate")
    mouseDown = false
    addonEnv.EndCanvasDrag()
    R.frame:SetScale(1)
    return ImgSenderDB.iconOffsetX == 20
end)

checkCall("geometry controls have no collisions", function()
    local row = { R.widthBox, R.heightBox, R.offsetXBox, R.offsetYBox, R.zoomBox }
    for _, button in ipairs(R.transformButtons) do row[#row + 1] = button end
    row[#row + 1] = R.tintSwatchFrame
    table.sort(row, function(a, b) return a:GetLeft() < b:GetLeft() end)
    for index = 2, #row do
        if row[index - 1]:GetRight() + 3 > row[index]:GetLeft() then return false end
    end
    for _, button in ipairs(R.transformButtons) do
        if button.label:GetStringWidth() + 8 > button:GetWidth() then return false end
    end
    return true
end)

checkCall("delivery controls have no collisions", function()
    local row = { R.channelDropdown, R.pocTypeDropdown, R.customSenderButton, R.targetBox, R.useTargetButton }
    for index = 2, #row do
        if row[index - 1]:GetRight() + 4 > row[index]:GetLeft() then return false end
    end
    return row[#row]:GetRight() <= R.deliverySection:GetRight() - 12
end)

checkCall("layout anchor constraints", function()
    local frame = R.frame
    local picker = R.pickerSection
    local right = frame:GetLeft() + frame:GetWidth()
    local pickerRight = picker:GetLeft() + picker:GetWidth()
    return pickerRight <= right + 1 and picker:GetLeft() >= frame:GetLeft()
        and R.sendButton:GetBottom() >= frame:GetBottom()
end)

checkCall("frame level ordering", function()
    return R.textLayer:GetFrameLevel() > R.frame:GetFrameLevel()
        and R.closeButton:GetFrameLevel() > R.frame:GetFrameLevel()
        and R.pickerSection:GetFrameLevel() > R.frame:GetFrameLevel()
end)

checkCall("viewport scaling keeps a large saved frame inside 1024x768", function()
    if type(addonEnv.ApplyFrameScale) ~= "function" then
        return false, "ApplyFrameScale is not present"
    end
    local oldWidth, oldHeight = UIParent:GetWidth(), UIParent:GetHeight()
    UIParent:SetSize(1024, 768)
    R.frame:SetSize(2560, 1600)
    addonEnv.ApplyFrameScale(R.frame)
    local fitsSmall = R.frame:GetWidth() * R.frame:GetEffectiveScale() <= UIParent:GetWidth() + 0.1
        and R.frame:GetHeight() * R.frame:GetEffectiveScale() <= UIParent:GetHeight() + 0.1
    UIParent:SetSize(1366, 768)
    R.frame:SetSize(1280, 720)
    addonEnv.ApplyFrameScale(R.frame)
    local fitsDefault = R.frame:GetWidth() * R.frame:GetEffectiveScale() <= UIParent:GetWidth() + 0.1
        and R.frame:GetHeight() * R.frame:GetEffectiveScale() <= UIParent:GetHeight() + 0.1
    UIParent:SetSize(oldWidth, oldHeight)
    addonEnv.ApplyFrameScale(R.frame)
    return fitsSmall and fitsDefault
end)

checkCall("fake text fits constrained labels", function()
    local labels = {
        R.channelDropdown and R.channelDropdown.label,
        R.pocTypeDropdown and R.pocTypeDropdown.label,
        R.sendButton and R.sendButton.label,
    }
    for _, label in ipairs(labels) do
        if label and label:GetWidth() > 0 and label:GetStringWidth() > label:GetWidth() + 2 then
            return false
        end
    end
    for _, button in ipairs(assetButtons or {}) do
        if button.stateBadge and button.stateBadge:IsShown()
            and button.stateBadge:GetStringWidth() > button.stateBadge:GetWidth() + 2 then
            return false
        end
        if button.transformLabel and button.transformLabel:IsShown()
            and button.transformLabel:GetStringWidth() > button.transformLabel:GetWidth() + 2 then
            return false
        end
    end
    return true
end)

if os.getenv("IMGSENDER_BENCHMARK") == "1" then
    addonEnv.SetPickerMode("all")
    addonEnv.SetPickerQuery("")
    addonEnv.UpdateSearchResults()
    local beforeWrites = textureWrites
    local started = os.clock()
    for index = 1, 100 do addonEnv.UpdateSearchResults() end
    printf("[profile] 100 unchanged refreshes: %.2f ms, %d texture writes", (os.clock() - started) * 1000, textureWrites - beforeWrites)
    collectgarbage("collect")
    collectgarbage("stop")
    local beforeKB = collectgarbage("count")
    started = os.clock()
    for index = 1, 20 do addonEnv.GetPickerIcons() end
    printf("[profile] 20 all-catalog rebuilds: %.2f ms, %.1f KB allocated", (os.clock() - started) * 1000, collectgarbage("count") - beforeKB)
    collectgarbage("restart")
end

emitSnapshot(R)

printf("[harness] passes=%d failures=%d", passCount, failCount)
if #registeredPrefixes > 0 then
    printf("[harness] prefixes=%d", #registeredPrefixes)
end
if failCount > 0 then
    printf("[harness] failure-summary")
    for _, failure in ipairs(failures) do printf("[harness] - %s", failure) end
    error("ImgSender harness failed with " .. tostring(failCount) .. " failure(s)")
end
