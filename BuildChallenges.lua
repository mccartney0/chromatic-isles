-- World-specific moving hazards, personal pickups and timed circuits.
local module=game.ReplicatedStorage.ChromaticCatalog:Clone();module.Parent=game.ReplicatedStorage
local C=require(module);module:Destroy()
local world=workspace.ChromaticWorld
local function folder(name)
    local old=world:FindFirstChild(name); if old then return old end
    local f=Instance.new("Folder",world); f.Name=name;return f
end
local hazards=folder("WorldHazards")
local pickups=folder("WorldPickups")
local trials=folder("WorldTrials")
local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Include;params.FilterDescendantsInstances={world.Islands};params.RespectCanCollide=true
local function ground(point)
    local hit=workspace:Raycast(point+Vector3.new(0,7,0),Vector3.new(0,-16,0),params)
    return hit and hit.Position
end
local function safeGround(point,offset)
    return ground(point+offset) or ground(point) or point-Vector3.new(0,2,0)
end
local function object(parent,name,pos,size,color,material,shape)
    local p=Instance.new("Part");p.Name=name;p.Position=pos;p.Size=size;p.Color=color;p.Material=material
    p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
    if shape then p.Shape=shape end
    p.Parent=parent;return p
end
local function label(part,text,color,distance)
    local b=Instance.new("BillboardGui",part);b.Size=UDim2.fromOffset(110,32);b.StudsOffset=Vector3.new(0,2.2,0);b.AlwaysOnTop=false;b.MaxDistance=part:GetAttribute("Stage") and 16 or 45;b.Enabled=false
    local t=Instance.new("TextLabel",b);t.Name="Label";t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=.2;t.BackgroundColor3=Color3.fromRGB(31,44,65)
    t.TextColor3=color;t.Font=Enum.Font.GothamBold;t.TextScaled=true;t.Text=text
    local corner=Instance.new("UICorner",t);corner.CornerRadius=UDim.new(0,7)
end
local function circuitBeacon(start)
    local model=Instance.new("Model",start);model.Name="CircuitBeacon"
    local origin=start.Position
    local violet=Color3.fromRGB(117,101,187)
    local gold=Color3.fromRGB(245,190,96)
    local pale=Color3.fromRGB(229,244,240)
    local dark=Color3.fromRGB(47,49,82)
    local function piece(name,offset,size,color,shape,rotation)
        local p=object(model,name,origin+offset,size,color,Enum.Material.SmoothPlastic,shape)
        p.CFrame=CFrame.new(origin+offset)*(rotation or CFrame.identity)
        return p
    end
    local flat=CFrame.Angles(0,0,math.pi/2)
    local upright=CFrame.Angles(0,math.pi/2,0)
    piece("Pedestal",Vector3.new(0,-.96,0),Vector3.new(.38,3.6,3.6),violet,Enum.PartType.Cylinder,flat)
    piece("PedestalTrim",Vector3.new(0,-.69,0),Vector3.new(.18,3.1,3.1),gold,Enum.PartType.Cylinder,flat)
    piece("Stand",Vector3.new(0,-.23,0),Vector3.new(.8,.76,.68),dark)
    piece("ClockShell",Vector3.new(0,.64,0),Vector3.new(.54,2.30,2.30),violet,Enum.PartType.Cylinder,upright)
    for _,side in {-1,1} do
        piece("ClockFace",Vector3.new(0,.64,.29*side),Vector3.new(.06,1.92,1.92),pale,Enum.PartType.Cylinder,upright)
        piece("MinuteHand",Vector3.new(0,.91,.36*side),Vector3.new(.12,.57,.08),dark)
        piece("HourHand",Vector3.new(.27,.64,.36*side),Vector3.new(.56,.12,.08),dark)
        piece("Pin",Vector3.new(0,.64,.43*side),Vector3.new(.25,.25,.15),gold,Enum.PartType.Ball)
    end
    piece("Crown",Vector3.new(0,1.87,0),Vector3.new(.54,.26,.42),gold)
    start.Transparency=1
end
local patterns=C.HazardPatterns
local hazardNames=C.HazardNames
local hazardColors={Sweep=Color3.fromRGB(255,160,84),Spinner=Color3.fromRGB(245,104,124),Pulse=Color3.fromRGB(255,85,105),Drop=Color3.fromRGB(255,182,100),Orbit=Color3.fromRGB(177,130,255),Wind=Color3.fromRGB(114,221,251),Tide=Color3.fromRGB(90,225,236),Ember=Color3.fromRGB(255,135,46),Gravity=Color3.fromRGB(197,118,255),Spore=Color3.fromRGB(134,241,110),MirrorBeam=Color3.fromRGB(255,228,116),Chrono=Color3.fromRGB(255,108,210)}
for i,stage in C.Stages do
    if i<(FIRST_STAGE or 1) then continue end
    for _,root in {hazards,pickups,trials} do local existing=root:FindFirstChild(tostring(i));if existing then existing:Destroy() end end
    local group=Instance.new("Folder",hazards);group.Name=tostring(i)
    for j,kind in patterns[i] do
        local target=stage.targets[math.min(#stage.targets,j+1)]
        local floorHazard=kind=="Pulse" or kind=="Ember"
        local pos=safeGround(target,Vector3.new(0,0,j%2==0 and 6 or -6))+Vector3.new(0,floorHazard and .45 or 2.1,0)
        local size=kind=="MirrorBeam" and Vector3.new(16,1.5,1.2) or (kind=="Spore" or kind=="Chrono") and Vector3.new(4,4,4) or kind=="Spinner" and Vector3.new(11,1.1,1.1) or kind=="Pulse" and Vector3.new(7,.55,7) or kind=="Drop" and Vector3.new(4,4,4) or (kind=="Orbit" or kind=="Gravity") and Vector3.new(3.4,3.4,3.4) or kind=="Tide" and Vector3.new(11,2.5,1.5) or kind=="Ember" and Vector3.new(5,.35,5) or Vector3.new(2.8,3,7)
        local p=object(group,kind.."_"..j,pos,size,hazardColors[kind],Enum.Material.Neon,(kind=="Orbit" or kind=="Gravity" or kind=="Spore" or kind=="Chrono") and Enum.PartType.Ball or nil)
        p:SetAttribute("Kind",kind);p:SetAttribute("Origin",pos);p:SetAttribute("Stage",i);p:SetAttribute("Speed",.8+i*.065);p:SetAttribute("Span",5+i*.24);p:SetAttribute("Phase",j*1.77+i*.29)
        label(p,hazardNames[kind],Color3.fromRGB(255,235,207),42)
        if kind=="Drop" or floorHazard then
            local warning=object(group,"Warning_"..j,pos-Vector3.new(0,floorHazard and .32 or 1.95,0),Vector3.new(5,.12,5),Color3.fromRGB(255,200,84),Enum.Material.Neon)
            warning.Transparency=.55;warning:SetAttribute("WarningFor",p.Name)
        end
    end
    local groupLoot=Instance.new("Folder",pickups);groupLoot.Name=tostring(i)
    local stars=stage.stars
    local spots={}
    for j,id in stars do local star=world.Stars:FindFirstChild("Star_"..id);if star then table.insert(spots,star.Position) end end
    local function pickup(number,kind,key,point,offset,color,amount)
        local pos=safeGround(point,offset)+Vector3.new(0,1.4,0)
        local shape=kind=="Coin" and Enum.PartType.Cylinder or kind=="Consumable" and (key=="Refill" and Enum.PartType.Ball or Enum.PartType.Cylinder) or nil
        local size=kind=="Coin" and Vector3.new(.45,2,2) or kind=="Consumable" and (key=="Refill" and Vector3.new(1.7,1.7,1.7) or Vector3.new(2.3,1.15,1.15)) or Vector3.new(1.6,1.6,1.6)
        local part=object(groupLoot,"Stage_"..i.."_"..number,pos,size,color,Enum.Material.Neon,shape)
        part.Orientation=kind=="Coin" and Vector3.new(0,90,0) or kind=="Consumable" and Vector3.new(0,0,90) or Vector3.new(35,45,0)
        part:SetAttribute("Stage",i);part:SetAttribute("Kind",kind);part:SetAttribute("Key",key);part:SetAttribute("Amount",amount or 1)
        local title=kind=="Coin" and "+"..amount.." moedas" or kind=="Loot" and C.Loot[key].name or C.Consumables[key].name
        label(part,title,color:Lerp(Color3.new(1,1,1),.45),34)
    end
    local gold=Color3.fromRGB(255,212,91)
    pickup(1,"Coin","Coin",spots[1],Vector3.new(5,0,2),gold,7+i*2)
    pickup(2,"Coin","Coin",spots[#spots],Vector3.new(-5,0,2),gold,10+i*3)
    local material=i<=8 and "PrismDust" or i<=12 and "AmberFragment" or "SkyRelic"
    pickup(3,"Loot",material,stage.targets[math.max(1,#stage.targets-1)],Vector3.new(0,0,5),C.Loot[material].color,1)
    local consumable=({"Fixer","Refill","Diluent"})[(i-1)%3+1]
    pickup(4,"Consumable",consumable,spots[math.ceil(#spots/2)],Vector3.new(0,0,-5),C.Consumables[consumable].color,1)
    local circuit=Instance.new("Folder",trials);circuit.Name=tostring(i)
    local startPosition=safeGround(stage.spawn,Vector3.new(-5,0,5))+Vector3.new(0,1.3,0)
    local start=object(circuit,"Start",startPosition,Vector3.new(2,2.2,2),Color3.fromRGB(85,211,246),Enum.Material.Neon)
    circuitBeacon(start)
    local prompt=Instance.new("ProximityPrompt",start);prompt.Name="Prompt";prompt.ActionText="Iniciar corrida";prompt.ObjectText="Circuito • "..C.TrialStars(i).." estrelas / "..C.TrialDuration(i).."s";prompt.HoldDuration=.3;prompt.MaxActivationDistance=7;prompt.RequiresLineOfSight=false
    label(start,"CIRCUITO "..C.TrialDuration(i).."s",Color3.fromRGB(179,241,255),65)
    local selected=(stage.requireTrial or #spots<=3) and spots or {spots[1],spots[math.ceil(#spots/2)],spots[#spots]}
    for j,point in selected do
        local target=object(circuit,tostring(j),safeGround(point,Vector3.new(2.5,0,2.5))+Vector3.new(0,.2,0),Vector3.new(.14,6,6),Color3.fromRGB(107,220,255),Enum.Material.Neon,Enum.PartType.Cylinder)
        target.CFrame=CFrame.new(target.Position)*CFrame.Angles(0,0,math.pi/2);target.Transparency=.38
        label(target,"CIRCUITO "..j.."/"..#selected,Color3.fromRGB(185,238,255),55)
    end
end
return {hazards=#hazards:GetDescendants(),pickupGroups=#pickups:GetChildren(),circuits=#trials:GetChildren()}
