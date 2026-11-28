-- Pokermon: Gym Challenge - entry point.

PGC = {}
PGC.mod_dir = '' .. SMODS.current_mod.path
PGC.config = SMODS.current_mod.config or { master_mode = false }

-- ------------------------------------------------------------------ config
local function info_line(key)
  return { n = G.UIT.R, config = { align = 'cm', padding = 0.03 }, nodes = {
    { n = G.UIT.T, config = { text = localize(key), scale = 0.32, colour = G.C.UI.TEXT_LIGHT } },
  } }
end

SMODS.current_mod.config_tab = function()
  return { n = G.UIT.ROOT, config = { r = 0.1, minw = 8, align = 'tm', padding = 0.2, colour = G.C.BLACK }, nodes = {
    { n = G.UIT.R, config = { align = 'cm', padding = 0.05 }, nodes = {
      { n = G.UIT.T, config = { text = localize('pgc_master_mode'), scale = 0.55, colour = G.C.UI.TEXT_LIGHT, shadow = true } },
    } },
    { n = G.UIT.R, config = { align = 'cm' }, nodes = {
      create_toggle({
        label = localize('pgc_master_mode_toggle'),
        ref_table = PGC.config, ref_value = 'master_mode',
        callback = function() if poke_gym_sync_mode then poke_gym_sync_mode() end end,
      }),
    } },
    info_line('pgc_master_mode_info_1'),
    info_line('pgc_master_mode_info_2'),
    info_line('pgc_master_mode_info_3'),
  } }
end

-- Blind keys are prefixed by SMODS with this mod's prefix.
PGC_BLIND_PREFIX = 'bl_pgc_'

-- The Ante box's label, COMPUTED ON READ.
PGC_HUD = setmetatable({}, {
  __index = function(_, k)
    if k ~= 'gen_label' then return nil end
    local league = G.GAME and G.GAME.modifiers and G.GAME.modifiers.poke_league
    local ante = G.GAME and G.GAME.round_resets and G.GAME.round_resets.ante or 1
    -- Past the ninth Champion every ante draws from all nine regions, so the box names the mode instead.
    if league and POKE_LEAGUE_LAST_ANTE and ante > POKE_LEAGUE_LAST_ANTE then return localize('b_endless') end
    if league and poke_league_generation then
      -- The region reads better than its number: a player knows what Kanto is.
      local region = POKE_LEAGUE_ROSTER and POKE_LEAGUE_ROSTER[poke_league_generation()]
      if region and region.region then return region.region end
      return localize('poke_hud_gen') .. ' ' .. tostring(poke_league_generation())
    end
    return localize('k_ante')
  end,
})

-- ---------------------------------------------------------------- data first
assert(SMODS.load_file("functions/leaguedata.lua"))()

-- ------------------------------------------------------------- then behaviour
assert(SMODS.load_file("functions/display.lua"))()
assert(SMODS.load_file("functions/gymeffects.lua"))()
assert(SMODS.load_file("functions/league.lua"))()
assert(SMODS.load_file("functions/typechart.lua"))()
assert(SMODS.load_file("functions/hiddenpower.lua"))()

-- ------------------------------------------------------------------- sprites
-- Blind chips walk in place: step, stand, step, stand at Emerald's 8 ticks a frame.
PGC_WALK_FRAMES = 4
PGC_WALK_FPS = 7.5
--- One row per region, PGC_WALK_FRAMES columns per Leader.
SMODS.Atlas({ key = "AtlasGymBlinds",  path = "AtlasGymBlinds.png",  px = 34, py = 34,
              atlas_table = 'ANIMATION_ATLAS', frames = PGC_WALK_FRAMES, fps = PGC_WALK_FPS })
--- Small and Big Blind chips, two rows per type: Small, then Big.
SMODS.Atlas({ key = "AtlasTrainerBlinds", path = "AtlasTrainerBlinds.png", px = 34, py = 34,
              atlas_table = 'ANIMATION_ATLAS', frames = PGC_WALK_FRAMES, fps = PGC_WALK_FPS })
-- Generation pips: column 0 empty, column 1 earned.
SMODS.Atlas({ key = "poke_gen_badges", path = "poke_gen_badges.png", px = 12, py = 12 })
SMODS.Atlas({ key = "pokeball_stakes", path = "pokeball_stakes.png", px = 29, py = 29 })
SMODS.Atlas({ key = "AtlasLeagueVouchers", path = "AtlasLeagueVouchers.png", px = 71, py = 95 })
-- Hidden Power vouchers, one column per type in POKE_HP_TYPES order.
SMODS.Atlas({ key = "AtlasHiddenPower", path = "AtlasHiddenPower.png", px = 71, py = 95 })
-- Stake stickers are CARD sized (71x95), not chip sized.
SMODS.Atlas({ key = "pokeball_stakes_stickers", path = "pokeball_stakes_stickers.png",
              px = 71, py = 95 })
-- The same stickers with a regions-cleared tag: one row per Ball stake, columns 2 to 8 then infinity.
SMODS.Atlas({ key = "pokeball_stickers_numbered", path = "pokeball_stickers_numbered.png", px = 71, py = 95 })

-- One loc colour per mainline type.
PGC_TYPE_COLOURS = {
  normal = "EDEDE0", fire = "F05030", water = "6390F0", electric = "F7D02C",
  grass = "4BC26A", ice = "96D9D6", fighting = "C22E28", poison = "A33EA1",
  ground = "E2BF65", flying = "F0E6C8", psychic = "F95587", bug = "A6B91A",
  rock = "B6A136", ghost = "735797", dragon = "6F35FC", dark = "8B6B55",
  steel = "B7B7CE", fairy = "D685AD",
  -- Bird, Gen 1's glitch type, used only by Hidden Power - Bird.
  bird = "8C8AA8",
}
G.E_MANAGER:add_event(Event({
  func = function()
    if G.ARGS and G.ARGS.LOC_COLOURS then
      for t, hex in pairs(PGC_TYPE_COLOURS) do
        G.ARGS.LOC_COLOURS["gym_" .. t] = HEX(hex)
      end
    end
    return true
  end
}))

-- ----------------------------------------------------------------- objects
local function load_directory(dirname, register)
  for _, file in ipairs(NFS.getDirectoryItems(PGC.mod_dir .. dirname)) do
    local result, err = SMODS.load_file(dirname .. "/" .. file)
    if not result then
      sendDebugMessage("Gym Challenge failed to load " .. file .. ": " .. tostring(err))
    else
      local items = result()
      if items and items.list then
        for _, item in ipairs(items.list) do register(item) end
      end
    end
  end
end

load_directory("blinds", SMODS.Blind)
load_directory("stakes", SMODS.Stake)
load_directory("vouchers", SMODS.Voucher)

-- ------------------------------------------------------------------- hooks
-- Everything below hooks the base game or Pokermon.
assert(SMODS.load_file("functions/hooks.lua"))()
assert(SMODS.load_file("functions/challenges.lua"))()

-- Changes to Pokermon's own Jokers, wrapped rather than edited into its source.
assert(SMODS.load_file("functions/patches.lua"))()

-- Run Info's voucher page: seven to a row, scrolling, with League voucher counts.
assert(SMODS.load_file("functions/voucherview.lua"))()
assert(SMODS.load_file("functions/stickers.lua"))()

-- The Pokermon palette, listed when Moar Themes Please or Moar Vanilla Please is loaded.
assert(SMODS.load_file("functions/theme.lua"))()
