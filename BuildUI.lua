local starterGui=game:GetService("StarterGui")
local old=starterGui:FindFirstChild("ChromaticHUD")
if old then old:Destroy() end
local gui=Instance.new("ScreenGui")
gui.Name="ChromaticHUD";gui.ResetOnSpawn=false;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.ClipToDeviceSafeArea=true
gui.Parent=starterGui

local ink=Color3.fromRGB(28,32,52)
local card=Color3.fromRGB(45,51,76)
local white=Color3.fromRGB(250,246,255)
local muted=Color3.fromRGB(192,200,224)
local mint=Color3.fromRGB(129,235,198)
local gold=Color3.fromRGB(255,215,133)
local lavender=Color3.fromRGB(186,167,255)
local coral=Color3.fromRGB(250,123,157)
local function rounded(object,radius)
    local corner=Instance.new("UICorner",object);corner.CornerRadius=UDim.new(0,radius or 10)
end
local function stroke(object,color,transparency)
    local outline=Instance.new("UIStroke",object);outline.Name="Outline";outline.Color=color or lavender
    outline.Thickness=1;outline.Transparency=transparency or .6;outline.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    return outline
end
local function frame(parent,name,size,pos,color,radius)
    local f=Instance.new("Frame");f.Name=name;f.Size=size;f.Position=pos;f.BackgroundColor3=color or ink
    f.BorderSizePixel=0;rounded(f,radius);f.Parent=parent;return f
end
local function label(parent,name,text,size,pos,font,color,weight)
    local l=Instance.new("TextLabel");l.Name=name;l.Text=text;l.Size=size;l.Position=pos
    l.Font=weight or Enum.Font.GothamBold;l.TextSize=font;l.TextColor3=color or white;l.BackgroundTransparency=1
    l.TextXAlignment=Enum.TextXAlignment.Left;l.TextWrapped=true;l.Active=false;l.Parent=parent;return l
end
local function button(parent,name,text,size,pos)
    local b=Instance.new("TextButton");b.Name=name;b.Text=text;b.Size=size;b.Position=pos;b.BackgroundColor3=card
    b.BorderSizePixel=0;b.Font=Enum.Font.GothamBold;b.TextSize=14;b.TextColor3=white;b.TextWrapped=true
    b.Selectable=true;rounded(b,10);stroke(b,lavender,.84);b.Parent=parent;return b
end
local function scale(parent) local s=Instance.new("UIScale",parent);s.Name="Scale" end
local function surface(parent,name,size,pos)
    local f=frame(parent,name,size,pos,ink,15);f.BackgroundTransparency=.06;stroke(f,lavender,.68);return f
end
local function gradient(object,first,second,rotation)
    local g=Instance.new("UIGradient",object);g.Color=ColorSequence.new(first,second);g.Rotation=rotation or 0
end

-- Original miniature tool models, rendered directly inside the interface.
local function icon(parent,name,kind,size,pos)
    local v=Instance.new("ViewportFrame");v.Name=name;v.Size=size;v.Position=pos;v.BackgroundTransparency=1
    v.Active=false;v.Ambient=Color3.fromRGB(165,162,195);v.LightColor=Color3.fromRGB(255,247,231)
    v.LightDirection=Vector3.new(-1,-2,-1);v.Parent=parent
    local model=Instance.new("WorldModel",v);model.Name="IconModel"
    local function piece(name,dimensions,position,color,shape,rotation)
        local p=Instance.new(shape=="Wedge" and "WedgePart" or "Part")
        p.Name=name;p.Size=dimensions;p.CFrame=CFrame.new(position)*(rotation or CFrame.identity)
        p.Color=color;p.Material=Enum.Material.SmoothPlastic;p.Anchored=true;p.CanCollide=false
        if p:IsA("Part") and shape then p.Shape=shape end
        p.Parent=model;return p
    end
    local V=Vector3.new
    local metal=Color3.fromRGB(225,232,245)
    local dark=Color3.fromRGB(89,83,132)
    if kind=="Paint" then
        local angle=CFrame.Angles(0,0,-.65)
        piece("Handle",V(.35,1.55,.35),V(.37,.3,0),gold,Enum.PartType.Cylinder,angle*CFrame.Angles(0,0,math.pi/2))
        piece("Ferrule",V(.56,.4,.36),V(-.12,-.23,0),metal,nil,angle)
        piece("Bristles",V(.65,.7,.48),V(-.39,-.56,0),coral,Enum.PartType.Ball,angle)
        piece("Pigment",V(.38,.38,.38),V(-.8,-.95,0),coral,Enum.PartType.Ball)
    elseif kind=="Structure" then
        for i=0,2 do
            piece("Block",V(1.55,.44,.85),V(0,-.57+i*.48,0),i==1 and lavender or Color3.fromRGB(119,142,246))
        end
        piece("Cap",V(1.67,.12,.97),V(0,.68,0),metal)
    elseif kind=="Ramp" then
        piece("Ramp",V(1.55,1.35,2.05),V(0,-.06,0),mint,"Wedge")
        piece("Edge",V(1.62,.13,.16),V(0,-.7,.92),metal)
    elseif kind=="Bridge" then
        for _,x in {-1.0,1.0} do
            piece("Pillar",V(.38,1.14,.84),V(x,-.52,0),dark)
            piece("Landing",V(.68,.25,1.0),V(x,.14,0),lavender)
        end
        for i=-2,2 do piece("Plank",V(.38,.22,.73),V(i*.38,.28,0),Color3.fromRGB(100,217,246)) end
    elseif kind=="Sculpture" then
        piece("Base",V(1.65,.3,1.36),V(0,-.79,0),dark)
        piece("Weight",V(1.13,1.08,1.13),V(0,-.04,0),lavender,nil,CFrame.Angles(.2,.65,.15))
        piece("Crown",V(.55,.55,.55),V(.13,.81,0),gold,nil,CFrame.Angles(.25,.8,.4))
    elseif kind=="Bounce" then
        piece("Base",V(.29,1.95,1.95),V(0,-.65,0),dark,Enum.PartType.Cylinder,CFrame.Angles(0,0,math.pi/2))
        piece("Pad",V(.26,1.7,1.7),V(0,-.39,0),coral,Enum.PartType.Cylinder,CFrame.Angles(0,0,math.pi/2))
        for i=0,2 do
            piece("Arrow",V(.32,.32,.32),V(0,.1+i*.34,0),gold,nil,CFrame.Angles(0,0,math.pi/4))
        end
    elseif kind=="Coin" then
        local rotation=CFrame.Angles(0,math.pi/2,0)
        piece("Coin",V(.32,1.78,1.78),V(0,0,0),gold,Enum.PartType.Cylinder,rotation)
        piece("Face",V(.36,1.35,1.35),V(0,0,0),Color3.fromRGB(247,179,80),Enum.PartType.Cylinder,rotation)
        piece("Mark",V(.5,.65,.15),V(0,0,.28),white,nil,CFrame.Angles(0,0,math.pi/4))
    elseif kind=="Gem" then
        piece("Gem",V(1.25,1.25,1.25),V(0,0,0),gold,nil,CFrame.Angles(.65,.35,.68))
        piece("Shine",V(.35,.35,.35),V(-.65,.63,.18),white,nil,CFrame.Angles(0,0,.6))
    elseif kind=="Clock" then
        local r=CFrame.Angles(0,math.pi/2,0)
        piece("Clock",V(.45,1.58,1.58),V(0,-.04,0),lavender,Enum.PartType.Cylinder,r)
        piece("Dial",V(.47,1.26,1.26),V(0,-.04,.03),white,Enum.PartType.Cylinder,r)
        piece("Hand",V(.12,.52,.13),V(0,.2,.28),dark)
        piece("Hand",V(.43,.12,.13),V(.18,-.04,.28),dark)
        piece("Button",V(.44,.24,.44),V(0,.91,0),gold)
    end
    local camera=Instance.new("Camera",v);camera.Name="IconCamera";camera.FieldOfView=25
    camera.CFrame=CFrame.lookAt(V(3.1,2.1,5.1),V(0,0,0));v.CurrentCamera=camera
    return v
end

local stats=surface(gui,"Stats",UDim2.fromOffset(280,113),UDim2.fromOffset(14,10));scale(stats)
local title=label(stats,"Title","CHROMATIC ISLES",UDim2.fromOffset(254,19),UDim2.fromOffset(13,7),14,lavender)
label(stats,"Level","NV. 1  •  R0",UDim2.fromOffset(88,19),UDim2.fromOffset(180,7),12,muted).TextXAlignment=Enum.TextXAlignment.Right
icon(stats,"CoinIcon","Coin",UDim2.fromOffset(31,31),UDim2.fromOffset(8,26))
label(stats,"Balance","150",UDim2.fromOffset(111,29),UDim2.fromOffset(41,27),20,gold)
icon(stats,"StarIcon","Gem",UDim2.fromOffset(29,29),UDim2.fromOffset(157,28))
label(stats,"Stars","0 / 65",UDim2.fromOffset(80,29),UDim2.fromOffset(187,27),17,white)
label(stats,"Ink","Pigmento   100 / 100",UDim2.fromOffset(254,19),UDim2.fromOffset(13,57),13,white)
local bar=frame(stats,"Bar",UDim2.fromOffset(254,9),UDim2.fromOffset(13,77),Color3.fromRGB(62,69,94),5)
local fill=frame(bar,"Fill",UDim2.fromScale(1,1),UDim2.new(),Color3.new(1,1,1),5)
gradient(fill,Color3.fromRGB(112,157,255),mint,0)
label(stats,"Mission","Fase 1  •  Marcas 0/2",UDim2.fromOffset(254,20),UDim2.fromOffset(13,89),12,muted)

local nav=surface(gui,"Navigation",UDim2.fromOffset(584,44),UDim2.new(1,-14,0,10));nav.AnchorPoint=Vector2.new(1,0);scale(nav)
local navNames={"Ateliê","Melhorias","Mochila","Galeria","Fases","Renasc.","Loja","Guia"}
for i,n in navNames do
    local b=button(nav,"Tab"..i,n,UDim2.fromOffset(68,34),UDim2.fromOffset(6+(i-1)*72,5))
    b.TextSize=12
    if n=="Loja" then b.TextColor3=gold elseif n=="Guia" then b.TextColor3=mint end
end
local menu=button(gui,"MenuToggle","Menu",UDim2.fromOffset(88,42),UDim2.new(1,-12,0,10))
menu.AnchorPoint=Vector2.new(1,0);menu.Visible=false

local stageCard=surface(gui,"StageCard",UDim2.fromOffset(264,66),UDim2.new(1,-14,0,64))
stageCard.AnchorPoint=Vector2.new(1,0);scale(stageCard)
label(stageCard,"Caption","FASE ATUAL",UDim2.fromOffset(240,16),UDim2.fromOffset(12,5),10,lavender)
label(stageCard,"NameLabel","Ateliê dos iniciantes",UDim2.fromOffset(240,24),UDim2.fromOffset(12,19),15,white)
label(stageCard,"Objective","0/2 marcas  •  0/2 estrelas",UDim2.fromOffset(240,19),UDim2.fromOffset(12,44),12,muted)

local trial=surface(gui,"Trial",UDim2.fromOffset(270,79),UDim2.new(.5,0,0,10))
trial.AnchorPoint=Vector2.new(.5,0);scale(trial);trial.Visible=false
icon(trial,"ClockIcon","Clock",UDim2.fromOffset(52,52),UDim2.fromOffset(8,6))
label(trial,"Caption","CIRCUITO",UDim2.fromOffset(108,17),UDim2.fromOffset(62,8),12,lavender)
label(trial,"Time","00s",UDim2.fromOffset(100,30),UDim2.fromOffset(62,24),24,white)
label(trial,"Progress","0/3 marcas",UDim2.fromOffset(105,28),UDim2.fromOffset(153,25),13,mint).TextXAlignment=Enum.TextXAlignment.Right
local trialBar=frame(trial,"Bar",UDim2.fromOffset(246,6),UDim2.fromOffset(12,63),card,4)
frame(trialBar,"Fill",UDim2.fromScale(1,1),UDim2.new(),mint,4)

local tools=surface(gui,"Tools",UDim2.fromOffset(614,122),UDim2.new(.5,0,1,-12));tools.AnchorPoint=Vector2.new(.5,1);scale(tools)
local modes=frame(tools,"Modes",UDim2.fromOffset(598,72),UDim2.fromOffset(8,7),ink);modes.BackgroundTransparency=1
local toolAssets={"Paint","Structure","Ramp","Bridge","Sculpture","Bounce"}
local toolNames={"Tinta","Estrutura","Rampa","Ponte","Escultura","Impulso"}
for i,n in toolNames do
    local b=button(modes,"Mode"..i,"",UDim2.fromOffset(94,68),UDim2.fromOffset((i-1)*100,0))
    b.Outline.Thickness=2
    icon(b,"ToolIcon",toolAssets[i],UDim2.fromOffset(50,43),UDim2.fromOffset(22,2))
    local name=label(b,"NameLabel",n,UDim2.fromOffset(88,20),UDim2.fromOffset(3,45),13,white)
    name.TextXAlignment=Enum.TextXAlignment.Center
    local key=label(b,"Key",tostring(i),UDim2.fromOffset(14,15),UDim2.fromOffset(5,3),11,muted)
    key.TextXAlignment=Enum.TextXAlignment.Center
    local lock=label(b,"Lock","",UDim2.fromOffset(31,17),UDim2.fromOffset(59,3),10,gold)
    lock.TextXAlignment=Enum.TextXAlignment.Right
end
local ctr=frame(tools,"Controls",UDim2.fromOffset(598,35),UDim2.fromOffset(8,80),ink);ctr.BackgroundTransparency=1
for i,o in {{"Color","Cor: Coral"},{"Size","Pincel: P"},{"Space","3D: Auto"},{"Draw","Desenhar ON"},{"Erase","Borracha"},{"Undo","Desfazer"}} do
    button(ctr,o[1],o[2],UDim2.fromOffset(96,34),UDim2.fromOffset((i-1)*100,0)).TextSize=12
end
local hint=label(gui,"Hint","Arraste para pintar",UDim2.fromOffset(614,30),UDim2.new(.5,0,1,-141),13,white)
hint.AnchorPoint=Vector2.new(.5,1);hint.TextXAlignment=Enum.TextXAlignment.Center;hint.BackgroundColor3=ink;hint.BackgroundTransparency=.14
rounded(hint,10);stroke(hint,lavender,.8)

local panel=surface(gui,"Panel",UDim2.new(.9,0,.79,0),UDim2.fromScale(.5,.49))
panel.AnchorPoint=Vector2.new(.5,.5);panel.Visible=false;panel.ZIndex=10;panel.Active=true;panel.BackgroundTransparency=0
panel.SelectionGroup=true
panel.SelectionBehaviorUp=Enum.SelectionBehavior.Stop;panel.SelectionBehaviorDown=Enum.SelectionBehavior.Stop
panel.SelectionBehaviorLeft=Enum.SelectionBehavior.Stop;panel.SelectionBehaviorRight=Enum.SelectionBehavior.Stop
local limit=Instance.new("UISizeConstraint",panel);limit.MaxSize=Vector2.new(640,660)
label(panel,"Title","Ateliê",UDim2.new(1,-90,0,44),UDim2.fromOffset(18,5),23,white)
button(panel,"Close","Fechar",UDim2.fromOffset(64,34),UDim2.new(1,-76,0,11)).TextSize=12
local line=frame(panel,"Divider",UDim2.new(1,-32,0,1),UDim2.fromOffset(16,51),lavender,2);line.BackgroundTransparency=.65
local scroll=Instance.new("ScrollingFrame",panel);scroll.Name="Content";scroll.Size=UDim2.new(1,-24,1,-64);scroll.Position=UDim2.fromOffset(12,58)
scroll.BackgroundTransparency=1;scroll.BorderSizePixel=0;scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y;scroll.CanvasSize=UDim2.new()
scroll.ScrollBarThickness=5;scroll.ScrollBarImageColor3=lavender
local list=Instance.new("UIListLayout",scroll);list.Padding=UDim.new(0,8);list.SortOrder=Enum.SortOrder.LayoutOrder
local msg=label(gui,"Toast","",UDim2.fromOffset(480,44),UDim2.new(.5,0,1,-180),15,mint)
msg.AnchorPoint=Vector2.new(.5,1);msg.BackgroundColor3=ink;msg.BackgroundTransparency=.06;msg.TextXAlignment=Enum.TextXAlignment.Center
msg.Visible=false;msg.ZIndex=20;rounded(msg,12);stroke(msg,mint,.53)
starterGui.ScreenOrientation=Enum.ScreenOrientation.LandscapeSensor
return gui.Name
