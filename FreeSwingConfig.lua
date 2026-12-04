-- Free Swing Timer - options window (/swing)
-- 2.7: built with LibFreeUI 6 like the rest of the suite: bar cards (main hand, off hand, ranged) on top, a live
-- preview under them, then a side list (Bar: size and place, fill, frame, text, icon, behaviour; General; Profiles).
-- Was its own copy of the widgets, two columns and tabs (the old file is in the repository history, 2.6.0).

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local C = UI.C

local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"
local PREVIEW_H = 70

local selected = "MH"
local function Cfg() return ns.GetDB().bars[selected] end
local function Set(field, value)
    Cfg()[field] = value
    ns.ApplyAll()
    if ns.OnStyleChanged then ns.OnStyleChanged() end
end

local VIS = { always = "Always shown", combat = "In combat", active = "While swinging", hidden = "Disabled" }
local cards = {}
for _, key in ipairs(ns.BAR_KEYS) do
    cards[#cards + 1] = {
        title = ns.BAR_INFO[key].label,
        titleFn = function() local c = ns.GetDB().bars[key]; return (c.name ~= "" and c.name) or ns.BAR_INFO[key].label end,
        state = function() return VIS[ns.GetDB().bars[key].visibility] or "" end,
        on = function() return ns.GetDB().bars[key].visibility ~= "hidden" end,
        dot = function() local c = ns.GetDB().bars[key].color; return c[1], c[2], c[3] end,
        selected = function() return selected == key end,
        onClick = function() selected = key end,
    }
end
cards[#cards + 1] = { title = "General", state = function() return "Minimap, profiles" end,
                      selected = function() return selected == "GENERAL" end, onClick = function() selected = "GENERAL" end }

local BAR_PAGES = { size = true, fill = true, frame = true, text = true, icon = true, behavior = true }
local kit = UI:New({ name = "FreeSwingOptions", title = "Free Swing Timer", sub = "Swing timers", addon = ADDON,
                     icon = MEDIA .. "icon", circle = MEDIA .. "circle", shadow = MEDIA .. "shadow", w = 780, h = 660,
                     cards = cards, topExtra = PREVIEW_H + 8,
                     nav = {
                         { "Bar", { { "size", "Size and place" }, { "fill", "Fill" }, { "frame", "Background and border" },
                                    { "text", "Text" }, { "icon", "Icon" }, { "behavior", "Behaviour" } } },
                         { "General", { { "general", "Minimap" }, { "profiles", "Profiles" } } },
                     },
                     navShown = function(key)
                         if selected == "GENERAL" then return not BAR_PAGES[key] end
                         return BAR_PAGES[key]
                     end,
                     crumb = function()
                         if selected == "GENERAL" then return "General" end
                         local c = ns.GetDB().bars[selected]
                         return (c.name ~= "" and c.name) or ns.BAR_INFO[selected].label
                     end })

local function Get(field) return function() return Cfg() and Cfg()[field] end end
local function Put(field) return function(v) Set(field, v); kit:Refresh() end end
local function Num(field, positive) return function(v) if positive and v <= 0 then return end; Set(field, v) end end

local function Build()
    local pages, footer = kit:Build()
    local frame = kit.frame
    local PAD = kit.PAD

    -- live preview (the selected bar, swinging), under the cards
    local pv = CreateFrame("Frame", nil, frame)
    pv:SetPoint("TOPLEFT", PAD, kit.previewTop); pv:SetPoint("TOPRIGHT", -PAD, kit.previewTop); pv:SetHeight(PREVIEW_H)
    local pvbg = kit:Fill(pv, { 0.045, 0.048, 0.056, 1 }); pvbg:SetAllPoints()
    kit:Border(pv, 0.05)
    local pvCap = kit:Text(pv, 10, C.muted); pvCap:SetPoint("TOPLEFT", 8, -6); pvCap:SetText("LIVE PREVIEW")
    local holder = CreateFrame("Frame", nil, pv); holder:SetAllPoints()
    local preview = {}
    for _, key in ipairs(ns.BAR_KEYS) do
        local p = ns.CreateBar(key, holder, function() return ns.GetDB().bars[key] end, true)
        p:SetPoint("CENTER", holder, "CENTER", 0, -4)
        p:Hide()
        preview[key] = p
    end
    local function UpdatePreview()
        for key, p in pairs(preview) do
            if key == selected then
                local c = ns.GetDB().bars[key]
                local maxW, maxH = (frame:GetWidth() or kit.W) - 2 * PAD - 80, 44
                local s = math.min(1, maxW / math.max(1, c.width + (c.showIcon and c.height + 4 or 0)), maxH / math.max(1, c.height))
                p:SetScale(s)
                p:ApplyStyle()
                p:Show()
                if not p.swingEnd then p:StartSwing(2.6) end
            else
                p:Hide()
            end
        end
        pvCap:SetText(selected == "GENERAL" and "LIVE PREVIEW  ·  pick a bar above" or "LIVE PREVIEW")
    end
    ns.OnStyleChanged = function() if frame and frame:IsShown() then UpdatePreview() end end
    kit:OnRefresh(UpdatePreview)
    frame:HookScript("OnSizeChanged", function() if ns.OnStyleChanged then ns.OnStyleChanged() end end)

    -- ------------------------------------------------ Bar: size and place
    local c = kit:Column(pages.size)
    c:Section("Size")
    c:Slider("Width", Get("width"), Num("width", true), { lo = 20, hi = 1000, step = 1, min = 1 })
    c:Slider("Height", Get("height"), Num("height", true), { lo = 1, hi = 80, step = 1, min = 1 })
    c:Slider("Scale", Get("scale"), Num("scale", true), { lo = 0.5, hi = 2, step = 0.05, min = 0.05 })
    c:Slider("Opacity (%)", function() return math.floor((Cfg().alpha or 1) * 100 + 0.5) end, function(v) Set("alpha", math.max(0, math.min(100, v)) / 100) end,
        { lo = 0, hi = 100, step = 1, min = 0, max = 100 })
    c:Hint("Sliders cover the usual range; type any value in the box and press Enter. Mouse wheel steps, Shift x10.")
    c:Section("Position")
    c:Slider("Offset X", Get("x"), Num("x"), { lo = -1500, hi = 1500, step = 1 })
    c:Slider("Offset Y", Get("y"), Num("y"), { lo = 0, hi = 1200, step = 1 })
    c:Switch("Fill right to left", Get("reverse"), Put("reverse"))
    c:ButtonRow("Centre", { { "Center horizontally", function()
        local b = Cfg(); b.point, b.relPoint, b.x = "BOTTOM", "BOTTOM", 0; ns.ApplyAll(); kit:Refresh()
    end, false, 160 } })
    c:Hint("Offsets are measured from the bottom centre of the screen. Unlock to drag bars with the mouse.")

    -- ------------------------------------------------ Bar: fill
    c = kit:Column(pages.fill)
    c:Section("Fill")
    c:Dropdown("Texture", function()
        local out = {}
        for i, t in ipairs(ns.TextureList()) do out[i] = { key = t.key, label = t.label, texture = t.path } end
        return out
    end, Get("texture"), Put("texture"))
    local barCol = c:Color("Bar colour", Get("color"), function(v) Set("color", v); kit:Refresh() end)
    c:Switch("Use class colour", Get("classColor"), Put("classColor"))
    c:Switch("Tint Blizzard texture", Get("tint"), Put("tint"))
    c:Switch("Spark", Get("spark"), Put("spark"))
    c:Hint("Textures from other addons (LibSharedMedia) appear in the list automatically. The bar colour is used when \"Use class colour\" is off (and, with the Blizzard texture, when it is tinted).")
    kit:OnRefresh(function()
        local b = Cfg(); if not b then return end
        barCol:SetAlpha((not b.classColor and (b.texture ~= "blizzard" or b.tint)) and 1 or 0.35)
    end)

    -- ------------------------------------------------ Bar: background and border
    c = kit:Column(pages.frame)
    c:Section("Background")
    c:Dropdown("Background", { { key = "blizzard", label = "Blizzard" }, { key = "solid", label = "Solid colour" }, { key = "none", label = "None" } },
        Get("background"), Put("background"))
    local bgCol = c:Color("Background colour", Get("bgColor"), function(v) Set("bgColor", v); kit:Refresh() end, true)
    c:Section("Border")
    c:Dropdown("Border", { { key = "blizzard", label = "Blizzard" }, { key = "thin", label = "Thin line" }, { key = "none", label = "None" } },
        Get("border"), Put("border"))
    local bdCol = c:Color("Border colour", Get("borderColor"), function(v) Set("borderColor", v); kit:Refresh() end, true)
    c:Hint("Colours apply to \"Solid colour\" and \"Thin line\".")
    kit:OnRefresh(function()
        local b = Cfg(); if not b then return end
        bgCol:SetAlpha(b.background == "solid" and 1 or 0.35)
        bdCol:SetAlpha(b.border == "thin" and 1 or 0.35)
    end)

    -- ------------------------------------------------ Bar: text
    c = kit:Column(pages.text)
    c:Section("Name")
    c:Switch("Show name", Get("showName"), Put("showName"))
    c:Input("Custom name", Get("name"), function(t) Set("name", t or ""); kit:Refresh() end)
    c:Hint("Empty = the bar's own name (Main hand, Off hand, Ranged).")
    c:Section("Time")
    c:Switch("Show time", Get("showTime"), Put("showTime"))
    c:Choice("Time", { { "remaining", "Remaining" }, { "elapsed", "Elapsed" }, { "both", "Rem. / total" } }, Get("timeFormat"), Put("timeFormat"))
    c:Choice("Decimals", { { 0, "0" }, { 1, "0.0" }, { 2, "0.00" } }, Get("decimals"), Put("decimals"))
    c:Section("Font")
    c:Font("Font", function() return Cfg().font or "ARIALN" end, Put("font"))
    c:Slider("Font size", Get("fontSize"), function(v) Set("fontSize", math.max(0, math.floor(v))) end, { lo = 0, hi = 32, step = 1, min = 0 })
    c:Hint("0 = automatic (follows the bar height).")
    c:Choice("Outline", { { "NONE", "Shadow" }, { "OUTLINE", "Outline" }, { "THICKOUTLINE", "Thick" } }, Get("outline"), Put("outline"))

    -- ------------------------------------------------ Bar: icon
    c = kit:Column(pages.icon)
    c:Section("Icon")
    c:Switch("Show icon", Get("showIcon"), Put("showIcon"))
    c:Choice("Icon side", { { "LEFT", "Left" }, { "RIGHT", "Right" } }, Get("iconSide"), Put("iconSide"))
    c:Hint("Shows the icon of the equipped weapon.")

    -- ------------------------------------------------ Bar: behaviour
    c = kit:Column(pages.behavior)
    c:Section("Visibility")
    c:Choice("Shown", { { "always", "Always" }, { "combat", "In combat" }, { "active", "Swinging" }, { "hidden", "Off" } }, Get("visibility"), Put("visibility"))
    c:Status(nil, function()
        return ({
            always = "Always on screen (hidden only when the weapon is missing).",
            combat = "Shown in combat and during a swing.",
            active = "Only while the timer runs: hidden as soon as it reaches 0. Ideal for a ranged weapon you rarely use.",
            hidden = "This bar is disabled.",
        })[Cfg().visibility] or ""
    end)
    c:Section("Range")
    c:Switch("Dim when out of range", Get("rangeDim"), Put("rangeDim"))
    c:Hint("Fades the bar and turns its text red while your target is out of reach.")
    c:Section("Auto Shot window")
    c:Switch("Show the \"don't move\" window", Get("castWindow"), Put("castWindow"))
    c:Slider("Window length (s)", Get("castTime"), function(v) Cfg().castTime = math.floor(v * 20 + 0.5) / 20; ns.ApplyAll() end, { lo = 0.3, hi = 1, step = 0.05, min = 0.1, max = 2 })
    c:Color("Window colour", Get("castColor"), function(v) Cfg().castColor = v; ns.ApplyAll() end, true)
    c:Switch("\"Don't move\" text above the bar", Get("castText"), Put("castText"))
    c:Hint("The end of each Auto Shot reload: moving then delays the shot. The zone lights up when you are in it and turns bright red if you move. Meant for the Ranged bar.")
    c:Section("This bar")
    c:ButtonRow("Style", { { "Copy style to all bars", function() ns.CopyStyle(selected) end, false, 180 } })
    local bReset
    bReset = c:ButtonRow("Reset", { { "Reset bar", function()
        local now = GetTime and GetTime() or 0
        if bReset.armed and now - bReset.armed < 4 then bReset.armed = nil; bReset.label:SetText("Reset bar"); ns.Reset(selected)
        else bReset.armed = now; bReset.label:SetText("Click again") end
    end, false, 120 } })
    c:Hint("Reset: click twice within 4 seconds.")

    -- ------------------------------------------------ General
    c = kit:Column(pages.general)
    c:Section("Minimap")
    c:Switch("Minimap button", function() return ns.IsMinimapShown == nil or ns.IsMinimapShown() end,
        function(v) if ns.SetMinimapShown then ns.SetMinimapShown(v) end; kit:Refresh() end)
    c:Hint("With Free Hub, its single button opens every Free addon.")

    local PM = function() return ns.profiles end
    c = kit:ProfilesPage(pages.profiles, { mgr = PM, title = "Free Swing" })
    c:Section("New profile")
    local newBox = c:Input("Name", function() return "" end, function() end)
    local function newName() local t = (newBox:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", ""); return t ~= "" and t or nil end
    c:ButtonRow("Create", {
        { "Empty", function() local n = newName(); if n and PM() then newBox:SetText(""); newBox:ClearFocus(); PM():Set(n); kit:Refresh() end end, false, 90 },
        { "Copy of this one", function() local n = newName(); if n and PM() then newBox:SetText(""); newBox:ClearFocus(); PM():Set(n, PM():Current()); kit:Refresh() end end, true, 150 } })
    c:Hint("Each character remembers its profile. \"Copy of this one\" starts the new profile from the current one.")

    -- footer
    local lock = kit:Button(footer, "Unlock", 120, true, function() ns.SetUnlocked(not ns.IsUnlocked()) end)
    lock:SetPoint("RIGHT", -PAD, 0)
    kit:OnRefresh(function() lock.label:SetText(ns.IsUnlocked() and "Lock" or "Unlock") end)
    local test = kit:Button(footer, "Test", 80, false, function() ns.Test() end)
    test:SetPoint("RIGHT", lock, "LEFT", -8, 0)
end

local function DoBuild() if not kit.frame then Build() end end
kit:RegisterHub("FreeSwing", DoBuild, function(show) if ns.ApplyMinimapVisibility then ns.ApplyMinimapVisibility(show) end end)

ns.ToggleConfig = function()
    if not ns.GetDB() then return end
    kit:Toggle("FreeSwing", DoBuild)
    kit:Refresh()
end

ns.OnChanged = function()
    if kit.frame and kit.frame:IsShown() then kit:Refresh() end
end
