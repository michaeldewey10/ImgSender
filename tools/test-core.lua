-- Run with Lua 5.1 from the addon directory. No client or network is used.
local lookupCount = 0
SlashCmdList = {}
function CreateFrame()
    return { RegisterEvent = function() end, SetScript = function() end }
end
function strtrim(value) return (value:gsub('^%s+', ''):gsub('%s+$', '')) end
function GetFileIDFromPath(path)
    lookupCount = lookupCount + 1
    if path == 'Interface\\Icons\\Known' then return 12345 end
end
assert(loadfile('ImgSender.lua'))('ImgSender')
local api = getfenv(SlashCmdList.IMGSENDER)
local checks = 0
local function eq(actual, expected, label)
    assert(actual == expected, label .. ': expected ' .. tostring(expected) .. ', got ' .. tostring(actual))
    checks = checks + 1
end
ImgSenderDB = api.CopyDefaults()
eq(api.ClampIconSize(0 / 0), 64, 'NaN width')
eq(api.ClampOffset(0 / 0), 0, 'NaN offset')
eq(api.ClampColor(0 / 0), 255, 'NaN tint')
eq(api.ClampZoom(0 / 0), 100, 'NaN zoom')
eq(api.ClampIconSize(math.huge), 512, 'infinite width')
eq(api.ClampOffset(-math.huge), -512, 'infinite offset')
eq(api.GetTextureValue('FileData ID: 12345'), 12345, 'named file ID')
eq(api.GetCompactTextureValue('Interface\\Icons\\Known'), 12345, 'path lookup')
local count = lookupCount
for i = 1, 100 do api.GetCompactTextureValue('Interface\\Icons\\Known') end
eq(lookupCount, count, 'cached successful path lookup')
api.GetCompactTextureValue('Interface\\Icons\\Missing')
count = lookupCount
for i = 1, 100 do api.GetCompactTextureValue('Interface\\Icons\\Missing') end
eq(lookupCount, count, 'cached missing path lookup')
local left, right, top, bottom = api.GetZoomCoordinates(64, 64, 200, 'normal')
eq(left, 16, '2x crop left'); eq(right, 48, '2x crop right')
eq(top, 16, '2x crop top'); eq(bottom, 48, '2x crop bottom')
eq(api.GetAssetTag({ icon = 12345, width = 64, height = 32 }), '|T12345:32:64:0:0|t', 'size tag order')
eq(api.GetAssetTag({ icon = 12345, zoom = 200 }), '|T12345:64:64:0:0:64:64:16:48:16:48|t', 'crop tag')
eq(api.GetAssetTag({ icon = 12345, transform = 'flipH', red = 0 }), '|T12345:64:64:0:0:64:64:64:0:0:64:0:255:255|t', 'flip with tint')
ImgSenderDB.assets = { { icon = 1 }, { icon = 2 }, { icon = 3 } }
eq(api.GetImageText(), '|T1:64:64:0:0|t |T2:64:64:0:0|t |T3:64:64:0:0|t', 'three image message')
ImgSenderDB.assets[2].visible = false
eq(api.GetImageText(), '|T1:64:64:0:0|t |T3:64:64:0:0|t', 'hidden image excluded')
ImgSenderDB.assets[1].visible = false
ImgSenderDB.assets[3].visible = false
eq(api.GetImageText(), '', 'all hidden excludes draft fallback')
local field = { value = '', writes = 0 }
function field:HasFocus() return self.focused end
function field:GetText() return self.value end
function field:SetText(value) self.value = value; self.writes = self.writes + 1 end
api.SyncEditorField(field, 64)
api.SyncEditorField(field, 64)
eq(field.writes, 1, 'unchanged field does not fire another text event')
field.focused = true
api.SyncEditorField(field, 128)
eq(field.value, '64', 'focused field preserved')
local library = {}
LibStub = setmetatable({}, { __call = function(_, name) if name == 'Test' then return library end end })
eq(api.GetLibStubLibrary('Test'), library, 'callable-table LibStub')
LibStub = { GetLibrary = function(_, name) if name == 'Test' then return library end end }
eq(api.GetLibStubLibrary('Test'), library, 'GetLibrary LibStub')
LibStub = function() error('missing library') end
eq(api.GetLibStubLibrary('Test'), nil, 'library error handled')
C_AddOns = { LoadAddOn = function() return nil, 'DISABLED' end }
local loaded, reason = api.TryLoadAddonCompat('Test')
eq(loaded, false, 'disabled addon result')
eq(reason, 'DISABLED', 'addon loader preserves failure reason')
api.RefreshPreview = function() end
api.UpdateAssetButtons = function() end
api.PushEditorHistory = function() end
ImgSenderDB = api.CopyDefaults()
ImgSenderDB.iconRed = 80
ColorPickerFrame = {
    SetupColorPickerAndShow = function(self, options) self.options = options end,
    GetColorRGB = function() return 1, 0, 0 end,
}
api.OpenTintColorPicker()
ColorPickerFrame.options.swatchFunc()
eq(ImgSenderDB.iconRed, 255, 'picker changes tint')
api.previousRed = 17
ColorPickerFrame.options.cancelFunc()
eq(ImgSenderDB.iconRed, 80, 'picker cancel retains its own previous value')
print('Core regression checks passed: ' .. checks)
