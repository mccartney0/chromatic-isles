-- Creates the expansion regions and a network of travel portals.
local clone=game.ReplicatedStorage.ChromaticCatalog:Clone()
clone.Parent=game.ReplicatedStorage
local C=require(clone)
clone:Destroy()
local world=workspace.ChromaticWorld
local function folder(parent,name)
    local current=parent:FindFirstChild(name)
    if current then current:Destroy() end
    local f=Instance.new("Folder");f.Name=name;f.Parent=parent;return f
end
local islands=folder(world.Islands,"ExpansionWorlds")
local portals=folder(world,"WorldTravelPortals")
local goals=world.AltitudeGoals
local gates=world.ChallengeGates
local function part(parent,name,position,size,color,material,collide,shape,rotation)
    local item=Instance.new("Part")
    item.Name=name;item.Size=size;item.CFrame=CFrame.new(position)*(rotation or CFrame.identity)
    item.Color=color;item.Material=material;item.Anchored=true
    item.CanCollide=collide;item.CanQuery=collide;item.CanTouch=false
    item.CastShadow=false
    if shape then item.Shape=shape end
    item.Parent=parent
    return item
end
local function sign(p,caption,color)
    local b=Instance.new("BillboardGui");b.Name="BillboardGui";b.Size=UDim2.fromOffset(155,38);b.StudsOffset=Vector3.new(0,2.4,0);b.MaxDistance=20;b.Enabled=false;b.Parent=p
    local l=Instance.new("TextLabel");l.Name="Label";l.Size=UDim2.fromScale(1,1);l.Text=caption;l.TextScaled=true;l.Font=Enum.Font.GothamBold;l.BackgroundColor3=Color3.fromRGB(30,42,62);l.BackgroundTransparency=.15;l.TextColor3=color;l.Parent=b
    local round=Instance.new("UICorner");round.CornerRadius=UDim.new(0,8);round.Parent=l
end
local flat=CFrame.Angles(0,0,math.pi/2)
local vertical=CFrame.Angles(0,math.pi/2,0)
local themes={
    [6]={top=Color3.fromRGB(74,157,127),rock=Color3.fromRGB(41,82,76),accent=Color3.fromRGB(158,255,141),secondary=Color3.fromRGB(117,208,240),material=Enum.Material.Grass},
    [7]={top=Color3.fromRGB(239,200,145),rock=Color3.fromRGB(164,105,78),accent=Color3.fromRGB(255,220,129),secondary=Color3.fromRGB(98,202,229),material=Enum.Material.Sandstone},
    [8]={top=Color3.fromRGB(107,116,173),rock=Color3.fromRGB(55,51,100),accent=Color3.fromRGB(255,202,117),secondary=Color3.fromRGB(217,129,255),material=Enum.Material.Metal},
}
local function removeChild(parent,name)
    local old=parent:FindFirstChild(name);if old then old:Destroy() end
end
local function disc(parent,name,pos,color,radius)
    local p=part(parent,name,pos,Vector3.new(.12,radius*2,radius*2),color,Enum.Material.Neon,false,Enum.PartType.Cylinder,flat)
    p.Transparency=.37;return p
end
local function island(parent,index,platform,theme,region)
    local pos,size=platform.pos,platform.size
    local model=Instance.new("Model");model.Name="Terrace_"..index;model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
    local surface=part(model,"PaintSurface",pos-Vector3.new(0,1,0),Vector3.new(2,size.X,size.Z),theme.top,theme.material,true,Enum.PartType.Cylinder,flat)
    surface:SetAttribute("PaintSurface",true);model.PrimaryPart=surface
    part(model,"Cliff",pos-Vector3.new(0,5,0),Vector3.new(6,size.X*.94,size.Z*.94),theme.rock,Enum.Material.Slate,false,Enum.PartType.Cylinder,flat)
    part(model,"Core",pos-Vector3.new(0,10,0),Vector3.new(5,size.X*.68,size.Z*.72),theme.rock:Lerp(Color3.fromRGB(34,39,65),.25),Enum.Material.Slate,false,Enum.PartType.Cylinder,flat)
    if region==6 then
        for j=1,3 do
            local x=(j-2)*size.X*.26;local z=-size.Z*.32
            local h=3.2+j*.55
            part(model,"FungusStalk",pos+Vector3.new(x,h/2,z),Vector3.new(h,.65,.65),theme.rock,Enum.Material.Wood,false,Enum.PartType.Cylinder,flat)
            part(model,"FungusCap",pos+Vector3.new(x,h+.35,z),Vector3.new(3.2,1.7,3.2),j==2 and theme.secondary or theme.accent,Enum.Material.SmoothPlastic,false,Enum.PartType.Ball)
            part(model,"BioluminescentGill",pos+Vector3.new(x,h-.15,z),Vector3.new(.25,2.2,2.2),theme.accent,Enum.Material.Neon,false,Enum.PartType.Cylinder,flat)
        end
    elseif region==7 then
        for j=1,3 do
            local x=(j-2)*size.X*.24;local z=-size.Z*.33
            local h=3+j*1.3
            local pillar=part(model,"SandstoneObelisk",pos+Vector3.new(x,h/2,z),Vector3.new(1.6,h,1.6),theme.rock,Enum.Material.Sandstone,false,nil,CFrame.Angles(0,math.pi/4,0))
            part(model,"MirrorPrism",pillar.Position+Vector3.new(0,h/2+.7,0),Vector3.new(1.7,1.7,1.7),theme.secondary,Enum.Material.Glass,false,nil,CFrame.Angles(.6,.7,.45))
            part(model,"CopperBand",pillar.Position+Vector3.new(0,h*.28,0),Vector3.new(1.85,.28,1.85),theme.accent,Enum.Material.Metal,false,nil,CFrame.Angles(0,math.pi/4,0))
        end
    else
        local rimRadius=size.X*.45
        for j=0,11 do
            local angle=j*math.pi/6
            local off=Vector3.new(math.cos(angle)*rimRadius,-2.6,math.sin(angle)*size.Z*.45)
            part(model,"GearTooth",pos+off,Vector3.new(4,2.4,2.8),theme.accent,Enum.Material.Metal,false,nil,CFrame.Angles(0,-angle,0))
        end
        for _,side in {-1,1} do
            local p=pos+Vector3.new(side*size.X*.28,4,-size.Z*.31)
            part(model,"AstralPost",p-Vector3.new(0,1.5,0),Vector3.new(1.3,5,1.3),theme.rock,Enum.Material.Metal,false)
            part(model,"ClockOrb",p+Vector3.new(0,1.8,0),Vector3.new(2.3,2.3,2.3),theme.secondary,Enum.Material.Neon,false,Enum.PartType.Ball)
        end
    end
    local checkpoint=disc(model,"Checkpoint",pos+Vector3.new(0,.12,0),Color3.fromRGB(113,233,173),2.8)
    sign(checkpoint,platform.arrivalMode and ("CHEGADA • "..C.Modes[platform.arrivalMode].name) or ("CHECKPOINT "..index),Color3.fromRGB(197,255,209))
    model.Parent=parent
end
for i=19,#C.Stages do
    local stage=C.Stages[i];local theme=themes[stage.rebirth]
    local stageFolder=Instance.new("Folder");stageFolder.Name="Stage_"..i;stageFolder.Parent=islands
    for j,platform in stage.route do
        island(stageFolder,j,platform,theme,stage.rebirth)
        if platform.star then
            local key="Star_"..platform.star
            removeChild(world.Stars,key)
            local star=world.Stars.Star_1:Clone()
            star.Name=key;star.Position=platform.pos+Vector3.new(0,2,4)
            star:SetAttribute("StarId",platform.star);star:SetAttribute("RequiredStage",i);star:SetAttribute("RequiredRebirth",stage.rebirth)
            star.Parent=world.Stars
        end
    end
    for j,recipe in stage.recipes do
        local key="Stage_"..i.."_"..j
        removeChild(world.StageMarkers,key);removeChild(goals,key.."_B");removeChild(gates,key)
        local target=stage.targets[j]
        local tint=recipe.color and C.Colors[recipe.color].color or Color3.fromRGB(255,190,81)
        local a=disc(world.StageMarkers,key,target+Vector3.new(0,.13,0),tint,3.3)
        sign(a,"A • "..(recipe.color and C.Colors[recipe.color].name or C.Modes[stage.targetModes[j]].name)..(recipe.minSize and (recipe.minSize==3 and " G" or " M/G") or ""),tint:Lerp(Color3.new(1,1,1),.4))
        local b=disc(goals,key.."_B",(recipe.displayGoal or recipe.goal)+Vector3.new(0,.15,0),recipe.color and tint or Color3.fromRGB(98,204,255),2.8)
        sign(b,"B • DESTINO",Color3.fromRGB(185,244,255))
        if recipe.weight then
            local gate=part(gates,key,recipe.gatePosition,recipe.gateSize,Color3.fromRGB(237,116,120),Enum.Material.Glass,true)
            gate.Transparency=.28;sign(gate,"PORTÃO • CONTRAPESO",Color3.fromRGB(255,196,193))
        end
    end
    local nodeKey="Crystal_"..i.."_1"
    removeChild(world.PigmentNodes,nodeKey)
    local node=part(world.PigmentNodes,nodeKey,stage.route[1].pos+Vector3.new(6,1.5,8),Vector3.new(2,2.8,2),theme.accent,Enum.Material.Glass,false,Enum.PartType.Ball)
    node:SetAttribute("Stage",i)
    local p=Instance.new("ProximityPrompt");p.Name="Prompt";p.ActionText="Destilar pigmento";p.ObjectText="Cristal cromático";p.HoldDuration=.5;p.MaxActivationDistance=9;p.RequiresLineOfSight=false;p.Parent=node
    task.wait()
end
-- The travel station uses a single prompt and the same progression rules as the checkpoint menu.
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={world.Islands};params.RespectCanCollide=true
for _,region in C.Worlds do
    local stage=C.Stages[region.first]
    local target=region.first==1 and Vector3.new(-30,0,22) or stage.spawn+Vector3.new(-4,-4,9)
    local hit=workspace:Raycast(target+Vector3.new(0,12,0),Vector3.new(0,-24,0),params)
    if not hit then hit=workspace:Raycast(stage.spawn+Vector3.new(0,4,0),Vector3.new(0,-20,0),params) end
    local floor=hit and hit.Position or target
    local color=region.rebirth>=6 and themes[region.rebirth].secondary or Color3.fromRGB(110,205,249)
    local model=Instance.new("Model");model.Name="Portal_"..region.first;model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
    part(model,"Pedestal",floor+Vector3.new(0,.15,0),Vector3.new(.3,8,5),Color3.fromRGB(51,58,88),Enum.Material.Metal,false,Enum.PartType.Cylinder,flat)
    local origin=floor+Vector3.new(0,4,0)
    for n=0,11 do
        local a=n*math.pi/6
        local point=origin+Vector3.new(math.cos(a)*3.7,math.sin(a)*3.7,0)
        part(model,"PortalFrame",point,Vector3.new(2.05,.65,.75),n%3==0 and color or Color3.fromRGB(69,74,114),n%3==0 and Enum.Material.Neon or Enum.Material.Metal,false,nil,CFrame.Angles(0,0,a+math.pi/2))
    end
    local anchor=part(model,"PortalAnchor",origin,Vector3.new(.18,6.5,6.5),color,Enum.Material.Neon,false,Enum.PartType.Cylinder,vertical)
    anchor.Transparency=.65;model.PrimaryPart=anchor
    local prompt=Instance.new("ProximityPrompt");prompt.Name="Prompt";prompt.ActionText="Escolher mundo";prompt.ObjectText="Portal cromático";prompt.HoldDuration=.25;prompt.MaxActivationDistance=9;prompt.RequiresLineOfSight=false;prompt.Parent=anchor
    model.Parent=portals
end
return {worlds=#C.Worlds,stages=#C.Stages,stars=#world.Stars:GetChildren(),portals=#portals:GetChildren(),marks=#world.StageMarkers:GetChildren()}

