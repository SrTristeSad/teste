-- Shared generation and restoration plan. All coordinates derive from the seed.
local R = {}
local function key(x,y,z) return x..":"..y..":"..z end
R.key=key
function R.plan(M,gx,gz)
    local x=gx*7+math.floor(M.hash(gx,gz,10)*5)
    local z=gz*7+math.floor(M.hash(gx,gz,11)*5)
    local b,h,w=M.column(x,z)
    if not M.inside(x,z) or w or math.abs(z)<=12 or x*x+(z-40)^2<=196 then return end
    local r=M.hash(gx,gz,12)
    local density=b=="forest" and 0.72 or b=="snow" and 0.35 or b=="plains" and 0.13 or 0
    local nodes, bypos = {}, {}
    local function put(px,py,pz,name)
        local _,ground,water=M.column(px,pz)
        if not M.inside(px,pz) or water or py<=ground then return end
        local k=key(px,py,pz)
        if bypos[k] then nodes[bypos[k]].name=name
        else nodes[#nodes+1]={x=px,y=py,z=pz,name=name}; bypos[k]=#nodes end
    end
    local kind
    if r<density then
        kind="tree"
        local pine=b=="snow"; local height=pine and 6 or 4
        for dy=height-2,height+1 do
            local rad=dy==height+1 and 1 or 2
            for dz=-rad,rad do for dx=-rad,rad do
                if math.abs(dx)+math.abs(dz)<=rad+1 then
                    put(x+dx,h+dy,z+dz,pine and "mcl_core:spruceleaves" or "mcl_core:leaves")
                end
            end end
        end
        for dy=1,height do put(x,h+dy,z,pine and "mcl_core:sprucetree" or "mcl_core:tree") end
    elseif b=="desert" and r<0.16 then
        kind="cactus"
        for dy=1,2 do put(x,h+dy,z,"mcl_core:cactus") end
    elseif r>0.84 then
        kind="rock"
        local ore=M.hash(gx,gz,13)
        local rock=ore<0.12 and "mcl_core:stone_with_gold" or ore<0.35 and "mcl_core:stone_with_iron" or "mcl_core:stone"
        for dz=-1,1 do for dx=-1,1 do
            if math.abs(dx)+math.abs(dz)<=1 then put(x+dx,h+1,z+dz,rock) end
        end end
        put(x,h+2,z,"mcl_core:stone")
    elseif (b=="plains" or b=="forest") and M.hash(gx,gz,14)<0.45 then
        kind="bush"
        put(x,h+1,z,"moomoo_mapgen:fruit_bush")
    end
    if not kind then return end
    return {kind=kind,nodes=nodes,x=x,z=z,h=h,gx=gx,gz=gz}
end
return R
