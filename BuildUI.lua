local gui=Instance.new("ScreenGui"); gui.Name="ChromaticHUD"; gui.ResetOnSpawn=false; gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=game:GetService("StarterGui")
local bg=Color3.fromRGB(25,40,57); local card=Color3.fromRGB(42,66,82); local white=Color3.fromRGB(247,249,237); local lime=Color3.fromRGB(168,237,127); local muted=Color3.fromRGB(179,202,217)
local function rounded(o,r) local u=Instance.new("UICorner",o); u.CornerRadius=UDim.new(0,r or 10); return o end
local function frame(parent,name,size,pos,color)
    local f=Instance.new("Frame"); f.Name=name; f.Size=size; f.Position=pos; f.BackgroundColor3=color or bg; f.BorderSizePixel=0; rounded(f); f.Parent=parent; return f
end
local function label(parent,name,text,size,pos,font,color)
    local l=Instance.new("TextLabel"); l.Name=name; l.Text=text; l.Size=size; l.Position=pos; l.Font=Enum.Font.GothamBold; l.TextSize=font; l.TextColor3=color or white; l.BackgroundTransparency=1; l.TextXAlignment=Enum.TextXAlignment.Left; l.TextWrapped=true; l.Parent=parent; return l
end
local function button(parent,name,text,size,pos)
    local b=Instance.new("TextButton"); b.Name=name; b.Text=text; b.Size=size; b.Position=pos; b.BackgroundColor3=card; b.BorderSizePixel=0; b.Font=Enum.Font.GothamBold; b.TextSize=13; b.TextColor3=white; b.TextWrapped=true; rounded(b,8); b.Parent=parent; return b
end
local function scale(parent) local s=Instance.new("UIScale",parent); s.Name="Scale" end
local stats=frame(gui,"Stats",UDim2.fromOffset(322,126),UDim2.fromOffset(14,10)); scale(stats)
label(stats,"Title","CHROMATIC ISLES",UDim2.fromOffset(296,27),UDim2.fromOffset(13,5),20,lime)
label(stats,"Balance","150 moedas   •   0 estrelas   •   Nv. 1",UDim2.fromOffset(296,23),UDim2.fromOffset(13,35),14)
label(stats,"Ink","PIGMENTO   100 / 100",UDim2.fromOffset(296,21),UDim2.fromOffset(13,60),13,muted)
local bar=frame(stats,"Bar",UDim2.fromOffset(296,8),UDim2.fromOffset(13,82),card); frame(bar,"Fill",UDim2.fromScale(1,1),UDim2.new(),lime)
label(stats,"Mission","Primeiro traço  0/1",UDim2.fromOffset(296,28),UDim2.fromOffset(13,92),13,white)
local nav=frame(gui,"Navigation",UDim2.fromOffset(565,48),UDim2.fromOffset(14,144)); scale(nav)
for i,n in {"Ateliê","Melhorias","Mochila","Galeria","Fases","Renasc.","Loja"} do button(nav,"Tab"..i,n,UDim2.fromOffset(75,36),UDim2.fromOffset(6+(i-1)*80,6)) end
local tools=frame(gui,"Tools",UDim2.fromOffset(558,103),UDim2.new(.5,0,1,-12)); tools.AnchorPoint=Vector2.new(.5,1); scale(tools)
local modes=frame(tools,"Modes",UDim2.fromOffset(546,46),UDim2.fromOffset(6,5),bg); modes.BackgroundTransparency=1
for i,n in {"Tinta","Estrutura","Rampa","Ponte","Escultura","Impulso"} do button(modes,"Mode"..i,n,UDim2.fromOffset(85,42),UDim2.fromOffset((i-1)*91,1)) end
local ctr=frame(tools,"Controls",UDim2.fromOffset(546,46),UDim2.fromOffset(6,52),bg); ctr.BackgroundTransparency=1
for i,o in {{"Color","Cor: Coral"},{"Size","Pincel: P"},{"Draw","Desenhar ON"},{"Erase","Borracha"},{"Undo","Desfazer"}} do button(ctr,o[1],o[2],UDim2.fromOffset(104,42),UDim2.fromOffset((i-1)*110,1)) end
local hint=label(gui,"Hint","Arraste para pintar",UDim2.new(.8,0,0,28),UDim2.new(.5,0,1,-119),14,white); hint.AnchorPoint=Vector2.new(.5,1); hint.TextXAlignment=Enum.TextXAlignment.Center; hint.TextStrokeTransparency=.3
local panel=frame(gui,"Panel",UDim2.new(.84,0,.72,0),UDim2.fromScale(.5,.47)); panel.AnchorPoint=Vector2.new(.5,.5); panel.Visible=false; panel.ZIndex=10
local limit=Instance.new("UISizeConstraint",panel); limit.MaxSize=Vector2.new(590,600)
label(panel,"Title","Ateliê",UDim2.new(1,-80,0,38),UDim2.fromOffset(13,4),22,lime); button(panel,"Close","X",UDim2.fromOffset(42,36),UDim2.new(1,-51,0,5))
local scroll=Instance.new("ScrollingFrame",panel); scroll.Name="Content"; scroll.Size=UDim2.new(1,-18,1,-55); scroll.Position=UDim2.fromOffset(9,46); scroll.BackgroundTransparency=1; scroll.BorderSizePixel=0; scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; scroll.CanvasSize=UDim2.new(); scroll.ScrollBarThickness=5
local list=Instance.new("UIListLayout",scroll); list.Padding=UDim.new(0,6); list.SortOrder=Enum.SortOrder.LayoutOrder
local msg=label(gui,"Toast","",UDim2.new(.72,0,0,46),UDim2.new(.5,0,.68,0),16,lime); msg.AnchorPoint=Vector2.new(.5,.5); msg.BackgroundColor3=bg; msg.BackgroundTransparency=.13; msg.TextXAlignment=Enum.TextXAlignment.Center; msg.Visible=false; msg.ZIndex=20; rounded(msg)
game:GetService("StarterGui").ScreenOrientation=Enum.ScreenOrientation.LandscapeSensor
return gui.Name
