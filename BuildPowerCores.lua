-- Power cores for the six advanced stages.
local module=game.ReplicatedStorage.ChromaticCatalog:Clone()
module.Parent=game.ReplicatedStorage
local C=require(module)
module:Destroy()
local world=workspace.ChromaticWorld
local old=world:FindFirstChild("PowerCores")
if old then old:Destroy() end
local folder=Instance.new("Folder");folder.Name="PowerCores";folder.Parent=world
local themes={
    [6]=Color3.fromRGB(164,255,125),
    [7]=Color3.fromRGB(255,194,101),
    [8]=Color3.fromRGB(217,139,255),
}
local function part(parent,name,position,size,color,material,shape,rotation)
    local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=CFrame.new(position)*(rotation or CFrame.identity)
    p.Color=color;p.Material=material;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
    if shape then p.Shape=shape end;p.Parent=parent;return p
end
local flat=CFrame.Angles(0,0,math.pi/2)
for i,stage in C.Stages do
    if not stage.power then continue end
    local pos=stage.route[#stage.route].pos+Vector3.new(9,0,-4)
    local color=themes[stage.rebirth]
    local model=Instance.new("Model");model.Name="PowerCore_"..i;model:SetAttribute("Stage",i);model.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
    part(model,"Foundation",pos+Vector3.new(0,.25,0),Vector3.new(.5,5.8,5.8),Color3.fromRGB(47,53,82),Enum.Material.Metal,Enum.PartType.Cylinder,flat)
    part(model,"MetalRim",pos+Vector3.new(0,.65,0),Vector3.new(.25,4.7,4.7),color,Enum.Material.Metal,Enum.PartType.Cylinder,flat)
    part(model,"Stem",pos+Vector3.new(0,1.35,0),Vector3.new(1.2,1.5,1.2),Color3.fromRGB(61,66,101),Enum.Material.Metal)
    local anchor=part(model,"CoreAnchor",pos+Vector3.new(0,3,0),Vector3.new(2.5,2.5,2.5),color,Enum.Material.Glass,nil,CFrame.Angles(.7,.5,.7))
    anchor.Transparency=.17;model.PrimaryPart=anchor
    local glow=part(model,"Light",anchor.Position,Vector3.new(1.15,1.15,1.15),color,Enum.Material.Neon,Enum.PartType.Ball)
    for n=0,3 do
        local angle=n*math.pi/2
        local p=pos+Vector3.new(math.cos(angle)*2.1,2,math.sin(angle)*2.1)
        part(model,"Conduit",p,Vector3.new(.27,2.35,.27),Color3.fromRGB(71,77,112),Enum.Material.Metal,nil,CFrame.Angles(0,-angle,.25))
        part(model,"ConduitLight",p+Vector3.new(0,1.25,0),Vector3.new(.52,.52,.52),color,Enum.Material.Neon,Enum.PartType.Ball)
    end
    local prompt=Instance.new("ProximityPrompt");prompt.Name="Prompt";prompt.ActionText="Estabilizar núcleo";prompt.ObjectText="Prova de poder • "..stage.power.charge.." pigmentos";prompt.HoldDuration=.8;prompt.MaxActivationDistance=9;prompt.RequiresLineOfSight=false;prompt.Parent=anchor
    model.Parent=folder
end
return #folder:GetChildren()

