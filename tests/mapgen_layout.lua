minetest={get_mapgen_setting=function() return "4817" end}
local M=dofile("mods/moomoo_mapgen/layout.lua")
local R=dofile("mods/moomoo_mapgen/resources.lua")
assert(M.max-M.min+1==512)
for x=M.min,M.max do
    for z=-8,7 do
        local b,h,w=M.column(x,z)
        assert(b=="river" and h==-4 and w==0)
    end
end
assert(M.column(0,255)=="snow")
assert(M.column(0,-256)=="desert")
assert(M.column(256,0)=="outside")
assert(M.column(0,40)=="plains")
local counts={}
for gz=-38,38 do for gx=-38,38 do
    local p=R.plan(M,gx,gz)
    if p then
        counts[p.kind]=(counts[p.kind] or 0)+1
        local q=R.plan(M,gx,gz)
        assert(#q.nodes==#p.nodes)
        for i,n in ipairs(p.nodes) do
            local v=q.nodes[i]
            assert(n.x==v.x and n.y==v.y and n.z==v.z and n.name==v.name)
            local _,h,w=M.column(n.x,n.z)
            assert(M.inside(n.x,n.z) and not w and n.y>h)
        end
    end
end end
for _,k in ipairs({"tree","rock","bush","cactus"}) do assert(counts[k] and counts[k]>0,k) end
print("Layout and resource plan checks passed")

local U=dofile("mods/moomoo_mapgen/underground.lua")
local ore_counts={}
local caves=0
for x=-240,240,3 do for z=-240,240,5 do
    local b,h,w=M.column(x,z)
    local intervals=U.column(M,x,z,h,w)
    assert(not U.is_cave(intervals,U.floor,h,w))
    for y=-63,0 do
        if U.is_cave(intervals,y,h,w) then
            caves=caves+1
            if w then assert(y<=h-5,"water cap opened") end
        else
            local ore=U.ore(M,x,y,z)
            ore_counts[ore]=(ore_counts[ore] or 0)+1
            if ore=="diamond" then assert(y<=-44) end
            if ore=="gold" then assert(y<=-24) end
        end
    end
end end
assert(caves>1000)
for _,ore in ipairs({"coal","iron","gold","diamond"}) do assert((ore_counts[ore] or 0)>0,ore) end
local mouths=0
for x=-208,-200 do for z=-117,-107 do
    local b,h,w=M.column(x,z)
    if U.is_cave(U.column(M,x,z,h,w),h,h,w) then mouths=mouths+1 end
end end
assert(mouths>0,"no surface entrance")
print("Underground cave and ore checks passed")

for x=M.min,M.max do
    for z=-32,31 do
        local b,h,w=M.column(x,z)
        if b~="river" then assert(h==1 and w==nil,"uneven river bank") end
    end
end
print("River banks verified")
