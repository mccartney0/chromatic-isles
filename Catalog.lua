local C = {}
C.Modes = {
    {name="Tinta", description="Colora superfícies", stars=0, cost=1},
    {name="Estrutura", description="Cria muros sólidos", stars=0, cost=2},
    {name="Rampa", description="Constrói caminhos inclinados", stars=1, cost=3},
    {name="Ponte", description="Liga ilhas e plataformas", stars=3, cost=3},
    {name="Escultura", description="Cria blocos com física", stars=5, cost=4},
    {name="Impulso", description="Cria trampolins mágicos", stars=8, cost=4},
}
C.Colors = {
    {name="Coral", color=Color3.fromRGB(250,99,117), price=0},
    {name="Lima", color=Color3.fromRGB(173,232,91), price=0},
    {name="Céu", color=Color3.fromRGB(72,191,240), price=0},
    {name="Sol", color=Color3.fromRGB(255,202,82), price=0},
    {name="Violeta", color=Color3.fromRGB(161,119,243), price=140},
    {name="Menta", color=Color3.fromRGB(66,221,180), price=180},
    {name="Rosa", color=Color3.fromRGB(245,132,218), price=240},
    {name="Marfim", color=Color3.fromRGB(255,246,208), price=340},
    {name="Aurora", color=Color3.fromRGB(104,240,248), premium=true},
    {name="Ouro", color=Color3.fromRGB(255,189,58), premium=true},
}
C.Brushes = {
    {name="Pincel de viagem", price=0, level=1, capacity=100, regen=8},
    {name="Pincel Fluido", price=350, level=2, capacity=150, regen=10},
    {name="Pincel Prisma", price=1100, level=4, capacity=220, regen=14},
    {name="Pincel Celeste", price=2800, level=7, capacity=300, regen=18},
}
C.Progression = {capacityPerLevel=18, regenPerLevel=1.1, durationPerLevel=7, bonusLevelCap=24}
function C.Stats(xp,brushIndex)
    local brush=C.Brushes[brushIndex] or C.Brushes[1]
    local bonus=math.clamp(C.Level(xp)-1,0,C.Progression.bonusLevelCap)
    return {
        capacity=brush.capacity+bonus*C.Progression.capacityPerLevel,
        regen=brush.regen+bonus*C.Progression.regenPerLevel,
        durationBonus=bonus*C.Progression.durationPerLevel+(brushIndex-1)*8,
    }
end
function C.Duration(xp,brushIndex,stageIndex,mode)
    local stage=C.Stages[stageIndex]
    local base=mode==1 and 24 or stage.duration
    return base+C.Stats(xp,brushIndex).durationBonus
end
C.Sizes = {1.3,2.3,3.5}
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
    {name="Costa Coral", center=Vector3.new(91,6,-12), spawn=Vector3.new(91,10,4), stars={8,9}, mode=4, duration=60, regen=.9, reward=500, xp=180, description="Crie pontes nas marcas e atravesse até a estrela isolada.", targets={Vector3.new(116,6,-12),Vector3.new(112,6,-24),Vector3.new(94,6,-34)}},
    {name="Jardim Celeste", center=Vector3.new(2,9,-94), spawn=Vector3.new(2,13,-78), stars={11,12,13}, mode=5, duration=65, regen=.86, reward=800, xp=240, description="Crie esculturas nas três marcas lilás.", targets={Vector3.new(-18,9,-99),Vector3.new(19,9,-105),Vector3.new(-17,9,-79)}},
    {name="Observatório", center=Vector3.new(4,26,-159), spawn=Vector3.new(4,30,-141), stars={14,15,16}, mode=6, duration=70, regen=.82, reward=1250, xp=400, description="Crie impulsos e salte até a estrela no terraço alto.", targets={Vector3.new(-12,26,-165),Vector3.new(18,26,-165),Vector3.new(-13,26,-145),Vector3.new(4,26,-178)}},
    {name="Arquipélago Esmeralda", center=Vector3.new(0,18,-258), spawn=Vector3.new(-36,22,-256), stars={23,24,25}, mode=4, duration=75, regen=.8, reward=1650, xp=520, description="Construa pontes entre três ilhas e chegue ao cristal esmeralda.", targets={Vector3.new(-18,18,-258),Vector3.new(14,18,-258),Vector3.new(22,18,-280),Vector3.new(64,18,-258),Vector3.new(82,18,-276)}},
    {name="Montanhas Rubi", center=Vector3.new(0,24,-370), spawn=Vector3.new(-32,28,-360), stars={26,27,28}, mode=3, duration=80, regen=.78, reward=2200, xp=700, description="Use rampas para subir e alcançar os patamares rubi.", targets={Vector3.new(-35,24,-378),Vector3.new(-14,24,-360),Vector3.new(12,30,-376),Vector3.new(25,30,-354),Vector3.new(45,36,-371),Vector3.new(58,36,-356)}},
    {name="Cidadela Cromática", center=Vector3.new(0,32,-495), spawn=Vector3.new(-53,36,-478), stars={29,30,31,32}, mode=4, targetModes={4,1,3,4,5,6,1}, duration=85, regen=.75, reward=3200, xp=1000, description="Combine pontes, tinta, rampas, esculturas e impulsos para fechar a campanha.", targets={Vector3.new(-28,32,-490),Vector3.new(-49,32,-512),Vector3.new(7,32,-478),Vector3.new(26,32,-495),Vector3.new(58,32,-512),Vector3.new(70,32,-475),Vector3.new(64,41,-454)}},
}
function C.TargetMode(stage,index) return stage.targetModes and stage.targetModes[index] or stage.mode end
C.Products = {{id=3750067311, name="1.500 moedas", amount=1500, price=49},{id=3750067316,name="5.000 moedas",amount=5000,price=149}}
C.Pass = {id=2130823175,name="Pacote Aurora",price=199,description="Tintas Aurora e Ouro e acabamento luminoso permanente"}
function C.Level(xp) return 1+math.floor(math.sqrt(math.max(0,xp)/80)) end
return C
