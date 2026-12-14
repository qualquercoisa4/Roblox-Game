-- Stable world difficulty IDs. Normal is the migration default, not Free mode.
local D={}
D.Order={"explorer","survivor","relentless","cataclysm"}
D.Default="survivor"
D.Defs={
 explorer={rank=1,name="Explorador",icon="leaf",rgb={82,173,119},description="Explore, construa e descubra. O mundo não precisa ser seu inimigo.",health=.85,damage=.65,hunger=.65,spawn=.40,loot=1,bossHealth=.75,bossDamage=.70,crystalWaves=0,coreChance=.18},
 survivor={rank=2,name="Sobrevivente",icon="shield",rgb={75,146,211},description="Prepare-se, enfrente perigos e conquiste seu lugar na natureza.",health=1,damage=1,hunger=1,spawn=1,loot=1,bossHealth=1,bossDamage=1,crystalWaves=1,coreChance=.18},
 relentless={rank=3,name="Implacável",icon="swords",rgb={223,151,66},description="Inimigos aprendem novos ataques. Cada vitória precisa ser conquistada.",health=1.25,damage=1.20,hunger=1.12,spawn=1.12,loot=1.25,bossHealth=1.30,bossDamage=1.18,crystalWaves=2,coreChance=.25},
 cataclysm={rank=4,name="Cataclismo",icon="skull",rgb={206,69,94},description="A natureza não perdoa. Domine cada combate ou sucumba.",health=1.55,damage=1.40,hunger=1.25,spawn=1.25,loot=1.50,bossHealth=1.65,bossDamage=1.35,crystalWaves=2,coreChance=.33},
}
function D.normalize(id) return if type(id)=="string" and D.Defs[id] then id else D.Default end
function D.get(id) return D.Defs[D.normalize(id)] end
function D.enemyHealth(id,base) return math.max(1,math.floor(base*D.get(id).health+.5)) end
function D.lootCount(id,n,roll)
 local scaled=n*D.get(id).loot
 return math.floor(scaled)+(if roll<scaled%1 then 1 else 0)
end
-- The summoner passes the count exactly once, not on each attack/update.
-- Additional players add 75% of solo HP each; never scale individual damage by headcount.
function D.bossSnapshot(id,baseHealth,baseDamage,count)
 local mode=D.normalize(id); local cfg=D.get(mode)
 local n=math.max(1,math.floor(tonumber(count) or 1))
 return {difficulty=mode,players=n,maxHealth=math.max(1,math.floor(baseHealth*cfg.bossHealth*(1+.75*(n-1))+.5)),damage=baseDamage*cfg.bossDamage}
end
function D.starvation(id,hp,maxHp)
 local rank=D.get(id).rank
 if rank==1 then return 0 end
 if rank==2 then return math.min(1,math.max(0,hp-math.ceil(maxHp*.25))) end
 if rank==3 then return math.min(2,math.max(0,hp-1)) end
 return math.min(3,hp)
end
-- New-world onboarding only. Advanced players and mature worlds retain original rates.
function D.earlySpawn(elapsed,advanced)
 if advanced then return 1 end
 elapsed=math.max(0,tonumber(elapsed) or 0)
 if elapsed<120 then return 0 end
 if elapsed<600 then return .4 end
 return 1
end
return D
