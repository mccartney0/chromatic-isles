-- Builds three new themed worlds and reusable pigment crystal stations.
local catalogModule=game.ReplicatedStorage.ChromaticCatalog:Clone()
catalogModule.Parent=game.ReplicatedStorage
local C=require(catalogModule)
catalogModule:Destroy()
local world=workspace.ChromaticWorld
local oldTraining=world:FindFirstChild("Training")
if oldTraining then oldTraining:Destroy() end
for _,name in {"RebirthWorlds","PigmentNodes"} do
    local old=world:FindFirstChild(name)
    if old then old:Destroy() end
end
local oldGeometry=world.Islands:FindFirstChild("RebirthWorlds")
if oldGeometry then oldGeometry:Destroy() end
local decoration=Instance.new("Folder",world); decoration.Name="RebirthWorlds"
local geometry=Instance.new("Folder",world.Islands); geometry.Name="RebirthWorlds"
local nodes=Instance.new("Folder",world); nodes.Name="PigmentNodes"
local function block(parent,name,pos,size,color,material,collision)
    local part=Instance.new("Part"); part.Name=name; part.Position=pos; part.Size=size; part.Color=color
    part.Material=material; part.Anchored=true; part.CanCollide=collision; part.CanQuery=collision; part.CanTouch=false; part.Parent=parent
    return part
end
local function sign(part,text,color,distance)
    local gui=Instance.new("BillboardGui",part); gui.Size=UDim2.fromOffset(165,44); gui.StudsOffset=Vector3.new(0,2,0); gui.MaxDistance=20; gui.AlwaysOnTop=false; gui.Enabled=false
    local label=Instance.new("TextLabel",gui); label.Name="Label"; label.Size=UDim2.fromScale(1,1); label.BackgroundColor3=Color3.fromRGB(25,40,57); label.BackgroundTransparency=.12
    label.TextColor3=color; label.Text=text; label.TextScaled=true; label.Font=Enum.Font.GothamBold
    local corner=Instance.new("UICorner",label); corner.CornerRadius=UDim.new(0,8)
    return label
end
local themes={
    {top=Color3.fromRGB(117,222,215),rock=Color3.fromRGB(59,123,151),accent=Color3.fromRGB(122,245,255),material=Enum.Material.Glass},
    {top=Color3.fromRGB(215,158,100),rock=Color3.fromRGB(114,66,82),accent=Color3.fromRGB(255,188,87),material=Enum.Material.Neon},
    {top=Color3.fromRGB(155,132,226),rock=Color3.fromRGB(73,61,133),accent=Color3.fromRGB(240,148,255),material=Enum.Material.Neon},
}
local function island(parent,name,pos,size,theme)
    local m=Instance.new("Model",parent); m.Name=name
    local surface=block(m,"PaintSurface",pos-Vector3.new(0,1,0),Vector3.new(size.X,2,size.Z),theme.top,Enum.Material.SmoothPlastic,true)
    surface:SetAttribute("PaintSurface",true);m.PrimaryPart=surface
    block(m,"UpperCliff",pos-Vector3.new(0,5,0),Vector3.new(size.X-2,6,size.Z-2),theme.rock,Enum.Material.Slate,false)
    block(m,"LowerCliff",pos-Vector3.new(0,10,0),Vector3.new(size.X*.72,5,size.Z*.7),theme.rock:Lerp(Color3.fromRGB(39,45,75),.27),Enum.Material.Slate,false)
    for j=1,3 do
        local offset=Vector3.new((j-2)*size.X*.24,3,-size.Z*.37)
        local crystal=block(decoration,"SculptedCrystal",pos+offset,Vector3.new(2.4,5+j,2.4),theme.accent,theme.material,false)
        crystal.Orientation=Vector3.new(8*j,38+j*23,-12*j)
    end
    return m
end
local function star(id,pos,requiredRebirth)
    local previous=world.Stars:FindFirstChild("Star_"..id)
    if previous then previous:Destroy() end
    local marker=world.Stars.Star_1:Clone(); marker.Name="Star_"..id
    marker:SetAttribute("StarId",id); marker:SetAttribute("RequiredRebirth",requiredRebirth); marker.Position=pos; marker.Parent=world.Stars
end
for i=9,#C.Stages do
    local stage=C.Stages[i];local theme=themes[stage.rebirth]
    local group=Instance.new("Folder",geometry); group.Name="Stage_"..i
    local center=stage.center
    island(group,"Entrance",center+Vector3.new(-45,0,0),Vector3.new(46,2,63),theme)
    island(group,"Workshop",center+Vector3.new(5,0,0),Vector3.new(36,2,63),theme)
    island(group,"Sanctuary",center+Vector3.new(66,0,0),Vector3.new(36,2,63),theme)
    local beacon=block(decoration,"WorldBeacon",center+Vector3.new(-45,5,24),Vector3.new(1,6,1),theme.accent,theme.material,false)
    sign(beacon,stage.name,theme.accent,150)
    star(stage.stars[1],center+Vector3.new(-54,2,-20),stage.rebirth)
    star(stage.stars[2],center+Vector3.new(8,2,20),stage.rebirth)
    if i==10 or i==14 then
        local height=i==14 and 9 or 6
        island(group,"ElevatedPrism",center+Vector3.new(66,height,-35),Vector3.new(16,2,13),theme)
        star(stage.stars[3],center+Vector3.new(66,height+2,-35),stage.rebirth)
    else star(stage.stars[3],center+Vector3.new(73,2,20),stage.rebirth) end
    for j,target in stage.targets do
        local key="Stage_"..i.."_"..j
        local old=world.StageMarkers:FindFirstChild(key); if old then old:Destroy() end
        local marker=block(world.StageMarkers,key,target+Vector3.new(0,.1,0),Vector3.new(.14,9,9),Color3.fromRGB(255,193,76),Enum.Material.Neon,false)
        marker.Shape=Enum.PartType.Cylinder; marker.CFrame=CFrame.new(marker.Position)*CFrame.Angles(0,0,math.pi/2); marker.Transparency=.45
        sign(marker,C.Modes[C.TargetMode(stage,j)].name.." - "..j.."/"..#stage.targets,Color3.fromRGB(255,239,187),75)
    end
end
for i,stage in C.Stages do
    for j=1,2 do
        local point=stage.targets[j]+Vector3.new(0,1.4,6)
        local node=block(nodes,"Crystal_"..i.."_"..j,point,Vector3.new(2,2.8,2),Color3.fromRGB(89,230,213),Enum.Material.Glass,false)
        node.Shape=Enum.PartType.Ball; node:SetAttribute("Stage",i)
        local prompt=Instance.new("ProximityPrompt",node); prompt.Name="Prompt"; prompt.ActionText="Destilar pigmento"; prompt.ObjectText="Cristal cromático"
        prompt.HoldDuration=.65; prompt.MaxActivationDistance=9; prompt.RequiresLineOfSight=false
        sign(node,"CRISTAL",Color3.fromRGB(136,240,221),32)
    end
end
return {worlds=3,stages=#C.Stages,stars=#world.Stars:GetChildren(),markers=#world.StageMarkers:GetChildren(),nodes=#nodes:GetChildren()}
