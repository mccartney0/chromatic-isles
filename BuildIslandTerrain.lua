-- Apply the original Blender terrain kit. Run BuildIslandScenery.lua first.
local world=workspace.ChromaticWorld
local templates=game.ServerStorage:WaitForChild("ChromaticIslandTemplates")
local bounds={
    AtelierCap={Vector3.new(-0.504771,-0.501430,-1.000000),Vector3.new(0.504771,0.501430,0.000000)},
    AtelierCliff={Vector3.new(-0.503385,-0.487268,-1.008500),Vector3.new(0.503385,0.487268,0.000000)},
    ForestCap={Vector3.new(-0.504771,-0.502716,-1.000000),Vector3.new(0.504771,0.502716,0.000000)},
    ForestCliff={Vector3.new(-0.559823,-0.511303,-1.021569),Vector3.new(0.559823,0.511303,0.000000)},
    CoralCap={Vector3.new(-0.506060,-0.500000,-1.000000),Vector3.new(0.504771,0.503015,0.000000)},
    CoralCliff={Vector3.new(-0.532650,-0.505644,-1.019448),Vector3.new(0.547250,0.511713,0.000000)},
    GardenCap={Vector3.new(-0.504771,-0.503827,-1.000000),Vector3.new(0.504771,0.503827,0.000000)},
    GardenCliff={Vector3.new(-0.481385,-0.450000,-1.020434),Vector3.new(0.481385,0.450000,0.000000)},
    ObservatoryCap={Vector3.new(-0.504771,-0.501430,-1.000000),Vector3.new(0.504771,0.501430,0.000000)},
    ObservatoryCliff={Vector3.new(-0.478675,-0.465128,-1.007084),Vector3.new(0.478675,0.465128,0.000000)},
    EmeraldCap={Vector3.new(-0.506060,-0.500000,-1.000000),Vector3.new(0.504771,0.503015,0.000000)},
    EmeraldCliff={Vector3.new(-0.563132,-0.510308,-1.031416),Vector3.new(0.573552,0.529653,0.000000)},
    RubyCap={Vector3.new(-0.504961,-0.504961,-1.000000),Vector3.new(0.504771,0.500137,0.000000)},
    RubyCliff={Vector3.new(-0.522731,-0.507572,-1.034408),Vector3.new(0.557774,0.496357,0.000000)},
    CitadelCap={Vector3.new(-0.504771,-0.501430,-1.000000),Vector3.new(0.504771,0.501430,0.000000)},
    CitadelCliff={Vector3.new(-0.488499,-0.478706,-1.004959),Vector3.new(0.488499,0.478706,0.000000)},
    GlassCap={Vector3.new(-0.504771,-0.502716,-1.000000),Vector3.new(0.504771,0.502716,0.000000)},
    GlassCliff={Vector3.new(-0.519761,-0.477894,-1.018163),Vector3.new(0.519761,0.477894,0.000000)},
    AmberCap={Vector3.new(-0.504771,-0.501430,-1.000000),Vector3.new(0.504771,0.501430,0.000000)},
    AmberCliff={Vector3.new(-0.569573,-0.527200,-1.028334),Vector3.new(0.569573,0.527200,0.000000)},
    NebulaCap={Vector3.new(-0.504961,-0.504961,-1.000000),Vector3.new(0.504771,0.500137,0.000000)},
    NebulaCliff={Vector3.new(-0.543862,-0.527095,-1.031416),Vector3.new(0.579404,0.519876,0.000000)},
    WindCap={Vector3.new(-0.504771,-0.501430,-1.000000),Vector3.new(0.504771,0.501430,0.000000)},
    WindCliff={Vector3.new(-0.459509,-0.450000,-1.014167),Vector3.new(0.459509,0.450000,0.000000)},
    CrownCap={Vector3.new(-0.504771,-0.503827,-1.000000),Vector3.new(0.504771,0.503827,0.000000)},
    CrownCliff={Vector3.new(-0.511180,-0.488561,-1.009082),Vector3.new(0.511180,0.488561,0.000000)},
}
local oldRock={RockBase=true,LowerRock=true,BottomRock=true,UpperCliff=true,LowerCliff=true,Core=true,Stone=true,Pillar=true}
local function mesh(parent,key,surface,height,top,color)
    local template=templates:FindFirstChild(key)
    assert(template and template:IsA("MeshPart"),"Missing terrain mesh "..key)
    local minimum,maximum=table.unpack(bounds[key])
    local extents=maximum-minimum
    local center=(maximum+minimum)*.5
    local w,d=surface.Size.X,surface.Size.Z
    local p=template:Clone()
    p.Name=key;p.Size=Vector3.new(extents.X*w,extents.Z*height,extents.Y*d)
    -- Studio's glTF importer maps Blender X to -X and Blender Y to +Z.
    p.CFrame=CFrame.new(surface.Position.X-center.X*w,top+center.Z*height,surface.Position.Z+center.Y*d)
    p.Color=color;p.Material=Enum.Material.SmoothPlastic
    p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.CastShadow=false
    p.RenderFidelity=Enum.RenderFidelity.Automatic
    p.Parent=parent
    return p
end
local changed=0;local removed=0
for _,m in world.Islands:GetDescendants() do
    if not m:IsA("Model") or not m.PrimaryPart then continue end
    local biome=m:GetAttribute("Biome")
    if not biome then continue end
    local surface=m.PrimaryPart
    local top=surface.Position.Y+surface.Size.Y/2
    local existing=m:FindFirstChild("TerrainArt")
    local depth=m:GetAttribute("TerrainDepth")
    local rockColor=m:GetAttribute("TerrainRockColor")
    if not depth then
        local bottom=top-8
        for _,p in m:GetChildren() do
            if p:IsA("BasePart") and oldRock[p.Name] and not p.CanCollide then
                bottom=math.min(bottom,p.Position.Y-p.Size.Y/2)
                rockColor=rockColor or p.Color
            end
        end
        depth=top-bottom;m:SetAttribute("TerrainDepth",depth)
        m:SetAttribute("TerrainRockColor",rockColor or Color3.fromRGB(95,113,151))
    end
    rockColor=rockColor or Color3.fromRGB(95,113,151)
    local capHeight=math.clamp(math.min(surface.Size.X,surface.Size.Z)*.075,1.25,3.4)
    local art=Instance.new("Model");art.Name="TerrainArt"
    local cap=mesh(art,biome.."Cap",surface,capHeight,top,surface.Color)
    local cliff=mesh(art,biome.."Cliff",surface,math.max(4,depth-capHeight),top-capHeight,rockColor)
    -- Both meshes sit below or at the walking plane, so they need no shadow pass.
    cliff.CastShadow=false
    art.PrimaryPart=cap
    if existing then existing:Destroy() end
    art.Parent=m
    -- Stream the collider, terrain and attached props as one island.
    m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
    surface.Transparency=1;surface.CastShadow=false
    for _,p in m:GetChildren() do
        if p:IsA("BasePart") and oldRock[p.Name] and not p.CanCollide then p:Destroy();removed+=1 end
    end
    changed+=1
end
-- Keep the 360-stud painting ray inside the target radius and stream island art together.
workspace.StreamingMinRadius=96
workspace.StreamingTargetRadius=512
game:GetService("ChangeHistoryService"):SetWaypoint("Original Blender island terrain")
return {islands=changed,removedBlocks=removed,visualMeshes=changed*2}
