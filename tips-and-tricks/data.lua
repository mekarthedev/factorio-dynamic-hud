require "commons"

-- LuaSimulation can't simulate any GUI (almost). Especially game_view_settings behavior.
-- Have to use static images to mock the GUI in tips and tricks.
data:extend({
    {
        type = "sprite",
        name = own"mock-research-progress",
        filename = own_path"tips-and-tricks/mock-research-progress.png",
        width = 512,
        height = 282,
        scale = 0.25,  -- mapping to tile's 32x32 virtual pixels on zoom level 1
    },
    {
        type = "sprite",
        name = own"mock-minimap",
        filename = own_path"tips-and-tricks/mock-minimap.png",
        width = 512,
        height = 505,
        scale = 0.25,
    },
    {
        type = "sprite",
        name = own"mock-toolbar",
        filename = own_path"tips-and-tricks/mock-toolbar.png",
        width = 377,
        height = 192,
        scale = 0.25,
    },
    {
        type = "sprite",
        name = own"mock-quickbar",
        filename = own_path"tips-and-tricks/mock-quickbar.png",
        width = 934,
        height = 191,
        scale = 0.25,
    },
    {
        type = "sprite",
        name = own"mock-shortcuts",
        filename = own_path"tips-and-tricks/mock-shortcuts.png",
        width = 368,
        height = 190,
        scale = 0.25,
    },
})

local tips_and_tricks_trigger = {
    type = "time-elapsed",
    ticks = 2 * ticks_per_second
}
data:extend({
    {
        type = "tips-and-tricks-item-category",
        name = own"category",
        order = "0",
    },
    {
        type = "tips-and-tricks-item",
        name = own"overview",
        trigger = tips_and_tricks_trigger,
        is_title = true,
        category = own"category",
        order = "0",
        simulation = {
            checkboard = true,
            init_file = own_path"tips-and-tricks/overview.sim.lua",
        },
    },
    {
        type = "tips-and-tricks-item",
        name = own"hover-edges",
        category = own"category",
        dependencies = {own"overview"},
        indent = 1,
        order = "1",
        simulation = {
            checkboard = true,
            init_file = own_path"tips-and-tricks/hover-edges.sim.lua",
        },
    },
    {
        type = "tips-and-tricks-item",
        name = own"triggers",
        category = own"category",
        dependencies = {own"overview"},
        indent = 1,
        order = "2",
        simulation = {
            checkboard = true,
            init_file = own_path"tips-and-tricks/triggers.sim.lua",
        },
    },
})
