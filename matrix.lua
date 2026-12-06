-- matrix.lua v2 — motion ui pumped, 40+ features
local TS, RS, UIS = game:GetService("TweenService"), game:GetService("RunService"), game:GetService("UserInputService")
local Players, Lighting, Workspace = game:GetService("Players"), game:GetService("Lighting"), game:GetService("Workspace")
local HttpService, CoreGui, Teleport = game:GetService("HttpService"), game:GetService("CoreGui"), game:GetService("TeleportService")
local StarterGui, ReplicatedStorage = game:GetService("StarterGui"), game:GetService("ReplicatedStorage")
local VIM = game:GetService("VirtualInputManager")
local LP, Cam = Players.LocalPlayer, Workspace.CurrentCamera
local Mouse = LP:GetMouse()

if CoreGui:FindFirstChild("MotionMatrix") then CoreGui.MotionMatrix:Destroy() end
local wf, rf, lf, mf, df, isf, isd = writefile, readfile, listfiles, makefolder, delfile, isfile, isfolder
local CFG_DIR = "MotionMatrix/configs"
if mf and isd then if not isd("MotionMatrix") then mf("MotionMatrix") end; if not isd(CFG_DIR) then mf(CFG_DIR) end end

----------------------------------------------------------------
-- palette
----------------------------------------------------------------
local ACCENT = Color3.fromRGB(140, 170, 255)
local ACCENT2= Color3.fromRGB(200, 120, 255)
local ACCENT3= Color3.fromRGB(100, 220, 200)
local BG     = Color3.fromRGB(10, 11, 18)
local PANEL  = Color3.fromRGB(18, 20, 30)
local SOFT   = Color3.fromRGB(28, 32, 46)
local TEXT   = Color3.fromRGB(235, 237, 245)
local DIM    = Color3.fromRGB(145, 150, 170)

local function tw(o, t, p, s, d)
    local tween = TS:Create(o, TweenInfo.new(t, s or Enum.EasingStyle.Quint, d or Enum.EasingDirection.Out), p)
    tween:Play(); return tween
end
local function corner(p, r) local c = Instance.new("UICorner", p); c.CornerRadius = UDim.new(0, r or 8); return c end
local function stroke(p, c, th, tr) local s = Instance.new("UIStroke", p); s.Color = c or ACCENT; s.Thickness = th or 1; s.Transparency = tr or 0; return s end
local function pad(p, v) local u = Instance.new("UIPadding", p); u.PaddingLeft=UDim.new(0,v); u.PaddingRight=UDim.new(0,v); u.PaddingTop=UDim.new(0,v); u.PaddingBottom=UDim.new(0,v) end
local function gradient(p, c1, c2, rot) local gr = Instance.new("UIGradient", p); gr.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2)}; gr.Rotation = rot or 0; return gr end

----------------------------------------------------------------
-- state
----------------------------------------------------------------
local S = {
    -- aim
    aimEnabled=false, aimStick=false, aimType="Camera", aimBone="Head",
    predX=0.165, predY=0.165, smoothX=0.25, smoothY=0.25,
    fovSize=120, fovShow=true, teamCheck=false, aliveCheck=true, visCheck=true,
    silentAim=false, triggerbot=false, triggerDelay=0.05,
    killAura=false, killAuraRange=15,
    -- esp
    espEnabled=false, espBox=true, espName=true, espHealthBar=true, espHealthText=true,
    espDistance=true, espTracer=false, espSkeleton=false, espChams=false, espOutline=false,
    espArrow=false, renderDist=2000, espBoxRotate=false, espFill=false, teamColor=false,
    -- movement
    speedOn=false, walkspeed=50, jumpOn=false, jumpPower=100, infJump=false,
    flyOn=false, flySpeed=60, noclip=false, lowGrav=false, gravityVal=50,
    spider=false, swim=false, spin=false, moonwalk=false,
    -- teleport
    tpMouse=false, tpSaved=nil,
    -- visual
    fullbright=false, noFog=false, freecam=false, fovCam=70, thirdPersonExtend=false,
    skybox="Default", timeOfDay="Day",
    -- player
    hideName=false, invisible=false, godTricks=false, fakeLag=false,
    -- misc
    antiAfk=true, antiKick=false, autoRejoin=false, chatSpamText="", chatSpamOn=false,
    spectating=nil,
}

local saved = {
    walkspeed=16, jumppower=50, gravity=Workspace.Gravity, fov=70,
    hrpSize=Vector3.new(2,2,1), brightness=Lighting.Brightness, clock=Lighting.ClockTime,
    fogEnd=Lighting.FogEnd, ambient=Lighting.Ambient,
}

----------------------------------------------------------------
-- gui root
----------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "MotionMatrix"; gui.IgnoreGuiInset = true; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.ResetOnSpawn = false
local function safeParent()
    if gethui then return gethui() end
    local ok = pcall(function() return CoreGui.Name end)
    if ok then return CoreGui end
    return LP:WaitForChild("PlayerGui")
end
gui.Parent = safeParent()
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)

local blur = Instance.new("BlurEffect", Lighting); blur.Size = 0; blur.Name = "MM_Blur"

-- particle layer (behind window)
local particleLayer = Instance.new("Frame", gui)
particleLayer.Size = UDim2.new(1,0,1,0); particleLayer.BackgroundTransparency = 1; particleLayer.ClipsDescendants = true

local win = Instance.new("Frame", gui)
win.AnchorPoint = Vector2.new(0.5, 0.5); win.Position = UDim2.new(0.5,0,0.5,0); win.Size = UDim2.new(0,0,0,0)
win.BackgroundColor3 = BG; win.BorderSizePixel = 0; win.Active = true; win.Draggable = true
corner(win, 16)
gradient(win, Color3.fromRGB(22,24,36), Color3.fromRGB(10,12,20), 135)
local wStroke = stroke(win, ACCENT, 1, 0.3)

-- animated accent border (color cycle)
task.spawn(function()
    local colors = {ACCENT, ACCENT2, ACCENT3}
    local i = 1
    while win.Parent do
        tw(wStroke, 2, {Color = colors[i]}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        i = i % #colors + 1
        task.wait(2)
    end
end)

local shadow = Instance.new("ImageLabel", win)
shadow.AnchorPoint = Vector2.new(0.5, 0.5); shadow.Size = UDim2.new(1, 80, 1, 80); shadow.Position = UDim2.new(0.5, 0, 0.5, 8)
shadow.BackgroundTransparency = 1; shadow.Image = "rbxassetid://5028857084"
shadow.ImageColor3 = ACCENT; shadow.ImageTransparency = 0.7
shadow.ScaleType = Enum.ScaleType.Slice; shadow.SliceCenter = Rect.new(24,24,276,276); shadow.ZIndex = 0

-- floating particles
task.spawn(function()
    while gui.Parent do
        task.wait(0.5)
        if not win.Parent then return end
        local p = Instance.new("Frame", particleLayer)
        local size = math.random(2,5)
        p.Size = UDim2.new(0,size,0,size)
        p.AnchorPoint = Vector2.new(0.5,0.5)
        p.Position = UDim2.new(math.random(100)/100, 0, 1.1, 0)
        p.BackgroundColor3 = ({ACCENT, ACCENT2, ACCENT3})[math.random(3)]
        p.BackgroundTransparency = 0.3
        p.BorderSizePixel = 0
        corner(p, size)
        tw(p, math.random(6,12), {Position = UDim2.new(p.Position.X.Scale + (math.random()-0.5)*0.2, 0, -0.1, 0), BackgroundTransparency = 1})
        task.delay(12, function() p:Destroy() end)
    end
end)

tw(win, 0.6, {Size = UDim2.new(0, 660, 0, 500)}, Enum.EasingStyle.Back)
tw(blur, 0.6, {Size = 16})

----------------------------------------------------------------
-- header
----------------------------------------------------------------
local header = Instance.new("Frame", win); header.Size = UDim2.new(1,0,0,56); header.BackgroundTransparency = 1

-- animated logo (pulsing + rotating ring)
local logoWrap = Instance.new("Frame", header); logoWrap.Size = UDim2.new(0,24,0,24); logoWrap.Position = UDim2.new(0,18,0.5,-12); logoWrap.BackgroundTransparency = 1
local ring = Instance.new("Frame", logoWrap); ring.Size = UDim2.new(1,0,1,0); ring.BackgroundTransparency = 1
stroke(ring, ACCENT, 2)
corner(ring, 24)
local core = Instance.new("Frame", logoWrap); core.Size = UDim2.new(0,8,0,8); core.AnchorPoint = Vector2.new(0.5,0.5); core.Position = UDim2.new(0.5,0,0.5,0); core.BackgroundColor3 = ACCENT; core.BorderSizePixel = 0; corner(core, 8)
task.spawn(function()
    while logoWrap.Parent do
        tw(core, 1, {Size = UDim2.new(0,14,0,14), BackgroundColor3 = ACCENT2}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut); task.wait(1)
        tw(core, 1, {Size = UDim2.new(0,8,0,8), BackgroundColor3 = ACCENT}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut); task.wait(1)
    end
end)
task.spawn(function()
    while logoWrap.Parent do
        tw(ring, 3, {Rotation = ring.Rotation + 360}, Enum.EasingStyle.Linear); task.wait(3)
    end
end)

local titleTxt = Instance.new("TextLabel", header); titleTxt.BackgroundTransparency = 1; titleTxt.Position = UDim2.new(0,52,0,8); titleTxt.Size = UDim2.new(1,-120,0,18); titleTxt.Text = "MOTION · matrix v2"; titleTxt.TextColor3 = TEXT; titleTxt.Font = Enum.Font.GothamBold; titleTxt.TextSize = 16; titleTxt.TextXAlignment = Enum.TextXAlignment.Left
local subTxt = Instance.new("TextLabel", header); subTxt.BackgroundTransparency = 1; subTxt.Position = UDim2.new(0,52,0,28); subTxt.Size = UDim2.new(1,-120,0,16); subTxt.Text = "40+ features · place "..tostring(game.PlaceId); subTxt.TextColor3 = DIM; subTxt.Font = Enum.Font.Gotham; subTxt.TextSize = 11; subTxt.TextXAlignment = Enum.TextXAlignment.Left

local closeBtn = Instance.new("TextButton", header); closeBtn.Size = UDim2.new(0,28,0,28); closeBtn.Position = UDim2.new(1,-42,0.5,-14); closeBtn.BackgroundColor3 = SOFT; closeBtn.BorderSizePixel = 0; closeBtn.Text = "×"; closeBtn.TextColor3 = TEXT; closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 20; closeBtn.AutoButtonColor = false; corner(closeBtn,8)
closeBtn.MouseEnter:Connect(function() tw(closeBtn, 0.2, {BackgroundColor3 = Color3.fromRGB(220,80,90), Rotation = 90}) end)
closeBtn.MouseLeave:Connect(function() tw(closeBtn, 0.2, {BackgroundColor3 = SOFT, Rotation = 0}) end)
closeBtn.MouseButton1Click:Connect(function()
    tw(win, 0.35, {Size = UDim2.new(0,0,0,0)}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    tw(blur, 0.35, {Size = 0}); task.wait(0.4); gui:Destroy(); blur:Destroy()
end)

local minBtn = Instance.new("TextButton", header); minBtn.Size = UDim2.new(0,28,0,28); minBtn.Position = UDim2.new(1,-78,0.5,-14); minBtn.BackgroundColor3 = SOFT; minBtn.BorderSizePixel = 0; minBtn.Text = "–"; minBtn.TextColor3 = TEXT; minBtn.Font = Enum.Font.GothamBold; minBtn.TextSize = 18; minBtn.AutoButtonColor = false; corner(minBtn,8)
local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then tw(win, 0.4, {Size = UDim2.new(0,220,0,56)}, Enum.EasingStyle.Back); tw(blur, 0.3, {Size = 6})
    else tw(win, 0.5, {Size = UDim2.new(0, 660, 0, 500)}, Enum.EasingStyle.Back); tw(blur, 0.5, {Size = 16}) end
end)

local divider = Instance.new("Frame", win); divider.Size = UDim2.new(1,-40,0,1); divider.Position = UDim2.new(0,20,0,56); divider.BackgroundColor3 = SOFT; divider.BorderSizePixel = 0
gradient(divider, SOFT, ACCENT, 90)

----------------------------------------------------------------
-- nav
----------------------------------------------------------------
local nav = Instance.new("Frame", win); nav.Position = UDim2.new(0,14,0,66); nav.Size = UDim2.new(0,140,1,-80); nav.BackgroundTransparency = 1
local navLayout = Instance.new("UIListLayout", nav); navLayout.Padding = UDim.new(0,4)
local navInd = Instance.new("Frame", nav); navInd.Size = UDim2.new(0,3,0,22); navInd.Position = UDim2.new(0,-14,0,7); navInd.BackgroundColor3 = ACCENT; navInd.BorderSizePixel = 0; navInd.ZIndex = 5; corner(navInd, 3)

local body = Instance.new("Frame", win); body.Position = UDim2.new(0,160,0,66); body.Size = UDim2.new(1,-174,1,-80); body.BackgroundColor3 = PANEL; body.BorderSizePixel = 0; corner(body, 12); stroke(body, SOFT, 1, 0.3)

local function makePage()
    local root = Instance.new("Frame", body); root.Size = UDim2.new(1,0,1,0); root.BackgroundTransparency = 1; root.Visible = false; pad(root, 10)
    local scroll = Instance.new("ScrollingFrame", root); scroll.Size = UDim2.new(1,0,1,0); scroll.BackgroundTransparency = 1; scroll.BorderSizePixel = 0; scroll.ScrollBarThickness = 3; scroll.ScrollBarImageColor3 = ACCENT; scroll.CanvasSize = UDim2.new(0,0,0,0); scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    local lay = Instance.new("UIListLayout", scroll); lay.Padding = UDim.new(0,6)
    return {root=root, scroll=scroll}
end

local tabs = {}; local activeTab
local function selectTab(t)
    if activeTab == t then return end
    if activeTab then
        tw(activeTab.btn, 0.25, {BackgroundTransparency = 1})
        tw(activeTab.lbl, 0.25, {TextColor3 = DIM})
        tw(activeTab.ico, 0.25, {TextColor3 = DIM})
        activeTab.page.root.Visible = false
    end
    activeTab = t
    tw(t.btn, 0.25, {BackgroundTransparency = 0.8, BackgroundColor3 = ACCENT})
    tw(t.lbl, 0.25, {TextColor3 = TEXT})
    tw(t.ico, 0.25, {TextColor3 = TEXT})
    tw(navInd, 0.4, {Position = UDim2.new(0,-14,0, t.btn.AbsolutePosition.Y - nav.AbsolutePosition.Y + 7)}, Enum.EasingStyle.Back)
    t.page.root.Visible = true
    -- content slide in
    local scroll = t.page.scroll
    for _, c in ipairs(scroll:GetChildren()) do
        if c:IsA("GuiObject") then
            local goal = c.Position
            c.Position = goal + UDim2.new(0, 30, 0, 0)
            tw(c, 0.4, {Position = goal}, Enum.EasingStyle.Back)
        end
    end
end

local function ripple(btn)
    local r = Instance.new("Frame", btn); r.AnchorPoint = Vector2.new(0.5,0.5)
    local mp = UIS:GetMouseLocation()
    r.Position = UDim2.new(0, mp.X - btn.AbsolutePosition.X, 0, mp.Y - btn.AbsolutePosition.Y)
    r.Size = UDim2.new(0,0,0,0); r.BackgroundColor3 = Color3.new(1,1,1); r.BackgroundTransparency = 0.55; r.BorderSizePixel = 0; corner(r, 100); r.ZIndex = 10
    tw(r, 0.55, {Size = UDim2.new(0,300,0,300), BackgroundTransparency = 1})
    task.delay(0.6, function() r:Destroy() end)
end

local function makeTab(icon, name)
    local btn = Instance.new("TextButton", nav); btn.Size = UDim2.new(1,0,0,36); btn.BackgroundColor3 = ACCENT; btn.BackgroundTransparency = 1; btn.BorderSizePixel = 0; btn.Text = ""; btn.AutoButtonColor = false; btn.ClipsDescendants = true; corner(btn,8)
    local ico = Instance.new("TextLabel", btn); ico.BackgroundTransparency = 1; ico.Position = UDim2.new(0,10,0,0); ico.Size = UDim2.new(0,22,1,0); ico.Text = icon; ico.TextColor3 = DIM; ico.Font = Enum.Font.GothamBold; ico.TextSize = 14
    local lbl = Instance.new("TextLabel", btn); lbl.BackgroundTransparency = 1; lbl.Position = UDim2.new(0,36,0,0); lbl.Size = UDim2.new(1,-40,1,0); lbl.Text = name; lbl.TextColor3 = DIM; lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left
    local page = makePage()
    local t = {btn=btn, lbl=lbl, ico=ico, page=page}
    tabs[#tabs+1] = t
    btn.MouseEnter:Connect(function() if activeTab ~= t then tw(lbl, 0.2, {TextColor3 = TEXT}); tw(ico, 0.2, {TextColor3 = ACCENT}) end end)
    btn.MouseLeave:Connect(function() if activeTab ~= t then tw(lbl, 0.2, {TextColor3 = DIM}); tw(ico, 0.2, {TextColor3 = DIM}) end end)
    btn.MouseButton1Click:Connect(function() ripple(btn); selectTab(t) end)
    return t
end

----------------------------------------------------------------
-- widgets
----------------------------------------------------------------
local function section(parent, text)
    local s = Instance.new("TextLabel", parent); s.Size = UDim2.new(1,-4,0,22); s.BackgroundTransparency = 1; s.Text = "◆  "..text:upper(); s.TextColor3 = ACCENT; s.Font = Enum.Font.GothamBold; s.TextSize = 10; s.TextXAlignment = Enum.TextXAlignment.Left
end

local function toggle(parent, text, default, cb)
    local f = Instance.new("TextButton", parent); f.Size = UDim2.new(1,-4,0,34); f.BackgroundColor3 = SOFT; f.BorderSizePixel = 0; f.AutoButtonColor = false; f.Text = ""; f.ClipsDescendants = true; corner(f,8)
    local str = stroke(f, Color3.fromRGB(45,50,70), 1, 0.4)
    local lbl = Instance.new("TextLabel", f); lbl.BackgroundTransparency = 1; lbl.Position = UDim2.new(0,14,0,0); lbl.Size = UDim2.new(1,-60,1,0); lbl.Text = text; lbl.TextColor3 = TEXT; lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left
    local track = Instance.new("Frame", f); track.Size = UDim2.new(0,32,0,16); track.Position = UDim2.new(1,-44,0.5,-8); track.BackgroundColor3 = Color3.fromRGB(45,48,62); track.BorderSizePixel = 0; corner(track, 16)
    local knob = Instance.new("Frame", track); knob.Size = UDim2.new(0,12,0,12); knob.Position = UDim2.new(0,2,0.5,-6); knob.BackgroundColor3 = Color3.fromRGB(200,200,215); knob.BorderSizePixel = 0; corner(knob, 14)
    local state = default or false
    local function render()
        if state then
            tw(track, 0.3, {BackgroundColor3 = ACCENT}); tw(knob, 0.35, {Position = UDim2.new(1,-14,0.5,-6), BackgroundColor3 = Color3.new(1,1,1)}, Enum.EasingStyle.Back); tw(str, 0.25, {Color = ACCENT, Transparency = 0.2})
        else
            tw(track, 0.3, {BackgroundColor3 = Color3.fromRGB(45,48,62)}); tw(knob, 0.35, {Position = UDim2.new(0,2,0.5,-6), BackgroundColor3 = Color3.fromRGB(200,200,215)}, Enum.EasingStyle.Back); tw(str, 0.25, {Color = Color3.fromRGB(45,50,70), Transparency = 0.4})
        end
    end
    render()
    f.MouseEnter:Connect(function() tw(f, 0.2, {BackgroundColor3 = Color3.fromRGB(36,40,56)}) end)
    f.MouseLeave:Connect(function() tw(f, 0.2, {BackgroundColor3 = SOFT}) end)
    f.MouseButton1Click:Connect(function() state = not state; ripple(f); render(); cb(state) end)
end

local function slider(parent, text, min, max, default, step, cb)
    step = step or 1
    local f = Instance.new("Frame", parent); f.Size = UDim2.new(1,-4,0,52); f.BackgroundColor3 = SOFT; f.BorderSizePixel = 0; corner(f,8); pad(f, 12)
    local lbl = Instance.new("TextLabel", f); lbl.BackgroundTransparency = 1; lbl.Size = UDim2.new(1,-50,0,16); lbl.Text = text; lbl.TextColor3 = TEXT; lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left
    local val = Instance.new("TextLabel", f); val.BackgroundTransparency = 1; val.Position = UDim2.new(1,-50,0,0); val.Size = UDim2.new(0,46,0,16); val.Text = tostring(default); val.TextColor3 = ACCENT; val.Font = Enum.Font.GothamBold; val.TextSize = 12; val.TextXAlignment = Enum.TextXAlignment.Right
    local bar = Instance.new("Frame", f); bar.Size = UDim2.new(1,0,0,4); bar.Position = UDim2.new(0,0,1,-10); bar.BackgroundColor3 = Color3.fromRGB(45,48,62); bar.BorderSizePixel = 0; corner(bar, 4)
    local fill = Instance.new("Frame", bar); fill.Size = UDim2.new((default-min)/(max-min),0,1,0); fill.BackgroundColor3 = ACCENT; fill.BorderSizePixel = 0; corner(fill,4)
    gradient(fill, ACCENT, ACCENT2, 0)
    local knob = Instance.new("Frame", bar); knob.AnchorPoint = Vector2.new(0.5,0.5); knob.Position = UDim2.new((default-min)/(max-min),0,0.5,0); knob.Size = UDim2.new(0,12,0,12); knob.BackgroundColor3 = Color3.new(1,1,1); knob.BorderSizePixel = 0; corner(knob,12); stroke(knob, ACCENT, 2)
    local dragging = false
    local function set(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
        local raw = min + (max-min)*rel
        local v = math.floor(raw/step + 0.5)*step
        if step < 1 then v = tonumber(string.format("%.3f", v)) end
        fill.Size = UDim2.new(rel,0,1,0); knob.Position = UDim2.new(rel,0,0.5,0); val.Text = tostring(v); cb(v)
    end
    bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; tw(knob, 0.2, {Size = UDim2.new(0,18,0,18)}, Enum.EasingStyle.Back); tw(bar, 0.2, {Size = UDim2.new(1,0,0,6)}); set(i.Position.X) end end)
    UIS.InputChanged:Connect(function(i) if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then set(i.Position.X) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 and dragging then dragging = false; tw(knob, 0.2, {Size = UDim2.new(0,12,0,12)}, Enum.EasingStyle.Back); tw(bar, 0.2, {Size = UDim2.new(1,0,0,4)}) end end)
end

local function dropdown(parent, text, options, default, cb)
    local f = Instance.new("Frame", parent); f.Size = UDim2.new(1,-4,0,34); f.BackgroundColor3 = SOFT; f.BorderSizePixel = 0; corner(f,8); f.ClipsDescendants = true
    local hd = Instance.new("TextButton", f); hd.BackgroundTransparency = 1; hd.Size = UDim2.new(1,0,0,34); hd.Text = ""; hd.AutoButtonColor = false
    local lbl = Instance.new("TextLabel", hd); lbl.BackgroundTransparency = 1; lbl.Position = UDim2.new(0,12,0,0); lbl.Size = UDim2.new(0.5,-12,1,0); lbl.Text = text; lbl.TextColor3 = TEXT; lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left
    local sel = Instance.new("TextLabel", hd); sel.BackgroundTransparency = 1; sel.Position = UDim2.new(0.5,0,0,0); sel.Size = UDim2.new(0.5,-30,1,0); sel.Text = default; sel.TextColor3 = ACCENT; sel.Font = Enum.Font.GothamBold; sel.TextSize = 12; sel.TextXAlignment = Enum.TextXAlignment.Right
    local arrow = Instance.new("TextLabel", hd); arrow.BackgroundTransparency = 1; arrow.Position = UDim2.new(1,-24,0,0); arrow.Size = UDim2.new(0,20,1,0); arrow.Text = "▾"; arrow.TextColor3 = DIM; arrow.Font = Enum.Font.GothamBold; arrow.TextSize = 12
    local list = Instance.new("Frame", f); list.Position = UDim2.new(0,0,0,34); list.Size = UDim2.new(1,0,0, #options*26 + 4); list.BackgroundTransparency = 1
    local ll = Instance.new("UIListLayout", list); ll.Padding = UDim.new(0,2)
    for _, opt in ipairs(options) do
        local o = Instance.new("TextButton", list); o.Size = UDim2.new(1,-8,0,24); o.Position = UDim2.new(0,4,0,0); o.BackgroundColor3 = BG; o.BorderSizePixel = 0; o.Text = opt; o.TextColor3 = TEXT; o.Font = Enum.Font.Gotham; o.TextSize = 11; corner(o,6)
        o.MouseEnter:Connect(function() tw(o, 0.15, {BackgroundColor3 = ACCENT}) end)
        o.MouseLeave:Connect(function() tw(o, 0.15, {BackgroundColor3 = BG}) end)
        o.MouseButton1Click:Connect(function() sel.Text = opt; cb(opt); hd.MouseButton1Click:Fire() end)
    end
    local open = false
    hd.MouseButton1Click:Connect(function()
        open = not open
        if open then tw(f, 0.35, {Size = UDim2.new(1,-4,0, 38 + #options*26)}, Enum.EasingStyle.Back); tw(arrow, 0.35, {Rotation = 180})
        else tw(f, 0.35, {Size = UDim2.new(1,-4,0,34)}, Enum.EasingStyle.Back); tw(arrow, 0.35, {Rotation = 0}) end
    end)
end

local function button(parent, text, cb)
    local b = Instance.new("TextButton", parent); b.Size = UDim2.new(1,-4,0,32); b.BackgroundColor3 = ACCENT; b.BorderSizePixel = 0; b.AutoButtonColor = false; b.Text = text; b.TextColor3 = Color3.new(1,1,1); b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.ClipsDescendants = true; corner(b,8)
    gradient(b, ACCENT, ACCENT2, 0)
    b.MouseEnter:Connect(function() tw(b, 0.2, {Size = UDim2.new(1,-2,0,34)}, Enum.EasingStyle.Back) end)
    b.MouseLeave:Connect(function() tw(b, 0.2, {Size = UDim2.new(1,-4,0,32)}, Enum.EasingStyle.Back) end)
    b.MouseButton1Click:Connect(function() ripple(b); cb() end)
end

local function textbox(parent, text, default, cb)
    local f = Instance.new("Frame", parent); f.Size = UDim2.new(1,-4,0,34); f.BackgroundColor3 = SOFT; f.BorderSizePixel = 0; corner(f,8)
    local lbl = Instance.new("TextLabel", f); lbl.BackgroundTransparency = 1; lbl.Position = UDim2.new(0,12,0,0); lbl.Size = UDim2.new(0.4,-12,1,0); lbl.Text = text; lbl.TextColor3 = TEXT; lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left
    local tb = Instance.new("TextBox", f); tb.BackgroundColor3 = BG; tb.BorderSizePixel = 0; tb.Position = UDim2.new(0.4,0,0.5,-11); tb.Size = UDim2.new(0.6,-12,0,22); tb.Text = default or ""; tb.PlaceholderText = "..."; tb.TextColor3 = TEXT; tb.Font = Enum.Font.Gotham; tb.TextSize = 11; tb.ClearTextOnFocus = false; corner(tb,6); pad(tb, 6)
    tb.FocusLost:Connect(function() cb(tb.Text) end)
    return tb
end

----------------------------------------------------------------
-- notifications
----------------------------------------------------------------
local notifBox = Instance.new("Frame", gui); notifBox.AnchorPoint = Vector2.new(1,1); notifBox.Position = UDim2.new(1,-20,1,-20); notifBox.Size = UDim2.new(0,300,1,-40); notifBox.BackgroundTransparency = 1
local nl = Instance.new("UIListLayout", notifBox); nl.VerticalAlignment = Enum.VerticalAlignment.Bottom; nl.Padding = UDim.new(0,8)
local function notify(t, b)
    local n = Instance.new("Frame", notifBox); n.Size = UDim2.new(0,0,0,56); n.BackgroundColor3 = PANEL; n.BorderSizePixel = 0; corner(n,10); stroke(n, ACCENT, 1, 0.2)
    local bar = Instance.new("Frame", n); bar.Size = UDim2.new(0,3,1,-10); bar.Position = UDim2.new(0,6,0,5); bar.BackgroundColor3 = ACCENT; bar.BorderSizePixel = 0; corner(bar,3)
    gradient(bar, ACCENT, ACCENT2, 90)
    local tl = Instance.new("TextLabel", n); tl.BackgroundTransparency = 1; tl.Position = UDim2.new(0,18,0,8); tl.Size = UDim2.new(1,-24,0,18); tl.Text = t; tl.TextColor3 = TEXT; tl.Font = Enum.Font.GothamBold; tl.TextSize = 12; tl.TextXAlignment = Enum.TextXAlignment.Left
    local bl = Instance.new("TextLabel", n); bl.BackgroundTransparency = 1; bl.Position = UDim2.new(0,18,0,26); bl.Size = UDim2.new(1,-24,0,22); bl.Text = b; bl.TextColor3 = DIM; bl.Font = Enum.Font.Gotham; bl.TextSize = 11; bl.TextXAlignment = Enum.TextXAlignment.Left; bl.TextWrapped = true
    tw(n, 0.45, {Size = UDim2.new(1,0,0,56)}, Enum.EasingStyle.Back)
    task.delay(3, function() tw(n, 0.3, {Size = UDim2.new(0,0,0,56)}, Enum.EasingStyle.Back, Enum.EasingDirection.In); task.wait(0.35); n:Destroy() end)
end

----------------------------------------------------------------
-- TABS + FEATURES
----------------------------------------------------------------
local tAim   = makeTab("◉", "Aimbot")
local tESP   = makeTab("◈", "Visuals")
local tMove  = makeTab("→", "Movement")
local tTP    = makeTab("⇆", "Teleport")
local tWorld = makeTab("☁", "World")
local tPlay  = makeTab("◐", "Player")
local tMisc  = makeTab("≡", "Misc")
local tCfg   = makeTab("≣", "Configs")

-- AIMBOT
section(tAim.page.scroll, "Aimbot")
toggle(tAim.page.scroll, "1. Aimbot enabled", false, function(v) S.aimEnabled = v end)
toggle(tAim.page.scroll, "2. Sticky lock", false, function(v) S.aimStick = v end)
toggle(tAim.page.scroll, "3. Silent aim", false, function(v) S.silentAim = v end)
toggle(tAim.page.scroll, "4. Triggerbot", false, function(v) S.triggerbot = v end)
toggle(tAim.page.scroll, "5. Kill aura", false, function(v) S.killAura = v end)
slider(tAim.page.scroll, "Kill aura range", 5, 50, 15, 1, function(v) S.killAuraRange = v end)
dropdown(tAim.page.scroll, "Aim type", {"Camera","Mouse"}, "Camera", function(v) S.aimType = v end)
dropdown(tAim.page.scroll, "Target bone", {"Head","Torso","Root","Closest"}, "Head", function(v) S.aimBone = v end)
slider(tAim.page.scroll, "FOV size", 20, 500, 120, 1, function(v) S.fovSize = v end)
toggle(tAim.page.scroll, "Show FOV circle", true, function(v) S.fovShow = v end)
section(tAim.page.scroll, "Prediction")
slider(tAim.page.scroll, "Prediction X", 0, 1, 0.165, 0.005, function(v) S.predX = v end)
slider(tAim.page.scroll, "Prediction Y", 0, 1, 0.165, 0.005, function(v) S.predY = v end)
section(tAim.page.scroll, "Smoothness")
slider(tAim.page.scroll, "Smooth X %", 1, 100, 25, 1, function(v) S.smoothX = v/100 end)
slider(tAim.page.scroll, "Smooth Y %", 1, 100, 25, 1, function(v) S.smoothY = v/100 end)
section(tAim.page.scroll, "Filters")
toggle(tAim.page.scroll, "Team check", false, function(v) S.teamCheck = v end)
toggle(tAim.page.scroll, "Alive check", true, function(v) S.aliveCheck = v end)
toggle(tAim.page.scroll, "Visibility check", true, function(v) S.visCheck = v end)

-- VISUALS
section(tESP.page.scroll, "Player ESP")
toggle(tESP.page.scroll, "6. ESP enabled", false, function(v) S.espEnabled = v end)
toggle(tESP.page.scroll, "7. Box", true, function(v) S.espBox = v end)
toggle(tESP.page.scroll, "8. Name", true, function(v) S.espName = v end)
toggle(tESP.page.scroll, "9. Health bar", true, function(v) S.espHealthBar = v end)
toggle(tESP.page.scroll, "10. Health text", true, function(v) S.espHealthText = v end)
toggle(tESP.page.scroll, "11. Distance", true, function(v) S.espDistance = v end)
toggle(tESP.page.scroll, "12. Tracer", false, function(v) S.espTracer = v end)
toggle(tESP.page.scroll, "13. Skeleton", false, function(v) S.espSkeleton = v end)
toggle(tESP.page.scroll, "14. Chams", false, function(v) S.espChams = v end)
toggle(tESP.page.scroll, "15. Off-screen arrow", false, function(v) S.espArrow = v end)
toggle(tESP.page.scroll, "16. Box fill", false, function(v) S.espFill = v end)
toggle(tESP.page.scroll, "17. Box rotate", false, function(v) S.espBoxRotate = v end)
toggle(tESP.page.scroll, "18. Team color", false, function(v) S.teamColor = v end)
slider(tESP.page.scroll, "Render distance", 100, 5000, 2000, 50, function(v) S.renderDist = v end)

-- MOVEMENT
section(tMove.page.scroll, "Movement")
toggle(tMove.page.scroll, "19. Walkspeed", false, function(v) S.speedOn = v end)
slider(tMove.page.scroll, "Walkspeed value", 16, 500, 50, 1, function(v) S.walkspeed = v end)
toggle(tMove.page.scroll, "20. Jump boost", false, function(v) S.jumpOn = v end)
slider(tMove.page.scroll, "Jump value", 50, 500, 100, 1, function(v) S.jumpPower = v end)
toggle(tMove.page.scroll, "21. Infinite jump", false, function(v) S.infJump = v end)
toggle(tMove.page.scroll, "22. Fly (WASD+Space/Ctrl)", false, function(v) S.flyOn = v end)
slider(tMove.page.scroll, "Fly speed", 10, 500, 60, 1, function(v) S.flySpeed = v end)
toggle(tMove.page.scroll, "23. Noclip", false, function(v) S.noclip = v end)
toggle(tMove.page.scroll, "24. Low gravity", false, function(v) S.lowGrav = v; Workspace.Gravity = v and S.gravityVal or saved.gravity end)
slider(tMove.page.scroll, "Gravity", 10, 196, 50, 1, function(v) S.gravityVal = v; if S.lowGrav then Workspace.Gravity = v end end)
toggle(tMove.page.scroll, "25. Spider (wall climb)", false, function(v) S.spider = v end)
toggle(tMove.page.scroll, "26. Swim in air", false, function(v) S.swim = v end)
toggle(tMove.page.scroll, "27. Spin", false, function(v) S.spin = v end)

-- TELEPORT
section(tTP.page.scroll, "Teleport")
button(tTP.page.scroll, "28. Teleport to mouse (click)", function()
    local mp = Mouse.Hit
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.CFrame = mp + Vector3.new(0,3,0); notify("TP", "to mouse") end
end)
button(tTP.page.scroll, "29. Save position", function()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp then S.tpSaved = hrp.CFrame; notify("Saved", "position stored") end
end)
button(tTP.page.scroll, "30. Load position", function()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if hrp and S.tpSaved then hrp.CFrame = S.tpSaved; notify("TP", "to saved") end
end)
section(tTP.page.scroll, "To Player")
local tpTarget = ""
textbox(tTP.page.scroll, "Player name", "", function(v) tpTarget = v end)
button(tTP.page.scroll, "31. Teleport to player", function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():find(tpTarget:lower()) and p.Character then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            local thrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp and thrp then hrp.CFrame = thrp.CFrame + Vector3.new(0,3,0); notify("TP", "to "..p.Name); return end
        end
    end
    notify("TP", "not found")
end)
button(tTP.page.scroll, "32. Spectate player", function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():find(tpTarget:lower()) and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hum then Cam.CameraSubject = hum; S.spectating = p; notify("Spectate", p.Name); return end
        end
    end
end)
button(tTP.page.scroll, "33. Stop spectate", function()
    local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if h then Cam.CameraSubject = h; S.spectating = nil; notify("Spectate", "stopped") end
end)

-- WORLD
section(tWorld.page.scroll, "Environment")
toggle(tWorld.page.scroll, "34. Fullbright", false, function(v)
    S.fullbright = v
    if v then Lighting.Brightness=2; Lighting.ClockTime=14; Lighting.GlobalShadows=false; Lighting.Ambient=Color3.new(1,1,1)
    else Lighting.Brightness=saved.brightness; Lighting.ClockTime=saved.clock; Lighting.GlobalShadows=true; Lighting.Ambient=saved.ambient end
end)
toggle(tWorld.page.scroll, "35. No fog", false, function(v)
    S.noFog = v; Lighting.FogEnd = v and 1e9 or saved.fogEnd
end)
dropdown(tWorld.page.scroll, "36. Time of day", {"Day","Noon","Sunset","Night","Midnight"}, "Day", function(v)
    S.timeOfDay = v
    local m = {Day=8, Noon=12, Sunset=18, Night=20, Midnight=0}
    Lighting.ClockTime = m[v] or 12
end)
dropdown(tWorld.page.scroll, "37. Skybox", {"Default","Night","Sunset","Space","Vaporwave","Clear"}, "Default", function(v)
    S.skybox = v
    for _, c in ipairs(Lighting:GetChildren()) do if c:IsA("Sky") and c.Name == "MM_Sky" then c:Destroy() end end
    if v == "Default" then return end
    local assets = {
        Night = {"rbxassetid://159454299","rbxassetid://159454298","rbxassetid://159454296","rbxassetid://159454293","rbxassetid://159454300","rbxassetid://159454288"},
        Sunset = {"rbxassetid://271042516","rbxassetid://271077243","rbxassetid://271077958","rbxassetid://271078086","rbxassetid://271042556","rbxassetid://271077958"},
        Space = {"rbxassetid://159454299","rbxassetid://159454298","rbxassetid://159454296","rbxassetid://159454293","rbxassetid://159454300","rbxassetid://159454288"},
        Vaporwave = {"rbxassetid://7018220905","rbxassetid://7018220905","rbxassetid://7018220905","rbxassetid://7018220905","rbxassetid://7018220905","rbxassetid://7018220905"},
        Clear = {"rbxassetid://158377111","rbxassetid://158377109","rbxassetid://158377107","rbxassetid://158377104","rbxassetid://158377108","rbxassetid://158377108"},
    }
    local a = assets[v]; if not a then return end
    local sk = Instance.new("Sky"); sk.Name = "MM_Sky"
    sk.SkyboxUp,sk.SkyboxDn,sk.SkyboxLf,sk.SkyboxRt,sk.SkyboxFt,sk.SkyboxBk = a[1],a[2],a[3],a[4],a[5],a[6]
    sk.Parent = Lighting
end)
toggle(tWorld.page.scroll, "38. Freecam (F to toggle)", false, function(v) S.freecam = v end)
slider(tWorld.page.scroll, "39. Camera FOV", 20, 120, 70, 1, function(v) S.fovCam = v; Cam.FieldOfView = v end)
toggle(tWorld.page.scroll, "40. Third-person extend", false, function(v)
    S.thirdPersonExtend = v
    LP.CameraMinZoomDistance = v and 0.5 or 0.5
    LP.CameraMaxZoomDistance = v and 400 or 128
end)

-- PLAYER
section(tPlay.page.scroll, "Local Player")
button(tPlay.page.scroll, "41. Reset character", function() local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"); if h then h.Health = 0 end end)
button(tPlay.page.scroll, "42. Refresh character", function() LP.Character:MakeJoints() end)
toggle(tPlay.page.scroll, "43. Hide own name", false, function(v)
    S.hideName = v
    local c = LP.Character; if not c then return end
    local hum = c:FindFirstChildOfClass("Humanoid"); if hum then hum.DisplayDistanceType = v and Enum.HumanoidDisplayDistanceType.None or Enum.HumanoidDisplayDistanceType.Viewer end
end)
toggle(tPlay.page.scroll, "44. Invisible body", false, function(v)
    S.invisible = v
    local c = LP.Character; if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.Transparency = v and 1 or 0 end
    end
end)
toggle(tPlay.page.scroll, "45. Headless", false, function(v)
    local c = LP.Character; if not c then return end
    local head = c:FindFirstChild("Head"); if head then head.Transparency = v and 1 or 0; local f = head:FindFirstChildOfClass("Decal"); if f then f.Transparency = v and 1 or 0 end end
end)
toggle(tPlay.page.scroll, "46. Anti AFK", true, function(v) S.antiAfk = v end)

-- MISC
section(tMisc.page.scroll, "Session")
button(tMisc.page.scroll, "47. Rejoin server", function() Teleport:Teleport(game.PlaceId, LP) end)
button(tMisc.page.scroll, "48. Server hop", function()
    local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if not ok then return notify("Hop", "failed") end
    local list = {}
    for id, playing in body:gmatch('"id":"([%w%-]+)".-"playing":(%d+)') do if tonumber(playing) < 20 then list[#list+1] = id end end
    if #list > 0 then Teleport:TeleportToPlaceInstance(game.PlaceId, list[math.random(#list)], LP) else notify("Hop", "no server") end
end)
button(tMisc.page.scroll, "49. Copy join link", function() setclipboard = setclipboard or toclipboard; if setclipboard then pcall(setclipboard, "roblox://placeId="..game.PlaceId); notify("Clipboard", "copied") end end)
section(tMisc.page.scroll, "Chat")
textbox(tMisc.page.scroll, "Spam text", "", function(v) S.chatSpamText = v end)
toggle(tMisc.page.scroll, "50. Chat spam", false, function(v) S.chatSpamOn = v end)
section(tMisc.page.scroll, "UI")
button(tMisc.page.scroll, "51. Destroy UI", function() closeBtn.MouseButton1Click:Fire() end)

-- CONFIGS
section(tCfg.page.scroll, "Config")
local cfgName = "default"
local nameBox = textbox(tCfg.page.scroll, "Name", "default", function(v) cfgName = v end)
local listFrame = Instance.new("Frame", tCfg.page.scroll); listFrame.Size = UDim2.new(1,-4,0,100); listFrame.BackgroundColor3 = SOFT; listFrame.BorderSizePixel = 0; corner(listFrame,8); pad(listFrame,6)
local listScroll = Instance.new("ScrollingFrame", listFrame); listScroll.Size = UDim2.new(1,0,1,0); listScroll.BackgroundTransparency = 1; listScroll.BorderSizePixel = 0; listScroll.ScrollBarThickness = 2; listScroll.ScrollBarImageColor3 = ACCENT; listScroll.CanvasSize = UDim2.new(0,0,0,0); listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
local lll = Instance.new("UIListLayout", listScroll); lll.Padding = UDim.new(0,2)
local selectedCfg = nil
local function refreshList()
    for _, c in ipairs(listScroll:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
    if not lf or not isd or not isd(CFG_DIR) then return end
    for _, path in ipairs(lf(CFG_DIR)) do
        local name = path:match("([^/\\]+)%.json$"); if not name then continue end
        local b = Instance.new("TextButton", listScroll); b.Size = UDim2.new(1,-4,0,22); b.BackgroundColor3 = BG; b.BorderSizePixel = 0; b.Text = "  "..name; b.TextColor3 = TEXT; b.Font = Enum.Font.Gotham; b.TextSize = 11; b.TextXAlignment = Enum.TextXAlignment.Left; corner(b,4); b.AutoButtonColor = false
        b.MouseButton1Click:Connect(function() selectedCfg = name; nameBox.Text = name; cfgName = name end)
    end
end
refreshList()
button(tCfg.page.scroll, "Save", function() if wf then wf(CFG_DIR.."/"..cfgName..".json", HttpService:JSONEncode(S)); refreshList(); notify("Saved", cfgName) end end)
button(tCfg.page.scroll, "Load", function()
    if rf and isf then local f = CFG_DIR.."/"..(selectedCfg or cfgName)..".json"; if isf(f) then local ok, d = pcall(function() return HttpService:JSONDecode(rf(f)) end); if ok then for k,v in pairs(d) do S[k] = v end; notify("Loaded", selectedCfg or cfgName) end end end
end)
button(tCfg.page.scroll, "Delete", function() if df and isf then local f = CFG_DIR.."/"..(selectedCfg or cfgName)..".json"; if isf(f) then df(f); refreshList(); notify("Deleted", "") end end end)

selectTab(tAim)

----------------------------------------------------------------
-- LOGIC — aimbot/esp/movement/etc
----------------------------------------------------------------
local fovDrawing = Drawing.new("Circle"); fovDrawing.Thickness = 1; fovDrawing.NumSides = 64; fovDrawing.Color = ACCENT; fovDrawing.Filled = false; fovDrawing.Visible = false

local function getBone(c, which)
    local r15 = {Head="Head", Torso="UpperTorso", Root="HumanoidRootPart"}
    local r6  = {Head="Head", Torso="Torso",      Root="HumanoidRootPart"}
    if c:FindFirstChild("UpperTorso") then return c:FindFirstChild(r15[which] or "Head") end
    return c:FindFirstChild(r6[which] or "Head")
end

local function closestBone(c)
    local best, d = nil, math.huge
    for _, p in ipairs(c:GetChildren()) do
        if p:IsA("BasePart") then
            local v, on = Cam:WorldToViewportPoint(p.Position)
            if on then
                local m = UIS:GetMouseLocation()
                local dist = (Vector2.new(v.X, v.Y) - m).Magnitude
                if dist < d then d = dist; best = p end
            end
        end
    end
    return best
end

local function visible(part)
    if not S.visCheck then return true end
    local ray = Ray.new(Cam.CFrame.Position, (part.Position - Cam.CFrame.Position))
    local hit = Workspace:FindPartOnRayWithIgnoreList(ray, {LP.Character, Cam}, false, true)
    return not hit or hit:IsDescendantOf(part.Parent)
end

local function nearestTarget()
    local best, dist = nil, S.fovSize
    local mp = UIS:GetMouseLocation()
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP then continue end
        if S.teamCheck and LP.Team and p.Team == LP.Team then continue end
        local c = p.Character; if not c then continue end
        local hum = c:FindFirstChildOfClass("Humanoid")
        if S.aliveCheck and (not hum or hum.Health <= 0) then continue end
        local bone = S.aimBone == "Closest" and closestBone(c) or getBone(c, S.aimBone)
        if not bone then continue end
        if not visible(bone) then continue end
        local pos, on = Cam:WorldToViewportPoint(bone.Position)
        if not on then continue end
        local d = (Vector2.new(pos.X, pos.Y) - mp).Magnitude
        if d < dist then dist = d; best = {part = bone, player = p} end
    end
    return best
end

local stickyLock
RS.RenderStepped:Connect(function()
    fovDrawing.Visible = S.fovShow and S.aimEnabled
    if fovDrawing.Visible then fovDrawing.Radius = S.fovSize; fovDrawing.Position = UIS:GetMouseLocation() end
    if not S.aimEnabled then stickyLock = nil; return end
    if not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then stickyLock = nil; return end
    local tgt
    if S.aimStick and stickyLock and stickyLock.player.Character and stickyLock.player.Character:FindFirstChild(stickyLock.part.Name) then
        tgt = {part = stickyLock.player.Character[stickyLock.part.Name], player = stickyLock.player}
    else tgt = nearestTarget(); stickyLock = tgt end
    if not tgt then return end
    local vel = Vector3.new()
    local hrp = tgt.player.Character and tgt.player.Character:FindFirstChild("HumanoidRootPart")
    if hrp then vel = hrp.AssemblyLinearVelocity or Vector3.new() end
    local predicted = tgt.part.Position + Vector3.new(vel.X * S.predX, vel.Y * S.predY, vel.Z * S.predX)
    if S.aimType == "Camera" then
        Cam.CFrame = Cam.CFrame:Lerp(CFrame.new(Cam.CFrame.Position, predicted), S.smoothX)
    else
        local p = Cam:WorldToViewportPoint(predicted); local cur = UIS:GetMouseLocation()
        pcall(function() (mousemoverel or (getgenv and getgenv().mousemoverel) or function() end)((p.X - cur.X) * S.smoothX, (p.Y - cur.Y) * S.smoothY) end)
    end
end)

-- triggerbot
local triggerCd = 0
RS.Heartbeat:Connect(function()
    if not S.triggerbot then return end
    if tick() - triggerCd < S.triggerDelay then return end
    local ray = Ray.new(Cam.CFrame.Position, Cam.CFrame.LookVector * 500)
    local hit = Workspace:FindPartOnRayWithIgnoreList(ray, {LP.Character}, false, true)
    if hit then
        local p = Players:GetPlayerFromCharacter(hit.Parent) or Players:GetPlayerFromCharacter(hit.Parent.Parent)
        if p and p ~= LP then
            triggerCd = tick()
            pcall(function()
                VIM:SendMouseButtonEvent(0, 0, 0, true, game, 0)
                task.wait(0.05)
                VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            end)
        end
    end
end)

-- kill aura (touch-based damage attempt via remotes — generic)
RS.Heartbeat:Connect(function()
    if not S.killAura then return end
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local thrp = p.Character:FindFirstChild("HumanoidRootPart")
            if thrp and (thrp.Position - hrp.Position).Magnitude <= S.killAuraRange then
                -- fire any FireServer remote named like damage/hit (game-specific)
                for _, r in ipairs(ReplicatedStorage:GetDescendants()) do
                    if r:IsA("RemoteEvent") and (r.Name:lower():find("hit") or r.Name:lower():find("damage")) then
                        pcall(function() r:FireServer(p.Character) end); break
                    end
                end
            end
        end
    end
end)

-- ESP
local espStore = {}
local SKEL_R15 = {{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}}

Players.PlayerRemoving:Connect(function(p)
    local e = espStore[p]; if not e then return end
    for _, d in pairs(e) do if type(d) == "table" then for _, dd in pairs(d) do pcall(function() dd:Remove() end) end elseif d.Remove then pcall(function() d:Remove() end) end end
    espStore[p] = nil
end)

local function ensureEsp(p)
    if espStore[p] then return espStore[p] end
    local e = {box=Drawing.new("Square"), name=Drawing.new("Text"), dist=Drawing.new("Text"), hp=Drawing.new("Square"), hpText=Drawing.new("Text"), tracer=Drawing.new("Line"), arrow=Drawing.new("Triangle"), skel={}}
    e.box.Thickness=1; e.box.Filled=false
    e.name.Size=13; e.name.Center=true; e.name.Outline=true
    e.dist.Size=11; e.dist.Center=true; e.dist.Outline=true
    e.hp.Thickness=1; e.hp.Filled=true
    e.hpText.Size=10; e.hpText.Center=true; e.hpText.Outline=true
    e.tracer.Thickness=1
    e.arrow.Thickness=1; e.arrow.Filled=true
    for i=1,#SKEL_R15 do e.skel[i] = Drawing.new("Line"); e.skel[i].Thickness=1 end
    espStore[p] = e; return e
end

local function chamsFor(p, on)
    local c = p.Character; if not c then return end
    local h = c:FindFirstChild("MM_Chams")
    if on then
        if not h then h = Instance.new("Highlight", c); h.Name = "MM_Chams" end
        h.FillColor = ACCENT; h.OutlineColor = ACCENT2
        h.FillTransparency = S.espFill and 0.4 or 1
        h.OutlineTransparency = S.espOutline and 0 or 0
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    elseif h then h:Destroy() end
end

RS.RenderStepped:Connect(function()
    local lpHrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP then continue end
        local e = ensureEsp(p)
        local c = p.Character
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        local dist = 0
        if S.espEnabled and hrp and hum and hum.Health > 0 and lpHrp then dist = (hrp.Position - lpHrp.Position).Magnitude end
        if S.espEnabled and hrp and hum and hum.Health > 0 and dist <= S.renderDist then
            local color = (S.teamColor and p.TeamColor and p.TeamColor.Color) or ACCENT
            local top, on = Cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
            local bot = Cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
            if on then
                local h = bot.Y - top.Y; local w = h * 0.5
                e.box.Size=Vector2.new(w,h); e.box.Position=Vector2.new(top.X-w/2,top.Y); e.box.Color=color; e.box.Rotation = S.espBoxRotate and ((tick()*30)%360) or 0; e.box.Visible=S.espBox
                e.name.Position=Vector2.new(top.X,top.Y-16); e.name.Text=p.Name; e.name.Color=color; e.name.Visible=S.espName
                e.dist.Position=Vector2.new(top.X,bot.Y+2); e.dist.Text=string.format("%dm",math.floor(dist)); e.dist.Color=Color3.new(1,1,1); e.dist.Visible=S.espDistance
                if S.espHealthBar then
                    local hpRel = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                    e.hp.Size = Vector2.new(3, h*hpRel); e.hp.Position = Vector2.new(top.X-w/2-6, top.Y + h*(1-hpRel))
                    e.hp.Color = Color3.fromRGB(120*(1-hpRel)+20, 220*hpRel, 90); e.hp.Visible=true
                else e.hp.Visible=false end
                e.hpText.Position=Vector2.new(top.X-w/2-14,top.Y+h/2-4); e.hpText.Text=tostring(math.floor(hum.Health)); e.hpText.Color=Color3.new(1,1,1); e.hpText.Visible=S.espHealthText
                if S.espTracer then
                    e.tracer.From = Vector2.new(Cam.ViewportSize.X/2, Cam.ViewportSize.Y)
                    e.tracer.To = Vector2.new(top.X, bot.Y); e.tracer.Color = color; e.tracer.Visible = true
                else e.tracer.Visible = false end
                for i, link in ipairs(SKEL_R15) do
                    local a, b = c:FindFirstChild(link[1]), c:FindFirstChild(link[2])
                    local line = e.skel[i]
                    if S.espSkeleton and a and b then
                        local pa = Cam:WorldToViewportPoint(a.Position); local pb = Cam:WorldToViewportPoint(b.Position)
                        line.From = Vector2.new(pa.X, pa.Y); line.To = Vector2.new(pb.X, pb.Y); line.Color = color; line.Visible = true
                    else line.Visible = false end
                end
                e.arrow.Visible = false
            else
                e.box.Visible=false; e.name.Visible=false; e.dist.Visible=false; e.hp.Visible=false; e.hpText.Visible=false; e.tracer.Visible=false
                for _, l in ipairs(e.skel) do l.Visible = false end
                -- off-screen arrow
                if S.espArrow then
                    local center = Vector2.new(Cam.ViewportSize.X/2, Cam.ViewportSize.Y/2)
                    local dir = Vector2.new(top.X, top.Y) - center
                    if dir.Magnitude > 0 then
                        dir = dir.Unit * 200
                        local a = center + dir
                        local perp = Vector2.new(-dir.Y, dir.X).Unit * 12
                        e.arrow.PointA = a; e.arrow.PointB = a - dir.Unit*20 + perp; e.arrow.PointC = a - dir.Unit*20 - perp
                        e.arrow.Color = color; e.arrow.Visible = true
                    end
                else e.arrow.Visible = false end
            end
        else
            e.box.Visible=false; e.name.Visible=false; e.dist.Visible=false; e.hp.Visible=false; e.hpText.Visible=false; e.tracer.Visible=false; e.arrow.Visible=false
            for _, l in ipairs(e.skel) do l.Visible=false end
        end
        chamsFor(p, S.espChams and hrp ~= nil and dist <= S.renderDist)
    end
end)

-- movement loops
RS.Stepped:Connect(function()
    if S.noclip and LP.Character then
        for _, p in ipairs(LP.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
    end
end)

local function hookChar(c)
    local h = c:WaitForChild("Humanoid")
    RS.Heartbeat:Connect(function()
        if S.speedOn then h.WalkSpeed = S.walkspeed else h.WalkSpeed = saved.walkspeed end
        if S.jumpOn then h.JumpPower = S.jumpPower; h.UseJumpPower = true else h.JumpPower = saved.jumppower end
    end)
end
LP.CharacterAdded:Connect(hookChar); if LP.Character then hookChar(LP.Character) end

UIS.JumpRequest:Connect(function()
    if S.infJump then local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid"); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end end
end)

-- fly
local bv, bg
RS.RenderStepped:Connect(function()
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if S.flyOn and hrp then
        if not bv then bv = Instance.new("BodyVelocity", hrp); bv.MaxForce = Vector3.new(1e9,1e9,1e9); bg = Instance.new("BodyGyro", hrp); bg.MaxTorque = Vector3.new(1e9,1e9,1e9); bg.P = 1e4 end
        local m = Vector3.new()
        if UIS:IsKeyDown(Enum.KeyCode.W) then m = m + Cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then m = m - Cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then m = m - Cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then m = m + Cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then m = m + Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then m = m - Vector3.new(0,1,0) end
        bv.Velocity = m * S.flySpeed; bg.CFrame = Cam.CFrame
    elseif bv then bv:Destroy(); bg:Destroy(); bv=nil; bg=nil end
end)

-- spin
RS.Heartbeat:Connect(function()
    if not S.spin then return end
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(15), 0)
end)

-- spider
RS.Heartbeat:Connect(function()
    if not S.spider then return end
    local c = LP.Character; if not c then return end
    local hrp = c:FindFirstChild("HumanoidRootPart"); local hum = c:FindFirstChildOfClass("Humanoid")
    if hrp and hum and hum.MoveDirection.Magnitude > 0 then
        local ray = Ray.new(hrp.Position, hrp.CFrame.LookVector * 3)
        local hit = Workspace:FindPartOnRayWithIgnoreList(ray, {c}, false, true)
        if hit then hrp.Velocity = Vector3.new(hrp.Velocity.X, 50, hrp.Velocity.Z) end
    end
end)

-- swim in air
RS.Heartbeat:Connect(function()
    if not S.swim then return end
    local c = LP.Character; if not c then return end
    local hum = c:FindFirstChildOfClass("Humanoid"); if hum then hum:ChangeState(Enum.HumanoidStateType.Swimming) end
end)

-- freecam
local freecamCF
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.F and S.freecam then
        if Cam.CameraType == Enum.CameraType.Scriptable then Cam.CameraType = Enum.CameraType.Custom
        else Cam.CameraType = Enum.CameraType.Scriptable; freecamCF = Cam.CFrame end
    end
    if i.KeyCode == Enum.KeyCode.RightShift then
        if win.Size.X.Offset > 0 then tw(win, 0.4, {Size = UDim2.new(0,0,0,0)}, Enum.EasingStyle.Back, Enum.EasingDirection.In); tw(blur, 0.4, {Size = 0})
        else tw(win, 0.5, {Size = UDim2.new(0, 660, 0, 500)}, Enum.EasingStyle.Back); tw(blur, 0.5, {Size = 16}) end
    end
end)
RS.RenderStepped:Connect(function(dt)
    if S.freecam and Cam.CameraType == Enum.CameraType.Scriptable and freecamCF then
        local spd = 60 * dt; if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then spd = spd * 3 end
        local cf = freecamCF
        if UIS:IsKeyDown(Enum.KeyCode.W) then cf = cf * CFrame.new(0,0,-spd) end
        if UIS:IsKeyDown(Enum.KeyCode.S) then cf = cf * CFrame.new(0,0,spd) end
        if UIS:IsKeyDown(Enum.KeyCode.A) then cf = cf * CFrame.new(-spd,0,0) end
        if UIS:IsKeyDown(Enum.KeyCode.D) then cf = cf * CFrame.new(spd,0,0) end
        if UIS:IsKeyDown(Enum.KeyCode.E) then cf = cf * CFrame.new(0,spd,0) end
        if UIS:IsKeyDown(Enum.KeyCode.Q) then cf = cf * CFrame.new(0,-spd,0) end
        freecamCF = cf; Cam.CFrame = cf
    end
end)

-- anti afk
LP.Idled:Connect(function() if S.antiAfk then game:GetService("VirtualUser"):CaptureController(); game:GetService("VirtualUser"):ClickButton2(Vector2.new()) end end)

-- auto rejoin
game:GetService("GuiService").ErrorMessageChanged:Connect(function(err) if S.autoRejoin and err ~= "" then task.wait(1); Teleport:Teleport(game.PlaceId, LP) end end)

-- chat spam
task.spawn(function()
    while gui.Parent do
        task.wait(2)
        if S.chatSpamOn and S.chatSpamText ~= "" then
            pcall(function()
                ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents") and ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(S.chatSpamText, "All")
            end)
        end
    end
end)

-- silent aim namecall
local hookmt = hookmetamethod or (getgenv and getgenv().hookmetamethod)
if hookmt then
    local old
    old = hookmt(game, "__namecall", function(self, ...)
        local m = getnamecallmethod()
        if S.silentAim and (m == "FindPartOnRay" or m == "Raycast" or m == "FindPartOnRayWithIgnoreList") then
            local tgt = nearestTarget()
            if tgt then
                local args = {...}
                if typeof(args[1]) == "Vector3" then args[2] = tgt.part.Position - args[1]; return old(self, table.unpack(args)) end
            end
        end
        return old(self, ...)
    end)
end

task.delay(0.3, function() notify("MOTION · matrix v2", "40+ features · RightShift toggles") end)
print("[motion:matrix v2] loaded")
