-- matrix.lua — motion ui, full feature set, one file
local TS, RS, UIS = game:GetService("TweenService"), game:GetService("RunService"), game:GetService("UserInputService")
local Players, Lighting, Workspace = game:GetService("Players"), game:GetService("Lighting"), game:GetService("Workspace")
local HttpService, CoreGui, Teleport = game:GetService("HttpService"), game:GetService("CoreGui"), game:GetService("TeleportService")
local LP, Cam = Players.LocalPlayer, Workspace.CurrentCamera
local Mouse = LP:GetMouse()

if CoreGui:FindFirstChild("MotionMatrix") then CoreGui.MotionMatrix:Destroy() end

local wf, rf, lf, mf, df, isf, isd =
    writefile, readfile, listfiles, makefolder, delfile, isfile, isfolder
local CFG_DIR = "MotionMatrix/configs"
if mf and isd and not isd("MotionMatrix") then mf("MotionMatrix") end
if mf and isd and not isd(CFG_DIR) then mf(CFG_DIR) end

local ACCENT = Color3.fromRGB(130, 180, 255)
local ACCENT2= Color3.fromRGB(190, 120, 255)
local BG     = Color3.fromRGB(12, 13, 20)
local PANEL  = Color3.fromRGB(20, 22, 32)
local SOFT   = Color3.fromRGB(30, 34, 48)
local TEXT   = Color3.fromRGB(230, 232, 240)
local DIM    = Color3.fromRGB(150, 155, 170)

local function tw(o, t, p, s, d)
    local tween = TS:Create(o, TweenInfo.new(t, s or Enum.EasingStyle.Quint, d or Enum.EasingDirection.Out), p)
    tween:Play(); return tween
end
local function corner(p, r) local c = Instance.new("UICorner", p); c.CornerRadius = UDim.new(0, r or 8); return c end
local function stroke(p, c, th) local s = Instance.new("UIStroke", p); s.Color = c or ACCENT; s.Thickness = th or 1; return s end
local function pad(p, v) local u = Instance.new("UIPadding", p); u.PaddingLeft=UDim.new(0,v); u.PaddingRight=UDim.new(0,v); u.PaddingTop=UDim.new(0,v); u.PaddingBottom=UDim.new(0,v) end

local S = {
    aimEnabled=false, aimStick=false, aimType="Camera", aimBone="Head",
    predX=0.165, predY=0.165, smoothX=0.25, smoothY=0.25,
    fovSize=120, fovShow=true, teamCheck=false, aliveCheck=true, visCheck=true,
    bbAutoParry=false, bbBallEsp=false, bbParryDist=18, bbParryHeight=5,
    espEnabled=false, espBoxType="Full", espFill=false, espGradient=true, espRotate=false,
    espHealthBar=true, espHealthText=true, espName=true, espDistance=true, espRig=false, espTool=false,
    renderDist=2000, espSkeleton=false, espAimViewer=false, espChinaHat=false, espPopout=false,
    espChams=false, espMeshChams=false, espUnion=false, espOutline=false,
    memMesh=false, memUnion=false, memOutline=false,
    hitboxVisual=false, hitboxExpand=false, hitboxSize=15,
    skybox="Default",
    walkspeed=16, speedOn=false, flySpeed=60, flyOn=false,
    korblox=false, rivalsSkin="Default",
}
local saved = { walkspeed = 16, jumppower = 50, hrpSize = Vector3.new(2, 2, 1) }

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

local win = Instance.new("Frame", gui)
win.AnchorPoint = Vector2.new(0.5, 0.5); win.Position = UDim2.new(0.5, 0, 0.5, 0); win.Size = UDim2.new(0, 0, 0, 0)
win.BackgroundColor3 = BG; win.BorderSizePixel = 0; win.Active = true; win.Draggable = true
corner(win, 14)
local g = Instance.new("UIGradient", win); g.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Color3.fromRGB(22,24,36)), ColorSequenceKeypoint.new(1, Color3.fromRGB(12,14,22))}; g.Rotation = 135
local wStroke = stroke(win, ACCENT, 1); wStroke.Transparency = 0.4

local shadow = Instance.new("ImageLabel", win)
shadow.AnchorPoint = Vector2.new(0.5, 0.5); shadow.Size = UDim2.new(1, 60, 1, 60); shadow.Position = UDim2.new(0.5, 0, 0.5, 6)
shadow.BackgroundTransparency = 1; shadow.Image = "rbxassetid://5028857084"
shadow.ImageColor3 = Color3.new(0, 0, 0); shadow.ImageTransparency = 0.55
shadow.ScaleType = Enum.ScaleType.Slice; shadow.SliceCenter = Rect.new(24, 24, 276, 276); shadow.ZIndex = 0

tw(win, 0.55, {Size = UDim2.new(0, 620, 0, 480)}, Enum.EasingStyle.Back)
tw(blur, 0.55, {Size = 14})

local header = Instance.new("Frame", win); header.Size = UDim2.new(1,0,0,52); header.BackgroundTransparency = 1
local logo = Instance.new("Frame", header); logo.Size = UDim2.new(0,10,0,10); logo.Position = UDim2.new(0,20,0.5,-5); logo.BackgroundColor3 = ACCENT; logo.BorderSizePixel = 0; corner(logo, 10)
task.spawn(function()
    while logo.Parent do
        tw(logo, 1, {Size=UDim2.new(0,16,0,16), Position=UDim2.new(0,17,0.5,-8)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut); task.wait(1)
        tw(logo, 1, {Size=UDim2.new(0,10,0,10), Position=UDim2.new(0,20,0.5,-5)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut); task.wait(1)
    end
end)
local titleTxt = Instance.new("TextLabel", header); titleTxt.BackgroundTransparency = 1; titleTxt.Position = UDim2.new(0,42,0,6); titleTxt.Size = UDim2.new(1,-120,0,18); titleTxt.Text = "MOTION · matrix"; titleTxt.TextColor3 = TEXT; titleTxt.Font = Enum.Font.GothamBold; titleTxt.TextSize = 15; titleTxt.TextXAlignment = Enum.TextXAlignment.Left
local subTxt = Instance.new("TextLabel", header); subTxt.BackgroundTransparency = 1; subTxt.Position = UDim2.new(0,42,0,26); subTxt.Size = UDim2.new(1,-120,0,16); subTxt.Text = "place "..tostring(game.PlaceId); subTxt.TextColor3 = DIM; subTxt.Font = Enum.Font.Gotham; subTxt.TextSize = 11; subTxt.TextXAlignment = Enum.TextXAlignment.Left
local closeBtn = Instance.new("TextButton", header); closeBtn.Size = UDim2.new(0,28,0,28); closeBtn.Position = UDim2.new(1,-40,0.5,-14); closeBtn.BackgroundColor3 = SOFT; closeBtn.BorderSizePixel = 0; closeBtn.Text = "×"; closeBtn.TextColor3 = TEXT; closeBtn.Font = Enum.Font.GothamBold; closeBtn.TextSize = 18; closeBtn.AutoButtonColor = false; corner(closeBtn,8)
closeBtn.MouseEnter:Connect(function() tw(closeBtn, 0.2, {BackgroundColor3 = Color3.fromRGB(220,80,90), Rotation = 90}) end)
closeBtn.MouseLeave:Connect(function() tw(closeBtn, 0.2, {BackgroundColor3 = SOFT, Rotation = 0}) end)
closeBtn.MouseButton1Click:Connect(function()
    tw(win, 0.35, {Size = UDim2.new(0,0,0,0)}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    tw(blur, 0.35, {Size = 0}); task.wait(0.4); gui:Destroy(); blur:Destroy()
end)
local divider = Instance.new("Frame", win); divider.Size = UDim2.new(1,-40,0,1); divider.Position = UDim2.new(0,20,0,52); divider.BackgroundColor3 = SOFT; divider.BorderSizePixel = 0

local nav = Instance.new("Frame", win); nav.Position = UDim2.new(0,14,0,66); nav.Size = UDim2.new(0,130,1,-80); nav.BackgroundTransparency = 1
local navLayout = Instance.new("UIListLayout", nav); navLayout.Padding = UDim.new(0,4)
local navInd = Instance.new("Frame", nav); navInd.Size = UDim2.new(0,3,0,22); navInd.Position = UDim2.new(0,-14,0,7); navInd.BackgroundColor3 = ACCENT; navInd.BorderSizePixel = 0; navInd.ZIndex = 5; corner(navInd, 3)

local body = Instance.new("Frame", win); body.Position = UDim2.new(0,150,0,66); body.Size = UDim2.new(1,-164,1,-80); body.BackgroundColor3 = PANEL; body.BorderSizePixel = 0; corner(body, 10)

local function makePage()
    local root = Instance.new("Frame", body); root.Size = UDim2.new(1,0,1,0); root.BackgroundTransparency = 1; root.Visible = false
    pad(root, 10)
    local sub = Instance.new("Frame", root); sub.Size = UDim2.new(1,0,0,26); sub.BackgroundTransparency = 1
    local subLay = Instance.new("UIListLayout", sub); subLay.FillDirection = Enum.FillDirection.Horizontal; subLay.Padding = UDim.new(0,4)
    local content = Instance.new("Frame", root); content.Position = UDim2.new(0,0,0,34); content.Size = UDim2.new(1,0,1,-34); content.BackgroundTransparency = 1
    return {root=root, sub=sub, content=content, subtabs={}}
end

local tabs = {}; local activeTab
local function selectTab(t)
    if activeTab == t then return end
    if activeTab then
        tw(activeTab.btn, 0.25, {BackgroundTransparency = 1})
        tw(activeTab.lbl, 0.25, {TextColor3 = DIM})
        activeTab.page.root.Visible = false
    end
    activeTab = t
    tw(t.btn, 0.25, {BackgroundTransparency = 0.85, BackgroundColor3 = ACCENT})
    tw(t.lbl, 0.25, {TextColor3 = TEXT})
    tw(navInd, 0.35, {Position = UDim2.new(0,-14,0, t.btn.AbsolutePosition.Y - nav.AbsolutePosition.Y + 7)}, Enum.EasingStyle.Back)
    t.page.root.Visible = true
end

local function ripple(btn)
    local r = Instance.new("Frame", btn); r.AnchorPoint = Vector2.new(0.5,0.5)
    local mp = UIS:GetMouseLocation()
    r.Position = UDim2.new(0, mp.X - btn.AbsolutePosition.X, 0, mp.Y - btn.AbsolutePosition.Y)
    r.Size = UDim2.new(0,0,0,0); r.BackgroundColor3 = Color3.new(1,1,1); r.BackgroundTransparency = 0.6; r.BorderSizePixel = 0; corner(r, 100)
    tw(r, 0.55, {Size = UDim2.new(0,280,0,280), BackgroundTransparency = 1})
    task.delay(0.6, function() r:Destroy() end)
end

local function makeTab(icon, name)
    local btn = Instance.new("TextButton", nav); btn.Size = UDim2.new(1,0,0,38); btn.BackgroundColor3 = ACCENT; btn.BackgroundTransparency = 1; btn.BorderSizePixel = 0; btn.Text = ""; btn.AutoButtonColor = false; corner(btn,8)
    local ico = Instance.new("TextLabel", btn); ico.BackgroundTransparency = 1; ico.Position = UDim2.new(0,10,0,0); ico.Size = UDim2.new(0,22,1,0); ico.Text = icon; ico.TextColor3 = TEXT; ico.Font = Enum.Font.GothamBold; ico.TextSize = 13
    local lbl = Instance.new("TextLabel", btn); lbl.BackgroundTransparency = 1; lbl.Position = UDim2.new(0,36,0,0); lbl.Size = UDim2.new(1,-40,1,0); lbl.Text = name; lbl.TextColor3 = DIM; lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left
    local page = makePage()
    local t = {btn=btn, lbl=lbl, page=page}
    tabs[#tabs+1] = t
    btn.MouseEnter:Connect(function() if activeTab ~= t then tw(lbl, 0.2, {TextColor3 = TEXT}) end end)
    btn.MouseLeave:Connect(function() if activeTab ~= t then tw(lbl, 0.2, {TextColor3 = DIM}) end end)
    btn.MouseButton1Click:Connect(function() ripple(btn); selectTab(t) end)
    return t
end

local function makeSubTab(parent, name)
    local sb = Instance.new("TextButton", parent.sub); sb.Size = UDim2.new(0,90,1,0); sb.BackgroundColor3 = SOFT; sb.BackgroundTransparency = 0.3; sb.BorderSizePixel = 0; sb.Text = name; sb.TextColor3 = DIM; sb.Font = Enum.Font.GothamMedium; sb.TextSize = 11; sb.AutoButtonColor = false; corner(sb, 6)
    local scroll = Instance.new("ScrollingFrame", parent.content); scroll.Size = UDim2.new(1,0,1,0); scroll.BackgroundTransparency = 1; scroll.BorderSizePixel = 0; scroll.Visible = false; scroll.ScrollBarThickness = 2; scroll.ScrollBarImageColor3 = ACCENT; scroll.CanvasSize = UDim2.new(0,0,0,0); scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    local lay = Instance.new("UIListLayout", scroll); lay.Padding = UDim.new(0,8)
    local st = {btn=sb, scroll=scroll}
    parent.subtabs[#parent.subtabs+1] = st
    sb.MouseButton1Click:Connect(function()
        for _, x in ipairs(parent.subtabs) do
            x.scroll.Visible = false
            tw(x.btn, 0.2, {TextColor3 = DIM, BackgroundColor3 = SOFT})
        end
        scroll.Visible = true
        tw(sb, 0.2, {TextColor3 = TEXT, BackgroundColor3 = ACCENT})
    end)
    return st
end

local function section(parent, text)
    local s = Instance.new("TextLabel", parent); s.Size = UDim2.new(1,0,0,18); s.BackgroundTransparency = 1; s.Text = text:upper(); s.TextColor3 = DIM; s.Font = Enum.Font.GothamBold; s.TextSize = 10; s.TextXAlignment = Enum.TextXAlignment.Left
end

local function toggle(parent, text, default, cb)
    local f = Instance.new("TextButton", parent); f.Size = UDim2.new(1,-4,0,34); f.BackgroundColor3 = SOFT; f.BorderSizePixel = 0; f.AutoButtonColor = false; f.Text = ""; corner(f,8); local str = stroke(f, Color3.fromRGB(45,50,70), 1); str.Transparency = 0.5
    local lbl = Instance.new("TextLabel", f); lbl.BackgroundTransparency = 1; lbl.Position = UDim2.new(0,12,0,0); lbl.Size = UDim2.new(1,-60,1,0); lbl.Text = text; lbl.TextColor3 = TEXT; lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left
    local track = Instance.new("Frame", f); track.Size = UDim2.new(0,30,0,16); track.Position = UDim2.new(1,-42,0.5,-8); track.BackgroundColor3 = Color3.fromRGB(45,48,62); track.BorderSizePixel = 0; corner(track, 18)
    local knob = Instance.new("Frame", track); knob.Size = UDim2.new(0,12,0,12); knob.Position = UDim2.new(0,2,0.5,-6); knob.BackgroundColor3 = Color3.fromRGB(200,200,215); knob.BorderSizePixel = 0; corner(knob, 14)
    local state = default or false
    local function render()
        if state then
            tw(track, 0.25, {BackgroundColor3 = ACCENT}); tw(knob, 0.3, {Position = UDim2.new(1,-14,0.5,-6), BackgroundColor3 = Color3.new(1,1,1)}, Enum.EasingStyle.Back); tw(str, 0.25, {Color = ACCENT, Transparency = 0.3})
        else
            tw(track, 0.25, {BackgroundColor3 = Color3.fromRGB(45,48,62)}); tw(knob, 0.3, {Position = UDim2.new(0,2,0.5,-6), BackgroundColor3 = Color3.fromRGB(200,200,215)}, Enum.EasingStyle.Back); tw(str, 0.25, {Color = Color3.fromRGB(45,50,70), Transparency = 0.5})
        end
    end
    render()
    f.MouseEnter:Connect(function() tw(f, 0.2, {BackgroundColor3 = Color3.fromRGB(38,42,58)}) end)
    f.MouseLeave:Connect(function() tw(f, 0.2, {BackgroundColor3 = SOFT}) end)
    f.MouseButton1Click:Connect(function() state = not state; render(); cb(state) end)
end

local function slider(parent, text, min, max, default, step, cb)
    step = step or 1
    local f = Instance.new("Frame", parent); f.Size = UDim2.new(1,-4,0,50); f.BackgroundColor3 = SOFT; f.BorderSizePixel = 0; corner(f,8); pad(f, 12)
    local lbl = Instance.new("TextLabel", f); lbl.BackgroundTransparency = 1; lbl.Size = UDim2.new(1,-50,0,16); lbl.Text = text; lbl.TextColor3 = TEXT; lbl.Font = Enum.Font.GothamMedium; lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left
    local val = Instance.new("TextLabel", f); val.BackgroundTransparency = 1; val.Position = UDim2.new(1,-50,0,0); val.Size = UDim2.new(0,46,0,16); val.Text = tostring(default); val.TextColor3 = ACCENT; val.Font = Enum.Font.GothamBold; val.TextSize = 12; val.TextXAlignment = Enum.TextXAlignment.Right
    local bar = Instance.new("Frame", f); bar.Size = UDim2.new(1,0,0,4); bar.Position = UDim2.new(0,0,1,-10); bar.BackgroundColor3 = Color3.fromRGB(45,48,62); bar.BorderSizePixel = 0; corner(bar, 4)
    local fill = Instance.new("Frame", bar); fill.Size = UDim2.new((default-min)/(max-min),0,1,0); fill.BackgroundColor3 = ACCENT; fill.BorderSizePixel = 0; corner(fill,4)
    local fg = Instance.new("UIGradient", fill); fg.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, ACCENT), ColorSequenceKeypoint.new(1, ACCENT2)}
    local knob = Instance.new("Frame", bar); knob.AnchorPoint = Vector2.new(0.5,0.5); knob.Position = UDim2.new((default-min)/(max-min),0,0.5,0); knob.Size = UDim2.new(0,12,0,12); knob.BackgroundColor3 = Color3.new(1,1,1); knob.BorderSizePixel = 0; corner(knob,12); stroke(knob, ACCENT, 2)
    local dragging = false
    local function set(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X)/bar.AbsoluteSize.X, 0, 1)
        local raw = min + (max-min)*rel
        local v = math.floor(raw/step + 0.5)*step
        if step < 1 then v = tonumber(string.format("%.3f", v)) end
        fill.Size = UDim2.new(rel,0,1,0); knob.Position = UDim2.new(rel,0,0.5,0); val.Text = tostring(v); cb(v)
    end
    bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; tw(knob, 0.2, {Size = UDim2.new(0,16,0,16)}, Enum.EasingStyle.Back); set(i.Position.X) end end)
    UIS.InputChanged:Connect(function(i) if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then set(i.Position.X) end end)
    UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 and dragging then dragging = false; tw(knob, 0.2, {Size = UDim2.new(0,12,0,12)}, Enum.EasingStyle.Back) end end)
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
        if open then tw(f, 0.3, {Size = UDim2.new(1,-4,0, 38 + #options*26)}, Enum.EasingStyle.Back); tw(arrow, 0.3, {Rotation = 180})
        else tw(f, 0.3, {Size = UDim2.new(1,-4,0,34)}, Enum.EasingStyle.Back); tw(arrow, 0.3, {Rotation = 0}) end
    end)
end

local function button(parent, text, cb)
    local b = Instance.new("TextButton", parent); b.Size = UDim2.new(1,-4,0,32); b.BackgroundColor3 = ACCENT; b.BorderSizePixel = 0; b.AutoButtonColor = false; b.Text = text; b.TextColor3 = Color3.new(1,1,1); b.Font = Enum.Font.GothamBold; b.TextSize = 12; corner(b,8)
    local bg = Instance.new("UIGradient", b); bg.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, ACCENT), ColorSequenceKeypoint.new(1, ACCENT2)}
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

local notifBox = Instance.new("Frame", gui); notifBox.AnchorPoint = Vector2.new(1,1); notifBox.Position = UDim2.new(1,-20,1,-20); notifBox.Size = UDim2.new(0,280,1,-40); notifBox.BackgroundTransparency = 1
local nl = Instance.new("UIListLayout", notifBox); nl.VerticalAlignment = Enum.VerticalAlignment.Bottom; nl.Padding = UDim.new(0,8)
local function notify(t, b)
    local n = Instance.new("Frame", notifBox); n.Size = UDim2.new(0,0,0,52); n.BackgroundColor3 = PANEL; n.BorderSizePixel = 0; corner(n,8); stroke(n, ACCENT, 1)
    local bar = Instance.new("Frame", n); bar.Size = UDim2.new(0,3,1,-10); bar.Position = UDim2.new(0,6,0,5); bar.BackgroundColor3 = ACCENT; bar.BorderSizePixel = 0; corner(bar,3)
    local tl = Instance.new("TextLabel", n); tl.BackgroundTransparency = 1; tl.Position = UDim2.new(0,18,0,6); tl.Size = UDim2.new(1,-24,0,18); tl.Text = t; tl.TextColor3 = TEXT; tl.Font = Enum.Font.GothamBold; tl.TextSize = 12; tl.TextXAlignment = Enum.TextXAlignment.Left
    local bl = Instance.new("TextLabel", n); bl.BackgroundTransparency = 1; bl.Position = UDim2.new(0,18,0,24); bl.Size = UDim2.new(1,-24,0,22); bl.Text = b; bl.TextColor3 = DIM; bl.Font = Enum.Font.Gotham; bl.TextSize = 11; bl.TextXAlignment = Enum.TextXAlignment.Left; bl.TextWrapped = true
    tw(n, 0.4, {Size = UDim2.new(1,0,0,52)}, Enum.EasingStyle.Back)
    task.delay(3, function() tw(n, 0.3, {Size = UDim2.new(0,0,0,52)}, Enum.EasingStyle.Back, Enum.EasingDirection.In); task.wait(0.35); n:Destroy() end)
end

local tCombat = makeTab("◉", "Combat")
local tBlade  = makeTab("⚔", "Blade Ball")
local tVisual = makeTab("◈", "Visuals")
local tWorld  = makeTab("☁", "World")
local tMove   = makeTab("→", "Character")
local tCfg    = makeTab("≣", "Configs")

local cAim = makeSubTab(tCombat.page, "Aimbot")
local cPred = makeSubTab(tCombat.page, "Prediction")
local cSmooth = makeSubTab(tCombat.page, "Smoothness")
local cFilter = makeSubTab(tCombat.page, "Filters")

section(cAim.scroll, "Aimbot")
toggle(cAim.scroll, "Sticky aim", false, function(v) S.aimStick = v end)
dropdown(cAim.scroll, "Aim type", {"Camera","Mouse"}, "Camera", function(v) S.aimType = v end)
dropdown(cAim.scroll, "Target bone", {"Head","Torso","Root","Closest"}, "Head", function(v) S.aimBone = v end)
toggle(cAim.scroll, "Aimbot enabled", false, function(v) S.aimEnabled = v end)
slider(cAim.scroll, "FOV size", 20, 500, 120, 1, function(v) S.fovSize = v end)
toggle(cAim.scroll, "Show FOV circle", true, function(v) S.fovShow = v end)

section(cPred.scroll, "Prediction")
slider(cPred.scroll, "Prediction X", 0, 1, 0.165, 0.005, function(v) S.predX = v end)
slider(cPred.scroll, "Prediction Y", 0, 1, 0.165, 0.005, function(v) S.predY = v end)

section(cSmooth.scroll, "Smoothness")
slider(cSmooth.scroll, "Smooth X x100", 1, 100, 25, 1, function(v) S.smoothX = v/100 end)
slider(cSmooth.scroll, "Smooth Y x100", 1, 100, 25, 1, function(v) S.smoothY = v/100 end)

section(cFilter.scroll, "Filters")
toggle(cFilter.scroll, "Team check", false, function(v) S.teamCheck = v end)
toggle(cFilter.scroll, "Alive check", true, function(v) S.aliveCheck = v end)
toggle(cFilter.scroll, "Visibility check", true, function(v) S.visCheck = v end)

cAim.btn.MouseButton1Click:Fire()

local bbMain = makeSubTab(tBlade.page, "Parry")
section(bbMain.scroll, "Blade Ball")
toggle(bbMain.scroll, "Auto parry", false, function(v) S.bbAutoParry = v end)
toggle(bbMain.scroll, "Ball ESP", false, function(v) S.bbBallEsp = v end)
slider(bbMain.scroll, "Parry distance", 5, 60, 18, 1, function(v) S.bbParryDist = v end)
slider(bbMain.scroll, "Parry height", 0, 20, 5, 1, function(v) S.bbParryHeight = v end)
bbMain.btn.MouseButton1Click:Fire()

local vPlayer = makeSubTab(tVisual.page, "Players")
local vBox    = makeSubTab(tVisual.page, "Boxes")
local vChams  = makeSubTab(tVisual.page, "Chams")
local vMemory = makeSubTab(tVisual.page, "Memory")
local vHit    = makeSubTab(tVisual.page, "Hitbox")

section(vPlayer.scroll, "Player ESP")
toggle(vPlayer.scroll, "Player ESP", false, function(v) S.espEnabled = v end)
toggle(vPlayer.scroll, "Health bar", true, function(v) S.espHealthBar = v end)
toggle(vPlayer.scroll, "Health text", true, function(v) S.espHealthText = v end)
toggle(vPlayer.scroll, "Name", true, function(v) S.espName = v end)
toggle(vPlayer.scroll, "Distance", true, function(v) S.espDistance = v end)
toggle(vPlayer.scroll, "Rig type", false, function(v) S.espRig = v end)
toggle(vPlayer.scroll, "Tool", false, function(v) S.espTool = v end)
slider(vPlayer.scroll, "Render distance", 100, 5000, 2000, 50, function(v) S.renderDist = v end)
toggle(vPlayer.scroll, "Skeleton", false, function(v) S.espSkeleton = v end)
toggle(vPlayer.scroll, "Aim viewer", false, function(v) S.espAimViewer = v end)
toggle(vPlayer.scroll, "China hat", false, function(v) S.espChinaHat = v end)
toggle(vPlayer.scroll, "Popout preview", false, function(v) S.espPopout = v end)

section(vBox.scroll, "Boxes")
dropdown(vBox.scroll, "Box type", {"Full","Corners"}, "Full", function(v) S.espBoxType = v end)
toggle(vBox.scroll, "Fill", false, function(v) S.espFill = v end)
toggle(vBox.scroll, "Gradient", true, function(v) S.espGradient = v end)
toggle(vBox.scroll, "Rotate", false, function(v) S.espRotate = v end)

section(vChams.scroll, "Chams")
toggle(vChams.scroll, "Chams", false, function(v) S.espChams = v end)
toggle(vChams.scroll, "Mesh chams", false, function(v) S.espMeshChams = v end)
toggle(vChams.scroll, "Union chams", false, function(v) S.espUnion = v end)
toggle(vChams.scroll, "Outline", false, function(v) S.espOutline = v end)

section(vMemory.scroll, "Memory")
toggle(vMemory.scroll, "Memory mesh", false, function(v) S.memMesh = v end)
toggle(vMemory.scroll, "Memory union", false, function(v) S.memUnion = v end)
toggle(vMemory.scroll, "Memory outline", false, function(v) S.memOutline = v end)

section(vHit.scroll, "Hitbox")
toggle(vHit.scroll, "Expanded hitbox visual", false, function(v) S.hitboxVisual = v end)
toggle(vHit.scroll, "Hitbox expander", false, function(v) S.hitboxExpand = v end)
slider(vHit.scroll, "Hitbox size", 2, 60, 15, 1, function(v) S.hitboxSize = v end)
vPlayer.btn.MouseButton1Click:Fire()

local wSky = makeSubTab(tWorld.page, "Skybox")
section(wSky.scroll, "Skybox")
local SKY_ASSETS = {
    Default    = nil,
    Night      = {"rbxassetid://159454299","rbxassetid://159454298","rbxassetid://159454296","rbxassetid://159454293","rbxassetid://159454300","rbxassetid://159454288"},
    Sunset     = {"rbxassetid://271042516","rbxassetid://271077243","rbxassetid://271077958","rbxassetid://271078086","rbxassetid://271042556","rbxassetid://271077958"},
    Space      = {"rbxassetid://159454299","rbxassetid://159454298","rbxassetid://159454296","rbxassetid://159454293","rbxassetid://159454300","rbxassetid://159454288"},
    Pink       = {"rbxassetid://271042516","rbxassetid://271077243","rbxassetid://271077958","rbxassetid://271078086","rbxassetid://271042556","rbxassetid://271077958"},
    Vaporwave  = {"rbxassetid://7018220905","rbxassetid://7018220905","rbxassetid://7018220905","rbxassetid://7018220905","rbxassetid://7018220905","rbxassetid://7018220905"},
    Clear      = {"rbxassetid://158377111","rbxassetid://158377109","rbxassetid://158377107","rbxassetid://158377104","rbxassetid://158377108","rbxassetid://158377108"},
}
local savedSky = Lighting:FindFirstChildOfClass("Sky")
local function applySky(name)
    S.skybox = name
    for _, c in ipairs(Lighting:GetChildren()) do if c:IsA("Sky") and c.Name == "MM_Sky" then c:Destroy() end end
    if name == "Default" then if savedSky then savedSky.Parent = Lighting end; return end
    if savedSky and savedSky.Parent == Lighting then savedSky.Parent = nil end
    local a = SKY_ASSETS[name]; if not a then return end
    local sk = Instance.new("Sky"); sk.Name = "MM_Sky"
    sk.SkyboxUp,sk.SkyboxDn,sk.SkyboxLf,sk.SkyboxRt,sk.SkyboxFt,sk.SkyboxBk = a[1],a[2],a[3],a[4],a[5],a[6]
    sk.Parent = Lighting
end
dropdown(wSky.scroll, "Skybox", {"Default","Night","Sunset","Space","Pink","Vaporwave","Clear"}, "Default", applySky)
wSky.btn.MouseButton1Click:Fire()

local mMove = makeSubTab(tMove.page, "Movement")
local mSkin = makeSubTab(tMove.page, "Appearance")

section(mMove.scroll, "Movement")
toggle(mMove.scroll, "Walkspeed enabled", false, function(v) S.speedOn = v end)
slider(mMove.scroll, "Walkspeed", 16, 500, 50, 1, function(v) S.walkspeed = v end)
toggle(mMove.scroll, "Fly enabled", false, function(v) S.flyOn = v end)
slider(mMove.scroll, "Fly speed", 10, 500, 60, 1, function(v) S.flySpeed = v end)

section(mSkin.scroll, "Appearance")
local KORBLOX_ID = 139607718
toggle(mSkin.scroll, "Korblox (right leg)", false, function(v)
    S.korblox = v
    local c = LP.Character; if not c then return end
    local rl = c:FindFirstChild("Right Leg") or c:FindFirstChild("RightUpperLeg")
    if not rl then return end
    if v then
        pcall(function() local a = game:GetService("InsertService"):LoadAsset(KORBLOX_ID) a.Parent = Workspace end)
        if rl:IsA("BasePart") then rl.BrickColor = BrickColor.new("Really red"); rl.Material = Enum.Material.Neon end
    else
        if rl:IsA("BasePart") then rl.BrickColor = BrickColor.new("Light orange"); rl.Material = Enum.Material.Plastic end
    end
end)
dropdown(mSkin.scroll, "Rivals skin", {"Default","Red","Blue","Green","Neon","Shadow"}, "Default", function(v)
    S.rivalsSkin = v
    local c = LP.Character; if not c then return end
    local map = {Red=BrickColor.new("Really red"), Blue=BrickColor.new("Really blue"), Green=BrickColor.new("Lime green"), Neon=BrickColor.new("Electric blue"), Shadow=BrickColor.new("Really black"), Default=BrickColor.new("Light orange")}
    local mat = (v == "Neon" or v == "Shadow") and Enum.Material.Neon or Enum.Material.Plastic
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Name ~= "Head" then
            p.BrickColor = map[v]; p.Material = mat
        end
    end
end)
mMove.btn.MouseButton1Click:Fire()

local cfgTab = makeSubTab(tCfg.page, "Configs")
section(cfgTab.scroll, "Config")

local cfgName = "default"
local nameBox = textbox(cfgTab.scroll, "Name", "default", function(v) cfgName = v end)

local listFrame = Instance.new("Frame", cfgTab.scroll); listFrame.Size = UDim2.new(1,-4,0,120); listFrame.BackgroundColor3 = SOFT; listFrame.BorderSizePixel = 0; corner(listFrame,8); pad(listFrame,6)
local listScroll = Instance.new("ScrollingFrame", listFrame); listScroll.Size = UDim2.new(1,0,1,0); listScroll.BackgroundTransparency = 1; listScroll.BorderSizePixel = 0; listScroll.ScrollBarThickness = 2; listScroll.ScrollBarImageColor3 = ACCENT; listScroll.CanvasSize = UDim2.new(0,0,0,0); listScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
local lll = Instance.new("UIListLayout", listScroll); lll.Padding = UDim.new(0,2)
local selectedCfg = nil

local function refreshList()
    for _, c in ipairs(listScroll:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
    if not lf or not isd or not isd(CFG_DIR) then return end
    for _, path in ipairs(lf(CFG_DIR)) do
        local name = path:match("([^/\\]+)%.json$"); if not name then continue end
        local b = Instance.new("TextButton", listScroll); b.Size = UDim2.new(1,-4,0,22); b.BackgroundColor3 = BG; b.BorderSizePixel = 0; b.Text = "  "..name; b.TextColor3 = TEXT; b.Font = Enum.Font.Gotham; b.TextSize = 11; b.TextXAlignment = Enum.TextXAlignment.Left; corner(b,4); b.AutoButtonColor = false
        b.MouseEnter:Connect(function() tw(b, 0.15, {BackgroundColor3 = ACCENT}) end)
        b.MouseLeave:Connect(function() tw(b, 0.15, {BackgroundColor3 = selectedCfg == name and ACCENT2 or BG}) end)
        b.MouseButton1Click:Connect(function() selectedCfg = name; nameBox.Text = name; cfgName = name; refreshList() end)
        if selectedCfg == name then b.BackgroundColor3 = ACCENT2 end
    end
end
refreshList()

button(cfgTab.scroll, "Save", function()
    if not wf then return notify("Config", "writefile unsupported") end
    local f = CFG_DIR.."/"..cfgName..".json"
    wf(f, HttpService:JSONEncode(S))
    refreshList(); notify("Saved", cfgName)
end)
button(cfgTab.scroll, "Load", function()
    if not rf or not isf then return notify("Config", "readfile unsupported") end
    local f = CFG_DIR.."/"..(selectedCfg or cfgName)..".json"
    if not isf(f) then return notify("Config", "not found") end
    local ok, data = pcall(function() return HttpService:JSONDecode(rf(f)) end)
    if ok and type(data) == "table" then for k,v in pairs(data) do S[k] = v end; notify("Loaded", selectedCfg or cfgName) end
end)
button(cfgTab.scroll, "Delete", function()
    if not df or not isf then return end
    local f = CFG_DIR.."/"..(selectedCfg or cfgName)..".json"
    if isf(f) then df(f); selectedCfg = nil; refreshList(); notify("Deleted", "cfg removed") end
end)
button(cfgTab.scroll, "Rename", function()
    if not rf or not wf or not df then return end
    local src = CFG_DIR.."/"..(selectedCfg or "")..".json"
    local dst = CFG_DIR.."/"..cfgName..".json"
    if not isf(src) then return notify("Config", "select one first") end
    wf(dst, rf(src)); if src ~= dst then df(src) end; selectedCfg = cfgName; refreshList(); notify("Renamed", cfgName)
end)
button(cfgTab.scroll, "Open folder", function()
    notify("Folder", "workspace/"..CFG_DIR)
end)
button(cfgTab.scroll, "Save workspace settings", function()
    if not wf then return end
    local w = {walkspeed = S.walkspeed, flySpeed = S.flySpeed, skybox = S.skybox, renderDist = S.renderDist}
    wf("MotionMatrix/workspace.json", HttpService:JSONEncode(w)); notify("Workspace", "saved")
end)

selectTab(tCombat)

local fov = Drawing.new("Circle"); fov.Thickness = 1; fov.NumSides = 64; fov.Color = ACCENT; fov.Filled = false; fov.Visible = false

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

local function targetVisible(part)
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
        if not targetVisible(bone) then continue end
        local pos, on = Cam:WorldToViewportPoint(bone.Position)
        if not on then continue end
        local d = (Vector2.new(pos.X, pos.Y) - mp).Magnitude
        if d < dist then dist = d; best = {part = bone, player = p} end
    end
    return best
end

local stickyLock
RS.RenderStepped:Connect(function()
    fov.Visible = S.fovShow and S.aimEnabled
    if fov.Visible then fov.Radius = S.fovSize; fov.Position = UIS:GetMouseLocation() end
    if not S.aimEnabled then stickyLock = nil; return end
    if not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then stickyLock = nil; return end
    local tgt
    if S.aimStick and stickyLock and stickyLock.player.Character and stickyLock.player.Character:FindFirstChild(stickyLock.part.Name) then
        tgt = {part = stickyLock.player.Character[stickyLock.part.Name], player = stickyLock.player}
    else
        tgt = nearestTarget(); stickyLock = tgt
    end
    if not tgt then return end
    local vel = Vector3.new()
    local hrp = tgt.player.Character and tgt.player.Character:FindFirstChild("HumanoidRootPart")
    if hrp then vel = hrp.AssemblyLinearVelocity or Vector3.new() end
    local predicted = tgt.part.Position + Vector3.new(vel.X * S.predX, vel.Y * S.predY, vel.Z * S.predX)
    if S.aimType == "Camera" then
        local goal = CFrame.new(Cam.CFrame.Position, predicted)
        Cam.CFrame = Cam.CFrame:Lerp(goal, S.smoothX)
    else
        local p = Cam:WorldToViewportPoint(predicted)
        local cur = UIS:GetMouseLocation()
        local dx, dy = (p.X - cur.X) * S.smoothX, (p.Y - cur.Y) * S.smoothY
        pcall(function() (mousemoverel or (getgenv and getgenv().mousemoverel) or function() end)(dx, dy) end)
    end
end)

local esp = {}
local SKELETON_LINKS_R15 = {
    {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
    {"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
    {"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
    {"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
    {"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}

local function clearEsp(p)
    local e = esp[p]; if not e then return end
    pcall(function() e.box:Remove() end); pcall(function() e.name:Remove() end); pcall(function() e.dist:Remove() end); pcall(function() e.hp:Remove() end); pcall(function() e.hpText:Remove() end); pcall(function() e.tracer:Remove() end)
    for _, l in ipairs(e.skel) do pcall(function() l:Remove() end) end
    esp[p] = nil
end
Players.PlayerRemoving:Connect(clearEsp)

local function ensureEsp(p)
    if esp[p] then return esp[p] end
    local e = {
        box = Drawing.new("Square"), name = Drawing.new("Text"), dist = Drawing.new("Text"),
        hp = Drawing.new("Square"), hpText = Drawing.new("Text"), tracer = Drawing.new("Line"), skel = {},
    }
    e.box.Thickness = 1; e.box.Filled = false
    e.name.Size = 13; e.name.Center = true; e.name.Outline = true
    e.dist.Size = 11; e.dist.Center = true; e.dist.Outline = true
    e.hp.Thickness = 1; e.hp.Filled = true
    e.hpText.Size = 10; e.hpText.Center = true; e.hpText.Outline = true
    e.tracer.Thickness = 1
    for i = 1, #SKELETON_LINKS_R15 do e.skel[i] = Drawing.new("Line"); e.skel[i].Thickness = 1 end
    esp[p] = e; return e
end

local function chamsFor(p, on)
    local c = p.Character; if not c then return end
    local h = c:FindFirstChildOfClass("Highlight")
    if on then
        if not h then h = Instance.new("Highlight", c); h.Name = "MM_Chams" end
        h.FillColor = ACCENT; h.OutlineColor = ACCENT2
        h.FillTransparency = S.espFill and 0.4 or 1
        h.OutlineTransparency = S.espOutline and 0 or 1
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    elseif h and h.Name == "MM_Chams" then h:Destroy() end
end

local function applyChinaHat(p, on)
    local c = p.Character; if not c then return end
    local head = c:FindFirstChild("Head"); if not head then return end
    local tag = c:FindFirstChild("MM_Hat")
    if on then
        if tag then return end
        local cone = Instance.new("Part", c); cone.Name = "MM_Hat"; cone.Size = Vector3.new(2,1,2); cone.CanCollide = false; cone.Anchored = false; cone.BrickColor = BrickColor.new("Bright red"); cone.Material = Enum.Material.Neon
        local mesh = Instance.new("SpecialMesh", cone); mesh.MeshType = Enum.MeshType.FileMesh; mesh.MeshId = "rbxasset://fonts/cone.mesh"; mesh.Scale = Vector3.new(1,2,1)
        local weld = Instance.new("Weld", cone); weld.Part0 = head; weld.Part1 = cone; weld.C0 = CFrame.new(0, 1.5, 0)
    else
        if tag then tag:Destroy() end
    end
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
        if S.espEnabled and hrp and hum and hum.Health > 0 and lpHrp then
            dist = (hrp.Position - lpHrp.Position).Magnitude
        end
        if S.espEnabled and hrp and hum and hum.Health > 0 and dist <= S.renderDist then
            local top, on = Cam:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
            local bot = Cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
            if on then
                local h = bot.Y - top.Y
                local w = h * 0.5
                local color = ACCENT
                if S.espBoxType == "Full" then
                    e.box.Size = Vector2.new(w, h); e.box.Position = Vector2.new(top.X - w/2, top.Y)
                    e.box.Color = color; e.box.Rotation = S.espRotate and ((tick()*30)%360) or 0
                    e.box.Visible = true
                else e.box.Visible = false end
                e.name.Position = Vector2.new(top.X, top.Y - 16); e.name.Text = p.Name; e.name.Color = color; e.name.Visible = S.espName
                e.dist.Position = Vector2.new(top.X, bot.Y + 2); e.dist.Text = string.format("%dm", math.floor(dist)); e.dist.Color = Color3.new(1,1,1); e.dist.Visible = S.espDistance
                if S.espHealthBar then
                    local hpRel = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                    e.hp.Size = Vector2.new(3, h * hpRel); e.hp.Position = Vector2.new(top.X - w/2 - 6, top.Y + h*(1-hpRel))
                    e.hp.Color = Color3.fromRGB(120*(1-hpRel)+20, 220*hpRel, 90); e.hp.Visible = true
                else e.hp.Visible = false end
                e.hpText.Position = Vector2.new(top.X - w/2 - 14, top.Y + h/2 - 4); e.hpText.Text = tostring(math.floor(hum.Health)); e.hpText.Color = Color3.new(1,1,1); e.hpText.Visible = S.espHealthText
                for i, link in ipairs(SKELETON_LINKS_R15) do
                    local a, b = c:FindFirstChild(link[1]), c:FindFirstChild(link[2])
                    local line = e.skel[i]
                    if S.espSkeleton and a and b then
                        local pa = Cam:WorldToViewportPoint(a.Position)
                        local pb = Cam:WorldToViewportPoint(b.Position)
                        line.From = Vector2.new(pa.X, pa.Y); line.To = Vector2.new(pb.X, pb.Y); line.Color = color; line.Visible = true
                    else line.Visible = false end
                end
            end
        else
            e.box.Visible = false; e.name.Visible = false; e.dist.Visible = false; e.hp.Visible = false; e.hpText.Visible = false; e.tracer.Visible = false
            for _, l in ipairs(e.skel) do l.Visible = false end
        end
        chamsFor(p, S.espChams and hrp ~= nil and dist <= S.renderDist)
        applyChinaHat(p, S.espChinaHat and hrp ~= nil)
        if hrp then
            if S.hitboxExpand then
                hrp.Size = Vector3.new(S.hitboxSize, S.hitboxSize, S.hitboxSize)
                hrp.Transparency = S.hitboxVisual and 0.6 or 1
                hrp.BrickColor = BrickColor.new("Really red"); hrp.Material = Enum.Material.ForceField; hrp.CanCollide = false
            elseif hrp.Size ~= saved.hrpSize then
                hrp.Size = saved.hrpSize; hrp.Transparency = 1
            end
        end
    end
end)

local function findBall()
    local b = Workspace:FindFirstChild("Balls")
    if b then for _, x in ipairs(b:GetChildren()) do if x:IsA("BasePart") then return x end end end
    for _, x in ipairs(Workspace:GetDescendants()) do
        if x:IsA("BasePart") and x.Name:lower() == "ball" then return x end
    end
    return nil
end

local ballEsp = Drawing.new("Circle"); ballEsp.Thickness = 2; ballEsp.NumSides = 32; ballEsp.Color = Color3.fromRGB(255,120,120); ballEsp.Filled = false; ballEsp.Visible = false

local parryCooldown = 0
RS.Heartbeat:Connect(function()
    local ball = findBall()
    ballEsp.Visible = S.bbBallEsp and ball ~= nil
    if S.bbBallEsp and ball then
        local p, on = Cam:WorldToViewportPoint(ball.Position)
        if on then ballEsp.Position = Vector2.new(p.X, p.Y); ballEsp.Radius = 12 else ballEsp.Visible = false end
    end
    if not S.bbAutoParry or not ball or not LP.Character then return end
    local hrp = LP.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local d = (ball.Position - hrp.Position).Magnitude
    local dy = math.abs(ball.Position.Y - hrp.Position.Y)
    if d <= S.bbParryDist and dy <= S.bbParryHeight and tick() - parryCooldown > 0.15 then
        parryCooldown = tick()
        local fired = false
        for _, path in ipairs({"ParryButtonPress","ParryRemote","Parry","BallEvents"}) do
            local r = game:GetService("ReplicatedStorage"):FindFirstChild(path, true)
            if r and r:IsA("RemoteEvent") then r:FireServer(); fired = true; break end
        end
        if not fired then
            pcall(function()
                local vim = game:GetService("VirtualInputManager")
                vim:SendKeyEvent(true, Enum.KeyCode.F, false, game)
                task.wait(0.03)
                vim:SendKeyEvent(false, Enum.KeyCode.F, false, game)
            end)
        end
    end
end)

local function hookChar(c)
    local h = c:WaitForChild("Humanoid")
    RS.Heartbeat:Connect(function()
        if S.speedOn then h.WalkSpeed = S.walkspeed else h.WalkSpeed = 16 end
    end)
end
LP.CharacterAdded:Connect(hookChar); if LP.Character then hookChar(LP.Character) end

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

local hidden = false
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        hidden = not hidden
        if hidden then tw(win, 0.4, {Size = UDim2.new(0,0,0,0)}, Enum.EasingStyle.Back, Enum.EasingDirection.In); tw(blur, 0.4, {Size = 0})
        else tw(win, 0.5, {Size = UDim2.new(0, 620, 0, 480)}, Enum.EasingStyle.Back); tw(blur, 0.5, {Size = 14}) end
    end
end)

task.delay(0.3, function() notify("MOTION · matrix", "RightShift · toggle ui") end)
print("[motion:matrix] loaded")
