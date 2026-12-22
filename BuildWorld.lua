local world=Instance.new("Folder"); world.Name="ChromaticWorld"; world.Parent=workspace
local geometry=Instance.new("Folder",world); geometry.Name="Islands"
local stars=Instance.new("Folder",world); stars.Name="Stars"
local creations=Instance.new("Folder",world); creations.Name="Creations"
local props=Instance.new("Folder",world); props.Name="Props"
local function V(x,y,z) return Vector3.new(x,y,z) end
local function C(r,g,b) return Color3.fromRGB(r,g,b) end
local dark=C(47,59,82); local white=C(242,246,235); local mint=C(77,180,154)
local function part(parent,name,size,pos,color,material,collide,shape)
    local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=pos; p.Color=color; p.Material=material or Enum.Material.SmoothPlastic; p.Anchored=true; p.CanCollide=collide~=false; p.CanTouch=false; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    if shape then p.Shape=shape end; p.Parent=parent; return p
end
local function board(text,pos,w,color)
    local p=part(props,"Sign",V(w,5,.6),pos,color,nil,false)
    for _,face in {Enum.NormalId.Front,Enum.NormalId.Back} do local g=Instance.new("SurfaceGui",p); g.Face=face; g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud=30
        local t=Instance.new("TextLabel",g); t.Size=UDim2.fromScale(1,1); t.Text=text; t.TextColor3=white; t.BackgroundTransparency=1; t.Font=Enum.Font.GothamBold; t.TextScaled=true end
    return p
end
local function disk(parent,name,r,h,pos,color,material,collide)
    local p=part(parent,name,V(h,r*2,r*2),pos,color,material,collide,Enum.PartType.Cylinder); p.CFrame=CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2); return p
end
local function island(name,pos,size,top,stone)
    local m=Instance.new("Model",geometry); m.Name=name
    local p=part(m,"CreativeSurface",V(size.X,2,size.Z),pos-V(0,1,0),top,Enum.Material.Grass); p:SetAttribute("PaintSurface",true)
    part(m,"RockBase",V(size.X-3,7,size.Z-3),pos-V(0,5.3,0),stone,Enum.Material.Slate,false)
    part(m,"LowerRock",V(size.X*.76,5,size.Z*.74),pos-V(0,10.6,0),stone:Lerp(dark,.2),Enum.Material.Slate,false)
    part(m,"BottomRock",V(size.X*.46,5,size.Z*.44),pos-V(0,15,0),stone:Lerp(dark,.34),Enum.Material.Slate,false)
    m.PrimaryPart=p; return m
end
local function tree(parent,pos,color,scale)
    local m=Instance.new("Model",parent); m.Name="PrismTree"
    local trunk=part(m,"Trunk",V(1.3,6,1.3)*scale,pos+V(0,3,0)*scale,C(146,110,99),nil,false)
    for i,of in {V(0,7,0),V(2,5.9,0),V(-1.9,6.1,1.1)} do
        local s=part(m,"Canopy",V(5.5,5.2,5.1)*scale,pos+of*scale,color:Lerp(white,i*.09),nil,false,Enum.PartType.Ball); s.Orientation=V(0,i*35,0)
    end
    m.PrimaryPart=trunk
end
local function crystal(pos,color,scale)
    local m=Instance.new("Model",props); m.Name="PigmentCrystal"
    for i=1,3 do local off=V((i-2)*1.3,1.7,math.abs(i-2)*.6)*scale; local p=part(m,"Crystal",V(1.6,3.9,1.6)*scale,pos+off,color,Enum.Material.Glass,false); p.Orientation=V((i-2)*13,45+i*30,(i-2)*20) end
end
local function star(id,pos)
    local p=part(stars,"Star_"..id,V(2.4,2.4,2.4),pos,C(255,207,74),Enum.Material.Neon,false); p.Orientation=V(45,45,45); p:SetAttribute("StarId",id)
    local light=Instance.new("PointLight",p); light.Color=p.Color; light.Range=12; light.Brightness=.7
    local b=Instance.new("BillboardGui",p); b.Size=UDim2.fromOffset(70,31); b.StudsOffset=V(0,2.8,0); b.MaxDistance=0; b.AlwaysOnTop=false; b.Enabled=false
    local t=Instance.new("TextLabel",b); t.Size=UDim2.fromScale(1,1); t.BackgroundTransparency=1; t.Text="ESTRELA"; t.TextColor3=C(255,230,131); t.TextStrokeTransparency=.45; t.Font=Enum.Font.GothamBold; t.TextScaled=true
    return p
end
local base=island("Ateliê",V(0,0,0),V(100,0,88),C(134,210,179),C(105,139,163))
local plaza=part(geometry,"Plaza",V(56,.2,48),V(0,.1,0),C(230,229,203),Enum.Material.Sand); plaza:SetAttribute("PaintSurface",true)
for i=1,4 do local x=(i-2.5)*12; local tile=part(geometry,"PracticeTile",V(10,.24,10),V(x,.23,-16),({C(249,211,206),C(229,220,252),C(212,235,249),C(255,234,180)})[i]); tile:SetAttribute("PaintSurface",true) end
local spawn=Instance.new("SpawnLocation"); spawn.Name="AtelierSpawn"; spawn.Size=V(7,.25,7); spawn.Position=V(0,.3,11); spawn.Transparency=1; spawn.Anchored=true; spawn.CanCollide=false; spawn.Neutral=true; spawn.Duration=0; spawn.Parent=world
board("CHROMATIC ISLES  /  ATELIÊ",V(0,6,33),35,C(58,90,113))
board("PINTE • CRIE • EXPLORE",V(0,5,-26),26,mint)
local fountain=disk(props,"FountainBase",6,1,V(0,.6,-4),C(74,122,144),nil,false)
disk(props,"FountainBowl",4.5,.6,V(0,1.4,-4),C(129,219,219),Enum.Material.Glass,false)
for i=1,6 do local a=i*math.pi/3; local p=part(props,"PigmentJet",V(.6,3.5,.6),V(math.cos(a)*2,2.8,-4+math.sin(a)*2),({C(250,99,117),C(255,202,82),C(72,191,240)})[(i-1)%3+1],Enum.Material.Neon,false); p.Orientation=V(15*math.sin(a),0,15*math.cos(a)) end
local stem=part(props,"PigmentCore",V(2,3.8,2),V(0,3,-4),C(255,192,88),Enum.Material.Neon,false); stem.Orientation=V(45,45,45)
for _,p in {V(-37,0,-23),V(38,0,-18),V(-39,0,22),V(39,0,24)} do tree(props,p,C(81,181,156),1.1) end
for _,p in {V(-24,0,28),V(24,0,28),V(-44,0,1),V(44,0,3)} do crystal(p,C(114,197,255),.85) end
star(1,V(-22,2,-10)); star(2,V(23,2,-12)); star(3,V(-35,2,29)); star(4,V(34,2,29))
local zones={{"Bosque Prisma",V(-92,2,-22),V(60,0,62),C(149,201,132),C(111,145,155),C(243,169,104)}, {"Costa Coral",V(91,6,-12),V(60,0,61),C(250,192,169),C(166,126,164),C(240,133,180)}, {"Jardim Celeste",V(2,9,-94),V(69,0,51),C(178,186,243),C(112,120,177),C(160,131,231)}, {"Observatório",V(4,26,-159),V(49,0,50),C(129,208,231),C(80,115,159),C(93,179,230)}}
for i,z in zones do
    local name,pos,size,top,stone,accent=table.unpack(z); local m=island(name,pos,size,top,stone)
    board(name,pos+V(0,5,size.Z*.32),25,stone)
    for j=1,5 do local a=j*math.pi*2/5; tree(m,pos+V(math.cos(a)*size.X*.32,0,math.sin(a)*size.Z*.32),accent,.8); crystal(pos+V(math.cos(a+.35)*size.X*.38,0,math.sin(a+.35)*size.Z*.38),accent,.7) end
    for j=1,3 do local offset=V((j-2)*14,2,(j%2==0 and -1 or 1)*10); star(4+(i-1)*3+j,pos+offset) end
    local pedestal=disk(m,"Pedestal",6,1.4,pos+V(0,.7,0),stone,nil,true); pedestal:SetAttribute("PaintSurface",true)
    local tower=part(m,"Prism",V(4,8,4),pos+V(0,5,0),accent,Enum.Material.Glass,false); tower.Orientation=V(0,45,0)
    task.wait()
end
-- Short stepping stones introduce the aerial route; the remaining gaps invite player-built bridges.
for i,pos in {V(-56,1,-14),V(56,3,-10),V(0,4,-58),V(1,5.5,-67),V(2,15,-128),V(3,20,-137)} do
    local p=disk(geometry,"FloatingStep",4.4,1.8,pos,C(217,220,236),Enum.Material.Slate,true); p:SetAttribute("PaintSurface",true)
    star(16+i,pos+V(0,2.7,0))
end
local recycle=part(props,"Recycler",V(8,4,5),V(28,2,12),C(60,112,122)); board("RECICLAGEM DE ARTE",V(28,5,12),19,C(49,94,111))
local prompt=Instance.new("ProximityPrompt",recycle); prompt.Name="RecyclePrompt"; prompt.ActionText="Reciclar última criação"; prompt.ObjectText="Ateliê"; prompt.RequiresLineOfSight=false; prompt.MaxActivationDistance=13
local lighting=game:GetService("Lighting"); lighting.ClockTime=14.5; lighting.Brightness=2.5; lighting.Ambient=C(129,142,163); lighting.OutdoorAmbient=C(161,179,191); lighting.GlobalShadows=true
local at=Instance.new("Atmosphere",lighting); at.Density=.19; at.Color=C(196,228,255); at.Decay=C(230,218,250); at.Haze=.4
local cc=Instance.new("ColorCorrectionEffect",lighting); cc.Saturation=.12; cc.Contrast=.08
local bloom=Instance.new("BloomEffect",lighting); bloom.Intensity=.15; bloom.Size=24; bloom.Threshold=1.25
game:GetService("StarterPlayer").CharacterWalkSpeed=20; game:GetService("StarterPlayer").CharacterUseJumpPower=true; game:GetService("StarterPlayer").CharacterJumpPower=55
for _,p in workspace:GetChildren() do if p.Name=="Baseplate" or p.Name=="SpawnLocation" then p:Destroy() end end
return {world=world.Name,stars=#stars:GetChildren(),parts=#world:GetDescendants()}
