-- Build the five islands' visible challenge markers without replacing existing assets.
local Catalog=require(game.ReplicatedStorage.ChromaticCatalog)
local world=workspace.ChromaticWorld
local old=world:FindFirstChild("StageMarkers")
if old then old:Destroy() end
local folder=Instance.new("Folder",world)
folder.Name="StageMarkers"
for i,stage in Catalog.Stages do
    for j,target in stage.targets do
        local marker=Instance.new("Part")
        marker.Name="Stage_"..i.."_"..j
        marker.Shape=Enum.PartType.Cylinder
        marker.Size=Vector3.new(.14,9,9)
        marker.CFrame=CFrame.new(target+Vector3.new(0,.1,0))*CFrame.Angles(0,0,math.pi/2)
        marker.Color=Color3.fromRGB(255,193,76)
        marker.Material=Enum.Material.Neon
        marker.Transparency=.45
        marker.Anchored=true
        marker.CanCollide=false
        marker.CanQuery=false
        marker.CanTouch=false
        marker.Parent=folder
        local gui=Instance.new("BillboardGui",marker)
        gui.Size=UDim2.fromOffset(136,45)
        gui.StudsOffset=Vector3.new(0,2.2,0)
        gui.MaxDistance=20
        gui.AlwaysOnTop=false
        gui.Enabled=false
        local label=Instance.new("TextLabel",gui)
        label.Name="Label"
        label.Size=UDim2.fromScale(1,1)
        label.BackgroundTransparency=.15
        label.BackgroundColor3=Color3.fromRGB(30,45,64)
        label.TextColor3=Color3.fromRGB(255,239,187)
        label.TextScaled=true
        label.Font=Enum.Font.GothamBold
        label.Text=Catalog.Modes[Catalog.TargetMode(stage,j)].name.." - "..j.."/"..#stage.targets
        local corner=Instance.new("UICorner",label)
        corner.CornerRadius=UDim.new(0,8)
    end
end
-- A bridge over open air and a raised landing give the later tools a practical purpose.
local previous=world.Islands:FindFirstChild("ChallengePlatforms")
if previous then previous:Destroy() end
local platforms=Instance.new("Folder",world.Islands)
platforms.Name="ChallengePlatforms"
local function landing(name,position,size,color,starId)
    local top=Instance.new("Part",platforms)
    top.Name=name; top.Size=size; top.Position=position
    top.Color=color; top.Material=Enum.Material.Grass; top.Anchored=true
    top:SetAttribute("PaintSurface",true)
    local base=Instance.new("Part",platforms)
    base.Name=name.."_Rock"; base.Size=Vector3.new(size.X*.75,4,size.Z*.75)
    base.Position=position-Vector3.new(0,2.5,0); base.Color=Color3.fromRGB(112,130,157)
    base.Material=Enum.Material.Slate; base.Anchored=true; base.CanCollide=false
    world.Stars["Star_"..starId].Position=position+Vector3.new(0,size.Y/2+2,0)
end
landing("Coral Crossing",Vector3.new(139,5,-12),Vector3.new(14,2,14),Color3.fromRGB(250,192,169),9)
landing("Sky Terrace",Vector3.new(4,34,-191),Vector3.new(14,2,12),Color3.fromRGB(129,208,231),16)

-- Three larger regions expand the campaign into interconnected islands and terraces.
local oldExpansion=world.Islands:FindFirstChild("CampaignExpansion")
if oldExpansion then oldExpansion:Destroy() end
local oldDecoration=world:FindFirstChild("CampaignDecoration")
if oldDecoration then oldDecoration:Destroy() end
local expansion=Instance.new("Folder",world.Islands); expansion.Name="CampaignExpansion"
local decor=Instance.new("Folder",world); decor.Name="CampaignDecoration"
local function block(parent,name,pos,size,color,material,collision)
    local part=Instance.new("Part",parent)
    part.Name=name; part.Position=pos; part.Size=size; part.Color=color
    part.Material=material; part.Anchored=true; part.CanCollide=collision
    part.CanTouch=false; part.CanQuery=collision
    return part
end
local function platform(name,x,y,z,w,d,top,base)
    local model=Instance.new("Model",expansion); model.Name=name
    local pos=Vector3.new(x,y,z)
    local surface=block(model,"CreativeSurface",pos-Vector3.new(0,1,0),Vector3.new(w,2,d),top,Enum.Material.Grass,true)
    surface:SetAttribute("PaintSurface",true); model.PrimaryPart=surface
    block(model,"UpperCliff",pos-Vector3.new(0,5,0),Vector3.new(w-2,6,d-2),base,Enum.Material.Slate,false)
    block(model,"LowerCliff",pos-Vector3.new(0,10,0),Vector3.new(w*.76,5,d*.76),base:Lerp(Color3.fromRGB(38,48,78),.20),Enum.Material.Slate,false)
    block(model,"Core",pos-Vector3.new(0,15,0),Vector3.new(w*.43,5,d*.42),base:Lerp(Color3.fromRGB(38,48,78),.35),Enum.Material.Slate,false)
    local template=game.ServerStorage.ChromaticBlenderAssets:FindFirstChild("PrismTree")
    if template then
        for _,offset in {Vector3.new(-w*.36,0,-d*.32),Vector3.new(w*.36,0,d*.32)} do
            local tree=template:Clone(); tree.Parent=decor
            tree:PivotTo(CFrame.new(pos+offset))
        end
    end
    return surface
end
local emerald=Color3.fromRGB(104,210,163); local emeraldStone=Color3.fromRGB(75,145,136)
platform("Esmeralda - Entrada",-39,18,-258,48,58,emerald,emeraldStone)
platform("Esmeralda - Jardim",15,18,-258,38,58,emerald,emeraldStone)
platform("Esmeralda - Santuário",75,18,-258,42,58,emerald,emeraldStone)
local ruby=Color3.fromRGB(229,142,148); local rubyStone=Color3.fromRGB(136,91,126)
platform("Rubi - Vale",-35,24,-370,52,54,ruby,rubyStone)
platform("Rubi - Colina",18,30,-370,36,54,ruby,rubyStone)
platform("Rubi - Cume",55,36,-370,30,54,ruby,rubyStone)
-- Intermediate terraces reduce the elevation gaps to a jump or ramp.
platform("Rubi - Degrau baixo",-5,26,-370,10,14,ruby,rubyStone)
platform("Rubi - Degrau alto",37,32,-370,8,14,ruby,rubyStone)
local citadel=Color3.fromRGB(174,170,245); local citadelStone=Color3.fromRGB(98,108,174)
platform("Cidadela - Praça",-52,32,-495,52,64,citadel,citadelStone)
platform("Cidadela - Ateliê",9,32,-495,38,64,citadel,citadelStone)
platform("Cidadela - Torre",68,32,-495,40,64,citadel,citadelStone)
platform("Cidadela - Mirante",64,41,-454,18,16,citadel,citadelStone)
local function addStar(id,pos)
    local old=world.Stars:FindFirstChild("Star_"..id)
    if old then old:Destroy() end
    local star=world.Stars.Star_1:Clone()
    star.Name="Star_"..id; star:SetAttribute("StarId",id)
    star.Position=pos; star.Parent=world.Stars
end
addStar(23,Vector3.new(-37,20,-282)); addStar(24,Vector3.new(15,20,-241)); addStar(25,Vector3.new(82,20,-240))
addStar(26,Vector3.new(-42,26,-354)); addStar(27,Vector3.new(18,32,-387)); addStar(28,Vector3.new(61,38,-386))
addStar(29,Vector3.new(-66,34,-479)); addStar(30,Vector3.new(11,34,-515)); addStar(31,Vector3.new(78,34,-513)); addStar(32,Vector3.new(64,43,-454))
return #folder:GetChildren()

