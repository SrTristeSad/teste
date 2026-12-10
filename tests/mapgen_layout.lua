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
