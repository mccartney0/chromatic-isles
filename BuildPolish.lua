-- Polished lighting, lightweight decorative props and crossing wayfinders.
local world=workspace.ChromaticWorld
local module=game.ReplicatedStorage.ChromaticCatalog:Clone()
module.Parent=game.ReplicatedStorage
local C=require(module)
module:Destroy()
local lighting=game:GetService("Lighting")
local bloom,atmosphere
for _,effect in lighting:GetChildren() do
    if effect:IsA("BloomEffect") then
        if not bloom then bloom=effect else effect:Destroy() end
    elseif effect:IsA("Atmosphere") then
        if not atmosphere then atmosphere=effect else effect:Destroy() end
    elseif effect:IsA("SunRaysEffect") then effect.Enabled=false end
end
bloom=bloom or Instance.new("BloomEffect",lighting)
bloom.Name="ChromaticBloom";bloom.Enabled=true;bloom.Intensity=.09;bloom.Size=18;bloom.Threshold=1.7
atmosphere=atmosphere or Instance.new("Atmosphere",lighting)
atmosphere.Name="ChromaticAtmosphere";atmosphere.Density=.16;atmosphere.Color=Color3.fromRGB(205,232,255)
atmosphere.Decay=Color3.fromRGB(224,218,250);atmosphere.Haze=.18

local optimized=0
for _,part in world:GetDescendants() do
    if part:IsA("BasePart") and not part.CanCollide then
        part.CanQuery=false;part.CanTouch=false
        if math.max(part.Size.X,part.Size.Y,part.Size.Z)<=9 or part.Material==Enum.Material.Neon then
            if part.CastShadow then optimized+=1 end
            part.CastShadow=false
        end
    end
end
for _,star in world.Stars:GetChildren() do
    if star:IsA("BasePart") then
        star.Material=Enum.Material.SmoothPlastic;star.Color=Color3.fromRGB(255,208,72)
        local light=star:FindFirstChildOfClass("PointLight")
        if light then light.Range=8;light.Brightness=.25;light.Shadows=false end
    end
end
for _,group in world.WorldPickups:GetChildren() do
    for _,pickup in group:GetChildren() do
        if pickup:IsA("BasePart") then pickup.Material=Enum.Material.SmoothPlastic end
    end
end
for _,marker in world.StageMarkers:GetChildren() do
    if marker:IsA("BasePart") then marker.Material=Enum.Material.SmoothPlastic;marker.Transparency=.52 end
end

-- Create a removable set of original low-poly direction markers at practical crossings.
local old=world:FindFirstChild("RouteWayfinders");if old then old:Destroy() end
local folder=Instance.new("Folder",world);folder.Name="RouteWayfinders"
local surfaces={}
for _,part in world.Islands:GetDescendants() do
    if part:IsA("BasePart") and part.CanCollide and part:GetAttribute("PaintSurface") then table.insert(surfaces,part) end
end
local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Include;ray.FilterDescendantsInstances={world.Islands};ray.RespectCanCollide=true
local palette={Color3.fromRGB(116,221,191),Color3.fromRGB(115,195,240),Color3.fromRGB(242,160,109),Color3.fromRGB(184,154,246),Color3.fromRGB(242,205,122)}
local function closestPoint(part,point)
    local q=part.CFrame:PointToObjectSpace(point)
    return part.CFrame:PointToWorldSpace(Vector3.new(math.clamp(q.X,-part.Size.X/2,part.Size.X/2),part.Size.Y/2,math.clamp(q.Z,-part.Size.Z/2,part.Size.Z/2)))
end
local function nextLanding(origin,source,stage)
    local best,distance=nil,math.huge
    for _,part in surfaces do
        if part~=source and (part.Position-stage.center).Magnitude<140 then
            local p=closestPoint(part,origin)
            local delta=p-origin
            local horizontal=Vector3.new(delta.X,0,delta.Z).Magnitude
            if horizontal>5 and horizontal<90 and math.abs(delta.Y)<32 and delta.Magnitude<distance then
                best,distance=p,delta.Magnitude
            end
        end
    end
    return best
end
local function makeGuide(stageIndex,origin,destination)
    local direction=Vector3.new(destination.X-origin.X,0,destination.Z-origin.Z)
    if direction.Magnitude<3 then return end
    local c=palette[math.clamp(math.ceil(stageIndex/4),1,#palette)]
    local model=Instance.new("Model",folder);model.Name="Wayfinder_"..stageIndex
    local frame=CFrame.lookAt(origin+Vector3.new(0,.2,0),origin+Vector3.new(0,.2,0)+direction)
    local function piece(name,size,offset,color,shape,rotation)
        local part=Instance.new("Part",model);part.Name=name;part.Size=size;part.CFrame=frame*CFrame.new(offset)*(rotation or CFrame.identity)
        part.Color=color;part.Material=Enum.Material.SmoothPlastic;part.Anchored=true;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.CastShadow=false
        if shape then part.Shape=shape end
        return part
    end
    -- A low, wide painted arrow points to the next landing without blocking drawing.
    piece("ArrowShaft",Vector3.new(.7,.17,2.0),Vector3.new(0,0,.35),c)
    piece("ArrowLeft",Vector3.new(.45,.17,1.65),Vector3.new(-.5,0,-.85),c,nil,CFrame.Angles(0,-math.rad(42),0))
    piece("ArrowRight",Vector3.new(.45,.17,1.65),Vector3.new(.5,0,-.85),c,nil,CFrame.Angles(0,math.rad(42),0))
    -- A small faceted prism beside the arrow makes destinations recognizable at a distance.
    local baseColor=Color3.fromRGB(84,90,129)
    piece("Base",Vector3.new(.25,1.6,1.6),Vector3.new(1.85,.05,.5),baseColor,Enum.PartType.Cylinder,CFrame.Angles(0,0,math.pi/2))
    piece("Gem",Vector3.new(.9,.9,.9),Vector3.new(1.85,.76,.5),c,nil,CFrame.Angles(.5,.6,.65))
    model.PrimaryPart=model.ArrowShaft
end
local count=0
for i,stage in C.Stages do
    for j,target in stage.targets do
        local mode=C.TargetMode(stage,j)
        if mode~=3 and mode~=4 then continue end
        local hit=workspace:Raycast(target+Vector3.new(0,5,0),Vector3.new(0,-12,0),ray)
        if hit then
            local recipe=stage.recipes and stage.recipes[j]
            local nextPoint=recipe and recipe.goal or nextLanding(hit.Position,hit.Instance,stage)
            if nextPoint then makeGuide(i,hit.Position,nextPoint);count+=1;break end
        end
    end
end
return {optimizedShadowCasters=optimized,wayfinders=count}
