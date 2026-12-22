-- Four authored vertical challenge courses with landmarks, real gaps and switch gates.
local module=game.ReplicatedStorage.ChromaticCatalog:Clone()
module.Parent=game.ReplicatedStorage
local C=require(module)
module:Destroy()
local world=workspace.ChromaticWorld
local function replaceFolder(parent,name)
    local old=parent:FindFirstChild(name); if old then old:Destroy() end
    local folder=Instance.new("Folder",parent); folder.Name=name; return folder
end
local geometry=replaceFolder(world.Islands,"AltitudeCourses")
local decor=replaceFolder(world,"AltitudeDecor")
local gates=replaceFolder(world,"ChallengeGates")
local goals=replaceFolder(world,"AltitudeGoals")
local function make(parent,name,pos,size,color,material,collide)
    local part=Instance.new("Part")
    part.Name=name; part.Size=size; part.Position=pos; part.Color=color
    part.Material=material; part.Anchored=true; part.CanCollide=collide; part.CanQuery=collide; part.CanTouch=false
    part.Parent=parent; return part
end
local function label(part,text,color,maxDistance)
    local gui=Instance.new("BillboardGui",part); gui.Size=UDim2.fromOffset(150,40); gui.StudsOffset=Vector3.new(0,2,0)
    gui.MaxDistance=20; gui.AlwaysOnTop=false; gui.Enabled=false
    local l=Instance.new("TextLabel",gui); l.Name="Label"; l.Size=UDim2.fromScale(1,1); l.Text=text; l.TextScaled=true
    l.TextColor3=color; l.Font=Enum.Font.GothamBold; l.BackgroundColor3=Color3.fromRGB(31,41,61); l.BackgroundTransparency=.15
    local corner=Instance.new("UICorner",l); corner.CornerRadius=UDim.new(0,8)
    return gui
end
local styles={
    {top=Color3.fromRGB(159,216,239),rock=Color3.fromRGB(75,111,157),accent=Color3.fromRGB(90,230,241)},
    {top=Color3.fromRGB(197,204,232),rock=Color3.fromRGB(77,83,128),accent=Color3.fromRGB(255,181,91)},
    {top=Color3.fromRGB(229,200,248),rock=Color3.fromRGB(111,87,163),accent=Color3.fromRGB(225,159,255)},
    {top=Color3.fromRGB(246,226,169),rock=Color3.fromRGB(120,101,176),accent=Color3.fromRGB(255,229,125)},
}
local function disk(parent,name,position,color,radius)
    local part=make(parent,name,position,Vector3.new(.1,radius*2,radius*2),color,Enum.Material.Neon,false)
    part.Shape=Enum.PartType.Cylinder; part.CFrame=CFrame.new(position)*CFrame.Angles(0,0,math.pi/2);part.Transparency=.35
    return part
end
for i=15,#C.Stages do
    local stage=C.Stages[i];local theme=styles[i-14]
    local folder=Instance.new("Folder",geometry);folder.Name="Stage_"..i
    for index,platform in stage.route do
        local m=Instance.new("Model",folder);m.Name="Terrace_"..index
        local pos=platform.pos;local size=platform.size
        local top=make(m,"CreativeSurface",pos-Vector3.new(0,1,0),size,theme.top,Enum.Material.SmoothPlastic,true)
        top:SetAttribute("PaintSurface",true);m.PrimaryPart=top
        make(m,"Stone",pos-Vector3.new(0,5,0),Vector3.new(size.X-2,8,size.Z-2),theme.rock,Enum.Material.Slate,false)
        local height=math.min(34,12+index*4)
        make(m,"Pillar",pos-Vector3.new(0,9+height/2,0),Vector3.new(size.X*.48,height,size.Z*.5),theme.rock:Lerp(Color3.fromRGB(39,47,85),.26),Enum.Material.Slate,false)
        -- Inset corner crystals keep the playable surfaces visibly open.
        for _,side in {-1,1} do
            local crystal=make(decor,"Finial",pos+Vector3.new(side*(size.X*.42),2,-size.Z*.42),Vector3.new(1.4,4,1.4),theme.accent,Enum.Material.Glass,false)
            crystal.Orientation=Vector3.new(7*side,45,10*side)
        end
        local cp=platform.checkpoint or pos
        local pad=disk(decor,"Checkpoint_"..i.."_"..index,cp+Vector3.new(0,.12,0),Color3.fromRGB(113,233,173),3.2)
        label(pad,"CHECKPOINT "..index.."/"..#stage.route,Color3.fromRGB(197,255,209),44)
        if platform.star then
            local old=world.Stars:FindFirstChild("Star_"..platform.star); if old then old:Destroy() end
            local star=world.Stars.Star_1:Clone()
            star.Name="Star_"..platform.star;star:SetAttribute("StarId",platform.star)
            star:SetAttribute("RequiredRebirth",stage.rebirth)
            star.Position=cp+Vector3.new(0,2,5);star.Parent=world.Stars
        end
    end
    for _,wall in stage.walls or {} do
        make(folder,"VerticalWall",wall.pos,wall.size,theme.rock,Enum.Material.Slate,true)
        local crest=make(decor,"WallTop",wall.pos+Vector3.new(0,wall.size.Y/2+.15,0),Vector3.new(wall.size.X+.2,.2,wall.size.Z),theme.accent,Enum.Material.Neon,false)
    end
    local entrance=make(decor,"EntranceMonument",stage.spawn+Vector3.new(0,3,10),Vector3.new(.8,6,.8),theme.accent,Enum.Material.Neon,false)
    label(entrance,stage.name.."   •   "..math.floor(stage.center.Y).."m",theme.accent,120)
    for j,recipe in stage.recipes do
        local key="Stage_"..i.."_"..j
        local previous=world.StageMarkers:FindFirstChild(key);if previous then previous:Destroy() end
        local target=stage.targets[j]
        local start=disk(world.StageMarkers,key,target+Vector3.new(0,.13,0),Color3.fromRGB(255,190,81),3.5)
        label(start,"A • "..C.Modes[C.TargetMode(stage,j)].name.." "..j,Color3.fromRGB(255,236,170))
        local finish=disk(goals,key.."_B",recipe.goal+Vector3.new(0,.18,0),Color3.fromRGB(98,204,255),3.2)
        label(finish,"B • DESTINO "..j,Color3.fromRGB(166,235,255))
        if recipe.weight then
            local midpoint=(target+recipe.goal)/2
            local plate=make(decor,"CounterweightPlate",midpoint+Vector3.new(0,.05,0),Vector3.new((recipe.goal-target).Magnitude+3,.1,7),Color3.fromRGB(210,144,82),Enum.Material.Metal,false)
            local gate=make(gates,key,recipe.gatePosition,recipe.gateSize,Color3.fromRGB(237,116,120),Enum.Material.Glass,true)
            gate.Transparency=.28
            label(gate,"PORTÃO • CONTRAPESO",Color3.fromRGB(255,196,193),65)
        end
    end
    local existing=world.PigmentNodes:FindFirstChild("Crystal_"..i.."_1"); if existing then existing:Destroy() end
    local node=make(world.PigmentNodes,"Crystal_"..i.."_1",stage.route[1].pos+Vector3.new(-5,1.5,7),Vector3.new(1.8,2.8,1.8),theme.accent,Enum.Material.Glass,false)
    node.Shape=Enum.PartType.Ball;node:SetAttribute("Stage",i)
    local prompt=Instance.new("ProximityPrompt",node);prompt.Name="Prompt";prompt.ActionText="Destilar pigmento";prompt.ObjectText="Cristal de altitude";prompt.HoldDuration=.65;prompt.MaxActivationDistance=9;prompt.RequiresLineOfSight=false
end
return {stages=#C.Stages,stars=#world.Stars:GetChildren(),marks=#world.StageMarkers:GetChildren(),gates=#gates:GetChildren()}
