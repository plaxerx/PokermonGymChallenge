-- Gym Badge / Elite Four / Champion Boss Blinds for the Poke League.

--- Types are coloured with the matching Pokemon palette (PGC_TYPE_COLOURS in PokermonGymChallenge.lua.
local function type_tag(t)
  return '{C:gym_' .. string.lower(t) .. '}' .. t
end

--- The Blind's description lines for one effect.
local function describe(entry, fx)
  local is_champion = entry.role == "champion"

  -- Kept as terse as a vanilla Boss Blind.
  local function with_status(head)
    if not fx then return head end
    return head .. '{C:inactive}: {C:' .. (fx.colour or 'attention') .. '}' .. fx.status
  end

  local text = {}
  if is_champion then
    -- The Champion's type is whatever this hand rolled.
    text[#text + 1] = 'Type changes {C:attention}every hand'
    text[#text + 1] = with_status('{C:edition}#1#')
    text[#text + 1] = '{C:inactive}next{} {C:edition}#2#'
  elseif entry.gym_type2 then
    text[#text + 1] = with_status(type_tag(entry.gym_type)
      .. '{C:inactive}/' .. type_tag(entry.gym_type2))
  else
    text[#text + 1] = with_status(type_tag(entry.gym_type))
  end

  -- Champions already consume #1# and #2#.
  local var_base = is_champion and 2 or 0
  for _, line in ipairs(fx and fx.text or {}) do
    text[#text + 1] = var_base == 0 and line
      or (line:gsub('#(%d+)#', function(n) return '#' .. (tonumber(n) + var_base) .. '#' end))
  end
  return text
end

--- Nuzlocke Mode's description lives under its own key beside the standard one.
local MASTER_SUFFIX = '_master'

--- The description key a gym Blind shows in the active mode.
poke_gym_desc_key = function(entry, key)
  local master = POKE_MASTER_EFFECTS and POKE_MASTER_EFFECTS[entry.key]
  if master and master ~= entry.effect and poke_master_mode() then return key .. MASTER_SUFFIX end
  return key
end

--- Does a played hand break one of the effect's vanilla-style rules (hand / h_size_ge / h_size_le)?
local function config_debuffs_hand(cfg, cards, hand)
  if cfg.hand and hand[cfg.hand] and next(hand[cfg.hand]) then return true end
  if cfg.h_size_ge and #cards < cfg.h_size_ge then return true end
  if cfg.h_size_le and #cards > cfg.h_size_le then return true end
  return false
end

--- Does a card break one of the effect's vanilla-style rules (suit / face / value / nominal)?
local function config_debuffs_card(cfg, card)
  if not card.playing_card then return false end
  if cfg.suit and card:is_suit(cfg.suit, true) then return true end
  if cfg.is_face == 'face' and card:is_face(true) then return true end
  if cfg.value and cfg.value == card.base.value then return true end
  if cfg.nominal and cfg.nominal == card.base.nominal then return true end
  return false
end

local function gym_blind(entry, gen, index)
  local is_champion = entry.role == "champion"
  local base_fx = poke_gym_effect(entry.effect)
  local master_key = POKE_MASTER_EFFECTS and POKE_MASTER_EFFECTS[entry.key]
  local master_fx = master_key and master_key ~= entry.effect and poke_gym_effect(master_key) or nil

  --- The effect in force right now: Nuzlocke Mode is read live, so one Blind serves both modes.
  local function fx()
    return poke_gym_effect(poke_gym_effect_key(entry))
  end

  local function vars_for(blind)
    local vars = {}
    if is_champion then
      vars[1] = G.GAME.poke_champ_type or "?"
      vars[2] = G.GAME.poke_champ_next or "?"
    end
    local f = fx()
    if f and f.vars then
      for _, v in ipairs(f.vars(blind) or {}) do vars[#vars + 1] = v end
    end
    return vars
  end

  local cfg = (base_fx and base_fx.config) or {}

  return {
    key = entry.key,
    -- Vanilla sets boss_colour on every Blind it defines and SMODS supplies no default.
    boss_colour = HEX(PGC_TYPE_COLOURS[string.lower(entry.gym_type)]
                      or PGC_TYPE_COLOURS.psychic),
    -- The Elite Four pay nothing.
    dollars = is_champion and 8 or (entry.role == "elite" and 0 or 5),
    mult = (base_fx and base_fx.mult) or 2,
    boss = { min = 1, max = 80, showdown = is_champion or nil },
    pos = { x = (index - 1) * PGC_WALK_FRAMES, y = gen - 1 },
    atlas = "AtlasGymBlinds",
    discovered = true,
    config = cfg,
    debuff = cfg,
    poke_gym_type = entry.gym_type,
    poke_gym_type2 = entry.gym_type2,
    poke_gym_entry = entry,
    -- Champions get the shiny sheen; lovely/UI.toml patches Blind:draw for it.
    poke_champion = is_champion or nil,
    loc_txt = { name = entry.leader, text = describe(entry, base_fx) },

    process_loc_text = function(self)
      SMODS.process_loc_text(G.localization.descriptions.Blind, self.key, self.loc_txt)
      if master_fx then
        SMODS.process_loc_text(G.localization.descriptions.Blind, self.key .. MASTER_SUFFIX,
          { name = entry.leader, text = describe(entry, master_fx) })
      end
    end,

    loc_vars = function(self)
      return { vars = vars_for(G.GAME.blind), key = poke_gym_desc_key(entry, self.key) }
    end,

    collection_loc_vars = function(self)
      return { vars = vars_for(nil), key = poke_gym_desc_key(entry, self.key) }
    end,

    -- League Blinds never appear in an ordinary run.
    in_pool = function(self)
      return (G.GAME.modifiers and G.GAME.modifiers.poke_league) and true or false
    end,

    -- Lifecycle; per-Blind state is cleared on each end so the reused Blind object starts clean.
    set_blind = function(self)
      if poke_gym_reset_state then poke_gym_reset_state() end
      local f = fx()
      if f and f.set_blind then f.set_blind(f, G.GAME.blind) end
    end,

    disable = function(self)
      local f = fx()
      if f and f.disable then f.disable(f, G.GAME.blind) end
      if poke_gym_reset_state then poke_gym_reset_state() end
    end,

    defeat = function(self)
      local f = fx()
      if f and f.defeat then f.defeat(f, G.GAME.blind) end
      if poke_gym_reset_state then poke_gym_reset_state() end
    end,

    -- The status effect's own hooks; vanilla skips its config rules once these exist, so they apply them too.
    modify_hand = function(self, cards, poker_hands, text, mult, hand_chips)
      local f = fx()
      if f and f.modify_hand then
        return f.modify_hand(f, G.GAME.blind, cards, poker_hands, text, mult, hand_chips)
      end
      return mult, hand_chips, false
    end,

    debuff_hand = function(self, cards, hand, handname, check)
      local f, blind = fx(), G.GAME.blind
      if not f then return end
      if f.debuff_hand then return f.debuff_hand(f, blind, cards, hand, handname, check) end
      blind.triggered = config_debuffs_hand(f.config or {}, cards, hand)
      return blind.triggered
    end,

    recalc_debuff = function(self, card, from_blind)
      local f = fx()
      if not f then return false end
      if f.recalc_debuff then return f.recalc_debuff(f, G.GAME.blind, card, from_blind) end
      return config_debuffs_card(f.config or {}, card)
    end,

    press_play = function(self)
      local f = fx()
      if f and f.press_play then return f.press_play(f, G.GAME.blind) end
    end,

    stay_flipped = function(self, area, card, from_area)
      local f = fx()
      if f and f.stay_flipped then return f.stay_flipped(f, G.GAME.blind, area, card, from_area) end
      return false
    end,

    drawn_to_hand = function(self)
      local f = fx()
      if f and f.drawn_to_hand then f.drawn_to_hand(f, G.GAME.blind) end
    end,

    calculate = function(self, blind, context)
      if blind.disabled then return end
      local f = fx()
      if f and f.calculate then return f.calculate(f, blind, context) end
    end,

    get_loc_debuff_text = function(self)
      local f, blind = fx(), G.GAME.blind
      if f and f.debuff_text then return f.debuff_text(blind) end
      return blind.loc_debuff_text
    end,
  }
end

--- Points every gym Blind's size and rules at the active mode; runs at run start and when the setting changes.
poke_gym_sync_mode = function()
  if not G.P_BLINDS then return end
  for gen = 1, 9 do
    local region = POKE_LEAGUE_ROSTER[gen]
    for _, entry in ipairs(region and region.entries or {}) do
      local proto = G.P_BLINDS[(PGC_BLIND_PREFIX or 'bl_pgc_') .. entry.key]
      if proto then
        local f = poke_gym_effect(poke_gym_effect_key(entry))
        local cfg = (f and f.config) or {}
        proto.mult = (f and f.mult) or 2
        proto.config = cfg
        proto.debuff = cfg
      end
    end
  end
end

local list = {}
for gen = 1, 9 do
  local region = POKE_LEAGUE_ROSTER[gen]
  if region then
    for i, entry in ipairs(region.entries) do
      list[#list + 1] = gym_blind(entry, gen, i)
    end
  end
end

return {
  name = "Gym Blinds",
  list = list,
}
