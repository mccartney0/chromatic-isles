local C = {}
C.Modes = {
    {name="Tinta", description="Segure e arraste no chão ou no ar • 3D Livre para desenhar no espaço", stars=0, cost=1},
    {name="Estrutura", description="Construa muros e plataformas sólidas", stars=0, cost=2},
    {name="Rampa", description="Suba patamares desenhando a partir da borda", stars=0, cost=3},
    {name="Ponte", description="Atravesse vãos e conecte construções", stars=0, cost=3},
    {name="Escultura", description="Crie pesos móveis para ativar placas e portões", stars=5, cost=4},
    {name="Impulso", description="Crie plataformas que lançam jogadores para cima", stars=8, cost=4},
}
C.Colors = {
    {name="Coral", color=Color3.fromRGB(250,99,117), price=0, rarity="Básica"},
    {name="Lima", color=Color3.fromRGB(173,232,91), price=0, rarity="Básica"},
    {name="Céu", color=Color3.fromRGB(72,191,240), price=0, rarity="Básica"},
    {name="Sol", color=Color3.fromRGB(255,202,82), price=0, rarity="Básica"},
    {name="Violeta", color=Color3.fromRGB(161,119,243), price=140, rarity="Incomum", duration=2},
    {name="Menta", color=Color3.fromRGB(66,221,180), price=180, rarity="Incomum", duration=2},
    {name="Rosa", color=Color3.fromRGB(245,132,218), price=240, rarity="Incomum", duration=3},
    {name="Marfim", color=Color3.fromRGB(255,246,208), price=340, rarity="Incomum", duration=3},
    {name="Aurora", color=Color3.fromRGB(104,240,248), pass="PassAurora", rarity="Premium", material=Enum.Material.Neon,duration=6},
    {name="Ouro", color=Color3.fromRGB(255,189,58), pass="PassAurora", rarity="Premium", material=Enum.Material.Neon,duration=6},
    {name="Rubelita", color=Color3.fromRGB(225,66,112), pass="PassMineral", rarity="Premium", material=Enum.Material.Glass,duration=4},
    {name="Malaquita", color=Color3.fromRGB(38,194,146), pass="PassMineral", rarity="Premium", material=Enum.Material.SmoothPlastic,duration=4},
    {name="Opala", color=Color3.fromRGB(183,191,246), pass="PassMineral", rarity="Premium", material=Enum.Material.Marble,duration=4},
    {name="Pêssego", color=Color3.fromRGB(255,156,100), price=450, level=2, rarity="Incomum",duration=4},
    {name="Cobalto", color=Color3.fromRGB(55,96,222), price=650, level=3, rarity="Rara",duration=5},
    {name="Cereja", color=Color3.fromRGB(192,40,77), price=900, level=4, rarity="Rara",duration=6},
    {name="Jade", color=Color3.fromRGB(42,159,115), price=1300, level=5, rarity="Rara",duration=7},
    {name="Pérola", color=Color3.fromRGB(236,231,250), price=1800, level=6, rarity="Rara",material=Enum.Material.Marble,duration=8},
    {name="Prata Lunar", color=Color3.fromRGB(151,175,213), price=2500, level=7, rarity="Épica",material=Enum.Material.Metal,duration=9},
    {name="Turmalina", color=Color3.fromRGB(137,61,178), price=3300, level=8, rarity="Épica",material=Enum.Material.SmoothPlastic,duration=10},
    {name="Vidro Abissal", color=Color3.fromRGB(33,133,171), price=4600, level=4, rebirth=1, rarity="Épica",material=Enum.Material.Glass,duration=11},
    {name="Âmbar Vulcânico", color=Color3.fromRGB(239,112,44), price=5600, level=4, rebirth=2, rarity="Lendária",material=Enum.Material.SmoothPlastic,duration=12},
    {name="Nebulosa", color=Color3.fromRGB(185,105,228), price=7000, level=5, rebirth=3, rarity="Lendária",material=Enum.Material.Glass,duration=14},
    {name="Zéfiro", color=Color3.fromRGB(146,224,252), price=9000, level=5, rebirth=4, rarity="Lendária",material=Enum.Material.Marble,duration=15},
    {name="Coroa Solar", color=Color3.fromRGB(255,222,141), price=12500, level=6, rebirth=5, rarity="Lendária",material=Enum.Material.Metal,duration=16},
    {name="Fulgor Lumina",color=Color3.fromRGB(164,255,125),price=22000,level=2,rebirth=6,rarity="Lendária",material=Enum.Material.Neon,duration=20},
    {name="Miragem Solar",color=Color3.fromRGB(255,173,92),price=39000,level=3,rebirth=7,rarity="Lendária",material=Enum.Material.Glass,duration=28},
    {name="Cronocromo",color=Color3.fromRGB(230,132,255),price=65000,level=4,rebirth=8,rarity="Lendária",material=Enum.Material.Neon,duration=36},
}
function C.ColorDuration(index)
    local tint=C.Colors[index]
    return tint and tint.duration or 0
end
function C.CanUnlockColor(index,level,rebirths)
    local tint=C.Colors[index]
    return tint and not tint.pass and level>=(tint.level or 1) and rebirths>=(tint.rebirth or 0)
end
function C.ColorRefund(index)
    local tint=C.Colors[index]
    return tint and not tint.pass and math.floor((tint.price or 0)*.45) or 0
end
C.BrushFinishes = {
    {name="Clássico",price=0,stage=1,handle=Color3.fromRGB(77,57,98),trim=Color3.fromRGB(229,194,126),material=Enum.Material.SmoothPlastic,bands=0},
    {name="Bambu de Viajante",price=750,stage=1,handle=Color3.fromRGB(151,115,68),trim=Color3.fromRGB(78,132,91),material=Enum.Material.Wood,bands=1},
    {name="Cobre da Costa",price=1800,stage=3,handle=Color3.fromRGB(173,85,64),trim=Color3.fromRGB(245,189,136),material=Enum.Material.Metal,bands=1},
    {name="Porcelana Celeste",price=4200,stage=4,handle=Color3.fromRGB(230,238,249),trim=Color3.fromRGB(94,149,220),material=Enum.Material.Marble,bands=2},
    {name="Prisma Esmeralda",price=8500,stage=6,handle=Color3.fromRGB(33,126,113),trim=Color3.fromRGB(163,242,213),material=Enum.Material.SmoothPlastic,bands=2},
    {name="Âmbar da Forja",price=15000,stage=11,handle=Color3.fromRGB(131,60,38),trim=Color3.fromRGB(255,169,68),material=Enum.Material.Metal,bands=3},
    {name="Observador Nebular",price=24000,stage=13,handle=Color3.fromRGB(54,36,104),trim=Color3.fromRGB(193,125,255),material=Enum.Material.Metal,bands=3},
    {name="Cetro da Coroa",price=42000,stage=17,handle=Color3.fromRGB(39,53,83),trim=Color3.fromRGB(255,216,131),material=Enum.Material.Metal,bands=4},
}
C.Brushes = {
    {name="Pincel de viagem", starCost=0,level=1, capacity=100, regen=8},
    {name="Pincel Fluido", starCost=15,level=1, capacity=130, regen=8.7},
    {name="Pincel Prisma", starCost=75,level=1, capacity=165, regen=9.5},
    {name="Pincel Celeste", starCost=200,level=1, capacity=210, regen=10.5},
    {name="Pincel Lumina",starCost=650,level=1,rebirth=6,capacity=310,regen=13.5,duration=20},
    {name="Pincel Miragem",starCost=1500,level=1,rebirth=7,capacity=450,regen=17,duration=32},
    {name="Pincel Cronos",starCost=2800,level=1,rebirth=8,capacity=650,regen=22,duration=48},
}
function C.BrushDuration(index)
    local brush=C.Brushes[index] or C.Brushes[1]
    return brush.duration or (index-1)*4
end
C.Upgrades = {
    Reservoir = {
        {name="Frasco básico",starCost=0,level=1,capacity=0,color=Color3.fromRGB(190,205,219)},
        {name="Reservatório Broto",starCost=10,level=1,capacity=12,color=Color3.fromRGB(116,232,143)},
        {name="Reservatório Maré",starCost=25,level=1,capacity=25,color=Color3.fromRGB(86,202,250)},
        {name="Reservatório Prisma",starCost=60,level=1,capacity=40,color=Color3.fromRGB(185,138,255)},
        {name="Reservatório Estelar",starCost=120,level=1,capacity=60,color=Color3.fromRGB(255,204,99)},
        {name="Tanque de Vidro Vivo",starCost=240,level=1,rebirth=1,capacity=75,color=Color3.fromRGB(114,238,209)},
        {name="Cápsula Infinita",starCost=450,level=1,rebirth=3,capacity=95,color=Color3.fromRGB(225,144,255)},
        {name="Tanque Bioluminescente",starCost=750,level=1,rebirth=6,capacity=165,color=Color3.fromRGB(164,255,125)},
        {name="Cisterna Prismática",starCost=1600,level=1,rebirth=7,capacity=280,color=Color3.fromRGB(255,192,98)},
        {name="Reator de Pigmento Astral",starCost=3000,level=1,rebirth=8,capacity=460,color=Color3.fromRGB(217,139,255)},
    },
    Resin = {
        {name="Ligante comum",starCost=0,level=1,duration=0,color=Color3.fromRGB(190,205,219)},
        {name="Resina Flexível",starCost=10,level=1,duration=5,color=Color3.fromRGB(110,236,216)},
        {name="Resina de Pétala",starCost=25,level=1,duration=10,color=Color3.fromRGB(255,157,212)},
        {name="Resina Violeta",starCost=60,level=1,duration=17,color=Color3.fromRGB(154,125,255)},
        {name="Resina Dourada",starCost=120,level=1,duration=25,color=Color3.fromRGB(255,190,86)},
        {name="Resina de Âmbar",starCost=240,level=1,rebirth=2,duration=32,color=Color3.fromRGB(255,157,80)},
        {name="Resina de Obsidiana",starCost=450,level=1,rebirth=3,duration=40,color=Color3.fromRGB(174,132,255)},
        {name="Resina de Esporos",starCost=650,level=1,rebirth=6,duration=60,color=Color3.fromRGB(164,255,125)},
        {name="Resina de Sílica Solar",starCost=1450,level=1,rebirth=7,duration=90,color=Color3.fromRGB(255,192,98)},
        {name="Resina de Tempo Estável",starCost=2600,level=1,rebirth=8,duration=135,color=Color3.fromRGB(217,139,255)},
    },
    Mixer = {
        {name="Misturador básico",starCost=0,level=1,regen=0,harvest=0,color=Color3.fromRGB(115,213,225)},
        {name="Misturador Fluido",starCost=10,level=1,regen=.6,harvest=2,color=Color3.fromRGB(110,230,168)},
        {name="Misturador Prisma",starCost=25,level=1,regen=1.2,harvest=4,color=Color3.fromRGB(177,140,255)},
        {name="Misturador Solar",starCost=60,level=1,regen=2,harvest=7,color=Color3.fromRGB(255,200,105)},
        {name="Destilador Celeste",starCost=120,level=1,rebirth=1,regen=2.8,harvest=10,color=Color3.fromRGB(123,220,255)},
        {name="Reator Cromático",starCost=240,level=1,rebirth=3,regen=4,harvest=14,color=Color3.fromRGB(245,144,231)},
        {name="Misturador Fotossintético",starCost=500,level=1,rebirth=6,regen=6.5,harvest=22,color=Color3.fromRGB(164,255,125)},
        {name="Destilador de Miragem",starCost=1100,level=1,rebirth=7,regen=10,harvest=35,color=Color3.fromRGB(255,192,98)},
        {name="Câmara Cronométrica",starCost=1900,level=1,rebirth=8,regen=16,harvest=55,color=Color3.fromRGB(217,139,255)},
    },
}
C.Rebirth = {capacity=10,regen=.25,duration=2,xpBonus=.10,maximum=10}
function C.RebirthRequirement(count)
    local stage=({9,11,13,15,17,19,21,23})[count+1] or (#C.Stages+1)
    local level=({5,4,4,5,5,6,7,8})[count+1] or math.min(12,9+count-8)
    return level,stage
end
function C.CanTravel(stageIndex,completedStage,rebirths)
    local stage=C.Stages[stageIndex]
    return stage and stageIndex<=completedStage and rebirths>=(stage.rebirth or 0)
end
function C.Checkpoint(completedStage,rebirths)
    local index=math.clamp(completedStage,1,#C.Stages)
    while index>1 and not C.CanTravel(index,completedStage,rebirths) do index-=1 end
    return index
end
function C.Upgrade(category,index)
    local options=C.Upgrades[category]
    return options and (options[index] or options[1])
end
function C.Stats(xp,brushIndex,equipped,rebirths,passes)
    local brush=C.Brushes[brushIndex] or C.Brushes[1]
    equipped=equipped or {}
    local reservoir=C.Upgrade("Reservoir",equipped.Reservoir)
    local resin=C.Upgrade("Resin",equipped.Resin)
    local mixer=C.Upgrade("Mixer",equipped.Mixer)
    local rebirth=math.clamp(rebirths or 0,0,C.Rebirth.maximum)
    local cartridge=passes and passes.PassCartridge and 1 or 0
    return {
        capacity=brush.capacity+reservoir.capacity+rebirth*C.Rebirth.capacity+20*cartridge,
        regen=brush.regen+mixer.regen+rebirth*C.Rebirth.regen,
        durationBonus=C.BrushDuration(brushIndex)+resin.duration+rebirth*C.Rebirth.duration+8*cartridge,
    }
end
function C.Duration(xp,brushIndex,stageIndex,mode,equipped,rebirths,passes,colorIndex)
    local stage=C.Stages[stageIndex]
    local base=mode==1 and 24 or stage.duration
    return base+C.Stats(xp,brushIndex,equipped,rebirths,passes).durationBonus+C.ColorDuration(colorIndex)
end
C.Sizes = {1.3,2.3,3.5}
C.StrokeLimits = {points=64,reach=120,length=150,maxStep=14,bridgeSlope=.65}
C.MapMin=Vector3.new(-190,-.9,-4150)
C.MapMax=Vector3.new(190,235,85)
function C.FreeSpan(mode)
    return mode==2 or mode==3 or mode==4
end
function C.StrokeWidth(mode,size)
    return (mode==3 or mode==4) and (3.5+(size-1)*1.1) or C.Sizes[size]
end
function C.BridgePath(points,landingY)
    if #points<2 then return points end
    local lengths={0}
    for i=2,#points do
        local delta=points[i]-points[i-1]
        lengths[i]=lengths[i-1]+Vector3.new(delta.X,0,delta.Z).Magnitude
    end
    local length=lengths[#points]
    if length<.05 then return points end
    local startY=points[1].Y
    local rise=math.clamp((landingY or startY)-startY,-length*C.StrokeLimits.bridgeSlope,length*C.StrokeLimits.bridgeSlope)
    local result={}
    for i,v in points do
        result[i]=Vector3.new(v.X,startY+rise*lengths[i]/length,v.Z)
    end
    return result
end
function C.SnapLanding(start,position,part)
    if not part or not part:GetAttribute("PaintSurface") or (part:IsA("Part") and part.Shape==Enum.PartType.Cylinder) then return position end
    local from=part.CFrame:PointToObjectSpace(start)
    local to=part.CFrame:PointToObjectSpace(position)
    local half=part.Size/2
    if math.abs(from.X)<=half.X and math.abs(from.Z)<=half.Z then return position end
    local entry=0
    for _,axis in {"X","Z"} do
        local delta=to[axis]-from[axis]
        if math.abs(delta)>.01 then
            local t1=(-half[axis]-from[axis])/delta
            local t2=(half[axis]-from[axis])/delta
            entry=math.max(entry,math.min(t1,t2))
        end
    end
    local distance=Vector3.new(position.X-start.X,0,position.Z-start.Z).Magnitude
    if distance<.1 or entry<0 or entry>1 then return position end
    return start:Lerp(position,math.min(1,entry+1.6/distance))
end
function C.AutoBridgePath(first,destination,height)
    local ending=Vector3.new(destination.X,first.Y,destination.Z)
    local distance=(ending-first).Magnitude
    if distance<.4 then return {first} end
    local points={first}
    local count=math.min(C.StrokeLimits.points-1,math.ceil(distance/5))
    for i=1,count do points[i+1]=first:Lerp(ending,i/count) end
    return C.BridgePath(points,height)
end
-- Keep the control points for recipes and cost, but render straight sections as one solid.
function C.GeometryPoints(points,mode,size,spatial)
    local width=spatial and math.max(2.3,C.Sizes[size]) or C.StrokeWidth(mode,size)
    local height=spatial and width or mode==1 and .09 or mode==2 and width*2 or mode==5 and width or mode==6 and .42 or .65
    local path={}
    local run=0
    for i,v in points do
        if i>1 then run+=(v-points[i-1]).Magnitude end
        local offset=spatial and 0 or mode==1 and .085 or mode==2 and (.28+height/2) or mode==3 and (math.min(run*.23,12)+.4)
            or mode==4 and -.1 or mode==5 and (.4+height/2) or .28
        path[i]=v+Vector3.new(0,offset,0)
    end
    if mode==5 then return path,width,height end
    local merged={path[1]}
    for i=2,#path-1 do
        local a,b=path[i]-merged[#merged],path[i+1]-path[i]
        if a.Magnitude>.05 and b.Magnitude>.05 and a.Unit:Dot(b.Unit)<.9995 then
            table.insert(merged,path[i])
        end
    end
    if #path>1 then table.insert(merged,path[#path]) end
    return merged,width,height
end
function C.StrokeFrame(a,b)
    local direction=(b-a).Unit
    local up=math.abs(direction.Y)>.95 and Vector3.zAxis or Vector3.yAxis
    local midpoint=(a+b)/2
    return CFrame.lookAt(midpoint,midpoint+direction,up)
end
function C.ClipStroke(points,mode,size,ink,diluted)
    local budget=math.floor(math.max(0,ink))
    if budget<4 or #points<2 then return {},0,false end
    local rate=.6*C.Modes[mode].cost*size*(diluted and (1-C.Consumables.Diluent.discount) or 1)
    local limit=math.min(C.StrokeLimits.length,budget/rate)
    local result={points[1]}
    local length=0
    local clipped=false
    for i=2,#points do
        local a,b=points[i-1],points[i]
        local distance=(b-a).Magnitude
        if length+distance>limit then
            local remaining=limit-length
            if remaining>=.05 then
                table.insert(result,a+(b-a)*(remaining/distance))
                length+=remaining
            end
            clipped=true
            break
        end
        table.insert(result,b)
        length+=distance
    end
    if length<.4 then return {},0,clipped end
    return result,math.min(budget,math.ceil(math.max(4,length*rate-1e-6))),clipped
end
C.Missions = {
    {name="Primeiro traço", metric="strokes", target=1, reward=75, xp=30},
    {name="Ilhas coloridas", metric="strokes", target=6, reward=160, xp=70},
    {name="Explorador", metric="stars", target=3, reward=250, xp=100},
    {name="Arquiteto", metric="builds", target=12, reward=450, xp=160},
    {name="Colecionador", metric="stars", target=10, reward=650, xp=200},
    {name="Artista do céu", metric="strokes", target=35, reward=1000, xp=300},
}
C.Stages = {
    {name="Ateliê dos iniciantes", center=Vector3.new(0,0,0), spawn=Vector3.new(0,5,11), stars={1,2}, mode=1, duration=55, regen=1, reward=180, xp=80, description="Pinte os dois círculos do ateliê.", targets={Vector3.new(-18,.36,-16),Vector3.new(18,.36,-16)}},
    {name="Bosque Prisma", center=Vector3.new(-92,2,-22), spawn=Vector3.new(-92,6,-8), stars={5,6}, mode=3, duration=55, regen=.95, reward=320, xp=120, description="Crie rampas nas três marcas verdes.", targets={Vector3.new(-109,2,-32),Vector3.new(-78,2,-34),Vector3.new(-105,2,-8)}},
    {name="Costa Coral", center=Vector3.new(91,6,-12), spawn=Vector3.new(91,10,4), stars={8,9}, mode=4, duration=56, regen=.9, reward=500, xp=180, description="Crie pontes nas marcas e atravesse até a estrela isolada.", targets={Vector3.new(116,6,-12),Vector3.new(112,6,-24),Vector3.new(94,6,-34)}},
    {name="Jardim Celeste", center=Vector3.new(2,9,-94), spawn=Vector3.new(2,13,-78), stars={11,12,13}, mode=5, duration=58, regen=.86, reward=800, xp=240, description="Crie esculturas nas três marcas lilás.", targets={Vector3.new(-18,9,-99),Vector3.new(19,9,-105),Vector3.new(-17,9,-79)}},
    {name="Observatório", center=Vector3.new(4,26,-159), spawn=Vector3.new(4,30,-141), stars={14,15,16}, mode=6, duration=60, regen=.82, reward=1250, xp=400, description="Crie impulsos e salte até a estrela no terraço alto.", targets={Vector3.new(-12,26,-165),Vector3.new(18,26,-165),Vector3.new(-13,26,-145),Vector3.new(4,26,-178)}},
    {name="Arquipélago Esmeralda", center=Vector3.new(0,18,-258), spawn=Vector3.new(-36,22,-256), stars={23,24,25}, mode=4, duration=61, regen=.8, reward=1650, xp=520, description="Construa pontes entre três ilhas e chegue ao cristal esmeralda.", targets={Vector3.new(-18,18,-258),Vector3.new(14,18,-258),Vector3.new(22,18,-280),Vector3.new(64,18,-258),Vector3.new(82,18,-276)}},
    {name="Montanhas Rubi", center=Vector3.new(0,24,-370), spawn=Vector3.new(-32,28,-360), stars={26,27,28}, mode=3, duration=63, regen=.78, reward=2200, xp=700, description="Use rampas para subir e alcançar os patamares rubi.", targets={Vector3.new(-35,24,-378),Vector3.new(-14,24,-360),Vector3.new(12,30,-376),Vector3.new(25,30,-354),Vector3.new(45,36,-371),Vector3.new(58,36,-356)}},
    {name="Cidadela Cromática", center=Vector3.new(0,32,-495), spawn=Vector3.new(-53,36,-478), stars={29,30,31,32}, mode=4, targetModes={4,1,3,4,5,6,1}, duration=65, regen=.75, reward=3200, xp=1000, description="Combine pontes, tinta, rampas, esculturas e impulsos para concluir a primeira região.", targets={Vector3.new(-28,32,-490),Vector3.new(-49,32,-512),Vector3.new(7,32,-478),Vector3.new(26,32,-495),Vector3.new(58,32,-512),Vector3.new(70,32,-475),Vector3.new(64,41,-454)}},
    {name="Mar de Vidro • Recife",world="Mar de Vidro",rebirth=1,center=Vector3.new(0,24,-620),spawn=Vector3.new(-48,28,-610),stars={33,34,35},mode=4,targetModes={4,1,4,5,4,1},duration=66,regen=.74,reward=3800,xp=1250,description="Atravesse os recifes suspensos e restaure os painéis.",targets={Vector3.new(-25,24,-620),Vector3.new(-46,24,-637),Vector3.new(20,24,-620),Vector3.new(3,24,-637),Vector3.new(55,24,-620),Vector3.new(64,24,-639)}},
    {name="Mar de Vidro • Farol",world="Mar de Vidro",rebirth=1,center=Vector3.new(0,30,-730),spawn=Vector3.new(-48,34,-720),stars={36,37,38},mode=3,targetModes={3,4,3,1,6,3},duration=67,regen=.73,reward=4300,xp=1400,description="Construa rampas e impulsos para subir ao farol de vidro.",targets={Vector3.new(-46,30,-744),Vector3.new(-25,30,-730),Vector3.new(3,30,-744),Vector3.new(20,30,-730),Vector3.new(55,30,-730),Vector3.new(64,30,-747)}},
    {name="Forja de Âmbar • Cânion",world="Forja de Âmbar",rebirth=2,center=Vector3.new(0,26,-840),spawn=Vector3.new(-48,30,-830),stars={39,40,41},mode=5,targetModes={5,4,2,4,5,1},duration=68,regen=.72,reward=4900,xp=1650,description="Erga esculturas e passagens entre as rochas incandescentes.",targets={Vector3.new(-46,26,-857),Vector3.new(-25,26,-840),Vector3.new(3,26,-857),Vector3.new(20,26,-840),Vector3.new(55,26,-840),Vector3.new(64,26,-857)}},
    {name="Forja de Âmbar • Fundição",world="Forja de Âmbar",rebirth=2,center=Vector3.new(0,34,-950),spawn=Vector3.new(-48,38,-940),stars={42,43,44},mode=4,targetModes={4,2,4,5,6,1},duration=69,regen=.71,reward=5500,xp=1850,description="Una as plataformas da fundição e ative o cristal central.",targets={Vector3.new(-25,34,-950),Vector3.new(-46,34,-967),Vector3.new(20,34,-950),Vector3.new(3,34,-967),Vector3.new(55,34,-950),Vector3.new(64,34,-967)}},
    {name="Nebulosa de Tinta • Órbita",world="Nebulosa de Tinta",rebirth=3,center=Vector3.new(0,38,-1060),spawn=Vector3.new(-48,42,-1050),stars={45,46,47},mode=4,targetModes={4,3,4,6,5,1,2},duration=70,regen=.70,reward=6300,xp=2100,description="Interligue asteroides e domine todas as ferramentas.",targets={Vector3.new(-25,38,-1060),Vector3.new(-46,38,-1077),Vector3.new(20,38,-1060),Vector3.new(3,38,-1077),Vector3.new(55,38,-1060),Vector3.new(64,38,-1077),Vector3.new(60,38,-1045)}},
    {name="Nebulosa de Tinta • Núcleo",world="Nebulosa de Tinta",rebirth=3,center=Vector3.new(0,46,-1170),spawn=Vector3.new(-48,50,-1160),stars={48,49,50},mode=4,targetModes={4,2,4,3,5,6,1,4},duration=72,regen=.68,reward=7500,xp=2500,description="Complete a obra final com construções cooperativas.",targets={Vector3.new(-25,46,-1170),Vector3.new(-46,46,-1187),Vector3.new(20,46,-1170),Vector3.new(3,46,-1187),Vector3.new(55,46,-1170),Vector3.new(64,46,-1187),Vector3.new(60,46,-1155),Vector3.new(2,46,-1155)}},
    {
        name="Torres dos Ventos",world="Cordilheira dos Ventos",rebirth=4,center=Vector3.new(0,70,-1310),spawn=Vector3.new(-66,74,-1310),
        stars={51,52,53},mode=3,targetModes={3,4,6,1},duration=73,regen=.67,reward=8500,xp=2850,
        description="Suba com uma rampa de 38m, construa a ponte do abismo e use um impulso para atingir o pico.",
        targets={Vector3.new(-80,70,-1310),Vector3.new(-17,82,-1310),Vector3.new(39,82,-1314),Vector3.new(61,92,-1310)},
        recipes={
            {goal=Vector3.new(-42,70,-1310),minLength=32,label="Rampa longa até a borda"},
            {goal=Vector3.new(18,82,-1310),minLength=31,label="Ponte sobre o abismo"},
            {goal=Vector3.new(39,82,-1306),minLength=7,label="Impulso rumo ao pico"},
            {goal=Vector3.new(66,92,-1310),minLength=4,label="Pinte a chegada"},
        },
        route={
            {pos=Vector3.new(-64,70,-1310),size=Vector3.new(48,2,26)},
            {pos=Vector3.new(-25,82,-1310),size=Vector3.new(24,2,24),star=51},
            {pos=Vector3.new(28,82,-1310),size=Vector3.new(24,2,24),star=52},
            {pos=Vector3.new(61,92,-1310),size=Vector3.new(26,2,24),star=53},
        },
    },
    {
        name="Dique das Correntes",world="Cordilheira dos Ventos",rebirth=4,center=Vector3.new(0,100,-1430),spawn=Vector3.new(-75,104,-1430),
        stars={54,55,56},mode=5,targetModes={5,4,3,4,6,1},duration=74,regen=.66,reward=9500,xp=3200,
        description="Pese o mecanismo com uma escultura, abra o dique, transponha a muralha e atravesse duas fendas.",
        targets={Vector3.new(-74,100,-1434),Vector3.new(-46,100,-1430),Vector3.new(-25,100,-1430),Vector3.new(10,100,-1430),Vector3.new(51,100,-1434),Vector3.new(72,110,-1430)},
        recipes={
            {goal=Vector3.new(-68,100,-1434),minLength=5,weight=true,gatePosition=Vector3.new(-51,105,-1430),gateSize=Vector3.new(2,10,28),label="Peso para abrir o dique"},
            {goal=Vector3.new(-26,100,-1430),minLength=18,label="Ponte até a muralha"},
            {goal=Vector3.new(5,100,-1430),minLength=27,label="Rampa para superar a muralha"},
            {goal=Vector3.new(29,100,-1430),minLength=17,label="Ponte após a muralha"},
            {goal=Vector3.new(51,100,-1426),minLength=7,label="Impulso para o pico"},
            {goal=Vector3.new(77,110,-1430),minLength=4,label="Pinte a chegada"},
        },
        route={
            {pos=Vector3.new(-70,100,-1430),size=Vector3.new(52,2,28)},
            {pos=Vector3.new(-8,100,-1430),size=Vector3.new(40,2,28),star=54,checkpoint=Vector3.new(-17,100,-1430)},
            {pos=Vector3.new(40,100,-1430),size=Vector3.new(24,2,24),star=55},
            {pos=Vector3.new(72,110,-1430),size=Vector3.new(24,2,24),star=56},
        },
        walls={{pos=Vector3.new(8,104.5,-1430),size=Vector3.new(2,9,28)}},
    },
    {
        name="Catedral Flutuante",world="Coroa Celestial",rebirth=5,center=Vector3.new(0,130,-1550),spawn=Vector3.new(-69,134,-1550),
        stars={57,58,59,60},mode=6,targetModes={6,3,4,2,6,1},duration=75,regen=.65,reward=11000,xp=3600,
        description="Alterne entre impulsos, subida no sentido norte, ponte longa e uma estrutura grossa que serve de apoio.",
        targets={Vector3.new(-54,130,-1554),Vector3.new(-33,140,-1530),Vector3.new(-20,152,-1590),Vector3.new(20,152,-1590),Vector3.new(31,152,-1594),Vector3.new(52,162,-1590)},
        recipes={
            {goal=Vector3.new(-54,130,-1546),minLength=7,label="Impulso para o terraço"},
            {goal=Vector3.new(-33,140,-1572),minLength=38,label="Rampa norte de 42m"},
            {goal=Vector3.new(10,152,-1590),minLength=27,label="Ponte da nave central"},
            {goal=Vector3.new(26,152,-1590),minLength=5,minSize=2,label="Crie apoio com pincel M ou G"},
            {goal=Vector3.new(31,152,-1586),minLength=7,label="Impulso ao campanário"},
            {goal=Vector3.new(57,162,-1590),minLength=4,label="Pinte o campanário"},
        },
        route={
            {pos=Vector3.new(-68,130,-1550),size=Vector3.new(32,2,24)},
            {pos=Vector3.new(-33,140,-1550),size=Vector3.new(30,2,50),star=57},
            {pos=Vector3.new(-33,152,-1590),size=Vector3.new(30,2,26),star=58},
            {pos=Vector3.new(20,152,-1590),size=Vector3.new(24,2,24),star=59},
            {pos=Vector3.new(52,162,-1590),size=Vector3.new(24,2,24),star=60},
        },
    },
    {
        name="Coroa do Céu",world="Coroa Celestial",rebirth=5,center=Vector3.new(0,170,-1700),spawn=Vector3.new(-75,174,-1700),
        stars={61,62,63,64,65},mode=5,targetModes={5,4,3,4,6,3,1},duration=76,regen=.64,reward=13500,xp=4500,
        description="Abra o último portão com contrapeso, atravesse abismos e construa a última subida acima de 200m.",
        targets={Vector3.new(-78,170,-1704),Vector3.new(-56,170,-1700),Vector3.new(-23,170,-1680),Vector3.new(-12,182,-1740),Vector3.new(41,182,-1744),Vector3.new(65,193,-1725),Vector3.new(65,205,-1784)},
        recipes={
            {goal=Vector3.new(-72,170,-1704),minLength=5,weight=true,gatePosition=Vector3.new(-61,175,-1700),gateSize=Vector3.new(2,10,28),label="Contrapeso do portão final"},
            {goal=Vector3.new(-35,170,-1700),minLength=19,label="Ponte ao primeiro terraço"},
            {goal=Vector3.new(-23,170,-1722),minLength=38,label="Rampa rumo ao segundo nível"},
            {goal=Vector3.new(17,182,-1740),minLength=26,label="Ponte sobre o vazio profundo"},
            {goal=Vector3.new(41,182,-1736),minLength=7,label="Impulso ao cristal alto"},
            {goal=Vector3.new(65,193,-1763),minLength=34,label="Rampa para atingir 205m"},
            {goal=Vector3.new(71,205,-1784),minLength=5,label="Assine o topo do mundo"},
        },
        route={
            {pos=Vector3.new(-72,170,-1700),size=Vector3.new(36,2,28)},
            {pos=Vector3.new(-23,170,-1700),size=Vector3.new(28,2,50),star=61},
            {pos=Vector3.new(-23,182,-1740),size=Vector3.new(28,2,28),star=62},
            {pos=Vector3.new(29,182,-1740),size=Vector3.new(26,2,24),star=63},
            {pos=Vector3.new(62,193,-1744),size=Vector3.new(24,2,46),star=64},
            {pos=Vector3.new(65,205,-1784),size=Vector3.new(26,2,30),star=65},
        },
    },
}
-- Expansion routes are authored in local coordinates and translated into separate regions.
local function expansionStage(name,world,rebirth,center,shape,description,firstStar,requireTrial,colors,weight)
    local index=#C.Stages+1
    local stage={name=name,world=world,rebirth=rebirth,center=center,stars={},targets={},targetModes={},recipes={},route={},mode=4,
        duration=76,regen=math.max(.54,.64-(index-18)*.015),reward=14500+(index-18)*1500,xp=4800+(index-18)*500,
        description=description,requireTrial=requireTrial}
    local function mark(mode,target,goal,minLength,label,extra)
        table.insert(stage.targets,target);table.insert(stage.targetModes,mode)
        local recipe={goal=goal,minLength=minLength,label=label}
        for k,v in extra or {} do recipe[k]=v end
        table.insert(stage.recipes,recipe)
    end
    for i,offset in shape do
        local pos=center+offset
        local id=firstStar+i-1
        table.insert(stage.route,{pos=pos,size=Vector3.new(i==1 and 42 or 38,2,i==1 and 36 or 32),star=id})
        table.insert(stage.stars,id)
    end
    stage.spawn=stage.route[1].pos+Vector3.new(-5,4,0)
    if weight then
        local pos=stage.route[1].pos
        mark(5,pos+Vector3.new(-6,0,-6),pos+Vector3.new(1,0,-6),5,"Contrapeso do portal",{
            weight=true,gatePosition=pos+Vector3.new(13,4,0),gateSize=Vector3.new(2,8,24)})
    end
    for i,platform in stage.route do
        local pos=platform.pos
        if colors[i] then
            local tint=C.Colors[colors[i]]
            mark(1,pos+Vector3.new(-4,0,6),pos+Vector3.new(4,0,6),6,"Selo "..tint.name,{color=colors[i]})
        elseif i==2 then
            mark(2,pos+Vector3.new(-4,0,-6),pos+Vector3.new(5,0,-6),7,"Apoio largo",{minSize=2})
        end
        if i<#stage.route then
            local nextPos=stage.route[i+1].pos
            local flat=Vector3.new(nextPos.X-pos.X,0,nextPos.Z-pos.Z).Unit
            local a=pos+flat*11;local b=nextPos-flat*11
            mark(4,a,b,math.floor((b-a).Magnitude*.82),"Ponte ao próximo patamar")
        end
    end
    table.insert(C.Stages,stage)
end
expansionStage("Trilha das Esporas","Bosque Lumina",6,Vector3.new(0,80,-2200),
    {Vector3.new(-75,0,0),Vector3.new(-25,0,-26),Vector3.new(26,0,-26),Vector3.new(75,0,6)},
    "Acenda os selos coloridos, atravesse raízes suspensas e desvie de esporos.",66,false,{[1]=2,[2]=3,[4]=4},false)
expansionStage("Copa dos Cristais","Bosque Lumina",6,Vector3.new(0,94,-2540),
    {Vector3.new(-75,0,18),Vector3.new(-28,8,-16),Vector3.new(28,15,-16),Vector3.new(75,22,20)},
    "Suba por pontes inclinadas acima da copa e mantenha o pigmento longe dos esporos.",70,false,{[1]=3,[3]=2,[4]=4},false)
expansionStage("Vale das Miragens","Deserto dos Espelhos",7,Vector3.new(0,100,-2880),
    {Vector3.new(-75,0,0),Vector3.new(-24,0,0),Vector3.new(24,0,-32),Vector3.new(75,0,0)},
    "Abra a entrada com uma escultura, pinte os selos solares e atravesse os raios dos espelhos.",74,false,{[2]=4,[4]=3},true)
expansionStage("Cânion Prismático","Deserto dos Espelhos",7,Vector3.new(0,110,-3220),
    {Vector3.new(-75,0,-12),Vector3.new(-24,0,-12),Vector3.new(24,6,16),Vector3.new(75,12,16)},
    "Combine contrapeso, apoio largo, pontes inclinadas e selos enquanto os raios se alternam.",78,false,{[1]=4,[3]=1,[4]=3},true)
expansionStage("Engrenagens Suspensas","Relógio Astral",8,Vector3.new(0,130,-3560),
    {Vector3.new(-78,0,16),Vector3.new(-27,8,-18),Vector3.new(26,8,16),Vector3.new(78,16,-16)},
    "Construa a rota, ative os selos e vença o circuito obrigatório sem perder tempo nas anomalias.",82,true,{[1]=1,[3]=4,[4]=3},false)
expansionStage("Coração do Tempo","Relógio Astral",8,Vector3.new(0,150,-3900),
    {Vector3.new(-78,0,-12),Vector3.new(-25,10,20),Vector3.new(28,18,-18),Vector3.new(78,28,16)},
    "Abra o portão temporal, conecte as ilhas e complete o circuito final sob pressão.",86,true,{[1]=3,[3]=2,[4]=4},true)
-- Challenge specializations preserve existing objective indices and add new ones at the end.
local function useRamps(stageIndex,connections)
    local stage=C.Stages[stageIndex]
    local connection=0
    for j,mode in stage.targetModes do
        if mode==4 then
            connection+=1
            if connections[connection] then
                local recipe=stage.recipes[j]
                local start=stage.targets[j]
                recipe.displayGoal=recipe.goal
                recipe.goal=Vector3.new(recipe.goal.X,start.Y,recipe.goal.Z)
                recipe.minLength=math.floor((recipe.goal-start).Magnitude*.85)
                recipe.label="Rampa até o terraço elevado"
                stage.targetModes[j]=3
            end
        end
    end
end
local function elevatedChallenge(stageIndex,mode,height)
    local stage=C.Stages[stageIndex]
    local lower=stage.route[#stage.route]
    local pos=lower.pos
    local lastStar=lower.star;lower.star=nil
    local upper={pos=pos+Vector3.new(6,height,25),size=Vector3.new(24,2,24),star=lastStar,arrivalMode=mode}
    table.insert(stage.route,upper)
    local a=pos+Vector3.new(6,0,6)
    local b=pos+Vector3.new(6,0,13)
    table.insert(stage.targets,a)
    table.insert(stage.targetModes,mode)
    table.insert(stage.recipes,{goal=b,minLength=6,minSize=2,label=mode==6 and "Faça o trampolim para alcançar a estrela elevada" or "Crie um degrau sólido para saltar ao patamar"})
end
useRamps(20,{[1]=true,[2]=true})
useRamps(22,{[2]=true})
useRamps(24,{[1]=true,[3]=true})
elevatedChallenge(19,6,10)
elevatedChallenge(21,2,10)
elevatedChallenge(22,6,10)
elevatedChallenge(23,6,11)
elevatedChallenge(24,6,11)
C.Stages[19].description="Pinte os selos, use pontes entre as raízes e um impulso para alcançar a estrela elevada."
C.Stages[20].description="Construa rampas para subir à copa, uma estrutura de apoio e uma ponte no último vão."
C.Stages[21].description="Abra o portal com uma escultura, atravesse os raios e crie um degrau sólido para alcançar a estrela."
C.Stages[22].description="Combine contrapeso, estrutura, rampa, pontes largas e impulso para alcançar a ilha suspensa."
C.Stages[23].description="Construa a passagem, use estruturas e impulso e complete o circuito que termina no patamar elevado."
C.Stages[24].description="Domine todas as seis ferramentas: tinta, estrutura, rampa, ponte, escultura e impulso, antes do circuito final."
-- Cores e equipamentos diferentes podem satisfazer a mesma prova.
local powerRequirements={
    {capacity=300,regen=13.5,paint=75,charge=240},
    {capacity=450,regen=18,paint=105,charge=360},
    {capacity=510,regen=19.5,paint=118,charge=405},
    {capacity=660,regen=24,paint=145,charge=530},
    {capacity=750,regen=27,paint=160,charge=610},
    {capacity=980,regen=34,paint=195,charge=800},
}
for i,power in powerRequirements do
    local stage=C.Stages[18+i];stage.power=power
    -- A long, thick bridge uses substantially more pigment in the advanced worlds.
    if i>=2 then
        for j,recipe in stage.recipes do
            if stage.targetModes[j]==4 or stage.targetModes[j]==3 then
                recipe.minSize=i>=4 and 3 or 2
                recipe.label=recipe.label..(recipe.minSize==3 and " • pincel G" or " • pincel M/G")
            end
        end
    end
end
function C.PowerStats(stats,colorIndex)
    return {capacity=stats.capacity,regen=stats.regen,paint=24+stats.durationBonus+C.ColorDuration(colorIndex)}
end
function C.MeetsPower(requirement,metrics)
    return metrics.capacity>=requirement.capacity and metrics.regen+1e-6>=requirement.regen and metrics.paint>=requirement.paint
end
function C.PowerText(metrics)
    return string.format("%d pigmentos • %.1f/s de recarga base • %ds de tinta",metrics.capacity,metrics.regen,metrics.paint)
end
C.StarCount=89
C.Worlds={}
for i,stage in C.Stages do
    local name=stage.world or "Ilhas Cromáticas"
    local last=C.Worlds[#C.Worlds]
    if last and last.name==name then last.last=i else
        table.insert(C.Worlds,{name=name,first=i,last=i,rebirth=stage.rebirth or 0})
    end
end
function C.TargetMode(stage,index) return stage.targetModes and stage.targetModes[index] or stage.mode end
C.Consumables = {
    Fixer={name="Fixador de Estruturas",price=120,description="+25 segundos na próxima criação",duration=25,color=Color3.fromRGB(226,153,255)},
    Refill={name="Recarga de Pigmento",price=85,description="Recupera até 60 pigmentos imediatamente",amount=60,color=Color3.fromRGB(99,230,220)},
    Diluent={name="Diluente Econômico",price=150,description="25% menos pigmento nas próximas 3 criações",uses=3,discount=.25,color=Color3.fromRGB(255,204,93)},
}
C.Loot = {
    PrismDust={name="Pó Prisma",value=15,color=Color3.fromRGB(122,223,242)},
    AmberFragment={name="Fragmento de Âmbar",value=35,color=Color3.fromRGB(255,174,90)},
    SkyRelic={name="Relíquia Celeste",value=80,color=Color3.fromRGB(185,146,255)},
}
C.Products = {
    {id=3750191124,name="25 estrelas",stars=25,price=29,description="25 estrelas para comprar melhorias"},
    {id=3750191117,name="100 estrelas",stars=100,price=99,description="100 estrelas para comprar melhorias"},
    {id=3750191121,name="300 estrelas",stars=300,price=249,description="300 estrelas para comprar melhorias"},
    {id=3750067311,name="1.500 moedas",amount=1500,price=49,description="Pacote fixo de moedas"},
    {id=3750067316,name="5.000 moedas",amount=5000,price=149,description="Pacote fixo de moedas"},
    {id=3750107791,name="Kit Criativo",price=29,inventory={Fixer=3,Refill=3,Diluent=3},description="3 fixadores + 3 recargas + 3 diluentes"},
    {id=3750107793,name="Kit Mestre",price=79,inventory={Fixer=10,Refill=10,Diluent=10},description="10 fixadores + 10 recargas + 10 diluentes"},
}
C.HazardPatterns = {
    {},{"Sweep"},{"Pulse"},{"Spinner"},{"Drop"},{"Sweep","Spinner"},{"Pulse","Drop"},{"Spinner","Pulse"},
    {"Tide","Spinner"},{"Tide","Drop"},{"Ember","Drop"},{"Ember","Drop","Sweep"},
    {"Gravity","Spinner"},{"Gravity","Drop","Pulse"},{"Wind","Sweep"},{"Wind","Drop","Pulse"},
    {"Spinner","Orbit","Pulse"},{"Wind","Drop","Spinner","Pulse"},
    {"Spore","Spore","Spinner"},{"Spore","Wind","Spore","Gravity"},
    {"MirrorBeam","MirrorBeam","Pulse"},{"MirrorBeam","Drop","MirrorBeam","Spinner"},
    {"Chrono","Chrono","Spinner"},{"Chrono","MirrorBeam","Chrono","Gravity"},
}
C.HazardNames={Sweep="Barreiras móveis",Spinner="Lâminas giratórias",Pulse="Pulsos de pigmento",Drop="Cristais em queda",Orbit="Prismas em órbita",Wind="Rajadas de vento",Tide="Maré de vidro",Ember="Respiradouro de magma",Gravity="Anomalia gravitacional",Spore="Nuvem de esporos",MirrorBeam="Raio de espelho",Chrono="Anomalia temporal"}
function C.TrialDuration(stage)
    if stage<=5 then return 42+stage*4 end
    if stage<=14 then return 75+(stage-6)*3 end
    return stage<=18 and (115+(stage-15)*5) or (135+(stage-19)*8)
end
function C.TrialReward(stage) return 100+stage*45 end
local trialStars={3,3,4,4,5,10,11,13,14,15,16,17,18,19,20,22,24,26,28,30,33,35,38,42}
function C.TrialStars(stage) return trialStars[stage] or 0 end
function C.StageStars(stage) return 5+stage*2 end
C.Passes = {
    {key="PassAurora",id=2130823175,name="Pacote Aurora",price=199,description="Tintas Aurora e Ouro, acabamento luminoso e +6s de duração ao usar essas tintas."},
    {key="PassMineral",id=2129699207,name="Paleta Mineral",price=49,description="Rubelita, Malaquita e Opala com +4s de duração ao usar essas tintas."},
    {key="PassBag",id=2132232996,name="Mochila Artista",price=79,description="Mochila cosmética permanente, com detalhes dourados e frascos de tinta."},
    {key="PassGallery",id=2132371002,name="Galeria Expandida",price=99,description="Amplia a galeria de 12 para 36 projetos permanentes."},
    {key="PassCartridge",id=2130643276,name="Cartucho Duplo",price=129,description="+20 pigmentos máximos e +8 segundos de duração de estruturas e pintura."},
}
function C.PassByKey(key)
    for _,pass in C.Passes do if pass.key==key then return pass end end
end
function C.GalleryCapacity(passes) return passes and passes.PassGallery and 36 or 12 end
function C.Level(xp) return 1+math.floor(math.sqrt(math.max(0,xp)/80)) end
return C
