-- MooMoo fauna policy. Loaded at the end of mcl_mobs/init.lua.
local allowed = {
    ["mobs_mc:pig"] = true,
    ["mobs_mc:cow"] = true,
    ["mobs_mc:bull"] = true,
    ["mobs_mc:wolf"] = true,
    ["mobs_mc:fox"] = true,
    ["mobs_mc:cod"] = true,
    ["mobs_mc:salmon"] = true,
    ["mobs_mc:tropical_fish"] = true,
}
-- Wild animals that actively pursue players, without becoming monsters.
local hostile = {
    ["mobs_mc:bull"] = true,
    ["mobs_mc:pig"] = true,
    ["mobs_mc:wolf"] = true,
    ["mobs_mc:fox"] = true,
}
mcl_mobs.moomoo_hostile = hostile

local function aggressive(def, damage, range, speed)
    def.passive = false
    def.runaway = false
    def.attack_type = "dogfight"
    def.damage = damage
    def.reach = 2
    def.view_range = range
    def.run_velocity = speed
    def.pathfinding = 1
    def.attack_animals = false
    def.attacks_monsters = false
    def.attack_npcs = false
    def.specific_attack = {"player"}
end

local register = mcl_mobs.register_mob
local spawn = mcl_mobs.spawn_setup
local egg = mcl_mobs.register_egg

function mcl_mobs.register_mob(name, def)
    -- Copy before upstream registration mutates the definition.
    local fox = name == "mobs_mc:wolf" and table.copy(def) or nil
    local bull = name == "mobs_mc:cow" and table.copy(def) or nil
    if allowed[name] then
        -- Preserve feeding/breeding and milk, not ownership or mounts.
        if name == "mobs_mc:wolf" then
            def.on_rightclick = nil
            def.follow = nil
        elseif name == "mobs_mc:pig" then
            def.on_rightclick = function(self, clicker)
                if clicker and clicker:is_player() then
                    self:feed_tame(clicker, 1, true, false)
                end
            end
            def.on_breed = function(parent1)
                mcl_mobs.spawn_child(parent1.object:get_pos(), parent1.name)
                return false
            end
            def.after_activate = nil
        end
        if name == "mobs_mc:pig" then
            aggressive(def, 3, 8, 3)
        elseif name == "mobs_mc:wolf" then
            aggressive(def, 4, 16, 4)
        elseif name == "mobs_mc:cow" then
            def.passive = true
            def.runaway = true
            def.attack_animals = false
            def.attacks_monsters = false
        end
        local previous = def.after_activate
        def.after_activate = function(self, ...)
            self.owner = ""
            self.tamed = false
            if name == "mobs_mc:pig" then
                self.saddle = nil
                self.driver = nil
            end
            if previous then previous(self, ...) end
        end
    end
    register(name, def)
    if not allowed[name] then
        -- Keep compatibility registrations for recipes and old saves, but
        -- never let these mobs become active or execute their AI.
        local entity = minetest.registered_entities[name]
        entity.on_activate = function(self)
            local object = self.object
            minetest.after(0, function()
                if object:get_pos() then object:remove() end
            end)
        end
        entity.on_step = function(self) self.object:remove() end
        entity.on_punch = function() end
        entity.on_rightclick = function() end
        mcl_mobs.spawning_mobs[name] = nil
    end
    if fox then
        fox.description = "Raposa"
        fox.textures = {{"mobs_mc_wolf.png^[multiply:#D88B42"}}
        fox.visual_size = {x = 0.75, y = 0.75}
        aggressive(fox, 2, 12, 4)
        fox.group_attack = false
        fox.spawn_in_group = 2
        fox.attacks_monsters = false
        fox.attack_animals = false
        fox.specific_attack = {"player"}
        fox.on_rightclick = nil
        fox.after_activate = function(self) self.owner = ""; self.tamed = false end
        fox.follow = nil
        fox.sounds = {}
        fox.walk_velocity = 2.5
        fox.run_velocity = 4
        register("mobs_mc:fox", fox)
    end
    if bull then
        bull.description = "Boi"
        bull.textures = {{"mobs_mc_cow.png^[multiply:#8D6C50", "blank.png"}}
        bull.visual_size = {x = 1.15, y = 1.15}
        bull.initial_properties = table.copy(bull.initial_properties)
        bull.initial_properties.hp_min = 16
        bull.initial_properties.hp_max = 16
        bull.spawn_in_group = 1
        bull.spawn_in_group_min = 1
        bull.follow = nil
        bull.on_rightclick = nil
        bull.after_activate = function(self) self.owner = ""; self.tamed = false end
        aggressive(bull, 6, 12, 4)
        register("mobs_mc:bull", bull)
    end
end

function mcl_mobs:spawn_setup(def)
    if not allowed[def.name] then return end
    if minetest.get_mapgen_setting("mg_name") == "singlenode" then
        local habitats = {
            ["mobs_mc:pig"]={"Plains","Forest"},
            ["mobs_mc:cow"]={"Plains","Forest"},
            ["mobs_mc:wolf"]={"Forest","ColdTaiga"},
            ["mobs_mc:cod"]={"MooRiver"},
            ["mobs_mc:salmon"]={"MooRiver"},
            ["mobs_mc:tropical_fish"]={"MooRiver"},
        }
        def.biomes=habitats[def.name] or def.biomes
        def.biomes_lookup=nil
        if def.type_of_spawning=="water" then def.min_height=-5; def.max_height=0 end
    end
    local fox = def.name == "mobs_mc:wolf" and table.copy(def) or nil
    local bull = def.name == "mobs_mc:cow" and table.copy(def) or nil
    spawn(self, def)
    if bull then
        bull.name = "mobs_mc:bull"
        bull.chance = (bull.chance or 100) * 3
        bull.aoc = 2
        spawn(self, bull)
    end
    if fox then
        fox.name = "mobs_mc:fox"
        if minetest.get_mapgen_setting("mg_name")=="singlenode" then
            fox.biomes={"Plains","Forest","ColdTaiga"}
            fox.biomes_lookup=nil
            fox.min_height=1
        end
        fox.chance = 160
        fox.aoc = 3
        spawn(self, fox)
    end
end

function mcl_mobs.register_egg(name, ...)
    if not allowed[name] then return end
    egg(name, ...)
    if name == "mobs_mc:cow" then
        egg("mobs_mc:bull", "Boi", "#684A32", "#E5C9A5", 0)
    end
    if name == "mobs_mc:wolf" then
        egg("mobs_mc:fox", "Raposa", "#D88B42", "#F6E8D5", 0)
    end
end
